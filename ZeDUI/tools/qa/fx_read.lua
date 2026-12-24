-- ZeDUI/tools/qa/fx_read.lua  (Dec 23 2026, QA; tag fx_read): the presses for QA's read of the two lines (tables A and B of
-- ZeDUI/qa/next_pair_20261223/qa_read.md) that no other script has, in a save, single player. Each check is written for the mended ZeD.
--   A2   World window, one crate on show: a Ctrl-click on its own button, and hold A on it: the list keeps its name, its weight, the
--        view button and Filter, and the title its name. The Ctrl-click once more with Filter open
--   A3   controller, two lists side by side: a tap of A on the second list's button, and A held on it (the last column): no stop of the
--        closed list is left, every stop is a control that is drawn, and six presses of Right from the first row go nowhere else
--   A4   controller, two lists then one, in Grid view: Down goes to the cell below and Right to the next one, and the view button and
--        Filter have their stops where they are drawn. A3 and A4 in both windows
--   A4b  controller, two lists side by side: every stop is drawn there, every thing in sight has one, Right goes to the list on the
--        right and Left to the one on the left; the World window's crate on show picked too and let go; and with one list left of two,
--        in list view: Down thing by thing past the foot of the view, each in sight and marked, and one press of Left leaves it
--   A6   three lists, a campfire's card pushes some out, he is a tile further on and the crates' order is another, the card closes:
--        the same three crates are on show
--   A10  a cow, a hen and a ewe with egg, milk and wool traits: each one's page lists only what fits it
--   A11  the new words of Small eggs and Restless are on that page
--   A13  the belt: the pointer goes onto a name where it lies over another box: a name is up in every frame, and at once it is the
--        name of the box under the pointer
--   A14  a key's number and "Max weight" are on no card: read from the rows, and off the recipe preview as it is drawn
--   A17  an animal's page names its breed in the player's language ("Rhode Island Red", not "rhodeisland")
--   B1   the animal trailer's card, Load from here: the name ends before the size, and where the animal stands is whole and clear of
--        the size, Put in and the next row
-- In English it runs all of it; in another language A10, A11, A13, A14, A17 and B1. What is left out is a SKIP that says why.
-- It needs zedqa_prelude.lua, zedqa_farm_spot.lua (he stands on its open field), rt_kit.lua and fx_pad.lua first: fx_read.txt has them
-- in order and says how a run is started. The mouse and the Ctrl key are real ones: this script prints "ZEDQA MOUSE ..." and
-- "ZEDQA KEYDOWN ...", and key_post.ps1, started beside it, posts them to this game's window. Without it one check fails and says so,
-- and the parts with a mouse are skipped.
-- "set-up:" in a FAIL is the test's own trouble and no fault of ZeD. Pictures: zqa_fx_read_<language>_<screen>_<what>.png.
-- It puts back what it changes and leaves him on the drag strip.
if not (RT and QAPAD and ZEDQA_FARM) then error("fx_read: zedqa_farm_spot.lua, rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_read")
Q.maxMs = 1200000
local P, IR, F, Det = QAPAD, ZeD.InventoryRenderer, ZeD.Input.Focus, ZeD.Input.Detector
local CW, WW = ZeD_CharacterWindow, ZeD_WorldWindow
local AT, AP, AD, CC, TR = ZeD.AnimalsTab, ZeD.AnimalsAlertPoller, ZeD.AnimalsData, ZeD.CraftingCore, ZeD.MechTrailer
local p, pn, core = RT.p, RT.pn, getCore()
local SW, SH = core:getScreenWidth(), core:getScreenHeight()
local LANG = tostring(Translator.getLanguage():name())
local NIL = {}
local S = { ok = false, held = {}, grid = {}, crates = {}, undo = {}, mx = 0, my = 0 }
local H = {}
local function say(s) Q.say(s) end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
-- S.ok: the part goes on; S.off: these steps are for a thing that is not here (H.when, H.always)
local function on() return S.ok and not S.off end
-- the part cannot go on without this: a FAIL, and the rest of the part is left
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, tostring(S.name) .. ", set-up: " .. what, detail) end
    return ok and true or false
end
-- (an error in a step ends its part too: what comes after leans on it)
local function run(fn, a)
    if not on() then return end
    local ok, err = pcall(fn, a)
    if not ok then need(false, "a step ran without an error", tostring(err)) end
end
local function step(n, fn) Q.step(n, function() run(fn) end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not on() or cond() end, function(ok) run(fn, ok) end)
end
local function rest(ms)
    step(1, function() S.restAt = getTimestampMs() end)
    waitFor(1, math.floor(ms / 3) + 900, function() return getTimestampMs() - S.restAt >= ms end, function() end)
end
function H.when(cond) step(1, function() S.off = not cond() end) end
function H.always() Q.step(1, function() S.off = nil end) end
local function near(a, b, by) return math.abs(a - b) <= (by or 1) end
local function n0(v) return string.format("%d", math.floor((v or 0) + 0.5)) end
local function r2(v) return string.format("%.2f", v or 0) end
local function low(s) return string.lower(tostring(s)) end

-- what a part changed, put back in the other order when it ends, however it ends
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then check(false, "put back without an error: " .. name, tostring(err)) end
            return
        end
    end
end
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end

-- ===================================================================== the posted mouse and the held Ctrl
local BTN = { L = 0, R = 1 }
function H.post(what) print("ZEDQA MOUSE " .. what .. string.format(" %d %d", S.mx, S.my)) end
function H.pointer() return "the pointer at " .. n0(getMouseX()) .. "," .. n0(getMouseY()) .. ", posted " .. n0(S.mx) .. "," .. n0(S.my) end
function H.there() return near(getMouseX(), S.mx, 2) and near(getMouseY(), S.my, 2) end
-- at() gives a place in screen px (or nil, nil and why there is none)
function H.go(what, at)
    step(1, function()
        local x, y, why = at()
        if not need(x ~= nil and y ~= nil, what .. ": there is a place to point at", why) then return end
        S.mx, S.my = math.floor(x + 0.5), math.floor(y + 0.5)
        H.post("MOVE")
    end)
    waitFor(1, 400, H.there, function(ok) need(ok, what .. ": the posted pointer is there", H.pointer()) end)
end
function H.click(what, at)
    H.go(what, at)
    step(4, function()
        for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do   -- (never the second half of a double-click)
            local c = w and w._mainContent
            if c then c._zedLastClick, c._emptyPress = nil, nil end
        end
    end)
    step(3, function() S.held.L = true; H.post("DOWN L") end)
    waitFor(1, 400, function() return isMouseButtonDown(BTN.L) end, function(ok) need(ok, "the posted button goes down", H.pointer()) end)
    step(3, function() S.held.L = nil; H.post("UP L") end)
    waitFor(1, 400, function() return not isMouseButtonDown(BTN.L) end, function(ok) need(ok, "the posted button comes up", H.pointer()) end)
    step(8, function() end)
end
function H.ctrl(yes)
    if yes then
        step(1, function() S.ctrlHeld = true; print("ZEDQA KEYDOWN 29") end)
        waitFor(1, 300, function() return isCtrlKeyDown() end, function(ok)
            if ok then return end
            say("NOTE the posted Ctrl did not stay down: isCtrlKeyDown is stood in for")
            S.ctrlWas = isCtrlKeyDown
            isCtrlKeyDown = function() return true end
        end)
    else
        step(2, function() H.ctrlUp() end)
        step(20, function() end)
    end
end
function H.ctrlUp()
    if S.ctrlWas then isCtrlKeyDown, S.ctrlWas = S.ctrlWas, nil end
    if S.ctrlHeld then S.ctrlHeld = nil; print("ZEDQA KEYUP 29") end
end

-- ===================================================================== the stand-in controller on a window
function H.padOn(getW)
    step(1, function()
        if not need(P.on(), "the stand-in controller is on (none is plugged in)") then return end
        S.padIsOn = true
        Det.setLockedMode("gamepad")
        F.claimFocus(getW())
        P.jd.focus = getW()
    end)
    step(25, function()
        local w = getW()
        need(P.jd.focus == w and F.getFocusedWindow(pn) == w and Det.getMode(pn) == "gamepad", "the window has the controller",
            "mode " .. tostring(Det.getMode(pn)) .. ", with " .. tostring(P.jd.focus and P.jd.focus.Type))
    end)
end
function H.padOff()
    P.up()
    RT.pad("A", nil)
    if not S.padIsOn then return end
    S.padIsOn = nil
    F.releaseFocus(pn)
    P.off()
    Det.setLockedMode("kbm")
end
-- a button held for ms, or tapped: the game's own road to the window, and ZeD's reading of the button beside it
function H.button(name, ms)
    step(1, function() RT.pad(name, true); P.down(name) end)
    if ms then rest(ms) else step(4, function() end) end
    step(1, function() P.up(); RT.pad(name, false) end)
    step(5, function() RT.pad(name, nil) end)
    step(12, function() end)
end
function H.focusOn(getW, getZone, pred, what)
    waitFor(2, 200, function() local z = getZone(); return z ~= nil and F.focusWhere(getW(), z, pred) ~= nil end, function(ok)
        need(ok, "the controller goes to " .. what, tostring(getZone()))
    end)
    step(8, function() end)
end

-- ===================================================================== things, crates, lists
function H.stand(x, y)
    p:setX(x); p:setY(y); p:setZ(0)
    p:setLastX(x); p:setLastY(y); p:setLastZ(0)
