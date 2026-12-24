-- ZeDUI/tools/qa/collections/look_width.lua  (Dec 23 2026, Build; tag lok): punch 346 in the running game. A window's edge
-- drawn in by its own resize (the pointer and the button stood in for), in Grid view and beside an open tab, then the pair
-- closed and opened; a narrow window rolled up and down; Reset both windows in Grid view; two lists side by side, picks by
-- mouse, by the controller's A, and by mouse again; an item's card open as the second list opens, and beside both as a tab
-- opens; the black radio's and the CD player's line of words (pictures).
--   py -3 whole_run.py 0 --look look_width --nodebug --wait 15 --gamecam [--ref punch-nov30]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails, S = 0, {}
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local p, IR, CW = getPlayer(), ZeD.InventoryRenderer, ZeD_CharacterWindow
local F, Det = ZeD.Input.Focus, ZeD.Input.Detector or ZeD.Input.InputDetector or ZeD.Input.Detect
local function win(k) return k == "c" and RT.cw() or RT.ww() end
local function cnt(k) return win(k)._mainContent end
local function side(k) return cnt(k):getWidth() end
local function units(px) return math.floor(px / (ZeD.T.scale or 1) + 0.5) end
local function near(a, b) return math.abs(a - b) <= 1 end
local function grid(k, on) IR.setGridKey(IR.containerKey(cnt(k)._inventory, p), on, p) end
-- the pointer and the button stood in for
local real = { down = isMouseButtonDown, x = getMouseX, y = getMouseY, ctrl = isCtrlKeyDown, shift = isShiftKeyDown }
local function hold(x, y, down)
    getMouseX, getMouseY = function() return x end, function() return y end
    isMouseButtonDown = function(b) if b == 0 then return down end return real.down(b) end
end
local function free() isMouseButtonDown, getMouseX, getMouseY, isCtrlKeyDown, isShiftKeyDown = real.down, real.x, real.y, real.ctrl, real.shift end
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
-- window k's free edge drawn by d units (in: less than nought); four steps
local function drag(k, d)
    step(300, function()
        local w = win(k)
        w._uiPrevDown = true
        local px = math.floor(d * ZeD.T.scale)
        w:_startResize(k == "c" and "w" or "e")
        local ax, ay = w:getAbsoluteX(), w:getAbsoluteY() + math.floor(w:getHeight() / 2)
        if k == "c" then hold(ax - px, ay, true) else hold(ax + w:getWidth() + px, ay, true) end
    end)
    step(500, function() local x, y = getMouseX(), getMouseY(); hold(x, y, false) end)
    step(300, free)
    step(400, function() S.got = side(k); say(k .. " let go at " .. units(S.got) .. " units") end)
end
local function shot(name) step(100, function() getCore():TakeFullScreenshot("look_width_" .. name .. ".png") end); step(2500, function() end) end
local function reopen() step(300, function() RT.pairShut() end); step(1200, function() RT.pairOpen() end); step(1800, function() end) end
local function tab(k, id) if k == "c" then return RT.charTab(id) end return RT.worldTab(id) end

step(500, function() free(); RT.pairOpen() end)
step(3000, function() ZeD_Window.resetLayout() end)
step(1500, function() for _, k in ipairs({ "c", "w" }) do say(k .. " starts at " .. units(side(k)) .. " units, scale " .. ZeD.T.scale) end end)
for _, k in ipairs({ "c", "w" }) do
    local name = k == "c" and "Character" or "World"
    -- Grid view, no tab
    step(300, function() grid(k, true) end)
    step(900, function() S.g0 = side(k); check(win(k)._gridHug ~= nil, name .. ": Grid view on", units(S.g0) .. " units") end)
    drag(k, -170)
    step(100, function() S.n = S.got; check(S.n < S.g0 - 50, name .. ", Grid view: drawn in", units(S.g0) .. " to " .. units(S.n)) end)
    reopen()
    step(100, function() check(near(side(k), S.n), name .. ", Grid view: closed and opened, as narrow as it was", units(S.n) .. ", back at " .. units(side(k))) end)
    if k == "w" then shot("grid_narrow") end
    -- rolled up to its title bar and down again
    step(300, function() local w = win(k); S.w0, S.x0 = w:getWidth(), w:getX(); w:setWindowShaded(true) end)
    step(900, function() win(k):setWindowShaded(false) end)
    step(900, function()
        local w = win(k)
        check(near(w:getWidth(), S.w0) and near(w:getX(), S.x0), name .. ": rolled up and down, as wide and in its place", S.w0 .. " at " .. S.x0 .. ", back " .. w:getWidth() .. " at " .. w:getX())
    end)
    -- back to a list: that width too, and never under a list's least
    step(300, function() grid(k, false) end)
    step(900, function() check(side(k) >= ZeD.T.px(200) - 1 and side(k) < S.g0 - 50, name .. ": back in List view, as narrow", units(side(k)) .. " units") end)
    drag(k, 120)
    step(100, function() S.l = S.got end)
    -- beside an open tab
    local id = k == "c" and "health" or "nutrition"
    step(300, function()
        if k == "w" then for _, t in ipairs(RT.tabs(RT.worldStrip())) do if t ~= "loot" then S.tab = t; break end end else S.tab = id end
        check(tab(k, S.tab), name .. ": the tab " .. tostring(S.tab) .. " opens", win(k)._activeTab)
    end)
    step(1500, function() check(near(side(k), S.l), name .. ": the list beside it keeps its width", units(S.l) .. ", now " .. units(side(k))) end)
    drag(k, -70)
    step(100, function() S.n = S.got; check(S.n < S.l - 20, name .. ", beside the tab: drawn in", units(S.l) .. " to " .. units(S.n)) end)
    if k == "c" then shot("tab_narrow") end
    reopen()
    step(100, function() check(near(side(k), S.n), name .. ", beside the tab: closed and opened, as narrow as it was", units(S.n) .. ", back at " .. units(side(k)) .. ", tab " .. tostring(win(k)._activeTab)) end)
    step(300, function() tab(k, "loot") end)
    step(1500, function() check(near(side(k), S.n), name .. ": the tab closed, the list as wide as it was drawn", units(S.n) .. ", now " .. units(side(k))) end)
