-- ZeDUI/tools/qa/fx_more.lua  (Dec 24 2026, QA; tag fx_more): what QA's read of the pair asked for once more (punch 353, points C7 and
-- C8 of ZeDUI/qa/next_pair_20261223/qa_read.md) and point B1 in Large text, in a save, single player. fx_read.lua has the rest.
--   C7   the World window on Loot, One list off, three crates side by side, and an object's card (a generator's) that leaves room for
--        one list only. The card closed again, the same three lists are to be back, each once, in the order they had:
--        first     he turns to face another of the crates while the card is open
--        second    a thing's own card is opened over the generator's and stays up for more than five seconds
--        a guard   one of the crates is taken away while the card is open: the other two come back, that one does not, nothing errors
--   C8   the Livestock Trailer's card with six ewes behind it, a controller on Put in, down the rows of Load from here and up again: the
--        row's second line (where the animal stands) is whole inside the list at each of them. In the text size found, and in Large
--   B1   the same card in Large text: the name ends before the size, the size before Put in, and where the animal stands is whole on a
--        line of its own and runs over nothing (fx_read.lua does it in the text size it finds)
-- What the live versions (1.1.9 and 1.2.5) do with it:
--   C7   first, second and "the other two are back": FAIL on both. They keep the pushed-out lists only as long as at least one of them is
--        still open beside the card; with one list left they forget them the moment the card is gone, and the turn shows the crate he
--        faces. That the crate taken away stays away, and that nothing errors, PASSES there too (nothing comes back at all)
--   C8   there is no such fault on them: they write where the animal stands beside the size, in the button's own height, so it comes
--        into view with the button. The line under the button is new (the mend of B1), and with it came the fault that C8 mends. On the
--        live versions these checks pass, or miss by the pixel or two their line reaches below the button; that says nothing of C8.
--        Only the way down proves the mend: on the way up a row comes in at the upper edge, whole, with the old code too
--   B1   "where she is runs over nothing" FAILS on both: the words run through the size and under Put in. The name ends before the size
--        there as well, so those two pass
-- C7 is run in English only (no words of ZeD's are read in it); C8 and B1 run in every language.
-- A turn is his real facing, set at once (setTargetAndCurrentDirection; setDir leaves his turning animation to catch up): ZeD takes a
-- turn that it reads while his turning animation still plays as seen and leaves the list alone, so a slow turn would prove nothing. That
-- a turn does change the list is tried first, with one crate on show.
-- He is stood where he is wanted, the World window is moved to the right (C7, a wide screen) or made lower (C8) as a player drags it, and
-- the crates, the generator, the trailer and the ewes are made and taken away by the test; the generator's card is opened by the game's
-- own Info row, the lists and the cards by a stand-in controller (fx_pad.lua).
-- It needs zedqa_prelude.lua, zedqa_farm_spot.lua, rt_kit.lua and fx_pad.lua first: fx_more.txt has them in order. No posted mouse.
-- "set-up:" at the head of a FAIL is the test's own trouble and no fault of ZeD. Pictures: zqa_fx_more_<language>_<screen>_<what>.png.
-- It puts back what it changes and leaves him on the drag strip.
if not (RT and QAPAD and ZEDQA_FARM) then error("fx_more: zedqa_farm_spot.lua, rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_more")
Q.maxMs = 600000
local P, IR, F, Det = QAPAD, ZeD.InventoryRenderer, ZeD.Input.Focus, ZeD.Input.Detector
local CW, WW, TR = ZeD_CharacterWindow, ZeD_WorldWindow, ZeD.MechTrailer
local p, pn, core = RT.p, RT.pn, getCore()
local SW, SH = core:getScreenWidth(), core:getScreenHeight()
local LANG = tostring(Translator.getLanguage():name())
local NIL = {}
local S = { ok = false, grid = {}, crates = {}, undo = {} }
local H = {}
local function say(s) Q.say(s) end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
-- S.ok: the part goes on; S.off: these steps are for a thing that is not here (H.when, H.always)
local function on() return S.ok and not S.off end
-- the part cannot go on without this: a FAIL, and the rest of the part is left
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, "set-up: " .. tostring(S.name) .. ": " .. what, detail) end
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
-- the steps after H.when(cond) run only when cond() holds; H.always() ends that (and comes before the next H.when)
function H.when(cond) step(1, function() S.off = not cond() end) end
function H.always() Q.step(1, function() S.off = nil end) end
local function n0(v) return string.format("%d", math.floor((v or 0) + 0.5)) end
local function r2(v) return string.format("%.2f", v or 0) end
function H.some(t)
    local o = {}
    for i = 1, math.min(#t, 4) do o[i] = t[i] end
    return table.concat(o, "; ") .. ((#t > 4) and ("; and " .. (#t - 4) .. " more") or "")
end
-- how many Lua errors the game has counted (nil: this game has no counter)
function H.errN() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end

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
    RT.pad("B", nil)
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
function H.focusOn(getW, zone, pred, what)
    waitFor(2, 200, function() return F.focusWhere(getW(), zone, pred) ~= nil end, function(ok)
        need(ok, "the controller goes to " .. what, zone)
    end)
    step(8, function() end)
end
function H.where()
    local w = RT.ww()
    local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
    return (z and el) and (tostring(el.id) .. " in " .. tostring(z.zone)) or "nothing"
end

-- ===================================================================== things, crates, lists
function H.stand(x, y)
    p:setX(x); p:setY(y); p:setZ(0)
    p:setLastX(x); p:setLastY(y); p:setLastZ(0)
end
function H.put(inv, ft, name)
    local it = inv:AddItem(ft)
    if not it then return nil end
    it:setName(name)
    it:setCustomName(true)
    RT.given[#RT.given + 1] = it
    return it
end
function H.asList(inv)
    local md = p:getModData()
    md.ZeD_GridViews = md.ZeD_GridViews or {}
    local key = IR.containerKey(inv, p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (md.ZeD_GridViews[key] == nil) and NIL or md.ZeD_GridViews[key] end
    IR.setGridKey(key, false, p)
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
    if inv == nil then return "nothing" end
    for _, k in ipairs(S.crates) do if k.inv == inv then return k.name end end
    if inv == p:getInventory() then return "his own things" end
    return tostring(inv:getType())
end
function H.reread() local cw, ww = RT.cw(), RT.ww(); if cw then cw._containerTimer = 30 end; if ww then ww._containerTimer = 30 end end
function H.cnt() local w = RT.ww(); return w and w._mainContent end
function H.index(inv) for i, c in ipairs(RT.ww() and RT.ww()._containers or {}) do if c.inventory == inv then return i end end return nil end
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
function H.show(inv, what)
    step(1, function() H.reread() end)
    waitFor(3, 600, function() return H.index(inv()) ~= nil end, function(ok)
        if need(ok, what .. " is in reach") then WW.selectContainer(inv(), 60, pn) end
    end)
    waitFor(3, 600, function() local w = RT.ww(); return w._mainContent._inventory == inv() and #(w._mcSelected or {}) == 0 end, function(ok)
        need(ok, "the World window shows " .. what .. " alone", H.nameOf(H.cnt()._inventory))
    end)
    step(20, function() end)
end
function H.shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_more_" .. LANG .. "_" .. SW .. "x" .. SH .. "_" .. name .. ".png") end)
    step(45, function() end)
end
-- the lists of the World window as they are drawn, from the left: the rows the list drew, by the container each thing lies in. A
-- container whose rows stand at two places is there twice. apart: how far two lists are from each other at least (px)
function H.listsDrawn(zones, apart)
    local out = {}
    for _, z in ipairs(zones or {}) do
        if type(z.id) == "userdata" and instanceof(z.id, "InventoryItem") then
            local inv, at = z.id:getContainer(), nil
            for _, d in ipairs(out) do if d.inv == inv and math.abs(d.x - z.x) < apart then at = d end end
            if not at then out[#out + 1] = { inv = inv, x = z.x } end
        end
    end
    table.sort(out, function(a, b) return a.x < b.x end)
    return out
end
function H.shown()
    local c, t = H.cnt(), {}
    for i, d in ipairs(H.listsDrawn(c and c._hitZones, ZeD.T.px(130))) do t[i] = H.nameOf(d.inv) end
    return t
end
function H.shownWords()
    local t = H.shown()
    return (#t > 0) and table.concat(t, ", ") or "none"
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
    local e = { panel = panel, own = rawget(panel, "drawText"), list = {}, seen = {} }
    if ZeD.DrawTape then e.tape, ZeD.DrawTape.off = ZeD.DrawTape.off or false, true end   -- (QA's switch: every word drawn for real, none played back)
    local base = panel.drawText
    panel.drawText = function(self, s, x, y, ...)
        local t = tostring(s)
        local key = t .. "|" .. n0(x) .. "|" .. n0(y)
        if not e.seen[key] and #e.list < 3000 then
            e.seen[key] = true
            e.list[#e.list + 1] = { s = t, x = x or 0, y = y or 0, font = select(5, ...) }
        end
        return base(self, s, x, y, ...)
    end
    S.ear = e
end
function H.fontH(font) local ok, v = pcall(function() return ZeD.TM:getFontHeight(font) end); return ok and v or 0 end

-- ===================================================================== a part of the test, from a clean start
function H.tidy()
    H.deaf()
    H.padOff()
    H.backAll()
    ISTimedActionQueue.clear(p)
    if not S.started then return end
    RT.pairOpen()
    WW.closeObjectCard(pn)
    for _, w in ipairs({ RT.cw(), RT.ww() }) do H.filterShut(w); H.clear(w) end
    CW.closeColumns(RT.cw())
    WW.closeColumns(RT.ww())
    RT.charTab("loot")
    RT.worldTab("loot")
    RT.takeBack()
    H.asList(p:getInventory())
    H.stand(S.x + 0.5, S.y + 0.5)
    ZEDQA_LAYOUT_DEFAULT(nil)
    H.reread()
end
-- any: in every language, not only in English
function H.part(name, any)
    Q.step(3, function()
        H.tidy()
        S.ok, S.off, S.name = not S.dead, nil, name
        if not S.ok then return end
        if LANG ~= "EN" and not any then
            S.ok = false
            Q.skip(name, "the runs in English have it")
        else
            say("part: " .. name)
        end
    end)
    Q.step(60, function() end)
end
-- Large text, set with the windows shut, as ZeD setup's row does it
function H.large()
    step(5, function()
        local was = ZeD.currentSize
        S.sizeWas = was
        if was == "large" then return end
        H.later("the text size", function() RT.pairShut(); ZeD.applyTheme(nil, nil, was) end)
        RT.pairShut()
        ZeD.applyTheme(nil, nil, "large")
    end)
    step(40, function() RT.pairOpen() end)
    rest(1200)
    step(1, function()
        ZEDQA_LAYOUT_DEFAULT(nil)
        if need(ZeD.currentSize == "large", "the text is Large", tostring(ZeD.currentSize)) then say("Large text, scale " .. tostring(ZeD.T.scale) .. ", it was " .. tostring(S.sizeWas)) end
    end)
    step(40, function() end)
end

-- ===================================================================== set-up
Q.step(5, function()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.inst = p:isTimedActionInstantCheat()
    pcall(function() S.faceX, S.faceY = p:getForwardDirectionX(), p:getForwardDirectionY() end)
    local md = p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.x, S.y = math.floor(p:getX()), math.floor(p:getY())
    S.sizeAt = ZeD.currentSize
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
    S.filterC = (RT.cw()._mainContent._zedFilter or NIL).open and true or false
    S.filterW = (H.cnt()._zedFilter or NIL).open and true or false
    Det.setLockedMode("kbm")
    p:setTimedActionInstantCheat(true)
    S.near = ZeD.NearbyLoot.on()
    if S.near then ZeD.Settings.setNearbyLoot(false) end
    S.started = true
    say("language " .. LANG .. ", screen " .. SW .. "x" .. SH .. ", scale " .. tostring(ZeD.T.scale) .. ", text size " .. tostring(ZeD.currentSize) .. ", One list was " .. tostring(S.near) .. ", he stands on " .. S.x .. "," .. S.y)
end)

-- ===================================================================== C7: three lists, an object's card, the card closed
-- The window from its left edge to the screen's right one, in units of the design: what it has at 1280 by 800, where the full card (480)
-- leaves room for one list. On a wider screen the window is moved to the right until it has no more than that, as a player drags it.
H.ROOM = 834
H.THREE = 72 + 3 * 140 + 2 * 34   -- (the least three lists need: the two strips of buttons, three lists, two bands between them)
function H.narrow()
    step(1, function()
        local w, T = RT.ww(), ZeD.T
        local x = math.floor(SW - T.px(10) - H.ROOM * T.scale)
        if w:getX() < x - 2 then
            say("NOTE the World window is moved to the right, from " .. n0(w:getX()) .. " to " .. n0(x) .. ": there is room there for three lists, and beside the generator's card for one")
            w:setX(x)
        end
        local room = (SW - T.px(10) - w:getX()) / T.scale
        if room < H.THREE then
            S.ok = false
            Q.skip(S.name, "three lists do not fit side by side on this screen: " .. n0(room) .. " units of room, they need " .. H.THREE)
        end
    end)
    rest(300)
end
-- three crates and a generator on the four squares beside him: made once, for all three parts of C7; the things in the crates are new in
-- each part (a part's things are taken back when it ends)
function H.around()
    step(1, function()
        if not S.gen then
            local at = { H.square(1, 0), H.square(-1, 0), H.square(0, -1), H.square(0, 1) }
            for i = 1, 4 do if not need(at[i] ~= nil and at[i]:isFree(false), "a free square on each side of him", "number " .. i .. " of " .. S.x .. "," .. S.y) then return end end
            S.A, S.B, S.C = H.crateOn(at[1], "the first crate"), H.crateOn(at[2], "the second crate"), H.crateOn(at[3], "the third crate")
            S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), at[4])
            S.gen:setConnected(false)
            S.gen:setFuel(60)
            S.gen:setCondition(90)
        end
        if not need(S.A.inv ~= nil and S.B.inv ~= nil and S.C.inv ~= nil, "three crates that hold things") then return end
        S.thing = H.put(S.A.inv, "Base.Hammer", "QA in the first")
        H.put(S.B.inv, "Base.Saw", "QA in the second")
        H.put(S.C.inv, "Base.Screwdriver", "QA in the third")
        local n = { S.A.inv:getItems():size(), S.B.inv:getItems():size(), S.C.inv:getItems():size() }
        need(n[1] == 1 and n[2] == 1 and n[3] == 1, "one thing in each crate", table.concat(n, ", "))
    end)
end
function H.aroundGone()
    WW.closeObjectCard(pn)
    local g = S.gen
    S.gen = nil
    local sq = g and g:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(g); g:remove() end
    for _, k in ipairs(S.crates) do if k.o then H.crateAway(k) end end
end
-- he turns to face east or west, and the World window has read its containers since
local SIDE = { E = { 1, "east" }, W = { -1, "west" } }
function H.turn(dir)
    step(1, function()
        local ok, err = pcall(function() p:setTargetAndCurrentDirection(SIDE[dir][1], 0) end)
        need(ok, "he can be turned", tostring(err))
    end)
    waitFor(3, 600, function() return p:getDir() == IsoDirections[dir] and RT.ww()._lookDir == p:getDir() end, function(ok)
        need(ok, "he faces " .. SIDE[dir][2] .. ", and the World window has read what is around him since", "he faces " .. tostring(p:getDir()) .. ", the window's last look was " .. tostring(RT.ww()._lookDir))
    end)
    rest(700)
end
-- a button of the strip held with A on it: its list opens beside the ones there are
function H.beside(k, count)
    H.focusOn(RT.ww, "worldContainerStrip", function(e) return e.inventory == S[k].inv end, "the button of a crate")
    H.button("A", 700)
    waitFor(5, 400, function() return #H.shown() == count end, function(ok) need(ok, count .. " lists side by side", H.shownWords()) end)
end
-- he faces the first crate, and it is the one list of a World window that has the room of a small screen
function H.first()
    H.narrow()
    H.around()
    H.show(function() return S.A.inv end, "the first crate")
    H.turn("E")
end
-- on from there to the open card: three lists, the generator's card, one list beside it
function H.toCard(tag)
    H.padOn(RT.ww)
    H.beside("B", 2)
    H.beside("C", 3)
    rest(900)
    step(1, function()
        S.before = H.shown()
        local n = {}
        for _, s in ipairs(S.before) do n[s] = true end
        need(#S.before == 3 and n["the first crate"] and n["the second crate"] and n["the third crate"], "the three crates are on show side by side, each once", H.shownWords())
    end)
    H.shot(tag .. "_1_three_lists")
    step(1, function() ISWorldObjectContextMenu.onInfoGenerator(nil, S.gen, pn) end)
    waitFor(5, 400, function() local w = RT.ww(); return w._drawerObject ~= nil and w._drawerMode == "object" end, function(ok)
        need(ok, "the generator's Info opens its card in the World window", tostring(RT.ww()._drawerMode))
    end)
    rest(1500)
    step(1, function()
        S.with = H.shownWords()
        need(RT.ww()._drawerObject ~= nil and #H.shown() == 1, "the generator's card is open and leaves room for one list", S.with)
    end)
    H.shot(tag .. "_2_card_open")
end
-- B on the card (the object's, or the thing's over it); closed: its field in the window is empty
function H.closeCard(field, what)
    H.focusOn(RT.ww, "worldItemCard", nil, what)
    H.button("B")
    waitFor(1, 200, function() return RT.ww()[field] == nil end, function(ok) need(ok, "B closes " .. what, "the controller is on " .. H.where()) end)
end
-- the lists are given time to come back, as many as are wanted, and to settle
function H.settle(count)
    waitFor(5, 400, function() return #H.shown() == count end, function() end)
    rest(1500)
end

H.part("C7 a turn while an object's card is open")
H.first()
H.turn("W")
step(1, function() need(H.cnt()._inventory == S.B.inv, "with one crate on show and no card, a turn to the second crate shows the second crate", H.shownWords()) end)
H.turn("E")
step(1, function() need(H.cnt()._inventory == S.A.inv, "and a turn back shows the first one", H.shownWords()) end)
H.toCard("C7_turn")
H.turn("W")
step(1, function()
    S.turned = H.shownWords()
    need(RT.ww()._drawerObject ~= nil, "the card is still open after the turn")
end)
H.shot("C7_turn_3_turned")
H.closeCard("_drawerObject", "the generator's card")
H.settle(3)
step(1, function()
    check(table.concat(H.shown(), ", ") == table.concat(S.before, ", "), "C7 three crates side by side, a generator's card opens over two of them, he turns to face another crate, the card closes: "
        .. "the same three containers are on show, each once, in the order they had",
        "before: " .. table.concat(S.before, ", ") .. "; with the card: " .. S.with .. "; after the turn: " .. S.turned .. "; the card closed: " .. H.shownWords())
end)
H.shot("C7_turn_4_card_closed")

-- ===================================================================== C7, second way: a thing's card over the object's
H.part("C7 a thing's card over the object's card")
H.first()
H.toCard("C7_thing")
H.focusOn(RT.ww, "worldMainInv", function(e) return e.item ~= nil and e.item == S.thing end, "the hammer's row in the list beside the card")
H.button("A")
waitFor(2, 200, function() return RT.ww()._drawerItem == S.thing end, function(ok) need(ok, "A on the hammer opens its card in the World window", "the controller is on " .. H.where()) end)
rest(1000)
H.shot("C7_thing_3_things_card")
rest(5600)
step(1, function()
    S.turned = H.shownWords()
    need(RT.ww()._drawerItem == S.thing, "the hammer's card is still open after more than five seconds")
end)
H.closeCard("_drawerItem", "the hammer's card")
step(20, function() end)
H.when(function() return RT.ww()._drawerObject ~= nil end)
H.closeCard("_drawerObject", "the generator's card, up again under it")
H.always()
H.settle(3)
step(1, function()
    check(table.concat(H.shown(), ", ") == table.concat(S.before, ", "), "C7 three crates side by side, a generator's card opens over two of them, a thing's card is opened on top and stays for more than five seconds, "
        .. "then all is closed: the same three containers are on show, each once, in the order they had",
        "before: " .. table.concat(S.before, ", ") .. "; with the generator's card: " .. S.with .. "; with the hammer's: " .. S.turned .. "; all closed: " .. H.shownWords())
end)
H.shot("C7_thing_4_all_closed")

-- ===================================================================== a turn on the spot, with his turning animation (older than the pair)
-- (read in the code, on every version: a turn the window reads while he is still turning is taken as seen, and the list stays where it was)
H.part("a turn on the spot, one crate on show")
-- (before the guard below, which takes the second crate away: the first runs had it after, and he turned to an empty square)
H.first()
H.turn("W")
step(1, function() need(H.cnt()._inventory == S.B.inv, "a turn set at once shows the second crate", H.shownWords()) end)
H.turn("E")
step(1, function() need(H.cnt()._inventory == S.A.inv, "and one back the first", H.shownWords()) end)
step(1, function() S.sw = {} end)
for i = 1, 6 do
    local dir = (i % 2 == 1) and "W" or "E"
    step(1, function() p:faceDirection(IsoDirections[dir]); S.t0, S.busySeen = getTimestampMs(), false end)
    waitFor(1, 900, function()
        if p:shouldBeTurning() then S.busySeen = true end
        return getTimestampMs() - S.t0 > 2500
    end, function()
        local want = (dir == "W") and S.B.inv or S.A.inv
        S.sw[i] = { ok = H.cnt()._inventory == want, dir = p:getDir() == IsoDirections[dir], busy = S.busySeen }
    end)
end
step(1, function()
    local n, faced, busy, missed = 0, 0, 0, {}
    for _, r in ipairs(S.sw) do
        if r.ok then n = n + 1 else missed[#missed + 1] = tostring(_) end
        if r.dir then faced = faced + 1 end
        if r.busy then busy = busy + 1 end
    end
    if not need(faced == 6, "he turns to the other crate each time", faced .. " of 6") then return end
    check(n == 6, "One list off, he turns on the spot from one crate to the other: the crate he faces is on show within 2.5 seconds, each time",
        n .. " of 6 turns" .. (#missed > 0 and " (not in turn " .. table.concat(missed, ", ") .. ")" or "") .. "; his turning was seen in " .. busy .. " of them; on show at the end: " .. H.shownWords())
end)
H.shot("slow_turn")

-- ===================================================================== C7, a guard: a crate that is gone when the card closes
H.part("C7 a crate taken away while the card is open")
H.first()
H.toCard("C7_gone")
step(1, function()
    S.err = H.errN()
    if S.err == nil then say("NOTE this game has no counter of Lua errors: read its log instead") end
    H.crateAway(S.B)
    S.goneInv = S.B.inv
    H.reread()
end)
waitFor(5, 600, function() return H.index(S.goneInv) == nil end, function(ok) need(ok, "the second crate is taken away: the World window has no button for it any more") end)
rest(700)
step(1, function() need(RT.ww()._drawerObject ~= nil, "the generator's card is still open") end)
H.closeCard("_drawerObject", "the generator's card")
H.settle(2)
step(1, function()
    local want, got, gone = {}, H.shown(), 0
    for _, s in ipairs(S.before) do if s ~= "the second crate" then want[#want + 1] = s end end
    for _, s in ipairs(got) do if s == "the second crate" then gone = gone + 1 end end
    local told = "before: " .. table.concat(S.before, ", ") .. "; with the card: " .. S.with .. "; the second crate taken away and the card closed: " .. H.shownWords()
    check(gone == 0 and #got > 0, "C7 a crate that is taken away while the card is open does not come back when it closes", told)
    check(table.concat(got, ", ") == table.concat(want, ", "), "C7 the other two crates are back then, each once, in the order they had", told)
    local n = H.errN()
    if S.err ~= nil then check(n == S.err, "C7 and nothing errors meanwhile", tostring(n and (n - S.err)) .. " Lua errors since the crate was taken away") end
end)
H.shot("C7_gone_3_card_closed")

-- ===================================================================== the Livestock Trailer and the ewes behind it
local B = { list = {} }
function B.animalAt(kind, x, y, name)
    local def = AnimalDefinitions.getDef(kind)
    local a = addAnimal(getCell(), x, y, 0, kind, def:getBreeds():get(0))
    if not a then return nil end
    a:setCustomName(name)
    a:getBehavior():setBlockMovement(true)
    B.list[#B.list + 1] = a
    return a
end
function B.gone()
    for _, a in ipairs(B.list) do if a:isExistInTheWorld() then a:removeFromWorld(); a:removeFromSquare() end end
    B.list = {}
    ZeD.AnimalsAlertPoller.refreshCache(pn)
end
local V = { EWES = 6 }
function V.ms() local w = RT.ww(); return w and ZeD.MechanicsTab.getState(w) or nil end
function V.z(id) local s = V.ms(); return s and s.byId and s.byId[id] or nil end
-- the rows of Load from here, as the card drew them
function V.order()
    local o, s = {}, V.ms()
    for _, z in ipairs(s and s.zones or {}) do if string.find(tostring(z.id), "mech:load:", 1, true) == 1 then o[#o + 1] = { id = z.id, y = z.y } end end
    table.sort(o, function(a, b) return a.y < b.y end)
    for i = 1, #o do o[i] = o[i].id end
    return o
end
function V.name(id) for _, r in ipairs(V.rows or {}) do if r.id == id then return "\"" .. r.name .. "\"" end end return tostring(id) end
-- a button and the line under it wholly inside their column; when they are not, the column is scrolled toward them (true a frame later)
function V.sight(id)
    local s, z = V.ms(), V.z(id)
    if not z then return false end
    local c, foot = z.clip, z.y + z.h + ZeD.T.px(8) + ZeD.T.fontF1H
    if not c or (z.y >= c.y and foot <= c.y + c.h) then return true end
    local d = z.y < c.y and (z.y - c.y - 4) or (foot - c.y - c.h + 4)
    s.scrollY = math.max(0, (s.scrollY or 0) + d)
    return false
end
-- the free squares behind the trailer within three tiles of the place animals go in, the nearest first
function V.squares()
    local o = {}
    local far = (V.bx - V.v:getX()) ^ 2 + (V.by - V.v:getY()) ^ 2
    for x = math.floor(V.bx) - 4, math.floor(V.bx) + 4 do
        for y = math.floor(V.by) - 4, math.floor(V.by) + 4 do
            local sq = getCell():getGridSquare(x, y, 0)
            local cx, cy = x + 0.5, y + 0.5
            if sq and sq:isFree(false) and (cx - V.v:getX()) ^ 2 + (cy - V.v:getY()) ^ 2 > far and (cx - p:getX()) ^ 2 + (cy - p:getY()) ^ 2 > 2 then
                local d = V.v:getAreaDist("AnimalEntry", cx, cy, 0)
                if d <= 2.7 then o[#o + 1] = { x = x, y = y, d = d } end
            end
        end
    end
    table.sort(o, function(a, b) return a.d < b.d end)
    return o
end
-- n of those squares, from the nearest to the farthest: one that counts as a tile away, one that counts as two and the farthest are
-- always among them when there are such squares (B1 needs the first two), the others evenly between
function V.choose(free, n)
    local at, used = {}, {}
    local function take(i)
        if #at < n and not used[i] then used[i] = true; at[#at + 1] = i end
    end
    for want = 1, 2 do
        for i = 1, #free do
            if math.floor(free[i].d + 0.5) == want then take(i) break end
        end
    end
    take(#free)
    for i = 1, n do take(1 + math.floor((i - 1) * (#free - 1) / (n - 1) + 0.5)) end
    for i = 1, #free do take(i) end
    table.sort(at, function(a, b) return a < b end)
    local o = {}
    for i, k in ipairs(at) do o[i] = free[k] end
    return o
end
-- the trailer dx squares east of his place, its lid open, he beside its back, the ewes behind it, its page open in the World window.
-- (each part has its own place for it: a car on a square that one was just taken from gets no physics, says the prelude)
function V.trailer(dx)
    step(2, function()
        if not need(ZEDQA_FARM.zone ~= nil, "open ground (zedqa_farm_spot.lua found none)") then return end
        local sq = H.square(dx, 0)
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
        local free = V.squares()
        if not need(#free >= 4, "four free squares or more behind the trailer", #free .. " found") then return end
        local n = math.min(V.EWES, #free)
        for i, sp in ipairs(V.choose(free, n)) do
            local name = (i == n) and ("QA " .. i .. " the old gray ewe of the north field") or ("QA " .. i)
            local a = B.animalAt("ewe", sp.x, sp.y, name)
            if not need(a ~= nil, "a ewe there") then return end
            V.rows[i] = { a = a, name = name, id = "mech:load:a" .. tostring(a:getAnimalID()) }
        end
    end)
    step(60, function() ISVehicleMenu.onCheckAnimalInside(V.v, p) end)
    waitFor(10, 1500, function()
        local s = V.ms()
        local cur = s and s.vehicles and s.vehicles[s.idx or 1]
        if RT.ww()._activeTab ~= "vehicle" or cur == nil or cur.id ~= V.v:getId() then return false end
        for _, r in ipairs(V.rows) do if not V.z(r.id) then return false end end
        return true
    end, function(ok)
        need(ok, "every ewe is on the trailer's list to load", "tab " .. tostring(RT.ww()._activeTab) .. ", " .. #V.order() .. " rows, " .. #V.rows .. " ewes")
    end)
    rest(800)
end
-- A row of that list from the words heard while it was drawn: its name, where the animal is, the size and the button; nil and why not.
-- Its words are those whose middle lies in the two lines beside the button, and the line that begins just under it.
function V.read(z, words, T, fontH, wide)
    if not z then return nil, "its Put in is not drawn" end
    local r = { z = z, clip = z.clip, all = {}, atLeft = {} }
    local mid, half, row, left = z.y + z.h / 2, (T.fontF2H + T.fontF1H) / 2 + 2, {}, nil
    local from, to = z.clip and z.clip.x or 0, z.clip and (z.clip.x + z.clip.w) or 100000
    for _, t in ipairs(words) do
        if t.s ~= "" and t.x >= from and t.x < to then
            t.h = fontH(t.font)
            t.last = t.x + (t.font and wide(t.font, t.s) or 0)
            r.all[#r.all + 1] = t
            if math.abs(t.y + t.h / 2 - mid) <= half or (t.y > mid and t.y <= z.y + z.h + T.px(8)) then
                row[#row + 1] = t
                if not left or t.x < left then left = t.x end
            end
        end
    end
    for _, t in ipairs(row) do
        if t.x <= left + 1 then r.atLeft[#r.atLeft + 1] = t
        elseif t.x < z.x and math.abs(t.y + t.h / 2 - mid) <= half and (not r.size or t.x < r.size.x) then r.size = t end
    end
    table.sort(r.atLeft, function(a, b) return a.y < b.y end)
    r.name, r.where = r.atLeft[1], r.atLeft[2]
    if #r.atLeft < 2 or not r.size or left >= z.x then return nil, #row .. " words in the row, " .. #r.atLeft .. " at the left, " .. (r.size and "a" or "no") .. " size" end
    return r
end
function V.heard(id, e)
    return V.read(V.z(id), e.list, ZeD.T, H.fontH, function(font, s) return ZeD.TM:MeasureStringX(font, s) end)
end
local function said(t) return "\"" .. t.s .. "\" from " .. n0(t.x) .. "," .. n0(t.y) .. " to " .. n0(t.last) .. "," .. n0(t.y + t.h) end
-- what the words that say where the animal stands lie over: other words of the list, and the button
function V.over(r)
    local over, z, where = {}, r.z, r.where
    for _, t in ipairs(r.all) do
        if t ~= where and t.x < where.last and t.last > where.x and t.y < where.y + where.h - 1 and t.y + t.h - 1 > where.y then over[#over + 1] = said(t) end
    end
    if z.x < where.last and z.x + z.w > where.x and z.y < where.y + where.h and z.y + z.h > where.y then over[#over + 1] = "Put in from " .. n0(z.x) .. "," .. n0(z.y) .. " to " .. n0(z.x + z.w) .. "," .. n0(z.y + z.h) end
    return over
end
-- is the second line inside the part of the list that is seen? (a pixel is let pass)
function V.inside(r)
    local c, a, b = r.clip, r.where.y, r.where.y + r.where.h
    if not c then return false, "the row says no visible part" end
    if a < c.y - 1 then return false, n0(c.y - a) .. " px of it above the upper edge" end
    if b > c.y + c.h + 1 then return false, n0(b - c.y - c.h) .. " px of its " .. n0(r.where.h) .. " under the lower edge" end
    return true
end

-- ===================================================================== C8: the controller down the rows and up again
-- one row: the controller on its Put in (put there when the press went elsewhere, and told), the list at rest, the words read
function V.look(i, way)
    step(10, function()
        local w, id = RT.ww(), V.ids[i]
        local el = F.getFocusedElement(w)
        if el and el.id == id then return end
        V.aside[#V.aside + 1] = "the press " .. way .. " to row " .. i .. " went to " .. H.where()
        need(F.focusWhere(w, "worldTabContent", function(e) return e.id == id end) ~= nil, "the controller is put on row " .. i .. " by hand", H.where())
    end)
    step(12, function() H.listen(RT.ww()._drawerPanel) end)
    step(6, function()
        local r, why = V.heard(V.ids[i], H.deaf())
        if not need(r ~= nil, "row " .. i .. " of the list is read", why) then return end
        local ok, told = V.inside(r)
        V.seen[way] = V.seen[way] + 1
        if not ok then V.bad[way][#V.bad[way] + 1] = "row " .. i .. ", " .. V.name(V.ids[i]) .. ", \"" .. r.where.s .. "\": " .. told end
        local at = math.floor(V.ms().scrollY or 0)
        if at ~= V.at then
            V.rolled[way] = V.rolled[way] + 1
            if i > 1 and i < #V.ids and not V.pic[way] then V.due, V.pic[way] = true, true end
        end
        V.at = at
    end)
end
function V.walk(tag, size)
    -- (a lower window, as a player drags it: four rows or so in view, so that most of the six come in at the lower edge)
    step(1, function()
        local w = RT.ww()
        local was, low = w:getHeight(), math.max(w.minimumHeight or 0, ZeD.T.px(340))
        if was <= low then return end
        H.later("the window's height", function() if RT.ww() == w then w:setHeight(was) end end)
        w:setHeight(low)
    end)
    rest(500)
    H.padOn(RT.ww)
    step(1, function()
        V.ids = V.order()
        V.at, V.due, V.pic = math.floor(V.ms().scrollY or 0), false, {}   -- (due: a picture is; pic: that way has its picture)
        V.seen, V.bad, V.rolled, V.aside = { down = 0, up = 0 }, { down = {}, up = {} }, { down = 0, up = 0 }, {}
        need(#V.ids >= 2, "two animals or more to put in", #V.ids .. " rows")
    end)
    H.focusOn(RT.ww, "worldTabContent", function(e) return e.id == V.ids[1] end, "Put in of the first animal")
    V.look(1, "down")
    for i = 2, V.EWES do
        H.when(function() return V.ids[i] ~= nil end)
        P.tapDir(step, "down")
        V.look(i, "down")
        H.always()
        -- (a picture of the first row the list had to roll for, and of the last one)
        H.when(function() return V.due end)
        H.shot(tag .. "_down_rolled")
        step(1, function() V.due = false end)
        H.always()
    end
    H.shot(tag .. "_down_last")
    step(1, function()
        if not need(V.rolled.down > 0, "the list is longer than its view: it rolls as the controller goes down", V.seen.down .. " rows, scrolled to " .. n0(V.ms().scrollY) .. " of " .. n0(V.ms().maxScroll)) then return end
        for _, a in ipairs(V.aside) do say("NOTE " .. S.name .. ": " .. a) end
        check(#V.bad.down == 0 and V.seen.down >= 2, "C8 " .. size .. ", the trailer's list of animals to put in, a controller going down it: every row it comes to shows its second line, where the animal stands, whole inside the list",
            V.seen.down .. " rows, the list rolled " .. V.rolled.down .. " times" .. ((#V.bad.down > 0) and ("; not whole: " .. H.some(V.bad.down)) or ""))
        V.aside = {}
    end)
    for i = V.EWES - 1, 1, -1 do
        H.when(function() return V.ids[i + 1] ~= nil end)
        P.tapDir(step, "up")
        V.look(i, "up")
        H.always()
        H.when(function() return V.due end)
        H.shot(tag .. "_up_rolled")
        step(1, function() V.due = false end)
        H.always()
    end
    H.shot(tag .. "_up_first")
    step(1, function()
        for _, a in ipairs(V.aside) do say("NOTE " .. S.name .. ": " .. a) end
        check(#V.bad.up == 0 and V.seen.up >= 1, "C8 " .. size .. ", the same list, the controller coming back up: every row it comes to shows its second line whole inside the list",
            V.seen.up .. " rows, the list rolled " .. V.rolled.up .. " times" .. ((#V.bad.up > 0) and ("; not whole: " .. H.some(V.bad.up)) or ""))
    end)
end

H.part("C8 the animal trailer's rows under a controller", true)
step(1, function() H.aroundGone() end)
step(20, function() end)
V.trailer(5)
V.walk("C8", "in the text size found")

-- ===================================================================== B1 in Large text, and C8 once more in it
H.part("B1 and C8 in Large text", true)
H.large()
V.trailer(-5)
for _, want in ipairs({ 1, 2 }) do
    step(1, function()
        -- (the first ewe the game counts so many tiles away; for two tiles the farthest one, with the long name, when it is that)
        V.one = nil
        local told = {}
        for i = 1, #V.rows do
            local r = V.rows[(want == 2) and (#V.rows + 1 - i) or i]
            r.d = V.v:getAreaDist("AnimalEntry", r.a)
            told[#told + 1] = r2(r.d)
            if not V.one and math.floor(r.d + 0.5) == want then V.one = r end
        end
        need(V.one ~= nil, "a ewe that the game counts " .. want .. ((want == 1) and " tile" or " tiles") .. " from the trailer's back", table.concat(told, ", "))
    end)
    waitFor(5, 600, function() return V.sight(V.one.id) end, function(ok) need(ok, "her row is in view") end)
    step(40, function() if need(V.sight(V.one.id), "her row stands still in view") then H.listen(RT.ww()._drawerPanel) end end)
    step(8, function()
        local r, why = V.heard(V.one.id, H.deaf())
        if not need(r ~= nil, "her row has a name, where she is, a size and Put in", why) then return end
        local z, name, where, size = r.z, r.name, r.where, r.size
        local who = "B1 in Large text, a ewe " .. want .. ((want == 1) and " tile" or " tiles") .. " from the trailer: "
        check(name.last <= size.x and size.last <= z.x, who .. "her name ends before the size, and the size before Put in", said(name) .. "; the size " .. said(size) .. "; Put in begins at " .. n0(z.x))
        local over = V.over(r)
        check(#over == 0 and where.last <= z.x + z.w + 1, who .. "where she stands runs over nothing, neither the size nor Put in nor the next row, and ends inside the row",
            said(where) .. ((#over > 0) and ("; it lies over " .. table.concat(over, " and ")) or "") .. "; the row ends at " .. n0(z.x + z.w))
        check(string.sub(where.s, -3) ~= "...", who .. "where she stands is written whole, not cut short", "\"" .. where.s .. "\"")
    end)
    H.shot("B1_large_" .. want)
end
V.walk("C8_large", "in Large text")

-- ===================================================================== put back
Q.mark()
Q.step(5, function() S.ok, S.off = false, nil; H.tidy() end)
Q.step(30, function()
    H.aroundGone()
    local md = p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.near then ZeD.Settings.setNearbyLoot(true) end
    if S.inst ~= nil then p:setTimedActionInstantCheat(S.inst) end
    if S.faceX and (S.faceX ~= 0 or S.faceY ~= 0) then pcall(function() p:setTargetAndCurrentDirection(S.faceX, S.faceY) end) end
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
end)
Q.step(40, function()
    H.reread()
    for _, f in ipairs({ { S.filterC, RT.cw() }, { S.filterW, RT.ww() } }) do
        local bar = f[1] and f[2] and f[2]._mainContent and f[2]._mainContent._zedFilter
        if bar and not bar.open then ZeD.InvFilter.act(bar, "filter", f[2]) end
    end
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_more") end
    ZEDQA_HOME("fx_more")
end)
Q.step(40, function()
    local left = 0
    for _, k in ipairs(S.crates) do if k.o then left = left + 1 end end
    check(JoypadState.players[1] == nil and #(RT.ww() and RT.ww()._mcSelected or {}) == 0 and left == 0 and S.gen == nil and #B.list == 0 and V.v == nil and #S.undo == 0 and ZeD.currentSize == S.sizeAt,
        "put back: no controller, one list, the text size it had, no crate, generator, ewe or trailer left", "controller " .. tostring(JoypadState.players[1] ~= nil) .. ", " .. left .. " crates, " .. #B.list .. " ewes, trailer "
            .. tostring(V.v ~= nil) .. ", generator " .. tostring(S.gen ~= nil) .. ", text size " .. tostring(ZeD.currentSize))
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
