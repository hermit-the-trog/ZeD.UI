-- ZeDUI/tools/qa/rack_check.lua  (Dec 9 2026, QA; tag dr7)
-- Punch 307, B42 Comfortable Drying Rack Handling (Workshop 3800366689, mod id B42CDRH) gets its racks (Build's
-- f00491421). In game at 4K and in a 1280x800 window, with the mod on and with it off (rack_run.ps1). Run after
-- zedqa_prelude.lua and rt_kit.lua (rack_check.txt).
-- A herb drying rack, a small leather drying rack and a Primitive Kiln are built beside the character (the game's
-- build code, as rt_cards), and a range is set down beside him.
--   With the mod on:
--     1. ZeD calls both racks nothing; the Craft tab's station list (ZeD.Stations.nearby) leaves them out and keeps
--        the kiln.
--     2. Right-click each rack: the game's open option is in the menu; pressed, the mod's window opens (its
--        B42CDRHPanel, its claim on the rack) and ZeD's Craft tab is not bound to the rack.
--     3. In the mod's window: Max then Hang on the herb row hangs the basil carried; the mod's take brings one back
--        (what dragging a slot out does); Take all empties the rack. The leather rack: Hang then Take all.
--     4. The pad's A on a rack (the game's button prompt, ISButtonPrompt:openEntityUI, as the A press calls it; no
--        real pad here) opens the mod's window.
--   With the mod off: both racks are ZeD's machines and listed; right-click and the pad's A open ZeD's Craft tab.
--   Both: the kiln opens in ZeD's Craft tab; the range's settings open ZeD's stove; no Lua error.
-- Pictures dr7_<4k|deck>_<on|off>_*.png. grep "ZEDQA dr7".
local TAG = "dr7"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local fails, passes = 0, 0
local function check(ok, what, why)
    if ok then passes = passes + 1; say("PASS " .. what)
    else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end
    return ok
end
local pn = 0
local p = getPlayer()
local ST = ZeD.Stations
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local MODON = (ST.handsOff ~= nil) and (B42CDRH ~= nil)
local MODE = MODON and "on" or "off"
local S = { built = {}, placed = {} }
local H = {}
local err0 = 0
pcall(function() err0 = getLuaDebuggerErrorCount() end)
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n - err0 end

