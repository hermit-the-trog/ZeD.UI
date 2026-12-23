-- ZeDUI/tools/qa/fx_lists.lua  (Dec 22 2026, QA; tag fx_lists): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- The inventory lists' fixes of today, pressed the way a player presses them, on both windows:
--   the bag beside the main inventory (c09-B1, c09-B3, c09-B4, c09-S3), one column left (beside c09-B1), a dragged bar
--   (c24-B1, c24-B2), the stops that wait for the controller (c24-S1), a bag dragged on the strip (c24-B3), two crates on
--   one square (c09-B2), the window halves under another window (N8), the Equip list under its heading and the doll (c06-S1),
--   Y on the game's prompts (c24-B5), New marks read a slice at a time (1.2), a window kept through six openings (c43-B1).
--   Findings of the read of the fixes, lists-1 to lists-8: mended since (what 1.1.8 still has is in ZeDUI/qa/CHECK_release_1_1_8_20261222.md).
-- It holds two school bags, puts test things in them, in the main inventory and in two crates beside the character.
-- It puts back: the hands, every thing and both crates, the columns, sorts, folds and open stacks, the grid choices, the
-- strip's order, the New marks' record, the input mode, the halves' pins, the Equip tab's view, the UI scale, the windows'
-- places and tabs. A part whose set-up fails says so in one failing check that names its ids, and the next part goes on.
if not RT then error("fx_lists: rt_kit.lua first") end
local Q = RT.make("fx_lists")
Q.maxMs = 240000             -- (past four minutes it stops pressing and goes to the put-back; the runner's line: timeout=300)
Q.maySkip = { "New marks",   -- a feature of 1.2 (ZeD.ItemMarks): the stable line does not have it
              "N8" }         -- a controller bound to the player: the halves never roll by the pointer then
local S = { p = RT.p, pn = RT.pn, made = {}, grid = {}, crates = {}, calls = {}, ok = false, dead = false, part = "set-up" }
local H, NIL = {}, {}
local F, D, IR = ZeD.Input.Focus, ZeD.Input.Detector, ZeD.InventoryRenderer
local function no() return false end
local function yes() return true end

-- (1.2) a panel at rest plays its last draw back until something is pressed. The presses here are stood in, so nothing would
-- tell it: every step wakes the panels, as a real press does, and what is read after it was drawn after it
function H.wake()
    local DT = ZeD.DrawTape
    if DT and DT.wake and DT.drop then DT.wake(1000); DT.drop() end
end

-- ===================================================================== steps: a part whose set-up failed is passed over
local function step(n, fn) Q.step(n, function() if not S.dead then H.wake(); fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() if S.dead then return true end; return cond() end, function(ok) if not S.dead then H.wake(); fn(ok) end end)
end
local function part(n, name, fn) step(n, function() S.part, S.ok = name, true; fn() end) end
local function on(n, fn) step(n, function() if S.ok then fn() end end) end
local function onWait(n, max, cond, fn)
    waitFor(n, max, function() if not S.ok then return true end; return cond() end, function(ok) if S.ok then fn(ok) end end)
end
-- the set-up of a part: a failing check when it is not there, and the part's other steps do nothing
function H.need(ok, what, detail)
    if ok then return true end
    S.ok = false
    Q.check(false, S.part .. " set-up: " .. what, detail)
    return false
end

-- ===================================================================== the pointer and the keys, stood in for a call
function H.withGlobals(over, fn)
    local was = {}
    for k, v in pairs(over) do was[k] = _G[k]; _G[k] = v end
    local ok, err = pcall(fn)
    for k in pairs(over) do _G[k] = was[k] end
    if not ok then error(tostring(err)) end
end
function H.at(c, x, y, fn, ctrl, shift)
    local ax, ay = c:getAbsoluteX() + x, c:getAbsoluteY() + y
    H.withGlobals({ getMouseX = function() return ax end, getMouseY = function() return ay end,
        isCtrlKeyDown = ctrl and yes or no, isShiftKeyDown = shift and yes or no }, fn)
end
-- the pointer stood at a place of the screen over several frames; H.pointer() lets it go
function H.pointer(x, y)
    if x == nil then
        if S.ptr then getMouseX, getMouseY = S.ptr[1], S.ptr[2]; S.ptr = nil end
        return
    end
    if not S.ptr then S.ptr = { getMouseX, getMouseY } end
    S.px, S.py = x, y
    getMouseX, getMouseY = function() return S.px end, function() return S.py end
end
-- asked once a frame: the controller's marks go out when the pointer moves; true when none shows
function H.marksOff()
    if not F.cuesVisible(S.pn) then return true end
    S.wob = (S.wob or 0) + 1
    H.pointer((S.wob % 2 == 0) and 5 or 205, 5)
    return false
end

-- ===================================================================== things
function H.list(inv)
    local out, it = {}, inv:getItems()
    for i = 0, it:size() - 1 do out[#out + 1] = it:get(i) end
    return out
end
function H.size(inv) return inv:getItems():size() end
function H.n(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
function H.name(it) return it and tostring(it:getName()) or "nothing" end
function H.names(list) local t = {}; for _, it in ipairs(list or {}) do t[#t + 1] = H.name(it) end; return table.concat(t, ", ") end
-- how many of list lie in inv
function H.inN(list, inv) local n = 0; for _, it in ipairs(list or {}) do if it:getContainer() == inv then n = n + 1 end end; return n end
-- how many of list are keys of set
function H.inSet(list, set) local n = 0; for _, it in ipairs(list or {}) do if set and set[it] then n = n + 1 end end; return n end
function H.make(inv, ft, n)
    local out = {}
    for _ = 1, n do
        local it = inv:AddItem(ft)
        if it then
            it:getModData().ZeDQA_spawned = true
            out[#out + 1], S.made[#S.made + 1] = it, it
        end
    end
    return out
end
function H.take(it)
    local wo = it:getWorldItem()
    local sq = wo and wo:getSquare()
    if sq then
        sq:transmitRemoveItemFromSquare(wo)
        wo:removeFromWorld()
        wo:removeFromSquare()
    end
    local c = it:getContainer()
    if c then c:Remove(it) end
end
-- the things put into inv by hand (a move undone)
function H.place(list, inv)
    for _, it in ipairs(list or {}) do
        if it:getContainer() ~= inv then H.take(it); inv:AddItem(it) end
    end
end
function H.queueEmpty()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return not q or not q.queue or #q.queue == 0
end

-- ===================================================================== the lists: rows, headings, bars, picks
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.wc() local w = RT.ww(); return w and w._mainContent end
function H.cs(c, col) return col and c and c._colStates and c._colStates[col] or nil end
-- the rows' places and the bar of a column, or of the one list (one column left is drawn by the one list)
function H.ymap(c, col)
    local cs = H.cs(c, col)
    if cs and #c._colStates > 1 then return cs.itemRenderYMap end
    return c and c._itemRenderYMap
end
function H.yOf(c, key, col) local m = H.ymap(c, col); return m and m[key] or nil end
function H.bar(c, col) local cs = H.cs(c, col); return cs and cs.scroll or (c and c._scroll) end
function H.zone(c, id, cs)
    for _, z in ipairs(c and c._hitZones or {}) do
        if z.id == id and (cs == nil or (z.x >= cs.renderX - 1 and z.x < cs.renderX + cs.renderW)) then return z end
    end
    return nil
end
function H.zoneStarts(c, pre, cs)
    for _, z in ipairs(c and c._hitZones or {}) do
        if type(z.id) == "string" and string.sub(z.id, 1, #pre) == pre
            and (cs == nil or (z.x >= cs.renderX - 1 and z.x < cs.renderX + cs.renderW)) then return z end
    end
    return nil
end
-- a place on the row's own part (right of a closed stack's arrow), only where a press would land on it
function H.rowSpot(c, item, col)
    local z = H.zone(c, item, H.cs(c, col))
    if not z then return nil, nil, "its row is not on screen" end
    local x, y = z.x + math.floor(z.w * 0.6), z.y + math.floor(z.h / 2)
    local hit = c:hitZoneAt(x, y)
    if not (hit and hit.id == item) then return nil, nil, "another zone lies there: " .. tostring(hit and hit.id) end
    return x, y, "on screen"
end
-- scrolls the list so the row stands a third of the way down; false when the row has no place at all
function H.reveal(c, key, col)
    local s, y = H.bar(c, col), H.yOf(c, key, col)
    if not (s and y) then return false end
    local r = s.barSizeRatio
    if not (s.visible and r and r > 0 and r < 1) then return true end
    local range = s.height / r - s.height
    if range <= 0 then return true end
    local logical = y - s.y + math.floor((s.scrollPos or 0) * range)
    s:setScrollPos(math.max(0, math.min(1, (logical - math.floor(s.height / 3)) / range)))
    return true
end
-- a click on a list, never the second one of a pair
function H.press(c, x, y, ctrl, shift)
    c._zedLastClick, c._emptyPress = nil, nil
    H.at(c, x, y, function() c:onMouseDown(x, y); c:onMouseUp(x, y) end, ctrl, shift)
end
function H.pressZone(c, z, ctrl) H.press(c, z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2), ctrl) end
-- the row brought into view, then clicked: two steps. getC: the list, get: the row's thing (asked when its turn comes)
function H.pressRow(what, getC, get, col, ctrl, shift)
    on(1, function() local c, it = getC(), get(); H.need(c and it and H.reveal(c, it, col), what .. ": the row has a place", H.name(it)) end)
    on(3, function()
        local c, it = getC(), get()
        local x, y, why = H.rowSpot(c, it, col)
        if H.need(x ~= nil, what .. ": the row can be clicked", H.name(it) .. ": " .. tostring(why)) then H.press(c, x, y, ctrl, shift) end
    end)
end
-- the row a closed stack of this kind is drawn as, and how many it holds
function H.rep(c, ft, col)
    local cs = H.cs(c, col)
    local stacks = cs and #c._colStates > 1 and cs.stacks or c._stacks
    for it, s in pairs(stacks or {}) do
        if s.key == ft and s.count and s.count > 1 and s.rep == it then return it, s.count end
    end
    return nil, 0
end
function H.wheel(c, del, col)
    local cs, s = H.cs(c, col), H.bar(c, col)
    local x = cs and math.floor(cs.renderX + cs.renderW / 2) or math.floor(c:getWidth() / 2)
    H.at(c, x, s.y + math.floor(s.height / 2), function() c:onMouseWheel(del) end)
    return s
end
-- the thumb taken, moved half the free way down, then let go: on the list, or outside it. What the bar did, in numbers
function H.dragBar(c, s, outside)
    local thumb = s:getThumbHeight()
    local d = math.floor((s:getTrackHeight() - thumb) / 2)
    local x, y = s.x + math.floor(s.width / 2), s.y + s:getThumbY() + math.floor(thumb / 2)
    local ax, ay = c:getAbsoluteX() + x, c:getAbsoluteY() + y
    local my, r = ay, { d = d, from = s.scrollPos }
    c._zedLastClick, c._emptyPress = nil, nil
    H.withGlobals({ getMouseX = function() return ax end, getMouseY = function() return my end, isCtrlKeyDown = no, isShiftKeyDown = no }, function()
        c:onMouseDown(x, y)
        r.held = s.dragging == true
        my = ay + d
        c:onMouseMove(0, d)
        r.pos = s.scrollPos
        if outside then c:onMouseUpOutside(x + c:getWidth(), y + d) else c:onMouseUp(x, y + d) end
        r.let = s.dragging ~= true and c._activeScroll == nil
        my = ay
        c:onMouseMove(0, -d)   -- (the pointer goes on after the release, no button down)
        r.after = s.scrollPos
    end)
    s:handleMouseUp()
    c._activeScroll = nil
    return r
end
function H.barWords(r)
    return string.format("held %s, at %.2f after the move from %.2f, let go %s, at %.2f after the pointer went back", tostring(r.held),
        r.pos or -1, r.from or -1, tostring(r.let), r.after or -1)
end
-- every pick of a window let go
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    local last = nil
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil; last = cs end
    c._selectedItems, c._lastClickedItem = last and last.selectedItems or {}, nil
    c._padMarks, c._deferredSelect = nil, nil
    w._updateDrawer(c)
end
-- a sort put on a list or a column by hand, on the panel's own copy too
function H.sortBy(c, key, col)
    local cs = H.cs(c, col)
    if cs then cs.sortCol, cs.sortAsc = key, true end
    if cs == nil or col == #c._colStates or #c._colStates == 1 then c._sortCol, c._sortAsc = key, true end
end

-- ===================================================================== the container buttons and the columns
function H.tapZone(strip, z, ctrl, up)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    H.at(strip, x, y, function() strip:onMouseDown(x, y); if up then strip:onMouseUp(x, y) end end, ctrl)
end
function H.index(w, inv)
    for i, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return i end end
    return nil
end
function H.charStrip(inv, ctrl)
    local cw = RT.cw()
    local i = H.index(cw, inv)
    local z = i and H.zone(cw._containerStrip, i == 1 and "main_toggle" or ("cnt:" .. i))
    if not z then return false end
    H.tapZone(cw._containerStrip, z, ctrl, true)
    return true
end
function H.worldStrip(inv, ctrl)
    local ww = RT.ww()
    local i = H.index(ww, inv)
    local z = i and H.zone(ww._containerStrip, i)
    if not z then return false end
    H.tapZone(ww._containerStrip, z, ctrl, false)   -- (this strip acts on the press)
    return true
end
-- the bag left, the main inventory right, both drawn: the columns and the list; nil when they are not that
function H.two()
    local c = H.cc()
    local cs = c and c._colStates
    if cs and #cs == 2 and cs[1].inventory == S.bagInv and cs[2].inventory == S.mainInv
        and cs[1].itemRenderYMap and cs[2].itemRenderYMap then return cs, c end
    return nil
end
function H.colWords(c)
    local t = {}
    for _, cs in ipairs(c and c._colStates or {}) do
        t[#t + 1] = (cs.inventory == S.mainInv and "main") or (cs.inventory == S.bagInv and "bag") or "other"
    end
    return #t .. " columns: " .. table.concat(t, ", ")
end
-- opens them from wherever the list is: main alone by a click, then a Ctrl-click on the bag
function H.openTwo()
    on(2, function() H.need(H.charStrip(S.mainInv), "a click on the main inventory's button") end)
    on(6, function() H.need(H.charStrip(S.bagInv, true), "a Ctrl-click on the bag's button") end)
    onWait(20, 400, function() return H.two() ~= nil end, function(ok)
        H.need(ok, "the bag and the main inventory side by side", H.colWords(H.cc()))
    end)
end
-- while the columns draw: S.padAs in place of the controller bound to the player (nil: none is)
function H.wrapCols()
    if S.multiWas then return end
    local was = IR.renderMultiColumnContent
    S.multiWas = was
    IR.renderMultiColumnContent = function(self)
        local ps = JoypadState and JoypadState.players
        if not ps then return was(self) end
        local had = ps[S.pn + 1]
        ps[S.pn + 1] = S.padAs
        local ok, err = pcall(was, self)
        ps[S.pn + 1] = had
        if not ok then error(tostring(err)) end
    end
end
-- a button of the row under a list ("take", "xfer", ...), pressed as a click does
function H.ccPress(c, id)
    for i, h in ipairs(c and c._cc and c._cc.hits or {}) do
        if h.spec and h.spec.id == id then
            if not h.spec.enabled then return false, tostring(h.spec.label) .. " is off" end
            local z = H.zone(c, "cc:" .. i)
            if z and z.w > 0 then H.pressZone(c, z) else ZeD.ContainerControls.press(c, i) end
            return true, tostring(h.spec.label)
        end
    end
    return false, "no button " .. id
end

-- ===================================================================== frame costs: how often a zone's stops are made
function H.count(start)
    if start then
        S.calls = {}
        if S.setWas then return end
        local was = F.setRingZoneElements
        S.setWas = was
        F.setRingZoneElements = function(w, name, ...)
            S.calls[name] = (S.calls[name] or 0) + 1
            return was(w, name, ...)
        end
    elseif S.setWas then
        F.setRingZoneElements = S.setWas
        S.setWas = nil
    end
end
-- the wheel turned on 30 frames running over a list, ten down, ten up, ten down, with the mouse in use
function H.scrollCount(what, getW, col, zone)
    local function c() return getW()._mainContent end
    on(4, function() H.bar(c(), col):setScrollPos(0); ZEDQA_FRESH_STOPS = nil end)
    onWait(2, 120, H.marksOff, function(ok) H.pointer(); H.need(ok, "the controller's marks are off") end)
    on(20, function()
        local s = H.bar(c(), col)
        if not H.need(s.visible and (F.stopsMayWait == nil or F.stopsMayWait(getW())), "a list long enough to scroll, the mouse in use",
            "bar " .. tostring(s.visible) .. ", mode " .. tostring(D.getMode(S.pn))) then return end
        S.moved, S.lastPos = 0, s.scrollPos
        H.count(true)
    end)
    for f = 1, 30 do
        on(1, function()
            local s = H.wheel(c(), (f <= 10 or f > 20) and 1 or -1, col)
            if s.scrollPos ~= S.lastPos then S.moved = S.moved + 1 end
            S.lastPos = s.scrollPos
        end)
    end
    step(2, function()
        H.count(false)
        ZEDQA_FRESH_STOPS = S.freshWas
        if not S.ok or not H.need(S.moved >= 25, "the wheel moves the list", S.moved .. " of 30 frames") then return end
        local n = S.calls[zone] or 0
        Q.check(n <= 2, what, "stops made " .. n .. " times over " .. S.moved .. " frames the list moved on")
    end)
end

-- the mouse's wheel on a list of the Character window, then the controller's first press: every row's stop is where its
-- row is drawn (to_see_in_game asks it of the list and of a column)
function H.firstPress(what, col, zone, stale, least)
    on(3, function() H.bar(H.cc(), col):setScrollPos(0); ZEDQA_FRESH_STOPS = nil end)
    onWait(2, 120, H.marksOff, function(ok) H.pointer(); H.need(ok, "the controller's marks are off") end)
    for _ = 1, 4 do on(1, function() H.wheel(H.cc(), 1, col) end) end
    on(3, function()
        local cw, c = RT.cw(), H.cc()
        if not H.need(cw[stale] == true, "the stops wait for the controller", stale .. " " .. tostring(cw[stale]) .. ", mode " .. tostring(D.getMode(S.pn))) then return end
        D.setLockedMode("gamepad")
        F.claimFocus(cw)
        RT.padDir("down", cw)
        local n, off, map = 0, 0, H.ymap(c, col) or {}
        for _, z in ipairs(cw._focusRing or {}) do
            if z.zone == zone then
                for _, e in ipairs(z.elements or {}) do
                    local key = e.item or e.yKey
                    if key then
                        n = n + 1
                        if e.y ~= map[key] then off = off + 1 end
                    end
                end
            end
        end
        Q.check(n >= least and off == 0, what, n .. " stops, " .. off .. " of them at another place than their row")
    end)
    step(2, function() ZEDQA_FRESH_STOPS = S.freshWas; H.padOff() end)
end

-- ===================================================================== the crates, the grid choices, the controller
function H.crateOn(sq)
    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    local k = { o = o, inv = o:getContainer() }
    if k.inv then k.inv:setExplored(true) end
    S.crates[#S.crates + 1] = k
    return k
end
function H.crateAway(k)
    if not (k and k.o) then return end
    local sq = k.o:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(k.o); sq:RemoveTileObject(k.o) end
    k.o = nil
end
function H.asList(inv)
    local md = S.p:getModData()
    local st = md.ZeD_GridViews or {}
    md.ZeD_GridViews = st
    local key = IR.containerKey(inv, S.p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (st[key] == nil) and NIL or st[key] end
    IR.setGridKey(key, false, S.p)
end
-- the first n kinds of list that the main inventory does not hold, so each has a row of its own
function H.kinds(list, n)
    local have, out = {}, {}
    for _, it in ipairs(H.list(S.mainInv)) do have[it:getFullType()] = true end
    for _, ft in ipairs(list) do if #out < n and not have[ft] then out[#out + 1] = ft end end
    return out
end
function H.byName(a, b) return string.lower(a:getName()) < string.lower(b:getName()) end
function H.padOff()
    for _, b in ipairs({ "A", "B", "X" }) do RT.pad(b, nil) end
    F.releaseFocus(S.pn)
    D.setLockedMode("kbm")
end

-- ===================================================================== set-up
Q.step(5, function()
    S.pairWas = RT.isOpen()
    if ZEDQA_HOME then ZEDQA_HOME("fx_lists") end
    RT.pairOpen()
    S.freshWas = ZEDQA_FRESH_STOPS
    S.instWas = S.p:isTimedActionInstantCheat()
    S.p:setTimedActionInstantCheat(true)
    S.hands = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    local md = S.p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    D.setLockedMode("kbm")
    S.started = true
end)
Q.waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and RT.isOpen() and cw._mainContent ~= nil and ww._mainContent ~= nil and cw._containerStrip ~= nil
        and ww._containerStrip ~= nil and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0 and S.p:getCurrentSquare() ~= nil
end, function(ok)
    if not (ok and S.started) then
        S.dead = true
        Q.check(false, "set-up: both windows are open and the character stands on the map", "open " .. tostring(RT.isOpen()))
        return
    end
    local cw, ww = RT.cw(), RT.ww()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    S.accC, S.accW, S.tabC, S.tabW = cw._accentKey, ww._accentKey, cw._activeTab, ww._activeTab
    ZeD_CharacterWindow.closeColumns(cw)
    ZeD_WorldWindow.closeColumns(ww)
    S.worldWas = ww._mainContent._inventory
    RT.charTab("loot")
    if not RT.worldTab("loot") then ZeD_WorldWindow.openTab(S.pn, "loot") end
end)
step(20, function()
    local cw, cc, wc = RT.cw(), H.cc(), H.wc()
    S.mainInv = S.p:getInventory()
    S.mainOwn = H.list(S.mainInv)
    S.lists = { { c = cc, sort = cc._sortCol, asc = cc._sortAsc, open = cc._expandedStacks, shut = cc._collapsedGroups },
                { c = wc, sort = wc._sortCol, asc = wc._sortAsc, open = wc._expandedStacks, shut = wc._collapsedGroups } }
    S.modeWas = cw._containerSortMode or "dist"
    local had = S.p:getModData().ZeDHad   -- (the New marks' record of what he has carried, 1.2)
    if type(had) == "table" then
        S.hadWas = {}
        for k, v in pairs(had) do S.hadWas[k] = v end
    end
    -- two school bags in the hands: the one the lists show, and one with nothing in it for the strip's order
    S.bag, S.bag2 = H.make(S.mainInv, "Base.Bag_Schoolbag", 1)[1], H.make(S.mainInv, "Base.Bag_Schoolbag", 1)[1]
    if not (S.bag and S.bag2) then S.dead = true; Q.check(false, "set-up: two school bags were made"); return end
    S.bagInv, S.bag2Inv = S.bag:getInventory(), S.bag2:getInventory()
    S.p:setPrimaryHandItem(S.bag2)
    S.p:setSecondaryHandItem(S.bag)
    S.bagOnes = {}
    for _, ft in ipairs({ "Base.Eraser", "Base.Fork", "Base.Ladle", "Base.Needle", "Base.Paperclip", "Base.Pen", "Base.Pencil" }) do
        S.bagOnes[#S.bagOnes + 1] = H.make(S.bagInv, ft, 1)[1]
    end
    table.sort(S.bagOnes, H.byName)
    S.six, S.nails = H.make(S.bagInv, "Base.Button", 6), H.make(S.bagInv, "Base.Nails", 90)
    -- the main inventory: four single things, a stack of twelve and one of ninety, of kinds he does not hold
    local ones = H.kinds({ "Base.Twigs", "Base.Rope", "Base.Kettle", "Base.Spatula", "Base.RollingPin", "Base.SmallSheetMetal", "Base.Pan", "Base.Saucepan" }, 4)
    S.t12, S.t90 = H.kinds({ "Base.Screws", "Base.Bullets9mm", "Base.ButterKnife" }, 1)[1], H.kinds({ "Base.ShotgunShells", "Base.Bullets38", "Base.Spoon" }, 1)[1]
    if not (#ones == 4 and S.t12 and S.t90) then
        S.dead = true
        Q.check(false, "set-up: kinds of things the character does not hold", #ones .. " of 4 singles, " .. tostring(S.t12) .. ", " .. tostring(S.t90))
        return
    end
    S.ones = {}
    for _, ft in ipairs(ones) do S.ones[#S.ones + 1] = H.make(S.mainInv, ft, 1)[1] end
    table.sort(S.ones, H.byName)
    S.three = { S.ones[1], S.ones[2], S.ones[3] }
    S.twelve, S.ninety = H.make(S.mainInv, S.t12, 12), H.make(S.mainInv, S.t90, 90)
    if not (#S.bagOnes == 7 and #S.six == 6 and #S.nails == 90 and #S.ones == 4 and #S.twelve == 12 and #S.ninety == 90) then
        S.dead = true
        Q.check(false, "set-up: the test things were made", #S.made .. " made, 211 wanted")
        return
    end
    H.asList(S.mainInv)
    H.asList(S.bagInv)
    H.sortBy(cc, "name")
    H.sortBy(wc, "name")
    cc._expandedStacks, cc._collapsedGroups, wc._expandedStacks, wc._collapsedGroups = {}, {}, {}, {}
    cw._containerSortMode, cw._containerOrder = "dist", nil
    cw._containerTimer = 30   -- (the bags are read on the next frame)
    H.wrapCols()
end)
waitFor(10, 400, function() return H.index(RT.cw(), S.bagInv) ~= nil and H.index(RT.cw(), S.bag2Inv) ~= nil end, function(ok)
    if ok then return end
    S.dead = true
    Q.check(false, "set-up: both school bags have a button on the strip", #(RT.cw()._containers or {}) .. " buttons")
end)

-- ===================================================================== 1. the bag beside the main inventory
-- the two columns, asked at the start of a step; a part ends when they are gone
function H.cols()
    local cs, c = H.two()
    if cs then return cs, c end
    H.need(false, "the two columns are still open", H.colWords(H.cc()))
    return nil, H.cc()
end
-- three things picked in the main inventory with Ctrl, then one in the bag
function H.threeThenOne()
    on(2, function() H.clear(RT.cw()) end)
    for i = 1, 3 do H.pressRow("pick " .. i .. " in the main inventory", H.cc, function() return S.three[i] end, 2, true) end
    on(3, function()
        local cs = H.cols()
        if cs then H.need(H.inSet(S.three, cs[2].selectedItems) == 3, "three things picked in the main inventory", H.n(cs[2].selectedItems) .. " picked") end
    end)
    H.pressRow("a pick in the bag", H.cc, function() return S.bagOnes[1] end, 1, true)
end
function H.pickWords(cs)
    return "main inventory: " .. H.inSet(S.three, cs[2].selectedItems) .. " of its 3, " .. H.n(cs[2].selectedItems) .. " in all; bag: "
        .. H.n(cs[1].selectedItems) .. "; one table for both: " .. tostring(cs[1].selectedItems == cs[2].selectedItems)
end
part(2, "c09-B1 c09-B3 c09-B4 lists-1 lists-5 two columns", function() S.padAs = nil end)
H.openTwo()
on(8, function()
    local cs, cc = H.cols()
    if not cs then return end
    local z = H.zone(cc, "hdr:name", cs[2])
    S.y1, S.y2 = H.yOf(cc, S.ones[1], 2), H.yOf(cc, S.ones[2], 2)
    if H.need(z ~= nil and cs[2].sortCol == "name" and cs[2].sortAsc == true and S.y1 and S.y2 and S.y1 < S.y2, "the right column runs by name, A to Z",
        "heading " .. tostring(z ~= nil) .. ", sort " .. tostring(cs[2].sortCol) .. " " .. tostring(cs[2].sortAsc)) then H.pressZone(cc, z) end
end)
on(8, function()
    local cs, cc = H.cols()
    if not cs then return end
    local y1, y2 = H.yOf(cc, S.ones[1], 2), H.yOf(cc, S.ones[2], 2)
    -- before: the next frame wrote the panel's own sort over the column's, so the order sprang back
    Q.check(cs[2].sortAsc == false and y1 ~= nil and y2 ~= nil and y1 > y2, "c09-B1 the right column's Name heading turns its rows round and they stay so",
        H.name(S.ones[1]) .. " from " .. tostring(S.y1) .. " to " .. tostring(y1) .. ", " .. H.name(S.ones[2]) .. " from " .. tostring(S.y2) .. " to " .. tostring(y2))
    H.sortBy(cc, "name", 2)
end)
H.threeThenOne()
on(4, function()
    local cs = H.cols()
    if not cs then return end
    -- before: the next frame gave the right column the bag's picks, so its own three went out
    Q.check(H.inSet(S.three, cs[2].selectedItems) == 3 and H.n(cs[2].selectedItems) == 3 and H.n(cs[1].selectedItems) == 1 and cs[1].selectedItems[S.bagOnes[1]] == true,
        "c09-B3 a click in the bag's column leaves the main inventory's three picks alone", H.pickWords(cs))
end)
on(3, function()
    local cs, cc = H.cols()
    local z = cs and H.zoneStarts(cc, "xfer:")
    if cs and H.need(z ~= nil and z.id == "xfer:2", "the arrow to the main inventory", tostring(z and z.id)) then H.pressZone(cc, z) end
end)
onWait(5, 600, function() return H.queueEmpty() and S.bagOnes[1]:getContainer() == S.mainInv end, function(ok)
    local cs = H.cols()
    if cs then
        -- before: the main inventory took the sent row's picks for its own, so the sent thing came over picked and its three were gone
        Q.check(ok and H.inSet(S.three, cs[2].selectedItems) == 3 and not cs[2].selectedItems[S.bagOnes[1]] and H.n(cs[1].selectedItems) == 0,
            "c09-B3 the arrow sends the bag's pick over; the three stay picked, the sent thing is not", "arrived " .. tostring(ok) .. "; " .. H.pickWords(cs))
    end
end)
on(2, function() H.place({ S.bagOnes[1] }, S.bagInv) end)
H.pressRow("the bag's closed stack of six", H.cc, function() return (H.rep(H.cc(), "Base.Button", 1)) end, 1, true)
Q.waitMs(350)   -- (the picked line looks ten times a second)
on(2, function()
    local cs, cc = H.cols()
    local zp = cc and cc._zedPicked
    -- before: the closed stack counted as one thing, and the three beside it were gone: 1
    if cs then
        Q.check(zp ~= nil and zp.n == 9, "c09-B4 the picked line counts a closed stack of six in the left column as six, with the three beside it",
            "counted " .. tostring(zp and zp.n) .. " of 9; the line: " .. tostring(RT.cw()._statusLine))
    end
end)
on(2, function() H.clear(RT.cw()) end)
H.pressRow("the main inventory's closed stack of twelve", H.cc, function() return (H.rep(H.cc(), S.t12, 2)) end, 2, true)
on(3, function()
    local cs, cc = H.cols()
    local z = cs and H.zoneStarts(cc, "xfer:")
    if cs and H.need(z ~= nil and z.id == "xfer:1", "the arrow to the bag", tostring(z and z.id)) then H.pressZone(cc, z) end
end)
onWait(10, 900, function() return H.queueEmpty() and H.inN(S.twelve, S.bagInv) > 0 end, function()
    local n = H.inN(S.twelve, S.bagInv)
    -- now: the arrow hands over the picked row's first thing alone, 1 of 12 (not mended when this was written)
    Q.check(n == 12, "lists-5 the arrow between two columns sends the whole of a picked closed stack", n .. " of 12 in the bag")
end)
step(2, function() if S.twelve then H.place(S.twelve, S.mainInv) end end)
-- the same picks with a controller bound to the player and the mouse in use
on(4, function() S.padAs = {} end)
onWait(2, 120, H.marksOff, function(ok) H.pointer(); H.need(ok, "the controller's marks are off") end)
H.threeThenOne()
on(4, function()
    local cs = H.cols()
    -- now: with a controller bound the right column is handed the clicked one's picks, as before c09-B3 (not mended when this was written)
    if cs then Q.check(H.inSet(S.three, cs[2].selectedItems) == 3, "lists-1 with a controller bound, the mouse's click in the bag's column leaves the three picks alone", H.pickWords(cs)) end
end)
step(2, function() S.padAs = nil; H.clear(RT.cw()) end)

-- ===================================================================== 2. one column left: the main inventory taken off beside the bag
function H.oneLeft()
    local c = H.cc()
    local cs = c and c._colStates
    return cs ~= nil and #cs == 1 and cs[1].inventory == S.bagInv and c._inventory == S.bagInv and H.zone(c, "hdr:name") ~= nil
        and H.yOf(c, S.bagOnes[1], 1) ~= nil
end
part(4, "c09-B1 one column left", function() end)
H.openTwo()
on(6, function() H.need(H.charStrip(S.mainInv, true), "a Ctrl-click on the main inventory's button") end)
onWait(12, 400, H.oneLeft, function(ok) H.need(ok, "the bag's column alone", H.colWords(H.cc())) end)
-- (every press here is in the list's left part: the clicks went to the column's own state there, the drawing did not)
on(2, function()
    local c = H.cc()
    local z = H.zone(c, "hdr:name")
    S.y1, S.y2 = H.yOf(c, S.bagOnes[1], 1), H.yOf(c, S.bagOnes[2], 1)
    if H.need(z ~= nil and S.y1 and S.y2 and S.y1 < S.y2, "the bag's rows run by name, A to Z") then H.press(c, z.x + ZeD.T.px(40), z.y + math.floor(z.h / 2)) end
end)
on(8, function()
    local c = H.cc()
    local y1, y2 = H.yOf(c, S.bagOnes[1], 1), H.yOf(c, S.bagOnes[2], 1)
    -- before: the press turned the column's sort, the list drew by the panel's: nothing moved
    Q.check(y1 ~= nil and y2 ~= nil and y1 > y2, "c09-B1 one column left: its Name heading turns the rows round",
        H.name(S.bagOnes[1]) .. " from " .. tostring(S.y1) .. " to " .. tostring(y1) .. ", " .. H.name(S.bagOnes[2]) .. " from " .. tostring(S.y2) .. " to " .. tostring(y2))
    H.sortBy(c, "cat", 1)
end)
on(8, function()
    local c = H.cc()
    local z = H.zoneStarts(c, "cat:")
    S.cat = z and string.sub(z.id, 5)
    local rows = S.cat and c._stackedGroups and c._stackedGroups[S.cat]
    S.catRow = rows and rows[1]
    if H.need(S.catRow ~= nil and H.yOf(c, S.catRow, 1) ~= nil, "a category's heading with a row under it", tostring(S.cat)) then
        H.press(c, z.x + ZeD.T.px(40), z.y + math.floor(z.h / 2))
    end
end)
on(8, function()
    local c = H.cc()
    -- before: the fold went into the column's state, the list drew by the panel's: the rows stayed
    Q.check(H.yOf(c, S.catRow, 1) == nil, "c09-B1 one column left: a click on a category's heading folds it",
        "the first row of " .. S.cat .. " (" .. H.name(S.catRow) .. ") at " .. tostring(H.yOf(c, S.catRow, 1)))
    for _, t in ipairs({ c._collapsedGroups or {}, c._colStates[1].collapsedGroups or {} }) do t[S.cat] = nil end
    H.sortBy(c, "name", 1)
end)
on(8, function()
    local c = H.cc()
    local rep = H.rep(c, "Base.Nails", 1)
    H.need(rep ~= nil and H.reveal(c, rep, 1), "the bag's closed stack of nails has a row")
end)
on(3, function()
    local c = H.cc()
    local z = H.zone(c, "stack:Base.Nails")
    S.rows = #(c._flatItems or {})
    if H.need(z ~= nil, "the nails' arrow is on screen") then H.press(c, z.x + ZeD.T.px(20), z.y + math.floor(z.h / 2)) end
end)
on(8, function()
    local n = #(H.cc()._flatItems or {})
    -- before: the column's state had the stack open, the list drew by the panel's: it stayed shut
    Q.check(n - S.rows >= 80, "c09-B1 one column left: a stack's arrow opens it", S.rows .. " rows before, " .. n .. " after (90 nails)")
end)
on(2, function()
    local c = H.cc()
    S.first = c._flatItems and c._flatItems[1]
    S.y1 = H.yOf(c, S.first, 1)
    if not H.need(c._scroll.visible and S.y1 ~= nil, "the bag's list runs past its view", "bar " .. tostring(c._scroll.visible)) then return end
    H.at(c, ZeD.T.px(100), c._scroll.y + math.floor(c._scroll.height / 2), function() c:onMouseWheel(1) end)
end)
on(4, function()
    local y = H.yOf(H.cc(), S.first, 1)
    -- before: the wheel moved the column's bar, the list drew by the panel's: it stood still
    Q.check(y ~= nil and y < S.y1, "c09-B1 one column left: the wheel moves the list", "the first row from " .. tostring(S.y1) .. " to " .. tostring(y))
    H.cc()._scroll:setScrollPos(0)
end)
on(3, function()
    local c = H.cc()
    local r = H.dragBar(c, c._scroll, false)
    -- before: the press asked for the column's own bar, still where it stood beside the other column: the drawn one was not taken
    Q.check(r.held and r.pos > 0.4 and r.pos < 0.6 and r.let, "c09-B1 one column left: its bar follows the pointer", H.barWords(r))
    c._scroll:setScrollPos(0)
end)

-- ===================================================================== 3. the left column's bar, and its stops
part(4, "c24-B1 c24-B2 c24-S1 the left column", function() end)
H.openTwo()
on(2, function()
    local cs, cc = H.cols()
    if not cs then return end
    cs[1].expandedStacks = cs[1].expandedStacks or {}
    cs[1].expandedStacks["Base.Nails"] = true
    H.sortBy(cc, "name", 1)
    H.sortBy(cc, "name", 2)
end)
on(12, function()
    local cs = H.cols()
    local s = cs and cs[1].scroll
    if cs and H.need(s.visible and s:getTrackHeight() > s:getThumbHeight() + 10, "the bag's list runs past its view", #(cs[1].flatItems or {}) .. " rows") then s:setScrollPos(0) end
end)
on(3, function()
    local cs, cc = H.cols()
    if not cs then return end
    local r = H.dragBar(cc, cs[1].scroll, false)
    -- before: the move went to the last column's bar, so the thumb under the pointer never moved
    Q.check(r.held and r.pos > 0.4 and r.pos < 0.6 and r.let, "c24-B2 the left column's bar follows the pointer: half the way down is half the list", H.barWords(r))
    cs[1].scroll:setScrollPos(0)
end)
on(3, function()
    local cs, cc = H.cols()
    if not cs then return end
    local r = H.dragBar(cc, cs[1].scroll, true)
    -- before: let go past the list's edge the bar stayed held until the next click
    Q.check(r.held and r.let and r.after == r.pos, "c24-B1 a column's bar let go outside the list is let go", H.barWords(r))
    cs[1].scroll:setScrollPos(0)
end)
-- before: a stop with nine functions for every row, made again on every frame the list moved: 30
H.scrollCount("c24-S1 the wheel over the bag's column makes no stop for the controller again and again", RT.cw, 1, "charMC1")
-- (a guard, as in the next part)
H.firstPress("c24-S1 the controller's first press after the wheel finds every row of the bag's column where it is drawn", 1, "charMC1", "_sideStopsStale", 95)

-- ===================================================================== 4. the main inventory alone: its stops and its bar
part(4, "c24-B1 c24-S1 the main inventory alone", function() H.clear(RT.cw()); H.need(H.charStrip(S.mainInv), "a click on the main inventory's button") end)
onWait(10, 300, function() local c = H.cc(); return #(RT.cw()._mcSelected or {}) == 0 and c._inventory == S.mainInv and #(c._flatItems or {}) > 0 end, function(ok)
    if not H.need(ok, "the list shows the main inventory", H.colWords(H.cc())) then return end
    local c = H.cc()
    c._expandedStacks = c._expandedStacks or {}
    c._expandedStacks[S.t90] = true
    H.sortBy(c, "name")
end)
on(12, function() H.need(H.cc()._scroll.visible, "the main inventory's list runs past its view", #(H.cc()._flatItems or {}) .. " rows") end)
-- before: every row's stop made again on every frame the list moved: 30
H.scrollCount("c24-S1 the wheel over the main list makes no stop for the controller again and again", RT.cw, nil, "charMainInv")
on(3, function() H.cc()._scroll:setScrollPos(0) end)
on(3, function()
    local c = H.cc()
    local r = H.dragBar(c, c._scroll, true)
    -- before: the bar stayed held after the button was up, and the list followed the pointer
    Q.check(r.held and r.pos > 0.4 and r.pos < 0.6 and r.let and r.after == r.pos, "c24-B1 the list's bar let go outside the list is let go", H.barWords(r))
    c._scroll:setScrollPos(0)
end)
-- (a guard: the old code made the stops on every frame, so it passes there too; waiting must not leave them behind)
H.firstPress("c24-S1 the controller's first press after the wheel finds every row of the list where it is drawn", nil, "charMainInv", "_invStopsStale", 95)
step(2, function() local c = H.cc(); if c and c._expandedStacks and S.t90 then c._expandedStacks[S.t90] = nil end end)

-- ===================================================================== 5. a bag dragged on the strip while it is sorted by weight
function H.stripWords(cw)
    local t = {}
    for _, i in ipairs(cw._stripListEntries or {}) do
        local e = cw._containers[i]
        t[#t + 1] = (e.inventory == S.bagInv and "full bag" or e.inventory == S.bag2Inv and "empty bag" or tostring(e.name))
            .. string.format(" %.2f", e.inventory:getCapacityWeight())
    end
    return "sort " .. tostring(cw._containerSortMode) .. "; " .. table.concat(t, ", ")
end
part(4, "c24-B3 the bag strip", function()
    local cw = RT.cw()
    cw._containerSortMode, cw._containerOrder, cw._stripScrollOffset = "dist", nil, 0
end)
on(6, function()
    local cw = RT.cw()
    local z = H.zone(cw._containerStrip, "wt_sort")
    if H.need(z ~= nil, "the sort row of the strip") then H.tapZone(cw._containerStrip, z, false, true) end
end)
on(8, function()
    local cw = RT.cw()
    local strip, list = cw._containerStrip, cw._stripListEntries or {}
    local first, last = list[1], list[#list]
    local z1, z2 = first and H.zone(strip, "cnt:" .. first), last and H.zone(strip, "cnt:" .. last)
    local w1 = first and cw._containers[first].inventory:getCapacityWeight() or 0
    local w2 = last and cw._containers[last].inventory:getCapacityWeight() or 0
    if not H.need(cw._containerSortMode == "wt" and #list >= 2 and z1 ~= nil and z2 ~= nil and w1 > w2 + 0.5, "the bags by weight, the heaviest first", H.stripWords(cw)) then return end
    S.dragged = cw._containers[last].inventory
    -- the lightest bag taken by its middle, moved to the top of the heaviest one's button, let go there
    local x, y = z2.x + math.floor(z2.w / 2), z2.y + math.floor(z2.h / 2)
    local ax, ay = strip:getAbsoluteX() + x, strip:getAbsoluteY()
    local my = ay + y
    H.withGlobals({ getMouseX = function() return ax end, getMouseY = function() return my end, isCtrlKeyDown = no, isShiftKeyDown = no }, function()
        strip:onMouseDown(x, y)
        my = ay + z1.y + 2
        strip:onMouseMove(0, z1.y + 2 - y)
        strip:onMouseUp(x, z1.y + 2)
    end)
end)
on(4, function()
    local cw = RT.cw()
    local e = cw._containers[(cw._stripListEntries or {})[1] or 0]
    H.need(e ~= nil and e.inventory == S.dragged, "the drag puts the lightest bag first", H.stripWords(cw))
    cw._containerTimer = 30   -- (the bags are read again on the next frame, as they are twice a second: the sort runs with it)
end)
Q.waitMs(1200)
on(2, function()
    local cw = RT.cw()
    local e = cw._containers[(cw._stripListEntries or {})[1] or 0]
    -- before: the strip stayed sorted by weight, so the next read of the bags put the bag back
    Q.check(e ~= nil and e.inventory == S.dragged and cw._containerSortMode == "dist", "c24-B3 a bag dragged up the strip while it is sorted by weight stays where it was put", H.stripWords(cw))
end)
step(2, function() RT.cw()._containerSortMode, RT.cw()._containerOrder = "dist", nil end)

-- ===================================================================== 6. the World window: two crates on one square, a crate of nails
function H.emptyCrate(k) for _, it in ipairs(k and k.inv and H.list(k.inv) or {}) do H.take(it) end end
function H.fill(k, kinds, nails, screws)
    H.emptyCrate(k)
    for _, ft in ipairs(kinds) do H.make(k.inv, ft, 1) end
    local a, b = H.make(k.inv, "Base.Nails", nails or 0), H.make(k.inv, "Base.Screws", screws or 0)
    return a, b
end
-- the World list shows this container alone, drawn, with rows
function H.worldShows(inv)
    local c = H.wc()
    return c ~= nil and c._inventory == inv and #(RT.ww()._mcSelected or {}) == 0 and H.zone(c, "hdr:name") ~= nil and #(c._flatItems or {}) > 0
end
function H.worldWords()
    local ww, c = RT.ww(), H.wc()
    local e = ww._containers and ww._containers[ww._activeContainer]
    return "it shows " .. tostring(e and e.name) .. ", " .. #(c._flatItems or {}) .. " rows, " .. #(ww._mcSelected or {}) .. " columns, " .. #(ww._containers or {}) .. " containers"
end
part(4, "c09-B2 two crates on one square", function()
    H.clear(RT.cw())
    if not H.need(H.charStrip(S.mainInv), "a click on the main inventory's button") then return end
    if not H.need(not ZeD.NearbyLoot.on(), "the World window lists containers one by one (One list is off)") then return end
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    local sq = nil
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and not sq and q:isFree(false) then sq = q end
    end
    if not H.need(sq ~= nil, "a free square beside him") then return end
    S.A, S.B = H.crateOn(sq), H.crateOn(sq)
    if not H.need(S.A.inv ~= nil and S.B.inv ~= nil, "both crates hold things") then return end
    H.asList(S.A.inv)
    H.asList(S.B.inv)
    H.fill(S.A, { "Base.Eraser", "Base.Fork", "Base.Ladle" })
    H.fill(S.B, { "Base.Pen", "Base.Pencil", "Base.Needle" })
    ZeD_WorldWindow.selectContainer(S.A.inv, 200, S.pn)
end)
onWait(15, 900, function() return H.worldShows(S.A.inv) and H.index(RT.ww(), S.B.inv) ~= nil end, function(ok) H.need(ok, "the World window shows the first crate", H.worldWords()) end)
on(10, function() H.need(H.worldStrip(S.B.inv, true), "a Ctrl-click on the second crate's button", H.worldWords()) end)
onWait(20, 400, function()
    local cs = H.wc()._colStates
    return cs ~= nil and #cs == 2 and cs[1].inventory ~= cs[2].inventory and H.zoneStarts(H.wc(), "view:lootall:", cs[1]) ~= nil and H.zoneStarts(H.wc(), "view:lootall:", cs[2]) ~= nil
end, function(ok)
    if not H.need(ok, "both crates side by side, each with its own Loot all", H.worldWords()) then return end
    local c = H.wc()
    local cs = c._colStates
    S.left, S.right = cs[1].inventory, cs[2].inventory
    S.nl, S.nr = H.size(S.left), H.size(S.right)
    local two = (S.left == S.A.inv and S.right == S.B.inv) or (S.left == S.B.inv and S.right == S.A.inv)
    if H.need(two and S.nl == 3 and S.nr == 3 and IR.containerKey(S.left, S.p) == IR.containerKey(S.right, S.p), "the two crates, three things in each, one key for both",
        S.nl .. " and " .. S.nr .. " things, keys " .. tostring(IR.containerKey(S.left, S.p)) .. " and " .. tostring(IR.containerKey(S.right, S.p))) then
        H.pressZone(c, H.zoneStarts(c, "view:lootall:", cs[2]))
    end
end)
onWait(10, 900, function() return H.queueEmpty() and H.size(S.left) + H.size(S.right) < S.nl + S.nr end, function()
    -- before: the first column with the crate's key was emptied, and both have the same: the left one's things went
    Q.check(H.size(S.right) == 0 and H.size(S.left) == S.nl, "c09-B2 Loot all under the right one of two crates on one square empties that one",
        "left " .. S.nl .. " to " .. H.size(S.left) .. ", right " .. S.nr .. " to " .. H.size(S.right))
end)
step(4, function()
    ZeD_WorldWindow.closeColumns(RT.ww())
    H.emptyCrate(S.A)
    H.emptyCrate(S.B)
    H.crateAway(S.B)
    RT.ww()._containerTimer = 30
end)

-- a crate of closed stacks: Pick all, then Take marked
part(20, "lists-4 a crate of closed stacks", function()
    if not H.need(S.A ~= nil and S.A.o ~= nil, "the first crate") then return end
    S.cn, S.cs = H.fill(S.A, { "Base.Bandage", "Base.Button", "Base.Eraser", "Base.Fork", "Base.Ladle", "Base.Needle" }, 20, 12)
    ZeD_WorldWindow.selectContainer(S.A.inv, 200, S.pn)
end)
onWait(20, 900, function() return H.worldShows(S.A.inv) and H.rep(H.wc(), "Base.Nails") ~= nil and H.rep(H.wc(), "Base.Screws") ~= nil end,
    function(ok) H.need(ok, "the crate's list with its stacks shut", H.worldWords()) end)
on(4, function()
    H.clear(RT.ww())
    local c = H.wc()
    local z = H.zoneStarts(c, "view:all:")
    if z then H.pressZone(c, z) else c:zedSelectAll() end   -- (a heading too narrow for the button: what a double-click on empty space runs)
end)
Q.waitMs(350)
on(4, function()
    local c = H.wc()
    S.lineN, S.crateN = c._zedPicked and c._zedPicked.n or 0, H.size(S.A.inv)
    local ok, why = H.ccPress(c, "take")
    H.need(ok and S.lineN > 0, "Take marked under the crate's list", tostring(why) .. ", " .. S.lineN .. " counted as picked")
end)
onWait(15, 1500, function() return H.queueEmpty() and H.size(S.A.inv) < S.crateN end, function()
    local left = H.size(S.A.inv)
    -- now: each closed stack gives its first thing alone: 8 taken, 30 stay (not mended when this was written)
    Q.check(S.crateN - left == S.lineN, "lists-4 Take marked takes what the picked line counts, a closed stack whole",
        S.lineN .. " counted as picked, " .. (S.crateN - left) .. " taken, " .. left .. " stay in the crate")
end)

-- a crate of 310 nails, its stack open: the wheel, the first thing taken, all of them gone at once
part(6, "lists-2 lists-6 c09-S3 a crate of 310 nails", function()
    if not H.need(S.A ~= nil and S.A.o ~= nil, "the first crate") then return end
    S.hund = H.fill(S.A, { "Base.Bandage", "Base.Button", "Base.Eraser", "Base.Fork", "Base.Ladle", "Base.Needle" }, 310)
    ZeD_WorldWindow.selectContainer(S.A.inv, 200, S.pn)
end)
onWait(20, 900, function() return H.worldShows(S.A.inv) and H.rep(H.wc(), "Base.Nails") ~= nil end, function(ok)
    if not H.need(ok, "the crate's list with its stack of nails", H.worldWords()) then return end
    local c = H.wc()
    H.clear(RT.ww())
    H.sortBy(c, "name")
    c._expandedStacks = c._expandedStacks or {}
    c._expandedStacks["Base.Nails"] = true
end)
on(12, function() H.need(#(H.wc()._flatItems or {}) > 300, "the stack open, over 300 rows", H.worldWords()) end)
-- now: one build of 316 stops on every frame the list moves: 30 (not mended when this was written)
H.scrollCount("lists-2 the wheel over the World list makes no stop for the controller again and again", RT.ww, nil, "worldMainInv")
on(4, function()
    local fl = nil
    for _, e in ipairs(RT.ww()._containers or {}) do if e.isFloor then fl = e.inventory end end
    H.need(fl ~= nil and H.worldStrip(fl), "a click on the Floor's button", H.worldWords())
end)
on(30, function() H.need(H.worldStrip(S.A.inv), "a click on the crate's button", H.worldWords()) end)
onWait(20, 600, function() return H.worldShows(S.A.inv) end, function(ok) H.need(ok, "the crate's list again", H.worldWords()) end)
onWait(2, 120, H.marksOff, function(ok) H.pointer(); H.need(ok, "the controller's marks are off") end)
on(6, function()
    local c = H.wc()
    c._scroll:setScrollPos(0)
    S.first = c._flatItems[1]
    local st = c._stacks and c._stacks[S.first]
    H.need(c._scroll.visible and not (st and st.count > 1), "a long list whose first row is one thing", H.name(S.first))
end)
H.pressRow("the crate's first row", H.wc, function() return S.first end, nil, true)
on(6, function()
    local c = H.wc()
    local ok, why = H.ccPress(c, "take")
    if not H.need(ok, "Take marked under the crate's list", why) then return end
    H.wheel(c, 20)   -- (the wheel turned down at once, before the thing has left)
    S.leftAt = c._scroll.scrollPos
    H.need(S.leftAt > 0.05, "the wheel moves the list", string.format("%.3f", S.leftAt))
end)
onWait(5, 900, function() return H.queueEmpty() and S.first:getContainer() ~= S.A.inv end, function(ok) H.need(ok, "the first row's thing left the crate") end)
on(20, function()
    local pos = H.wc()._scroll.scrollPos
    -- now: the row that took its place counts as the controller's row, and the list goes up to it: 0 (not mended when this was written)
    Q.check(math.abs(pos - S.leftAt) < 0.02, "lists-6 the list stays where the wheel left it when the thing of its first row leaves",
        string.format("at %.3f after the wheel, at %.3f after %s left", S.leftAt, pos, H.name(S.first)))
end)
on(4, function()
    H.clear(RT.ww())
    S.n1, S.n2 = nil, nil
    for _, it in ipairs(H.wc()._flatItems or {}) do if it:getFullType() == "Base.Nails" then S.n1, S.n2 = S.n1 or it, it end end
    H.need(S.n1 ~= nil and S.n1 ~= S.n2, "the open stack's rows")
end)
H.pressRow("the first nail", H.wc, function() return S.n1 end, nil, true)
H.pressRow("the last nail with Shift", H.wc, function() return S.n2 end, nil, false, true)
Q.waitMs(400)
on(1, function()
    local zp = H.wc()._zedPicked
    S.picked = zp and zp.n or 0
    if not H.need(S.picked > 300, "more than 300 things picked", S.picked .. " counted") then return end
    for _, it in ipairs(S.hund) do S.A.inv:Remove(it) end
end)
Q.waitMs(1500)
on(2, function()
    local zp = H.wc()._zedPicked
    -- before: past 300 things the look for gone ones gave up before it dropped any: they stayed counted and weighed
    Q.check(zp ~= nil and zp.n == 0, "c09-S3 more than 300 picked things gone at once are picked no more", S.picked .. " picked and gone; counted after: " .. tostring(zp and zp.n))
end)
step(2, function()
    H.clear(RT.ww())
    local c = H.wc()
    if c._expandedStacks then c._expandedStacks["Base.Nails"] = nil end
    H.emptyCrate(S.A)
end)

-- ===================================================================== 7. the controller in the columns
-- where the controller stands in a window: the zone's name, the stop's place in the zone, the stop
function H.stand(w)
    local z = F.getFocusedZone(w)
    return z and z.zone, z and (z.focusedElementIdx or 1) or 0, F.getFocusedElement(w)
end
function H.standWords(w)
    local z, i, e = H.stand(w)
    return tostring(z) .. ", stop " .. i .. ", " .. (e and (e.item and H.name(e.item) or tostring(e.id)) or "nothing")
end
part(4, "lists-7 lists-8 the controller in the columns", function()
    H.clear(RT.cw())
    if H.need(S.A ~= nil and S.A.o ~= nil, "the first crate") then ZeD_WorldWindow.selectContainer(S.A.inv, 200, S.pn) end
end)
H.openTwo()
onWait(10, 900, function() return H.wc()._inventory == S.A.inv end, function(ok)
    if not H.need(ok, "the World window shows the first crate", H.worldWords()) then return end
    D.setLockedMode("gamepad")
    F.claimFocus(RT.cw())
end)
on(15, function()
    local cw = RT.cw()
    S.mid = S.bagOnes[4]
    local e = F.focusWhere(cw, "charMC1", function(el) return el.item == S.mid end)
    local z = F.getFocusedZone(cw)
    local _, i = H.stand(cw)
    local nx = z and z.elements and z.elements[i + 1]
    S.at, S.nextOne = i, nx and nx.item
    H.need(e ~= nil and i > 2 and S.nextOne ~= nil, "the controller on a middle row of the bag's column", H.standWords(cw))
end)
on(6, function() RT.pad("X", true); RT.padDown(Joypad.XButton, RT.cw()) end)
on(4, function() RT.pad("X", false) end)
on(4, function() RT.pad("X", nil) end)
onWait(5, 600, function() return H.queueEmpty() and S.mid:getContainer() ~= S.bagInv end, function(ok)
    H.need(ok, "X sends the row's thing to the crate", H.name(S.mid) .. ", " .. H.standWords(RT.cw()))
end)
on(15, function()
    local z, i, e = H.stand(RT.cw())
    -- now: the stops are made again, the thing is not found and the first one is taken: stop 1 (not mended when this was written)
    Q.check(z == "charMC1" and i == S.at and e ~= nil and e.item == S.nextOne, "lists-8 the row that takes a sent thing's place has the controller, in the bag's column",
        "was stop " .. S.at .. ", next came " .. H.name(S.nextOne) .. "; now " .. H.standWords(RT.cw()))
end)
on(2, function()
    local cs = H.cols()
    if not cs then return end
    H.place({ S.mid }, S.bagInv)
    cs[1].expandedStacks, cs[2].expandedStacks = cs[1].expandedStacks or {}, cs[2].expandedStacks or {}
    cs[1].expandedStacks["Base.Nails"], cs[2].expandedStacks[S.t90] = true, true
end)
on(12, function()
    local cs = H.cols()
    if not cs then return end
    cs[1].scroll:setScrollPos(0)
    cs[2].scroll:setScrollPos(0)
end)
on(4, function()
    local cs = H.cols()
    if not cs then return end
    local e, v = F.focusWhere(RT.cw(), "charMainInv", function(el) return el.item ~= nil end), cs[2].rowView
    if not H.need(e ~= nil and v ~= nil and v.bottom > v.top and cs[1].scroll.visible and cs[2].scroll.visible, "the controller on the main inventory's first row, both lists longer than their views",
        H.standWords(RT.cw()) .. ", bars " .. tostring(cs[1].scroll.visible) .. " " .. tostring(cs[2].scroll.visible)) then return end
    S.want, S.downs, S.beat = math.floor((v.bottom - v.top) / ZeD.T.rowH) + 6, 0, 0
end)
onWait(6, 900, function()
    S.beat = S.beat + 1
    if S.beat % 3 == 0 and S.downs < S.want then S.downs = S.downs + 1; RT.padDir("down", RT.cw()) end
    return S.downs >= S.want
end, function() end)
on(8, function()
    local cs = H.cols()
    if not cs then return end
    local z, _, e = H.stand(RT.cw())
    local key, v = e and (e.item or e.yKey), cs[2].rowView
    local y = key and cs[2].itemRenderYMap[key]
    local seen = y ~= nil and y >= v.top - 4 and y + ZeD.T.rowH <= v.bottom + 4
    -- now: the first column looks for the row in the other one's places, and the row counts as brought in: the bag's list runs, the main
    -- one stays at its top (not mended when this was written)
    Q.check(z == "charMainInv" and seen and cs[2].scroll.scrollPos > 0 and cs[1].scroll.scrollPos < 0.001, "lists-7 Down past the last row on show scrolls the main inventory's column, and only that one",
        string.format("%d presses; %s at %s, its view %d to %d; main list at %.3f, the bag's at %.3f", S.downs, H.standWords(RT.cw()), tostring(y), math.floor(v.top), math.floor(v.bottom),
            cs[2].scroll.scrollPos, cs[1].scroll.scrollPos))
end)
step(2, function() H.padOff() end)

-- ===================================================================== 8. another window over a rolled half's bar
-- a place on the Character window's title bar, in the half the inventory is (screen px)
function H.barSpot(cw)
    return cw:getAbsoluteX() + math.floor(cw:getWidth() * 0.68), cw:getAbsoluteY() + math.floor(cw:titleBarHeight() / 2)
end
function H.haveOver(x, y)
    S.over = ISPanel:new(x - 40, y - 40, 80, 80)
    S.over:initialise()
    S.over:addToUIManager()
end
function H.dropOver()
    if not S.over then return end
    S.over:setVisible(false)
    S.over:removeFromUIManager()
    S.over = nil
end
function H.rollWords()
    local cw = RT.cw()
    return "rolled to its bar " .. tostring(cw.windowShaded == true) .. ", inventory half rolled " .. tostring(cw._halves.inv.rolled == true)
end
part(4, "N8", function()
    H.clear(RT.cw())
    if JoypadState and JoypadState.players and JoypadState.players[S.pn + 1] ~= nil then
        S.ok = false
        Q.skip("N8 another window over a rolled half", "a controller is bound to the player: the halves do not roll by the pointer then")
        return
    end
    H.need(H.charStrip(S.mainInv), "a click on the main inventory's button")
    RT.cw():bringToTop()   -- (as a click on it does: nothing else of the screen lies over its bar)
end)
on(20, function()
    local cw = RT.cw()
    local h = cw._halves
    if not H.need(h ~= nil and not cw._rolled and #(cw._mcSelected or {}) == 0, "the Character window whole, on its one list") then return end
    -- a panel of the game over the inventory's end of the title bar
    H.haveOver(H.barSpot(cw))
end)
on(6, function()
    local cw = RT.cw()
    local h = cw._halves
    S.pins = { h.inv.pinned == true, h.drawer.pinned == true }
    cw.isMouseOver = no   -- (the real pointer is somewhere else; the mod asks for the stood in one then)
    cw._outSince = nil
    H.pointer(H.barSpot(cw))
    ZeD.Halves.setPin(cw, nil, false)
    ZeD.Halves.aim(cw)
    H.need(cw.windowShaded == true and h.inv.rolled == true, "the window rolls to its bar", H.rollWords())
end)
Q.waitMs(1500)
on(1, function()
    local cw = RT.cw()
    -- before: the bar's rectangle was asked, not what lies over it: the window came down behind the panel after an eighth of a second
    Q.check(cw.windowShaded == true and cw._halves.inv.rolled == true, "N8 the pointer resting on a window that lies over the rolled bar leaves it rolled", H.rollWords() .. " after 1.5 s")
    H.dropOver()
end)
onWait(2, 300, function() return RT.cw().windowShaded ~= true end, function(ok)
    -- (a guard: the rest on the bar itself still brings it down)
    Q.check(ok, "N8 with that window gone the rest on the bar brings the window down", H.rollWords())
end)
-- the panel and the pointer away, both halves down and pinned as they were (also from the put-back at the end)
function H.halvesBack()
    local cw = RT.cw()
    H.dropOver()
    H.pointer()
    if not (cw and S.pins) then return end
    cw.isMouseOver = nil
    ZeD.Halves.showAll(cw)
    ZeD.Halves.setPin(cw, "inv", S.pins[1])
    ZeD.Halves.setPin(cw, "drawer", S.pins[2])
    S.pins = nil
end
step(2, function() H.halvesBack() end)

-- ===================================================================== 9. the Equip list scrolled under its pinned heading
function H.group(w, id) for _, z in ipairs(w._equipGroupZones or {}) do if z.id == id then return z end end return nil end
part(6, "c06-S1 the Equip tab", function()
    local E, w = ZeD.EquipDoll, RT.cw()
    S.eqView, S.eqList = E.view(), w._equipListExpanded
    if S.eqView ~= "list" then E.setView("list") end
    w._equipListExpanded = true
    H.need(RT.charTab("equip"), "the Equip tab", table.concat(RT.tabs(RT.charStrip()), " "))
end)
onWait(20, 300, function()
    local w = RT.cw()
    return w._activeTab == "equip" and w._drawerPanel ~= nil and w._equipDefenseZone ~= nil and w._equipRowClip ~= nil and #(w._equipGroupZones or {}) >= 2
end, function(ok)
    local w = RT.cw()
    if not H.need(ok, "the Equip tab's list with its groups", "tab " .. tostring(w._activeTab) .. ", " .. #(w._equipGroupZones or {}) .. " groups") then return end
    S.eqOpen = {}
    for k, v in pairs(w._equipExpanded or {}) do S.eqOpen[k] = v end
    for _, g in ipairs(w._equipGroupZones) do w._equipExpanded[g.id] = true end
    w._equipSelected = nil
    w._equipScroll:setScrollPos(0)
end)
on(8, function()
    local w = RT.cw()
    local s, dz, g1, g2 = w._equipScroll, w._equipDefenseZone, w._equipGroupZones[1], w._equipGroupZones[2]
    local r = s.barSizeRatio
    if not H.need(s.visible and r and r > 0 and r < 1 and g1 ~= nil and g2 ~= nil, "a list longer than its view", "bar " .. tostring(s.visible) .. ", ratio " .. tostring(r)) then return end
    -- a group's heading scrolled to the middle of the pinned one: the second one's, or the first one's where the list ends before
    local range = s.height / r - s.height
    local function way(g) return g.y + math.floor(g.h / 2) - dz.y - math.floor(dz.h / 2) end
    local g = way(g2) <= range and g2 or g1
    S.eqG = g.id
    s:setScrollPos(way(g) / range)
end)
on(6, function()
    local w = RT.cw()
    local d, dz, g = w._drawerPanel, w._equipDefenseZone, H.group(w, S.eqG)
    -- (between the pinned heading's own part and the Find field or the count: eight units with nothing in them)
    local x, y = dz.x + dz.w + 3, dz.y + math.floor(dz.h / 2)
    if not H.need(g ~= nil and y >= g.y and y <= g.y + g.h and x >= g.x and x <= g.x + g.w and y < w._equipRowClip.y0, "a group's heading scrolled under the pinned one",
        "group " .. tostring(S.eqG) .. " at " .. tostring(g and g.y) .. ", the press at " .. y) then return end
    w._equipColDrag = nil
    H.at(d, x, y, function() d:onMouseDown(x, y); S.eqDrag = w._equipColDrag ~= nil; d:onMouseUp(x, y) end)
    -- before: the group under the heading took the press and folded, out of sight
    Q.check(w._equipExpanded[S.eqG] == true and not S.eqDrag, "c06-S1 a press beside the Find field does nothing to the group scrolled under it",
        "group " .. S.eqG .. " open " .. tostring(w._equipExpanded[S.eqG]) .. ", a column's edge taken " .. tostring(S.eqDrag))
    w._equipExpanded[S.eqG] = true
    w._equipScroll:setScrollPos(0)
end)
on(6, function()
    local w = RT.cw()
    local d, g = w._drawerPanel, w._equipGroupZones[1]
    if not H.need(g ~= nil and g.y >= w._equipRowClip.y0 and g.y + g.h <= w._equipRowClip.y1, "the first group's heading in view", tostring(g and g.y)) then return end
    local x, y = g.x + ZeD.T.px(30), g.y + math.floor(g.h / 2)
    local id = g.id
    H.at(d, x, y, function() d:onMouseDown(x, y); d:onMouseUp(x, y) end)
    -- (a guard: the test of the view must not take the presses in view)
    Q.check(w._equipExpanded[id] == false, "c06-S1 a press on a group's heading in view still folds it", "group " .. tostring(id) .. " open " .. tostring(w._equipExpanded[id]))
end)
-- the doll in place of the list: a slot of it with something in it (the bags in his hands, his clothes), in view
function H.dollSlot(w)
    local rc = w._equipRowClip
    for _, z in ipairs(rc and w._equipSlotZones or {}) do
        local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
        if z.item and y >= rc.y0 and y < rc.y1 then return z, x, y end
    end
    return nil
end
on(4, function()
    local w = RT.cw()
    local d, z = w._drawerPanel, nil
    for _, v in ipairs(w._equipViewZones or {}) do if v.view == "doll" then z = v end end
    if not H.need(z ~= nil, "the Doll button in the tab's heading") then return end
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    H.at(d, x, y, function() d:onMouseDown(x, y); d:onMouseUp(x, y) end)
end)
onWait(12, 300, function() local w = RT.cw(); return w._equipDollShown == true and H.dollSlot(w) ~= nil end, function(ok)
    local w = RT.cw()
    if not H.need(ok, "the doll with something in one of its slots", "view " .. tostring(ZeD.EquipDoll.view()) .. ", " .. #(w._equipSlotZones or {}) .. " slots filled") then return end
    local d = w._drawerPanel
    local z, x, y = H.dollSlot(w)
    S.dollKey, S.dollThing = z.type, H.name(z.item)
    w._equipClickWait = nil
    H.at(d, x, y, function() d:onMouseDown(x, y); d:onMouseUp(x, y) end)
end)
onWait(10, 300, function() return RT.cw()._equipSelected ~= nil end, function(ok)
    local w = RT.cw()
    -- (a guard, asked in to_see_in_game: the doll is drawn where the list is, and its presses pass the same test of the view)
    Q.check(ok and w._equipSelected == S.dollKey, "c06-S1 a press on a thing the doll wears or holds still opens its card",
        S.dollThing .. " in " .. tostring(S.dollKey) .. " pressed; the card open is for " .. tostring(w._equipSelected))
end)
step(2, function()
    local w = RT.cw()
    if not w then return end
    w._equipClickWait = nil
    ZeD.EquipmentTab.clearSelection(w)
end)
-- the tab's view, its list open or shut, and its folds as they were (also from the put-back at the end)
function H.equipBack()
    if S.eqView == nil then return end
    local w = RT.cw()
    if w then
        if S.eqOpen then for k in pairs(w._equipExpanded or {}) do w._equipExpanded[k] = S.eqOpen[k] end end
        w._equipListExpanded = S.eqList
    end
    if ZeD.EquipDoll.view() ~= S.eqView then ZeD.EquipDoll.setView(S.eqView) end
    S.eqView = nil
end
step(2, function() H.equipBack(); RT.charTab("loot") end)

-- ===================================================================== 10. Y on the game's own prompts
part(20, "c24-B5 Y on the game's prompts", function()
    local bp, inv = getButtonPrompts(S.pn), getPlayerInventory(S.pn)
    if not H.need(bp ~= nil and inv ~= nil, "the game's button prompts and its inventory page") then return end
    local wasP, wasF, wasA = bp.yPrompt, bp.yFunc, bp.yParams
    local ran, got, shown = 0, nil, inv:isVisible() == true
    bp:setYPrompt("QA", function(_, a) ran = ran + 1; got = a end, "door")
    bp:onYPress()
    bp:setYPrompt("QA", ISButtonPrompt.cmdShowInventory)
    bp:onYPress()
    local now = inv:isVisible() == true
    bp.yPrompt, bp.yFunc, bp.yParams = wasP, wasF, wasA
    if now ~= shown then inv:setVisible(shown) end
    -- before: Y ran nothing at all in ZeD's windows, whatever a player's own layout had put on it
    Q.check(ran == 1 and got == "door" and now == shown, "c24-B5 a prompt on Y runs, and the game's inventory page still does not open from it",
        "ran " .. ran .. " times with " .. tostring(got) .. "; the game's page shown " .. tostring(shown) .. " before, " .. tostring(now) .. " after")
end)

-- ===================================================================== 11. New marks (1.2): what he carries is read a slice a tick
-- everything on him, bags and the bags in them, as far down as the mod reads
function H.carried()
    local out = {}
    local function read(inv, depth)
        for _, it in ipairs(H.list(inv)) do
            out[#out + 1] = it
            if depth < 2 and instanceof(it, "InventoryContainer") then read(it:getInventory(), depth + 1) end
        end
    end
    read(S.mainInv, 0)
    return out
end
part(20, "New marks", function()
    local K, SE = ZeD.ItemMarks, ZeD.Settings
    if not (K and K.record and K.state and SE and SE.newMarksOn) then
        S.ok = false
        Q.skip("New marks: read a slice a tick", "this line of the mod has no New marks")
        return
    end
    if not H.need(S.A ~= nil and S.A.o ~= nil, "the first crate") then return end
    local have, kind = {}, nil
    for _, it in ipairs(H.carried()) do have[it:getFullType()] = true end
    for _, ft in ipairs({ "Base.Spoon", "Base.ButterKnife", "Base.Bullets38", "Base.Bullets9mm", "Base.ShotgunShells", "Base.Pan" }) do
        if not kind and not have[ft] then kind = ft end
    end
    if not H.need(kind ~= nil, "a kind of thing he does not carry") then return end
    H.emptyCrate(S.A)
    S.fresh, S.known = H.make(S.A.inv, kind, 300), H.make(S.A.inv, "Base.Nails", 10)
    local md = S.p:getModData()
    local mk = { key = K.key, record = K.record, on = SE.newMarksOn, most = 0, parts = 0 }
    S.mk = mk
    -- counted: how many things each part of the reading looks at
    local inPart, n = false, 0
    K.key = function(it)
        if inPart then n = n + 1 end
        return mk.key(it)
    end
    K.record = function(...)
        inPart, n = true, 0
        local ok, done = pcall(mk.record, ...)
        inPart = false
        mk.parts = mk.parts + 1
        if n > mk.most then mk.most = n end
        if not ok then error(tostring(done)) end
        return done
    end
    md.ZeDHad = nil
    SE.newMarksOn = yes
    K.rev = K.rev + 1
    K.wake()
end)
onWait(5, 600, function() return S.p:getModData().ZeDHad ~= nil end, function(ok)
    local had, all, missing = S.p:getModData().ZeDHad or {}, H.carried(), {}
    for _, it in ipairs(all) do
        local k = S.mk.key(it)
        if k and not had[k] then missing[#missing + 1] = H.name(it) end
    end
    -- (a guard, asked in to_see_in_game: read in parts, nothing may fall between them)
    Q.check(ok and #missing == 0, "New marks: every kind he carries is in the record within seconds",
        #all .. " things carried, " .. #missing .. " missing" .. (#missing > 0 and (": " .. H.names(missing)) or ""))
    -- before: all of it in one tick, so one part of as many things as he carries
    Q.check(S.mk.parts > 1 and S.mk.most <= 40, "New marks: a tick reads at most 40 of the things he carries", S.mk.parts .. " parts, the longest " .. S.mk.most .. " things")
end)
on(4, function()
    local K, new, wrong = ZeD.ItemMarks, 0, 0
    for _, it in ipairs(S.fresh) do if K.state(S.p, it).new then new = new + 1 end end
    for _, it in ipairs(S.known) do if K.state(S.p, it).new then wrong = wrong + 1 end end
    -- (a guard, asked in to_see_in_game)
    Q.check(new == 300 and wrong == 0, "New marks: 300 things of a kind he never carried all show New in a crate, the nails he carries do not",
        new .. " of " .. #S.fresh .. " New, " .. wrong .. " of " .. #S.known .. " nails New")
end)
function H.marksBack()
    local K, mk = ZeD.ItemMarks, S.mk
    if not mk then return end
    K.key, K.record, ZeD.Settings.newMarksOn = mk.key, mk.record, mk.on
    S.p:getModData().ZeDHad = S.hadWas
    K.rev = K.rev + 1
    S.mk = nil
end
step(2, H.marksBack)
step(4, function() H.emptyCrate(S.A) end)

-- ===================================================================== 12. Reset this window with the columns open
part(4, "lists-3 Reset this window", function() S.padAs = nil end)
H.openTwo()
on(8, function() ZeD_Window.resetLayout("char", S.pn) end)
on(20, function()
    local cw, c = RT.cw(), H.cc()
    local z = H.zone(c, "hdr:name")
    S.y1, S.y2 = c._itemRenderYMap and c._itemRenderYMap[S.ones[1]], c._itemRenderYMap and c._itemRenderYMap[S.ones[2]]
    S.left = #(c._colStates or {})
    if not H.need(#(cw._mcSelected or {}) == 0 and c._inventory == S.mainInv and z ~= nil and S.y1 and S.y2 and S.y1 < S.y2, "the one list of the main inventory after the reset, A to Z",
        #(cw._mcSelected or {}) .. " columns picked, heading " .. tostring(z ~= nil) .. ", " .. tostring(S.y1) .. " and " .. tostring(S.y2)) then return end
    H.press(c, z.x + ZeD.T.px(40), z.y + math.floor(z.h / 2))
end)
on(8, function()
    local c = H.cc()
    local y1, y2 = c._itemRenderYMap[S.ones[1]], c._itemRenderYMap[S.ones[2]]
    -- now: the columns' own state is left behind, and every press on the list goes to it: nothing sorts (not mended when this was written)
    Q.check(y1 ~= nil and y2 ~= nil and y1 > y2, "lists-3 after Reset this window with columns open the Name heading sorts the list",
        S.left .. " columns left behind; " .. H.name(S.ones[1]) .. " from " .. tostring(S.y1) .. " to " .. tostring(y1) .. ", " .. H.name(S.ones[2]) .. " from " .. tostring(S.y2) .. " to " .. tostring(y2))
end)
step(2, function()
    local cw, c = RT.cw(), H.cc()
    if not (cw and c) then return end
    if #(cw._mcSelected or {}) == 0 then c._colStates, c._selectedContainers = nil, nil end
    H.sortBy(c, "name")
end)

-- ===================================================================== 13. the pair opened six times at a scale the old width drifted at
-- a UI scale near his own where 36 units come out three or six tenths over a whole pixel, small enough that the usual width fits
function H.driftScale()
    local root = ZeD.Scale.root()
    local k = ZeD.T.scale / root
    local sw = ZeD.screenOf(RT.ww())
    for i = 0, 80 do
        local r = root * (1 - i * 0.005)
        local s = r * k
        local over = 36 * s - math.floor(36 * s)
        if ((over > 0.3 and over < 0.45) or (over > 0.55 and over < 0.7)) and 934 * s + 4 <= math.floor(sw / 2) then return r end
    end
    return nil
end
part(4, "c43-B1", function()
    local r = H.driftScale()
    if not H.need(r ~= nil, "a UI scale the old width drifted at", "from " .. tostring(ZeD.Scale.root()) .. " down") then return end
    S.scaleSet, S.scaleWas = true, ZeD.Scale.override
    ZeD.Scale.override = r
    ZeD.Scale.refresh()
    ZeD.Scale.applyRootNow()
    S.sizes = {}
end)
function H.pairDrawn()
    local cw, ww = RT.cw(), RT.ww()
    return RT.isOpen() and cw ~= nil and ww ~= nil and ZeD_WorldWindow.isOpen(S.pn) and cw._mainContent ~= nil and ww._mainContent ~= nil
        and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0
end
onWait(40, 900, H.pairDrawn, function(ok) H.need(ok, "both windows back at that scale") end)
for i = 1, 6 do
    on(20, function() RT.pairShut() end)
    on(10, function() RT.pairOpen() end)
    onWait(30, 600, H.pairDrawn, function(ok)
        if not H.need(ok, "the pair open again, time " .. i) then return end
        local cw, ww = RT.cw(), RT.ww()
        S.sizes[i] = { cw:getWidth(), cw:getX(), ww:getWidth(), ww:getX() }
    end)
end
on(2, function()
    local t, same = {}, { true, true, true, true }
    for j = 1, 4 do
        local line = {}
        for i = 1, 6 do
            line[i] = tostring(S.sizes[i][j])
            if S.sizes[i][j] ~= S.sizes[1][j] then same[j] = false end
        end
        t[j] = table.concat(line, " ")
    end
    local px36 = 36 * ZeD.T.scale
    local at = string.format("scale %.4f, 36 units %.2f px; ", ZeD.T.scale, px36)
    -- before: the width was rounded once at the opening and in three parts after it, so it crept a pixel on every opening
    Q.check(same[3] and same[4], "c43-B1 the World window has the same width and place on each of six openings", at .. "widths " .. t[3] .. "; x " .. t[4])
    Q.check(same[1] and same[2], "c43-B1 the Character window has the same width and place on each of six openings", at .. "widths " .. t[1] .. "; x " .. t[2])
end)

-- ===================================================================== the put-back: each step on its own, so an error in one leaves the rest to run
Q.mark()
Q.step(2, function() S.padAs = nil; H.count(false); H.halvesBack() end)
Q.step(1, function() H.marksBack() end)
Q.step(1, function() if S.multiWas then IR.renderMultiColumnContent = S.multiWas; S.multiWas = nil end end)
Q.step(1, function()
    if not S.started then return end
    H.padOff()
    D.setLockedMode((S.lockWas == "kbm" or S.lockWas == "gamepad") and S.lockWas or nil)
    ZEDQA_FRESH_STOPS = S.freshWas
end)
Q.step(1, function() H.equipBack() end)
Q.step(2, function()
    if not S.scaleSet then return end
    S.scaleSet = nil
    ZeD.Scale.override = S.scaleWas
    ZeD.Scale.refresh()
    ZeD.Scale.applyRootNow()
end)
Q.step(60, function() if not RT.isOpen() then RT.pairOpen() end end)   -- (stopped between a shut and an open)
Q.waitFor(30, 900, H.pairDrawn, function() end)
Q.step(30, function()
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do if w then H.clear(w) end end
    if RT.cw() then ZeD_CharacterWindow.closeColumns(RT.cw()) end
    if RT.ww() then ZeD_WorldWindow.closeColumns(RT.ww()) end
end)
-- the hands before the bags go, the things, the crates
Q.step(2, function()
    if not S.started then return end
    ISTimedActionQueue.clear(S.p)
    S.p:setPrimaryHandItem(S.hands[1])
    S.p:setSecondaryHandItem(S.hands[2])
    S.p:setTimedActionInstantCheat(S.instWas)
end)
Q.step(2, function()
    local gone = S.made
    S.made = {}
    for _, it in ipairs(gone) do H.take(it) end
end)
Q.step(2, function() for _, k in ipairs(S.crates) do H.crateAway(k) end end)
-- the windows: their places, then what the layout does not hold
Q.step(2, function() if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_lists") end end)
Q.step(2, function()
    local st = S.p:getModData().ZeD_GridViews
    for k, v in pairs(S.grid) do
        if st and v == NIL then st[k] = nil elseif st then st[k] = v end
    end
end)
Q.step(2, function()
    local cw, ww = RT.cw(), RT.ww()
    for _, l in ipairs(S.lists or {}) do
        if l.c == H.cc() or l.c == H.wc() then
            l.c._sortCol, l.c._sortAsc, l.c._expandedStacks, l.c._collapsedGroups = l.sort, l.asc, l.open, l.shut or {}
        end
    end
    if cw and S.modeWas then cw._containerSortMode, cw._containerOrder, cw._containerTimer = S.modeWas, nil, 30 end
    if cw and S.accC then cw._accentKey = S.accC; ZeD.Settings.syncWindowAccent(cw) end
    if ww and S.accW then ww._accentKey = S.accW; ZeD.Settings.syncWindowAccent(ww) end
end)
Q.step(4, function()
    if S.tabC and S.tabC ~= "loot" then RT.charTab(S.tabC) end
    if S.tabW and S.tabW ~= "loot" then RT.worldTab(S.tabW) end
    if S.worldWas and H.wc() and H.wc()._inventory ~= S.worldWas then ZeD_WorldWindow.selectContainer(S.worldWas, 60, S.pn) end
end)
Q.step(10, function()
    if ZeD.ItemMarks and S.mainOwn then S.p:getModData().ZeDHad = S.hadWas; ZeD.ItemMarks.rev = ZeD.ItemMarks.rev + 1 end
    if S.started and S.pairWas == false then RT.pairShut() end
    if S.mainOwn then
        Q.check(H.inN(S.mainOwn, S.mainInv) == #S.mainOwn and H.size(S.mainInv) == #S.mainOwn, "put back: the character holds his own things and nothing of the test",
            H.inN(S.mainOwn, S.mainInv) .. " of his " .. #S.mainOwn .. ", " .. H.size(S.mainInv) .. " in all")
    end
end)
Q.start()
