-- ZeDUI/tools/qa/keep_b.lua  (Dec 22 2026, QA): what is kept over a quit, the second start of two.
-- keep_a.lua gave everything ZeD keeps a value of its own and left the game by its own menu. This start looks for each of
-- them: in the save or the file it lives in, and where a player would see it. What must not come back (an open pop-out, a
-- search word, a question, a sort) is looked for as well. It puts nothing back: the game folder is a throwaway copy.
--   keep_b.txt: rt_kit.lua, this, both with noreset and no prelude: that one lays the windows out anew and pins them.
--   stage_branch_run.ps1 -Manifest keep_a.txt -Then keep_b.txt.
-- A part keep_a could not set is said here by name and passed over: it failed there. grep "ZEDQA keep_b".
if not RT then error("keep_b: rt_kit.lua first") end

local Q = RT.make("keep_b")
Q.maxMs = 300000
Q.maySkip = { "Own mark on an item", "A container's own name", "A car's own name", "Generator reach", "Loadout",
              "Map follows you as you walk", "Action bar filled red to green", "not set in the first start" }

local S = { p = RT.p, pn = RT.pn or 0, exp = {}, off = {} }
local H = {}
local X = {}

-- ===================================================================== helpers (the same block stands in keep_a.lua)
function H.md() return S.p:getModData() end
function H.has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end
function H.r2(v) return math.floor((tonumber(v) or 0) * 100 + 0.5) / 100 end
function H.scale() return (ZeD.T and ZeD.T.scale) or 1 end
function H.keep(k, v) S.exp[k] = tostring(v) end
-- a part of the script: its steps run until one of its needs is not met, so one part that fails does not stop the rest
function H.part(id, label)
    local P = { id = id, label = label }
    function P.stop(what, detail)
        S.off[id] = true
        Q.check(false, label .. ": " .. what, detail)
    end
    function P.need(ok, what, detail)
        if not ok then P.stop(what, detail) end
        return ok and true or false
    end
    -- the part's own check: done, and its value is in the save
    function P.done(ok, what, detail)
        if Q.check(ok, label .. ": " .. what, detail) then H.keep("ok_" .. id, 1) end
        return ok and true or false
    end
    -- this line of the mod (or this run) has no such thing: said by name here and in keep_b
    function P.skip(why)
        S.off[id] = true
        H.keep("skip_" .. id, why)
        Q.skip(label, why)
    end
    local function run(fn, a)
        local ok, e = pcall(fn, a)
        if not ok then P.stop("its step ran without an error", tostring(e)) end
    end
    local function off() return S.dead or S.off[id] end   -- (S.dead: the set-up did not stand, nothing below is judged)
    function P.step(n, fn) Q.step(n, function() if not off() then run(fn) end end) end
    function P.wait(n, max, cond, fn)
        Q.waitFor(n, max, function() return off() or cond() end, function(ok) if not off() then run(fn, ok) end end)
    end
    return P
end
-- the pointer: the game's own getMouseX, getMouseY and isMouseButtonDown answer for a stand-in while it is needed
-- (a script cannot move the real one). X.back() always follows, and once more in the put-back
X.real = { x = getMouseX, y = getMouseY, b = isMouseButtonDown }
function X.at(mx, my, down)
    X.mx, X.my, X.down = math.floor(mx), math.floor(my), down and true or false
    getMouseX = function() return X.mx end
    getMouseY = function() return X.my end
    isMouseButtonDown = function(b)
        if b == 0 then return X.down end
        return X.real.b(b)
    end
end
function X.back() getMouseX, getMouseY, isMouseButtonDown = X.real.x, X.real.y, X.real.b end
-- a zone's middle; a press and its release there through the panel's own mouse handlers
function H.mid(z) return z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2) end
function H.press(panel, z)
    local x, y = H.mid(z)
    panel:onMouseDown(x, y)
    panel:onMouseUp(x, y)