end
-- Reset both windows in Grid view: the World window stays in its place
step(300, function() grid("w", true); grid("c", true) end)
step(800, function() ZeD_Window.resetLayout() end)
step(100, function() S.x0 = RT.ww():getX() end)
step(1500, function() local w = RT.ww(); check(near(w:getX(), S.x0) and w._anchorRightEdge == nil, "Reset both windows in Grid view: the World window stays put", S.x0 .. ", now " .. w:getX()) end)
step(300, function() grid("w", false); grid("c", false) end)
-- two lists side by side in the Character window
step(800, function()
    S.bag = instanceItem("Base.Bag_Schoolbag")
    p:getInventory():AddItem(S.bag); p:setClothingItem_Back(S.bag)
    S.left, S.right = {}, {}
    for _, t in ipairs({ "Base.Hammer", "Base.Screwdriver", "Base.Saw" }) do S.left[#S.left + 1] = S.bag:getItemContainer():AddItem(t) end
    for _, t in ipairs({ "Base.Apple", "Base.Axe", "Base.Banjo" }) do S.right[#S.right + 1] = p:getInventory():AddItem(t) end
end)
step(1500, function() check(CW.toggleColumn(S.bag:getItemContainer(), 0) and #RT.cw()._mcSelected == 1, "two lists side by side", #(cnt("c")._selectedContainers or {}) .. " columns") end)
step(1500, function() for i, cs in ipairs(cnt("c")._colStates or {}) do if cs.inventory == p:getInventory() then S.r = i else S.l = i end end; check(S.l and S.r, "each list has its place", tostring(S.l) .. ", " .. tostring(S.r)) end)
local function press(it, ctrl)
    local c, z = cnt("c"), nil
    for _, h in ipairs(c._hitZones or {}) do if h.id == it then z = h end end
    if not z then check(false, "the row is on screen", it:getName()); return end
    local x, y = z.x + math.floor(z.w * 0.6), z.y + math.floor(z.h / 2)
    c._zedLastClick, c._emptyPress = nil, nil
    local over = c.isMouseOver
    hold(c:getAbsoluteX() + x, c:getAbsoluteY() + y, false)
    isCtrlKeyDown = function() return ctrl == true end
    c.isMouseOver = function() return true end
    c:onMouseDown(x, y); c:onMouseUp(x, y)
    c.isMouseOver = over
    free()
end
local function picks(i) local n, cs = {}, cnt("c")._colStates[i]; for it in pairs(cs.selectedItems or {}) do n[#n + 1] = it:getName() end; table.sort(n); return table.concat(n, ", ") end
local function words() return "left: " .. picks(S.l) .. " | right: " .. picks(S.r) end
local function names(...) local n = {}; for _, it in ipairs({ ... }) do n[#n + 1] = it:getName() end; table.sort(n); return table.concat(n, ", ") end
step(300, function() press(S.right[1], true) end)
step(300, function() press(S.right[2], true) end)
step(300, function() press(S.left[1], true) end)
step(400, function() check(picks(S.r) == names(S.right[1], S.right[2]) and picks(S.l) == names(S.left[1]), "the mouse: two on the right, one on the left", words()) end)
step(300, function() S.mode = p:getModData().ZeD_Gamepad and p:getModData().ZeD_Gamepad.inputModeLock; Det.setLockedMode("gamepad"); F.claimFocus(RT.cw()) end)
step(900, function() check(picks(S.r) == names(S.right[1], S.right[2]) and picks(S.l) == names(S.left[1]), "the controller comes: both lists keep their picks", words() .. ", mode " .. tostring(Det.getMode(0))) end)
shot("lists_pad")
step(300, function() Det.setLockedMode("kbm") end)
step(900, function() check(picks(S.r) == names(S.right[1], S.right[2]) and picks(S.l) == names(S.left[1]), "back to the mouse: the right list's picks are there", words() .. ", mode " .. tostring(Det.getMode(0))) end)
step(300, function() Det.setLockedMode("gamepad"); F.claimFocus(RT.cw()) end)
step(900, function()
    check(F.focusWhere(RT.cw(), "charMainInv", function(e) return e.item == S.right[3] end), "the controller goes to a row of the right list", S.right[3]:getName())
end)
step(500, function() RT.padDown(Joypad.AButton, RT.cw()); F.qaButton("A", true) end)
step(120, function() F.qaButton("A", false) end)
step(700, function() F.qaButton("A", nil); check(picks(S.r) == S.right[3]:getName() and picks(S.l) == "" and RT.cw()._drawerItem == S.right[3], "A on it: it alone is picked, in its own list, and its card opens", words() .. ", card " .. tostring(RT.cw()._drawerItem and RT.cw()._drawerItem:getName())) end)
step(300, function() Det.setLockedMode(S.mode) end)
step(500, function() CW.toggleColumn(S.bag:getItemContainer(), 0) end)
step(1200, function() check(#(RT.cw()._mcSelected or {}) == 0 and near(units(side("c")), 372), "the lists closed: one list at its own width", units(side("c")) .. " units") end)
-- an item's card and the columns: the card open, a bag beside the list; then a card beside both and a tab over it
local function right() local w = RT.cw(); return w:getX() + w:getWidth() end
step(500, function() S.edge, S.u = right(), units(side("c")); press(S.right[1]) end)
step(1500, function() check(RT.cw()._drawerItem == S.right[1], "one list: a click opens the item's card", tostring(RT.cw()._drawerItem and RT.cw()._drawerItem:getName())) end)
step(300, function() CW.toggleColumn(S.bag:getItemContainer(), 0) end)
step(1800, function() check(#(RT.cw()._mcSelected or {}) == 1 and #(cnt("c")._selectedContainers or {}) == 2, "the card open, a bag beside the list: the second list stays", #(cnt("c")._selectedContainers or {}) .. " columns") end)
step(100, function() check(near(right(), S.edge), "and the window's right edge is in its place", S.edge .. ", now " .. right()) end)
step(300, function() press(S.left[1]) end)
step(1500, function() check(RT.cw()._drawerItem == S.left[1] and #(RT.cw()._mcSelected or {}) == 1, "a card opens beside both lists", tostring(RT.cw()._drawerItem and RT.cw()._drawerItem:getName()) .. ", " .. #(cnt("c")._selectedContainers or {}) .. " columns") end)
shot("card_columns")
step(300, function() RT.charTab("health") end)
step(1500, function() check(#(RT.cw()._mcSelected or {}) == 0 and near(units(side("c")), S.u), "a tab over it: one list, as wide as before", S.u .. ", now " .. units(side("c"))) end)
step(300, function() RT.charTab("loot") end)
step(1500, function() check(near(units(side("c")), S.u) and near(right(), S.edge), "the tab closed: as wide, its right edge in its place", S.u .. ", now " .. units(side("c")) .. "; edge " .. S.edge .. ", now " .. right()) end)
-- the radio's and the CD player's line
local function face(ft, chan, name)
    step(500, function()
        S.radio = p:getInventory():AddItem(ft)
        local dd = S.radio:getDeviceData()
        dd:setHasBattery(true); dd:setPower(1); dd:setIsTurnedOn(true)
        if chan then dd:setChannel(chan) end
        p:setPrimaryHandItem(S.radio)
    end)
    step(1200, function() say(name .. ": the Radio tab " .. tostring(RT.charTab("radio")) .. ", on " .. tostring(S.radio:getDeviceData():getIsTurnedOn())) end)
    step(2500, function() getCore():TakeFullScreenshot("look_width_" .. name .. "_1.png") end)
    step(2600, function() getCore():TakeFullScreenshot("look_width_" .. name .. "_2.png") end)
    step(2500, function() p:setPrimaryHandItem(nil); p:getInventory():Remove(S.radio) end)
end
face("Base.RadioBlack", 101200, "radio_black")
face("Base.CDplayer", nil, "cd_player")
step(500, function()
    free()
    say("errors at the end: " .. tostring(getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or "?"))
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; free(); say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start")
