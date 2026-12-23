-- ZeDUI/tools/qa/fx_maps.lua  (Dec 22 2026, QA; tag fx_maps): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- The fixes of the lots maps1 and maps2 pressed in the running game: the Maps tab (the side list, an extension's hold, the
-- note's preview, the kept maps, the marks' light inks), a paper map, the Journal (a long log, the kill rows, a flyer's
-- words, the recipes), the hand over a found thing, fishing (the look for water, the Reel in key), the controller's prompt
-- at a machine, the Forage tab, and a car (a kill at the wheel, the Vehicle tab's part list).
-- Ids: c07-B2 c07-B5 c07-S1 c07-S2 c07-S4, c11-B1 c11-B2 c11-B4 c11-B6 c11-S1 c11-S2, c12-B1 c12-B2 c12-B5 c12-B6 c12-B7
-- c12-S1, c13-S2, c37-S2, c50-B1; lines 33, 34, 37, 38, 42 and 43 of to_see_in_game.md. Not mended yet, so they fail for
-- now: maps2-1 (the Forage tab's figures with search mode off) and fx_maps-1 (a click on the map key's close box; found
-- while this was written). What is left out, with the reasons: fx_maps_notes.md.
-- Puts back: the theme, the map's style and its light map switch, the marks, the test list, the log, the kill count and
-- table, the recipe it learned, the page's Show, the world's rule on unknown recipes, the flyer he read, the things given,
-- his hands, search mode, the Interact button, the input mode, the generator, the zombie, the car, his place and the windows'
-- places.
if not RT then error("fx_maps: rt_kit.lua first") end
local Q = RT.make("fx_maps")
Q.maySkip = { "c11-B6 the kills fold's rows" }   -- (the fold is 1.2's: KillFold.lua is not on the stable line)
Q.maxMs = 270000   -- (the runner gives this script 300 s: the put-back runs before that)
local S, H, C = { undo = {} }, {}, {}   -- S: what the steps share, H: helpers, C: one function for each part
S.p, S.pn = RT.p, RT.pn

-- ===================================================================== helpers
function H.vis(o)
    local v = false
    if o then pcall(function() v = o:isReallyVisible() end) end
    return v
end
function H.r2(v) return type(v) == "number" and math.floor(v * 100 + 0.5) / 100 or tostring(v) end
function H.inside(z, x, y) return z ~= nil and x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h end
-- one function of a table (a module, an element) stood in for; the answer puts it back. What is still in place at the
-- end goes back then (H.undoAll), also when a step in between threw.
function H.stand(t, name, fn)
    local was, u = t[name], {}
    t[name] = fn
    u.back = function()
        if u.done then return end
        u.done = true
        t[name] = nil
        if t[name] ~= was then t[name] = was end   -- (an element's own function; else its class has it again)
    end
    S.undo[#S.undo + 1] = u
    return u.back
end
function H.undoAll() for i = #S.undo, 1, -1 do S.undo[i].back() end end
-- a function of a table counted: how often it ran, and the way back
function H.count(t, name)
    local was, c = t[name], { n = 0 }
    c.back = H.stand(t, name, function(...)
        c.n = c.n + 1
        return was(...)
    end)
    return c
end
function H.copy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = H.copy(v) end
    return o
end
-- the game's own words for globals, for the length of one call
function H.withGlobals(over, fn)
    local was = {}
    for k, v in pairs(over) do was[k] = _G[k]; _G[k] = v end
    local ok, err = pcall(fn)
    for k, v in pairs(was) do _G[k] = v end
    return ok, err
end
function H.mp() local w = RT.ww(); return w and w._worldMapPanel end
-- the drawer has stopped growing (its drawn width the same five looks running)
function H.settled(w)
    local e = w and w._drawerEffW
    if e ~= S.effW then S.effW, S.effN = e, 0; return false end
    S.effN = (S.effN or 0) + 1
    return S.effN >= 5
end
function H.mapReady()
    local m = H.mp()
    return m ~= nil and H.vis(m) and m._styleWanted == nil and H.settled(RT.ww())
end
-- a press in the World window's drawer at (x, y), as the engine hands it on
function H.drawer(x, y) local w = RT.ww(); w._drawerPanel:onMouseDown(x, y); w._drawerPanel:onMouseUp(x, y) end
function H.mid(z) return z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2) end
function H.zoneOf(list, id) for _, z in ipairs(list or {}) do if z.id == id then return z end end return nil end
-- the input mode: held on the mouse for the whole run, since nothing in here presses a real key or button that would tell
-- ZeD which one is in use; on the controller, its focus on window w, from padTake to padGive
function H.padTake(w)
    local F = RT.focus()
    ZeD.Input.Detector.setLockedMode("gamepad")
    S.padOn = true
    F.releaseFocus(S.pn)   -- (a map folded back leaves the focus on the World window, and a window that has it can not claim it)
    F.claimFocus(w)
end
function H.padGive()
    if not S.padOn then return end
    S.padOn = nil
    RT.focus().releaseFocus(S.pn)
    ZeD.Input.Detector.setLockedMode("kbm")
end
function H.modeBack()
    H.padGive()
    if not S.modeHeld then return end
    S.modeHeld = nil
    ZeD.Input.Detector.setLockedMode((S.lockWas == "kbm" or S.lockWas == "gamepad") and S.lockWas or nil)
end

-- ===================================================================== set-up
Q.step(10, function()
    local p = S.p
    S.snap = ZEDQA_LAYOUT_SNAP()
    S.md = p:getModData()
    local g = S.md.ZeD_Gamepad
    S.lockWas, S.modeHeld = g and g.inputModeLock, true
    ZeD.Input.Detector.setLockedMode("kbm")
    S.hands = { p:getPrimaryHandItem(), p:getSecondaryHandItem() }
    S.time0 = getGameTime():getTimeOfDay()
    S.home = { p:getX(), p:getY(), p:getZ() }
    S.look = { ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize }
    S.mapStyle, S.mapPaper = S.md.ZeD_MapStyle, S.md.ZeD_MapPaper
    S.mapLight = ZeD.Settings.mapLightOption:getValue()
    S.jrPage = ZeD.JournalTab._kept and ZeD.JournalTab._kept[S.pn]
    RT.pairOpen()
    -- (the inks: a pencil and a red pen to mark with, an eraser to change and to delete)
    S.pencil, S.redPen, S.eraser = RT.give("Base.Pencil"), RT.give("Base.RedPen"), RT.give("Base.Eraser")
    local w = RT.ww()
    if w and w._mapPopout then ZeD.MapsTab.closePopout(w, true) end
    Q.say("the look " .. tostring(S.look[1]) .. " " .. tostring(S.look[2]) .. " " .. tostring(S.look[3]) .. ", map style " .. tostring(S.mapStyle)
        .. ", light map " .. tostring(S.mapLight) .. ", clock " .. H.r2(S.time0) .. ", debug " .. tostring(getDebug()))
end)

-- ===================================================================== the Maps tab
-- the rows of the test list (their zones, top to bottom), seen or not
function H.rowSeen(w, z)
    local v = w._mapSideZone
    return v ~= nil and z.y >= v.y - 1 and z.y + z.h <= v.y + v.h + 1
end
function H.rowIn(w)
    for _, z in ipairs(w._mapExtZones or {}) do
        if z.row and z.sec == S.sec and H.rowSeen(w, z) then return z end
    end
    return nil
end
-- a row out of the list's view that lies over control b: the row, and a place both hold
function H.rowOver(w, b)
    for _, z in ipairs((b and w._mapExtZones) or {}) do
        if z.row and z.sec == S.sec then
            local x1, x2 = math.max(z.x, b.x), math.min(z.x + z.w, b.x + b.w)
            local y1, y2 = math.max(z.y, b.y), math.min(z.y + z.h, b.y + b.h)
            if x2 - x1 >= 4 and y2 - y1 >= 4 then
                local x, y = math.floor((x1 + x2) / 2), math.floor((y1 + y2) / 2)
                if not H.inside(w._mapSideZone, x, y) then return z, x, y end
            end
        end
    end
    return nil
end
function H.zoneText(z) return z and (math.floor(z.x) .. "," .. math.floor(z.y) .. " " .. math.floor(z.w) .. "x" .. math.floor(z.h)) or "none" end
function H.unfold()
    local w = RT.ww()
    if w and not w._mapPopout and w._mapPopoutZone then H.drawer(H.mid(w._mapPopoutZone)) end
end
function H.unfolded()
    local w, m = RT.ww(), H.mp()
    return w ~= nil and w._mapPopout ~= nil and m ~= nil and m._isPopoutMap == true and H.vis(m)
end
-- the map folded back by a press on what the drawer shows in its place
function H.fold()
    local w = RT.ww()
    if not (w and w._mapPopout) then return end
    if w._mapFoldZone then H.drawer(H.mid(w._mapFoldZone)) end
    if w._mapPopout then ZeD.MapsTab.closePopout(w, true) end
end
-- a tool's button (no id: the first mark's)
function H.tool(id)
    local w = RT.ww()
    for _, z in ipairs((w and w._mapToolZones) or {}) do
        if z.id == id or (id == nil and z.id ~= "text") then return z end
    end
    return nil
end
-- a tool picked by its button on panel at(); the full set is opened first when the row has no room for it
function H.pickTool(at, id)
    Q.step(3, function()
        local w, pan = RT.ww(), at()
        if pan and not H.tool(id) and w._mapDisclosureZone then pan:onMouseDown(H.mid(w._mapDisclosureZone)) end
    end)
    Q.step(5, function()
        local pan, z = at(), H.tool(id)
        if pan and z and RT.ww()._mapActiveTool ~= z.id then pan:onMouseDown(z.x + 2, z.y + 2) end
    end)
end
-- a choice of his open right-click menu, run as a click on it runs it
function H.choose(name)
    local ctx = getPlayerContextMenu(S.pn)
    local o = ctx and ctx:getOptionFromName(name) or nil
    if not (o and o.onSelect) or o.notAvailable then return false end
    o.onSelect(o.target, o.param1, o.param2)
    ctx:hideAndChildren()
    return true
end
function H.sideOff()
    if not S.sideOn then return end
    S.sideOn = nil
    local L = ZeD.MapsTabExt.list
    for i = #L, 1, -1 do if L[i].id == "qa_side" then table.remove(L, i) end end
    local w = RT.ww()
    if w then
        w._mapSideSecT, w._mapSideSec = nil, nil
        w._mapSideOpen, w._mapSideScroll = S.sideOpen, S.sideScroll
    end
end

function C.mapsOpen()
    Q.step(10, function()
        S.md.ZeD_MapStyle, S.md.ZeD_MapPaper = "survey", nil
        RT.worldTab("maps")
    end)
    Q.waitFor(10, 600, H.mapReady, function(ok)
        if ok and H.mp().style ~= "survey" then ZeD.MapsTab.setStyle(RT.ww(), "survey") end
        S.expanded = RT.ww() and RT.ww()._mapToolsExpanded
    end)
    Q.waitFor(5, 600, function() return H.mapReady() and H.mp().style == "survey" end, function(ok)
        local w, m = RT.ww(), H.mp()
        S.mapOk = Q.check(ok, "maps2 set-up: the Maps tab shows its Survey map", "tab " .. tostring(w and w._activeTab) .. ", map " .. tostring(m ~= nil)
            .. ", style " .. tostring(m and m.style) .. ", refused " .. tostring(w and w._mapBlocked))
        if not S.mapOk then return end
        -- before: the map carried no player number, so its menus were always the first player's
        Q.check(m.playerNum == S.pn, "c12-B6 the tab's map knows whose it is", "playerNum " .. tostring(m.playerNum))
    end)
end

-- the side list (a test extension fills it: Players On Map and Share Annotations use the same hook)
function C.side()
    Q.step(2, function()
        if not S.mapOk then return end
        local w = RT.ww()
        S.sideOpen, S.sideScroll = w._mapSideOpen, w._mapSideScroll
        local rows = {}
        for i = 1, 80 do   -- (enough to lie over the band below the list in the tallest window)
            local id = "r" .. i
            rows[i] = { key = id, title = "Row " .. i, activate = function() S.ran = id end }
        end
        S.sec = { key = "qa", title = "Test rows", rows = rows }
        ZeD.MapsTab.addExtension("qa_side", { order = 90,
            side = function() return S.sec end,
            armed = function() return S.armed == true end,
            mouseDown = function() S.downs = S.downs + 1; return true end,
            mouseUp = function() S.ups = S.ups + 1 end })
        S.sideOn = true
        w._mapSideOpen, w._mapSideScroll = true, 0
    end)
    Q.step(20, function()
        if not S.sideOn then return end
        local z = H.rowIn(RT.ww())
        if z then RT.ww()._mapSideScroll = z.h * 5 end   -- (some rows go out of the view over its top)
    end)
    Q.step(5, function()
        if not S.sideOn then return end
        local w = RT.ww()
        local row, x, y = H.rowOver(w, w._mapPopoutZone)
        if not Q.check(row ~= nil, "c12-B1 set-up: a row out of the list's view lies over the unfold button", "button " .. H.zoneText(w._mapPopoutZone)
            .. ", list " .. H.zoneText(w._mapSideZone) .. ", scroll " .. tostring(w._mapSideScroll)) then return end
        S.ran = nil
        H.drawer(x, y)
        -- before: the row nobody saw took the press and ran, and the map stayed folded
        Q.check(w._mapPopout ~= nil and S.ran == nil, "c12-B1 the unfold button unfolds the map with a hidden row over it",
            "pressed " .. x .. "," .. y .. ", unfolded " .. tostring(w._mapPopout ~= nil) .. ", row run " .. tostring(S.ran))
    end)
    Q.waitFor(20, 600, function() return RT.ww()._mapPopout == nil or H.unfolded() end, function(ok)
        local w = RT.ww()
        if not (S.sideOn and w and w._mapPopout) then return end
        local z = H.rowIn(w)
        S.ran = nil
        if z then w._mapPopout._contentPanel:onMouseDown(H.mid(z)) end
        -- (a guard: unfolded, the list docks beside the map, and a row in its view still runs)
        Q.check(z ~= nil and S.ran == z.row.key, "c12-B1 guard: a row in the list's view still runs, in the unfolded map", "row " .. tostring(z and z.id) .. ", ran " .. tostring(S.ran))
    end)
    Q.step(10, function() H.fold() end)
    -- an extension that took a press on the map, let go over another window (the map hears no release)
    Q.waitFor(10, 600, H.mapReady, function(ok)
        if not S.sideOn then return end
        local m = H.mp()
        if not Q.check(ok, "c12-B5 set-up: the map is back in the drawer") then return end
        S.armed, S.downs, S.ups = true, 0, 0
        m:onMouseDown(math.floor(m:getWidth() * 0.2), math.floor(m:getHeight() * 0.4))
        local held = m._extCapture ~= nil
        m:onMouseMoveOutside(0, 0)   -- (the pointer moves on, no button down)
        S.armed = false
        -- before: the map ended its drag and the extension was never told, so Draw On The Map drew on
        Q.check(held and S.downs == 1 and S.ups == 1 and m._extCapture == nil, "c12-B5 an extension hears the release the map never heard",
            "press taken " .. S.downs .. ", held " .. tostring(held) .. ", release heard " .. S.ups .. ", still held " .. tostring(m._extCapture ~= nil))
        m._extCapture, m.dragging, m.dragMoved = nil, false, false
    end)
    -- the controller goes down the list, past the last row in its view
    Q.step(3, function()
        if not S.sideOn then return end
        RT.ww()._mapSideScroll = 0
        H.padTake(RT.ww())
    end)
    Q.step(20, function()
        if not S.padOn then return end
        local w = RT.ww()
        local last = nil
        for _, z in ipairs(w._mapExtZones or {}) do if z.row and z.sec == S.sec and H.rowSeen(w, z) then last = z end end
        S.lastId = last and last.id
        local e = last and RT.focus().focusWhere(w, "worldTabContent", function(el) return el.id == S.lastId end) or nil
        S.padRow = Q.check(e ~= nil, "c12-B2 set-up: the controller is on the last row in the list's view", "row " .. tostring(S.lastId)
            .. ", scroll " .. tostring(w._mapSideScroll))
    end)
    for _ = 1, 3 do Q.step(5, function() if S.padRow then RT.padDir("down", RT.ww()) end end) end
    Q.step(8, function()
        if not S.padRow then return end
        local w = RT.ww()
        local e = RT.focus().getFocusedElement(w)
        local z = e and H.zoneOf(w._mapExtZones, e.id) or nil
        -- before: the list stayed where it was, the mark went on out of sight
        Q.check(z ~= nil and z.row ~= nil and z.id ~= S.lastId and H.rowSeen(w, z) and (w._mapSideScroll or 0) > 0,
            "c12-B2 the list follows the controller past the last row in its view", "from " .. tostring(S.lastId) .. " to " .. tostring(e and e.id)
            .. ", row " .. H.zoneText(z) .. ", list " .. H.zoneText(w._mapSideZone) .. ", scroll " .. tostring(w._mapSideScroll))
    end)
    Q.step(1, function() H.padGive() end)
end

-- under the Dark theme: the light map switch under a hidden row, and the marks' light inks
function C.dark()
    Q.step(5, function()
        if not S.mapOk then return end
        S.isDark = true
        if S.mapLight ~= 1 then ZeD.Settings.mapLightOption:setValue(1) end
        ZeD.applyTheme("dark", ZeD.currentAccent, ZeD.currentSize)
        RT.ww()._mapSideScroll = 0
    end)
    Q.waitFor(30, 600, H.mapReady, function()
        if not S.sideOn then return end
        local w = RT.ww()
        local sw = H.zoneOf(w._mapStyleZones, "light")
        local row, x, y = H.rowOver(w, sw)
        if Q.check(row ~= nil, "c12-B1 set-up: a row out of the list's view lies over the light map switch", "switch " .. H.zoneText(sw)
            .. ", list " .. H.zoneText(w._mapSideZone)) then
            local o = ZeD.Settings.mapLightOption
            S.ran = nil
            local v0 = o:getValue()
            H.drawer(x, y)
            local v1 = o:getValue()
            -- before: the row below the map took the press and ran, and the switch stayed
            Q.check(v0 == 1 and v1 == 2 and S.ran == nil, "c12-B1 the light map switch flips with a hidden row over it",
                "pressed " .. x .. "," .. y .. ", switch " .. tostring(v0) .. " to " .. tostring(v1) .. ", row run " .. tostring(S.ran))
            if v1 ~= v0 then H.drawer(x, y) end
            if o:getValue() ~= v0 then o:setValue(v0) end
        end
        H.sideOff()
    end)
    Q.waitFor(20, 600, H.mapReady, function(ok)
        if not S.mapOk then return end
        local N, m = ZeD.MapNotes, H.mp()
        local x, y = S.p:getX(), S.p:getY()
        S.m1, S.m2 = N.addSymbol("Star", x + 6, y + 6, 1), N.addSymbol("Star", x - 6, y + 6, 4)
        S.lit = Q.check(ok and S.m1 ~= nil and S.m2 ~= nil and N.inksOn(m) ~= N.INKS, "c11-S2 set-up: two marks on the dark Survey map",
            "marks " .. tostring(S.m1 ~= nil) .. " " .. tostring(S.m2 ~= nil) .. ", light inks " .. tostring(N.inksOn(m) ~= N.INKS))
        if not S.lit then return end
        -- (the pointer kept off the map: a mark under it is asked about for its own reasons)
        S.offX, S.offY = H.stand(m, "getMouseX", function() return -500 end), H.stand(m, "getMouseY", function() return -500 end)
    end)
    Q.step(10, function()
        if not S.lit then return end
        local N = ZeD.MapNotes
        S.asked, S.drawn = H.count(N, "isMark"), H.count(N, "lighten")
        S.red1, S.red2 = 0, 0
        local was = N.unlighten
        S.unlit = H.stand(N, "unlighten", function()
            S.red1, S.red2 = math.max(S.red1, S.m1:getRed()), math.max(S.red2, S.m2:getRed())
            return was()
        end)
    end)
    Q.step(31, function()
        if not S.lit then return end
        local N, m = ZeD.MapNotes, H.mp()
        S.asked.back(); S.drawn.back(); S.unlit(); S.offX(); S.offY()
        local n = N.panelAPI(m):getSymbolCount()
        -- before: every symbol of the map (its own labels too) was asked on every frame
        Q.check(S.drawn.n >= 15 and S.asked.n <= 3 * n, "c11-S2 the map's symbols are not asked about again on every frame", S.asked.n .. " asks in "
            .. S.drawn.n .. " frames, " .. n .. " symbols")
        local k = N.INKS_ON_DARK
        -- (a guard, to_see_in_game 38: the marks are still drawn in the light inks and keep their own color between frames)
        Q.check(math.abs(S.red1 - k[1].r) < 0.03 and math.abs(S.red2 - k[4].r) < 0.03 and math.abs(S.m1:getRed() - N.INKS[1].r) < 0.03
            and math.abs(S.m2:getRed() - N.INKS[4].r) < 0.03, "c11-S2 guard: both marks are drawn in the light inks and keep their own color",
            "drawn red " .. H.r2(S.red1) .. " and " .. H.r2(S.red2) .. ", kept " .. H.r2(S.m1:getRed()) .. " and " .. H.r2(S.m2:getRed()))
        getCore():TakeFullScreenshot("zqa_fx_maps_1_dark_marks.png")
    end)
    Q.step(5, function()
        H.marksBack()
        H.sideOff()
        H.lookBack()
    end)
end
function H.marksBack()
    local a, b = S.m1, S.m2
    S.m1, S.m2 = nil, nil
    if a then ZeD.MapNotes.remove(a) end
    if b then ZeD.MapNotes.remove(b) end
end
function H.lookBack()
    if not S.isDark then return end
    S.isDark = nil
    ZeD.applyTheme(S.look[1], S.look[2], S.look[3])
    local o = ZeD.Settings.mapLightOption
    if o:getValue() ~= S.mapLight then o:setValue(S.mapLight) end
    if ZeD.Settings.save then ZeD.Settings.save() end
end

-- an empty note box: the preview at the pointer shows the word the press puts down
function C.note()
    Q.waitFor(20, 600, H.mapReady, function() end)
    H.pickTool(function() return S.mapOk and RT.ww() and RT.ww()._drawerPanel end, "text")
    Q.step(5, function()
        if not S.mapOk then return end
        local w, m = RT.ww(), H.mp()
        if not Q.check(w._mapActiveTool == "text" and w._mapTextEntry ~= nil, "c12-B7 set-up: the note tool is in hand", "tool " .. tostring(w._mapActiveTool)) then return end
        S.noteOn = true
        S.noteWas = w._mapTextEntry:getText()
        w._mapTextEntry:setText("Camp")
        S.offX, S.offY = H.stand(m, "getMouseX", function() return 60 end), H.stand(m, "getMouseY", function() return 60 end)
        S.api, S.frames = H.count(ZeD.MapNotes, "panelAPI"), H.count(ZeD.MapNotes, "lighten")
    end)
    Q.step(12, function()
        if not S.noteOn then return end
        S.rate1 = S.api.n / math.max(1, S.frames.n)
        S.api.n, S.frames.n = 0, 0
        RT.ww()._mapTextEntry:setText("")
    end)
    Q.step(12, function()
        if not S.noteOn then return end
        local w = RT.ww()
        local rate2, f2 = S.api.n / math.max(1, S.frames.n), S.frames.n
        S.api.back(); S.frames.back(); S.offX(); S.offY()
        w._mapTextEntry:setText(S.noteWas or "")
        ZeD.MapsTab.putDownTool(w)
        w._mapToolsExpanded = S.expanded
        -- before: with nothing in the box no preview was drawn (it asks for the map's marks once a frame), and the press still put a note down
        Q.check(f2 >= 5 and S.rate1 >= 0.9 and math.abs(S.rate1 - rate2) < 0.3, "c12-B7 the note's preview is drawn with an empty box as with words in it",
            "asks a frame " .. H.r2(S.rate1) .. " with words, " .. H.r2(rate2) .. " empty, " .. f2 .. " frames")
    end)
end

-- a click on the middle of zone z of the World window's drawer, handed out as the engine hands it out: to the window, which
-- gives it to its children first
function H.click(w, z)
    local d, jo = w._drawerPanel, w.javaObject
    local x, y = H.mid(z)
    x, y = x + d:getAbsoluteX() - w:getAbsoluteX(), y + d:getAbsoluteY() - w:getAbsoluteY()
    jo:onMouseDown(x, y)
    jo:onMouseUp(x, y)
    return math.floor(x) .. "," .. math.floor(y)
end
-- the map key's close box (found while this script was written: the map under the key takes the press, MapsTab.lua
-- ZeD_WorldMap:onMouseDown, which never asks the extensions' controls)
function C.key()
    Q.step(5, function()
        if not S.mapOk then return end
        local w = RT.ww()
        S.keyWas = w._mapKeyOpen
        w._mapKeyOpen = nil
        local z = H.zoneOf(w._mapExtZones, "map:ext:key")
        if z then H.click(w, z) end
        S.keyByClick = w._mapKeyOpen == true   -- (its button is on the band, off the map: the same kind of click works there)
        if z and not w._mapKeyOpen then H.drawer(H.mid(z)) end
    end)
    Q.step(10, function()
        if not S.mapOk then return end
        local w = RT.ww()
        local z = H.zoneOf(w._mapExtZones, "map:key:close")
        if Q.check(z ~= nil and w._mapKeyOpen == true, "fx_maps-1 set-up: the map's key is open over the map", "close box " .. H.zoneText(z)
            .. ", opened by a click " .. tostring(S.keyByClick)) then
            local at = H.click(w, z)
            Q.check(not w._mapKeyOpen, "fx_maps-1 a click on the key's close box shuts the key", "pressed " .. at .. " in the window, key open "
                .. tostring(w._mapKeyOpen) .. ", the same click on its button opened it " .. tostring(S.keyByClick))
        end
        w._mapKeyOpen = S.keyWas
    end)
end

-- the map kept from one World window to the next (to_see_in_game 42)
function C.kept()
    Q.step(5, function()
        if not S.mapOk then return end
        local w, m = RT.ww(), H.mp()
        S.m0, S.w0 = m, w
        m.mapAPI:centerOn(S.p:getX() + 900, S.p:getY())
        w:close()
    end)
    Q.step(15, function()
        if not S.mapOk then return end
        S.shut = not ZeD_WorldWindow.isOpen(S.pn)
        ZeD_WorldWindow.openTab(S.pn, "maps")
    end)
    Q.waitFor(15, 600, H.mapReady, function(ok)
        if not S.mapOk then return end
        local w, m = RT.ww(), H.mp()
        -- before: every World window opened on this tab made a map of its own, and the last one's memory never came back
        Q.check(ok and S.shut and w ~= S.w0 and m ~= nil and m == S.m0, "c12-S1 the next World window shows the same map", "closed " .. tostring(S.shut)
            .. ", new window " .. tostring(w ~= S.w0) .. ", same map " .. tostring(m ~= nil and m == S.m0))
        local cx = m and m.mapAPI:getCenterWorldX()
        Q.check(cx ~= nil and math.abs(cx - S.p:getX()) < 40, "c12-S1 guard: it opens on him, not where it was left", "center x " .. H.r2(cx) .. ", he is at "
            .. H.r2(S.p:getX()))
        H.unfold()
    end)
    Q.waitFor(15, 600, H.unfolded, function(ok)
        if not S.mapOk then return end
        S.m1w = ok and H.mp() or nil
        if RT.ww() then RT.ww():close() end   -- (closed with the map unfolded)
    end)
    Q.step(15, function() if S.mapOk then ZeD_WorldWindow.openTab(S.pn, "maps") end end)
    Q.waitFor(15, 600, H.mapReady, function() if S.mapOk then H.unfold() end end)
    Q.waitFor(15, 600, H.unfolded, function(ok)
        if not S.mapOk then return end
        -- before: the unfolded map was kept with the World window and went with it, so every other press of the Map key made a new one
        Q.check(ok and S.m1w ~= nil and H.mp() == S.m1w, "c12-S1 the unfolded map is the same one after the World window was closed", "unfolded first " .. tostring(S.m1w ~= nil)
            .. ", now " .. tostring(ok) .. ", same map " .. tostring(ok and H.mp() == S.m1w))
        H.fold()
    end)
end

-- a paper map: a mark put on it, its color changed, taken off; each is sent on
function C.paper()
    function H.paperPan() local w = RT.ww(); return S.paper and w and w._mapPopout and w._mapPopout._contentPanel or nil end
    Q.waitFor(10, 600, H.mapReady, function()
        if not S.mapOk then return end
        local item = RT.give("Base.MuldraughMap")
        if not Q.check(item ~= nil, "c11-B2 set-up: a paper map of Muldraugh in the bag") then return end
        S.paper = item
        -- (its area is not made known on the world map: that would stay in the save)
        if MapUtils and MapUtils.revealKnownArea then S.reveal = H.stand(MapUtils, "revealKnownArea", function() end) end
        ZeD.PaperMap.open(item, S.pn, true)   -- (what the game's read ends in)
    end)
    Q.waitFor(10, 600, function()
        local w, m = RT.ww(), H.mp()
        return S.paper == nil or (w._mapPopout ~= nil and w._mapPaperItem == S.paper and m ~= nil and m._paperViewSet == true and H.vis(m))
    end, function(ok)
        if S.reveal then S.reveal() end
        if not S.paper then return end
        local w = RT.ww()
        if not Q.check(ok, "c11-B2 set-up: the paper map is open in ZeD's window", "window " .. tostring(w and w._mapPopout ~= nil)) then S.paper = nil; return end
        S.symApi = ZeD.MapNotes.panelAPI(H.mp())
        S.sym0, S.syncs = S.symApi:getSymbolCount(), 0
        local was = ZeD.MapNotes.sync   -- (not there before the fix)
        S.syncBack = H.stand(ZeD.MapNotes, "sync", function(mp)
            if mp and mp._paperItem ~= nil and mp._paperItem == S.paper then S.syncs = S.syncs + 1 end
            if was then return was(mp) end
        end)
    end)
    H.pickTool(function() return H.paperPan() end, nil)
    Q.step(5, function()
        if not S.paper then return end
        local w, m = RT.ww(), H.mp()
        local tool = w._mapActiveTool
        S.px, S.py = math.floor(m:getWidth() / 2), math.floor(m:getHeight() / 2)
        m:onMouseDown(S.px, S.py)
        m:onMouseUp(S.px, S.py)
        ZeD.MapsTab.putDownTool(w)
        w._mapToolsExpanded = S.expanded
        -- before: the mark went into this player's copy of the paper alone, and a server never heard of it
        Q.check(tool ~= nil and S.symApi:getSymbolCount() == S.sym0 + 1 and S.syncs == 1, "c11-B2 a mark put on a paper map is sent on",
            "tool " .. tostring(tool) .. ", marks " .. S.sym0 .. " to " .. S.symApi:getSymbolCount() .. ", sent " .. S.syncs)
    end)
    Q.step(10, function()
        if not S.paper then return end
        H.mp():onRightMouseDown(S.px, S.py)
        local n0 = S.syncs
        local ran = H.choose(ZeD.tr("UI_ZeD_Map_ChangeColor"))
        -- before: as the mark
        Q.check(ran and S.syncs == n0 + 1, "c11-B2 a mark's new color on a paper map is sent on", "menu row run " .. tostring(ran) .. ", sent " .. (S.syncs - n0))
    end)
    Q.step(10, function()
        if not S.paper then return end
        H.mp():onRightMouseDown(S.px, S.py)
        local n0 = S.syncs
        local ran = H.choose(getText("ContextMenu_Delete"))
        -- before: as the mark
        Q.check(ran and S.syncs == n0 + 1 and S.symApi:getSymbolCount() == S.sym0, "c11-B2 a mark taken off a paper map is sent on", "menu row run " .. tostring(ran)
            .. ", sent " .. (S.syncs - n0) .. ", marks " .. S.symApi:getSymbolCount())
    end)
    Q.step(3, function()
        if S.syncBack then S.syncBack() end
        local w = RT.ww()
        if w and w._mapPopout then ZeD.MapsTab.closePopout(w, true) end
        RT.worldTab("loot")
    end)
end
-- ===================================================================== the Journal
-- a press in the Character window's drawer
function H.char(x, y) local d = RT.cw()._drawerPanel; d:onMouseDown(x, y); d:onMouseUp(x, y) end
-- one of the Journal's pages by its tab (1 the log, 2 notebooks, 3 papers, 4 recipes)
function H.page(n)
    local w = RT.cw()
    for _, z in ipairs((w and w._journalTabZones) or {}) do
        if z.page == n then
            H.char(H.mid(z))
            return w._journalSubTab == n
        end
    end
    return false
end
function H.jz(id) local w = RT.cw(); return w and H.zoneOf(w._jrZones, id) or nil end

function H.logBack()
    if not S.logOn then return end
    S.logOn = nil
    S.md.ZeD_Journal = S.log
    local w = RT.cw()
    if w then
        w._journalCache, w._journalGroupCache = nil, nil
        if w._journalScroll then w._journalScroll:setScrollPos(0) end
    end
end
-- a log of 400 entries, all of one month
function C.log()
    Q.step(5, function() RT.charTab("journal") end)
    Q.waitFor(10, 400, function() local w = RT.cw(); return w ~= nil and w._activeTab == "journal" and w._journalTabZones ~= nil end, function(ok)
        local w = RT.cw()
        S.jrOk = Q.check(ok and H.page(1), "maps1 set-up: the Journal shows its Log", "tab " .. tostring(w and w._activeTab) .. ", page " .. tostring(w and w._journalSubTab))
        if not S.jrOk then return end
        local list = {}
        for i = 1, 400 do
            list[i] = { text = "Line " .. i .. " of a long log.", month = 6, day = 8, year = 1990, hour = 9, minute = 0, survivalDay = 1 }
        end
        S.log, S.logOn = S.md.ZeD_Journal, true
        S.md.ZeD_Journal = { entries = list }
        w._journalCache, w._journalGroupCache = nil, nil
        w._journalScroll:setScrollPos(0)
    end)
    Q.step(30, function()
        if not S.logOn then return end
        local w = RT.cw()
        local n = #(w._journalDeleteZones or {})
        -- before: every entry was drawn on every frame, in view or not, and left its delete box: 400
        Q.check(n > 0 and n <= 200, "c11-S1 a long log draws only the entries near its view", n .. " of 400 drawn, view " .. H.zoneText(w._journalView))
        w._journalScroll:setScrollPos(1)
    end)
    Q.step(12, function()
        if not S.logOn then return end
        local w = RT.cw()
        local v, last = w._journalView, nil
        for _, z in ipairs(w._journalDeleteZones or {}) do if z.entryIdx == 400 then last = z end end
        -- (a guard: the entries stepped over keep their height, so the last one still stands at the foot)
        Q.check(last ~= nil and v ~= nil and last.y >= v.y - 1 and last.y + last.h <= v.y + v.h + 1, "c11-S1 guard: scrolled to its foot the log shows its last entry",
            "entry 400 at " .. H.zoneText(last) .. ", view " .. H.zoneText(v))
        H.logBack()
    end)
end

function H.killsBack()
    if not S.killsOn then return end
    S.killsOn = nil
    S.p:setZombieKills(S.killsN)
    S.md.ZeD_Kills = S.killsT
    local w = RT.cw()
    if w then w._journalCache = nil end
end
-- his kill count and his kill table changed for ones of the test's: 2 kills known to both
function H.killsTake()
    S.killsN, S.killsT, S.killsOn = S.p:getZombieKills(), S.md.ZeD_Kills, true
    S.md.ZeD_Kills = nil
    S.p:setZombieKills(2)
    ZeD.KillTracker.data(S.p)
end
-- three kills the game counted for him that came with neither his hit nor his car
function C.kills()
    Q.step(2, function()
        if not S.jrOk then return end
        H.killsTake()
        S.p:setZombieKills(5)
        RT.cw()._journalCache = nil
    end)
    Q.step(20, function()
        if not S.killsOn then return end
        local d = RT.cw()._journalCache
        local sum = 0
        if d then
            sum = d.fireKills + d.carKills + d.explosionKills
            for _, c in ipairs(d.weaponCats) do sum = sum + c.count end
        end
        -- before: a kill with no row of its own was in the total alone, so the rows fell short of it (2 of 5)
        Q.check(d ~= nil and d.totalKills == 5 and sum == 5, "c11-B6 a kill no row took is under Other, so the rows add up", "total " .. tostring(d and d.totalKills) .. ", rows " .. sum)
        if d and d.kc then
            local n = 0
            for _, r in ipairs(d.kc.rows) do n = n + (r.count or 0) end
            Q.check(n == 5, "c11-B6 the kills fold's rows add up too", "total " .. tostring(d.kc.total) .. ", rows " .. n)
        else
            Q.skip("c11-B6 the kills fold's rows", "this line has no fold (KillFold.lua is 1.2's)")
        end
        H.killsBack()
    end)
end

function H.readBack()
    if not S.readId then return end
    S.p:getReadPrintMedia():remove(S.readId)
    S.readId = nil
end
-- a flyer he has read, open on the Papers page
function C.flyer()
    Q.step(2, function()
        if not S.jrOk then return end
        S.paperId = "ustoreitmuldraugh"
        if not S.p:isPrintMediaRead(S.paperId) then
            S.p:addReadPrintMedia(S.paperId)
            S.readId = S.paperId
        end
        local it = RT.give("Base.Flier")
        if it then
            it:getModData().printMedia = { id = S.paperId, title = "Print_Media_UStoreItMuldraugh_title", info = "Print_Media_UStoreItMuldraugh_info",
                text = "Print_Text_UStoreItMuldraugh_info" }
        end
        S.paperOn = Q.check(it ~= nil and H.page(3), "c37-S2 set-up: a flyer in the bag and the Papers page open", "page " .. tostring(RT.cw()._journalSubTab))
        -- (its title in the page's search: its row stands alone, however many papers the bag holds)
        if S.paperOn then RT.cw()._flyerSearchText = getText("Print_Media_UStoreItMuldraugh_title") end
    end)
    Q.waitFor(45, 400, function() return not S.paperOn or H.jz("paper:" .. S.paperId) ~= nil end, function() end)
    Q.step(10, function()
        if not S.paperOn then return end
        local s, z = RT.cw()._jr, H.jz("paper:" .. S.paperId)
        if z then H.char(z.x + 2, z.y + 2) end
        S.paperOn = Q.check(z ~= nil and s.paperOpen == S.paperId, "c37-S2 set-up: a press on the flyer's row opens it", "row " .. H.zoneText(z) .. ", open " .. tostring(s.paperOpen))
        if not S.paperOn then return end
        local c, was = { n = 0, made = 0, seen = {} }, ZeD.Print.words
        S.words = c
        c.back = H.stand(ZeD.Print, "words", function(m)
            local b = was(m)
            c.n = c.n + 1
            if not c.seen[b] then c.seen[b] = true; c.made = c.made + 1 end
            return b
        end)
    end)
    Q.step(25, function()
        if S.paperOn then
            local c = S.words
            c.back()
            -- before: its whole text was cut into stories again on every frame, a new list each time
            Q.check(c.n >= 5 and c.made == 1, "c37-S2 an open flyer's words are made once, not on every frame", c.n .. " asks, " .. c.made .. " lists made")
        end
        local w = RT.cw()
        if w and w._jr then w._jr.paperOpen = nil end
        if w then w._flyerSearchText = "" end
        H.readBack()
    end)
end

-- the Recipes page's rows as Show leaves them: is catalog entry e one of them
function H.listed(e)
    local w = RT.cw()
    local st = w and w._jrecipeState
    for _, rd in ipairs((st and st.filteredCache) or {}) do if rd.entry == e then return true end end
    return false
end
-- the page's list, once the whole of it stands (the code before the fix kept it under another name)
function H.recipeData() local w = RT.cw(); return w and (w._jrecipeData or w._jrecipeCache) or nil end
-- every recipe he learned since S.knew was noted taken from him again (learning one can bring others along)
function H.forget()
    if not S.knew then return end
    local list, gone = S.p:getKnownRecipes(), {}
    for i = 0, list:size() - 1 do
        local n = list:get(i)
        if not S.knew[n] then gone[#gone + 1] = n end
    end
    for _, n in ipairs(gone) do list:remove(n) end
    S.knew = nil
end
function H.recipesBack()
    H.forget()
    local w = RT.cw()
    local st = w and w._jrecipeState
    if S.showWas and st then st.show, st.showAll, st.activeCat, st.filterDirty = S.showWas.show, S.showWas.showAll, S.showWas.cat, true end
    S.showWas = nil
    if S.seeOff then getSandboxOptions():getOptionByName("SeeNotLearntRecipe"):setValue(false) end
    S.seeOff = nil
end
function C.recipes()
    Q.step(2, function()
        if not S.jrOk then return end
        -- (the world may hide recipes he does not know: listed for these checks, the rule put back after)
        local o = getSandboxOptions():getOptionByName("SeeNotLearntRecipe")
        if o:getValue() ~= true then S.seeOff = true; o:setValue(true) end
        S.t0, S.f0 = getTimestampMs(), 0
        S.recOn = Q.check(H.page(4), "maps1 set-up: the Journal's Recipes page is open")
    end)
    Q.waitFor(1, 1800, function()
        S.f0 = (S.f0 or 0) + 1
        return not S.recOn or H.recipeData() ~= nil
    end, function(ok)
        if not S.recOn then return end
        -- (to_see_in_game 33 asks how long the page stands empty; a number to read, not a check: the list is made ahead from the Journal's other pages)
        Q.say("to_see 33: the recipe list was whole " .. S.f0 .. " frames, " .. (getTimestampMs() - S.t0) .. " ms after the page opened")
        if not ok then S.recOn = Q.check(false, "maps1 set-up: the recipe list stands within half a minute") end
    end)
    -- (the second round: the rule above makes the list longer while the first one is under way, and rows moved down are missed by it)
    Q.waitFor(1, 1200, function()
        local s = S.recOn and RT.cw()._jrecipeScan
        return not S.recOn or (s ~= nil and s.rounds >= 2 and s.left == nil)
    end, function() end)
    Q.waitMs(1600)   -- (the rows are read again once a second: what the round found has to outlast that)
    Q.step(1, function()
        if not S.recOn then return end
        local w, list = RT.cw(), H.recipeData().recipes
        local known, said = 0, 0
        for _, rd in ipairs(list) do
            if rd.learned and rd.hasSkill then
                known = known + 1
                if rd.status == "craftable" or rd.status == "missing" then said = said + 1 end
            end
        end
        -- before: 15 rows were asked every 5 seconds and the next refresh, within the second, wiped the answers
        Q.check(known >= 30 and said >= known * 0.9, "c11-B1 the recipes he knows say whether he can make them", said .. " of " .. known .. " say it, " .. #list
            .. " listed, rounds " .. tostring(w._jrecipeScan and w._jrecipeScan.rounds))
        -- a recipe to learn: listed, his skill is enough, not learned
        local st, p = w._jrecipeState, S.p
        S.learn = nil
        for _, rd in ipairs(list) do
            local e = rd.entry
            if S.learn == nil and e.needLearn and e.recipe and e.source == "craft" and rd.hasSkill and not rd.learned
                and not p:isRecipeKnown(e.recipe, true) and e.recipe:characterHasRequiredSkills(p) then S.learn = e end
        end
        S.showWas = { show = st.show, showAll = st.showAll, cat = st.activeCat }
        ZeD.CraftingCore.setShow(st, "known")
        st.activeCat = "all"
    end)
    Q.step(15, function()
        if not S.recOn then return end
        local st = RT.cw()._jrecipeState
        S.learnOn = Q.check(S.learn ~= nil and #(st.filteredCache or {}) > 0 and not H.listed(S.learn), "c11-B4 set-up: Show Known leaves out a recipe he has not learned",
            tostring(S.learn and S.learn.name) .. ", " .. #(st.filteredCache or {}) .. " shown, search '" .. tostring(st.search) .. "'")
        if not S.learnOn then return end
        local list = S.p:getKnownRecipes()
        S.knew = {}
        for i = 0, list:size() - 1 do S.knew[list:get(i)] = true end
        S.p:learnRecipe(S.learn.name)   -- (as a magazine teaches it)
    end)
    Q.waitFor(1, 400, function() return not S.learnOn or H.listed(S.learn) end, function(ok)
        if S.learnOn then
            -- before: the list was filtered again only by a touch on Show, Sort or the search, so the new recipe stayed out
            Q.check(ok, "c11-B4 a recipe learned while the page is open joins Show Known by itself", tostring(S.learn.name) .. ", known now "
                .. tostring(S.p:isRecipeKnown(S.learn.recipe, true)) .. ", listed " .. tostring(ok))
        end
        H.recipesBack()
        if S.jrOk then H.page(1) end
    end)
end
-- ===================================================================== the pins, fishing, the controller's prompts
-- the pointer to a thing lying on the ground, placed by the game's own icon for it (to_see_in_game 37)
function C.pins()
    Q.step(2, function()
        local got = {}
        local mark = { setX = function(_, v) got.x = v end, setY = function(_, v) got.y = v end,
            setHomeOnOffsetX = function(_, v) got.ox = v end, setHomeOnOffsetY = function(_, v) got.oy = v end,
            setTexture = function() end, setRenderWidth = function() end, setRenderHeight = function() end }
        local find = setmetatable({ xCoord = 925.8, yCoord = 13040.2, character = S.p, worldMarker = mark,
            itemTexture = { getHeight = function() return 32 end } }, { __index = ISWorldItemIcon })
        find:setWorldMarkerPosition()
        local ox, oy = IsoUtils.XToScreen(0.8, 0.2, 0, 0), IsoUtils.YToScreen(0.8, 0.2, 0, 0)
        -- before: every find got the base icon's place, the middle of its tile less half its picture: 0 to the side
        Q.check(got.ox ~= nil and got.oy ~= nil and math.abs(got.ox - ox) < 1 and math.abs(got.oy - oy) < 1, "c50-B1 the hand points at the place on the tile where a found thing lies",
            "offset " .. H.r2(got.ox) .. "," .. H.r2(got.oy) .. ", the game's own " .. H.r2(ox) .. "," .. H.r2(oy))
    end)
end

-- the look for water round him, on dry ground, with a clock of the test's
function C.water()
    Q.step(2, function()
        local L = ZeD.FishingLog
        local t, at, n = getTimestampMs(), 0, 0
        local dry = { has = function() return false end }
        local square = { getProperties = function() return dry end }
        local cell = { getGridSquare = function() n = n + 1; return square end }
        local over = { getCell = function() return cell end, getTimestampMs = function() return t + at end }
        local function ask(ms)
            at, n = ms, 0
            local ok, err = H.withGlobals(over, function() L.water(S.p) end)
            return ok and n or tostring(err)
        end
        L._resetScan()
        local n1, n2, n3 = ask(0), ask(600), ask(6100)
        L._resetScan()
        -- before: the whole circle was read again every half second, also while he stood still (317, 317, 317)
        Q.check(n1 == 317 and n2 == 0 and n3 == 317, "c07-S4 standing still, the squares round him are not read again every half second",
            "squares read " .. tostring(n1) .. ", 0.6 s on " .. tostring(n2) .. ", 6.1 s on " .. tostring(n3))
    end)
end

-- the Fishing tab as with the line in the water, the pointer on its Reel in key
function H.reelKey()
    local w = RT.ww()
    for _, r in ipairs((w and w._fishTab and w._fishTab.band) or {}) do if r.b.id == "reel" then return r end end
    return nil
end
function H.handsBack()
    local p = S.p
    if p:getPrimaryHandItem() ~= S.hands[1] then p:setPrimaryHandItem(S.hands[1]) end
    if p:getSecondaryHandItem() ~= S.hands[2] then p:setSecondaryHandItem(S.hands[2]) end
end
function H.fishBack()
    if S.bandBack then S.bandBack() end
    if S.lineOut then S.lineOut() end
    S.bandBack, S.lineOut, S.held, S.reelOn = nil, nil, nil, nil
    if not S.rod then return end
    S.rod = nil
    ZeD.FishingLog._pull = nil
    RT.worldTab("loot")
    H.handsBack()
end
function C.reel()
    Q.step(5, function()
        S.rod = RT.give("Base.FishingRod")
        if not Q.check(S.rod ~= nil, "c07-B2 set-up: a fishing rod in the bag") then return end
        S.p:setPrimaryHandItem(S.rod)
        S.lineOut = H.stand(ZeD.FishingLog, "state", function() return "wait" end)
    end)
    Q.waitFor(10, 400, function() return S.rod == nil or RT.worldTab("fishing") end, function() end)
    Q.waitFor(10, 400, function() return S.rod == nil or (H.reelKey() ~= nil and H.settled(RT.ww())) end, function(ok)
        if not S.rod then return end
        local w, r = RT.ww(), H.reelKey()
        S.reelOn = Q.check(ok and r ~= nil, "c07-B2 set-up: the Fishing tab shows its Reel in key", "tab " .. tostring(w and w._activeTab) .. ", key " .. H.zoneText(r))
        if not S.reelOn then return end
        S.rx, S.ry = H.mid(r)
        local was = ZeD.FishingTab.drawBand
        -- (while the keys are drawn: the pointer on Reel in, the left button down when S.held says so)
        S.bandBack = H.stand(ZeD.FishingTab, "drawBand", function(panel, win, st, s, x, y, bw)
            local k = H.reelKey()
            if k then S.rx, S.ry = H.mid(k) end
            panel.getMouseX, panel.getMouseY = function() return S.rx end, function() return S.ry end
            local fine, err = H.withGlobals({ isMouseButtonDown = function(b) return b == 0 and S.held == true end },
                function() was(panel, win, st, s, x, y, bw) end)
            panel.getMouseX, panel.getMouseY = nil, nil
            if not fine then S.bandErr = err end
        end)
        S.held = true
    end)
    Q.step(8, function()
        if not S.reelOn then return end
        local got = ZeD.FishingLog.pulling()
        -- before: any button held down pulled the line while the pointer was on the key, wherever the press began
        Q.check(got == nil and S.bandErr == nil, "c07-B2 a button pressed elsewhere and held over Reel in does not pull the line", "pulling " .. tostring(got)
            .. ", error " .. tostring(S.bandErr))
        RT.ww()._drawerPanel:onMouseDown(S.rx, S.ry)
    end)
    Q.waitMs(900)
    Q.step(1, function()
        if not S.reelOn then return end
        S.pulled = ZeD.FishingLog.pulling()
        S.held = false
        RT.ww()._drawerPanel:onMouseUp(S.rx, S.ry)
    end)
    Q.waitMs(500)
    Q.step(1, function()
        if S.reelOn then
            local after = ZeD.FishingLog.pulling()
            -- (a guard: a press on the key itself pulls as long as it is held, past the 0.6 s of one press, and then no more)
            Q.check(S.pulled == "reel" and after == nil, "c07-B2 guard: Reel in held down pulls the line until it is let go", "held " .. tostring(S.pulled) .. ", let go " .. tostring(after))
        end
        H.fishBack()
    end)
end

-- the controller's prompt at a machine, asked as the game asks it
function H.genBack()
    if S.gen then S.gen:remove() end
    S.gen = nil
end
function C.prompts()
    Q.step(5, function()
        local p = S.p
        local bp, looks = ISButtonPrompt:new(S.pn), 0
        -- (the faces' switch, asked right before each look; it says on: ZeD setup's Devices row may have them off)
        local on = H.stand(ZeD.FacePop, "on", function() looks = looks + 1; return true end)
        -- (ZeD's own part of the game's ask, so nothing in his hands or beside him names the button first)
        for _ = 1, 40 do ZeD.FacePop.padPrompt(bp, IsoDirections.N) end
        on()
        -- before: every ask looked over both squares again (40 of 40; the game asks 56 to 112 times a frame)
        Q.check(looks >= 1 and looks <= 3, "c07-S1 no machine here: the prompt does not look again for every ask", looks .. " looks in 40 asks, prompt " .. tostring(bp.aPrompt))
        local x, y, z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
        for _, o in ipairs({ { 0, -1, IsoDirections.N }, { 1, 0, IsoDirections.E }, { 0, 1, IsoDirections.S }, { -1, 0, IsoDirections.W } }) do
            local sq = S.gen == nil and getCell():getGridSquare(x + o[1], y + o[2], z) or nil
            if sq and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then
                S.gen, S.genDir = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq), o[3]
            end
        end
        Q.check(S.gen ~= nil, "c07-B5 set-up: a generator on a free square beside him")
    end)
    Q.step(5, function()
        if not S.gen then return end
        local b = CharacterJoypadButtonBinding.Interact
        local was = b:getJoypadButton()
        local on = H.stand(ZeD.FacePop, "on", function() return true end)
        local bp = ISButtonPrompt:new(S.pn)
        b:setBinding(JoypadButton.X)
        local ok, err = pcall(function() bp:testInteractButtonAction(S.genDir) end)
        b:setDefault()
        if was and b:getJoypadButton() ~= was then b:setBinding(was) end
        on()
        H.genBack()
        -- before: the generator's name went on A, whatever button Interact is on
        Q.check(ok and bp.xPrompt ~= nil and bp.aPrompt == nil, "c07-B5 a machine's prompt is on the button Interact is bound to", "Interact on X: X says "
            .. tostring(bp.xPrompt) .. ", A says " .. tostring(bp.aPrompt) .. (ok and "" or ", " .. tostring(err)))
    end)
end
-- ===================================================================== the Forage tab, search mode off
S.pens = { "getBodyPenalty", "getExhaustionPenalty", "getClothingPenalty", "getWeatherPenalty", "getMovementVisionPenalty", "getLightLevelPenalty" }
function C.forage()
    Q.step(5, function()
        S.mgr = ISSearchManager.getManager(S.p)
        if S.mgr.isSearchMode then S.mgr:toggleSearchMode(false) end
        RT.worldTab("forage")
    end)
    Q.waitFor(10, 400, function()
        local w = RT.ww()
        return w ~= nil and w._activeTab == "forage" and w._forageSearchBtn ~= nil and H.settled(w)
    end, function(ok)
        local w = RT.ww()
        S.forageOn = Q.check(ok and not S.mgr.isSearchMode, "c07-S2 set-up: the Forage tab shows, search mode off", "tab " .. tostring(w and w._activeTab)
            .. ", search mode " .. tostring(S.mgr.isSearchMode))
        if not S.forageOn then return end
        S.radii, S.zones, S.shows = H.count(ISSearchManager, "getOverlayRadius"), H.count(forageSystem, "getDefinedZoneAt"), H.count(ZeD.ForagingTab, "dropTaken")
        S.t0 = getTimestampMs()
    end)
    Q.step(40, function()
        if not S.forageOn then return end
        local ms = getTimestampMs() - S.t0
        S.radii.back(); S.zones.back(); S.shows.back()
        local most = ms / 100 + 3   -- (the game itself works them out ten times a second)
        -- before: the radius (every trait and worn thing read for it) once and the zone twice on every frame
        Q.check(S.shows.n >= 20 and S.radii.n <= most and S.zones.n <= most, "c07-S2 the search radius and the zone are not worked out on every frame",
            S.radii.n .. " radius and " .. S.zones.n .. " zone asks in " .. S.shows.n .. " frames, " .. ms .. " ms")
        -- the game's own figures moved: every penalty off but panic, which takes half (or nothing, when about half is what shows now)
        S.net0 = RT.ww()._frameNetMod or 0
        S.panic = math.abs(S.net0 + 50) >= 25 and 0.5 or 1
        S.penBack = { H.stand(forageSystem, "getPanicPenalty", function() return S.panic end) }
        for _, k in ipairs(S.pens) do S.penBack[#S.penBack + 1] = H.stand(forageSystem, k, function() return 1 end) end
    end)
    Q.waitMs(800)
    Q.step(1, function()
        if S.forageOn then
            local w, mgr = RT.ww(), S.mgr
            local net, rad = w._frameNetMod or 0, w._frameRadius or 0   -- (what shows, read first: asking the game renews what the tab reads)
            local r = mgr:getOverlayRadius()
            local m = mgr.modifiers
            local truth = math.floor((m.panicPenalty * m.bodyPenalty * m.exhaustionPenalty * m.clothingPenalty * m.weatherPenalty * m.movementPenalty * m.lightPenalty
                * math.max(m.aimBonus, m.sneakBonus) - 1) * 100 + 0.5)
            for _, back in ipairs(S.penBack) do back() end
            mgr:getOverlayRadius()
            if Q.check(math.abs(truth - S.net0) >= 20, "maps2-1 set-up: the game's own net figure has moved", H.r2(S.net0) .. "% shown before, " .. truth .. "% now") then
                -- before the mend: with search mode off the tab shows what the game last worked out, when search mode was left or the save loaded
                Q.check(math.abs(net - truth) <= 3 and math.abs(rad - r) <= 0.3, "maps2-1 with search mode off the Forage tab shows the figures of now",
                    "net " .. H.r2(net) .. "% shown, " .. truth .. "% now; radius " .. H.r2(rad) .. " shown, " .. H.r2(r) .. " now")
            end
        end
        RT.worldTab("loot")
    end)
end
-- ===================================================================== a car
-- the bodies that lie near the zombie's place
function H.bodies()
    local out = {}
    for x = S.zx - 5, S.zx + 5 do
        for y = S.zy - 5, S.zy + 5 do
            local sq = getCell():getGridSquare(x, y, 0)
            local l = sq and sq:getStaticMovingObjects()
            for i = 0, (l and l:size() or 0) - 1 do
                local o = l:get(i)
                if instanceof(o, "IsoDeadBody") then out[#out + 1] = { sq = sq, body = o } end
            end
        end
    end
    return out
end
function H.zombieBack()
    local z = S.z
    S.z = nil
    if z and (z:getCurrentSquare() ~= nil or not z:isDead()) then
        z:removeFromWorld()
        z:removeFromSquare()
    end
end
-- a body the zombie still left, and the blood round its place
function H.sweep()
    if not S.zx then return end
    for _, b in ipairs(H.bodies()) do if not S.bodies0[b.body] then b.sq:removeCorpse(b.body, false) end end
    for x = S.zx - 4, S.zx + 4 do
        for y = S.zy - 4, S.zy + 4 do
            local sq = getCell():getGridSquare(x, y, 0)
            if sq then sq:removeBlood(false, false) end
        end
    end
    S.zx = nil
end
function H.homeBack()
    local p, h = S.p, S.home
    if p:getVehicle() ~= nil or (math.abs(p:getX() - h[1]) < 0.5 and math.abs(p:getY() - h[2]) < 0.5) then return end
    p:setX(h[1]); p:setY(h[2]); p:setZ(h[3])
    p:setLastX(h[1]); p:setLastY(h[2]); p:setLastZ(h[3])
end
function H.carBack()
    if S.marks then S.marks() end
    local part = S.part
    S.marks, S.part = nil, nil
    if part then part:setCondition(S.cond0) end
    H.killsBack()
    H.zombieBack()
    if S.v then
        ZeD.MechanicsTab.endLooks(S.p)
        ZEDQA_CAR_AWAY(S.v, S.key)   -- (he gets out, its key goes, the car goes a tick later)
        S.v, S.key = nil, nil
    end
    H.homeBack()
end
function H.mech() local w = RT.ww(); return w and w._mech or nil end
function C.car()
    Q.step(5, function()
        RT.worldTab("loot")
        ZEDQA_CAR_WAIT("Base.CarLightsPolice", "fx_maps", function(v) S.v, S.carDone = v, true end, function(why) S.carWhy, S.carDone = why, true end)
    end)
    Q.waitFor(10, 3600, function() return S.carDone == true end, function()
        local ok, why = false, S.carWhy
        if S.v then
            S.key = ZEDQA_CAR_PREP(S.v)
            ok, why = ZEDQA_CAR_ENTER(S.v, 0)
        end
        S.atWheel = Q.check(ok, "c11-B6 set-up: he sits at the wheel of a car", why)
    end)
    -- a zombie killed outright by the car, still on its feet as it dies (to_see_in_game 34)
    Q.step(10, function()
        if not S.atWheel then return end
        S.zx, S.zy, S.bodies0 = math.floor(S.v:getX()) + 4, math.floor(S.v:getY()), {}
        for _, b in ipairs(H.bodies()) do S.bodies0[b.body] = true end
        local list = getCell():getGridSquare(S.zx, S.zy, 0) and addZombiesInOutfit(S.zx, S.zy, 0, 1, nil, 0) or nil
        S.z = list and list:size() > 0 and list:get(0) or nil
        if S.z then S.z:setUseless(true) end
    end)
    Q.waitFor(3, 300, function() return not S.atWheel or S.z == nil or S.z:getCurrentSquare() ~= nil end, function()
        if not S.atWheel then return end
        local z = S.z
        if not Q.check(z ~= nil and z:getCurrentSquare() ~= nil and not z:isDead() and S.p:getVehicle() == S.v, "c11-B6 set-up: a zombie stands four tiles from the car",
            "zombie " .. tostring(z ~= nil) .. ", in the car " .. tostring(S.p:getVehicle() == S.v)) then return end
        H.killsTake()
        z:onHitByVehicle(S.v, 15, Vector2.new(1, 0), Vector2.new(0, 0))   -- (the game's own call when a car runs into one)
        local kd = ZeD.KillTracker.data(S.p)
        local sum = kd.fire + kd.vehicle + kd.explosion
        for _, n in pairs(kd.weapon) do sum = sum + n end
        -- before: only one that already lay on the ground was the car's; this one went into no row (Vehicle 0, the rows 2 of 3)
        Q.check(z:isDead() and S.p:getZombieKills() == 3 and kd.vehicle == 1 and sum == 3, "c11-B6 a standing zombie killed by the car counts under Vehicle",
            "dead " .. tostring(z:isDead()) .. ", kills 2 to " .. S.p:getZombieKills() .. ", Vehicle 0 to " .. kd.vehicle .. ", rows " .. sum)
        H.killsBack()
    end)
    Q.step(3, function() H.zombieBack() end)
    -- he gets out as the game lets him out, and looks at the car
    Q.step(10, function()
        if not S.atWheel then return end
        S.v:exit(S.p)
        S.v:setCharacterPosition(S.p, 0, "outside")
        triggerEvent("OnExitVehicle", S.p)
        RT.pairOpen()
    end)
    Q.step(30, function() if S.atWheel then ZeD.MechanicsTab.openFromAction(S.p, S.v, nil) end end)   -- (what the game's look at a car ends in)
    Q.waitFor(20, 600, function()
        local w, m = RT.ww(), H.mech()
        return not S.atWheel or (w ~= nil and w._activeTab == "vehicle" and m ~= nil and m.partsCache ~= nil and #(m.lastRows or {}) > 0 and H.settled(w))
    end, function(ok)
        if not S.atWheel then return end
        local w, m = RT.ww(), H.mech()
        S.mechOn = Q.check(ok and ZeD.MechanicsTab.isInspected(S.v), "c13-S2 set-up: the Vehicle tab lists the parts of the car he looked at", "tab " .. tostring(w and w._activeTab)
            .. ", looked at " .. tostring(ZeD.MechanicsTab.isInspected(S.v)) .. ", rows " .. #(m and m.lastRows or {}))
        if not S.mechOn then return end
        S.t0, S.caches, S.sections, S.looks = getTimestampMs(), 0, 0, 0
    end)
    Q.waitFor(1, 600, function()
        if not S.mechOn then return true end
        local c = H.mech().partsCache
        if c and c ~= S.lastC then S.lastC, S.caches = c, S.caches + 1 end
        if c and c.groups and c.groups ~= S.lastG then S.lastG, S.sections = c.groups, S.sections + 1 end
        S.looks = S.looks + 1
        return getTimestampMs() - S.t0 > 1500
    end, function()
        if not S.mechOn then return end
        -- before: all its parts were read into a new list every quarter second (6), and the sections and their order made on every frame, kept nowhere (0)
        Q.check(S.caches >= 1 and S.caches <= 2 and S.sections >= 1 and S.sections <= 2, "c13-S2 the car's part list is kept, not made again all the time",
            S.caches .. " lists and " .. S.sections .. " kept sets of sections in 1.5 s, " .. S.looks .. " frames")
        for _, q in ipairs(H.mech().partsCache.list) do
            if S.part == nil and not q.missing and not q.smashed and q.cond >= 50 then S.part, S.partId, S.cond0 = S.v:getPartById(q.id), q.id, q.cond end
        end
        if S.part then S.part:setCondition(S.cond0 - 30) end
    end)
    Q.waitMs(700)
    Q.step(1, function()
        if not S.mechOn then return end
        local q = S.part and H.mech().partById[S.partId]
        -- (a guard: the kept list is still read anew, a few parts a frame)
        Q.check(q ~= nil and q.cond == S.cond0 - 30, "c13-S2 guard: a part's new condition is in the list within the second", tostring(S.partId) .. " " .. tostring(S.cond0)
            .. " to " .. tostring(q and q.cond))
        if S.part then S.part:setCondition(S.cond0) end
        S.part = nil
        H.mech().scrollY = 0
        -- (a window somebody made very tall shows the whole list: as low as a new one for these steps, so that it scrolls)
        local w = RT.ww()
        if (H.mech().maxScroll or 0) <= 0 then S.wwH = w:getHeight(); w:setHeight(ZeD.T.px(420)) end
        H.padTake(w)
    end)
    -- the controller goes down the part list, past the last row in its view
    Q.step(20, function()
        if not S.mechOn then return end
        local m, last = H.mech(), nil
        for _, z in ipairs(m.lastRows or {}) do if z.y + z.h <= m.listClip.y + m.listClip.h then last = z end end
        S.lastId = last and last.id
        local e = last and RT.focus().focusWhere(RT.ww(), "worldTabContent", function(el) return el.id == S.lastId end) or nil
        S.partRow = Q.check(e ~= nil and (m.maxScroll or 0) > 0, "to_see 43 set-up: the controller is on the last part in the list's view", "row " .. tostring(S.lastId)
            .. ", the list scrolls " .. H.r2(m.maxScroll))
        if not S.partRow then return end
        local was = ZeD.Focus.mark
        S.marks = H.stand(ZeD.Focus, "mark", function(panel, x, y, w, h, o, r)
            if o and o.zone == "worldTabContent" then S.markY = y end
            return was(panel, x, y, w, h, o, r)
        end)
    end)
    for _ = 1, 4 do Q.step(5, function() if S.partRow then RT.padDir("down", RT.ww()) end end) end
    Q.step(8, function()
        if S.partRow then
            local m, e = H.mech(), RT.focus().getFocusedElement(RT.ww())
            local z, c = e and m.byId[e.id] or nil, m.listClip
            -- (a guard: rows out of view are not drawn any more, so the list has to follow for the mark to show)
            Q.check(z ~= nil and z.id ~= S.lastId and z.y >= c.y - 1 and z.y + z.h <= c.y + c.h + 1 and (m.scrollY or 0) > 0 and S.markY ~= nil and math.abs(S.markY - z.y) < 2,
                "to_see 43 the part list follows the controller past its last row in view, and the mark shows there", "from " .. tostring(S.lastId) .. " to " .. tostring(e and e.id)
                .. ", row " .. H.zoneText(z) .. ", list " .. H.zoneText(c) .. ", mark at " .. H.r2(S.markY) .. ", scroll " .. H.r2(m.scrollY))
        end
        H.padGive()
        local w = RT.ww()
        if w and S.wwH then w:setHeight(S.wwH) end
        S.wwH = nil
        if S.mechOn then RT.worldTab("loot") end
        S.mechOn = nil
        H.carBack()
    end)
    Q.step(20, function() H.sweep() end)
end
-- ===================================================================== the order, then the put-back
for _, part in ipairs({ "mapsOpen", "side", "dark", "note", "key", "kept", "paper", "log", "kills", "flyer", "recipes", "pins", "water", "reel", "prompts", "forage", "car" }) do
    C[part]()
end

Q.mark()
-- (each in a step of its own: one that throws does not keep the others from running. After a good run they find nothing to do)
for _, back in ipairs({ "undoAll", "modeBack", "sideOff", "marksBack", "lookBack", "logBack", "killsBack", "readBack", "recipesBack", "fishBack", "genBack",
    "handsBack", "carBack" }) do
    Q.step(2, function() H[back]() end)
end
Q.step(5, function()
    local mgr = ISSearchManager.getManager(S.p)
    if mgr.isSearchMode then mgr:toggleSearchMode(false) end
    RT.pairOpen()
    if not RT.ww() then ZeD_WorldWindow.open(S.pn) end   -- (left shut by the part that shuts it)
end)
Q.step(20, function()
    H.sweep()
    local w = RT.ww()
    if not w then return end
    if w._mapPopout then ZeD.MapsTab.closePopout(w, true) end
    if w._mapActiveTool then ZeD.MapsTab.putDownTool(w) end
    RT.worldTab("loot")
end)
Q.step(10, function()
    S.md.ZeD_MapStyle, S.md.ZeD_MapPaper = S.mapStyle, S.mapPaper
    local w = RT.cw()
    if w and w._journalTabZones and w._activeTab == "journal" and S.jrPage then H.page(S.jrPage) end
    ZeD.JournalTab._kept[S.pn] = S.jrPage
    RT.charTab("loot")
end)
Q.step(20, function()
    ZEDQA_LAYOUT_BACK(S.snap, "fx_maps")
    local p = S.p
    Q.say("put back: look " .. tostring(ZeD.currentBase) .. " " .. tostring(ZeD.currentAccent) .. " " .. tostring(ZeD.currentSize) .. ", map style " .. tostring(S.md.ZeD_MapStyle)
        .. ", light map " .. tostring(ZeD.Settings.mapLightOption:getValue()) .. ", kills " .. p:getZombieKills() .. ", at " .. H.r2(p:getX()) .. "," .. H.r2(p:getY())
        .. ", car " .. tostring(p:getVehicle() ~= nil) .. ", clock " .. H.r2(getGameTime():getTimeOfDay()))
end)
Q.start()
