-- ZeDUI/tools/qa/drag_card_289_sim.lua  (Dec 5 2026, punch list 289)
-- A drag never opens a blank drawer. Runs ZeD_CharacterWindow's own press helpers (notePress, undoPress,
-- forgetPress, cut from the file) on plain picks tables, and reads both windows' handlers for the rule's pieces:
--   * a card open on A, a press on B that becomes a drag: after the drop the picks are A again (the card stays A)
--   * no card, a press on B that becomes a drag: after the drop nothing is picked (no card opens)
--   * a press on B that stays a click: B stays picked (its card opens on the release)
--   * a column's picks (several containers shown): the column the press changed gets its picks back, and the list's
--     own picks table points where it did before the press
--   * a press left from before never holds back the next press (each press clears it)
--   * both windows: a plain press on a new row waits for the release, the drag's start no longer hides the card,
--     a drop outside the list updates the card, a cancelled drag puts the picks back
--   * punch list 290 (the director, Dec 5 2026, "Number 1"): a right press that cancels a drag only cancels it; the
--     first right release within 1.5 s is eaten by the lists, the item menu and the world menu, once
-- Run: lua.exe ZeDUI/tools/qa/drag_card_289_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local CW = slurp("42/media/lua/client/ZeD/ZeD_CharacterWindow.lua")
local WW = slurp("42/media/lua/client/ZeD/ZeD_WorldWindow.lua")

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

ZeD_CharacterWindow = {}
for _, h in ipairs({ "function ZeD_CharacterWindow.notePress(", "function ZeD_CharacterWindow.undoPress(",
                      "function ZeD_CharacterWindow.forgetPress(" }) do
    assert(loadstring(cut(CW, h)))()
end
local CWm = ZeD_CharacterWindow

local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end

-- the windows' plain press on a row not picked (the handlers' own order)
local function press(content, item, cs)
    content._pressUndo = nil
    local sel = cs and cs.selectedItems or content._selectedItems
    CWm.notePress(content, sel, cs)
    for k in pairs(sel) do sel[k] = nil end
    sel[item] = true
    if cs then cs.lastClickedItem = item else content._lastClickedItem = item end
    if cs then content._selectedItems = sel; content._lastClickedItem = cs.lastClickedItem end
end

-- 1. a card open on A, B dragged
do
    local A, B = {}, {}
    local c = { _selectedItems = { [A] = true }, _lastClickedItem = A }
    press(c, B)
    ok(c._selectedItems[B] and count(c._selectedItems) == 1, "1: the press picks B")
    CWm.undoPress(c)
    ok(c._selectedItems[A] and count(c._selectedItems) == 1, "1: after the drag A is picked again")
    ok(c._lastClickedItem == A, "1: A is the last clicked again")
    ok(c._pressUndo == nil, "1: the note is gone")
end

-- 2. no card, B dragged
do
    local B = {}
    local c = { _selectedItems = {} }
    press(c, B)
    CWm.undoPress(c)
    ok(count(c._selectedItems) == 0, "2: nothing picked after the drag")
    ok(c._lastClickedItem == nil, "2: no last clicked")
end

-- 3. a click
do
    local A, B = {}, {}
    local c = { _selectedItems = { [A] = true }, _lastClickedItem = A }
    press(c, B)
    CWm.forgetPress(c)
    CWm.undoPress(c)   -- (nothing to undo once forgotten)
    ok(c._selectedItems[B] and count(c._selectedItems) == 1, "3: B stays picked after a click")
end