end
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
function H.zoneStarts(c, pre)
    for _, z in ipairs(c and c._hitZones or {}) do
        if type(z.id) == "string" and string.sub(z.id, 1, #pre) == pre then return z end
    end
    return nil
end
function H.by(list, f, v)
    for _, z in ipairs(list or {}) do if z[f] == v then return z end end
    return nil
end
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.wc() local w = RT.ww(); return w and w._mainContent end
-- a drawer that has stopped sliding on tab id (asked every frame): the same width ten times running
function H.settled(w, id)
    local e = (w and w._activeTab == id and w._drawerMode == "tab") and math.floor(w._drawerEffW or 0) or 0
    if e > 0 and e == S.setW and S.setId == id then S.setN = (S.setN or 0) + 1 else S.setN = 0 end
    S.setW, S.setId = e, id
    return S.setN >= 10
end
-- the right-click menu: ZeD's own over the game's
function H.ctxOpt(key)
    local o = nil
    local c = getPlayerContextMenu(S.pn)
    if c then o = c:getOptionFromName(ZeD.tr(key)) end
    return o
end
function H.closeMenu()
    local c = getPlayerContextMenu(S.pn)
    local m = c and c._zedMenu
    if m then m:close() end
    if c and c:isAnyVisible() then c:hideAndChildren() end
end
function H.same(a, b) return a == b or string.lower(tostring(a)) == string.lower(tostring(b)) end
-- the window box's menu: opened, each name picked in turn as its click does (a row, then a row of its submenu)
function H.winMenu(win, names)
    if not win then return false, "no window" end
    win:openWindowMenu()
    local m = ZeD.WindowMenu and ZeD.WindowMenu.current
    if not (m and m._levels) then return false, "the menu did not open" end
    for depth, nm in ipairs(names) do
        local lv, ri = m._levels[depth], nil
        for k, r in ipairs(lv and lv.rows or {}) do if r.def and not ri and H.same(r.def.name, nm) then ri = k end end
        if not ri then
            m:close()
            return false, "no row " .. tostring(nm)
        end
        lv.sel = ri
        m:confirm(depth)
    end
    if ZeD.WindowMenu.current then ZeD.WindowMenu.current:close() end
    return true, "picked"
end
-- an item's row in a list, scrolled to: a condition for a wait (S.seekPos is nil at its start)
function H.rowAt(c, item)
    local z = H.zone(c, item)
    if not z then return nil end
    local x = z.x + math.floor(z.w / 2)
    for _, f in ipairs({ 0.5, 0.3, 0.7, 0.15, 0.85 }) do
        local y = z.y + math.floor(z.h * f)
        local hz = c:hitZoneAt(x, y)
        if hz ~= nil and hz.id == item then return x, y end
    end
    return nil
end
function H.seek(c, item)
    if H.rowAt(c, item) then return true end
    local sc = c and c._scroll
    if sc then
        S.seekPos = (S.seekPos or -0.1) + 0.1
        if S.seekPos > 1.001 then S.seekPos = 0 end
        sc:setScrollPos(S.seekPos)
    end
    return false
end
function H.rgb(c) return H.r2(c.r) .. " " .. H.r2(c.g) .. " " .. H.r2(c.b) end
-- the words a panel draws, listened to for a while: L = H.hear(panel) ... H.hush(L); L.s the words. L.acc and L.base:
-- the accent and the window color in force at its first word (a window with its own accent has them only as it draws)
function H.hear(el)
    local L = { el = el, s = {}, was = {} }
    if ZeD.DrawTape then ZeD.DrawTape.off = true end   -- (1.2 plays kept drawing back: all of it drawn for real meanwhile)
    for _, k in ipairs({ "drawText", "drawTextRight", "drawTextCentre" }) do
        local base = el[k]
        L.was[k] = base
        el[k] = function(self, text, ...)
            L.s[#L.s + 1] = tostring(text)
            if not L.acc then L.acc, L.base = H.rgb(ZeD.T.accent), H.rgb(ZeD.T.base) end
            return base(self, text, ...)
        end
    end
    return L
end
function H.hush(L)
    if ZeD.DrawTape then ZeD.DrawTape.off = false end
    if not L then return end
    for k, f in pairs(L.was) do L.el[k] = f end
end
function H.heard(L, words)
    for _, t in ipairs(L and L.s or {}) do if string.find(t, words, 1, true) then return true end end
    return false
end
-- the pause menu up or down, as Escape does
function H.menuUp() return MainScreen.instance ~= nil and MainScreen.instance:isVisible() end
function H.toggleMenu() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
function H.spec(win, id) return H.by(win and win._specs, "id", id) end
-- a line of a file ZeD writes that starts with these words; and one of the game's own two (its settings of mods, its keys)
function H.fileLine(name, start)
    local r = ZeD.Compat.fileReader(name)
    local got = nil
    local l = r and r:readLine()
    while l do
        if not got and string.sub(l, 1, #start) == start then got = l end
        l = r:readLine()
    end
    if r then r:close() end
    return got
end
function H.gameLine(file, start)
    if not file:exists() then return nil end
    local all = file:lines()
    for i = 0, all:size() - 1 do
        local l = tostring(all:get(i))
        if string.sub(l, 1, #start) == start then return l end
    end
    return nil
end
function H.dict()
    local o = PZAPI.ModOptions:getOptions("ZeD_UI")
    return (o and o.dict) or {}
end

-- what the first start wrote down: E(k) as words, N(k) as a number
local function E(k) return S.exp[k] end
local function N(k) return tonumber(S.exp[k] or "") end
-- a part of keep_a's: looked at here only when it was done there
function H.was(id, label)
    local P = H.part(id, label)
    Q.step(1, function()
        if S.dead then return end
        if E("skip_" .. id) then S.off[id] = true; Q.skip(label, E("skip_" .. id))
        elseif not E("ok_" .. id) then S.off[id] = true; Q.skip("not set in the first start: " .. label, "keep_a failed on it") end
    end)
    return P
end
function H.near2(a, b) return a ~= nil and b ~= nil and math.abs(a - b) <= 0.02 end
local function plain(n, fn) Q.step(n, function() if not S.dead then fn() end end) end

-- ===================================================================== set-up
Q.step(10, function()
    S.p = getPlayer()
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    S.p:setGodMod(true)
    local r = getFileReader("zedqa_keep_expect.txt", false)
    local n = 0
    local l = r and r:readLine()
    while l do
        local k, v = string.match(l, "^([^=]+)=(.*)$")
        if k then S.exp[k] = v; n = n + 1 end
        l = r:readLine()
    end
    if r then r:close() end
    local inSave = H.md().ZeDQA_keep
    -- catches: a second start on another save, or after no first start
    S.dead = not Q.check(n > 20 and inSave ~= nil and inSave.run == E("run"), "set-up: the first start's list is there and the save is the same one",
        n .. " lines, run " .. tostring(E("run")) .. " and " .. tostring(inSave and inSave.run))
end)

-- ===================================================================== 1. before anything is opened: what must not come back
plain(5, function()
    local k = ZeD.KeyboardMap.windows and ZeD.KeyboardMap.windows[S.pn]
    -- catches: a pop-out, a question or a map of the keys that opens by itself with the save
    Q.check(ZeD.TwoWayFull.get(S.pn) == nil and not (k and k:isReallyVisible()),
        "not back: the radio's face and the Keyboard map are not on the screen", "left up at the quit: " .. tostring(E("left_up")))
    RT.pairOpen()
end)
Q.waitFor(10, 900, function() return S.dead or (RT.isOpen() and RT.cw() ~= nil and RT.ww() ~= nil and RT.ww()._activeTab ~= nil) end, function(ok)
    if S.dead then return end
    S.dead = not Q.check(ok, "set-up: the Character and World windows open")
end)

-- ===================================================================== 2. the windows
function H.place(w)
    local sc = H.scale()
    return { x = H.r2(w:getX() / sc), y = H.r2(w:getY() / sc), w = H.r2(w:getWidth() / sc), h = H.r2(w:getHeight() / sc) }
end
function H.at(a) return tostring(a.x) .. "," .. tostring(a.y) .. " " .. tostring(a.w) .. " by " .. tostring(a.h) end
function H.still(w)
    local at = nil
    if w and w._activeTab == "loot" and math.floor(w._drawerEffW or 0) == 0 and not w.windowShaded and not w._rolled then
        at = tostring(w) .. math.floor(w:getX()) .. "," .. math.floor(w:getY()) .. "," .. math.floor(w:getWidth()) .. "," .. math.floor(w:getHeight())
    end
    if at ~= nil and at == S.stAt then S.stN = (S.stN or 0) + 1 else S.stN = 0 end
    S.stAt = at
    return S.stN >= 10
end
function H.partTabs()
    plain(30, function()
        -- catches: the Character window that opens on another tab than it was left on
        Q.check(RT.cw()._activeTab == E("char_tab"), "Character window: it opens on the tab it was left on", tostring(E("char_tab")) .. " -> " .. tostring(RT.cw()._activeTab))
        -- (the World window opens on Loot; said, not judged: the director has not ruled on it, c43-B4)
        Q.say("note: the World window was left on " .. tostring(E("world_tab")) .. " and opens on " .. tostring(RT.ww()._activeTab))
        -- catches: the question before a delete that is back with the save
        Q.check(RT.cw()._journalAsk == nil, "not back: the question before an entry of the log is deleted")
    end)
    local U = H.was("pins", "Window pins")
    U.step(2, function()
        local t = H.md().ZeD_WinPinned or {}
        local w, c, HV = RT.ww(), RT.cw(), ZeD.Halves
        -- catches: pins that go back to their default, or the two windows' pins changed about
        Q.check(t.worldInv == false and t.worldTabs == false and not HV.isPinned(w, "inv") and not HV.isPinned(w, "drawer") and HV.isPinned(c, "inv") and HV.isPinned(c, "drawer"),
            "Window pins: the World window is unpinned as it was left, the Character window is pinned",
            "World " .. tostring(t.worldInv) .. " and " .. tostring(t.worldTabs) .. ", Character " .. tostring(t.charInv) .. " and " .. tostring(t.charTabs))
    end)
    -- (held open for the rest: what is unpinned rolls up two seconds after the pointer left)
    plain(3, function()
        RT.ww()._outSince = getTimestampMs() + 900000
        RT.charTab("loot")
        RT.worldTab("loot")
    end)
    for _, one in ipairs({ { "char", "Character window", RT.cw, { "x", "y", "w", "h" } }, { "world", "World window", RT.ww, { "x", "y", "h" } } }) do
        local P = H.was(one[1], one[2])
        P.wait(10, 900, function() return H.still(one[3]()) end, function(ok)
            local p = H.place(one[3]())
            local good = ok
            for _, k in ipairs(one[4]) do if math.abs((N(one[1] .. "_" .. k) or -9999) - p[k]) * H.scale() > 3 then good = false end end
            -- catches: a window that comes back at another place or size than it was left in
            Q.check(good, one[2] .. ": it is back where it was left, in its size",
                "left " .. H.at({ x = E(one[1] .. "_x"), y = E(one[1] .. "_y"), w = E(one[1] .. "_w"), h = E(one[1] .. "_h") }) .. ", now " .. H.at(p))
        end)
    end
    local A = H.was("savepos", "Saved position of a window")
    A.step(3, function()
        local ok, why = H.winMenu(RT.cw(), { ZeD.tr("UI_ZeD_WinMenu_GoSaved") })
        A.need(ok, "the window's menu has the way back to it", why)
    end)
    A.wait(10, 400, function() return H.still(RT.cw()) end, function()
        local p = H.place(RT.cw())
        -- catches: a saved place that is gone with the game, or another one
        -- (its right edge: a window opens with its list narrow enough for a full card beside it, and the right edge stays)
        Q.check(math.abs(p.x + p.w - (N("saved_r") or -999)) * H.scale() <= 3 and math.abs(p.y - (N("saved_y") or -999)) * H.scale() <= 3,
            "Saved position of a window: its line in the window's menu takes it there", "saved with its right edge at " .. tostring(E("saved_r")) .. "," .. tostring(E("saved_y")) .. ", now " .. H.at(p))
    end)
end
H.partTabs()

-- ===================================================================== 3. the settings, and what they look like
function H.partSettings()
    for _, one in ipairs({ { "baseTheme", "Theme" }, { "textSize", "Text size" }, { "listColWt", "List column for weight" }, { "nearbyLoot", "Nearby loot as one list" },
        { "accentColor", "Accent color" }, { "charAccent", "Character window's own accent" }, { "equipView", "Equip tab as a figure" },
        { "watchPlace", "Watch in the screen's corner" }, { "moodlePlace", "Moodles at another place" }, { "wornInList", "Worn and held things in the list" },
        { "menuGuess", "Menu opens on its best guess" }, { "contextStyle", "Right-click menu's style" }, { "hudSee", "See-through for the HUD" },
        { "hudFade", "HUD fades when left alone" }, { "hintStrip", "Hint strip" }, { "uiSounds", "Interface sounds" }, { "statusColors", "Status colors" },
        { "mapFollow", "Map follows you as you walk" }, { "barFill", "Action bar filled red to green" } }) do
        local P = H.was("set_" .. one[1], one[2])
        P.step(1, function()
            local o = H.dict()[one[1]]
            local v = o and o:getValue()
            -- catches: a setting that is back at its default, or at another value, in the next start
            Q.check(v ~= nil and v == N("set_" .. one[1]), one[2] .. ": the pick is still on", tostring(E("set_" .. one[1])) .. " -> " .. tostring(v))
        end)
    end
    local C = H.was("see", "See-through")
    C.step(1, function()
        local o = H.dict()[E("see_id")]
        -- catches: a theme's own see-through that goes back with the game
        Q.check(o ~= nil and o:getValue() == N("set_" .. E("see_id")), "See-through: the theme's own pick is still on", tostring(E("see_id")) .. " " .. tostring(o and o:getValue()))
    end)
    local K = H.was("look", "Look of the two windows")
    K.step(6, function() S.L1, S.L2 = H.hear(RT.cw()), H.hear(RT.ww()) end)
    K.step(6, function()
        H.hush(S.L1)
        H.hush(S.L2)
        local l = { char = S.L1.acc, world = S.L2.acc, base = S.L2.base, size = H.r2(ZeD.T.scale / ZeD.T.root) }
        S.L1, S.L2 = nil, nil
        -- catches: picks that are kept but not drawn: the default theme, accent or letters after a new start
        Q.check(l.char == E("look_char") and l.world == E("look_world") and l.base == E("look_base") and H.near2(l.size, N("look_size")),
            "Look of the two windows: theme, accents and text size are drawn as they were",
            "Character " .. tostring(E("look_char")) .. " -> " .. tostring(l.char) .. ", World " .. tostring(E("look_world")) .. " -> " .. tostring(l.world)
            .. ", window " .. tostring(E("look_base")) .. " -> " .. tostring(l.base) .. ", letters " .. tostring(E("look_size")) .. " -> " .. tostring(l.size))
    end)
    Q.step(1, function()
        if S.L1 then H.hush(S.L1) end
        if S.L2 then H.hush(S.L2) end
        S.L1, S.L2 = nil, nil
    end)
end
H.partSettings()

-- ===================================================================== 4. the lists: filter, sort, mark, pin, crate, fold
function H.titleWords()
    local all = {}
    local w = RT.cw()
    for _, st in ipairs(w and w.titleStats or {}) do all[#all + 1] = tostring(st.text or "") end
    return table.concat(all, ", ")
end
function H.crate()
    local x, y, z = string.match(E("crate") or "", "^(%-?%d+),(%-?%d+),(%-?%d+)$")
    local sq = x and getCell():getGridSquare(tonumber(x), tonumber(y), tonumber(z))
    for i = 0, (sq and sq:getObjects():size() or 0) - 1 do
        local o = sq:getObjects():get(i)
        local c = o:getContainer()
        if c and c:getFirstType("Saucepan") then return c end
    end
    return nil
end
function H.partLists()
    local F = H.was("filter", "Filter on a container")
    F.wait(10, 600, function() local c = H.cc(); return c ~= nil and c._inventory == S.p:getInventory() and c._fres ~= nil and c._fres.ql ~= nil end, function(ok)
        local c = H.cc()
        local fl = c and c._zedFilter
        -- catches: a filter that is kept but not on, or a list narrowed with no box to say why
        Q.check(ok and c._fres.ql == E("filter") and fl ~= nil and fl.open == true and fl.field ~= nil and fl.field:isReallyVisible(),
            "Filter on a container: the inventory opens with it on, and its box says so",
            tostring(E("filter")) .. " -> " .. tostring(c and c._fres and c._fres.ql) .. ", box open " .. tostring(fl and fl.open))
    end)
    F.step(2, function()
        local c = H.cc()
        local z = c._zedFilter and c._zedFilter.open and H.zoneStarts(c, "view:filter:")
        if z then H.press(c, z) end   -- (cleared, so that the rows below are there)
    end)
    plain(8, function()
        local c = H.cc()
        -- catches: a list still turned over after a new start
        Q.check(c ~= nil and not (c._sortCol == "name" and c._sortAsc == false), "not back: the inventory list turned over by its heading", tostring(c and c._sortCol) .. " " .. tostring(c and c._sortAsc))
    end)
    local M = H.was("mark", "Own mark on an item")
    M.step(2, function()
        local all, any = S.p:getInventory():getAllTypeRecurse(E("hammer")), false
        for i = 0, all:size() - 1 do if ZeD.ItemMarks.state(S.p, all:get(i)).mine then any = true end end
        -- catches: a player's own mark that is gone with the game
        Q.check(any, "Own mark on an item: it is still on", tostring(E("hammer")) .. ", " .. all:size() .. " held")
    end)
    local I = H.was("pin", "Item pinned to the title bar")
    I.wait(2, 300, function() return string.find(H.titleWords(), string.sub(E("pin_name"), 1, 4), 1, true) ~= nil end, function(ok)
        -- catches: a pin that is gone, or one that points at nothing because the thing's number changed
        Q.check(ok, "Item pinned to the title bar: it is still there", tostring(E("pin_name")) .. " | " .. H.titleWords())
    end)
    local G = H.was("grid", "Grid view of a container")
    G.step(5, function()
        S.crate = H.crate()
        if G.need(S.crate ~= nil, "the crate is where it stood", tostring(E("crate"))) then ZeD_WorldWindow.selectContainer(S.crate, 200, S.pn) end
    end)
    G.wait(10, 900, function() local c = H.wc(); return c ~= nil and c._inventory == S.crate and #(c._flatItems or {}) > 0 end, function(ok)
        local key = ZeD.InventoryRenderer.containerKey(S.crate, S.p)
        local st = H.md().ZeD_GridViews or {}
        local grid = H.wc() ~= nil and H.wc()._gridCell ~= nil
        -- catches: a crate shown the other way after a new start
        Q.check(ok and grid == (N("grid") == 1), "Grid view of a container: the crate is shown as it was", (N("grid") == 1 and "grid" or "list") .. " -> " .. (grid and "grid" or "list") .. ", kept " .. tostring(key and st[key]))
    end)
    local C = H.was("cname", "A container's own name")
    C.step(3, function()
        local w, shown = RT.ww(), nil
        S.crate = S.crate or H.crate()
        for _, e in pairs(w and w._containers or {}) do if type(e) == "table" and e.inventory == S.crate then shown = e.name end end
        -- catches: the crate's own name gone, or kept and not shown
        Q.check(S.crate ~= nil and S.crate:getCustomName() == E("crate_name") and shown == E("crate_name"), "A container's own name: it is kept and shown",
            tostring(E("crate_name")) .. " -> " .. tostring(S.crate and S.crate:getCustomName()) .. " | shown " .. tostring(shown))
    end)
    local O = H.was("fold", "Folded section on an item's card")
    O.step(3, function()
        S.jacket = S.p:getInventory():getFirstTypeRecurse(E("jacket"))
        O.need(S.jacket ~= nil, "the jacket is still in the inventory")
        S.seekPos = nil
    end)
    O.wait(15, 600, function() local c = H.cc(); return c ~= nil and c._inventory == S.p:getInventory() and H.zone(c, "hdr:name") ~= nil and H.seek(c, S.jacket) end, function(ok)
        local c = H.cc()
        local x, y = H.rowAt(c, S.jacket)
        if not O.need(ok and x ~= nil, "the jacket has its row in the inventory list") then return end
        c._zedLastClick = nil
        c:onMouseDown(x, y)
        c:onMouseUp(x, y)
    end)
    local function card()
        local w = RT.cw()
        local c = w and w._itemCard
        return (w and w._drawerItem == S.jacket and c and c.item == S.jacket and c:isReallyVisible() and c._foldStates) and c or nil
    end
    O.wait(12, 900, function() return card() ~= nil end, function(ok)
        local c = card()
        local now = c and c._foldStates[E("fold_key")]
        -- catches: a section that is folded the other way after a new start
        Q.check(ok and (now and true or false) == (N("fold_open") == 1), "Folded section on an item's card: it is as it was left", tostring(E("fold_key")) .. " " .. tostring(E("fold_open")) .. " -> " .. tostring(now))
    end)
end
H.partLists()

-- ===================================================================== 5. the log, the map, the recipes, the dish
function H.partPages()
    local J = H.was("journal", "Journal entry with a tag")
    J.step(3, function() RT.charTab("journal"); ZeD.JournalTab.setPage(RT.cw(), 1) end)
    J.wait(10, 900, function() return H.settled(RT.cw(), "journal") end, function() S.L1 = H.hear(RT.cw()._drawerPanel) end)
    J.step(10, function()
        local L = S.L1
        S.L1 = nil
        H.hush(L)
        local e = ((H.md().ZeD_Journal or {}).entries or {})[1] or {}
        local shown = H.heard(L, string.sub(E("journal_text"), 1, 11))
        -- catches: an entry that is lost, that lost its tag, or that is kept and not shown
        Q.check(e.text == E("journal_text") and H.has(e.tags, E("journal_tag")) and shown, "Journal entry with a tag: it is in the log, with its tag, and on the page", tostring(e.text) .. " | shown " .. tostring(shown))
    end)
    local Y = H.was("mapstyle", "Map style")
    Y.step(3, function() RT.worldTab("maps") end)
    Y.wait(15, 1200, function()
        local w = RT.ww()
        local m = w and w._worldMapPanel
        return m ~= nil and m:isReallyVisible() and not m._styleWanted and not w._mapBlocked and H.settled(w, "maps")
    end, function(ok)
        local w = RT.ww()
        local st = w._worldMapPanel and w._worldMapPanel.style
        -- catches: a map that is back in its first look
        Q.check(ok and st == E("map_style"), "Map style: the map is drawn in the look that was picked", tostring(E("map_style")) .. " -> " .. tostring(st))
        -- catches: a tool still in hand after a new start: the first press on the map would leave a note
        Q.check(w._mapActiveTool == nil, "not back: the map's note in hand", tostring(w._mapActiveTool))
    end)
    local T = H.was("mapnote", "Map note")
    T.step(3, function()
        local s = ZeD.MapNotes.findByText(E("note_text"))
        -- catches: a note that is lost, or that stands somewhere else
        Q.check(s ~= nil and math.abs(s:getWorldX() - N("note_x")) < 1.5 and math.abs(s:getWorldY() - N("note_y")) < 1.5, "Map note: it is where it was put", tostring(E("note_text")) .. " at " .. tostring(s and H.r2(s:getWorldX())))
    end)
    local R = H.was("mappin", "Stamp pinned to the map's header")
    R.step(1, function()
        -- catches: a pinned stamp that is gone from the header with the game
        Q.check(H.has(H.md().ZeD_MapPinnedIcons, E("map_pin")), "Stamp pinned to the map's header: it is still pinned", tostring(E("map_pin")))
    end)
    local M = H.was("stamp", "Map stamp in its ink")
    M.step(1, function()
        local api, s = ZeD.MapNotes.api(), nil
        for i = 0, (api and api:getSymbolCount() or 0) - 1 do
            local o = api:getSymbolByIndex(i)
            if ZeD.MapNotes.isMark(o) and o:isTexture() and o:getSymbolID() == E("stamp_id")
                and math.abs(o:getWorldX() - N("stamp_x")) < 1.5 and math.abs(o:getWorldY() - N("stamp_y")) < 1.5 then s = o end
        end
        local ink = s and ZeD.MapNotes.inkOf(s)
        -- catches: a stamp that is lost, or back in another pen's color
        Q.check(s ~= nil and ink == N("stamp_ink"), "Map stamp in its ink: it is where it was put, in its color", tostring(E("stamp_ink")) .. " -> " .. tostring(ink))
    end)
    local C = H.was("craftpin", "Pinned recipe")
    C.step(3, function() RT.worldTab("craft") end)
    C.wait(10, 900, function() return RT.ww()._craftState ~= nil and H.settled(RT.ww(), "craft") end, function(ok)
        local w = RT.ww()
        -- catches: a pin that is gone, or kept and not read when the tab opens
        Q.check(ok and H.has(w._craftPins, E("craft_pin")), "Pinned recipe: it is still pinned", tostring(E("craft_pin")))
        local s = w._craftState and w._craftState.search
        -- catches: a list of recipes that is short after a new start because of a word nobody sees anymore
        Q.check(ok and (s == nil or s == ""), "not back: the word in the Craft tab's search box", tostring(s))
    end)
    local D = H.was("dish", "Saved dish")
    D.step(4, function()
        local s = RT.cw()._cook
        if s then s.scanAt, s.visAt, s.ingCache = -1, nil, nil end
        RT.worldTab("loot")
    end)
    D.wait(10, 900, function() return RT.charTab("cooking") and H.settled(RT.cw(), "cooking") and RT.cw()._cook ~= nil end, function(ok)
        local d = (H.md().ZeD_CookDishes or {})[1]
        local it = d and d.items and d.items[1]
        -- catches: a saved dish that is lost, or that lost what goes in it
        Q.check(ok and d ~= nil and d.dish == E("dish") and it ~= nil and it.ft == E("dish_ft"), "Saved dish: it is kept with what goes in it, and the Cooking tab opens",
            tostring(d and d.dish) .. ": " .. tostring(it and it.ft) .. ", tab " .. tostring(RT.cw()._activeTab))
    end)
    local L = H.was("loadout", "Loadout")
    L.step(1, function()
        local l = ZeD.Lists.get(S.p, E("list_id"))
        -- catches: a list that is gone, or back empty
        Q.check(l ~= nil and l.name == E("list_name") and #l.lines == 1, "Loadout: it is still there with its line", tostring(l and l.name))
    end)
end
H.partPages()

-- ===================================================================== 6. what pops out, each at its place
function H.stands(P, v, field)
    local kp, sc = H.md()[field], H.scale()
    local x, y = N(P.id .. "_x") or -999, N(P.id .. "_y") or -999
    -- catches: a pop-out that opens at its first place again
    Q.check(v ~= nil and kp ~= nil and math.abs(kp.x - x) * sc <= 3 and math.abs(kp.y - y) * sc <= 3 and math.abs(v:getX() - x * sc) <= 3 and math.abs(v:getY() - y * sc) <= 3,
        P.label .. ": it opens where it was dragged", "kept " .. x .. "," .. y .. ", stands at " .. tostring(v and H.r2(v:getX() / sc)) .. "," .. tostring(v and H.r2(v:getY() / sc)))
end
function H.box(kind)
    local hud = ZeD.Belt.getHUD(S.pn)
    return hud, H.by(hud and hud._boxes, "kind", kind)
end
function H.partPops()
    local W = H.was("watch", "Watch popped out")
    W.step(3, function() ZeD.Settings.watchPlaceOption:setValue(1) end)   -- (its pick is read above; on the belt it can be pressed)
    W.wait(30, 900, function() local _, b = H.box("watch"); return b ~= nil and (b.w or 0) > 0 end, function(ok)
        if not W.need(ok, "the belt shows the worn watch") then return end
        local hud, b = H.box("watch")
        local x, y = H.mid(b)
        hud:onMouseDown(x, y)
        hud:onMouseUp(x, y)
    end)
    local function up()
        local i = ZeD.Watch.getInstance()
        return (i and i._popped and i:getWidth() > 10) and i or nil
    end
    W.wait(15, 300, function() return up() ~= nil end, function() H.stands(W, up(), "ZeD_WatchPop") end)
    local R = H.was("radio", "Radio popped out")
    R.step(3, function() if S.p:getPrimaryHandItem() == nil then S.p:setPrimaryHandItem(S.p:getInventory():getFirstTypeRecurse("Base.RadioRed")) end end)
    R.wait(5, 900, function()
        local w = RT.cw()
        return RT.charTab("radio") and w._radioTw ~= nil and w._radioFullZone ~= nil and H.settled(w, "radio")
    end, function(ok)
        if R.need(ok, "the Radio tab opens for the radio in hand") then H.press(RT.cw()._drawerPanel, RT.cw()._radioFullZone) end
    end)
    R.wait(15, 300, function() local v = ZeD.TwoWayFull.get(S.pn); return v ~= nil and v:getWidth() > 10 end, function()
        H.stands(R, ZeD.TwoWayFull.get(S.pn), "ZeD_TwoWayFull")
        ZeD.TwoWayFull.close(S.pn)
    end)
    local B = H.was("bag", "Belt bag button")
    B.step(2, function()
        local id = ZeD.Belt.bagChosen(S.p, S.pn).id
        -- catches: a button that is back at its first bag, or a number that no longer fits the bag
        Q.check(id == N("bag_id"), "Belt bag button: the bag that was picked is still the button's", tostring(E("bag_id")) .. " -> " .. tostring(id) .. " " .. tostring(ZeD.Belt.bagWords(S.pn)))
    end)
    local G = H.was("gen", "Generator reach")
    G.step(1, function()
        -- catches: an outline that is on the ground again after a new start
        Q.check(ZeD.ObjectCardPower.reachOff(S.p) == true, "Generator reach: the outline is still off")
    end)
end
H.partPops()

-- ===================================================================== 7. the car
function H.dash() return ZeD.Dashboard.getInstance(S.pn) end
function H.dashSt() local d = H.dash(); return (d and d.vehicle == S.car and d._st) or {} end
function H.noCar() for _, id in ipairs({ "ash", "trip", "odo", "seat", "carname" }) do S.off[id] = true end end
function H.partCar()
    local C = H.was("car", "Car with its dash")
    C.step(5, function()
        local it = getCell():getVehicles():iterator()   -- (a set: it has no get)
        while it:hasNext() do
            local v = it:next()
            if v:getKeyId() == N("car_key") then S.car = v end
        end
        if not C.need(S.car ~= nil, "the car is still there", tostring(E("car_at"))) then H.noCar(); return end
        -- (beside the car first: a far one is never entered)
        S.p:setX(S.car:getX() + 2); S.p:setY(S.car:getY()); S.p:setLastX(S.p:getX()); S.p:setLastY(S.p:getY())
    end)
    C.step(30, function()
        S.car:enter(0, S.p)
        triggerEvent("OnEnterVehicle", S.p)
    end)
    C.wait(10, 1200, function() return H.dashSt().odo ~= nil end, function(ok)
        if not C.need(ok, "its dash shows with the character at the wheel", "in the car " .. tostring(S.p:getVehicle() == S.car)) then H.noCar() end
    end)
    local A = H.was("ash", "Car ash tray")
    A.step(8, function()
        -- catches: a tray that shuts with the game
        Q.check((H.dashSt().ashIsOpen and 1 or 0) == N("ash"), "Car ash tray: it is as it was left", tostring(E("ash")) .. " -> " .. tostring(H.dashSt().ashIsOpen))
    end)
    local O = H.was("odo", "Car mileage")
    O.step(1, function()
        local o = H.dashSt().odo
        -- catches: a car whose miles are made up anew with each start
        Q.check(o ~= nil and o >= N("odo") - 0.02 and o < N("odo") + 1, "Car mileage: it goes on from where it was", tostring(E("odo")) .. " -> " .. tostring(o and H.r2(o)))
    end)
    local T = H.was("trip", "Car trip switch")
    T.step(1, function()
        -- catches: a window that is back on the odometer (its words are lit with the key on only, so the switch is asked)
        Q.check(H.dashSt().odoTrip == true, "Car trip switch: the window still shows the trip", tostring(H.dashSt().odoTrip))
    end)
    local V = H.was("carname", "A car's own name")
    V.step(1, function()
        -- catches: a car that has lost the name he gave it
        Q.check(ZeD.Names.car(S.car) == E("car_name"), "A car's own name: it is kept", tostring(E("car_name")) .. " -> " .. tostring(ZeD.Names.car(S.car)))
    end)
    local W = H.was("seat", "Seat chooser")
    W.step(10, function() ISVehicleMenu.onShowSeatUI(S.p, S.car) end)
    W.wait(15, 300, function() local v = ZeD.Seats.getPopout(S.pn); return v ~= nil and v:isReallyVisible() and v:getWidth() > 10 end, function()
        local v = ZeD.Seats.getPopout(S.pn)
        H.stands(W, v, "ZeD_SeatPopout")
        if v then v:close() end
    end)
    plain(5, function()
        if S.car and S.p:getVehicle() then
            S.car:exit(S.p)
            triggerEvent("OnExitVehicle", S.p)
        end
    end)
end
H.partCar()

-- ===================================================================== 8. what is kept outside the save, and the world's own
function H.partFiles()
    local M = H.was("msg", "Messages, Pop-ups on for a mod")
    M.step(3, function()
        -- catches: a tick that is written down and not read back
        Q.check(ZeD.Messages.popupsFor(E("msg_mod")) == true, "Messages, Pop-ups on for a mod: the tick is still on", tostring(E("msg_mod")))
    end)
    local C = H.was("chord", "Quick chord")
    C.step(1, function()
        local got, words = ZeD.QuickChords.get("LB+A")
        local word = words and words[#words]
        -- catches: a chord that is back at its first use
        Q.check(got == E("chord_path") and tostring(word) == E("chord_word"), "Quick chord: LB and A still does what was put there",
            tostring(E("chord_path")) .. " " .. tostring(E("chord_word")) .. " -> " .. tostring(got) .. " " .. tostring(word))
    end)
    local K = H.was("key", "Key set on the Keyboard map")
    K.step(1, function()
        local now = getCore():getKey(E("key_name"))
        -- catches: a key that is in force until the quit only
        Q.check(now == N("key_code"), "Key set on the Keyboard map: it is still the action's", tostring(E("key_code")) .. " -> " .. tostring(now))
    end)
    local B = H.was("sandbox", "Sandbox option changed in the game")
    B.step(1, function()
        local now = tostring(getSandboxOptions():getOptionByName("FireSpread"):getValueAsString())
        local has = false
        for _, one in ipairs(ModData.getOrCreate("ZeD_SandboxHistory").entries or {}) do
            for _, r in ipairs(one.rows or {}) do if r.n == "FireSpread" and tostring(r.to) == E("fire_spread") then has = true end end
        end
        -- catches: a change that is in the world until the quit and gone after it, or one that is no longer in the history
        Q.check(now == E("fire_spread") and has, "Sandbox option changed in the game: it is still set, and in the history",
            tostring(E("fire_was")) .. " -> " .. tostring(E("fire_spread")) .. ", now " .. now .. ", in the history " .. tostring(has))
    end)
end
H.partFiles()

Q.mark()
Q.step(1, function() X.back() end)
Q.start()