-- ------------------------------------------------------------------ a step list run one tick at a time
local Q = { list = {}, i = 1 }
local function now() return getTimestampMs() end
local function step(fn) Q.list[#Q.list + 1] = { k = "do", fn = fn } end
local function wait(sec) Q.list[#Q.list + 1] = { k = "wait", sec = sec } end
local function waitFor(fn, sec, label, after) Q.list[#Q.list + 1] = { k = "until", fn = fn, sec = sec, label = label, after = after } end

function H.shot(name)
    local f = TAG .. "_" .. SIZE .. "_" .. MODE .. "_" .. name .. ".png"
    pcall(function() getCore():TakeFullScreenshot(f) end)
    say("shot " .. f)
end
local function shotStep(name) step(function() H.shot(name) end); wait(SIZE == "4k" and 2.5 or 1) end
function H.call(o, m, ...) return ST.call(o, m, ...) end
function H.queueEmpty()
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    return (not q) or (not q.queue) or #q.queue == 0
end
function H.count(ft) local n = 0; pcall(function() n = p:getInventory():getCountTypeRecurse(ft) end); return n end

-- ------------------------------------------------------------------ building (rt_cards' H.build)
local RING1 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
local RING2 = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 1 }, { -2, -1 }, { 1, 2 }, { -1, -2 } }
function H.findInfo(full)
    local infos = SpriteConfigManager.GetObjectInfoList()
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent and tostring(parent:getScriptObjectFullType()) == full then return info end
    end
    return nil
end
function H.snapshot(cx, cy, r)
    local set = {}
    for y = cy - r, cy + r do
        for x = cx - r, cx + r do
            local sq = getCell():getGridSquare(x, y, math.floor(p:getZ()))
            if sq then
                local objs = sq:getObjects()
                for i = 0, objs:size() - 1 do set[objs:get(i)] = true end
            end
        end
    end
    return set
end
function H.build(full, offsets)
    local info = H.findInfo(full)
    if not info then return nil, "no entity info for " .. full end
    local px, py, pz = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for _, o in ipairs(offsets) do
        local x, y = px + o[1], py + o[2]
        local before = H.snapshot(x, y, 2)
        p:setBuildCheat(true)
        local okB = pcall(function()
            local b = ISBuildIsoEntity:new(p, info, 1, ISInventoryPaneContextMenu.getContainers(p))
            b.buildCheat = true
            b.player = pn
            local sq = getCell():getGridSquare(x, y, pz)
            b.sq = sq
            if b:isValid(sq) then b:create(x, y, pz, false, nil) end
        end)
        p:setBuildCheat(false)
        if okB then
            local new = {}
            for obj in pairs(H.snapshot(x, y, 2)) do
                if not before[obj] then new[#new + 1] = obj; S.built[#S.built + 1] = obj end
            end
            if #new > 0 then return new end
        end
    end
    return nil, "no room to build " .. full
end
function H.master(objs, comp)
    for _, o in ipairs(objs or {}) do
        local m = H.call(o, "getMasterObject") or o
        if H.call(m, "getComponent", comp) then return m end
    end
    return nil
end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
    end
end
function H.freeSq(offsets)
    local px, py, pz = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for _, o in ipairs(offsets) do
        local sq = getCell():getGridSquare(px + o[1], py + o[2], pz)
        if sq and sq:isFree(false) and sq:getObjects():size() <= 1 then return sq end
    end
    return nil
end

-- ------------------------------------------------------------------ windows
function H.closeGameStationWindows()
    pcall(function()
        local pl = ISEntityUI.players and ISEntityUI.players[pn]
        for _, w in pairs((pl and pl.windows) or {}) do
            if w and w.instance then
                local inst = w.instance
                pcall(function() if inst.close then inst:close() else inst:removeFromUIManager() end end)
            end
        end
    end)
end
-- the mod's window on a rack: its claim's window, shown
function H.modWin(rack)
    if not (B42CDRH and B42CDRH.Access) then return nil end
    local t = nil
    pcall(function() t = B42CDRH.Access.ticket(p, rack) end)
    local w = t and t.window
    if w and w:isVisible() then return w end
    return nil
end
-- its B42CDRHPanel (searched down the window's children)
function H.panelIn(ui, depth)
    if not ui or (depth or 0) > 6 then return nil end
    if ui.Type == "B42CDRHPanel" then return ui end
    local kids = nil
    pcall(function() kids = ui:getChildren() end)
    for _, k in pairs(kids or {}) do
        local f = H.panelIn(k, (depth or 0) + 1)
        if f then return f end
    end
    return nil
end
function H.zedBound(obj) local st = ST.current(p); return st ~= nil and st.obj == obj end
function H.zedOnRack(obj)
    local w = RT.ww()
    return H.zedBound(obj) and w ~= nil and w._activeTab == "craft"
end
function H.press(btn) if btn and btn.onclick then btn.onclick(btn.target, btn) return true end return false end
function H.onRack(panel)
    local n = 0
    pcall(function() n = #B42CDRH.Native.snapshot(panel.logic, panel.reverse) end)
    return n
end
function H.listed(obj)
    for _, e in ipairs(ST.nearby(p, true) or {}) do if e.obj == obj then return true end end
    return false
end

-- ------------------------------------------------------------------ the right-click menu
function H.vmenu() return getPlayerContextMenu(pn) end
function H.closeMenus()
    local v = H.vmenu()
    local m = v and v._zedMenu
    if m then pcall(m.close, m) end
    if v and v.closeAll and v:isVisible() then pcall(function() v:closeAll() end) end
end
-- the game's open option for obj in the menu just made (ISContextEntity: target = the menu's data, param1 = obj)
function H.openOption(obj)
    local v = H.vmenu()
    for _, o in ipairs((v and v.options) or {}) do
        if o and o.param1 == obj and o.onSelect then return o end
    end
    return nil
end
function H.rightClick(obj)
    H.closeMenus()
    local sx, sy = math.floor(getCore():getScreenWidth() / 2), math.floor(getCore():getScreenHeight() / 2)
    pcall(function()
        local sq = obj:getSquare()
        sx = math.floor(isoToScreenX(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
        sy = math.floor(isoToScreenY(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
    end)
    local ok, err = pcall(function() ISContextManager.getInstance().createWorldMenu(pn, obj, { obj }, sx, sy) end)
    if not ok then say("NOTE the menu threw: " .. tostring(err)) end
end

-- ================================================================== setup
step(function()
    say("NOTE mode " .. MODE .. " (the mod " .. (MODON and "on" or "off") .. "), game " .. getCore():getVersion())
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    RT.pairOpen()
    RT.worldTab("loot")
    S.hx, S.hy = p:getX(), p:getY()
    S.basil0 = H.count("Base.Basil")
    local objs, why = H.build("Base.Herb_Drying_Rack", RING1)
    S.herb = H.master(objs, ComponentType.DryingCraftLogic)
    check(S.herb ~= nil, "a herb drying rack built beside the character", why)
    objs, why = H.build("Base.DryingRackSmall", RING1)
    S.hide = H.master(objs, ComponentType.DryingCraftLogic)
    check(S.hide ~= nil, "a small leather drying rack built beside the character", why)
    objs, why = H.build("Base.Kiln_Small", RING2)
    S.kiln = H.master(objs, ComponentType.CraftBench)
    check(S.kiln ~= nil, "a Primitive Kiln built nearby (a craft bench)", why)
    -- a range (rt_cards' stove)
    local sq = H.freeSq(RING2)
    local tile = nil
    for _, name in ipairs({ "appliances_cooking_01_0", "appliances_cooking_01_8" }) do
        if not tile and getSprite(name) then tile = name end
    end
    if sq and tile then
        pcall(function()
            S.stove = IsoStove.new(getCell(), sq, getSprite(tile))
            pcall(function() S.stove:createContainersFromSpriteProperties() end)
            sq:AddSpecialObject(S.stove)
            if S.stove:getObjectIndex() < 0 then sq:AddTileObject(S.stove) end
        end)
        if S.stove then S.placed[#S.placed + 1] = S.stove end
    end
    check(S.stove ~= nil, "a range set down nearby", tostring(sq) .. " " .. tostring(tile))
end)
wait(1)

-- ================================================================== 1. what ZeD calls them, the station list
step(function()
    local kh = S.herb and ST.classify(S.herb, true)
    local kl = S.hide and ST.classify(S.hide, true)
    if MODON then
        check(S.herb and kh == nil, "mod on: ZeD calls the herb rack nothing (the mod's)", tostring(kh))
        check(S.hide and kl == nil, "mod on: ZeD calls the leather rack nothing (the mod's)", tostring(kl))
        check(S.herb and not H.listed(S.herb), "mod on: the Craft tab's station list leaves the herb rack out")
        check(S.hide and not H.listed(S.hide), "mod on: the Craft tab's station list leaves the leather rack out")
    else
        check(kh == "machine", "mod off: the herb rack is ZeD's machine", tostring(kh))
        check(kl == "machine", "mod off: the leather rack is ZeD's machine", tostring(kl))
        check(S.herb and H.listed(S.herb), "mod off: the Craft tab's station list shows the herb rack")
        check(S.hide and H.listed(S.hide), "mod off: the Craft tab's station list shows the leather rack")
    end
    check(S.kiln and ST.classify(S.kiln, true) == "bench", "the kiln is ZeD's bench")
    check(S.kiln and H.listed(S.kiln), "the Craft tab's station list shows the kiln")
    local names = {}
    for _, e in ipairs(ST.nearby(p, true) or {}) do names[#names + 1] = tostring(e.name) end
    say("NOTE station list: " .. table.concat(names, ", "))
end)

-- ================================================================== 2 and 3. each rack by right-click
local function rackByRightClick(key, label, give, hangAll)
    step(function()
        S.cur = S[key]
        S.opt = nil
        if not S.cur then return end
        RT.worldTab("loot")
        pcall(ST.unbind, p)
        H.rightClick(S.cur)
    end)
    wait(0.5)
    step(function()
        if not S.cur then return end
        S.opt = H.openOption(S.cur)
        check(S.opt ~= nil, label .. ": right-click shows the game's open option", S.opt and S.opt.name)
        if S.opt then say("NOTE " .. label .. "'s option: " .. tostring(S.opt.name)) end
    end)
    shotStep(key .. "_menu")
    step(function()
        if not S.opt then return end
        H.closeMenus()
        local ok, e = pcall(S.opt.onSelect, S.opt.target, S.opt.param1)
        if not ok then say("NOTE the option threw: " .. tostring(e)) end
    end)
    if MODON then
        waitFor(function() return not S.opt or H.modWin(S.cur) ~= nil end, 8, nil, function(ok)
            if not S.opt then return end
            local w = H.modWin(S.cur)
            S.panel = w and H.panelIn(w)
            check(ok and S.panel ~= nil, label .. ": pressed, the mod's window opens (its rack panel)", w and tostring(w.Type))
            check(not H.zedOnRack(S.cur), label .. ": ZeD's Craft tab is not bound to it")
        end)
        shotStep(key .. "_modwin")
        -- hang: Max then Hang on the item's row
        step(function()
            S.hung = nil
            if not S.panel then return end
            S.ft = give
            if not S.ft then
                -- the leather rack: the first thing its catalog takes
                local keys = {}
                for k in pairs(S.panel.catalog or {}) do keys[#keys + 1] = k end
                table.sort(keys)
                S.ft = keys[1]
                say("NOTE " .. label .. " takes: " .. table.concat(keys, ", "))
            end
            S.n0 = H.count(S.ft)
            for _ = 1, (hangAll and 2 or 1) do RT.give(S.ft) end
            pcall(function() S.panel.availableDirty = true; S.panel:refreshAvailable() end)
        end)
        wait(1)
        step(function()
            if not S.panel then return end
            S.nGiven = H.count(S.ft)
            local row = nil
            pcall(function() row = S.panel.availableList.byKey[S.ft] end)
            if not check(row ~= nil, label .. ": the mod's window lists the " .. tostring(S.ft) .. " carried") then return end
            if row.maximum then H.press(row.maximum) end
            S.hung = H.press(row.hang)
        end)
        waitFor(function() return not S.hung or (H.count(S.ft) < S.nGiven and H.queueEmpty() and H.onRack(S.panel) > 0) end, 30, nil, function(ok)
            if not S.hung then return end
            check(ok, label .. ": Max then Hang hangs it on the rack", S.nGiven .. " -> " .. H.count(S.ft) .. " carried, " .. H.onRack(S.panel) .. " on the rack")
        end)
        wait(1)
        shotStep(key .. "_hung")
        -- the mod's take of one (what a slot dragged out does), the herb rack only
        if hangAll then
            step(function()
                S.took = nil
                if not (S.hung and S.panel) then return end
                local recs = B42CDRH.Native.snapshot(S.panel.logic, S.panel.reverse)
                S.onR, S.inv1 = #recs, H.count(S.ft)
                if recs[1] then B42CDRH.Native.take(S.panel, { recs[1] }); S.took = true end
            end)
            waitFor(function() return not S.took or (H.count(S.ft) > S.inv1 and H.queueEmpty()) end, 30, nil, function(ok)
                if not S.took then return end
                check(ok, label .. ": the mod's take brings one back", S.inv1 .. " -> " .. H.count(S.ft) .. " carried, " .. H.onRack(S.panel) .. " on the rack")
            end)
            wait(1)
        end
        -- Take all
        step(function()
            S.tall = nil
            if not (S.hung and S.panel) then return end
            S.inv2 = H.count(S.ft)
            local en = S.panel.takeAll and S.panel.takeAll.enable
            if not check(en, label .. ": Take all is on while the rack holds something") then return end
            S.tall = H.press(S.panel.takeAll)
        end)
        waitFor(function() return not S.tall or (H.onRack(S.panel) == 0 and H.queueEmpty()) end, 30, nil, function(ok)
            if not S.tall then return end
            check(ok and H.count(S.ft) == S.nGiven, label .. ": Take all empties the rack, all of it back in the bags",
                S.inv2 .. " -> " .. H.count(S.ft) .. " carried (" .. S.nGiven .. " before Hang), " .. H.onRack(S.panel) .. " on the rack")
        end)
        step(function()
            local w = S.cur and H.modWin(S.cur)
            if w then pcall(function() w:close() end) end
            S.panel = nil
        end)
        wait(1)
    else
        waitFor(function() return not S.opt or H.zedOnRack(S.cur) end, 8, nil, function(ok)
            if not S.opt then return end
            check(ok, label .. ": pressed, ZeD's Craft tab opens on it (the mod off)")
        end)
        shotStep(key .. "_zed")
        step(function() H.closeGameStationWindows(); pcall(ST.unbind, p); RT.worldTab("loot") end)
        wait(0.5)
    end
end
rackByRightClick("herb", "herb rack", "Base.Basil", true)
rackByRightClick("hide", "leather rack", nil, false)

-- ================================================================== 4. the pad's A on a rack
step(function()
    S.padA = nil
    if not S.herb then return end
    RT.worldTab("loot")
    pcall(ST.unbind, p)
    local ok, e = pcall(ISButtonPrompt.openEntityUI, { player = pn }, S.herb)
    if not ok then say("NOTE openEntityUI threw: " .. tostring(e)) end
    S.padA = true
end)
waitFor(function() return not S.padA or (MODON and H.modWin(S.herb) ~= nil) or (not MODON and H.zedOnRack(S.herb)) end, 8, nil, function(ok)
    if not S.padA then return end
    if MODON then
        check(ok and not H.zedOnRack(S.herb), "the pad's A on the herb rack opens the mod's window")
    else
        check(ok, "the pad's A on the herb rack opens ZeD's Craft tab (the mod off)")
    end
end)
shotStep("padA")
step(function()
    local w = S.herb and H.modWin(S.herb)
    if w then pcall(function() w:close() end) end
    H.closeGameStationWindows(); pcall(ST.unbind, p); RT.worldTab("loot")
end)
wait(1)

-- ================================================================== the kiln and the range stay ZeD's
step(function()
    if not S.kiln then return end
    local ok, e = pcall(ISEntityUI.OpenWindow, p, S.kiln)
    if not ok then say("NOTE kiln OpenWindow: " .. tostring(e)) end
end)
waitFor(function() return not S.kiln or H.zedOnRack(S.kiln) end, 8, nil, function(ok)
    if not S.kiln then return end
    check(ok, "the kiln opens in ZeD's Craft tab")
end)
shotStep("kiln")
step(function()
    H.closeGameStationWindows(); pcall(ST.unbind, p); RT.worldTab("loot")
    if S.stove then pcall(function() ISTimedActionQueue.add(ISOvenUITimedAction:new(p, S.stove, nil)) end) end
end)
waitFor(function()
    if not S.stove then return true end
    local shown = false
    pcall(function() shown = ZeD.TwoWayFull.showingObj(pn, S.stove) and true or false end)
    return shown or H.zedOnRack(S.stove)
end, 10, nil, function(ok)
    if not S.stove then return end
    check(ok, "the range's settings open ZeD's stove (its face, or the Craft tab on it)")
end)
shotStep("oven")
step(function()
    pcall(function() if ZeD.TwoWayFull.showingObj(pn, S.stove) then ZeD.TwoWayFull.close(pn) end end)
    pcall(ST.unbind, p)
    RT.worldTab("loot")
end)
wait(0.5)

-- ================================================================== put back
step(function()
    H.closeMenus()
    for _, r in ipairs({ S.herb, S.hide }) do
        local w = r and H.modWin(r)
        if w then pcall(function() w:close() end) end
    end
    H.closeGameStationWindows()
    pcall(ST.unbind, p)
    RT.takeBack()
    for _, o in ipairs(S.built) do H.removeObj(o) end
    for _, o in ipairs(S.placed) do H.removeObj(o) end
    p:setX(S.hx); p:setY(S.hy); p:setLastX(S.hx); p:setLastY(S.hy)
    RT.worldTab("loot")
    check(H.count("Base.Basil") == S.basil0, "the basil carried is as before", S.basil0 .. " -> " .. H.count("Base.Basil"))
    local e = errs()
    check(e == 0, "no Lua error while it ran", e .. " errors")
    say(passes .. " passed, " .. fails .. " failed")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. passes)
    say("DONE")
end)

local function tick()
    local s = Q.list[Q.i]
    if not s then Events.OnTick.Remove(tick); return end
    local t = now()
    if s.k == "do" then
        local ok, e = pcall(s.fn); if not ok then fails = fails + 1; say("FAIL step " .. Q.i .. " threw: " .. tostring(e)) end
        Q.i = Q.i + 1
    elseif s.k == "wait" then
        s.t0 = s.t0 or t
        if t - s.t0 >= s.sec * 1000 then Q.i = Q.i + 1 end
    elseif s.k == "until" then
        s.t0 = s.t0 or t
        local ok, r = pcall(s.fn)
        local done = ok and r
        if done or t - s.t0 >= s.sec * 1000 then
            if s.after then local okA, eA = pcall(s.after, done and true or false); if not okA then fails = fails + 1; say("FAIL step " .. Q.i .. " threw: " .. tostring(eA)) end
            else check(done, s.label, (not done) and ("not within " .. s.sec .. " s") or nil) end
            Q.i = Q.i + 1
        end
    end
end
Events.OnTick.Add(tick)
say("armed")
