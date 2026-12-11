-- ZeDUI/tools/qa/v12_smoke.lua  (Dec 10 2026, QA; 1.2): what every set of mods gets (v12_run.ps1), after zedqa_prelude.lua
-- and rt_kit.lua: the mods of the set are on, each tab of both windows opens with no error and stays on screen, the
-- mods' own things (up to 16 of each mod) sit in the list and open their item card, the right-click menu opens on a
-- few, and each leg's frame rate with the frame cap off. Pictures: Zomboid/Screenshots/v12_<what>.png (the run's own
-- folder). An error is counted from the game's error list, so a mod's own errors count too: the line says whose file.
-- ZEDQA_V12 (from the file the runner writes before this one): { set = "rows", mods = { "P4HasBeenRead", ... } }.
-- grep "ZEDQA v12".
local Q = RT.make("v12")
Q.maxMs = 840000
local p, pn = RT.p, RT.pn
local V = ZEDQA_V12 or { set = "none", mods = {} }
local S = { made = {} }

-- ---------------------------------------------------------------- errors since the last look
local function errN() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n or 0 end
local function errs(label)
    local n = errN()
    local new = n - (S.err or 0)
    S.err = n
    local text = ""
    if new > 0 then
        pcall(function()
            local l = getLuaDebuggerErrors()
            local e = tostring(l:get(l:size() - 1))
            text = e:gsub("%s+", " "):sub(1, 260)
        end)
    end
    Q.check(new <= 0, label .. ": no errors", new > 0 and (new .. " new: " .. text) or nil)
end

-- ---------------------------------------------------------------- frames
local M = { on = false, n = 0, sum = 0, worst = 0, over = 0 }
local function frame()
    local t = getTimestampMs()
    if M.on and M.last then
        local d = t - M.last
        M.n, M.sum = M.n + 1, M.sum + d
        if d > M.worst then M.worst = d end
        if d > 50 then M.over = M.over + 1 end
    end
    M.last = t