end
function H.put(inv, ft, name)
    local it = inv:AddItem(ft)
    if not it then return nil end
    if name then it:setName(name); it:setCustomName(true) end
    RT.given[#RT.given + 1] = it
    return it
end
function H.asList(inv, grid)
    local md = p:getModData()
    md.ZeD_GridViews = md.ZeD_GridViews or {}
    local key = IR.containerKey(inv, p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (md.ZeD_GridViews[key] == nil) and NIL or md.ZeD_GridViews[key] end
    IR.setGridKey(key, grid == true, p)
end
function H.square(dx, dy) return getCell():getGridSquare(S.x + dx, S.y + dy, 0) end
function H.crateOn(sq, name)
    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    local k = { o = o, inv = o:getContainer(), sq = sq, name = name }
    S.crates[#S.crates + 1] = k
    if k.inv then k.inv:setExplored(true); H.asList(k.inv) end
    return k
end
function H.crateAway(k)
    local sq = k.o and k.o:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(k.o); sq:RemoveTileObject(k.o) end
    k.o = nil
end
function H.nameOf(inv)
    for _, k in ipairs(S.crates) do if k.inv == inv then return k.name end end
    if inv == nil then return "nothing" end
    if inv == p:getInventory() then return "his own things" end
    if inv == S.bagInv then return "the bag" end
    return tostring(inv:getType())
end
function H.reread() local cw, ww = RT.cw(), RT.ww(); if cw then cw._containerTimer = 30 end; if ww then ww._containerTimer = 30 end end
function H.win(k) if k == "c" then return RT.cw() end return RT.ww() end
function H.cnt(k) local w = H.win(k); return w and w._mainContent end
function H.index(w, inv) for i, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return i end end return nil end
function H.zone(c, id) for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end return nil end
function H.mid(c, z) return c:getAbsoluteX() + z.x + math.floor(z.w / 2), c:getAbsoluteY() + z.y + math.floor(z.h / 2) end
-- the first zone whose id is a string beginning so
function H.zoneLike(c, start)
    for _, z in ipairs(c and c._hitZones or {}) do if type(z.id) == "string" and string.sub(z.id, 1, #start) == start then return z end end
    return nil
end
function H.lists(k) return #(H.cnt(k)._colStates or {}) end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    if w._updateDrawer then w._updateDrawer(c) end
end
function H.filterShut(w)
    local f = w and w._mainContent and w._mainContent._zedFilter
    if f and f.open then ZeD.InvFilter.act(f, "filter", w) end
end
-- a button of the World window's strip, its place on the screen; scrolled to if it is out of sight
function H.stripClick(inv, what)
    step(1, function() H.reread(); S.tries = 0 end)
    waitFor(3, 600, function()
        local w = RT.ww()
        local i = H.index(w, inv())
        if i and H.zone(w._containerStrip, i) then return true end
        S.tries = S.tries + 1
        if S.tries % 12 == 0 then w._stripScrollOffset = ((S.tries / 12) % 12) * ZeD.T.px(40) end
        return false
    end, function(ok) need(ok, what .. ": its button is on the strip", #(RT.ww()._containers or {}) .. " containers") end)
    H.click(what, function()
        local w = RT.ww()
        local z = H.zone(w._containerStrip, H.index(w, inv()))
        if not z then return nil, nil, "its button is gone" end
        return H.mid(w._containerStrip, z)
    end)
end
function H.show(inv, what)
    step(1, function() H.reread() end)
    waitFor(3, 600, function() return H.index(RT.ww(), inv()) ~= nil end, function(ok)
        if need(ok, what .. " is in reach") then WW.selectContainer(inv(), 60, pn) end
    end)
    waitFor(3, 600, function() local w = RT.ww(); return w._mainContent._inventory == inv() and #(w._mcSelected or {}) == 0 end, function(ok)
        need(ok, "the World window shows " .. what .. " alone", H.nameOf(RT.ww()._mainContent._inventory))
    end)
    step(20, function() end)
end
function H.shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_read_" .. LANG .. "_" .. SW .. "x" .. SH .. "_" .. name .. ".png") end)
    step(45, function() end)
end

-- ===================================================================== what a panel writes, heard as it is drawn
function H.deaf()
    local e = S.ear
    if not e then return end
    S.ear = nil
    e.panel.drawText = e.own
    if ZeD.DrawTape then ZeD.DrawTape.off = e.tape or nil end
    return e
end
function H.listen(panel)
    H.deaf()
    local e = { panel = panel, own = rawget(panel, "drawText"), list = {}, seen = {}, after = {}, stop = 0 }
    if ZeD.DrawTape then e.tape, ZeD.DrawTape.off = ZeD.DrawTape.off or false, true end   -- (QA's switch: every word drawn for real, none played back)
    local base = panel.drawText
    panel.drawText = function(self, s, x, y, ...)
        local t = tostring(s)
        if e.last then e.after[low(e.last)] = t end
        e.last = t
        local key = e.stop .. "|" .. t .. "|" .. n0(x) .. "|" .. n0(y)
        if not e.seen[key] and #e.list < 3000 then
            e.seen[key] = true
            e.list[#e.list + 1] = { s = t, x = x or 0, y = y or 0, font = select(5, ...), stop = e.stop }
        end
        return base(self, s, x, y, ...)
    end
    S.ear = e
end
function H.fontH(font) local ok, v = pcall(function() return ZeD.TM:getFontHeight(font) end); return ok and v or 0 end

-- ===================================================================== the controller's stops against what is drawn
-- what a stop is on the panel that draws it: the panel, the id it keeps there for a press, and whether the stop's left edge must be the
-- drawn one too (a cell, a button of a list's head) and not only its height; nil for a panel that keeps no list of what it draws
function H.drawnAs(w, zone, el)
    local c = w._mainContent
    if zone == "worldContainerStrip" then return w._containerStrip, el.containerIdx, false end
    if zone == "charContainerStrip" then return w._containerStrip, (el.containerIdx == 1) and "main_toggle" or ("cnt:" .. tostring(el.containerIdx)), false end
    if zone == "charTabBar" then return w._tabStripPanel, el.id, false end
    if zone == "worldTabBar" then return w._actionTabStrip, el.id, false end
    if el.ccIdx then return c, "cc:" .. tostring(el.ccIdx), false end
    if not (string.find(zone, "MainInv", 1, true) or string.find(zone, "MC%d+$")) then return nil end
    if el.isStackHead then return c, "stack:" .. tostring(el.stackKey), false end
    if el.isCatHead then return c, "cat:" .. tostring(el.cat), false end
    if el.isViewToggle then return c, el.id, true end
    return c, el.item, el.item ~= nil and c._gridCell ~= nil
end
-- is this stop a control that is drawn, there? true; false and why; nil and why when it was not looked at: a panel that keeps no list,
-- or a row, a button or a tab that is scrolled out of its list's view
function H.drawn(w, zone, el)
    if el.isPlaceholder then return nil, "an empty list's place" end
    local c = w._mainContent
    local panel, id, exact = H.drawnAs(w, zone, el)
    if not panel or id == nil then return nil, "not looked at" end
    local tab = string.find(zone, "TabBar", 1, true) ~= nil   -- (a scrolled tab strip draws its tabs higher up: only that the tab is there)
    local why = nil
    for _, z in ipairs(panel._hitZones or {}) do
        if z.id == id then
            if tab or (near(z.y, el.y, 2) and el.x < z.x + z.w and el.x + (el.w or 1) > z.x and (not exact or near(z.x, el.x, 2))) then return true end
            why = "drawn at " .. n0(z.x) .. "," .. n0(z.y) .. ", its stop at " .. n0(el.x) .. "," .. n0(el.y)
        end
    end
    if why then return false, why end
    -- nothing of it is drawn: is it scrolled out of sight?
    if tab then return nil, "a tab scrolled out of view" end
    local top, foot = 0, panel:getHeight()
    if el.ccIdx then
        local h = c._cc and c._cc.hits and c._cc.hits[el.ccIdx]
        if h and (h.key == "wornline" or (h.vw or 0) <= 0) then return nil, "a button scrolled out of view" end
    elseif panel == w._containerStrip then
        if el.y > 0 and w._stripLay then top = w._stripLay.listY or 0 end
    elseif not el.isViewToggle then
        if el.offscreen then return nil, "scrolled out of view" end
        local v = c._rowView
        for i, cs in ipairs(c._colStates or {}) do
            if cs.rowView and (i == el.colIdx or (el.item and cs.inventory == el.item:getContainer())) then v = cs.rowView end
        end
        if v then top, foot = v.top or top, v.bottom or foot end
    end
    if el.y < top - 1 or el.y + (el.h or 0) > foot + 1 then return nil, "out of its list's view" end
    return false, "nothing of it is drawn"
end
function H.stopName(zone, el)
    local what = el.item and ("\"" .. tostring(el.item:getName()) .. "\"") or tostring(el.id)
    return what .. " in " .. tostring(zone)
end
-- every stop of the window
function H.stops(k)
    local w = H.win(k)
    local shown = w._mainContent._inventory
    local r = { good = 0, out = 0, bad = {}, left = {} }
    for _, f in ipairs(F.flatElements(w)) do
        local ok, why = H.drawn(w, f.zone, f.el)
        if ok then r.good = r.good + 1
        elseif ok == nil then r.out = r.out + 1
        else r.bad[#r.bad + 1] = H.stopName(f.zone, f.el) .. " (" .. tostring(why) .. ")" end
        if string.find(f.zone, "MC%d+$") or (f.el.item and shown and f.el.item:getContainer() ~= shown) then r.left[#r.left + 1] = H.stopName(f.zone, f.el) end
    end
    return r
end
function H.some(t)
    local o = {}
    for i = 1, math.min(#t, 4) do o[i] = t[i] end
    return table.concat(o, "; ") .. ((#t > 4) and ("; and " .. (#t - 4) .. " more") or "")
end
function H.checkStops(k, what)
    local r = H.stops(k)
    check(r.good > 0 and #r.bad == 0, what .. ": every stop is a control that is drawn there",
        r.good .. " are, " .. r.out .. " not looked at (out of view, or a panel that keeps no list)" .. ((#r.bad > 0) and (", " .. #r.bad .. " are not: " .. H.some(r.bad)) or ""))
    return r
end

-- ===================================================================== a part of the test, from a clean start
function H.tidy()
    H.deaf()
    if S.held.L then S.held.L = nil; H.post("UP L") end
    H.ctrlUp()
    H.padOff()
    H.backAll()
    S.isCell, S.bagInv = {}, nil
    ISTimedActionQueue.clear(p)
    if not S.started then return end
    RT.pairOpen()
    WW.closeObjectCard(pn)
    for _, w in ipairs({ RT.cw(), RT.ww() }) do H.filterShut(w); H.clear(w) end
    CW.closeColumns(RT.cw())
    WW.closeColumns(RT.ww())
    RT.charTab("loot")
    RT.worldTab("loot")
    p:setClothingItem_Back(S.backWas)
    p:setPrimaryHandItem(S.handP)
    p:setSecondaryHandItem(S.handS)
    RT.takeBack()
    H.asList(p:getInventory())
    for _, k in ipairs(S.crates) do if k.o then H.asList(k.inv) end end
    H.stand(S.x + 0.5, S.y + 0.5)
    ZEDQA_LAYOUT_DEFAULT(nil)
    H.reread()
end
-- opt: mouse = it needs the posted mouse; any = in every language, not only in English
function H.part(name, opt)
    opt = opt or {}
    Q.step(3, function()
        H.tidy()
        S.ok, S.off, S.name = not S.dead, nil, name
        if not S.ok then return end
        local why = nil
        if LANG ~= "EN" and not opt.any then why = "the runs in English have it"
        elseif opt.mouse and not S.mouse then why = "no posted mouse: key_post.ps1 does not run beside this game" end
        if why then S.ok = false; Q.skip(name, why) else say("part: " .. name) end
    end)
    Q.step(60, function() end)
end

-- ===================================================================== set-up
Q.step(5, function()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.inst = p:isTimedActionInstantCheat()
    S.backWas, S.handP, S.handS = p:getClothingItem_Back(), p:getPrimaryHandItem(), p:getSecondaryHandItem()
    local md = p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.x, S.y = math.floor(p:getX()), math.floor(p:getY())
    S.name = "the test"
    S.ok = true
end)
waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and cw._mainContent ~= nil and ww._mainContent ~= nil and ww._containerStrip ~= nil
        and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0
end, function(ok)
    if not need(ok, "both windows are open") then S.dead = true; return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    S.filterC = (H.cnt("c")._zedFilter or NIL).open and true or false
    S.filterW = (H.cnt("w")._zedFilter or NIL).open and true or false
    Det.setLockedMode("kbm")
    p:setTimedActionInstantCheat(true)
    S.near = ZeD.NearbyLoot.on()
    if S.near then ZeD.Settings.setNearbyLoot(false) end
    S.started = true
    local a, b = H.square(1, 0), H.square(-1, 0)
    if not need(a and b and a:isFree(false) and b:isFree(false), "a free square on either side of him", S.x .. "," .. S.y) then S.dead = true; return end
    S.A, S.B = H.crateOn(a, "the first crate"), H.crateOn(b, "the second crate")
    if not need(S.A.inv ~= nil and S.B.inv ~= nil, "two crates that hold things") then S.dead = true end
    H.reread()
    say("language " .. LANG .. ", screen " .. SW .. "x" .. SH .. ", scale " .. tostring(ZeD.T.scale) .. ", One list was " .. tostring(S.near) .. ", he stands on " .. S.x .. "," .. S.y)
end)
-- is the posted mouse there at all? (ten seconds: key_post.ps1 looks for the game's window every few of them)
step(20, function()
    S.mx, S.my = math.floor(SW / 2), math.floor(SH / 3)
    H.post("MOVE")
end)
Q.waitFor(1, 900, function() return S.dead or H.there() end, function(ok)
    S.mouse = ok and not S.dead
    if not S.dead then
        check(S.mouse, "the posted mouse reaches this game (key_post.ps1 is not beside the game: start it with pwsh -File key_post.ps1 -Minutes 30)", H.pointer())
    end
end)

-- ===================================================================== A2: one crate on show, picked by its own button
-- the head of the World window's list as it is drawn: every word above the first row (or the row of column names), and its buttons
function H.cut(t, name) return #t > 4 and string.sub(t, -3) == "..." and string.sub(name, 1, #t - 3) == string.sub(t, 1, #t - 3) end
function H.readHead(into)
    step(12, function() H.listen(H.cnt("w")) end)
    step(8, function()
        local e, c, w = H.deaf(), H.cnt("w"), RT.ww()
        local d = { words = {}, has = {}, kinds = {}, title = tostring(w._titleBase), wide = w:getWidth(), cols = WW._colCount(w) }
        local line = nil
        for _, z in ipairs(c._hitZones or {}) do
            local names = type(z.id) == "string" and string.sub(z.id, 1, 4) == "hdr:"
            if (names or S.isCell[z.id]) and (not line or z.y < line) then line = z.y end
        end
        d.line = line
        for _, t in ipairs(e.list) do
            if line and t.y < line then d.words[#d.words + 1] = t.s; d.has[t.s] = true end
        end
        local seen = {}
        for _, z in ipairs(c._hitZones or {}) do
            local kind = type(z.id) == "string" and string.match(z.id, "^view:(%a+):") or nil
            if (kind == "flip" or kind == "filter" or kind == "all") and not seen[kind] then seen[kind] = z; d.kinds[#d.kinds + 1] = kind end
        end
        table.sort(d.kinds)
        d.flip, d.filter = seen.flip, seen.filter
        S[into] = d
    end)
end
function H.one(what)   -- the crate alone, two things in it, and its head as it should stay
    step(1, function()
        S.isCell, S.came = {}, nil
        for _, t in ipairs({ { "Base.Hammer", "QA one" }, { "Base.Saw", "QA two" } }) do
            local it = H.put(S.A.inv, t[1], t[2])
            if it then S.isCell[it] = true end
        end
    end)
    H.show(function() return S.A.inv end, "the first crate")
    if what then what() end
    H.readHead("before")
    step(1, function()
        local b, w = S.before, RT.ww()
        local name = tostring((w._containers[H.index(w, S.A.inv) or 0] or {}).name)
        for _, t in ipairs(b.words) do if t == name or H.cut(t, name) then b.name = t end end
        local st = w._mainContent._containerInfo and w._mainContent._containerInfo.stats
        if st and st ~= "" and b.has[st] then b.weight = st end
        -- (a narrow list's head has no room for the weight: at 1280 by 800 it is left out, and stays left out)
        if b.weight == nil then say("NOTE this narrow head has no room for the weight: " .. table.concat(b.words, " | ")) end
        need(b.name ~= nil and (b.weight ~= nil or SW < 1920) and b.flip ~= nil and b.filter ~= nil, "the list's head has the crate's name, its weight, the view button and Filter to begin with",
            "name " .. name .. ", weight " .. tostring(st) .. ", drawn: " .. table.concat(b.words, " | ") .. ", buttons " .. table.concat(b.kinds, ", "))
    end)
end
-- the strip hears a press with Ctrl held on this crate's button (a press that never came would leave the head as it was, and pass)
function H.stripEar()
    step(1, function()
        local s = RT.ww()._containerStrip
        local own, base = rawget(s, "onMouseDown"), s.onMouseDown
        s.onMouseDown = function(self, x, y, ...)
            local z = self:hitZoneAt(x, y)
            if z and z.id == H.index(RT.ww(), S.A.inv) and isCtrlKeyDown() then S.came = true end
            return base(self, x, y, ...)
        end
        H.later("the strip's ear", function() s.onMouseDown = own end)
    end)
end
function H.stillHas(what)
    waitFor(10, 120, function() return #(RT.ww()._mcSelected or {}) == 1 end, function(ok)
        if not need(ok or S.came, what .. " reaches the crate's button", "nothing is picked as a column, and the button had no such press") then return end
        say("NOTE " .. what .. ": " .. (ok and "its button is picked as a column" or "the button had the press, nothing is picked as a column"))
    end)
    rest(700)
    H.readHead("after")
    step(1, function()
        local b, a = S.before, S.after
        local drawn = "drawn: " .. table.concat(a.words, " | ")
        check(a.has[b.name] == true, "A2 " .. what .. ": the list keeps the crate's name", "\"" .. b.name .. "\", " .. drawn)
        if b.weight then check(a.has[b.weight] == true, "A2 " .. what .. ": the list keeps its weight", "\"" .. b.weight .. "\", " .. drawn)
        else check(table.concat(a.words, "|") == table.concat(b.words, "|"), "A2 " .. what .. ": the narrow head keeps all its words", "before " .. table.concat(b.words, " | ") .. ", " .. drawn) end
        check(a.flip ~= nil and a.filter ~= nil and table.concat(a.kinds, ",") == table.concat(b.kinds, ","), "A2 " .. what .. ": the view button and Filter are still there",
            "before " .. table.concat(b.kinds, ", ") .. ", after " .. ((#a.kinds > 0) and table.concat(a.kinds, ", ") or "none"))
        check(a.title == b.title and a.cols == 1 and near(a.wide, b.wide, 1), "A2 " .. what .. ": the title keeps its words, one list as wide as before",
            "title \"" .. b.title .. "\" then \"" .. a.title .. "\", " .. a.cols .. " lists, " .. n0(b.wide) .. " then " .. n0(a.wide) .. " wide")
    end)
end
H.part("A2, a Ctrl-click on the one container on show", { mouse = true })
H.one()
H.shot("A2_0_before")
H.stripEar()
H.ctrl(true)
H.stripClick(function() return S.A.inv end, "the button of the crate on show, with Ctrl")
H.ctrl(false)
H.stillHas("a Ctrl-click")
H.shot("A2_1_ctrl_click")

H.part("A2, A held on the one container on show")
H.one(function() H.padOn(RT.ww) end)
H.focusOn(RT.ww, function() return "worldContainerStrip" end, function(e) return e.inventory == S.A.inv end, "the button of the crate on show")
step(1, function() RT.pad("A", true); P.down("A") end)
rest(700)
step(1, function() S.came = F.holdingA(RT.ww()); P.up(); RT.pad("A", false) end)
step(5, function() RT.pad("A", nil) end)
step(12, function() end)
H.stillHas("A held")
H.shot("A2_2_hold_A")

H.part("A2, a Ctrl-click with Filter open", { mouse = true })
H.one(function()
    H.click("the Filter button", function()
        local z = H.zoneLike(H.cnt("w"), "view:filter:")
        if not z then return nil, nil, "no Filter button is drawn" end
        return H.mid(H.cnt("w"), z)
    end)
    waitFor(5, 200, function() local f = H.cnt("w")._zedFilter; return f ~= nil and f.open and H.zone(H.cnt("w"), "view:fbar:field") ~= nil end, function(ok)
        need(ok, "a click on Filter opens its bar")
    end)
end)
H.stripEar()
H.ctrl(true)
H.stripClick(function() return S.A.inv end, "the button of the crate on show, with Ctrl")
H.ctrl(false)
H.stillHas("a Ctrl-click with Filter open")
step(1, function()
    local c, a = H.cnt("w"), S.after
    local f, z = c._zedFilter, H.zone(c, "view:fbar:field")
    local under = z ~= nil and a.filter ~= nil and z.y >= a.filter.y + a.filter.h - 2
    check(f ~= nil and f.open and under and a.line ~= nil and z.y + z.h <= a.line + 1, "A2 a Ctrl-click with Filter open: its field stays open, under the head and above the rows",
        "open " .. tostring(f and f.open) .. ", the field at " .. (z and (n0(z.y) .. " to " .. n0(z.y + z.h)) or "none") .. ", the Filter button ends at " .. (a.filter and n0(a.filter.y + a.filter.h) or "none") .. ", the rows begin at " .. n0(a.line))
end)
H.shot("A2_3_filter_open")

-- ===================================================================== two lists side by side, in either window
local SIDE = {
    c = { win = RT.cw, zone = "charMainInv", strip = "charContainerStrip", what = "the Character window",
        left = function() return S.bagInv end, right = function() return p:getInventory() end },
    w = { win = RT.ww, zone = "worldMainInv", strip = "worldContainerStrip", what = "the World window",
        left = function() return S.B.inv end, right = function() return S.A.inv end },
}
function H.bagOn()
    S.bag = RT.give("Base.Bag_Schoolbag")
    if not need(S.bag ~= nil, "a school bag") then return end
    p:setClothingItem_Back(S.bag)
    S.bagInv = S.bag:getItemContainer()
    H.asList(S.bagInv)
end
function H.beside(k, inv, what)   -- a second list beside the one on show
    waitFor(5, 300, function() H.reread(); return H.index(H.win(k), inv()) ~= nil end, function(ok)
        if not need(ok, what .. " is on the strip") then return end
        if k == "c" then CW.toggleColumn(inv(), pn) else WW.toggleColumn(inv(), pn) end
    end)
    waitFor(40, 300, function() return H.lists(k) == 2 end, function(ok) need(ok, "two lists side by side", H.lists(k) .. " lists") end)
end

-- ===================================================================== A4b: two lists side by side, from one to the other
function H.stopZone(k, item)   -- the zone the controller's stop of this thing is in
    for _, f in ipairs(F.flatElements(H.win(k))) do if f.el.item == item then return f.zone end end
    return nil
end
-- the container of the thing (or the heading) the controller is on; and its name for the words of a check
function H.onList(k)
    local w = H.win(k)
    local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
    if F.getFocusedWindow(pn) ~= w or not (z and el) then return nil, "nowhere" end
    return (el.item and el.item:getContainer()) or el.catInv or el.stackInv, H.stopName(z.zone, el)
end
-- every thing drawn in the window's lists has a stop where it is drawn: how many have one, and the names of those that do not
function H.unstopped(k)
    local els, seen, n, none = F.flatElements(H.win(k)), {}, 0, {}
    for _, z in ipairs(H.cnt(k)._hitZones or {}) do
        if type(z.id) == "userdata" and instanceof(z.id, "InventoryItem") and not seen[z.id] then
            seen[z.id] = true
            local at = nil
            for _, f in ipairs(els) do
                local el = f.el
                if el.item == z.id and near(el.y, z.y, 2) and el.x < z.x + z.w and el.x + (el.w or 1) > z.x then at = el end
            end
            if at then n = n + 1 else none[#none + 1] = "\"" .. tostring(z.id:getName()) .. "\" at " .. n0(z.x) .. "," .. n0(z.y) end
        end
    end
    return n, none
end
function H.checkThings(k, what)
    local n, none = H.unstopped(k)
    check(n > 0 and #none == 0, what .. ": every thing in sight has a stop where it is drawn", n .. " have one" .. ((#none > 0) and (", " .. #none .. " have none: " .. H.some(none)) or ""))
end
-- from a thing in sight of one list, one press toward the other
function H.across(k, who, dir, from, to, words)
    local D, S0 = SIDE[k], {}
    H.focusOn(D.win, function()
        S0.item = nil
        for _, f in ipairs(F.flatElements(D.win())) do
            if not S0.item and f.el.item and not f.el.offscreen and f.el.item:getContainer() == from() then S0.item = f.el.item end
        end
        return S0.item and H.stopZone(k, S0.item)
    end, function(e) return S0.item ~= nil and e.item == S0.item end, "a row of " .. words[1])
    P.tapDir(step, dir)
    step(8, function()
        local inv, name = H.onList(k)
        check(inv ~= nil and inv == to(), who .. ": " .. words[2], "from \"" .. tostring(S0.item:getName()) .. "\" to " .. name)
    end)
end
-- Down past the last thing of the list on the left: it comes out on a control that is drawn. Where it is not, A is pressed on it and what
-- that moved is told, then put back (the first run found stops of the foot's buttons, which lists side by side do not draw)
function H.downPast(k, who)
    local D, S0 = SIDE[k], {}
    H.focusOn(D.win, function()
        local y = -1
        S0.item = nil
        for _, f in ipairs(F.flatElements(D.win())) do
            local it = f.el.item
            if it and not f.el.offscreen and it:getContainer() == D.left() and (f.el.y or 0) > y then S0.item, y = it, f.el.y or 0 end
        end
        return S0.item and H.stopZone(k, S0.item)
    end, function(e) return S0.item ~= nil and e.item == S0.item end, "the last row of the list on the left")
    P.tapDir(step, "down")
    step(8, function()
        local w = H.win(k)
        local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
        local good, why
        if z and el then good, why = H.drawn(w, z.zone, el) end
        S0.at = (z and el) and H.stopName(z.zone, el) or "nowhere"
        S0.bad = z ~= nil and el ~= nil and good == false
        check(not S0.bad, who .. ": Down past the last row of the list on the left comes out on a control that is drawn",
            "from \"" .. tostring(S0.item:getName()) .. "\" to " .. S0.at .. ((why and good ~= true) and (" (" .. tostring(why) .. ")") or ""))
    end)
    H.when(function() return S0.bad end)
    H.shot("A4b_" .. k .. "_not_drawn")
    step(1, function()
        S0.was, S0.seen = {}, {}
        for _, inv in ipairs({ D.left(), D.right(), S.A.inv, S.B.inv }) do
            for i = 0, (S0.seen[inv] and 0 or inv:getItems():size()) - 1 do local it = inv:getItems():get(i); S0.was[#S0.was + 1] = { it = it, inv = inv } end
            S0.seen[inv] = true
        end
        H.later("the things A moved", function()
            ISTimedActionQueue.clear(p)
            for _, r in ipairs(S0.was) do
                local c = r.it:getContainer()
                if c ~= nil and c ~= r.inv then c:Remove(r.it); r.inv:AddItem(r.it) end
            end
        end)
    end)
    H.button("A")
    rest(6000)
    step(1, function()
        local n, names = 0, {}
        for _, r in ipairs(S0.was) do
            if r.it:getContainer() ~= r.inv then n = n + 1; names[#names + 1] = tostring(r.it:getName()) end
        end
        check(n == 0, who .. ": A on it, where nothing is drawn, moves nothing", n .. " things moved in 6 seconds" .. ((n > 0) and (": " .. H.some(names)) or ""))
    end)
    H.always()
end
for _, k in ipairs({ "c", "w" }) do
    local D = SIDE[k]
    local who = "A4b " .. D.what .. ", two lists side by side"
    H.part(who)
    step(1, function()
        if k == "c" then H.bagOn() end
        if not S.ok then return end
        for i, t in ipairs({ "Base.Hammer", "Base.Screwdriver", "Base.Saw" }) do H.put(D.left(), t, "QA left " .. i); H.put(D.right(), t, "QA right " .. i) end
    end)
    H.show(function() return S.A.inv end, "the first crate")
    H.beside(k, D.left, "the second list's container")
    H.padOn(D.win)
    step(20, function()
        H.checkStops(k, who)
        H.checkThings(k, who)
    end)
    H.across(k, who, "right", D.left, D.right, { "the list on the left", "Right from the list on the left goes to the list on the right" })
    H.across(k, who, "left", D.right, D.left, { "the list on the right", "Left from the list on the right goes to the list on the left" })
    H.shot("A4b_" .. k .. "_two_lists")
    H.downPast(k, who)
end
-- the crate on show picked as well, by A held on its own button, and let go again: the same two lists all along
H.part("A4b the World window, the crate on show picked too, then let go")
step(1, function()
    H.fill(S.A.inv)
    for i, t in ipairs({ "Base.Hammer", "Base.Screwdriver", "Base.Saw" }) do H.put(S.B.inv, t, "QA left " .. i) end
end)
H.show(function() return S.A.inv end, "the first crate")
H.beside("w", function() return S.B.inv end, "the second crate")
H.padOn(RT.ww)
for _, want in ipairs({ 2, 1 }) do
    H.focusOn(RT.ww, function() return "worldContainerStrip" end, function(e) return e.inventory == S.A.inv end, "the first crate's button")
    H.button("A", 700)
    waitFor(5, 300, function() return #(RT.ww()._mcSelected or {}) == want end, function(ok)
        need(ok and H.lists("w") == 2, "A held on its button " .. ((want == 2) and "picks it too" or "lets it go again") .. ", two lists on show", #(RT.ww()._mcSelected or {}) .. " picked, " .. H.lists("w") .. " lists")
    end)
end
step(30, function()
    for _, cs in ipairs(H.cnt("w")._colStates) do if cs.inventory == S.A.inv and cs.scroll then cs.scroll:setScrollPos(1) end end
end)
rest(500)
step(1, function()
    local who = "A4b the World window, the crate on show picked and let go, its list at its foot"
    H.checkStops("w", who)
    H.checkThings("w", who)
end)
H.across("w", "A4b the World window, the crate on show picked and let go", "right", function() return S.B.inv end, function() return S.A.inv end,
    { "the second crate's list", "Right from the second crate's list goes to the first crate's" })
-- (Build has not said what a press toward a shorter list is to do from a row with nothing beside it: only told)
H.focusOn(RT.ww, function()
    S.low = nil
    for _, f in ipairs(F.flatElements(RT.ww())) do
        if f.el.item and not f.el.offscreen and f.el.item:getContainer() == S.A.inv and (not S.low or f.el.y > S.low.y) then S.low = f.el end
    end
    return S.low and H.stopZone("w", S.low.item)
end, function(e) return S.low ~= nil and e.item == S.low.item end, "the lowest row of the long list in sight")
P.tapDir(step, "left")
step(8, function() local _, name = H.onList("w"); say("NOTE A4b Left from the long list's lowest row, where the list beside it (three things) has none: to " .. name) end)
H.shot("A4b_w_picked_and_let_go")

-- ===================================================================== A3: the second list closed by A, and by A held
function H.landing()
    local w = F.getFocusedWindow(pn)
    local z, el = w and F.getFocusedZone(w), w and F.getFocusedElement(w)
    if not (z and el) then return "nowhere", false, "no stop has the controller" end
    local ok, why = H.drawn(w, z.zone, el)
    if string.find(z.zone, "MC%d+$") and H.lists((w == RT.cw()) and "c" or "w") < 2 then ok, why = false, "a stop of a list that is closed" end
    return H.stopName(z.zone, el), ok, why, el
end
for _, k in ipairs({ "c", "w" }) do
    for _, how in ipairs({ "a tap of A", "A held" }) do
        local D, held = SIDE[k], how == "A held"
        local who = "A3 " .. D.what .. ", " .. how .. " on the second list's button"
        H.part(who)
        step(1, function()
            if k == "c" then H.bagOn() end
            if not S.ok then return end
            for i, t in ipairs({ "Base.Hammer", "Base.Screwdriver", "Base.Saw" }) do H.put(D.left(), t, "QA left " .. i); H.put(D.right(), t, "QA right " .. i) end
        end)
        H.show(function() return S.A.inv end, "the first crate")
        H.beside(k, D.left, "the second list's container")
        H.padOn(D.win)
        H.focusOn(D.win, function() return D.strip end, function(e) return e.inventory == D.left() end, "the second list's button")
        H.button("A", held and 700 or nil)
        waitFor(5, 300, function() return #(D.win()._mcSelected or {}) == 0 end, function(ok)
            need(ok, "the press closes the second list", #(D.win()._mcSelected or {}) .. " picked as columns, " .. H.lists(k) .. " lists")
        end)
        step(40, function()
            local r = H.stops(k)
            check(#r.left == 0, who .. ": no stop of the closed list is left",
                H.nameOf(H.cnt(k)._inventory) .. " on show" .. ((#r.left > 0) and (", " .. #r.left .. " left: " .. H.some(r.left)) or ", none left"))
            H.checkStops(k, who)
        end)
        H.focusOn(D.win, function() return D.zone end, function(e) return e.item ~= nil and not e.offscreen end, "the first row of the list on show")
        step(1, function() S.walk, S.wrong, S.unseen, S.at = { (H.landing()) }, {}, 0, F.getFocusedElement(D.win()) end)
        for _ = 1, 6 do
            P.tapDir(step, "right")
            step(4, function()
                local name, ok, why, el = H.landing()
                if el ~= S.at then S.walk[#S.walk + 1] = name end
                S.at = el
                if ok == false then S.wrong[#S.wrong + 1] = name .. " (" .. tostring(why) .. ")" elseif ok == nil then S.unseen = S.unseen + 1 end
            end)
        end
        step(1, function()
            if #S.walk < 2 then say("NOTE Right moved the controller nowhere from the first row") end
            check(#S.wrong == 0, who .. ": six presses of Right from the first row land only on controls that are drawn",
                table.concat(S.walk, ", then ") .. ((S.unseen > 0) and ("; " .. S.unseen .. " landings not looked at") or "") .. ((#S.wrong > 0) and ("; not drawn: " .. H.some(S.wrong)) or ""))
        end)
        if held then H.shot("A3_" .. k .. "_hold_A") else H.shot("A3_" .. k .. "_tap_A") end
    end
end

-- ===================================================================== A4: two lists, then one, in Grid view
-- (one of each and all of one kind, so that no two share a cell and no heading comes between them)
local KINDS = { "Bowl", "Pot", "Kettle", "Spatula", "Ladle", "Whisk", "Strainer", "RoastingPan", "BakingPan", "MuffinTray", "Plate", "TinOpener", "Corkscrew", "CheeseGrater",
    "PizzaCutter", "BottleOpener", "GrillBrush", "BastingBrush" }
function H.fill(inv)
    S.isCell = {}
    local n = 0
    for i, t in ipairs(KINDS) do
        local it = H.put(inv, "Base." .. t, string.format("QA cell %02d", i))
        if it then S.isCell[it] = true; n = n + 1 end
    end
    need(n >= 14, "things of at least 14 kinds", n .. " made")
end
function H.cells(k)
    local t = {}
    for _, z in ipairs(H.cnt(k)._hitZones or {}) do if S.isCell[z.id] then t[#t + 1] = z end end
    table.sort(t, function(a, b) if a.y ~= b.y then return a.y < b.y end return a.x < b.x end)
    return t
end
function H.gridStep(k, who, dir, want, words)
    H.focusOn(function() return H.win(k) end, function() return S.first and H.stopZone(k, S.first.id) end, function(e) return S.first ~= nil and e.item == S.first.id end, "the first cell")
    P.tapDir(step, dir)
    step(8, function()
        local w = F.getFocusedWindow(pn)
        local el = w and F.getFocusedElement(w)
        local to = want()
        check(w == H.win(k) and el ~= nil and el.item == to.id, who .. ": " .. words, "from \"" .. S.first.id:getName() .. "\" at " .. n0(S.first.x) .. "," .. n0(S.first.y) .. " to "
            .. tostring((H.landing())) .. ", wanted \"" .. to.id:getName() .. "\" at " .. n0(to.x) .. "," .. n0(to.y))
    end)
end
function H.gridOne(k, who)   -- one list is left, in Grid view
    waitFor(20, 300, function() local w = H.win(k); return #(w._mcSelected or {}) == 1 and w._mainVisible == false and #H.cells(k) >= 8 end, function(ok)
        local w = H.win(k)
        if not need(ok, "one list is left, with its cells", #(w._mcSelected or {}) .. " picked, the main list shown " .. tostring(w._mainVisible) .. ", " .. #H.cells(k) .. " cells drawn") then return end
    end)
    step(40, function()
        local t = H.cells(k)
        S.first, S.right, S.below = t[1], nil, nil
        for _, z in ipairs(t) do
            if not S.right and z.y == S.first.y and z.x > S.first.x then S.right = z end
            if not S.below and z.y > S.first.y and near(z.x, S.first.x, 2) then S.below = z end
        end
        if not need(S.right ~= nil and S.below ~= nil, "two rows of cells of the same width", #t .. " cells, the first at " .. n0(t[1].x) .. "," .. n0(t[1].y)) then return end
        H.checkStops(k, who)
        local c, w, bad = H.cnt(k), H.win(k), {}
        for _, kind in ipairs({ "flip", "filter" }) do
            local z, got = H.zoneLike(c, "view:" .. kind .. ":"), nil
            for _, f in ipairs(F.flatElements(w)) do if z and f.el.id == z.id then got = f end end
            local good, why = nil, nil
            if got then good, why = H.drawn(w, got.zone, got.el) end
            local word = (kind == "flip") and "the view button" or "Filter"
            if not z then bad[#bad + 1] = word .. " is not drawn"
            elseif not got then bad[#bad + 1] = word .. " has no stop"
            elseif not good then bad[#bad + 1] = word .. ": " .. tostring(why) end
        end
        check(#bad == 0, who .. ": the view button and Filter have a stop where they are drawn", (#bad > 0) and table.concat(bad, "; ") or "both")
    end)
    H.gridStep(k, who, "down", function() return S.below end, "Down from the first cell goes one row down")
    H.gridStep(k, who, "right", function() return S.right end, "Right from the first cell goes one cell on")
end
H.part("A4 the Character window, two lists then one, in Grid view")
step(1, function()
    H.bagOn()
    if not S.ok then return end
    H.fill(S.bagInv)
    H.put(p:getInventory(), "Base.Hammer", "QA main")
    H.asList(S.bagInv, true)
    H.asList(p:getInventory(), true)
end)
H.beside("c", function() return S.bagInv end, "the bag")
H.shot("A4_c_two_lists")
H.padOn(RT.cw)
H.focusOn(RT.cw, function() return "charContainerStrip" end, function(e) return e.inventory == p:getInventory() end, "the button of his own things")
H.button("A", 700)
H.gridOne("c", "A4 the Character window, the bag left alone in Grid view")
H.shot("A4_c_one_list")

H.part("A4 the World window, two lists then one, in Grid view")
step(1, function()
    H.fill(S.A.inv)
    for _, c in ipairs(RT.ww()._containers or {}) do if c.isFloor then S.floor = c.inventory end end
    if not need(S.floor ~= nil, "the Floor is on the strip") then return end
    H.asList(S.A.inv, true)
    H.asList(S.floor, true)
end)
H.show(function() return S.floor end, "the Floor")
H.beside("w", function() return S.A.inv end, "the first crate")
H.shot("A4_w_two_lists")
H.padOn(RT.ww)
H.focusOn(RT.ww, function() return "worldContainerStrip" end, function(e) return e.inventory == S.floor end, "the Floor's button")
H.button("A", 700)
H.gridOne("w", "A4 the World window, the crate left alone in Grid view")
H.shot("A4_w_one_list")

-- ===================================================================== A4b: one list left of two, in list view, longer than its view
-- the controller's mark as it is painted: ZeD.Focus.mark heard while the walk goes on (the row the pad is on is drawn for real every frame)
function H.hearMarks()
    local own = ZeD.Focus.mark
    ZeD.Focus.mark = function(panel, x, y, ...)
        if S.marks and #S.marks < 200 then S.marks[#S.marks + 1] = { p = panel, y = y } end
        return own(panel, x, y, ...)
    end
    H.later("the controller's mark", function() ZeD.Focus.mark, S.marks = own, nil end)
end
H.WALK = 20
for _, k in ipairs({ "c", "w" }) do
    local D = SIDE[k]
    local who = "A4b " .. D.what .. ", " .. ((k == "c") and "the bag" or "the crate on show") .. " left alone as a list"
    local function long() if k == "c" then return S.bagInv end return S.A.inv end
    H.part(who)
    step(1, function()
        if k == "c" then
            H.bagOn()
            if not S.ok then return end
            H.put(p:getInventory(), "Base.Hammer", "QA main")
        end
        H.fill(long())
    end)
    if k == "c" then H.beside("c", long, "the bag") else H.show(long, "the first crate") end
    H.padOn(D.win)
    -- (the World window's crate on show: A held on its own button picks it, and it stands alone as a picked list)
    H.focusOn(D.win, function() return D.strip end, function(e) return e.inventory == D.right() end, (k == "c") and "the button of his own things" or "the crate's own button")
    H.button("A", 700)
    waitFor(20, 300, function() local w = D.win(); return #(w._mcSelected or {}) == 1 and #H.cells(k) > 0 and w._mcSelected[1] ~= nil end, function(ok)
        need(ok, "one list is left, its rows drawn", #(D.win()._mcSelected or {}) .. " picked, " .. #H.cells(k) .. " rows drawn")
    end)
    step(40, function()
        -- the things in the order of their rows, those out of view too
        S.row, S.at, S.bad, S.crossed = {}, 1, {}, 0
        local zone, own = nil, {}
        for _, f in ipairs(F.flatElements(D.win())) do
            if f.el.item and S.isCell[f.el.item] and not own[f.el.item] and (zone == nil or f.zone == zone) then
                zone = f.zone
                own[f.el.item] = true
                S.row[#S.row + 1] = { item = f.el.item, y = f.el.y, out = f.el.offscreen and true or false }
            end
        end
        table.sort(S.row, function(a, b) return a.y < b.y end)
        local out = 0
        for _, r in ipairs(S.row) do if r.out then out = out + 1 end end
        S.walkZone = zone
        if not need(#S.row >= 14 and out >= 3 and #S.row <= H.WALK, "a list longer than its view", #S.row .. " rows, " .. out .. " of them out of view") then return end
        H.checkStops(k, who)
        H.checkThings(k, who)
    end)
    H.focusOn(D.win, function() return S.walkZone end, function(e) return S.row[1] ~= nil and e.item == S.row[1].item end, "the first row")
    step(1, function() H.hearMarks() end)
    for _ = 1, H.WALK do
        H.when(function() return S.at < #S.row and #S.bad < 3 end)
        step(1, function() S.marks = nil end)
        P.tapDir(step, "down")
        step(1, function() S.marks = {} end)
        step(4, function()
            local w = D.win()
            local z, el, to = F.getFocusedZone(w), F.getFocusedElement(w), S.row[S.at + 1]
            local marks = S.marks or {}
            S.marks = nil
            if el and (el.isCatHead or el.isStackHead) then   -- (a heading between two rows is a stop of its own)
                S.crossed = S.crossed + 1
                if S.crossed > 4 then S.bad[#S.bad + 1] = "headings and no row" end
                return
            end
            S.at = S.at + 1
            local name = "press " .. (S.at - 1) .. ", \"" .. to.item:getName() .. "\""
            if F.getFocusedWindow(pn) ~= w or not (z and el) or el.item ~= to.item then S.bad[#S.bad + 1] = name .. ": the controller is on " .. ((z and el) and H.stopName(z.zone, el) or "nothing"); return end
            local ok, why = H.drawn(w, z.zone, el)
            if ok ~= true then S.bad[#S.bad + 1] = name .. " is not in sight (" .. tostring(why) .. ")"; return end
            local seen = false
            for _, m in ipairs(marks) do if m.p == w._mainContent and near(m.y, el.y, 2) then seen = true end end
            if not seen then S.bad[#S.bad + 1] = name .. " has no mark on it" end
        end)
        H.always()
    end
    step(1, function()
        check(#S.bad == 0 and S.at == #S.row, who .. ": Down thing by thing to its foot, each in sight and with the controller's mark",
            (S.at - 1) .. " presses, " .. #S.row .. " rows" .. ((#S.bad > 0) and ("; " .. H.some(S.bad)) or ""))
        H.back("the controller's mark")
    end)
    H.shot("A4b_" .. k .. "_one_list_foot")
    H.focusOn(D.win, function() return S.walkZone end, function(e) return S.row[1] ~= nil and e.item == S.row[1].item end, "the first row again")
    step(20, function() end)
    P.tapDir(step, "left")
    step(8, function()
        local inv, name = H.onList(k)
        check(name ~= "nowhere" and inv ~= long(), who .. ": one press of Left from a row leaves the list", "from \"" .. S.row[1].item:getName() .. "\" to " .. name)
    end)
end

-- ===================================================================== A6: three lists, a card, a step, the card closed
function H.threeNames(only)
    local t = {}
    for i, cs in ipairs(H.cnt("w")._colStates or {}) do t[i] = H.nameOf(cs.inventory) end
    if only then table.sort(t) end
    return table.concat(t, ", ")
end
H.part("A6 three lists and a campfire's card")
step(1, function()
    local sq = { H.square(1, -1), H.square(-1, -1), H.square(0, -2), H.square(0, -1) }
    for i = 1, 4 do if not need(sq[i] ~= nil and sq[i]:isFree(false), "four free squares north of him", "number " .. i) then return end end
    S.fireSq = sq[2]
    H.later("the campfire and two crates", function()
        WW.closeObjectCard(pn)
        local lo = SCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
        if lo then SCampfireSystem.instance:removeCampfire(lo) end
        for _, k in ipairs({ S.C or false, S.D or false }) do if k then H.crateAway(k) end end
        S.C, S.D = nil, nil
    end)
    S.C, S.D = H.crateOn(sq[1], "the third crate"), H.crateOn(sq[3], "the far crate")
    SCampfireSystem.instance:addCampfire(sq[2])
    for i, k in ipairs({ S.A, S.B, S.C, S.D }) do H.put(k.inv, ({ "Base.Hammer", "Base.Saw", "Base.Screwdriver", "Base.Wrench" })[i], "QA in crate " .. i) end
end)
H.show(function() return S.A.inv end, "the first crate")
H.beside("w", function() return S.B.inv end, "the second crate")
step(1, function() WW.toggleColumn(S.C.inv, pn) end)
waitFor(40, 300, function() return H.lists("w") == 3 end, function(ok) need(ok, "three lists side by side on this screen", H.lists("w") .. " lists") end)
rest(800)
step(1, function() S.three, S.threeSet, S.idx = H.threeNames(), H.threeNames(true), H.index(RT.ww(), S.A.inv) end)
H.shot("A6_1_three_lists")
waitFor(20, 300, function() return CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq) ~= nil end, function(ok)
    if not need(ok, "a campfire beside him") then return end
    local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
    ISCampingMenu.onDisplayInfo(nil, p, lo:getIsoObject(), lo)
end)
waitFor(5, 300, function() local w = RT.ww(); return w._drawerObject ~= nil and w._drawerMode == "object" end, function(ok)
    need(ok, "the campfire's Info opens its card in the World window", tostring(RT.ww()._drawerMode))
end)
rest(1200)
step(1, function()
    S.two = (H.lists("w") > 0) and H.threeNames() or H.nameOf(H.cnt("w")._inventory)
    S.pushed = 3 - math.max(1, H.lists("w"))
    if not need(RT.ww()._drawerObject ~= nil, "the card is open") then return end
    if S.pushed == 0 then
        S.ok = false
        Q.skip("A6 the lists a card pushes out", "all three have room beside the card on this screen: " .. S.two)
    end
end)
H.shot("A6_2_card_open")
step(1, function() H.stand(S.x + 0.5, S.y - 0.5); H.reread() end)
waitFor(10, 600, function() local i = H.index(RT.ww(), S.A.inv); return i ~= nil and i ~= S.idx and H.index(RT.ww(), S.D.inv) ~= nil end, function(ok)
    need(ok, "a tile further north the crates' order is another", "the first crate was number " .. tostring(S.idx) .. ", is " .. tostring(H.index(RT.ww(), S.A.inv)) .. ", the far crate " .. tostring(H.index(RT.ww(), S.D.inv)))
end)
rest(500)
step(1, function()
    if not need(RT.ww()._drawerObject ~= nil, "the card is still open after the step") then return end
    say("NOTE he is set a tile north, not walked there; the first crate was number " .. S.idx .. " and is " .. tostring(H.index(RT.ww(), S.A.inv)))
    WW.closeObjectCard(pn)
end)
waitFor(5, 600, function() return H.lists("w") == 3 end, function() end)
rest(1500)
step(1, function()
    check(H.threeNames(true) == S.threeSet, "A6 the card had pushed out " .. ((S.pushed > 1) and "all but one list" or "one list of three") .. ", he moves a tile, the card closes: the same three containers are on show, each once",
        "before: " .. S.three .. "; with the card: " .. S.two .. "; after: " .. ((H.lists("w") > 0) and H.threeNames() or (H.nameOf(H.cnt("w")._inventory) .. " alone")))
end)
H.shot("A6_3_card_closed")
-- (once more with him turned while the card is open. What he looks at becomes the list on show, and Build has not said whether the
-- others are to come back then: only told)
H.when(function() return S.pushed == 2 and H.threeNames(true) == S.threeSet end)
step(1, function() local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq); ISCampingMenu.onDisplayInfo(nil, p, lo:getIsoObject(), lo) end)
rest(1500)
step(1, function() p:setDir(IsoDirections.W) end)
rest(1200)
step(1, function() S.two = (H.lists("w") > 0) and H.threeNames() or H.nameOf(H.cnt("w")._inventory); WW.closeObjectCard(pn) end)
rest(1500)
step(1, function()
    say("NOTE A6 he turned west with the card open (then on show: " .. S.two .. "); the card closed: " .. ((H.lists("w") > 0) and H.threeNames() or (H.nameOf(H.cnt("w")._inventory) .. " alone")))
end)
H.always()

-- ===================================================================== A10, A11 and A17: the traits and the breed on an animal's page
-- the names as the game's AnimalGenomeDefinitions.lua writes them, what each is about, and ZeD's words for it
local TRAITS = { { "noEggs", "eggs", "NoEggs" }, { "smallEggs", "eggs", "SmallEggs" }, { "noMilk", "milk", "NoMilk" }, { "poorMilk", "milk", "LowMilk" },
    { "noWool", "wool", "NoWool" }, { "poorWool", "wool", "LowWool" }, { "fidget", "any", "Restless" } }
local B = { list = {} }
function B.label(t) return ZeD.tr("UI_ZeD_Animals_Dis_" .. t[3] .. "_Label") end
function B.view() return AT.getState(RT.ww()) end
function B.animalAt(kind, x, y, name, breed)
    local def = AnimalDefinitions.getDef(kind)
    local a = addAnimal(getCell(), x, y, 0, kind, (breed and def:getBreedByName(breed)) or def:getBreeds():get(0))
    if not a then return nil end
    a:setCustomName(name)
    a:getBehavior():setBlockMovement(true)
    B.list[#B.list + 1] = a
    return a
end
function B.gone()
    for _, a in ipairs(B.list) do if a:isExistInTheWorld() then a:removeFromWorld(); a:removeFromSquare() end end
    B.list = {}
    AP.refreshCache(pn)
end
function B.genes(a)   -- both halves of each gene carry the same name: the game's rule for a trait that shows
    a:getGeneticDisorder():clear()
    local list = a:getFullGenomeList()
    for i = 0, list:size() - 1 do
        local name = TRAITS[(i % #TRAITS) + 1][1]
        list:get(i):getAllele1():setGeneticDisorder(name)
        list:get(i):getAllele2():setGeneticDisorder(name)
    end
    AnimalGene.checkGeneticDisorder(a)
    local has, l = {}, a:getGeneticDisorder()
    for i = 0, l:size() - 1 do has[low(l:get(i))] = true end
    local n = 0
    for _, t in ipairs(TRAITS) do if has[low(t[1])] then n = n + 1 end end
    return n
end
-- what this animal gives, as the game answers it
function B.gives(a)
    local def = AnimalDefinitions.animals[a:getAnimalType()] or {}
    return { any = true, milk = a:canBeMilked() and true or false, wool = a:canBeSheared() and true or false, eggs = (tonumber(def.eggsPerDay) or 0) > 0 }
end
-- the breed as the game's own code has it, as the player reads it, and what ZeD's line of breed, kind and sex ends with
function B.breed(a)
    local b = a:getData() and a:getData():getBreed()
    local raw = b and tostring(b:getName()) or ""
    return raw, getText("IGUI_Breed_" .. raw), getText("IGUI_AnimalType_" .. a:getAnimalType()) .. ", " .. getText("IGUI_Animal_Female")
end
function B.givesWords(g) local t = {}; for _, k in ipairs({ "eggs", "milk", "wool" }) do if g[k] then t[#t + 1] = k end end return (#t > 0) and table.concat(t, " and ") or "nothing" end
H.part("A10, A11 and A17, the traits and the breed on an animal's page", { any = true })
step(1, function()
    B.perk = p:getPerkLevel(Perks.Husbandry)
    B.sub = B.view().submode
    H.later("the animals", function()
        AT.navigate(RT.ww(), "overview")
        AT.switchSubmode(RT.ww(), B.sub)
        p:setPerkLevelDebug(Perks.Husbandry, B.perk)
        B.gone()
    end)
    p:setPerkLevelDebug(Perks.Husbandry, 9)
    B.three = {}
    for i, d in ipairs({ { "cow", "milk", 0, 4 }, { "hen", "eggs", 3, 3, "rhodeisland" }, { "ewe", "milk and wool", -3, 3 } }) do
        local a = B.animalAt(d[1], S.x + d[3], S.y + d[4], "QA " .. d[1], d[5])
        if not need(a ~= nil, "a " .. d[1]) then return end
        local n, g = B.genes(a), B.gives(a)
        if not need(n == #TRAITS, "the " .. d[1] .. " carries all seven traits", n .. " of them, " .. a:getFullGenomeList():size() .. " genes") then return end
        if not need(B.givesWords(g) == d[2], "the game says the " .. d[1] .. " gives " .. d[2], B.givesWords(g)) then return end
        B.three[i] = { a = a, g = g, kind = d[1] }
    end
end)
step(5, function()
    need(p:getPerkLevel(Perks.Husbandry) == 9, "Animal Care is at 9", tostring(p:getPerkLevel(Perks.Husbandry)))
    if not RT.worldTab("animals") then WW.openTab(pn, "animals") end
    AP.refreshCache(pn)
end)
waitFor(20, 1200, function() return RT.ww()._activeTab == "animals" and #(RT.ww()._animalsSubmodeZones or {}) >= 2 end, function(ok)
    need(ok, "the Animals tab is open", tostring(RT.ww()._activeTab))
end)
B.page = {}
for i, kind in ipairs({ "cow", "hen", "ewe" }) do
    step(5, function() AT.showAnimal(RT.ww(), B.three[i].a) end)
    waitFor(40, 400, function() local s = B.view(); return s.view == "animal" and s.animalRef == B.three[i].a and RT.ww()._animalsDetailScroll ~= nil end, function(ok)
        if need(ok, "the " .. kind .. "'s page is open", tostring(B.view().view)) then H.listen(RT.ww()._drawerPanel) end
    end)
    for at = 1, 8 do   -- the page gone through from its top to its foot
        step(1, function()
            local sc = RT.ww()._animalsDetailScroll
            RT.ww()._animalsDetailState.scrollY = math.floor((sc and sc.maxScroll or 0) * (at - 1) / 7)
            S.ear.stop = at
            B.scroll = B.scroll or {}
            B.scroll[at] = RT.ww()._animalsDetailState.scrollY
        end)
        rest(300)
    end
    step(1, function()
        local e, x = H.deaf(), B.three[i]
        local words, count = {}, {}
        for _, t in ipairs(e.list) do words[low(t.s)] = true end
        local shown, listed = {}, {}
        for _, d in ipairs(AD.getVisibleDisorders(x.a, p)) do shown[low(d.key)] = true end
        local wrong, gone, undrawn = {}, {}, {}
        for _, t in ipairs(TRAITS) do
            local lab, fits = B.label(t), x.g[t[2]]
            if shown[low(t[1])] then listed[#listed + 1] = lab end
            if not fits and (shown[low(t[1])] or words[low(lab)]) then wrong[#wrong + 1] = lab end
            if fits and not shown[low(t[1])] then gone[#gone + 1] = lab end
            if fits and shown[low(t[1])] and not words[low(lab)] then undrawn[#undrawn + 1] = lab end
            for _, h in ipairs(e.list) do if low(h.s) == low(lab) then count[h.stop] = (count[h.stop] or 0) + 1 end end
        end
        local who = "A10 the " .. kind .. ", which gives " .. B.givesWords(x.g)
        check(#wrong == 0, who .. ": no trait about what it does not give is on its page", (#wrong > 0) and ("on it: " .. table.concat(wrong, ", ")) or ("listed: " .. table.concat(listed, ", ")))
        check(#gone == 0 and #undrawn == 0, who .. ": the traits that fit it are all there", "listed: " .. table.concat(listed, ", ")
            .. ((#gone > 0) and ("; not listed: " .. table.concat(gone, ", ")) or "") .. ((#undrawn > 0) and ("; not drawn: " .. table.concat(undrawn, ", ")) or ""))
        B.page[kind] = e.after
        -- the line under her name: breed, kind, sex
        local raw, name, tail = B.breed(x.a)
        local line, foot = nil, RT.ww()._drawerPanel:getWidth()
        for _, t in ipairs(e.list) do if #t.s > #tail and string.sub(t.s, -#tail) == tail then line = line or t end end
        if need(line ~= nil and raw ~= "", "A17 the " .. kind .. "'s page has the line with her breed and kind", "a line that ends \"" .. tail .. "\"; the game's breed is " .. raw) then
            local ends = line.x + ZeD.TM:MeasureStringX(line.font, line.s)
            check(line.s == name .. " " .. tail and ends <= foot, "A17 the " .. kind .. "'s page names her breed as the game's own words do, whole on the page",
                "\"" .. line.s .. "\", wanted \"" .. name .. " " .. tail .. "\" (the game's code says " .. raw .. "); it ends at " .. n0(ends) .. " of " .. n0(foot))
        end
        local best = 1
        for at = 1, 8 do if (count[at] or 0) > (count[best] or 0) then best = at end end
        RT.ww()._animalsDetailState.scrollY = B.scroll[best] or 0
    end)
    H.shot("A10_" .. kind)
end
step(1, function()
    local OLD = { SmallEggs = { "Negligible hunger value", "Stillt kaum Hunger" }, Restless = { "Wanders farther than average", "Streift weiter umher als der Schnitt" } }
    local NEW = { SmallEggs = "Eggs are slightly less filling", Restless = "Wanders more often than average" }
    for _, d in ipairs({ { TRAITS[2], "hen" }, { TRAITS[7], "cow" } }) do
        local lab, key = B.label(d[1]), d[1][3]
        local got = (B.page[d[2]] or {})[low(lab)]
        if got == nil then need(false, "A11 the " .. d[2] .. "'s page has the trait " .. lab); return end
        if LANG == "EN" then
            check(got == NEW[key], "A11 " .. lab .. " says what the game does", "\"" .. got .. "\", wanted \"" .. NEW[key] .. "\"")
        else
            check(got ~= OLD[key][1] and got ~= OLD[key][2] and got ~= NEW[key], "A11 " .. lab .. " has new words in this language, neither the old ones nor the English ones (a person reads them)", "\"" .. got .. "\"")
        end
    end
end)

-- ===================================================================== A13: a belt name that lies over another box
-- (the box under the pointer says its name at once: ZeD.Atoms.drawPendingHover. Before, the first name went and for 150 ms there was none)
local K = { MANY = 16, AT_ONCE = 100 }
function K.hud() return ZeD.Belt.getHUD(pn) end
function K.name(b) return tostring(b.kind) .. tostring(b.which or b.i or b.n or "") end
-- is this the key a box asks for its name by? nil: a box whose name goes by something else (another mod's, the ammo's)
function K.says(b, key)
    local kind = tostring(b.kind)
    if kind == "watch" then return string.sub(tostring(key), 1, 5) == "watch" end
    if kind == "hand" and b.which == "p" and key == "ammo" then return true end   -- (a gun in the main hand: its count)
    if kind == "slot" and b.s and b.s.item then return nil end   -- (a thing in the slot: its card stands there, not the slot's name)
    if kind == "hand" or kind == "slot" or kind == "speed" or kind == "bag" or kind == "chat" or kind == "pvp" or kind == "ammo" then return key == K.name(b) end
    return nil
end
-- the widest place where the name lies over a box that is not its own: its middle, only where the belt itself answers that box
function K.over(box)
    local h = K.hud()
    local hx, hy, best = h:getAbsoluteX(), h:getAbsoluteY(), nil
    for _, o in ipairs(h._boxes) do
        local x0, y0 = math.max(box.x, hx + o.x), math.max(box.y, hy + o.y)
        local x1, y1 = math.min(box.x + box.w, hx + o.x + o.w), math.min(box.y + box.h, hy + o.y + o.h)
        if x1 - x0 >= 3 and y1 - y0 >= 3 then
            local x, y = math.floor((x0 + x1) / 2), math.floor((y0 + y1) / 2)
            local at = h:boxAt(x - hx, y - hy)
            if at and K.name(at) ~= K.name(S.b) and (not best or (x1 - x0) * (y1 - y0) > best.size) then
                best = { x = x, y = y, size = (x1 - x0) * (y1 - y0), name = K.name(at), b = at, w = x1 - x0, h = y1 - y0 }
            end
        end
    end
    return best
end
H.part("A13 a belt box's name over another box", { mouse = true, any = true })
step(1, function()
    RT.pairShut()
    local w = RT.give("Base.WristWatch_Left_DigitalBlack")   -- (the tallest neighbor a name can lie over)
    if not need(w ~= nil, "a watch") then return end
    local loc = w:getBodyLocation()
    local was = p:getWornItem(loc)
    H.later("the watch", function() p:removeWornItem(w); if was then p:setWornItem(loc, was) end end)
    p:setWornItem(loc, w)
    K.looked, K.found, K.least = 0, 0, nil
end)
rest(1500)
waitFor(5, 300, function() local h = K.hud(); return h ~= nil and h._drawn and #(h._boxes or {}) > 0 end, function(ok) need(ok, "the belt is on the screen") end)
for i = 1, K.MANY do
    H.when(function()
        local t, W = {}, { bag = true, hand = true, slot = true, speed = true, chat = true, watch = true }
        for _, b in ipairs(K.hud()._boxes) do if W[b.kind] then t[#t + 1] = b end end
        table.sort(t, function(a, b) return a.x < b.x end)
        S.b = t[i]
        return S.b ~= nil
    end)
    H.go("away from the belt", function() return SW / 2, SH / 3 end)
    rest(500)
    H.go("a box of the belt", function() local h = K.hud(); return h:getAbsoluteX() + S.b.x + S.b.w / 2, h:getAbsoluteY() + S.b.y + S.b.h / 2 end)
    waitFor(1, 300, function() local s = ZeD.Balloon._slot; return ZeD.Balloon.up() and s.owner == K.hud() and s.box ~= nil end, function(ok)
        if not ok then say("NOTE no name comes for the box " .. K.name(S.b)); S.off = true end
    end)
    step(15, function()
        local s, h = ZeD.Balloon._slot, K.hud()
        K.looked = K.looked + 1
        S.key, S.words = s.key, tostring(s.content and s.content.title)
        S.box = { x = s.box.x, y = s.box.y, w = s.box.w, h = s.box.h }
        local gap = h:getAbsoluteY() - (S.box.y + S.box.h)
        if not K.least or gap < K.least then K.least = gap end
        S.on = K.over(S.box)
        if not S.on then S.off = true; return end
        K.found = K.found + 1
        S.n, S.none, S.late, S.moved, S.drawnAt, S.still, S.firstAt, S.last = 0, 0, 0, 0, nil, 0, nil, nil
    end)
    H.go("the name, where it lies over another box", function() return S.on.x, S.on.y end)
    step(1, function() S.t0 = getTimestampMs() end)
    waitFor(1, 900, function()
        local s, ms = ZeD.Balloon._slot, getTimestampMs() - S.t0
        S.n = S.n + 1
        -- (a name draws anew every frame and s.t is when it did: the same time in two looks running is a frame with no name)
        if s.t == S.drawnAt then S.still = S.still + 1 else S.still, S.drawnAt = 0, s.t end
        local says = K.says(S.on.b, s.key)
        if s.key == nil or S.still >= 2 then S.none = S.none + 1
        elseif says then S.firstAt = S.firstAt or ms
        elseif says == false and ms > K.AT_ONCE then S.late = S.late + 1 end
        if says and s.box then
            if S.last and not (near(s.box.x, S.last.x) and near(s.box.y, S.last.y)) then S.moved = S.moved + 1 end
            S.last = { x = s.box.x, y = s.box.y }
        end
        S.other = tostring(s.content and s.content.title)
        return ms > 1500
    end, function()
        check(S.none == 0 and S.late == 0 and S.moved == 0, "A13 onto the name of the box " .. K.name(S.b) .. " where it lies over the box " .. S.on.name .. ": no frame without a name, and at once it is that box's",
            "\"" .. S.words .. "\", " .. n0(S.on.w) .. " by " .. n0(S.on.h) .. " dots over it, then \"" .. S.other .. "\"" .. (S.firstAt and (" after " .. S.firstAt .. " ms") or "")
            .. "; of " .. S.n .. " frames " .. S.none .. " with no name, " .. S.late .. " with another box's after the first " .. K.AT_ONCE .. " ms, " .. S.moved .. " with the name jumped")
        S.shoot = K.found == 1
    end)
    step(1, function() if S.shoot then S.shoot = nil; core:TakeFullScreenshot("zqa_fx_read_" .. LANG .. "_" .. SW .. "x" .. SH .. "_A13_name_over_a_box.png") end end)
    step(30, function() end)
    H.always()
end
step(1, function()
    if K.found == 0 then
        Q.skip("A13 a belt box's name over another box", "none of the " .. K.looked .. " names lies over a box that is not its own here; the lowest one ends " .. n0(K.least) .. " dots above the belt's top edge (below 0: inside it)")
    else say("NOTE " .. K.found .. " of " .. K.looked .. " names lie over another box") end
end)

-- ===================================================================== A14: a key's number and "Max weight" are on no card
local C = {}
function C.craft() local w = RT.ww(); return w and w._craftState end
function C.zone(kind, id)
    local st = C.craft()
    for _, z in ipairs((st and st.zones) or {}) do if z.type == kind and (z.w or 0) > 0 and (id == nil or z.id == id) then return z end end
    return nil
end
function C.click(z)
    local d = RT.ww()._drawerPanel
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    d:onMouseDown(x, y)
    if d.onMouseUp then d:onMouseUp(x, y) end
end
function C.row(name)   -- a recipe's row when it is wholly in view; else the list goes to it
    local st = C.craft()
    local g, z = st and st._listGeo, C.zone("recipeRow", name)
    if not (g and z) then return nil end
    if z.y >= g.viewY and z.y + z.h <= g.viewY + g.viewH then return z end
    local span = g.totalH - g.viewH
    if span > 0 then st.scroll:setScrollPos(math.max(0, math.min(1, (st.scroll.scrollPos * span + (z.y - g.viewY) - g.viewH / 2) / span))) end
    return nil
end
function C.preview()
    local c = WW.getObjectCard(pn)
    local e = c and c.entry
    if e and e.def and e.def.id == "preview" and e.t and e.t.d and e.t.entry and e.t.entry.name == C.NAME then return c, e.t end
    return nil
end
C.NAME, C.ID = "CopyBuildingKey", 4321
local GONE = { ["key id"] = true, ["max weight"] = true }   -- (the two rows, in English in every language: a key's number is the game's own and tells a player nothing)
function C.rows(facts)   -- all rows in words, and the first that says a key's number or carries one of the two names
    local all, bad = {}, nil
    for _, f in ipairs(facts or {}) do
        all[#all + 1] = tostring(f.label) .. " " .. tostring(f.value)
        if not bad and (GONE[low(f.label)] or tonumber(f.value) == C.ID) then bad = all[#all] end
    end
    return (#all > 0) and table.concat(all, ", ") or "none", bad, #all
end
H.part("A14 the key's and the bag's rows", { any = true })
step(1, function()
    local key, bag = instanceItem("Base.Key1"), instanceItem("Base.Bag_Schoolbag")
    if not need(key ~= nil and bag ~= nil, "a key and a school bag") then return end
    key:setKeyId(C.ID)   -- (a new key has no number, and then no row)
    bag:setItemCapacity(20)   -- (a new bag has none, and then no Capacity row)
    local all, bad = C.rows((ZeD.itemFacts(key)))
    check(key:getKeyId() == C.ID and bad == nil, "A14 the rows of a key with a number do not give the number", "the key's number is " .. key:getKeyId() .. ", its rows: " .. all)
    local n
    all, bad, n = C.rows((ZeD.itemFacts(bag)))
    check(n > 0 and bad == nil, "A14 a bag's rows have what it holds and no Max weight", all)
    local L = ZeD.ItemCard.FACT_LABELS or NIL
    check(not L["Key ID"] and not L["Max weight"], "A14 ZeD's list of words for the rows has neither of the two", "Key ID " .. tostring(L["Key ID"]) .. ", Max weight " .. tostring(L["Max weight"]))
end)
-- on the card itself: the preview of the recipe that copies a key, its key given a number (the game gives a new one none)
step(5, function()
    pcall(function() ZeD.Stations.unbind(p) end)
    if not RT.worldTab("craft") then WW.openTab(pn, "craft") end
end)
waitFor(10, 900, function() return C.zone("recipeRow") ~= nil end, function(ok)
    if not need(ok, "the Craft tab shows its recipes") then return end
    local st = C.craft()
    local show, all, cat, make = st.show, st.showAll, st.activeCat, instanceItem
    H.later("the Craft tab", function()
        instanceItem = make
        WW.closeObjectCard(pn)
        if st.selected then CC.closeCraft(st) end
        st.show, st.showAll, st.activeCat, st.filterDirty = show, all, cat, true
    end)
    if st.selected then CC.closeCraft(st) end
    CC.setShow(st, "all")
    st.activeCat = "all"
    instanceItem = function(ft, ...)
        local it = make(ft, ...)
        if it and tostring(ft) == "Base.Key1" then it:setKeyId(C.ID) end
        return it
    end
end)
step(30, function() end)
waitFor(3, 600, function() return C.row(C.NAME) ~= nil end, function(ok) if need(ok, "the Craft tab lists " .. C.NAME) then C.click(C.row(C.NAME)) end end)
waitFor(5, 300, function() return C.craft().selected == C.NAME and (C.craft().splitFrac or 0) >= 1 and C.zone("detailIcon") ~= nil end, function(ok)
    if need(ok, "a press on its row opens its card", tostring(C.craft().selected)) then C.click(C.zone("detailIcon")) end
end)
waitFor(5, 300, function() return C.preview() ~= nil end, function(ok) need(ok, "a press on its icon opens the preview") end)
step(30, function() if need(C.preview() ~= nil, "the preview stays open") then H.listen((C.preview())) end end)
step(8, function()
    local e, _, t = H.deaf(), C.preview()
    local made, words, bad = t and t._made and t._made.item, {}, {}
    if not need(made ~= nil and made:getFullType() == "Base.Key1" and made:getKeyId() == C.ID, "the preview's key has a number", made and (made:getFullType() .. ", number " .. made:getKeyId()) or "it made no key") then return end
    for _, h in ipairs(e.list) do
        words[#words + 1] = h.s
        if GONE[low(h.s)] or string.find(h.s, tostring(C.ID), 1, true) then bad[#bad + 1] = "\"" .. h.s .. "\"" end
    end
    if not need(#words > 0, "the preview is drawn") then return end
    check(#bad == 0, "A14 the recipe preview of a key, as drawn, says nothing of its number", ((#bad > 0) and ("it says " .. table.concat(bad, " and ") .. "; ") or "") .. "drawn: " .. H.some(words))
end)
H.shot("A14_key_card")

-- ===================================================================== B1: the animal trailer's Load from here
local V = {}
function V.ms() local w = RT.ww(); return w and ZeD.MechanicsTab.getState(w) or nil end
function V.z(id) local s = V.ms(); return s and s.byId and s.byId[id] or nil end
function V.ids(pre)
    local o, s = {}, V.ms()
    for _, z in ipairs(s and s.zones or {}) do if string.find(tostring(z.id), pre, 1, true) == 1 then o[#o + 1] = z.id .. (z.disabled and " (grey)" or "") end end
    return #o > 0 and table.concat(o, ", ") or "none"
end
-- a button and the line under it wholly inside their column; when they are not, the column is scrolled toward them (true a frame later)
function V.sight(id)
    local s, z = V.ms(), V.z(id)
    if not z then return false end
    local c, foot = z.clip, z.y + z.h + ZeD.T.px(8) + ZeD.T.fontF1H
    if not c or (z.y >= c.y and foot <= c.y + c.h) then return true end
    local d = z.y < c.y and (z.y - c.y - 4) or (foot - c.y - c.h + 4)
    if s.view == "animal" or z.pane == "right" then s.cardScroll = math.max(0, (s.cardScroll or 0) + d) else s.scrollY = math.max(0, (s.scrollY or 0) + d) end
    return false
end
-- a free square behind the trailer from where the game counts about so many tiles to the place animals go in
function V.place(want)
    local best, off = nil, nil
    local far = (V.bx - V.v:getX()) ^ 2 + (V.by - V.v:getY()) ^ 2
    for x = math.floor(V.bx) - 4, math.floor(V.bx) + 4 do
        for y = math.floor(V.by) - 4, math.floor(V.by) + 4 do
            local sq = getCell():getGridSquare(x, y, 0)
            local cx, cy = x + 0.5, y + 0.5
            if sq and sq:isFree(false) and (cx - V.v:getX()) ^ 2 + (cy - V.v:getY()) ^ 2 > far and (cx - p:getX()) ^ 2 + (cy - p:getY()) ^ 2 > 2 then
                local d = V.v:getAreaDist("AnimalEntry", cx, cy, 0)
                if math.floor(d + 0.5) == want and (not off or math.abs(d - want) < off) then best, off = { x, y }, math.abs(d - want) end
            end
        end
    end
    return best
end
H.part("B1 the animal trailer's card, Load from here", { any = true })
step(2, function()
    if not need(ZEDQA_FARM.zone ~= nil, "open ground (zedqa_farm_spot.lua found none)") then return end
    local sq = H.square(5, 0)
    V.v = sq and addVehicleDebug("Base.Trailer_Livestock", IsoDirections.N, nil, sq) or nil
    if not need(V.v ~= nil, "an animal trailer on the field", "none came") then return end
    ZEDQA_CAR_KEEP[V.v] = true
    H.later("the trailer", function()
        B.gone()
        ZEDQA_CAR_KEEP[V.v] = nil
        ZEDQA_CAR_AWAY(V.v)
        V.v = nil
    end)
end)
waitFor(10, 900, function() return ZEDQA_CAR_READY(V.v) end, function(ok)
    if not need(ok, "the trailer rests on the field", "its physics never woke") then return end
    local lid = V.v:getPartById("TrunkDoor") or V.v:getPartById("DoorRear") or V.v:getPartById("TrunkDoorOpened")
    if not need(lid and lid:getDoor(), "the trailer has a lid", "no door part") then return end
    lid:getDoor():setLocked(false)
    lid:getDoor():setOpen(true)
    need(TR.lidOpen(V.v), "its lid is open")
    local at = V.v:getAreaCenter("AnimalEntry")
    V.bx, V.by = at:getX(), at:getY()
    H.stand(V.bx - 2.5, V.by + 1.5)
    V.rows = {}
    for _, want in ipairs({ 1, 2 }) do
        local sp = V.place(want)
        if not need(sp ~= nil, "a free square " .. want .. " tiles from the trailer's back") then return end
        local a = B.animalAt("ewe", sp[1], sp[2], "QA " .. want)
        if not need(a ~= nil, "a ewe there") then return end
        V.rows[want] = { a = a, id = "mech:load:a" .. tostring(a:getAnimalID()) }
    end
end)
step(60, function() ISVehicleMenu.onCheckAnimalInside(V.v, p) end)
for _, want in ipairs({ 1, 2 }) do
    waitFor(10, 1500, function()
        local s = V.ms()
        local cur = s and s.vehicles and s.vehicles[s.idx or 1]
        return RT.ww()._activeTab == "vehicle" and cur ~= nil and cur.id == V.v:getId() and V.sight(V.rows[want].id)
    end, function(ok)
        local d = V.v:getAreaDist("AnimalEntry", V.rows[want].a)
        V.rows[want].d = d
        if not need(ok, "the ewe is on the trailer's list to load, in view", "tab " .. tostring(RT.ww()._activeTab) .. ", " .. V.ids("mech:load:") .. ", " .. r2(d) .. " tiles from the back") then return end
        need(math.floor(d + 0.5) == want, "the game counts " .. want .. " tiles from the back", r2(d))
    end)
    step(40, function() if need(V.sight(V.rows[want].id), "her row stands still in view") then H.listen(RT.ww()._drawerPanel) end end)
    step(8, function()
        local e, z, T = H.deaf(), V.z(V.rows[want].id), ZeD.T
        if not need(z ~= nil, "her Put in button") then return end
        -- the words of her row: those whose middle lies in the two lines beside the button, and the line that begins just under it
        -- (and in the button's own column of the page)
        local mid, half, row, all, left = z.y + z.h / 2, (T.fontF2H + T.fontF1H) / 2 + 2, {}, {}, nil
        local from, to = z.clip and z.clip.x or 0, z.clip and (z.clip.x + z.clip.w) or RT.ww()._drawerPanel:getWidth()
        for _, t in ipairs(e.list) do
            if t.s ~= "" and t.x >= from and t.x < to then
                t.h = H.fontH(t.font)
                t.last = t.x + ZeD.TM:MeasureStringX(t.font, t.s)
                all[#all + 1] = t
                if math.abs(t.y + t.h / 2 - mid) <= half or (t.y > mid and t.y <= z.y + z.h + T.px(8)) then
                    row[#row + 1] = t
                    if not left or t.x < left then left = t.x end
                end
            end
        end
        local size, atLeft = nil, {}
        for _, t in ipairs(row) do
            if t.x <= left + 1 then atLeft[#atLeft + 1] = t
            elseif t.x < z.x and math.abs(t.y + t.h / 2 - mid) <= half and (not size or t.x < size.x) then size = t end
        end
        table.sort(atLeft, function(a, b) return a.y < b.y end)
        if not need(#atLeft == 2 and size ~= nil and left < z.x, "her row has a name, where she is, a size and Put in", #row .. " words in it, " .. #atLeft .. " at the left") then return end
        local name, where = atLeft[1], atLeft[2]
        local who = "B1 Load from here, " .. want .. ((want == 1) and " tile" or " tiles") .. " away: "
        local function said(t) return "\"" .. t.s .. "\" from " .. n0(t.x) .. "," .. n0(t.y) .. " to " .. n0(t.last) .. "," .. n0(t.y + t.h) end
        check(name.last <= size.x and name.last <= z.x, who .. "the name ends before the size and before Put in", said(name) .. "; the size begins at " .. n0(size.x) .. ", Put in at " .. n0(z.x))
        -- where she is touches nothing else: no other words of the page, and not the button
        local on = {}
        for _, t in ipairs(all) do
            if t ~= where and t.x < where.last and t.last > where.x and t.y < where.y + where.h - 1 and t.y + t.h - 1 > where.y then on[#on + 1] = said(t) end
        end
        if z.x < where.last and z.x + z.w > where.x and z.y < where.y + where.h and z.y + z.h > where.y then on[#on + 1] = "Put in from " .. n0(z.x) .. "," .. n0(z.y) .. " to " .. n0(z.x + z.w) .. "," .. n0(z.y + z.h) end
        check(#on == 0 and where.last <= z.x + z.w + 1, who .. "where she is runs over nothing, neither the size nor Put in nor the next row, and ends inside the row (look at zqa_fx_read_"
            .. LANG .. "_" .. SW .. "x" .. SH .. "_B1_trailer_load)", said(where) .. ((#on > 0) and ("; it lies over " .. table.concat(on, " and ")) or "") .. "; the row ends at " .. n0(z.x + z.w))
        check(string.sub(where.s, -3) ~= "...", who .. "where she is stands there whole, not cut short", "\"" .. where.s .. "\"")
    end)
    if want == 1 then H.shot("B1_trailer_load") end
end

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    H.tidy()
    print("ZEDQA MOUSE FREE")
end)
Q.step(30, function()
    for _, k in ipairs(S.crates) do if k.o then H.crateAway(k) end end
    local md = p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.near then ZeD.Settings.setNearbyLoot(true) end
    if S.inst ~= nil then p:setTimedActionInstantCheat(S.inst) end
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
end)
Q.step(40, function()
    H.reread()
    for k, was in pairs({ c = S.filterC, w = S.filterW }) do
        local f = was and H.cnt(k) and H.cnt(k)._zedFilter
        if f and not f.open then ZeD.InvFilter.act(f, "filter", H.win(k)) end
    end
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_read") end
    ZEDQA_HOME("fx_read")
end)
Q.step(40, function()
    local left = 0
    for _, k in ipairs(S.crates) do if k.o then left = left + 1 end end
    check(JoypadState.players[1] == nil and #(RT.cw() and RT.cw()._mcSelected or {}) == 0 and p:getClothingItem_Back() == S.backWas and left == 0 and #B.list == 0 and #S.undo == 0,
        "put back: no controller, no second list, his own bag, no crate and no animal left", "controller " .. tostring(JoypadState.players[1] ~= nil) .. ", " .. left .. " crates, " .. #B.list .. " animals")
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
