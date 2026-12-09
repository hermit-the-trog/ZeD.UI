-- ZeDUI/tools/qa/nearby_check.lua  (Dec 8 2026, QA; tag nb1)
-- Punch 305 in game: Nearby loot as one list (NearbyLoot.lua; ZeD setup, Windows, "Nearby loot": Columns or One list).
-- Run after zedqa_prelude.lua and rt_kit.lua (nearby_check.txt), at 4K and in a 1280x800 window.
-- The scene, built beside the character at the QA home: two kitchen counters (counter A: two cans of corn and bread;
-- counter B: one can of corn and a hammer), a crate (sneakers, bleach, a watch), a pile on the floor (a baseball bat,
-- a spoon) and a padlocked crate (a pot). Every check restocks it first.
--   1. the setting: Columns with two columns open; ZeD setup's row and its help (the pause menu, Options, ZeD setup),
--      stepped to One list and applied: the columns close and the round box shows; Lite leaves the row out and the
--      one list off
--   2. the round box: strip row 1, its heading "Nearby: N places", the Floor down in the list, every thing in reach in
--      it, the locked crate's things not
--   3. the From column: a counter's name, the Floor, "2 places" for the corn (two counters); a sort by each header
--   4. taking: Take all (each place in turn, nearest first, the locked crate left), a drag of the corn stack out, a
--      double-click, X on a row, the card's Grab, two marked rows then Take marked, and a stop mid-take (the game's
--      own stop on a move: the running action's forceStop) leaves the later places as they were
--   5. drops from the Character window onto the one list, the round box and the World window's title: each lands in
--      the container the character faces; "No room" over that container when it is full
--   6. the pad: A on strip row 1 shows the one list and goes to its first row; X on the round box takes all; RB from
--      the rows goes round the containers with the round box in the round
--   7. the locked crate: not in the one list, still on the strip
--   8. One list turned off with the round box shown: the window's own pick takes its place
-- The mouse's own pointer can't be moved by a script: the list's own handlers are called with the row's spot, and
-- "the pointer is over" is answered for the drop target (bx_inventory.lua's way). Pictures nb1_<4k|deck>_*.png.
-- grep "ZEDQA nb1".
local TAG = "nb1"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local fails, passes = 0, 0
local function check(ok, what, why)
    if ok then passes = passes + 1; say("PASS " .. what)
    else fails = fails + 1; say("FAIL " .. what .. (why and (": " .. tostring(why)) or "")) end
    return ok
end
local pn = 0
local p = getPlayer()
local N = ZeD.NearbyLoot
local IR = ZeD.InventoryRenderer
local F, Det = ZeD.Input.Focus, ZeD.Input.Detector
local MM = ZeD.MainMenu
local OPT = ZeD.Settings.nearbyLootOption
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local S = { made = {}, places = {} }
local err0 = 0
pcall(function() err0 = getLuaDebuggerErrorCount() end)
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n - err0 end

-- ------------------------------------------------------------------ a step list run one tick at a time
local Q = { list = {}, i = 1 }
local function now() return getTimestampMs() end
local function step(fn) Q.list[#Q.list + 1] = { k = "do", fn = fn } end
local function wait(sec) Q.list[#Q.list + 1] = { k = "wait", sec = sec } end
-- waitFor: fn() true within sec, then after(ok) (a check unless after is given)
local function waitFor(fn, sec, label, after) Q.list[#Q.list + 1] = { k = "until", fn = fn, sec = sec, label = label, after = after } end
local function drive(tick, sec) Q.list[#Q.list + 1] = { k = "drive", tick = tick, sec = sec } end

-- ------------------------------------------------------------------ the windows
local function ww() return RT.ww() end
local function cw() return RT.cw() end
local function wc() local w = ww(); return w and w._mainContent end
local function cc() local w = cw(); return w and w._mainContent end
local function proxy() local w = ww(); return w and w._zedNearby end
local function refresh() pcall(function() ww()._containerTimer = 30 end) end
local function idxOf(inv)
    for i, c in ipairs((ww() and ww()._containers) or {}) do if c.inventory == inv then return i end end
    return nil
end
local function floorIdx()
    for i, c in ipairs((ww() and ww()._containers) or {}) do if c.isFloor then return i end end
    return nil
end
local function showIdx(i) pcall(function() ZeD_WorldWindow._showAlone(ww(), wc(), i) end) end
local function shot(name)
    local f = TAG .. "_" .. SIZE .. "_" .. name .. ".png"
    pcall(function() getCore():TakeFullScreenshot(f) end)
    say("shot " .. f)
end
local function shotStep(name) step(function() shot(name) end); wait(SIZE == "4k" and 2.5 or 1) end

-- ------------------------------------------------------------------ the pointer and drags (bx_inventory.lua's way)
local function zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
local function mid(z) return z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2) end
local function click(c, z) local x, y = mid(z); c:onMouseDown(x, y); c:onMouseUp(x, y) end
local function withGlobals(over, fn)
    local was = {}
    for k, v in pairs(over) do was[k] = _G[k]; _G[k] = v end
    local ok, err = pcall(fn)
    for k, v in pairs(was) do _G[k] = v end
    return ok, err
end
local fake = nil
local function fakeOn(x, y)
    if not fake then fake = { getMouseX, getMouseY } end
    getMouseX = function() return x end
    getMouseY = function() return y end
end
local function fakeOff() if fake then getMouseX, getMouseY = fake[1], fake[2]; fake = nil end end
-- every drop target answers "the pointer is not over me" but target; extra: more answers { object, key, value }
local held = {}
local function overOn(target, extra)
    local function set(o, k, v) held[#held + 1] = { o, k, rawget(o, k) }; o[k] = v end
    local panels = {}
    for _, w in ipairs({ cw(), ww() }) do
        if w then
            for _, k in ipairs({ "_mainContent", "_contentPanel", "_containerStrip" }) do
                local o = w[k]
                if o then local dup = false; for _, q in ipairs(panels) do if q == o then dup = true end end; if not dup then panels[#panels + 1] = o end end
            end
        end
    end
    for _, o in ipairs(panels) do local on = o == target; set(o, "isMouseOver", function() return on end) end
    local hud = nil
    pcall(function() hud = ZeD.Belt.getHUD(pn) end)
    if hud and hud ~= target then set(hud, "getMouseX", function() return -1 end) end
    for _, e in ipairs(extra or {}) do set(e[1], e[2], e[3]) end
end
local function overOff()
    for i = #held, 1, -1 do local s = held[i]; s[1][s[2]] = s[3] end
    held = {}
end
local function at(o, x, y) return { { o, "getMouseX", function() return x end }, { o, "getMouseY", function() return y end } } end
local grabAt = { 0, 0 }
local function grab(src, item)
    local z = zone(src, item)
    if not z then return false, "the row is not on screen" end
    local x, y = mid(z)
    src._zedLastClick = nil
    local okD, errD = pcall(function() src:onMouseDown(x, y) end)
    if not okD then return false, "the press threw: " .. tostring(errD) end
    local d = src._drag
    if not (d and d:isPending()) then return false, "the press began no drag" end
    d:checkThreshold(d.startX + 40, d.startY + 40)
    if not d:isActive() then pcall(function() d:cancel() end); return false, "the drag did not start" end
    grabAt = { x, y }
    return true
end
local function let(src, target, extra)
    overOn(target, extra)
    local ok, err = pcall(function() src:onMouseUpOutside(grabAt[1], grabAt[2]) end)
    overOff()
    return ok, err
end
local function dragTo(src, item, target, extra)
    local ok, why = grab(src, item)
    if not ok then return false, why end
    return let(src, target, extra)
end
local function cancelDrags()
    for _, c in ipairs({ cc(), wc() }) do
        pcall(function() local d = c._drag; if d and (d:isActive() or d:isPending()) then d:cancel(); c:setCapture(false) end end)
    end
    pcall(function() ISMouseDrag.dragging = nil end)
end
-- a strip's zone for container index i (0: the round box)
local function stripZone(i)
    local st = ww() and ww()._containerStrip
    for _, z in ipairs((st and st._hitZones) or {}) do
        if z.id == i or z.id == ("cnt:" .. i) then return st, z end
    end
    return st, nil
end
-- the band's button by id ("take"): its word, and a press as a click (else ContainerControls.press)
local function bandSpec(c, id)
    for i, h in ipairs((c and c._cc and c._cc.hits) or {}) do if h.spec and h.spec.id == id then return h.spec, i end end
    return nil
end
local function press(c, id)
    local spec, i = bandSpec(c, id)
    if not spec then return false, "no " .. id .. " button" end
    if not spec.enabled then return false, tostring(spec.label) .. " is off" end
    local z = zone(c, "cc:" .. i)
    return pcall(function()
        if z and z.w > 0 then c:onMouseDown(mid(z)) else ZeD.ContainerControls.press(c, i) end
    end)
end

-- ------------------------------------------------------------------ the pad
local function focusRow(pred) return F.focusWhere(ww(), "worldMainInv", function(e) return e.item ~= nil and pred(e) end) end
local function focusStrip1() return F.focusWhere(ww(), "worldContainerStrip", function(e, i) return i == 1 end) end
local function focused()
    local w = F.getFocusedWindow(pn)
    local z = w and F.getFocusedZone(w)
    local e = w and F.getFocusedElement(w)
    return w, z and z.zone, e
end
local function padTap(name, btn)
    step(function() F.qaButton(name, true); F.dispatchJoypadDown(ww(), btn) end)
    wait(0.1)
    step(function() F.qaButton(name, false) end)
    wait(0.1)
    step(function() F.qaButton(name, nil) end)
    wait(0.4)
end

-- ------------------------------------------------------------------ the scene
local function inv() return p:getInventory() end
local function sqAt(dx, dy) return getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ())) end
local function itemType(list)
    for _, ft in ipairs(list) do
        local ok, s = pcall(function() return getScriptManager():getItem(ft) end)
        if ok and s then return ft end
    end
    return nil
end
local T = {
    corn = itemType({ "Base.CannedCorn", "Base.TinnedCorn", "Base.CannedPeas" }),
    bread = itemType({ "Base.Bread", "Base.BreadSlices" }),
    hammer = itemType({ "Base.Hammer" }),
    sneakers = itemType({ "Base.Shoes_TrainerTan", "Base.Shoes_RedTrainers", "Base.Shoes_BlackBoots" }),
    bleach = itemType({ "Base.Bleach" }),
    watch = itemType({ "Base.WristWatch_Left_DigitalBlack", "Base.WristWatch_Right_DigitalBlack", "Base.Watch" }),
    bat = itemType({ "Base.BaseballBat" }),
    spoon = itemType({ "Base.Spoon" }),
    pot = itemType({ "Base.Pot", "Base.Saucepan" }),
    plank = itemType({ "Base.Plank", "Base.Log" }),
}
local function mark(it) pcall(function() it:getModData().ZeDQA_nb1 = true end); S.made[#S.made + 1] = it; return it end
local function addTo(c, ft) local it = nil; pcall(function() it = c:AddItem(ft) end); return it and mark(it) or nil end
local function addFloor(sq, ft, dx)
    local it = nil
    pcall(function() it = sq:AddWorldInventoryItem(ft, 0.3 + (dx or 0), 0.5, 0) end)
    return it and mark(it) or nil
end
local function unmake(it)
    pcall(function() if p:getPrimaryHandItem() == it then p:setPrimaryHandItem(nil) end end)
    pcall(function() if p:getSecondaryHandItem() == it then p:setSecondaryHandItem(nil) end end)
    pcall(function() if it:isWorn() then p:removeWornItem(it) end end)
    local wo = nil
    pcall(function() wo = it:getWorldItem() end)
    if wo then
        pcall(function() wo:getSquare():transmitRemoveItemFromSquare(wo) end)
        pcall(function() wo:getSquare():removeWorldObject(wo) end)
        pcall(function() it:setWorldItem(nil) end)
    end
    pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
end
local function mkTile(sq, names)
    for _, name in ipairs(names) do
        if getSprite(name) then
            local o = nil
            pcall(function() o = IsoObject.new(sq, name, nil, false) end)
            if o then
                pcall(function() sq:AddTileObject(o) end)
                pcall(function() o:createContainersFromSpriteProperties() end)
                local c = nil
                pcall(function() c = o:getContainer() end)
                if c then pcall(function() c:setExplored(true) end); return { obj = o, inv = c, sq = sq, sprite = name } end
                pcall(function() sq:RemoveTileObject(o) end)
            end
        end
    end
    return nil
end
local function mkLocked(sq)
    local c = nil
    pcall(function()
        local spr = "carpentry_01_16"
        local o = IsoThumpable.new(getCell(), sq, spr, false, ISSimpleFurniture:new("Crate", spr, spr))
        o:setIsContainer(true)
        o:getContainer():setType("crate")
        sq:AddTileObject(o)
        o:setCanBeLockByPadlock(true)
        o:setLockedByPadlock(true)
        o:setKeyId(98765)
        pcall(function() o:getContainer():setExplored(true) end)
        c = { obj = o, inv = o:getContainer(), sq = sq }
    end)
    return c
end
local function rmTile(t)
    if not (t and t.obj) then return end
    pcall(function() t.sq:transmitRemoveItemFromSquare(t.obj) end)
    pcall(function() t.sq:RemoveTileObject(t.obj) end)
    t.obj = nil
end
-- every made thing gone, and the scene filled again as at the start
local function restock()
    for _, it in ipairs(S.made) do unmake(it) end
    S.made = {}
    local A, B, C, L, sqF = S.A, S.B, S.C, S.L, S.sqF
    S.it = {}
    S.it.corn1 = A and addTo(A.inv, T.corn)
    S.it.corn2 = A and addTo(A.inv, T.corn)
    S.it.bread = A and addTo(A.inv, T.bread)
    S.it.corn3 = B and addTo(B.inv, T.corn)
    S.it.hammer = B and addTo(B.inv, T.hammer)
    S.it.sneakers = C and addTo(C.inv, T.sneakers)
    S.it.bleach = C and addTo(C.inv, T.bleach)
    S.it.watch = C and addTo(C.inv, T.watch)
    S.it.bat = sqF and addFloor(sqF, T.bat, 0)
    S.it.spoon = sqF and addFloor(sqF, T.spoon, 0.3)
    S.it.pot = L and addTo(L.inv, T.pot)
    refresh()
end
-- the things in the open places, by place (the locked crate's pot is not one)
local function openThings()
    local t = S.it
    return {
        { name = "counter A", items = { t.corn1, t.corn2, t.bread } },
        { name = "counter B", items = { t.corn3, t.hammer } },
        { name = "the crate", items = { t.sneakers, t.bleach, t.watch } },
        { name = "the floor", items = { t.bat, t.spoon } },
    }
end
local function mine(it)
    if not it then return false end
    local c = nil
    pcall(function() c = it:getContainer() end)
    if not c then return false end
    if c == inv() then return true end
    local r = false
    pcall(function() r = c:isInCharacterInventory(p) end)
    return r and true or false
end
local function allMine(list) for _, it in ipairs(list) do if not mine(it) then return false end end; return true end
local function names(list) local t = {}; for _, it in ipairs(list) do t[#t + 1] = it and it:getName() or "nil" end; return table.concat(t, ", ") end
local function queueTypes()
    local out = {}
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    for _, a in ipairs(q and q.queue or {}) do out[#out + 1] = tostring(a.Type) end
    return out
end
local function queueEmpty() return #queueTypes() == 0 end
local function stopAll() pcall(function() p:StopAllActionQueue() end); pcall(function() ISTimedActionQueue.clear(p) end) end
-- the row zone for a thing (a closed stack's head counts for each thing in it)
local function rowOf(it, c)
    c = c or wc()
    if not (c and it) then return nil end
    if zone(c, it) then return it end
    for head, st in pairs(c._stacks or {}) do
        for _, x in ipairs(st.items or {}) do if x == it and zone(c, head) then return head end end
    end
    return nil
end

-- ================================================================== setup
local OPT0 = 1
step(function()
    pcall(function() OPT0 = OPT:getValue() end)
    say("start " .. SIZE .. " " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ": NearbyLoot " .. tostring(N ~= nil)
        .. ", option " .. tostring(OPT ~= nil) .. " (was " .. tostring(OPT0) .. "), Lite " .. tostring(ZeD.Settings.lite and ZeD.Settings.lite())
        .. ", types " .. tostring(T.corn) .. " " .. tostring(T.watch) .. " " .. tostring(T.sneakers) .. " " .. tostring(T.pot))
    check(N ~= nil and OPT ~= nil, "Nearby loot is loaded and ZeD setup has its option")
    pcall(function() p:setGodMod(true); p:setInvisible(true) end)
    pcall(function() p:setTimedActionInstantCheat(false) end)
    -- five squares in reach (the 3 x 3 round the character): two counters, a crate, the floor pile, the padlocked crate
    local spots = {}
    for _, d in ipairs({ { 1, 0 }, { 1, -1 }, { 0, -1 }, { -1, -1 }, { -1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } }) do
        local sq = sqAt(d[1], d[2])
        if sq and sq:isFree(false) then spots[#spots + 1] = sq end
    end
    say("free squares in reach: " .. #spots)
    if #spots < 5 then check(false, "five free squares round the character for the scene", #spots .. " free"); return end
    S.A = mkTile(spots[1], { "fixtures_counters_01_0", "fixtures_counters_01_8", "fixtures_counters_01_16" })
    S.B = mkTile(spots[2], { "fixtures_counters_01_8", "fixtures_counters_01_0", "fixtures_counters_01_16" })
    S.C = mkTile(spots[3], { "carpentry_01_16" })
    S.sqF = spots[4]
    S.L = mkLocked(spots[5])
    check(S.A and S.B and S.C and S.L, "the scene: two counters, a crate and a padlocked crate set down in reach",
        tostring(S.A and S.A.sprite) .. " " .. tostring(S.B and S.B.sprite))
    S.places = { S.A and S.A.inv, S.B and S.B.inv, S.C and S.C.inv }
    restock()
    RT.pairOpen()
end)
wait(1)
step(function() RT.charTab("loot"); RT.worldTab("loot"); refresh() end)
wait(1.5)

-- ================================================================== 1. the setting
-- Columns with two columns open
step(function()
    pcall(function() OPT:setValue(1) end); refresh()
end)
wait(1.5)
step(function()
    local w = ww()
    check(w and w._containers[0] == nil, "Columns: no round box on the strip")
    -- Ctrl-click counter A and the crate (each adds a column)
    for _, t in ipairs({ S.A, S.C }) do
        local i = t and idxOf(t.inv)
        local st, z = stripZone(i or -1)
        if st and z then withGlobals({ isCtrlKeyDown = function() return true end }, function() click(st, z) end) end
    end
end)
wait(1)
step(function()
    local n = #(ww()._mcSelected or {})
    check(n >= 2, "Columns: two containers Ctrl-clicked open as columns", n .. " columns")
end)
shotStep("columns")
-- ZeD setup: the pause menu, Options, ZeD setup, the Nearby loot row
step(function()
    S.mu = MainScreen.instance ~= nil and MainScreen.instance:isVisible()
    if not S.mu then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
end)
waitFor(function() return MainScreen.instance ~= nil and MainScreen.instance:isVisible() and MM.pauseOpts ~= nil end, 10, "the pause menu opens",
    function(ok) check(ok, "the pause menu opens"); if ok then pcall(MM.openOptions) end end)
waitFor(function() return MM.pauseOpts ~= nil and MM.pauseOpts:isVisible() end, 6, "Options opens from the pause menu", function(ok)
    check(ok, "Options opens from the pause menu")
    if not ok then return end
    local w = MM.pauseOpts
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    w.scroll = 0
    w._groupCache = nil
end)
wait(0.5)
step(function()
    local w = MM.pauseOpts
    S.row = nil
    if not w then return end
    local rows = {}
    pcall(function() rows = w:zedSetupRows() end)
    for _, r in ipairs(rows) do if r.control == OPT.element then S.row = r end end
    check(S.row ~= nil, "ZeD setup has the Nearby loot row", #rows .. " rows")
    if S.row then
        local c = S.row.control
        local opts = {}
        pcall(function() for i = 1, #c.options do opts[#opts + 1] = tostring(c:getOptionText(i)) end end)
        say("the row: " .. tostring(S.row.label) .. " [" .. table.concat(opts, " | ") .. "] at " .. tostring(c.selected) .. ", group " .. tostring(S.row.group or S.row.groupKey))
        check(tostring(S.row.label):find(ZeD.tr("UI_ZeD_Settings_NearbyLoot"), 1, true) ~= nil, "the row reads Nearby loot", tostring(S.row.label))
        check(c.selected == 1, "the row is on Columns (the default)", tostring(c.selected))
    end
    Det.setLockedMode(Det.MODE_GAMEPAD)
end)
-- the row found as a player finds it (the Find field), the pad on it (the help band shows the pad's row)
step(function() local w = MM.pauseOpts; if w and w.find then pcall(function() w.find:setText(ZeD.tr("UI_ZeD_Settings_NearbyLoot")) end); w.scroll = 0 end end)
wait(0.4)
drive(function()
    local w = MM.pauseOpts
    if not (w and S.row) then return true end
    for _, b in ipairs(w._specs or {}) do
        if b.rowRef == S.row then w.focusId = b.id; return true end
    end
    return false
end, 4)
wait(0.6)
step(function()
    local w = MM.pauseOpts
    local fr = nil
    pcall(function() fr = w:focusedRow() end)
    check(S.row ~= nil and fr == S.row, "the pad is on the Nearby loot row (its help in the band)")
    local tip = ZeD.tr("UI_ZeD_Settings_NearbyLootTip")
    local got = nil
    pcall(function() local tt = S.row.control.tooltip; got = type(tt) == "table" and (tt.defaultTooltip or tt[1]) or tt end)
    pcall(function() local ot = S.row.control:getOptionTooltip(S.row.control.selected); if ot and ot ~= "" then got = ot end end)
    if not got then pcall(function() got = OPT.tooltip end) end
    if not got then pcall(function() got = S.row.zedTipKey and ZeD.tr(S.row.zedTipKey) end) end
    say("help: " .. tostring(got))
    check(got ~= nil and tostring(got):find(ZeD.tr("UI_ZeD_Settings_NearbyList"), 1, true) ~= nil, "the row's help names both choices", tostring(got))
end)
shotStep("setup_row")
step(function()
    local w = MM.pauseOpts
    if not (w and S.row) then return end
    local c = S.row.control
    for _ = 1, 4 do if c.selected == 2 then break end; pcall(function() w:nudge(S.row, 1) end) end
    check(c.selected == 2, "the pad's Right steps the row to One list", tostring(c.selected))
end)
shotStep("setup_onelist")
step(function()
    local w = MM.pauseOpts
    if not w then return end
    pcall(function() w:apply(false) end)
    check(OPT:getValue() == 2, "Apply: the option is One list", tostring(OPT:getValue()))
    -- Lite: the row is left out (fullOnly) and the one list is off
    local lite0 = ZeD.Settings.lite
    ZeD.Settings.lite = function() return true end
    local okN = not N.on()
    w._groupCache = nil
    local inLite = false
    pcall(function() for _, r in ipairs(w:zedSetupRows()) do if r.control == OPT.element then inLite = true end end end)
    ZeD.Settings.lite = lite0
    w._groupCache = nil
    check(okN, "with Lite on, the one list is off (N.on false)")
    check(not inLite, "with Lite on, ZeD setup leaves the Nearby loot row out")
end)
step(function()
    local w = MM.pauseOpts
    if w then
        pcall(function() w.find:setText("") end)
        if w.confirm and w.confirm ~= "back" then pcall(function() w:setConfirm(false) end) end
        pcall(function() w:back() end)
        if w.confirm == "back" then pcall(function() w:discard() end) end
    end
    Det.setLockedMode(Det.MODE_KBM); Det.setLockedMode(nil)
end)
wait(0.5)
step(function()
    if not S.mu and MainScreen.instance and MainScreen.instance:isVisible() then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
    refresh()
end)
wait(2)
step(function()
    local w = ww()
    local n = #(w._mcSelected or {})
    check(n == 0, "One list on mid-game: the columns close", n .. " columns")
    check(w._containers[0] ~= nil and w._containers[0].isNearby, "One list on: the round box is on the strip (index 0)")
    say("NOTE One list on mid-game: the window shows container " .. tostring(w._activeContainer) .. (w._activeContainer == 0 and " (the round box)" or " (the round box is one click away)"))
end)

-- ================================================================== 2. the round box
step(function()
    local w = ww()
    if w._activeContainer ~= 0 then showIdx(0) end
end)
wait(1)
step(function()
    local w, pr = ww(), proxy()
    local e = w._containers[0]
    local n = pr and #pr._srcs or 0
    check(e and e.name == ZeD.tr(n == 1 and "UI_ZeD_Nearby_HeadOne" or "UI_ZeD_Nearby_HeadMany", n), "the round box's heading counts the places", tostring(e and e.name))
    check(n >= 4, "the one list has the four open places in reach (2 counters, the crate, the floor)", n .. " places")
    local L = w._stripLay or (w._containerStrip and w._containerStrip._stripLay) or {}
    check(L.floorIdx == 0, "strip row 1 is the round box", "row 1 is index " .. tostring(L.floorIdx))
    local fi = floorIdx()
    local inOrder = false
    for _, ci in ipairs(w._worldListOrder or {}) do if ci == fi then inOrder = true end end
    check(fi ~= nil and inOrder, "the Floor is down in the strip's list", "Floor index " .. tostring(fi))
    local missing = {}
    for _, pl in ipairs(openThings()) do for _, it in ipairs(pl.items) do if not (pr and pr:contains(it)) then missing[#missing + 1] = it and it:getName() or "nil" end end end
    check(#missing == 0, "every thing in the open places is in the one list", table.concat(missing, ", "))
    check(not (pr and pr:contains(S.it.pot)), "the padlocked crate's pot is not in the one list")
    local srcL = false
    for _, s in ipairs(pr and pr._srcs or {}) do if S.L and s == S.L.inv then srcL = true end end
    check(not srcL, "the padlocked crate is not one of the one list's places")
    local st, z = stripZone(S.L and idxOf(S.L.inv) or -1)
    check(z ~= nil, "the padlocked crate keeps its own button on the strip")
    check(wc()._nearby == pr, "the list shows the one list (its From column on)")
end)
shotStep("roundbox")

-- ================================================================== 3. From and the sorts
step(function()
    local c, pr = wc(), proxy()
    local function fromOf(it) local r = rowOf(it); if not r then return nil end; return IR.catCell(c, r, c._stacks and c._stacks[r]) end
    local fb, fh, fbat = fromOf(S.it.bread), fromOf(S.it.hammer), fromOf(S.it.bat)
    say("From: bread '" .. tostring(fb) .. "', hammer '" .. tostring(fh) .. "', bat '" .. tostring(fbat) .. "', watch '" .. tostring(fromOf(S.it.watch)) .. "'")
    check(fb ~= nil and fb ~= "" and fb == pr._name[S.A.inv], "From: the bread reads counter A's name", tostring(fb))
    check(fbat ~= nil and fbat ~= "", "From: the bat on the floor reads a place", tostring(fbat))
    local head = rowOf(S.it.corn1)
    local st = head and c._stacks and c._stacks[head]
    local n = st and #(st.items or {}) or 0
    local fc = head and IR.catCell(c, head, st)
    say("the corn's row: a stack of " .. n .. ", From '" .. tostring(fc) .. "'")
    check(n == 3, "the three cans of corn from two counters are one row", "a stack of " .. n)
    check(fc == ZeD.tr("UI_ZeD_Nearby_Places", 2), "the corn's From reads " .. ZeD.tr("UI_ZeD_Nearby_Places", 2), tostring(fc))
    S.sort0 = { c._sortCol, c._sortAsc }
end)
-- (Dec 9 2026, Build's 14e2bfdb9: the one list skips the 3 s timed rebuild; it rebuilds when its things are refilled)
-- the corn row regroups after a take (3 to 2) and after a can comes back to its counter (2 to 3), within a few seconds
local function cornN()
    local c = wc()
    local head = rowOf(S.it.corn1, c)
    local st = head and c._stacks and c._stacks[head]
    return st and #(st.items or {}) or 0
end
step(function()
    S.regroupAt = getTimestampMs()
    local ok = N.take(p, { S.it.corn3 })
    check(ok, "regroup: one can of corn taken from counter B (the band's grab)")
end)
waitFor(function() return mine(S.it.corn3) and queueEmpty() end, 20, "regroup: the can comes to the character")
step(function() S.regroupAt = getTimestampMs() end)
waitFor(function() return cornN() == 2 end, 5, "regroup: after the take the corn's row reads a stack of 2 within 5 s")
step(function() say("regroup: the row read 2 after " .. (getTimestampMs() - S.regroupAt) .. " ms") end)
step(function()
    pcall(function() inv():Remove(S.it.corn3); S.B.inv:AddItem(S.it.corn3) end)
    S.regroupAt = getTimestampMs()
end)
waitFor(function() return cornN() == 3 end, 5, "regroup: the can put back on counter B, the row reads 3 again within 5 s")
step(function() say("regroup: the row read 3 after " .. (getTimestampMs() - S.regroupAt) .. " ms") end)
for _, col in ipairs({ "name", "cat", "wt" }) do
    step(function()
        local c = wc()
        local z = zone(c, "hdr:" .. col)
        if not z then check(false, "sort: the " .. col .. " header is on screen", col == "cat" and "the From column is folded away at this width" or nil); return end
        local e0 = errs()
        local ok, err = pcall(click, c, z)
        check(ok and errs() == e0, "sort: a click on the " .. col .. " header runs clean", err)
    end)
    wait(0.5)
    step(function()
        local c = wc()
        local order = {}
        for _, it in ipairs(c._flatItems or {}) do if type(it) ~= "table" or it.getName then pcall(function() order[#order + 1] = it:getName() end) end end
        say("sorted by " .. col .. " (" .. tostring(c._sortAsc) .. "): " .. table.concat(order, ", "))
        check(c._sortCol == col, "sort: the list sorts by " .. col, tostring(c._sortCol))
    end)
    if col == "cat" then shotStep("sort_from") end
end
step(function() local c = wc(); if S.sort0 then c._sortCol, c._sortAsc = S.sort0[1], S.sort0[2] end; refresh() end)
wait(0.6)

-- ================================================================== 4. taking
-- Take all: each place in turn, nearest first
step(function()
    stopAll(); restock()
end)
wait(1.2)
step(function()
    if ww()._activeContainer ~= 0 then showIdx(0) end
    local pr = proxy()
    S.rank = {}
    for i, s in ipairs(pr._srcs) do S.rank[s] = i end
    S.arrive, S.seenNext, S.tA = {}, false, now()
    local word = (bandSpec(wc(), "take") or {}).label
    say("the band's button: " .. tostring(word))
    local ok, err = press(wc(), "take")
    check(ok, "Take all: the band's button pressed", err)
end)
drive(function()
    for _, a in ipairs(queueTypes()) do if a == "ZeD_NearbyNext" then S.seenNext = true end end
    for pi, pl in ipairs(openThings()) do
        if not S.arrive[pi] then
            for _, it in ipairs(pl.items) do if mine(it) then S.arrive[pi] = now(); break end end
        end
    end
    local all = true
    for _, pl in ipairs(openThings()) do if not allMine(pl.items) then all = false end end
    return all and queueEmpty()
end, 60)
step(function()
    local got, total = 0, 0
    for _, pl in ipairs(openThings()) do for _, it in ipairs(pl.items) do total = total + 1; if mine(it) then got = got + 1 end end end
    say(string.format("Take all: %d of %d things taken in %.1f s", got, total, (now() - S.tA) / 1000))
    check(got == total, "Take all: every thing in the open places comes to the character", got .. " of " .. total)
    check(S.it.pot and S.it.pot:getContainer() == S.L.inv, "Take all: the padlocked crate's pot stays")
    check(S.seenNext, "Take all: the next place's take is queued (ZeD_NearbyNext)")
    -- the order the places' first things came: nearest first (the one list's order)
    local list = {}
    local invs = { S.A.inv, S.B.inv, S.C.inv, proxy() and nil }
    local pl = openThings()
    for pi = 1, #pl do if S.arrive[pi] then list[#list + 1] = { pi = pi, t = S.arrive[pi] } end end
    table.sort(list, function(a, b) return a.t < b.t end)
    local fRank = nil
    local fi = floorIdx()
    local fInv = fi and ww()._containers[fi].inventory
    local seq, ranks = {}, {}
    for _, a in ipairs(list) do
        local r = (a.pi == 4) and (fInv and S.rank[fInv]) or S.rank[invs[a.pi]]
        seq[#seq + 1] = pl[a.pi].name .. " (place " .. tostring(r) .. ")"
        ranks[#ranks + 1] = r or 99
    end
    local inOrder = true
    for i = 2, #ranks do if ranks[i] < ranks[i - 1] then inOrder = false end end
    say("Take all, the order the places were taken: " .. table.concat(seq, ", "))
    check(inOrder, "Take all: the places taken one after another, nearest first", table.concat(seq, ", "))
end)
shotStep("after_takeall")

-- a drag of the corn stack (from two counters) out to the Character window
step(function() stopAll(); restock() end)
wait(1.2)
step(function()
    if ww()._activeContainer ~= 0 then showIdx(0) end
    local head = rowOf(S.it.corn1)
    if not head then check(false, "drag: the corn's row is on screen"); return end
    local ok, err = dragTo(wc(), head, cc())
    check(ok, "drag: the corn stack dragged to the Character window", err)
    S.tA = now()
end)
waitFor(function() return allMine({ S.it.corn1, S.it.corn2, S.it.corn3 }) and queueEmpty() end, 30, "drag: all three cans of corn (two counters) come to the character")

-- a double-click on the bread
step(function() stopAll(); restock() end)
wait(1.2)
step(function()
    local c = wc()
    local r = rowOf(S.it.bread)
    local z = r and zone(c, r)
    if not z then check(false, "double-click: the bread's row is on screen"); return end
    c._zedLastClick = nil
    local x, y = mid(z)
    local ok = pcall(function() c:onMouseDown(x, y); c:onMouseUp(x, y); c:onMouseDown(x, y); c:onMouseUp(x, y) end)
    check(ok, "double-click: two clicks on the bread's row")
end)
waitFor(function() return mine(S.it.bread) and queueEmpty() end, 20, "double-click: the bread comes to the character")

-- X on a row (the pad's move)
step(function() stopAll(); restock(); Det.setLockedMode(Det.MODE_GAMEPAD); F.claimFocus(ww()) end)
wait(1.2)
step(function()
    local r = rowOf(S.it.hammer)
    local e = r and focusRow(function(el) return el.item == r end)
    check(e ~= nil, "X on a row: the pad is on the hammer's row")
end)
padTap("X", Joypad.XButton)
waitFor(function() return mine(S.it.hammer) and queueEmpty() end, 20, "X on a row: the hammer comes to the character")
step(function() Det.setLockedMode(Det.MODE_KBM); Det.setLockedMode(nil) end)

-- the card's Grab
step(function() stopAll(); restock() end)
wait(1.2)
step(function()
    local c = wc()
    local r = rowOf(S.it.watch)
    local z = r and zone(c, r)
    if not z then check(false, "Grab: the watch's row is on screen"); return end
    c._zedLastClick = nil
    pcall(click, c, z)
    S.watchRow = r
end)
waitFor(function() local w = ww(); return w._drawerItem == S.watchRow and w._itemCard and w._itemCard.item == S.watchRow and w._itemCard._lastHeaderVerbs ~= nil end, 4,
    "Grab: a click on the watch's row opens its card", function(ok)
        check(ok, "Grab: a click on the watch's row opens its card")
        local card = ww()._itemCard
        local ids = {}
        for _, v in ipairs((card and card._lastHeaderVerbs) or {}) do ids[#ids + 1] = tostring(v.id) end
        say("the card's verbs: " .. table.concat(ids, " "))
        S.grabbed = ok and pcall(function() card:_dispatchHeaderVerb("TAKE") end)
        check(S.grabbed, "Grab: the card's Grab pressed")
    end)
shotStep("card_grab")
waitFor(function() return mine(S.it.watch) and queueEmpty() end, 20, "Grab: the watch comes to the character")
step(function() pcall(function() ZeD_WorldWindow.closeObjectCard(pn) end); pcall(function() local w = ww(); w._drawerItem = nil; w._updateDrawer(wc()) end) end)

-- two marked rows, then Take marked
step(function() stopAll(); restock(); Det.setLockedMode(Det.MODE_GAMEPAD); F.claimFocus(ww()) end)
wait(1.2)
step(function()
    local n = 0
    for _, it in ipairs({ S.it.sneakers, S.it.hammer }) do
        local r = rowOf(it)
        local e = r and focusRow(function(el) return el.item == r end)
        if e then IR.padMark(ww(), e); n = n + 1 end
    end
    local m = IR.padMarkedAll(wc()) or {}
    check(#m == 2, "marks: two rows marked (sneakers from the crate, the hammer from counter B)", #m .. " marked")
end)
wait(0.4)
step(function()
    local spec = bandSpec(wc(), "take")
    say("the band's button with marks: " .. tostring(spec and spec.label))
    check(spec and spec.label == ZeD.tr("UI_ZeD_Controls_TakeMarked"), "marks: the band's button reads Take marked", tostring(spec and spec.label))
end)
shotStep("marked")
step(function() local ok, err = press(wc(), "take"); check(ok, "marks: Take marked pressed", err) end)
waitFor(function() return allMine({ S.it.sneakers, S.it.hammer }) and queueEmpty() end, 30, "marks: both marked things come to the character, from two places")
step(function()
    check(not mine(S.it.bleach) and not mine(S.it.corn3), "marks: the unmarked things stay where they were")
    Det.setLockedMode(Det.MODE_KBM); Det.setLockedMode(nil)
end)

-- a stop mid-take: the running action stopped as the game stops it when the character moves (its forceStop)
step(function() stopAll(); restock() end)
wait(1.2)
step(function()
    if ww()._activeContainer ~= 0 then showIdx(0) end
    S.firstAt = nil
    local ok, err = press(wc(), "take")
    check(ok, "stop mid-take: Take all pressed", err)
end)
drive(function()
    for _, pl in ipairs(openThings()) do for _, it in ipairs(pl.items) do if mine(it) then S.firstAt = S.firstAt or now() end end end
    if not S.firstAt then return false end
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    local cur = q and q.queue and q.queue[1]
    S.qAtStop = table.concat(queueTypes(), " ")
    if cur then pcall(function() cur:forceStop() end) end
    return true
end, 30)
wait(4)
step(function()
    local got, left = 0, 0
    for _, pl in ipairs(openThings()) do for _, it in ipairs(pl.items) do if mine(it) then got = got + 1 else left = left + 1 end end end
    say("stop mid-take: the queue at the stop: " .. tostring(S.qAtStop) .. "; " .. got .. " taken, " .. left .. " left; the queue now: " .. table.concat(queueTypes(), " "))
    check(S.firstAt ~= nil, "stop mid-take: the take had begun")
    check(left > 0 and queueEmpty(), "stop mid-take: the rest does not run (nothing queued, things left)", got .. " taken, " .. left .. " left")
end)

-- ================================================================== 5. drops from the Character window
step(function()
    stopAll(); restock()
    S.drops = {}
    -- (Dec 9 2026: three different things, one row each: two spoons stacked in one row went together on the second drop)
    local kinds = { T.spoon, T.bleach, T.pot }
    for k = 1, 3 do S.drops[k] = addTo(inv(), kinds[k]) end
    -- the character faces counter A
    pcall(function() p:faceLocation(S.A.sq:getX(), S.A.sq:getY()) end)
end)
wait(1.2)
step(function()
    S.dest = N.dropDest(p)
    local who = (S.dest == S.A.inv and "counter A") or (S.dest == S.B.inv and "counter B") or (S.dest == S.C.inv and "the crate") or tostring(S.dest and S.dest:getType())
    say("drops: the faced container is " .. who)
    check(S.dest == S.A.inv, "drops: the container the character faces is counter A", who)
    local ok, err = dragTo(cc(), rowOf(S.drops[1], cc()) or S.drops[1], wc())
    check(ok, "drops: a spoon dragged onto the one list", err)
end)
waitFor(function() return S.drops[1]:getContainer() == S.dest end, 15, "drops: onto the one list, the spoon lands in the faced container")
step(function()
    local st, z = stripZone(0)
    if not z then check(false, "drops: the round box's button is on the strip"); return end
    local x, y = mid(z)
    local ok, err = dragTo(cc(), rowOf(S.drops[2], cc()) or S.drops[2], st, at(st, x, y))
    check(ok, "drops: a bleach bottle dragged onto the round box", err)
end)
waitFor(function() return S.drops[2]:getContainer() == S.dest end, 15, "drops: onto the round box, the bleach lands in the faced container")
step(function()
    local w, o = ww(), cw()
    local y = w:getAbsoluteY() + math.floor(w:titleBarHeight() / 2)
    local x = nil
    for _, f in ipairs({ 0.5, 0.25, 0.75, 0.1, 0.9 }) do
        local px = w:getAbsoluteX() + math.floor(w:getWidth() * f)
        local dx, dy = px - o:getAbsoluteX(), y - o:getAbsoluteY()
        if not (dx >= 0 and dx <= o:getWidth() and dy >= 0 and dy <= o:getHeight()) then x = px; break end
    end
    if not x then check(false, "drops: a spot on the World window's title not over the Character window"); return end
    local ok, why = grab(cc(), rowOf(S.drops[3], cc()) or S.drops[3])
    if not ok then check(false, "drops: a pot picked up for the title", why); return end
    fakeOn(x, y)
    local okL, err = let(cc(), nil)
    fakeOff()
    check(okL, "drops: a pot let go on the World window's title", err)
end)
waitFor(function() return S.drops[3]:getContainer() == S.dest end, 15, "drops: onto the title, the pot lands in the faced container")
-- "No room": counter A filled, a spoon held over the one list
step(function()
    stopAll()
    local sp = addTo(inv(), T.spoon)
    S.nrSpoon = sp
    local n = 0
    while n < 400 and S.A.inv:hasRoomFor(p, sp) do addTo(S.A.inv, T.plank); n = n + 1 end
    say("No room: counter A filled with " .. n .. " " .. tostring(T.plank) .. ", room left for a spoon: " .. tostring(S.A.inv:hasRoomFor(p, sp)))
    refresh()
end)
wait(1.2)
step(function()
    local ok, why = grab(cc(), rowOf(S.nrSpoon, cc()) or S.nrSpoon)
    if not ok then check(false, "No room: a spoon picked up", why); S.nrHeld = false; return end
    S.nrHeld = true
    local c = wc()
    local mx = c:getAbsoluteX() + math.floor(c:getWidth() / 2)
    local my = c:getAbsoluteY() + math.floor(c:getHeight() / 2)
    -- held over the one list across frames: the pointer, "over me" and the button held, all put back after
    S.mbd = isMouseButtonDown
    isMouseButtonDown = function(b) if b == 0 then return true end; return S.mbd(b) end
    fakeOn(mx, my)
    overOn(c)
    local nr = false
    pcall(function() nr = IR.dragNoRoom(pn) end)
    check(nr == true, "No room: a spoon held over the one list reads no room (the faced counter A is full)", tostring(nr))
end)
wait(0.8)
step(function() if S.nrHeld then shot("noroom") end end)
wait(SIZE == "4k" and 2.5 or 1)
step(function()
    overOff(); fakeOff()
    if S.mbd then isMouseButtonDown = S.mbd; S.mbd = nil end
    cancelDrags()
    refresh()
end)
wait(0.5)

-- ================================================================== 6. the pad
step(function() stopAll(); restock(); showIdx(idxOf(S.C.inv) or 1); Det.setLockedMode(Det.MODE_GAMEPAD); F.claimFocus(ww()) end)
wait(1.2)
step(function()
    local e = focusStrip1()
    check(e ~= nil and e.containerIdx == 0, "pad: strip row 1 is the round box", tostring(e and e.containerIdx))
end)
wait(0.4)
shotStep("pad_roundbox")
padTap("A", Joypad.AButton)
wait(0.6)
step(function()
    local w, z, e = focused()
    local c = wc()
    local first = nil
    for _, it in ipairs(c._flatItems or {}) do if zone(c, it) then first = it; break end end
    say("pad: after A the focus is " .. tostring(z) .. ":" .. tostring(e and e.id) .. " (" .. tostring(e and e.item and e.item:getName()) .. "), the first row " .. tostring(first and first:getName()))
    check(ww()._activeContainer == 0, "pad: A on row 1 shows the one list", tostring(ww()._activeContainer))
    check(z == "worldMainInv" and e and e.item ~= nil and e.item == first, "pad: the focus goes on to the list's first row", tostring(z))
end)
shotStep("pad_firstrow")
-- (Dec 9 2026, Build's round 1 fix: A on the round box waits for the one list before it lands) five more times, each
-- from another container shown first, rotating through the places in reach
step(function() S.aRounds, S.aGood = 0, 0 end)
for r = 1, 5 do
    step(function()
        local cs = ww()._containers or {}
        local n = #cs
        local i = (n > 1) and (1 + ((r - 1) % (n - 1)) + 0) or 1
        showIdx(i)
        F.claimFocus(ww())
    end)
    wait(0.8)
    step(function() focusStrip1() end)
    wait(0.3)
    padTap("A", Joypad.AButton)
    wait(0.6)
    step(function()
        local _, z, e = focused()
        local c = wc()
        local first = nil
        for _, it in ipairs(c._flatItems or {}) do if zone(c, it) then first = it; break end end
        local good = ww()._activeContainer == 0 and z == "worldMainInv" and e and e.item ~= nil and e.item == first
        S.aRounds = S.aRounds + 1
        if good then S.aGood = S.aGood + 1 end
        say(string.format("pad: A round %d: the list %s, the focus %s:%s (%s), the first row %s", r, tostring(ww()._activeContainer), tostring(z), tostring(e and e.id), tostring(e and e.item and e.item:getName()), tostring(first and first:getName())))
    end)
end
step(function() check(S.aGood == S.aRounds, "pad: A on the round box from another container lands on row 1 every time", S.aGood .. " of " .. S.aRounds) end)
-- RB from the rows: round the containers, the round box in the round
step(function() S.rb = {} end)
for _ = 1, 7 do
    padTap("RightBump", Joypad.RBumper)
    step(function() S.rb[#S.rb + 1] = ww()._activeContainer end)
end
step(function()
    local lockI = idxOf(S.L.inv)
    local has0, hasL = false, false
    local seq = {}
    for _, i in ipairs(S.rb) do
        if i == 0 then has0 = true end
        if i == lockI then hasL = true end
        local cn = ww()._containers[i]
        seq[#seq + 1] = (i == 0) and "round box" or (cn and cn.isFloor and "Floor") or (cn and tostring(cn.name)) or tostring(i)
    end
    say("pad: RB from the rows shows in turn: " .. table.concat(seq, ", "))
    check(#S.rb >= 2 and S.rb[1] ~= S.rb[2], "pad: RB from the rows steps to the next container")
    check(has0, "pad: the RB round comes back to the round box")
    check(not hasL, "pad: RB passes the padlocked crate by")
end)
-- X on the round box: take all
step(function() stopAll(); restock() end)
wait(1.2)
step(function()
    local e = focusStrip1()
    check(e ~= nil and e.containerIdx == 0, "pad X: the pad on the round box")
end)
padTap("X", Joypad.XButton)
drive(function()
    local all = true
    for _, pl in ipairs(openThings()) do if not allMine(pl.items) then all = false end end
    return all and queueEmpty()
end, 60)
step(function()
    local got, total = 0, 0
    for _, pl in ipairs(openThings()) do for _, it in ipairs(pl.items) do total = total + 1; if mine(it) then got = got + 1 end end end
    check(got == total, "pad X: X on the round box takes everything in the open places", got .. " of " .. total)
    check(S.it.pot:getContainer() == S.L.inv, "pad X: the padlocked crate's pot stays")
    Det.setLockedMode(Det.MODE_KBM); Det.setLockedMode(nil)
end)

-- ================================================================== 8. One list off, the round box shown
step(function() stopAll(); restock(); showIdx(0) end)
wait(1)
step(function()
    check(ww()._activeContainer == 0, "Columns again: the round box shown first")
    pcall(function() OPT:setValue(1) end); refresh()
end)
wait(1.5)
step(function()
    local w = ww()
    check(w._containers[0] == nil, "Columns again: the round box is gone from the strip")
    check((w._activeContainer or 0) >= 1 and w._containers[w._activeContainer] ~= nil, "Columns again: the window's own pick takes its place", tostring(w._activeContainer))
end)
shotStep("columns_again")

-- ================================================================== the end: everything as found
step(function()
    stopAll()
    for _, it in ipairs(S.made) do unmake(it) end
    S.made = {}
    rmTile(S.A); rmTile(S.B); rmTile(S.C); rmTile(S.L)
    pcall(function() OPT:setValue(OPT0) end)
    pcall(function() Det.setLockedMode(Det.MODE_KBM); Det.setLockedMode(nil) end)
    refresh()
    local e = errs()
    check(e == 0, "no Lua error while it ran", e .. " errors")
    say(passes .. " passed, " .. fails .. " failed")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL") .. " " .. passes)
    say("DONE")
end)

local function tick()
    local s = Q.list[Q.i]
    if not s then Events.OnRenderTick.Remove(tick); return end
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
    elseif s.k == "drive" then
        s.t0 = s.t0 or t
        local ok, d = pcall(s.tick)
        if not ok then say("NOTE a drive threw: " .. tostring(d)); d = true end
        if d or t - s.t0 >= s.sec * 1000 then
            if not d then say("NOTE a drive ran its " .. s.sec .. " s out") end
            Q.i = Q.i + 1
        end
    end
end
-- (OnRenderTick: the pause menu stops OnTick, and section 1 works in it)
Events.OnRenderTick.Add(tick)
say("armed")