-- 4. columns: the card's A in the list's own picks, B pressed in column 2
do
    local A, B = {}, {}
    local main = { [A] = true }
    local col2 = { selectedItems = {}, lastClickedItem = nil }
    local c = { _selectedItems = main, _lastClickedItem = A, _colStates = { { selectedItems = main }, col2 } }
    press(c, B, col2)
    ok(c._selectedItems == col2.selectedItems, "4: the press points the list's picks at column 2")
    CWm.undoPress(c)
    ok(c._selectedItems == main and main[A], "4: after the drag the list's picks are column 1's again, A in them")
    ok(count(col2.selectedItems) == 0 and col2.lastClickedItem == nil, "4: column 2 has nothing picked again")
    ok(c._lastClickedItem == A, "4: A is the last clicked again")
end

-- 5. a note left over never holds back the next press: both handlers clear it first
for name, src in pairs({ char = CW, world = WW }) do
    local a = src:find("local screenX, screenY = getMouseX(), getMouseY()", 1, true)
    local seg = a and src:sub(a, a + 200) or ""
    ok(seg:find("self._pressUndo = nil", 1, true) ~= nil, "5: " .. name .. " clears a leftover note on a press")
end

-- 6. both windows' handlers
local function body(src, head)
    local a = assert(src:find(head, 1, true), head)
    local b = src:find("\n    content%.on", a + #head) or #src
    return src:sub(a, b)
end
for name, src in pairs({ char = CW, world = WW }) do
    local down = body(src, "    content.onMouseDown = function(self, x, y)")
    ok(down:find("notePress(self, sel, colCs)", 1, true) ~= nil, "6: " .. name .. " notes a plain press")
    ok(down:find("not self._deferredSelect and not self._pressUndo", 1, true) ~= nil,
        "6: " .. name .. " waits for the release before the card")
    local move = body(src, "    content.onMouseMove = function(self, dx, dy)")
    ok(move:find("win._drawerItem = nil", 1, true) == nil, "6: " .. name .. " no longer hides the card on the drag")
    local up = body(src, "    content.onMouseUp = function(self, x, y)")
    ok(up:find("undoPress(self)", 1, true) ~= nil and up:find("forgetPress(self)", 1, true) ~= nil,
        "6: " .. name .. " release: undo after a drag, forget after a click")
    local u1 = up:find("undoPress(self)", 1, true)
    local l1 = up:find("letGoOfDragged(self, items", 1, true)
    ok(u1 and l1 and u1 < l1, "6: " .. name .. " picks come back before the dragged rows are let go")
    local out = body(src, "    content.onMouseUpOutside = function(self, x, y)")
    ok(out:find("undoPress(self)", 1, true) ~= nil, "6: " .. name .. " outside: picks come back")
    local _, n = out:gsub("updateDrawer%(", "")
    ok(n >= 3, "6: " .. name .. " outside: the card follows the picks after a drop (" .. n .. " calls)")
    local rd = body(src, "    content.onRightMouseDown = function(self, x, y)")
    ok(rd:find("undoPress(self)", 1, true) ~= nil, "6: " .. name .. " a cancelled drag puts the picks back")
    local rdo = body(src, "    content.onRightMouseDownOutside = function(self, x, y)")
    ok(rdo:find("undoPress(self)", 1, true) ~= nil, "6: " .. name .. " a cancelled drag (outside) puts the picks back")
end

-- 7. punch 290: the cancel press's release right-clicks nothing
do
    ZeD = {}
    local now = 1000
    getTimestampMs = function() return now end
    Events = { OnTick = { Add = function() end, Remove = function() end } }
    isMouseButtonDown = function() return true end
    for _, h in ipairs({ "function ZeD_CharacterWindow.eatRightRelease(", "function ZeD_CharacterWindow.rightReleaseEaten(",
                          "function ZeD_CharacterWindow.watchRightRelease(" }) do
        assert(loadstring(cut(CW, h)))()
    end
    ok(CWm.rightReleaseEaten() == false, "7: no mark, a right release is not eaten")
    CWm.eatRightRelease(); now = now + 300
    ok(CWm.rightReleaseEaten() == true, "7: the release after a cancel is eaten")
    ok(CWm.rightReleaseEaten() == false, "7: only once")
    CWm.eatRightRelease(); now = now + 2000
    ok(CWm.rightReleaseEaten() == false, "7: a mark older than 1.5 s eats nothing")
    for name, src in pairs({ char = CW, world = WW }) do
        local rd = body(src, "    content.onRightMouseDown = function(self, x, y)")
        local rdo = body(src, "    content.onRightMouseDownOutside = function(self, x, y)")
        local ru = body(src, "    content.onRightMouseUp = function(self, x, y)")
        ok(rd:find("eatRightRelease()", 1, true) and rdo:find("eatRightRelease()", 1, true),
            "7: " .. name .. " both cancelling presses leave the mark")
        local e = ru:find("rightReleaseEaten()", 1, true)
        local m = ru:find("createMenu(", 1, true)
        ok(e and m and e < m, "7: " .. name .. " the release checks the mark before any menu")
    end
    local CM = slurp("42/media/lua/client/ZeD/Overrides/ContextMenu.lua")
    local _, n = CM:gsub("_dragCancelEats%(player, menu%) then return menu end", "")
    ok(n == 2, "7: the world menu and the item menu both shut for the cancel press (" .. n .. ")")

    -- 8. QA's look (Dec 5 2026): the game's world-menu caller shows the menu again at once; it stays shut till the
    -- next tick, then the menu is itself again. And the mark goes once the button has been up a few ticks.
    local ticks = {}
    Events = { OnTick = {
        Add = function(f) ticks[f] = true end,
        Remove = function(f) ticks[f] = nil end,
    } }
    local function tick() local fs = {}; for f in pairs(ticks) do fs[#fs + 1] = f end; for _, f in ipairs(fs) do f() end end
    local function nticks() local c = 0; for _ in pairs(ticks) do c = c + 1 end; return c end
    local eats = assert(loadstring("local _isGamepadActive = function() return false end\n"
        .. cut(CM, "local function _dragCancelEats(") .. "\nreturn _dragCancelEats"))()
    local Menu = {}; Menu.__index = Menu
    function Menu:setVisible(v) self.visible = v end
    function Menu:hideAndChildren() self.visible = false end
    local menu = setmetatable({ visible = true }, Menu)
    ZeD._dragCancelRight = now
    ok(eats(0, menu) == true and menu.visible == false, "8: the cancel's menu is hidden")
    menu:setVisible(true)   -- (the game's caller)
    ok(menu.visible == false, "8: the game's setVisible(true) right after does not show it")
    menu:setVisible(false)
    ok(menu.visible == false, "8: a hide still hides")
    tick()
    ok(rawget(menu, "setVisible") == nil and nticks() == 0, "8: the next tick gives the menu its own setVisible back")
    menu:setVisible(true)
    ok(menu.visible == true, "8: the next real menu shows")

    local down = true
    isMouseButtonDown = function(b) return b == 1 and down end
    ticks = {}
    for _, h in ipairs({ "function ZeD_CharacterWindow.eatRightRelease(", "function ZeD_CharacterWindow.watchRightRelease(" }) do
        assert(loadstring(cut(CW, h)))()
    end
    CWm._watchingRelease = nil   -- (section 7 ran with a stub tick)
    CWm.eatRightRelease()
    tick(); tick(); tick(); tick()
    ok(ZeD._dragCancelRight ~= nil, "8: the mark stays while the right button is held")
    down = false
    tick(); tick()
    ok(ZeD._dragCancelRight ~= nil, "8: and for the release's own ticks")
    tick()
    ok(ZeD._dragCancelRight == nil and nticks() == 0, "8: then it goes (nothing read it), and the watch stops")
    CWm.eatRightRelease(); CWm.eatRightRelease()
    ok(nticks() == 1, "8: one watch at a time")
    ZeD._dragCancelRight = nil; tick()
    ok(nticks() == 0, "8: a mark eaten by a release stops the watch")
end

print(("drag_card_289_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