end
Events.OnRenderTick.Add(frame)
-- (the world, the game's ticks and the interface are drawn at rates of their own: the options' uiRenderFPS holds the
-- interface at 60, so the run's own readout, which counts that, stays at 60)
local function uiFrame() if M.on then M.ui = M.ui + 1 end end
local function tickFrame() if M.on then M.tk = M.tk + 1 end end
Events.OnPreUIDraw.Add(uiFrame)
Events.OnTick.Add(tickFrame)
-- a tab id can hold ":" (modpage:game:health), which a Windows file name cannot
local function shot(name) name = name:gsub("[^%w_%-]", "_"); pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_" .. name .. ".png") end) end

local function leg(label, name, open)
    Q.step(2, open)
    -- twice: as with the mouse (the controller's stops may wait, ZEDQA_FRESH_STOPS nil), then with them rebuilt every
    -- frame, as the prelude keeps them (Build's ask, Dec 10 2026; the second is what earlier tab numbers measured)
    for k = 1, 2 do
        Q.step(2, function() ZEDQA_FRESH_STOPS = (k == 2) or nil end)
        Q.waitMs(k == 1 and 2000 or 600)
        Q.step(1, function() M.n, M.sum, M.worst, M.over, M.last, M.ui, M.tk, M.on = 0, 0, 0, 0, nil, 0, 0, true end)
        Q.waitMs(2500)
        Q.step(1, function()
            M.on = false
            if M.n > 0 then
                local sec = math.max(1, M.sum) / 1000
                Q.say(string.format("FPS %s, %s: %d, worst %d ms, %d over 50 (ticks %d, interface %d, the game says %d)", label,
                    k == 1 and "mouse" or "stops rebuilt", math.floor(M.n / sec), M.worst, M.over,
                    math.floor(M.tk / sec), math.floor(M.ui / sec), math.floor(getAverageFPS() or 0)))
            end
        end)
    end
    Q.step(1, function()
        errs(label)
        RT.bounds(Q, label)
        shot(name)
    end)
    Q.waitMs(1800)   -- (a 4K picture stalls the game)
end

-- ---------------------------------------------------------------- setup
Q.step(5, function()
    pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
    RT.core:setFramerate(1)
    S.err = errN()
    Q.say("set " .. V.set .. ", errors while loading " .. S.err)
    local on = getActivatedMods()
    for _, id in ipairs(V.mods) do Q.check(on:contains(id), "on: " .. id) end
    Q.check(ZeD ~= nil and ZeD.StepAside ~= nil, "ZeD is loaded")
    -- the mods' own things
    local want, per = {}, {}
    for _, id in ipairs(V.mods) do want[id] = true end
    local all = getScriptManager():getAllItems()
    for i = 0, all:size() - 1 do
        local it = all:get(i)
        local id = nil
        pcall(function() id = it:getModID() end)
        if id and want[id] and (per[id] or 0) < 16 then
            local bad = false
            pcall(function() bad = it:getObsolete() or it:isHidden() end)
            if not bad then
                local made = RT.give(it:getFullName())
                if made then per[id] = (per[id] or 0) + 1; S.made[#S.made + 1] = made end
            end
        end
    end
    local l = {}
    for id, n in pairs(per) do l[#l + 1] = id .. " " .. n end
    Q.say("things made: " .. (#l > 0 and table.concat(l, ", ") or "none"))
    -- and some of the game's, for mods that mark those
    for _, ft in ipairs({ "Base.Book", "Base.Magazine", "Base.VHS_Home", "Base.CarrotSeed", "Base.Apple", "Base.Shirt_FormalWhite",
        "Base.Pistol", "Base.Bullets9mmBox", "Base.CigaretteSingle", "Base.WaterBottle", "Base.Bag_DuffelBag" }) do
        local it = RT.give(ft)
        if it then S.made[#S.made + 1] = it end
    end
    RT.pairOpen()
end)
Q.waitMs(3000)

-- ---------------------------------------------------------------- every tab (found once the windows have drawn)
Q.step(1, function()
    errs("the windows open")
    S.ct, S.wt = RT.tabs(RT.charStrip()), RT.tabs(RT.worldStrip())
    Q.say("tabs: " .. table.concat(S.ct, " ") .. " | " .. table.concat(S.wt, " "))
    -- (these legs are put in here, before the rest of the list)
    local rest = {}
    for i = #Q.list, Q.qi, -1 do table.insert(rest, 1, table.remove(Q.list, i)) end
    leg("both lists", "lists", function() RT.charTab("loot"); RT.worldTab("loot") end)
    for _, t in ipairs(S.ct) do if t ~= "loot" then leg("Character " .. t, "c_" .. t, function() RT.worldTab("loot"); RT.charTab(t) end) end end
    for _, t in ipairs(S.wt) do if t ~= "loot" then leg("World " .. t, "w_" .. t, function() RT.charTab("loot"); RT.worldTab(t) end) end end
    -- the item cards, six at most with a picture
    for i, it in ipairs(S.made) do
        if i <= 40 then
            Q.step(2, function()
                RT.charTab("loot")
                local w = RT.cw()
                local c = w and w._mainContent
                if c and w._updateDrawer then c._selectedItems = { [it] = true }; pcall(w._updateDrawer, c) end
            end)
            Q.waitMs(350)
            Q.step(1, function()
                local w = RT.cw()
                S.opened = (S.opened or 0) + ((w and w._drawerItem == it) and 1 or 0)
                errs("card " .. tostring(it:getFullType()))
                if i <= 6 then shot("card" .. i) end
            end)
            Q.waitMs(i <= 6 and 1800 or 50)
        end
    end
    Q.step(1, function()
        local n = math.min(40, #S.made)
        Q.check((S.opened or 0) == n, "each thing opens its card", tostring(S.opened) .. " of " .. n)
        local w = RT.cw()
        if w and w._mainContent then w._mainContent._selectedItems = {}; pcall(w._updateDrawer, w._mainContent) end
    end)
    -- the right-click menu on a few of them
    for i, it in ipairs(S.made) do
        if i <= 6 then
            Q.step(5, function()
                local ok, e = pcall(ISInventoryPaneContextMenu.createMenu, pn, true, { it }, 400, 400)
                if not ok then Q.check(false, "the menu on " .. tostring(it:getFullType()), e) end
            end)
            Q.waitMs(500)
            Q.step(1, function()
                errs("menu " .. tostring(it:getFullType()))
                if i == 1 then shot("menu") end
            end)
            Q.waitMs(i == 1 and 1800 or 50)
            Q.step(2, function() pcall(function() getPlayerContextMenu(pn):hideAndChildren() end) end)
        end
    end
    -- what 1.2's readers cost
    Q.step(1, function()
        local R = ZeD.RowMarks
        if R then
            Q.say(string.format("row marks: on %s, readings %s, the longest %s ms, stopped %s", tostring(R.on()), tostring(R._reads), tostring(R._worst), tostring(R._dead)))
            Q.check(not R._dead, "the row marks did not stop on errors")
        end
        local L = ZeD.ListRefresh
        if L then Q.say("list work: on " .. tostring(L.on())); Q.check(not L._dead, "the lists' mod work did not stop on errors") end
    end)
    Q.backAt = #Q.list + 1   -- (the put-back is further down the list now)
    for _, s in ipairs(rest) do Q.list[#Q.list + 1] = s end
end)
Q.mark()
Q.step(2, function()
    Events.OnRenderTick.Remove(frame)
    Events.OnPreUIDraw.Remove(uiFrame)
    Events.OnTick.Remove(tickFrame)
    ZEDQA_FRESH_STOPS = true
    RT.charTab("loot"); RT.worldTab("loot")
    errs("the end")
end)
Q.start()
