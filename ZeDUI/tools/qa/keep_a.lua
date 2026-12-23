-- ZeDUI/tools/qa/keep_a.lua  (Dec 22 2026, QA): what is kept over a quit, the first start of two.
-- Everything ZeD keeps gets a value here that is neither its default nor what was there, by the press a player makes;
-- the runner then quits by the game's own menu, which saves. keep_b.lua runs in the next start on the same save and
-- looks for each of them where a player would see it. What must not come back (a window left open, a search word, a
-- question, a sort) is left up on purpose at the end. Takes the place of the older zedqa_reload_a and _b (removed Dec 22 2026).
--   keep_a.txt: zedqa_prelude.lua, rt_kit.lua, this. stage_branch_run.ps1 -Manifest keep_a.txt -Then keep_b.txt.
--   Between the two the runner leaves the game folder as it is (ZEDQA_LEAVE, set by -Then).
-- The values go to keep_b in Lua/zedqa_keep_expect.txt (key=value) and, the same, in the save (the character's
-- ZeDQA_keep), with one number for the run: keep_b tells by it whether ZeD's own files came along.
-- Nothing is put back: the save is a copy of the test save made for this run. grep "ZEDQA keep_a".
if not RT then error("keep_a: rt_kit.lua first") end

local Q = RT.make("keep_a")
Q.maxMs = 345000
-- (what came with 1.2, and the Loadouts add-on, which QA's run may not have on)
Q.maySkip = { "Own mark on an item", "A container's own name", "A car's own name", "Generator reach", "Loadout",
              "Map follows you as you walk", "Action bar filled red to green" }

local S = { p = RT.p, pn = RT.pn or 0, exp = {}, off = {}, run = nil }
local H = {}        -- the helpers, and each part as a function
local X = {}        -- the pointer's stand-in

-- ===================================================================== helpers (the same block stands in keep_b.lua)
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
-- the player's own things: put in the inventory for good (RT.give takes its things back at the end), a kind that is
-- not held yet where there is one, so its row is its own
function H.own(kinds)
    local inv = S.p:getInventory()
    local ft = kinds[1]
    for i = #kinds, 1, -1 do if not inv:getFirstTypeRecurse(kinds[i]) then ft = kinds[i] end end
    return inv:AddItem(ft)
end

-- ===================================================================== set-up
Q.step(10, function()
    S.p = getPlayer()
    S.run = string.format("%d", 100000 + ZombRand(900000))
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    S.p:setGodMod(true)
    RT.pairOpen()
end)
Q.waitFor(10, 900, function() return RT.isOpen() and RT.cw() ~= nil and RT.ww() ~= nil end, function(ok)
    -- catches: a start where nothing below can be set
    local up = Q.check(ok, "set-up: the Character and World windows are open", tostring(RT.isOpen()))
    -- catches: a run in the Lite style, where the watch, the radio's face and the pop-outs are not there to set
    local full = Q.check(not ZeD.Settings.lite(), "set-up: the game runs in the Full style")
    S.dead = not (up and full)
    if S.dead then return end
    -- (the things the parts below use; they stay in the save, keep_b looks for them)
    S.jacket = H.own({ "Base.Jacket_Padded", "Base.Jacket_Varsity" })
    S.hammer = H.own({ "Base.Hammer", "Base.BallPeenHammer" })
    S.bat = H.own({ "Base.BaseballBat", "Base.Crowbar" })
    S.pen = H.own({ "Base.RedPen" })
    S.watch = H.own({ "Base.WristWatch_Left_DigitalBlack" })
    S.radio = H.own({ "Base.RadioRed" })
    S.bag = H.own({ "Base.Bag_Schoolbag", "Base.Bag_DuffelBag" })
    local got = 0
    for _, it in ipairs({ S.jacket or false, S.hammer or false, S.bat or false, S.pen or false, S.watch or false, S.radio or false, S.bag or false }) do
        if it then got = got + 1 end
    end
    S.dead = not Q.check(got == 7, "set-up: the things to set are in the inventory", got .. " of 7")
end)

-- ===================================================================== 1. the log
function H.partJournal()
    local P = H.part("journal", "Journal entry with a tag")
    local btnOf = function(w) return w._journalSaveBtn end
    P.step(3, function() RT.charTab("journal") end)
    P.wait(5, 900, function() return H.settled(RT.cw(), "journal") end, function(ok)
        local w = RT.cw()
        if not P.need(ok, "the Journal tab opens", "tab " .. tostring(w and w._activeTab)) then return end
        if w._jr then w._jr.logInto = nil end   -- (the log alone, no notebook)
        ZeD.JournalTab.clearPicks(w)
        if w._journalSubTab ~= 1 then ZeD.JournalTab.setPage(w, 1) end
    end)
    P.wait(5, 600, function()
        local w = RT.cw()
        return w._journalSubTab == 1 and #(w._journalPickZones or {}) > 0 and w._journalInput and w._journalInput:isReallyVisible()
    end, function(ok)
        local w = RT.cw()
        if not P.need(ok, "its log page shows the tags and the box to write in") then return end
        local v = w._journalView or {}
        for _, z in ipairs(w._journalPickZones) do
            local _, my = H.mid(z)
            if not S.jTag and my > (v.y or 0) and my < (v.y or 0) + (v.h or 0) then S.jTag = z.k; H.press(w._drawerPanel, z) end
        end
        if not P.need(S.jTag ~= nil and ZeD.JournalTab.isPicked(w, S.jTag), "a press on a tag ticks it", tostring(S.jTag)) then return end
        S.jText = "Keep " .. S.run .. " well by the barn"
        w._journalInput:setText(S.jText)
    end)
    P.step(5, function()
        local b = btnOf(RT.cw())
        if P.need(b ~= nil and b.onclick ~= nil, "the box has its Save button") then b.onclick(b.target, b) end
    end)
    P.wait(5, 300, function()
        local j = H.md().ZeD_Journal
        local e = j and j.entries and j.entries[1]
        return e ~= nil and e.text == S.jText
    end, function(ok)
        local j = H.md().ZeD_Journal
        local e = (j and j.entries and j.entries[1]) or {}
        H.keep("journal_text", S.jText)
        H.keep("journal_tag", S.jTag)
        -- catches: Save writing nothing, or the entry without the tag that was ticked
        P.done(ok and H.has(e.tags, S.jTag), "Save puts it in the log", tostring(e.text) .. " | " .. tostring(S.jTag))
    end)
end
H.partJournal()

-- ===================================================================== 2. the map: its style, a note, a stamp pinned, a stamp in red
function H.mapUp()
    local w = RT.ww()
    local m = w and w._worldMapPanel
    return m ~= nil and m:isReallyVisible() and not m._styleWanted and not w._mapBlocked and H.settled(w, "maps")
end
-- a tool's button: on the header, or in the unfolded set (H.unfold first)
function H.toolZone(id)
    local w = RT.ww()
    local grid = nil
    for _, z in ipairs(w._mapToolZones or {}) do
        if z.id == id then
            if not z.isGrid then return z end
            grid = z
        end
    end
    return grid
end
function H.fold(open)
    local w = RT.ww()
    if (w._mapToolsExpanded and true or false) ~= open and w._mapDisclosureZone then H.press(w._drawerPanel, w._mapDisclosureZone) end
end
-- a press on the map itself, at a share of its width and height: gives the place in the world
function H.mapPress(fx, fy)
    local w = RT.ww()
    local m = w._worldMapPanel
    local x, y = math.floor(m:getWidth() * fx), math.floor(m:getHeight() * fy)
    local wx, wy = m.mapAPI:uiToWorldX(x, y), m.mapAPI:uiToWorldY(x, y)
    w._drawerPanel:onMouseDown(m:getX() + x, m:getY() + y)
    w._drawerPanel:onMouseUp(m:getX() + x, m:getY() + y)
    return wx, wy
end
function H.stampAt(symId, wx, wy)
    local api = ZeD.MapNotes.api()
    for i = 0, (api and api:getSymbolCount() or 0) - 1 do
        local s = api:getSymbolByIndex(i)
        if ZeD.MapNotes.isMark(s) and s:isTexture() and s:getSymbolID() == symId
            and math.abs(s:getWorldX() - wx) < 1.5 and math.abs(s:getWorldY() - wy) < 1.5 then return s end
    end
    return nil
end
function H.partMap()
    local P = H.part("mapstyle", "Map style")
    P.step(3, function()
        local w = RT.ww()
        if w._mapPopout then ZeD.MapsTab.closePopout(w) end
        RT.worldTab("maps")
    end)
    P.wait(10, 1200, H.mapUp, function(ok)
        local w = RT.ww()
        if not P.need(ok, "the Maps tab opens with its map", "tab " .. tostring(w._activeTab) .. ", blocked " .. tostring(w._mapBlocked)) then
            S.off.mapnote, S.off.mappin, S.off.stamp = true, true, true
            return
        end
        S.style = (w._worldMapPanel.style == "paper") and "color" or "paper"
        S.styleBy = "a press on its button"
        local z = H.by(w._mapStyleZones, "id", S.style)
        if z then H.press(w._drawerPanel, z)
        elseif w._mapStyleMenuZone then H.press(w._drawerPanel, w._mapStyleMenuZone)
        else   -- (a tab too narrow for the choice shows none: set as its press does)
            S.styleBy = "no room for the buttons here, set as they do"
            ZeD.MapsTab.setStyle(w, S.style)
        end
    end)
    P.step(6, function()
        local w = RT.ww()
        local z = w._mapStyleMenuOpen and H.by(w._mapStyleMenuZones, "id", S.style)
        if z then S.styleBy = "a pick in its list"; H.press(w._drawerPanel, z) end
    end)
    P.wait(5, 1200, function()
        local m = RT.ww()._worldMapPanel
        return m ~= nil and m.style == S.style and not m._styleWanted
    end, function(ok)
        H.keep("map_style", S.style)
        -- catches: the map's look not changed by its button, or not written to the character
        P.done(ok and H.md().ZeD_MapStyle == S.style, "the map takes the look that was picked", S.style .. ", " .. S.styleBy)
    end)

    -- a note, 60 tiles off the character (his arrow and the save's own marks lie nearer)
    local N = H.part("mapnote", "Map note")
    N.step(5, function()
        local m = RT.ww()._worldMapPanel
        m.mapAPI:centerOn(S.p:getX() - 60, S.p:getY() - 60)
        m:_zoomTo(18)
        if not H.toolZone("text") then H.fold(true) end
    end)
    N.step(8, function()
        local w = RT.ww()
        local z = H.toolZone("text")
        if not N.need(z ~= nil, "the map's tools have the note") then return end
        H.press(w._drawerPanel, z)
        N.need(w._mapActiveTool == "text", "a press on it takes it in hand", tostring(w._mapActiveTool))
        H.fold(false)
    end)
    N.step(8, function()
        S.noteText = "Keep " .. S.run
        RT.ww()._mapTextEntry:setText(S.noteText)
        H.mapPress(0.5, 0.5)
    end)
    N.step(5, function()
        local s = ZeD.MapNotes.findByText(S.noteText)
        H.keep("note_text", S.noteText)
        H.keep("note_x", s and H.r2(s:getWorldX()) or 0)
        H.keep("note_y", s and H.r2(s:getWorldY()) or 0)
        -- catches: a press on the map with the note in hand leaving no note
        N.done(s ~= nil, "a press on the map puts it there", S.noteText)
    end)

    -- a stamp that is not on the header yet: a right-click in the full set pins it there
    local I = H.part("mappin", "Stamp pinned to the map's header")
    I.step(5, function() H.fold(true) end)
    I.step(8, function()
        local w = RT.ww()
        local pins = H.md().ZeD_MapPinnedIcons or {}
        for _, z in ipairs(w._mapToolRMBZones or {}) do if not S.stamp and not H.has(pins, z.id) then S.stamp = z.id end end
        local z = H.by(w._mapToolRMBZones, "id", S.stamp)
        if not I.need(z ~= nil, "the full set of stamps has one that is not pinned") then return end
        local x, y = H.mid(z)
        w._drawerPanel:onRightMouseDown(x, y)
        H.keep("map_pin", S.stamp)
        -- catches: a right-click in the full set that no longer pins
        I.done(H.has(H.md().ZeD_MapPinnedIcons, S.stamp), "a right-click on it in the full set pins it", S.stamp)
    end)

    -- a stamp placed in red
    local M = H.part("stamp", "Map stamp in its ink")
    M.step(5, function()
        local w = RT.ww()
        S.stamp = S.stamp or "heart"
        local z = H.toolZone(S.stamp)
        if not M.need(z ~= nil, "the map's tools have it", S.stamp) then return end
        if w._mapActiveTool ~= S.stamp then H.press(w._drawerPanel, z) end
        M.need(w._mapActiveTool == S.stamp, "a press on it takes it in hand", tostring(w._mapActiveTool))
    end)
    M.step(8, function()
        local w = RT.ww()
        local z = H.by(w._mapColorZones, "idx", 4)   -- (MapNotes.INKS: 4 is the red pen; a narrow header may not show it)
        if z then H.press(w._drawerPanel, z) end
        H.fold(false)
    end)
    M.step(8, function() S.stX, S.stY = H.mapPress(0.3, 0.3) end)
    M.step(5, function()
        local id = ZeD.MapNotes.SYMBOL_BY_ICON[S.stamp]
        local s = H.stampAt(id, S.stX, S.stY)
        local ink = s and ZeD.MapNotes.inkOf(s)
        H.keep("stamp_id", id)
        H.keep("stamp_x", H.r2(S.stX))
        H.keep("stamp_y", H.r2(S.stY))
        H.keep("stamp_ink", ink or 0)
        -- catches: a press on the map with a stamp in hand leaving none, or one in no pen's color
        M.done(s ~= nil and ink ~= nil, "a press on the map puts it there in the pen's color", tostring(id) .. ", ink " .. tostring(ink))
        local w = RT.ww()
        if w._mapActiveTool then
            local z = H.toolZone(w._mapActiveTool)
            if z then H.press(w._drawerPanel, z) end   -- (put down again)
        end
    end)
end
H.partMap()

-- ===================================================================== 3. a recipe pinned
function H.partCraft()
    local P = H.part("craftpin", "Pinned recipe")
    P.step(3, function() RT.worldTab("craft") end)
    P.wait(5, 900, function() return RT.ww()._craftState ~= nil and H.settled(RT.ww(), "craft") end, function(ok)
        P.need(ok, "the Craft tab opens", "tab " .. tostring(RT.ww()._activeTab))
    end)
    P.wait(8, 300, function() return H.by(RT.ww()._craftState.zones, "type", "showMenu") ~= nil end, function(ok)
        if P.need(ok, "it has its Show box") then H.press(RT.ww()._drawerPanel, H.by(RT.ww()._craftState.zones, "type", "showMenu")) end
    end)
    P.wait(4, 120, function() return H.by(RT.ww()._craftState._showMenuZones, "id", "all") ~= nil end, function(ok)
        if P.need(ok, "the Show box opens its list with All in it") then H.press(RT.ww()._drawerPanel, H.by(RT.ww()._craftState._showMenuZones, "id", "all")) end
    end)
    local function row()
        local w = RT.ww()
        local st = w._craftState
        local lg = st._listGeo
        for _, z in ipairs(st.show == "all" and st.zones or {}) do
            if z.type == "recipeRow" and not H.has(w._craftPins, z.id) then
                local _, my = H.mid(z)
                if lg and my >= lg.viewY and my < lg.viewY + lg.viewH then return z end
            end
        end
        return nil
    end
    P.wait(15, 300, function() return row() ~= nil end, function(ok)
        local z = row()
        if not P.need(ok and z ~= nil, "the list shows a recipe that is not pinned") then return end
        local x, y = H.mid(z)
        RT.ww()._drawerPanel:onRightMouseDown(x, y)
        H.keep("craft_pin", z.id)
        -- catches: a right-click on a recipe that no longer pins it, or a pin not written to the character
        P.done(H.has(RT.ww()._craftPins, z.id) and H.has(H.md().ZeD_CraftPins, z.id), "a right-click on its row pins it", tostring(z.id))
    end)
end
H.partCraft()

-- ===================================================================== 4. a crate: shown as a grid, with a name of its own
function H.partCrate()
    local P = H.part("grid", "Grid view of a container")
    P.step(3, function()
        local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
        for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
            local sq = (not S.crateObj) and getCell():getGridSquare(x + d[1], y + d[2], z) or nil
            if sq and sq:isFree(false) then
                local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
                o:createContainersFromSpriteProperties()
                sq:AddTileObject(o)
                S.crateObj, S.crate, S.crateSq = o, o:getContainer(), { x + d[1], y + d[2], z }
            end
        end
        if not P.need(S.crate ~= nil, "a crate stands beside the character") then S.off.cname = true; return end
        S.crate:setExplored(true)
        for _, ft in ipairs({ "Base.Plank", "Base.TinnedBeans", "Base.Saucepan" }) do S.crate:AddItem(ft) end
        H.keep("crate", S.crateSq[1] .. "," .. S.crateSq[2] .. "," .. S.crateSq[3])
        if not RT.worldTab("loot") then ZeD_WorldWindow.openTab(S.pn, "loot") end
    end)
    P.step(20, function() ZeD_WorldWindow.selectContainer(S.crate, 200, S.pn) end)
    P.wait(10, 900, function()
        local c = H.wc()
        return c ~= nil and c._inventory == S.crate and #(c._flatItems or {}) > 0 and H.zoneStarts(c, "view:flip:") ~= nil
    end, function(ok)
        if not P.need(ok, "the World window shows the crate") then S.off.cname = true; return end
        local c = H.wc()
        S.gridWant = c._gridCell == nil
        H.press(c, H.zoneStarts(c, "view:flip:"))
    end)
    P.wait(5, 300, function() return (H.wc()._gridCell ~= nil) == S.gridWant end, function(ok)
        local key = ZeD.InventoryRenderer.containerKey(S.crate, S.p)
        local st = H.md().ZeD_GridViews or {}
        H.keep("grid", S.gridWant and 1 or 0)
        -- catches: the view button doing nothing, or a crate's view not kept under the crate
        P.done(ok and key ~= nil and st[key] == S.gridWant, "the view button turns the crate over",
            (S.gridWant and "grid" or "list") .. ", " .. tostring(key) .. " = " .. tostring(key and st[key]))
    end)

    local N = H.part("cname", "A container's own name")
    N.step(3, function()
        if not (ZeD.Names and ZeD.Names.menuRow) then N.skip("this line of the mod has no names for containers"); return end
        local ok, why = H.winMenu(RT.ww(), { ZeD.tr("UI_ZeD_Names_NameContainer") })
        N.need(ok, "the World window's menu has Name this container", why)
    end)
    N.wait(5, 300, function() return H.prompt() ~= nil end, function(ok)
        if not N.need(ok, "it asks for the name") then return end
        S.crateName = "Keep " .. S.run
        H.answer(H.prompt(), S.crateName)
    end)
    N.wait(5, 300, function() return S.crate:getCustomName() == S.crateName and H.shownName(S.crate) == S.crateName end, function(ok)
        H.keep("crate_name", S.crateName)
        -- catches: the name typed in the box not on the crate, or not shown in the window
        N.done(ok, "the name typed is the crate's, and the World window shows it", tostring(S.crate:getCustomName()) .. " | shown " .. tostring(H.shownName(S.crate)))
    end)
end
-- the box that asks for a word (ZeD's own prompt, or the game's text box where ZeD's stands aside)
function H.prompt()
    return RT.find(function(t) return (t.Type == "ZeD_Prompt" and t.kind == "text" and t._g ~= nil) or (t.Type == "ISTextBox" and t.entry ~= nil) end)
end
function H.answer(t, words)
    t.entry:setText(words)
    if t.pressPrimary then t:pressPrimary() else t:onClick(t.yes) end
end
-- the name the World window's strip has for a container
function H.shownName(inv)
    local w = RT.ww()
    for _, e in pairs(w and w._containers or {}) do if type(e) == "table" and e.inventory == inv then return e.name end end
    return nil
end
H.partCrate()

-- ===================================================================== 5. on the things: a section of a card folded, a mark, a pin
function H.cardUp(item)
    local w = RT.cw()
    local c = w and w._itemCard
    if w and w._drawerItem == item and c and c.item == item and c:isReallyVisible() then return c end
    return nil
end
-- the first heading of the card that folds, in the card's view, and the same for ten frames running
function H.foldRect(card)
    local r = card and card._foldHitRects and card._foldHitRects[1]
    local at = r and (r.key .. " " .. math.floor(r.x) .. " " .. math.floor(r.y)) or nil
    if at ~= nil and at == S.foldAt then S.foldN = (S.foldN or 0) + 1 else S.foldN = 0 end
    S.foldAt = at
    return (S.foldN >= 10) and r or nil
end
function H.partFold()
    local P = H.part("fold", "Folded section on an item's card")
    P.step(3, function() RT.charTab("loot"); S.seekPos = nil end)
    P.wait(15, 600, function()
        local c = H.cc()
        return c ~= nil and c._inventory == S.p:getInventory() and H.zone(c, "hdr:name") ~= nil and H.seek(c, S.jacket)
    end, function(ok)
        local c = H.cc()
        local x, y = H.rowAt(c, S.jacket)
        if not P.need(ok and x ~= nil, "the jacket has its row in the inventory list") then return end
        c._zedLastClick = nil
        c:onMouseDown(x, y)
        c:onMouseUp(x, y)
    end)
    P.wait(5, 900, function() return H.cardUp(S.jacket) ~= nil and H.foldRect(H.cardUp(S.jacket)) ~= nil end, function(ok)
        local card = H.cardUp(S.jacket)
        local r = card and card._foldHitRects and card._foldHitRects[1]
        if not P.need(ok and r ~= nil, "a click on the row opens its card, with a section that folds") then return end
        card:scrollToContentY(r.y - card:getAbsoluteY() + (card._scrollPixels or 0))
        S.foldAt = nil
    end)
    P.wait(5, 300, function() return H.foldRect(H.cardUp(S.jacket)) ~= nil end, function(ok)
        local r = H.cardUp(S.jacket)._foldHitRects[1]
        if not P.need(ok, "the section's heading stands still in the card") then return end
        S.foldKey = r.key
        S.foldWas = H.cardUp(S.jacket)._foldStates[r.key]
        RT.cw():bringToTop()
        X.at(r.x + r.w / 2, r.y + r.h / 2, false)
    end)
    P.step(6, function() X.down = true end)
    P.step(5, function() X.down = false end)
    P.step(5, function()
        X.back()
        local card = H.cardUp(S.jacket)
        local now = card and card._foldStates[S.foldKey]
        H.keep("fold_key", S.foldKey)
        H.keep("fold_open", now and 1 or 0)
        H.keep("jacket", S.jacket:getFullType())
        -- catches: a press on a card's heading that no longer folds it, or a fold that is not kept
        P.done(card ~= nil and (now and true or false) ~= (S.foldWas and true or false) and H.md()["ZeD_fold_" .. S.foldKey] == now,
            "a press on its heading turns it over", tostring(S.foldKey) .. ": open " .. tostring(S.foldWas) .. " -> " .. tostring(now))
    end)
    Q.step(1, function() X.back() end)
end
H.partFold()
-- a row of an item's right-click menu, picked (which: the name of the thing in S)
function H.itemMenu(P, which, key, what)
    P.step(5, function()
        H.closeMenu()
        ISInventoryPaneContextMenu.createMenu(S.pn, true, { S[which] }, 200, 200)
    end)
    P.wait(2, 240, function() return H.ctxOpt(key) ~= nil end, function(ok)
        local o = H.ctxOpt(key)
        if P.need(ok and o ~= nil and o.onSelect ~= nil, what) then o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4) end
        H.closeMenu()
    end)
end
function H.partMarkPin()
    local M = H.part("mark", "Own mark on an item")
    M.step(3, function()
        if not ZeD.ItemMarks then M.skip("this line of the mod has no marks of the player's own"); return end
        if ZeD.ItemMarks.allMine(S.p, { S.hammer }) then ZeD.ItemMarks.toggle(S.p, { S.hammer }) end   -- (one from before)
    end)
    H.itemMenu(M, "hammer", "UI_ZeD_Mark_Add", "the item's menu has Add your mark")
    M.step(5, function()
        H.keep("hammer", S.hammer:getFullType())
        -- catches: the menu's row leaving no mark
        M.done(ZeD.ItemMarks.state(S.p, S.hammer).mine == true, "the row in its menu puts the mark on")
    end)
    local I = H.part("pin", "Item pinned to the title bar")
    H.itemMenu(I, "bat", "UI_ZeD_Pin_Pin", "the item's menu has Pin to title bar")
    I.wait(5, 300, function() return H.onTitle(S.bat) end, function(ok)
        H.keep("pin_id", S.bat:getID())
        H.keep("pin_name", S.bat:getDisplayName())
        -- catches: the menu's row putting nothing on the title bar
        I.done(ok, "the row in its menu puts it there", tostring(S.bat:getDisplayName()) .. " | " .. H.titleWords())
    end)
end
function H.titleWords()
    local all = {}
    local w = RT.cw()
    for _, st in ipairs(w and w.titleStats or {}) do all[#all + 1] = tostring(st.text or "") end
    return table.concat(all, ", ")
end
function H.onTitle(item) return string.find(H.titleWords(), string.sub(tostring(item:getDisplayName()), 1, 4), 1, true) ~= nil end
H.partMarkPin()

-- ===================================================================== 6. what pops out: its place after a drag
-- a free point of a popped face: on no control of it and off its close box
function H.free(v)
    local w, h = v:getWidth(), v:getHeight()
    for _, fy in ipairs({ 0.92, 0.84, 0.7, 0.55, 0.4 }) do
        for i = 1, 19 do
            local x, y = math.floor(w * i / 20), math.floor(h * fy)
            local on = false
            for _, r in ipairs(v._hits or v._hit or {}) do
                if x >= r.x - 2 and x < r.x + r.w + 2 and y >= r.y - 2 and y < r.y + r.h + 2 then on = true end
            end
            if v.hitAt and v:hitAt(x, y) ~= nil then on = true end
            if v._popClose and ZeD.Atoms.inCloseBox(v._popClose, x, y) then on = true end
            if not on then return x, y end
        end
    end
    return nil
end
-- the drag: the pointer put on that point, the button down, moved over a few frames to a spot well inside the screen
-- (fx, fy: shares of the screen's width and height), let go
function H.drag(P, get, fx, fy)
    P.step(3, function()
        local v = get()
        if not P.need(v ~= nil and v:getWidth() > 10, "it is up to be dragged") then return end
        local x, y = H.free(v)
        if not P.need(x ~= nil, "it has a point to take it by") then return end
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local d = { v = v, x = x, y = y, ax = v:getAbsoluteX() + x, ay = v:getAbsoluteY() + y }
        d.tx = math.max(4, math.floor(math.min(sw * fx, sw - v:getWidth() - 4)))
        d.ty = math.max(4, math.floor(math.min(sh * fy, sh - v:getHeight() - 4)))
        d.dx, d.dy = d.tx - v:getX(), d.ty - v:getY()
        S.dr = d
        X.at(d.ax, d.ay, true)
        v:onMouseDown(x, y)
    end)
    P.step(3, function()
        local d = S.dr
        X.at(d.ax + d.dx, d.ay + d.dy, true)
        d.v:onMouseMove(d.dx, d.dy)
    end)
    P.step(8, function()
        S.dr.v:onMouseUp(S.dr.x, S.dr.y)
        X.back()
    end)
    Q.step(2, function() X.back() end)
end
-- the place it was let go, as it is kept (design units): at most two pixels off where it stands and where it was put
function H.dropped(P, field, what)
    local kp = H.md()[field]
    local d, sc = S.dr, H.scale()
    local ok = kp ~= nil and math.abs(d.v:getX() - d.tx) <= 2 and math.abs(d.v:getY() - d.ty) <= 2
        and math.abs(kp.x * sc - d.v:getX()) <= 2 and math.abs(kp.y * sc - d.v:getY()) <= 2
    H.keep(P.id .. "_x", kp and H.r2(kp.x) or 0)
    H.keep(P.id .. "_y", kp and H.r2(kp.y) or 0)
    P.done(ok, what, "put at " .. d.tx .. "," .. d.ty .. ", stands at " .. math.floor(d.v:getX()) .. "," .. math.floor(d.v:getY())
        .. ", kept " .. (kp and (H.r2(kp.x) .. "," .. H.r2(kp.y)) or "none") .. " at scale " .. H.r2(sc))
end
function H.box(kind)
    local hud = ZeD.Belt.getHUD(S.pn)
    return hud, H.by(hud and hud._boxes, "kind", kind)
end
function H.pressBox(kind)
    local hud, b = H.box(kind)
    if not b then return false end
    local x, y = H.mid(b)
    hud:onMouseDown(x, y)
    hud:onMouseUp(x, y)
    return true
end
function H.watchUp()
    local inst = ZeD.Watch.getInstance()
    return (inst and inst._popped and inst:getWidth() > 10) and inst or nil
end
function H.partWatch()
    local P = H.part("watch", "Watch popped out")
    P.step(3, function()
        S.watchPlace0 = ZeD.Settings.watchPlaceOption:getValue()
        if S.watchPlace0 ~= 1 then ZeD.Settings.watchPlaceOption:setValue(1) end   -- (on the belt while this part runs)
        S.p:setWornItem(S.watch:getBodyLocation(), S.watch)
    end)
    P.wait(30, 900, function() local _, b = H.box("watch"); return b ~= nil and (b.w or 0) > 0 end, function(ok)
        if P.need(ok, "the belt shows the worn watch") then H.pressBox("watch") end
    end)
    P.wait(10, 300, function() return H.watchUp() ~= nil end, function(ok) P.need(ok, "a click on its face opens it large") end)
    H.drag(P, H.watchUp, 0.32, 0.2)
    -- catches: a drag of the open watch that moves nothing, or its new place not kept
    P.step(3, function() H.dropped(P, "ZeD_WatchPop", "it stands where it was dragged, and the place is kept") end)
    P.step(3, function() if H.watchUp() then H.pressBox("watch") end end)
end
H.partWatch()

function H.radioUp() return ZeD.TwoWayFull.get(S.pn) end
function H.partRadio()
    local P = H.part("radio", "Radio popped out")
    P.step(3, function()
        local d = S.radio:getDeviceData()
        if d:getIsBatteryPowered() then d:setHasBattery(true); d:setPower(0.6) end
        d:setIsTurnedOn(false)
        S.p:setPrimaryHandItem(nil)
        S.p:setSecondaryHandItem(nil)
        S.p:setPrimaryHandItem(S.radio)
    end)
    P.wait(5, 900, function()
        local w = RT.cw()
        local r = w and w._radios and w._radios[1]
        return r ~= nil and r.radioInstance == S.radio and RT.charTab("radio")
    end, function(ok) P.need(ok, "the Radio tab opens for the radio in hand") end)
    P.wait(5, 900, function()
        local w = RT.cw()
        return w._radioTw ~= nil and w._radioTw.dev == S.radio and w._radioFullZone ~= nil and H.settled(w, "radio")
    end, function(ok)
        if P.need(ok, "its face draws there with the button that pops it out") then H.press(RT.cw()._drawerPanel, RT.cw()._radioFullZone) end
    end)
    P.wait(10, 300, function() return ZeD.TwoWayFull.showing(S.pn) == S.radio and H.radioUp() ~= nil and H.radioUp():getWidth() > 10 end, function(ok)
        P.need(ok, "the button pops the face out")
    end)
    H.drag(P, H.radioUp, 0.36, 0.24)
    -- catches: a drag of a popped face that moves nothing, or its new place not kept
    P.step(3, function() H.dropped(P, "ZeD_TwoWayFull", "it stands where it was dragged, and the place is kept") end)
    P.step(3, function() ZeD.TwoWayFull.close(S.pn) end)
end
H.partRadio()

-- ===================================================================== 7. the belt's bag button: a bag picked for it
function H.partBag()
    local P = H.part("bag", "Belt bag button")
    P.step(3, function() S.p:setSecondaryHandItem(S.bag) end)
    P.wait(20, 600, function() local _, b = H.box("bag"); return b ~= nil and S.p:isEquipped(S.bag) end, function(ok)
        if not P.need(ok, "the belt has its bag button") then return end
        local hud, b = H.box("bag")
        local x, y = H.mid(b)
        hud:onRightMouseUp(x, y)
    end)
    local function row()
        local c = getPlayerContextMenu(S.pn)
        for _, o in ipairs(c and c.options or {}) do if o.onSelect == ZeD.Belt.bagPick and o.param2 == S.bag:getID() then return o end end
        return nil
    end
    P.wait(2, 240, function() return row() ~= nil end, function(ok)
        local o = row()
        if P.need(ok and o ~= nil, "a right-click on it lists the bag in hand") then o.onSelect(o.target, o.param1, o.param2, o.param3) end
        H.closeMenu()
    end)
    P.wait(10, 300, function() return ZeD.Belt.bagChosen(S.p, S.pn).id == S.bag:getID() end, function(ok)
        H.keep("bag_id", S.bag:getID())
        -- catches: a pick from the button's list that does not become the button's bag
        P.done(ok, "the bag picked from its list is the button's", tostring(ZeD.Belt.bagWords(S.pn)))
    end)
end
H.partBag()

-- ===================================================================== 8. the generator card's Reach switch, off
-- the World window's card for a generator, with its readings
function H.genCard(g)
    local c = ZeD_WorldWindow.getObjectCard(S.pn)
    local e = c and c.entry
    if e and e.def and e.def.id == "generator" and e.t and e.t.obj == g and e.t.d ~= nil then return c end
    return nil
end
function H.fid(c, fid) return H.by(c and c._zones, "fid", fid) or H.by(c and c._lastZones, "fid", fid) end
function H.partGen()
    local P = H.part("gen", "Generator reach")
    P.step(3, function()
        local PW = ZeD.ObjectCardPower
        if not (PW and PW.reachOff) then P.skip("this line of the mod draws no reach"); return end
        if PW.reachOff(S.p) then PW.setReach(S.p, true) end   -- (off from before: on, so that the press below is what turns it off)
        local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
        for _, d in ipairs({ { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
            local sq = (not S.gen) and getCell():getGridSquare(x + d[1], y + d[2], z) or nil
            if sq and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then
                S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq)
                S.gen:setConnected(false)
                S.gen:setFuel(60)
                S.gen:setCondition(90)
                H.keep("gen", (x + d[1]) .. "," .. (y + d[2]) .. "," .. z)
            end
        end
        P.need(S.gen ~= nil, "a generator stands beside the character")
    end)
    P.step(10, function() ISWorldObjectContextMenu.onInfoGenerator(nil, S.gen, S.pn) end)
    P.wait(5, 600, function() return H.genCard(S.gen) ~= nil and H.fid(H.genCard(S.gen), "gen:reach") ~= nil end, function(ok)
        local c = H.genCard(S.gen)
        if P.need(ok, "the game's Info opens its card, with the Reach row") then c:runZone(H.fid(c, "gen:reach")) end
    end)
    P.step(5, function()
        -- catches: the switch that turns nothing off, or a choice not written to the character
        P.done(ZeD.ObjectCardPower.reachOff(S.p) == true, "its switch turns the outline on the ground off")
        ZeD_WorldWindow.closeObjectCard(S.pn)
    end)
end
H.partGen()

-- ===================================================================== 9. a car: its tray, its trip switch, its miles, its seats, its name
function H.dash() return ZeD.Dashboard.getInstance(S.pn) end
function H.dashHit(id)
    local d = H.dash()
    for _, h in ipairs(d and d._hit or {}) do if h.id == id and h.enabled then return h end end
    return nil
end
function H.dashPress(id, right)
    local d, h = H.dash(), H.dashHit(id)
    if not h then return false end
    local x, y = H.mid(h)
    if right then d:onRightMouseDown(x, y) else d:onMouseDown(x, y) end
    return true
end
function H.dashSt()
    local d = H.dash()
    return (d and d.vehicle == S.car and d._st) or {}
end
function H.seatsUp()
    local v = ZeD.Seats.getPopout(S.pn)
    return (v and v:isReallyVisible() and v._g and v:getWidth() > 10) and v or nil
end
function H.partCar()
    local C = H.part("car", "Car with its dash")
    local function none() for _, id in ipairs({ "ash", "trip", "odo", "seat", "carname" }) do S.off[id] = true end end
    C.step(5, function()
        S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
        ZEDQA_CAR_WAIT("Base.CarLuxury", "keep_a", function(v)
            S.car = v
            ZEDQA_CAR_KEEP[v] = true   -- (it stays in the save)
            S.carKey = ZEDQA_CAR_PREP(v)
            S.carIn, S.carWhy = ZEDQA_CAR_ENTER(v, 0)
            S.carDone = true
        end, function(why) S.carDone, S.carWhy = true, why end, 6000)
    end)
    C.wait(5, 3600, function() return S.carDone and (not S.carIn or (H.dashHit("ash") ~= nil and H.dashSt().odo ~= nil)) end, function(ok)
        if not C.need(ok and S.carIn, "a car stands by, and its dash shows with the character at the wheel", tostring(S.carWhy)) then none(); return end
        H.keep("car_key", S.car:getKeyId())
        H.keep("ok_car", 1)
        S.ashWas = H.dashSt().ashIsOpen and true or false
        S.odo = H.dashSt().odo
        H.dashPress("ash")
    end)
    local A = H.part("ash", "Car ash tray")
    A.wait(5, 300, function() return (H.dashSt().ashIsOpen and true or false) ~= S.ashWas end, function(ok)
        H.keep("ash", S.ashWas and 0 or 1)
        -- catches: a press on the tray that does nothing, or a tray not kept with the car
        A.done(ok and S.car:getModData().ZeD_ash == not S.ashWas, "a click on it turns it over", S.ashWas and "shut" or "open")
        H.dashPress("ignition")   -- (the key into the lock, for the trip switch)
    end)
    local O = H.part("odo", "Car mileage")
    O.step(2, function()
        H.keep("odo", H.r2(S.odo))
        -- catches: a car that gets no mileage of its own
        O.done(S.odo > 0 and S.car:getModData().ZeD_odo == S.odo, "the dash has one, and the car keeps it", H.r2(S.odo))
    end)
    local T = H.part("trip", "Car trip switch")
    T.wait(5, 600, function() return H.dashHit("odoButton") ~= nil end, function(ok)
        if T.need(ok, "with the key in, the mileage window can be pressed") then H.dashPress("odoButton") end
    end)
    T.wait(5, 300, function() return H.dashSt().odoTrip == true and H.dashSt().tripMode == true end, function(ok)
        -- catches: a press on the window that keeps showing the odometer
        T.done(ok, "a click on the mileage window shows the trip")
        H.dashPress("ignition", true)   -- (a right-click on the key takes it out again)
    end)

    local E = H.part("seat", "Seat chooser")
    E.step(10, function() ISVehicleMenu.onShowSeatUI(S.p, S.car) end)
    E.wait(10, 300, function() return H.seatsUp() ~= nil end, function(ok) E.need(ok, "the seat key opens it") end)
    H.drag(E, H.seatsUp, 0.3, 0.16)
    -- catches: a drag of the seat chooser that moves nothing, or its new place not kept
    E.step(3, function() H.dropped(E, "ZeD_SeatPopout", "it stands where it was dragged, and the place is kept") end)
    E.step(3, function() if H.seatsUp() then H.seatsUp():close() end end)

    local N = H.part("carname", "A car's own name")
    N.step(5, function()
        if not (ZeD.Names and ZeD.Names.wheelEntry) then N.skip("this line of the mod has no names for cars"); return end
        local e = ZeD.Names.wheelEntry(S.p)
        if N.need(e ~= nil and e.run ~= nil, "the car's wheel has Name this car") then e.run(S.p) end
    end)
    N.wait(5, 300, function() return H.prompt() ~= nil end, function(ok)
        if not N.need(ok, "it asks for the name") then return end
        S.carName = "Keep car " .. S.run
        H.answer(H.prompt(), S.carName)
    end)
    N.wait(5, 300, function() return ZeD.Names.car(S.car) == S.carName end, function(ok)
        H.keep("car_name", S.carName)
        -- catches: the name typed in the box not on the car
        N.done(ok, "the name typed is the car's", tostring(ZeD.Names.car(S.car)))
    end)

    -- out of the car and back on his spot: the crate and the generator are in reach there
    C.wait(5, 300, function() return not S.car:isKeysInIgnition() end, function()
        H.keep("car_at", math.floor(S.car:getX()) .. "," .. math.floor(S.car:getY()))
        S.car:exit(S.p)
        triggerEvent("OnExitVehicle", S.p)
    end)
    C.wait(5, 600, function() return S.p:getVehicle() == nil end, function(ok)
        C.need(ok, "the character is out of the car")
        S.p:setX(S.home.x); S.p:setY(S.home.y); S.p:setZ(S.home.z)
        S.p:setLastX(S.home.x); S.p:setLastY(S.home.y); S.p:setLastZ(S.home.z)
    end)
end
H.partCar()

-- ===================================================================== 10. Messages: pop-ups on for one mod
function H.msgShut()
    local w = ZeD.MessagesWindow.get(S.pn)
    if w and w:isReallyVisible() then w:close() end
end
function H.partMsg()
    local P = H.part("msg", "Messages, Pop-ups on for a mod")
    P.step(3, function()
        S.src = "Keep mod " .. S.run
        ZeD.Messages.notice(S.src, "A line for its box to stand by")
        ZeD.MessagesWindow.open(S.pn, S.src)
    end)
    local function box()
        local w = ZeD.MessagesWindow.get(S.pn)
        local up = w ~= nil and w:isReallyVisible() and w._cur ~= nil and w._cur.name == S.src
        return up and H.by(w._g and w._g.foot, "id", "popups") or nil
    end
    P.wait(15, 400, function() return box() ~= nil end, function(ok)
        if P.need(ok, "the Messages window opens on its line, with the Pop-ups box") then H.press(ZeD.MessagesWindow.get(S.pn), box()) end
    end)
    P.step(5, function()
        H.keep("msg_mod", S.src)
        -- catches: a press on the box that ticks nothing, or a tick that is not written down
        P.done(ZeD.Messages.popupsFor(S.src) == true and H.fileLine("ZeD_messages.txt", "popup=" .. S.src) ~= nil,
            "a press on the box ticks it, and it is written down", tostring(H.fileLine("ZeD_messages.txt", "popup=" .. S.src)))
    end)
    Q.step(3, H.msgShut)
end
H.partMsg()

-- ===================================================================== 11. a quick chord, given from the open wheel (LB held, then A)
function H.wheelsShut()
    if not S.wheelOn then return end
    S.wheelOn = nil
    local D = ZeD.DpadWheels
    pcall(D.close, S.pn)
    D.state[S.pn] = nil
    for _, m in ipairs({ getPlayerRadialMenu(S.pn), getPlayerBackButtonWheel(S.pn) }) do
        if m and m:isReallyVisible() then m:undisplay() end
    end
    ZeD.Wheel.qaPoint = nil
    D.qaSettings = S.wheelWas
    D.qaStick(S.pn, nil)
    ZeD.Input.Detector.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then ZeD.Input.Detector.setLockedMode(S.lockWas) end
end
function H.partChord()
    local P = H.part("chord", "Quick chord")
    P.step(5, function()
        local D = ZeD.DpadWheels
        S.lockWas = H.md().ZeD_Gamepad and H.md().ZeD_Gamepad.inputModeLock
        S.wheelWas, S.wheelOn = D.qaSettings, true
        ZeD.Input.Detector.setLockedMode("gamepad")
        RT.focus().releaseFocus(S.pn)
        D.qaSettings = { open = "tap", commit = "flick", toggle = false, deadZone = 0.35 }
        D.qaStick(S.pn, 0, 0)
    end)
    P.step(5, function()
        if getGameSpeed() <= 0 then setGameSpeed(1) end   -- (no wheel opens while the game is paused)
        ISDPadWheels.onDisplayLeft({ player = S.pn })
        S.wheelAt = getTimestampMs()
    end)
    P.wait(4, 900, function() return getTimestampMs() - S.wheelAt >= 450 end, function()
        local D, QC = ZeD.DpadWheels, ZeD.QuickChords
        local st = D.state[S.pn]
        if not P.need(st ~= nil and st.dir == "left" and st.menu ~= nil, "D-pad Left opens the Character wheel") then return end
        local was = QC.get("LB+A")
        local pick, path = nil, nil
        for k, x in ipairs(st.path[1].entries or {}) do
            local pth = (not x.off) and D.pathOf(st, k, x) or nil
            if not pick and pth and pth ~= was and pth ~= "character:3" then pick, path = k, pth end   -- (character:3 is the default)
        end
        if not P.need(pick ~= nil, "the wheel has a slice to give it") then return end
        ZeD.Wheel.qaPoint = pick   -- (the slice the stick would point at)
        st.menu._zedPoint = pick
        st.menu:onJoypadDown(Joypad.LBumper, { player = S.pn })
        st.menu:onJoypadDown(Joypad.AButton, { player = S.pn })
        local got, words = QC.get("LB+A")
        H.keep("chord_path", got)
        H.keep("chord_word", words and words[#words] or "")
        local line = H.fileLine("ZeD_chords.txt", "LB+A=" .. path .. "|")
        -- catches: the two buttons that give no chord, or a chord that is not written down
        P.done(got == path and line ~= nil, "LB held and A on a slice of the wheel put it there, and it is written down",
            tostring(was) .. " -> " .. tostring(got) .. " (" .. tostring(words and words[#words]) .. ")")
    end)
    Q.step(3, H.wheelsShut)
end
H.partChord()

-- ===================================================================== 12. a key, set on the Keyboard map
function H.kmap()
    local w = ZeD.KeyboardMap and ZeD.KeyboardMap.windows and ZeD.KeyboardMap.windows[S.pn]
    return (w and w:isReallyVisible()) and w or nil
end
function H.kRow()
    local w = H.kmap()
    for _, h in ipairs(w and w._hits or {}) do if h.id == "bind" and h.name == S.bind then return h end end
    return nil
end
function H.partKey()
    local P = H.part("key", "Key set on the Keyboard map")
    P.step(10, function()
        S.bind = tostring(KeybindId.TOGGLE_MUSIC:getId())   -- (the game's Toggle Music: no key at first, and it moves nothing)
        local ok, why = H.winMenu(RT.cw(), { ZeD.tr("UI_ZeD_KMap_Title") })
        P.need(ok, "the window box's menu has the Keyboard map", why)
    end)
    P.wait(15, 600, function() return H.kRow() ~= nil and (H.kmap()._bodyH or 0) > 0 end, function(ok)
        if not P.need(ok, "it opens, with a row for the action") then return end
        local used = ZeD.KeyboardMap.read().used
        S.keyWas = getCore():getKey(S.bind)
        for _, k in ipairs({ "KEY_APOSTROPHE", "KEY_SEMICOLON", "KEY_RBRACKET", "KEY_LBRACKET", "KEY_BACKSLASH", "KEY_SLASH", "KEY_EQUALS", "KEY_MINUS", "KEY_PERIOD", "KEY_COMMA" }) do
            local c = Keyboard[k]
            if not S.keyTo and c and c ~= S.keyWas and (used[c] or 0) == 0 then S.keyTo = c end
        end
        if not P.need(S.keyTo ~= nil, "there is a key that nothing uses") then return end
        local w, h, tb = H.kmap(), H.kRow(), H.kmap():titleBarHeight()
        if h.y < tb or h.y + h.h > tb + w._bodyH then w:scrollBy(h.y - tb - math.floor(w._bodyH / 3)) end
    end)
    P.wait(6, 300, function()
        local w, h = H.kmap(), H.kRow()
        local tb = w:titleBarHeight()
        return h ~= nil and h.y >= tb and h.y + h.h <= tb + w._bodyH
    end, function(ok)
        if P.need(ok, "its row can be scrolled to") then H.press(H.kmap(), H.kRow()) end
    end)
    P.wait(3, 120, function() return H.kmap().listening == S.bind end, function(ok)
        if P.need(ok, "a click on the row waits for a key") then H.kmap():onKeyPress(S.keyTo) end
    end)
    P.step(6, function()
        local line = H.gameLine(GameFile.KEYS_B42, S.bind .. "=key:" .. string.format("%d", S.keyTo))
        H.keep("key_name", S.bind)
        H.keep("key_code", string.format("%d", S.keyTo))
        -- catches: a key pressed there that the game does not get, or that is not in the game's key file
        P.done(getCore():getKey(S.bind) == S.keyTo and line ~= nil, "the key pressed there is the action's, in the game and in its key file",
            S.bind .. ": " .. tostring(S.keyWas) .. " -> " .. tostring(getCore():getKey(S.bind)) .. " | " .. tostring(line))
        if H.kmap() then H.kmap():close() end
    end)
end
H.partKey()

-- ===================================================================== 13. a sandbox option changed in the game, and its line in the history
function H.sbx() local w = ZeD.MainMenu.pauseSandbox; return (w and w:isVisible() and ZeD.MainMenu.pauseView == "sandbox") and w or nil end
function H.fireSpread() return tostring(getSandboxOptions():getOptionByName("FireSpread"):getValueAsString()) end
function H.partSandbox()
    local P = H.part("sandbox", "Sandbox option changed in the game")
    P.step(10, function()
        S.fsWas = H.fireSpread()
        if not H.menuUp() then H.toggleMenu() end
    end)
    P.wait(15, 600, function() return H.menuUp() and ZeD.MainMenu.pause ~= nil and H.spec(ZeD.MainMenu.pause, "sandbox") ~= nil end, function(ok)
        if P.need(ok, "the pause menu has its Sandbox line") then H.spec(ZeD.MainMenu.pause, "sandbox").fn() end
    end)
    P.wait(10, 600, function() return H.sbx() ~= nil and H.sbx().ctls ~= nil and H.sbx().ctls["FireSpread"] ~= nil end, function(ok)
        local w = H.sbx()
        local r = w and w.ctls and w.ctls["FireSpread"]
        if not P.need(ok and r ~= nil and not w:rowDisabled(r), "it opens, with the row for Fire Spread") then return end
        w:activateRow(r)
        if w.nDiff ~= 1 then w:refreshDiff(true) end
        P.need(w.nDiff == 1, "a press on the row marks one change", tostring(w.nDiff))
    end)
    P.wait(5, 200, function() local b = H.spec(H.sbx(), "apply"); return b ~= nil and not b.disabled end, function(ok)
        if P.need(ok, "Apply can be pressed") then H.spec(H.sbx(), "apply").fn() end
    end)
    P.wait(10, 300, function() return H.sbx().confirm == "apply" and H.spec(H.sbx(), "confirm:yes") ~= nil end, function(ok)
        if P.need(ok, "it asks first") then H.spec(H.sbx(), "confirm:yes").fn() end
    end)
    P.wait(10, 300, function() return H.fireSpread() ~= S.fsWas end, function(ok)
        local e = (ModData.getOrCreate("ZeD_SandboxHistory").entries or {})
        local has = false
        for _, one in ipairs(e) do for _, r in ipairs(one.rows or {}) do if r.n == "FireSpread" and tostring(r.to) == H.fireSpread() then has = true end end end
        H.keep("fire_spread", H.fireSpread())
        H.keep("fire_was", S.fsWas)
        -- catches: Apply that leaves the world as it was, or a change that is not in the history
        P.done(ok and has, "Apply sets it in the world and writes it in the history", S.fsWas .. " -> " .. H.fireSpread() .. ", in the history " .. tostring(has))
    end)
    -- (out of the menu again, whatever came of it)
    Q.step(5, function() if not S.dead and H.sbx() then H.sbx():back() end end)
    Q.step(10, function() if not S.dead and H.menuUp() then H.toggleMenu() end end)
    Q.waitFor(10, 600, function() return S.dead or not H.menuUp() end, function() if getGameSpeed() <= 0 then setGameSpeed(1) end end)
end
H.partSandbox()

-- ===================================================================== 14. a dish saved in the Cooking tab
function H.cook() local w = RT.cw(); return w and w._cook end
function H.cookZone(id) local s = H.cook(); return s and s.byId and s.byId[id] end
-- (a row scrolled out of its column is pressed as the controller presses it)
function H.cookPress(id)
    local z = H.cookZone(id)
    if not z then return false end
    local x, y = H.mid(z)
    local c = z.clip
    if c and not (x >= c.x and x < c.x + c.w and y >= c.y and y < c.y + c.h) then z.fn() else H.press(RT.cw()._drawerPanel, z) end
    return true
end
-- the Cooking tab is on the strip while a pot and something that goes in it are in reach: it looks at once when told to
function H.cookOpen(P)
    P.step(4, function() local s = H.cook(); if s then s.scanAt, s.visAt, s.ingCache = -1, nil, nil end end)
    P.wait(5, 900, function() return RT.charTab("cooking") and H.settled(RT.cw(), "cooking") and H.cookZone("cook:dish") ~= nil end, function(ok)
        P.need(ok, "the Cooking tab opens with a pot of water and food in the bags", "tab " .. tostring(RT.cw()._activeTab))
    end)
end
function H.partDish()
    local P = H.part("dish", "Saved dish")
    P.step(5, function()
        local inv = S.p:getInventory()
        local pot = inv:AddItem("Base.Pot")
        local fc = pot:getFluidContainer()
        fc:addFluid(Fluid.Water, fc:getCapacity())
        for _ = 1, 2 do inv:AddItem("Base.Carrots"); inv:AddItem("Base.Potato") end
        H.md().ZeD_CookDishes = nil   -- (none saved yet, so that keep_b's list has this one first)
    end)
    H.cookOpen(P)
    P.step(6, function() P.need(H.cookPress("cook:dish"), "it has its Dish box") end)
    P.wait(6, 120, function() return H.cookZone("cook:pop:dish:Stew") ~= nil end, function(ok)
        if P.need(ok, "the Dish box opens its list, with Stew in it") then H.cookPress("cook:pop:dish:Stew") end
    end)
    P.wait(6, 200, function() return H.cook().dish == "Stew" and H.cookZone("cook:ing:Base.Carrots") ~= nil end, function(ok)
        if P.need(ok, "Stew is picked, and it takes the carrots") then H.cookPress("cook:ing:Base.Carrots") end
    end)
    P.wait(6, 200, function() return #H.cook().plan == 1 and H.cookZone("cook:save") ~= nil end, function(ok)
        if P.need(ok, "a press on the carrots puts one in the dish", tostring(#H.cook().plan)) then H.cookPress("cook:save") end
    end)
    P.wait(6, 200, function() return H.cookZone("cook:forget") ~= nil end, function(ok)
        local d = (H.md().ZeD_CookDishes or {})[1]
        local it = d and d.items and d.items[1]
        H.keep("dish", "Stew")
        H.keep("dish_ft", "Base.Carrots")
        -- catches: Save that keeps no dish, or one without what was put in it
        P.done(ok and d ~= nil and d.dish == "Stew" and it ~= nil and it.ft == "Base.Carrots", "Save keeps it with what goes in it",
            tostring(d and d.dish) .. ": " .. tostring(it and it.ft))
    end)
end
H.partDish()

-- ===================================================================== 15. a loadout (the Loadouts add-on, when it is on)
-- (its page is the add-on's own, tested with it; what is kept is made by the functions its buttons call)
function H.partLoadout()
    local P = H.part("loadout", "Loadout")
    P.step(3, function()
        if not (ZeD.Lists and ZeD.Lists.create and ZeD.Lists.addLine) then P.skip("ZeD-GUI: Loadouts is not on in this run"); return end
        local l = ZeD.Lists.create(S.p, "loadout", "Keep list " .. S.run)
        if not P.need(l ~= nil, "a list can be made") then return end
        ZeD.Lists.addLine(S.p, l.id, { sec = "gear", place = "inv", rule = "any", type = "Base.Axe" })
        H.keep("list_id", l.id)
        H.keep("list_name", l.name)
        local back = ZeD.Lists.get(S.p, l.id)
        -- catches: a list that is not in the character's store
        P.done(back ~= nil and #back.lines == 1, "it is made, with one line in it", l.name)
    end)
end
H.partLoadout()

-- ===================================================================== 16. the settings
-- a pick that is neither the default nor the one in force (of two: the one that is not the default)
function H.other(n, def, now)
    for i = 1, n do if i ~= def and i ~= now then return i end end
    return now
end
-- set: the option holds the pick, and so does the game's file of mod settings
function H.isSet(P, id, to, how)
    local o = H.dict()[id]
    local start = "combobox|ZeD_UI|" .. id .. "|"
    local line = H.gameLine(GameFile.MOD_OPTIONS, start)
    H.keep("set_" .. id, to)
    P.done(o ~= nil and o:getValue() == to and line ~= nil and tonumber(string.sub(line, #start + 1)) == to, "the pick is on, and saved",
        "pick " .. to .. " " .. how .. " | " .. tostring(line))
end
-- by the window box's menu: plan() gives { n, def, now, row, word(i) }. A pick that is on from before has the default
-- pressed first, so that the press after it is what sets it
function H.byMenu(id, label, win, plan)
    local P = H.part("set_" .. id, label)
    P.step(6, function()
        local g = plan()
        S.plan, g.to = g, H.other(g.n, g.def, g.now)
        if g.to ~= g.now then return end
        local ok, why = H.winMenu(win(), { g.row, g.word(g.def) })
        P.need(ok, "the window's menu has it", why)
    end)
    P.step(6, function()
        local g = S.plan
        local ok, why = H.winMenu(win(), { g.row, g.word(g.to) })
        P.need(ok, "the window's menu has it", why)
    end)
    -- catches: a pick in the menu that sets nothing, or one that is gone with the game
    P.step(8, function() H.isSet(P, id, S.plan.to, "in the window's menu") end)
end
-- by the option itself, saved as the mod saves it: for the settings that only stand on the ZeD setup page, whose Apply
-- writes the game's own options file too
function H.byOption(id, label, n, def)
    local P = H.part("set_" .. id, label)
    P.step(2, function()
        local o = H.dict()[id]
        if o == nil then P.skip("this line of the mod has no such setting"); return end
        local to = H.other(n, def, o:getValue())
        o:setValue(to)
        PZAPI.ModOptions:save()
        -- catches: a setting that the mod's own save leaves out of the file
        H.isSet(P, id, to, "as its save does")
    end)
end
function H.index(list, v)
    for i, x in ipairs(list or {}) do if x == v then return i end end
    return nil
end
-- the look of the two windows as they draw it: their accents, the window color, how big the letters are
function H.look(P, get)
    P.step(6, function() S.L1, S.L2 = H.hear(RT.cw()), H.hear(RT.ww()) end)
    P.step(6, function()
        H.hush(S.L1)
        H.hush(S.L2)
        get({ char = S.L1.acc, world = S.L2.acc, base = S.L2.base, size = H.r2(ZeD.T.scale / ZeD.T.root) })
        S.L1, S.L2 = nil, nil
    end)
    Q.step(1, function()
        if S.L1 then H.hush(S.L1) end
        if S.L2 then H.hush(S.L2) end
        S.L1, S.L2 = nil, nil
    end)
end
function H.partSettings()
    local Set = ZeD.Settings
    local cw, ww = RT.cw, RT.ww
    local K = H.part("look", "Look of the two windows")
    H.look(K, function(l) S.look0 = l end)
    H.byMenu("baseTheme", "Theme", ww, function()
        return { n = #Set.baseKeys, def = 1, now = H.index(Set.baseKeys, ZeD.currentBase), row = ZeD.tr("UI_ZeD_WinMenu_Theme"),
            word = function(i) return ZeD.tr(Set.baseLabels[i]) end }
    end)
    H.byMenu("textSize", "Text size", ww, function()
        return { n = #Set.sizeKeys, def = H.index(Set.sizeKeys, Set.defaultSizeKey), now = H.index(Set.sizeKeys, ZeD.currentSize),
            row = ZeD.tr("UI_ZeD_Settings_TextSize"), word = function(i) return ZeD.tr(Set.sizeLabels[i]) end }
    end)
    -- (each theme keeps its own see-through: the one of the theme just picked)
    local C = H.part("see", "See-through")
    C.step(6, function()
        local base = ZeD.currentBase
        local id = Set.seeThroughOptions[base].id
        local now = Set.seeThroughIndex(base)
        local to = H.other(#Set.seeThroughKeys, base == "dark" and 2 or 1, now)
        S.see = { id = id, to = to }
        H.keep("see_id", id)
        local ok, why = H.winMenu(RT.ww(), { ZeD.tr("UI_ZeD_Settings_SeeThrough"), ZeD.tr("UI_ZeD_Settings_SeeThroughPct", Set.seeThroughKeys[to]) })
        C.need(ok, "the window's menu has it", why)
    end)
    C.step(8, function() H.isSet(C, S.see.id, S.see.to, "in the window's menu") end)
    -- (a check box: its one row turns it over)
    H.byMenu("listColWt", "List column for weight", cw, function()
        return { n = 2, def = 2, now = Set.listCol("wt") and 2 or 1, row = ZeD.tr("UI_ZeD_Settings_ListCols"),
            word = function() return ZeD.tr("UI_ZeD_Inv_ColWt") end }
    end)
    H.byMenu("nearbyLoot", "Nearby loot as one list", ww, function()
        return { n = 2, def = 1, now = Set.nearbyLootList() and 2 or 1, row = ZeD.tr("UI_ZeD_Settings_NearbyLoot"),
            word = function(i) return ZeD.tr(i == 2 and "UI_ZeD_Settings_NearbyList" or "UI_ZeD_Settings_NearbyCols") end }
    end)
    -- the whole interface's accent: from the menu of a window outside the pair
    local function msg() return ZeD.MessagesWindow.get(S.pn) end
    Q.step(3, function() if not S.dead then ZeD.MessagesWindow.open(S.pn) end end)
    local function color(i) return ZeD.tr(Set.accentLabels[i]) end
    H.byMenu("accentColor", "Accent color", msg, function()
        return { n = #Set.accentKeys, def = H.index(Set.accentKeys, ZeD.DEFAULT_ACCENT), now = H.index(Set.accentKeys, ZeD.currentAccent),
            row = ZeD.tr("UI_ZeD_WinMenu_Accent"), word = color }
    end)
    Q.step(2, function()
        H.msgShut()
        if S.src then ZeD.Messages.clear(S.src) end   -- (its line has done its work: keep_b looks for no note of this start)
    end)
    -- the Character window's own, another one than that (its default: the same as the whole interface's)
    H.byMenu("charAccent", "Character window's own accent", cw, function()
        -- (the color to stay away from is the whole interface's, not a default: it would look the same)
        return { n = #Set.accentKeys, def = H.index(Set.accentKeys, ZeD.currentAccent), now = H.index(Set.accentKeys, RT.cw()._accentKey),
            row = ZeD.tr("UI_ZeD_WinMenu_Accent"), word = color }
    end)
    H.look(K, function(l)
        local a = S.look0 or {}
        H.keep("look_char", l.char)
        H.keep("look_world", l.world)
        H.keep("look_base", l.base)
        H.keep("look_size", l.size)
        -- catches: picks that are saved but change nothing on the screen
        K.done(l.char ~= a.char and l.world ~= a.world and l.char ~= l.world and l.base ~= a.base and l.size ~= a.size,
            "they are drawn in the picked theme, accents and text size",
            "Character " .. tostring(a.char) .. " -> " .. tostring(l.char) .. ", World " .. tostring(a.world) .. " -> " .. tostring(l.world)
            .. ", window " .. tostring(a.base) .. " -> " .. tostring(l.base) .. ", letters " .. tostring(a.size) .. " -> " .. tostring(l.size))
    end)

    -- the Equip tab's own List and Doll buttons
    local E = H.part("set_equipView", "Equip tab as a figure")
    local function btn(v) return H.by(RT.cw()._equipViewZones, "view", v) end
    E.step(3, function() RT.charTab("equip") end)
    E.wait(5, 900, function() return H.settled(RT.cw(), "equip") and RT.cw()._equipSelected == nil and btn("doll") ~= nil end, function(ok)
        if not E.need(ok, "the Equip tab opens with its List and Doll buttons", "tab " .. tostring(RT.cw()._activeTab)) then return end
        if ZeD.EquipDoll.view() == "doll" then H.press(RT.cw()._drawerPanel, btn("list")) end   -- (the figure from before)
    end)
    E.step(6, function() H.press(RT.cw()._drawerPanel, btn("doll")) end)
    -- catches: the button that turns the tab over but is not saved
    E.step(6, function() H.isSet(E, "equipView", 2, "by its button") end)

    H.byOption("watchPlace", "Watch in the screen's corner", 2, 1)
    H.byOption("moodlePlace", "Moodles at another place", 3, 1)
    H.byOption("wornInList", "Worn and held things in the list", 2, 1)
    H.byOption("menuGuess", "Menu opens on its best guess", 2, 2)
    H.byOption("contextStyle", "Right-click menu's style", 2, 2)
    H.byOption("hudSee", "See-through for the HUD", 7, 1)
    H.byOption("hudFade", "HUD fades when left alone", 4, 2)
    H.byOption("hintStrip", "Hint strip", 3, 1)
    H.byOption("uiSounds", "Interface sounds", 3, 1)
    H.byOption("statusColors", "Status colors", 2, 1)
    H.byOption("mapFollow", "Map follows you as you walk", 2, 1)
    H.byOption("barFill", "Action bar filled red to green", 2, 1)
end
H.partSettings()

-- ===================================================================== 17. a filter on the inventory
function H.partFilter()
    local P = H.part("filter", "Filter on a container")
    P.step(3, function() RT.charTab("loot") end)
    P.wait(10, 600, function()
        local c = H.cc()
        return c ~= nil and c._inventory == S.p:getInventory() and c._zedFilter ~= nil and H.zoneStarts(c, "view:filter:") ~= nil and #(c._flatItems or {}) > 2
    end, function(ok)
        if not P.need(ok, "the inventory list has its Filter button") then return end
        local c = H.cc()
        if c._zedFilter.open then H.press(c, H.zoneStarts(c, "view:filter:")) end   -- (one from before: shut, which clears it)
        S.fltAll = #c._flatItems
    end)
    P.step(6, function() H.press(H.cc(), H.zoneStarts(H.cc(), "view:filter:")) end)
    P.wait(6, 200, function() local F = H.cc()._zedFilter; return F.open == true and F.field ~= nil and F.field:isReallyVisible() end, function(ok)
        if not P.need(ok, "a press on it opens its box") then return end
        local f = H.cc()._zedFilter.field
        S.flt = string.lower(S.hammer:getName())
        f.input:setText(S.flt)
        f.onFilter(f, S.flt)
        f.input:unfocus()
    end)
    P.wait(6, 200, function()
        local c = H.cc()
        return c._fres ~= nil and c._fres.ql == S.flt and c._fres.match[S.hammer] == true and #c._flatItems < S.fltAll
    end, function(ok)
        local c = H.cc()
        local st = H.md().ZeD_Filters or {}
        H.keep("filter", S.flt)
        -- catches: a word in the box that narrows nothing, or a filter that is not kept for the container
        P.done(ok and st["player"] == S.flt, "a word in its box leaves what it names, and is kept",
            tostring(S.flt) .. ": " .. #c._flatItems .. " of " .. tostring(S.fltAll) .. " rows, kept " .. tostring(st["player"]))
    end)
end
H.partFilter()

-- ===================================================================== 18. the two windows: size, place, the open tab, a saved place
-- a window on its Loot page, its drawer shut, standing still for ten frames
function H.still(w)
    local at = nil
    if w and w._activeTab == "loot" and math.floor(w._drawerEffW or 0) == 0 and not w.windowShaded and not w._rolled then
        at = tostring(w) .. math.floor(w:getX()) .. "," .. math.floor(w:getY()) .. "," .. math.floor(w:getWidth()) .. "," .. math.floor(w:getHeight())
    end
    if at ~= nil and at == S.stAt then S.stN = (S.stN or 0) + 1 else S.stN = 0 end
    S.stAt = at
    return S.stN >= 10
end
-- where it stands, as it is kept (design units), and how far that is off another reading (in pixels)
function H.place(w)
    local sc = H.scale()
    return { x = H.r2(w:getX() / sc), y = H.r2(w:getY() / sc), w = H.r2(w:getWidth() / sc), h = H.r2(w:getHeight() / sc) }
end
function H.near(a, b, keys)
    local ok = true
    for _, k in ipairs(keys) do if math.abs((a[k] or -9999) - (b[k] or 9999)) * H.scale() > 3 then ok = false end end
    return ok
end
function H.at(a) return tostring(a.x) .. "," .. tostring(a.y) .. " " .. tostring(a.w) .. " by " .. tostring(a.h) end
-- a drag from a point of the window, by so many design units (dx may be worked out from the window): the corner sizes
-- it, the title bar moves it
function H.pull(P, get, from, dx, dy)
    P.step(3, function()
        local w = get()
        w:bringToTop()
        w._lastTitleClick = nil   -- (a second press on the bar within half a second would roll the window up)
        local x, y = from(w)
        local ux = type(dx) == "function" and dx(w) or dx
        local d = { w = w, x = x, y = y, ax = w:getAbsoluteX() + x, ay = w:getAbsoluteY() + y, dx = math.floor(ux * H.scale()), dy = math.floor(dy * H.scale()) }
        S.pl = d
        X.at(d.ax, d.ay, true)
        w:onMouseDown(x, y)
        P.need(w._resizing == true or w.moving == true, "it can be taken there")
    end)
    P.step(3, function()
        local d = S.pl
        X.at(d.ax + d.dx, d.ay + d.dy, true)
        d.w:onMouseMove(d.dx, d.dy)
    end)
    P.step(6, function() S.pl.w:onMouseUp(S.pl.x, S.pl.y); X.back() end)
    Q.step(2, function()
        X.back()
        local w = S.pl and S.pl.w
        if w and w._resizing then w:onMouseUp(0, 0) end
        if w then w.moving = false end
    end)
end
function H.corner(w) return w:getWidth() - 3, w:getHeight() - 3 end
function H.bar(w) return math.floor(w:getWidth() / 2), math.floor(w:titleBarHeight() / 2) end
function H.partWindows()
    local C = H.part("char", "Character window")
    local W = H.part("world", "World window")
    local A = H.part("savepos", "Saved position of a window")
    C.step(3, function() RT.charTab("loot") end)
    W.step(1, function() RT.worldTab("loot") end)
    C.wait(5, 600, function() return H.still(RT.cw()) end, function(ok) C.need(ok, "its drawer shuts on Loot") end)
    W.wait(5, 600, function() return H.still(RT.ww()) end, function(ok) W.need(ok, "its drawer shuts on Loot") end)

    -- the Character window: taller, and its list 250 wide by its corner (less than a window opens with, on any screen),
    -- then by its title bar to the place that is saved
    C.step(2, function() S.c0 = H.place(RT.cw()) end)
    H.pull(C, RT.cw, H.corner, function(w) return 72 + 250 - H.place(w).w end, 60)
    C.step(8, function()
        local p = H.place(RT.cw())
        -- catches: a corner that no longer sizes the window
        C.need(math.abs(p.w - 322) < 8 and p.h > S.c0.h + 20, "a drag of its corner sizes it", H.at(S.c0) .. " -> " .. H.at(p))
    end)
    H.pull(C, RT.cw, H.bar, -60, 90)
    C.step(8, function() S.cA = H.place(RT.cw()) end)
    A.step(3, function()
        if not A.need(S.cA ~= nil and S.cA.y > S.c0.y + 20, "a drag of its title bar moves it", S.cA and H.at(S.cA)) then return end
        local ok, why = H.winMenu(RT.cw(), { ZeD.tr("UI_ZeD_WinMenu_SavePos") })
        A.need(ok, "the window's menu has Save position", why)
    end)
    A.step(5, function()
        local line = H.fileLine("ZeD_window_places.txt", "char|")
        H.keep("saved_r", H.r2(S.cA.x + S.cA.w))
        H.keep("saved_y", S.cA.y)
        -- catches: Save position that writes no place for this window
        A.done(line ~= nil and ZeD.WindowPlaces.has(RT.cw()), "Save position writes it down", H.at(S.cA) .. " | " .. tostring(line))
        ZeD.Messages.clear(ZeD.tr("UI_ZeD_WinMenu_SavedHead"))   -- (the note that says so)
    end)
    -- and on to where it is left
    H.pull(C, RT.cw, H.bar, 15, -45)
    H.pull(W, RT.ww, H.corner, 0, 40)
    H.pull(W, RT.ww, H.bar, 30, 60)
    C.step(8, function() S.cB = H.place(RT.cw()) end)
    W.step(1, function() S.wB = H.place(RT.ww()) end)

    -- shut and opened once, as he would in a play: what keep_b looks for is measured after it (a window opens fitted to
    -- the screen, so its list may stand a little narrower than it was left)
    C.step(5, function() RT.pairShut() end)
    C.wait(5, 300, function() return not RT.isOpen() end, function(ok) C.need(ok, "the pair can be shut") end)
    Q.step(3, function() if not S.dead then RT.pairOpen() end end)
    C.wait(10, 900, function() return RT.isOpen() and RT.cw() ~= nil and RT.ww() ~= nil and H.still(RT.cw()) end, function(ok)
        local p = H.place(RT.cw())
        for k, v in pairs(p) do H.keep("char_" .. k, v) end
        -- catches: a window that opens where it was not left, or at another size
        -- (its right edge, and a list no wider than it was: it may open narrower, so that a full card fits beside it)
        p.r, S.cB.r = H.r2(p.x + p.w), H.r2(S.cB.x + S.cB.w)
        C.done(ok and H.near(p, S.cB, { "r", "y", "h" }) and p.w <= S.cB.w + 2, "shut and opened, it stands where it was dragged, in the size it was given",
            "left at " .. H.at(S.cB) .. ", opens at " .. H.at(p))
    end)
    W.wait(5, 900, function() return H.still(RT.ww()) end, function(ok)
        local p = H.place(RT.ww())
        for k, v in pairs(p) do H.keep("world_" .. k, v) end
        W.done(ok and S.wB ~= nil and H.near(p, S.wB, { "x", "y", "h" }), "shut and opened, it stands where it was dragged, in the height it was given",
            "left at " .. H.at(S.wB or {}) .. ", opens at " .. H.at(p))
    end)
end
H.partWindows()

-- ===================================================================== 19. left up on purpose: none of it may come back
function H.partLeft()
    local function step(n, fn) Q.step(n, function() if not S.dead then fn() end end) end
    local function wait(n, max, cond, fn) Q.waitFor(n, max, function() return S.dead or cond() end, function(ok) if not S.dead then fn(ok) end end) end
    S.left = {}
    -- a word in the Craft tab's search box, then the map with the note in hand
    step(3, function() RT.worldTab("craft") end)
    wait(5, 900, function() return RT.ww()._craftState ~= nil and H.settled(RT.ww(), "craft") end, function()
        local f = RT.ww()._craftSearch
        f.input:setText("nail")
        f.onFilter(f, "nail")
        S.left[1] = RT.ww()._craftState.search == "nail" and "a search word" or nil
    end)
    step(5, function() RT.worldTab("maps") end)
    wait(10, 1200, H.mapUp, function() if not H.toolZone("text") then H.fold(true) end end)
    step(8, function()
        local z = H.toolZone("text")
        if z then H.press(RT.ww()._drawerPanel, z) end
        S.left[2] = RT.ww()._mapActiveTool == "text" and "a map tool in hand" or nil
    end)
    -- the inventory list turned over by its heading, the radio's face popped out, the Keyboard map, and the question
    -- before an entry of the log is deleted
    step(3, function()
        local c = H.cc()
        local z = H.zone(c, "hdr:name")
        if z then H.press(c, z) end
        S.left[3] = (c._sortCol == "name" and c._sortAsc == false) and "a list turned over" or nil
        RT.charTab("radio")
    end)
    wait(10, 600, function() return RT.cw()._radioFullZone ~= nil and H.settled(RT.cw(), "radio") end, function(ok)
        if ok then H.press(RT.cw()._drawerPanel, RT.cw()._radioFullZone) end
    end)
    step(10, function()
        S.left[4] = H.radioUp() ~= nil and "the radio's face popped out" or nil
        RT.charTab("journal")
    end)
    wait(10, 900, function() return H.settled(RT.cw(), "journal") and #(RT.cw()._journalDeleteZones or {}) > 0 end, function()
        local w = RT.cw()
        local z = H.by(w._journalDeleteZones, "entryIdx", 1)
        if z then H.press(w._drawerPanel, z) end
        S.left[5] = w._journalAsk ~= nil and "the question before a delete" or nil
    end)
    -- the pin of the World window's title bar: both its halves unpinned (what is unpinned rolls up two seconds after the
    -- pointer left: held off until the game is left)
    local U = H.part("pins", "Window pins")
    U.step(5, function()
        local w = RT.ww()
        w:bringToTop()
        w._outSince = getTimestampMs() + 900000
        local r = ZeD.Halves.pinRect(w, "right")
        if U.need(r ~= nil, "the World window's title bar has its pin") then
            X.at(w:getAbsoluteX() + r.x + r.w / 2, w:getAbsoluteY() + r.y + r.h / 2, false)
        end
    end)
    U.step(12, function() X.down = true end)
    U.step(12, function() X.down = false end)
    U.wait(5, 200, function() return not ZeD.Halves.isPinned(RT.ww(), "drawer") and not ZeD.Halves.isPinned(RT.ww(), "inv") end, function(ok)
        X.back()
        local t = H.md().ZeD_WinPinned or {}
        -- catches: a pin that turns nothing over, or one that is not written to the character
        U.done(ok and t.worldInv == false and t.worldTabs == false and t.charInv == true and t.charTabs == true,
            "a press on the World window's pin unpins it, and the Character window stays pinned",
            "World " .. tostring(t.worldInv) .. " and " .. tostring(t.worldTabs) .. ", Character " .. tostring(t.charInv) .. " and " .. tostring(t.charTabs))
    end)
    Q.step(1, function() X.back() end)
    step(5, function() H.winMenu(RT.cw(), { ZeD.tr("UI_ZeD_KMap_Title") }) end)
    step(15, function()
        S.left[6] = H.kmap() ~= nil and "the Keyboard map" or nil
        H.keep("char_tab", RT.cw()._activeTab)
        H.keep("world_tab", RT.ww()._activeTab)
        local all = {}
        for i = 1, 6 do if S.left[i] then all[#all + 1] = S.left[i] end end
        H.keep("left_up", table.concat(all, ", "))
        -- catches: a run that proves nothing about what must not come back, since it was never there
        Q.check(#all == 6 and RT.cw()._activeTab == "journal" and RT.ww()._activeTab == "maps", "set-up: what must not come back is up when the game is left",
            #all .. " of 6: " .. table.concat(all, ", ") .. " | tabs " .. tostring(RT.cw()._activeTab) .. " and " .. tostring(RT.ww()._activeTab))
    end)
    step(75, function() end)   -- (the windows write their place and their tab about once a second)
end
H.partLeft()

Q.mark()
-- ===================================================================== 20. the hand-over (also when the run ran out of time)
Q.step(1, function() X.back() end)
Q.step(1, function() H.wheelsShut() end)
Q.step(2, function()
    H.keep("run", S.run)
    local keys, copy = {}, {}
    for k, v in pairs(S.exp) do keys[#keys + 1] = k; copy[k] = v end
    table.sort(keys)
    S.p:getModData().ZeDQA_keep = copy
    local w = getFileWriter("zedqa_keep_expect.txt", true, false)
    for _, k in ipairs(keys) do if w then w:write(k .. "=" .. S.exp[k] .. string.char(13, 10)) end end
    if w then w:close() end
    Q.check(w ~= nil and #keys > 1, "set-up: what was set is written down for the second start", #keys .. " lines, run " .. tostring(S.run))
end)
Q.step(2, function()
    -- (the runner puts ModOptions.ini back when the game closes: stage_branch_run.ps1 -Then lays this copy down for keep_b)
    local r = getFileReader("ModOptions.ini", false)
    local w = getFileWriter("zedqa_reload_ini.txt", true, false)
    local n, zed = 0, 0
    local l = r and r:readLine()
    while l do
        if w then w:write(l .. string.char(13, 10)) end
        n = n + 1
        if string.find(l, "|ZeD_UI|", 1, true) then zed = zed + 1 end
        l = r:readLine()
    end
    if r then r:close() end
    if w then w:close() end
    Q.check(zed > 20, "set-up: the settings file is copied for the second start", n .. " lines, " .. zed .. " of them ZeD's")
end)
Q.start()
