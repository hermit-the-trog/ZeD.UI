-- ZeDUI/tools/qa/column_picks_sim.lua  (Dec 23 2026, Build, punch 346): lists side by side, the mouse and the controller by
-- turns. Every column's picks are its own, whichever input is used. No game running: both windows' real mouse handlers, their
-- right-click's rows, the controller's row stops (their builders), the renderer's marks, column dispatcher and one-column
-- list and the picked line are cut from the files and run on stand-ins, frame by frame.
--   KEEP     picked in the right list, then in the left: a press on the controller changes neither, nor do both hands after;
--            a click whose press and release fall between two redraws leaves its row as the one a Shift-click runs from
--   ALL      what reads the picks after it: the foot's marked rows, the picked line, X, a drag, the right-click's menu
--   CARD     A opens a row's card and the row is picked in its own list; the card goes with the focus, one list to another,
--            but takes no picks the mouse made; A on it is its menu; B on the list lets go of all
--   ENTER    the controller's first touch of a window the keyboard opened (a stick will do) lights the list's first row
--            (FocusManager's own ensureEntry): the card the mouse opened and its pick stay till the focus is moved
--   MARKS    held A marks in each list, a painted run, an open stack's heading; the row a Shift-click runs from is the list's own
--   CLEAR    the window letting go of the picks (an object's card) lets go of the list the panel was on
--   CLOSE    the left list closed again (the window's own toggle): its picks go with it, the list left keeps its own
--   STACK    a closed stack picked whole (held A, the right-click's menu), then a Ctrl-click on its row: all of it let go
--   ONE      one column left, and the one list without columns
-- The files as they were: PICKS_BASE, a folder with the older 42/media/lua in it; without it today's alone.
-- What it can't show: where a D-pad press lands (FocusManager), the drawn rows, the foot's buttons themselves.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/column_picks_sim.lua
-- It prints FAIL lines and a last line "column_picks_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]column_picks_sim%.lua$", "")
local BASE = os.getenv("PICKS_BASE")
local CL = "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(root, rel)
    local f = io.open(root .. CL .. rel, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src:find(from, 1, true)
    local b = a and src:find(to, a + #from, true)
    if not b then error("not found: " .. from .. " .. " .. to) end
    return src:sub(a, b - 1)
end
local function fn(src, from) return cut(src, from, "\nend\n") .. "\nend\n" end

local TREES = {}
for _, root in ipairs({ BASE and (BASE .. "/") or false, ROOT }) do
    if root then
        local t = { root = root, old = BASE ~= nil and root ~= ROOT }
        t.IR, t.CW, t.WW = readFile(root, "InventoryRenderer.lua"), readFile(root, "ZeD_CharacterWindow.lua"), readFile(root, "ZeD_WorldWindow.lua")
        t.FM = readFile(root, "Input/FocusManager.lua")
        if t.IR and t.CW and t.WW and t.FM then TREES[#TREES + 1] = t end
    end
end
check("today's files are there", TREES[#TREES] ~= nil and not TREES[#TREES].old)
if not BASE then print("  (no PICKS_BASE: today's files alone)") end
do
    -- the drawer's rule as the stand-in below has it
    local t = TREES[#TREES]
    check("the Character window's card rule is the stand-in's", t.CW:find("if count == 1 and not contentPanel._padMarks then", 1, true) ~= nil
        and t.CW:find("if count == 0 then contentPanel._padMarks = nil end", 1, true) ~= nil)
    check("the World window's too", t.WW:find("if count == 1 and not content._padMarks then", 1, true) ~= nil
        and t.WW:find("if count == 0 then content._padMarks = nil end", 1, true) ~= nil)
    check("A on a container's picture names the list it shows as the columns close",
        select(2, t.CW:gsub("exitMultiContainer%(w, c, el%.containerIdx%)", "")) == 2 and select(2, t.WW:gsub("exitWorldMC%(w, c, el%.containerIdx%)", "")) == 2)
end

-- run(tree, window) in both windows: bad on the older files, good today. same: one value on both
local function fault(name, run, bad, good)
    for _, t in ipairs(TREES) do
        for _, side in ipairs({ "char", "world" }) do
            local want = good
            if t.old then want = bad end
            local ok, v = pcall(run, t, side)
            check((t.old and "as it was: " or "") .. name .. " [" .. side .. "]", ok and v == want, "got " .. tostring(v) .. ", want " .. tostring(want))
        end
    end
end
local function same(name, run, v) fault(name, run, v, v) end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local NOW = 1766400000000
local MX, MY, CTRL, SHIFT, PAD = -1, -1, false, false, false
getTimestampMs = function() return NOW end
getMouseX = function() return MX end
getMouseY = function() return MY end
isCtrlKeyDown = function() return CTRL end
isShiftKeyDown = function() return SHIFT end
getText = function(k) return k end
local PLAYER = { getPlayerNum = function() return 0 end, getInventory = function() return nil end }
getSpecificPlayer = function() return PLAYER end
local function noop() end
local function none() return {} end
local function no() return false end

local W, H, ROW = 440, 300, 20

-- a container: rows of { name, how many }
local function box(key, mine, rows)
    local inv = { key = key, rows = {}, stacks = {}, isInCharacterInventory = function() return mine end }
    function inv:getCapacityWeight() return 1 end
    for i, r in ipairs(rows) do
        local items = {}
        for k = 1, r[2] or 1 do
            items[k] = { name = r[1], getUnequippedWeight = function() return 1 end, getContainer = function() return inv end, getName = function() return r[1] end }
        end
        inv.rows[i] = items[1]
        inv[r[1]] = items[1]
        inv.stacks[items[1]] = { key = r[1], count = #items, items = items, rep = items[1] }
    end
    return inv
end

local IR_COLS = { "local function makeColState(", "local function rebuildColStates(", "local function syncColStates(",
    "local function renderMultiColumnContent(", "local function getColumnAtX(", "function ZeD.InventoryRenderer.renderItemList(" }
local WINDOWS = {
    char  = { src = "CW", mc = "_buildCharacterMCColumnFocusables = function(win, slot, old)", main = "_buildInvRowFocusables = function(win, old)",
              menu = "local function _rmbMenuItems(", exit = "local function exitMultiContainer(", toggle = "local function mcToggleContainer(" },
    world = { src = "WW", mc = "_buildWorldMCColumnFocusables = function(win, slot)", main = "_buildWorldInvRowFocusables = function(win)",
              menu = "local function _worldRmbMenuItems(", exit = "exitWorldMC = function(", toggle = "mcToggleWorldContainer = function(" },
}

local function list(t, side)
    local V = WINDOWS[side]
    local src = t[V.src]
    CTRL, SHIFT, PAD = false, false, false
    local L = {}
    local mine = side == "char"
    local left = box("left", mine, { { "book" }, { "cup" }, { "pen" }, { "rag", 6 } })
    local right = box("right", mine, { { "axe" }, { "belt" }, { "coat" }, { "nail", 4 } })
    L.left, L.right = left, right

    ZeD = {
        T = setmetatable({ px = function(n) return n end, stripH = 20, rowH = ROW, sp = {} }, { __index = function() return {} end }),
        tr = function(k) return k end, playerNumOf = function() return 0 end,
        Atoms = { loadText = function() return "" end }, ContainerGates = { status = function() return nil end },
        Molecules = { ScrollbarState = { new = function() return { hitY = noop, handleMouseUp = noop, setScrollPos = noop } end } },
        GridLayout = { active = function() return nil end, padButtons = noop },
        Input = { Focus = { markOffscreen = noop, focusPrimarySoon = noop } },
        ContainerControls = { moveToOther = function(_, items) L.moved = items; return true end },
        InventoryRenderer = {},
    }
    local R = ZeD.InventoryRenderer
    R.containerKey = function(inv) return inv.key end
    R.isGridKey, R.rowClick, R.doubleClick, R.takeOthers = no, no, no, no
    R.capacityOf = function() return 10 end
    R.shownCount = function(_, inv) return #inv.rows end
    R.dragItems = function(_, items) return items end
    R.catElements, R.toggleElements = none, none
    ISInventoryPaneContextMenu = { createMenu = function(_, _, items) L.menu = items end }

    -- one column's list: its rows, an open stack's heading (what renderItemList leaves behind)
    local function renderItemList(self)
        local inv, x, w = self._inventory, self._renderXOffset or 0, self._renderW or W
        local flat, ys, heads, y = {}, {}, {}, ROW
        for _, it in ipairs(inv.rows) do
            local s = inv.stacks[it]
            local open = s.count > 1 and self._expandedStacks[s.key]
            if open then heads[#heads + 1] = s; ys["stackhead:" .. s.key] = y; y = y + ROW end
            for _, one in ipairs(open and s.items or { it }) do
                flat[#flat + 1], ys[one] = one, y
                self:addHitZone(one, x, y, w - 12, ROW)
                y = y + ROW
            end
        end
        self._flatItems, self._invRowItems, self._stacks, self._openHeads, self._itemRenderYMap = flat, flat, inv.stacks, heads, ys
        self.drawn[inv] = {}
        for _, it in ipairs(flat) do if self._selectedItems[it] then self.drawn[inv][#self.drawn[inv] + 1] = it.name end end
    end
    local parts = {}
    for i, p in ipairs(IR_COLS) do parts[i] = fn(t.IR, p) end
    -- (newer parts of the renderer the columns and the stops call, where the tree has them)
    for _, p in ipairs({ "function ZeD.InventoryRenderer.mainSpan(", "local function keepPlaces(" }) do
        if t.IR:find(p, 1, true) then table.insert(parts, 1, fn(t.IR, p)) end
    end
    local render, getColumnAtX, rebuild = assert(loadstring("local renderItemList, cuesOn = ...\nlocal containerKey = ZeD.InventoryRenderer.containerKey\n"
        .. "local function filterFrame() end\nlocal function filterEnd() end\nlocal function renderXferStrip() end\nlocal function renderContainerBar() end\n"
        .. "local function getXferW() return 20 end\nlocal MIN_COL_W, CONTAINER_BAR_H = 100, 20\n"
        .. table.concat(parts) .. cut(t.IR, "local function padSel(w, el)", "-- (Nov 16 2026, punch list 256) A category's heading as a controller stop")
        .. "return renderMultiColumnContent, getColumnAtX, rebuildColStates\n", "renderer"))(renderItemList, function() return PAD end)

    local content = { _playerObj = PLAYER, _inventory = right, _selectedItems = {}, _sortCol = "name", _sortAsc = true, _barH = 0,
        _collapsedGroups = {}, _expandedStacks = {}, zones = {}, drawn = {}, setCapture = noop }
    content._scroll = ZeD.Molecules.ScrollbarState:new()
    content._drag = { isPending = function(s) return s.pending == true end, isActive = function(s) return s.active == true end,
        beginPending = function(s, items) s.items, s.pending = items, true end, cancel = function(s) s.pending, s.active = false, false end,
        complete = function(s) s.pending, s.active = false, false; return s.items end }
    function content:getWidth() return W end
    function content:getHeight() return H end
    function content:getMouseX() return MX end
    function content:getMouseY() return MY end
    function content:clearHitZones() self.zones = {} end
    function content:addHitZone(id, x, y, w, h) self.zones[#self.zones + 1] = { id = id, x = x, y = y, w = w, h = h } end
    function content:hitZoneAt(x, y)
        for i = #self.zones, 1, -1 do
            local z = self.zones[i]
            if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z end
        end
        return nil
    end
    -- (the left list a bag or a crate beside the window's own list, which is the last column)
    local win = { _mainContent = content, _playerObj = PLAYER, _activeTab = "loot", _mainVisible = true, _mcSelected = { 2 },
        _containers = { { inventory = right, name = "right" }, { inventory = left, name = "left" } } }
    content._containers, content._selectedContainers = win._containers, { 2, 1 }
    rebuild(content)
    L.win, L.content = win, content

    ZeD_CharacterWindow, ZeD_WorldWindow = {}, { getWindow = function() return side == "world" and win or nil end }
    for _, h in ipairs({ "function ZeD_CharacterWindow.letGoOfDragged(", "function ZeD_CharacterWindow.notePress(",
                         "function ZeD_CharacterWindow.undoPress(", "function ZeD_CharacterWindow.forgetPress(" }) do
        assert(loadstring(fn(t.CW, h)))()
    end
    local function updateDrawer()   -- (the windows' own rule: checked at the top)
        local n, one = 0, nil
        for it in pairs(content._selectedItems) do n = n + 1; one = it end
        if n == 0 then content._padMarks = nil end
        local card = n == 1 and not content._padMarks
        win._drawerItem, win._drawerMode = card and one or nil, card and "item" or nil
    end
    win._updateDrawer = updateDrawer
    assert(loadstring("local win, content, getColumnAtX, updateDrawer = ...\n"
        .. "local function countSelected(s) local n = 0; for _ in pairs(s) do n = n + 1 end; return n end\n"
        .. "local function handleDrop() end\nlocal function tryStripDrop() return false end\nlocal function tryFloorTransfer() return false end\n"
        .. "local " .. fn(t.IR, "function findIndex(flatItems, item)")
        .. cut(src, "    content.zedSelectAll = function(self)", "    content.onRightMouseDown = function"), "handlers"))(win, content, getColumnAtX, updateDrawer)
    assert(loadfile(t.root .. CL .. "InventoryPicked.lua"))()
    local buildMC, buildMain, menuItems = assert(loadstring("local mc, main, _\nlocal " .. V.mc:match("^(%S+)") .. ", " .. V.main:match("^(%S+)") .. "\n"
        .. fn(src, V.mc) .. fn(src, V.main) .. fn(src, V.menu)
        .. "return " .. V.mc:match("^(%S+)") .. ", " .. V.main:match("^(%S+)") .. ", " .. V.menu:match("function (%S+)%($"), "builders"))()

    function L.frame(n)
        for _ = 1, n or 1 do
            NOW = NOW + 16
            if content._colStates and #content._colStates > 1 then render(content)
            else content:clearHitZones(); R.renderItemList(content) end
        end
    end
    -- THE MOUSE (its use puts the controller's marks out)
    local function at(it) for _, z in ipairs(content.zones) do if z.id == it then return z.x + 5, z.y + 5 end end error("no row " .. tostring(it and it.name)) end
    function L.down(it) MX, MY = at(it); PAD = false; content.onMouseDown(content, MX, MY); L.frame(2) end
    function L.up() content.onMouseUp(content, MX, MY); L.frame(2) end
    function L.click(it) L.down(it); L.up() end
    -- (the interface draws less often than the game hears the mouse: a quick tap is over before the next redraw)
    function L.tap(it) MX, MY = at(it); PAD = false; content.onMouseDown(content, MX, MY); L.up() end
    function L.ctrl(...) CTRL = true; for _, it in ipairs({ ... }) do L.click(it) end; CTRL = false end
    function L.shift(it) SHIFT = true; L.click(it); SHIFT = false end
    function L.mouse() PAD = false; L.frame(3) end
    -- the rows a right click on it opens the menu for
    function L.rmb(it)
        MX, MY = at(it); PAD = false; L.frame()
        local i, cs = getColumnAtX(content, MX)
        local items = menuItems(content, MX, MY, i, cs)
        L.frame()
        return #items
    end
    -- THE CONTROLLER: a press that reaches the window (its focus shows), then what the stop for a row does
    function L.pad() PAD = true; L.frame(2) end
    function L.stop(it)
        local own = it.getContainer and it:getContainer() or it.inv
        local cols = content._colStates and #content._colStates > 1
        for _, e in ipairs((cols and own == left) and buildMC(win, 1) or buildMain(win)) do
            if e.item == it or (it.head and e.stackKey == it.head) then return e end
        end
        error("no stop " .. tostring(it.name or it.head))
    end
    local function press(what)
        return function(it)
            L.pad()
            local el = L.stop(it)
            el[what](win, el, win._gpPaint)
            L.frame(2)
        end
    end
    L.focus, L.a, L.holdA, L.paint, L.x, L.b = press("onFocus"), press("onActivate"), press("onHoldActivate"), press("onPaint"), press("onContextMenu"), press("onCancel")
    -- the columns closed. The left list's picture Ctrl-clicked, or A held on it: the window's own toggle. show: A on the
    -- picture of the list to show alone, what the strip's stop does (its call is checked at the top)
    function L.close(show)
        win._activeContainer, win._anchorRightEdge, win.setWidth, win.setX = 1, 0, noop, noop
        ZeD.NearbyLoot = { on = no }
        ZeD.Halves = { showList = noop }   -- (the width: window_width_keep_sim)
        local exit, toggle = assert(loadstring("local TAB_STRIP_W, CONTAINER_STRIP_W, ACTION_TAB_STRIP_W, exitWorldMC, mcToggleWorldContainer, _syncRingZonesToActiveTab, _syncWorldRingZones = 0, 0, 0\n"
            .. "local function getMcCapacity() return 2 end\nlocal function getR() return {} end\n"
            .. fn(src, V.exit) .. fn(src, V.toggle) .. "return " .. V.exit:gsub("^local function ", ""):match("^%w+") .. ", " .. V.toggle:gsub("^local function ", ""):match("^%w+") .. "\n", "toggle"))()
        if show then exit(win, content, show); win._activeContainer = show else toggle(win, content, 2) end
        content._inventory = win._containers[win._activeContainer].inventory
        content.drawn = {}
        L.frame(8)
    end
    -- the first touch: the window's rows made, its focus still to land (win._focusPendingEntry, as the windows open)
    function L.enter()
        local ring = { { zone = "main", focusable = true, elements = buildMain(win) } }
        if content._colStates and #content._colStates > 1 then ring[2] = { zone = "mc1", focusable = true, elements = buildMC(win, 1) } end
        win._focusRing, win._focusIdx, win._focusEntryZone, win._focusPendingEntry = ring, 1, "main", true
        assert(loadstring("local Focus, _fresh = {}, function() end\n"
            .. "local function _resolveZoneIdx(w, name) for i, z in ipairs(w._focusRing) do if z.zone == name then return i end end end\n"
            .. "local function _clampIdx(i, els) return math.max(1, math.min(i or 1, #els)) end\n"
            .. "local function _fireCb(_, f, w, e) if f then f(w, e) end end\n"
            .. fn(t.FM, "local function _focusLive(w)") .. fn(t.FM, "function Focus.ensureEntry(w)") .. "return Focus.ensureEntry\n", "focus"))()(win)
        L.pad()
        return win._gpFocusedRowItem
    end
    -- what is lit in each list and the card: "left|right|card"
    function L.look()
        return table.concat(content.drawn[left] or {}, "+") .. "|" .. table.concat(content.drawn[right] or {}, "+") .. "|" .. (win._drawerItem and win._drawerItem.name or "")
    end
    function L.count() local _, n = ZeD.InventoryPicked.gather(content, content._colStates, PLAYER); return n end
    L.frame(2)
    return L, left, right
end

-- ---------------------------------------------------------------------------
print("-- KEEP")
-- ---------------------------------------------------------------------------
fault("KEEP: one picked right, one left, a press on the controller, back to the mouse: both stay", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book)
    L.pad(); L.mouse()
    return L.look()
end, "book||book", "book|axe|book")
fault("KEEP: while the controller is in use too", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book)
    L.pad()
    return L.look()
end, "book||book", "book|axe|book")
same("KEEP: the other way round", function(t, side)
    local L, l, r = list(t, side)
    L.click(l.book); L.click(r.axe)
    L.pad(); L.mouse()
    return L.look()
end, "book|axe|axe")
fault("KEEP: several in each, by turns", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.belt); L.ctrl(l.book, l.cup)
    L.pad(); L.mouse(); L.pad(); L.mouse()
    return L.look()
end, "book+cup||", "book+cup|axe+belt|")
fault("KEEP: several picked left, a press, then a click right: the left ones stay", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(l.book, l.cup)
    L.pad()
    L.click(r.axe)
    return L.look()
end, "|axe|axe", "book+cup|axe|axe")
fault("KEEP: a press gives the last list no picks of the left one's", function(t, side)
    local L, l = list(t, side)
    L.ctrl(l.book, l.cup)
    L.pad()
    local n = 0
    for _ in pairs(L.content._colStates[2].selectedItems) do n = n + 1 end
    return n
end, 2, 0)
same("KEEP: the mouse alone, both ways", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.belt); L.click(l.book); L.click(r.coat); L.click(l.cup)
    return L.look()
end, "cup|coat|cup")
same("KEEP: a second click on the one picked lets go of it, there alone", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book); L.click(l.book)
    return L.look()
end, "|axe|")

same("KEEP: a tap left on one of two, back from the right list: a Shift-click runs from it", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(l.book, l.pen); L.click(r.axe)
    L.tap(l.book); L.shift(l.cup)
    return L.look()
end, "book+cup|axe|")
fault("KEEP: and right, back from the left", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.coat); L.click(l.book)
    L.tap(r.axe); L.shift(r.belt)
    return L.look()
end, "book|axe+belt+coat|", "book|axe+belt|")

-- ---------------------------------------------------------------------------
print("-- ALL")
-- ---------------------------------------------------------------------------
-- axe and nail (four) right, book and rag (six) left, then a press on the controller
local function twoAndTwo(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.nail); L.ctrl(l.book, l.rag)
    L.pad()
    return L, l, r
end
fault("ALL: the foot's marked rows: all four, their things: twelve", function(t, side)
    local L = twoAndTwo(t, side)
    return ZeD.InventoryRenderer.padMarkCountOf(L.content) .. "/" .. #ZeD.InventoryRenderer.padMarkedAll(L.content)
end, "2/7", "4/12")
fault("ALL: the picked line counts them all", function(t, side) return (twoAndTwo(t, side)).count() end, 7, 12)
fault("ALL: X moves them all, and nothing is picked after", function(t, side)
    local L, l = twoAndTwo(t, side)
    L.x(l.cup)
    return #L.moved .. "/" .. L.look()
end, "7/||", "12/||")
fault("ALL: a drag from the right list takes its two rows", function(t, side)
    local L, _, r = twoAndTwo(t, side)
    L.down(r.nail)
    local n = #L.content._drag.items
    L.up()
    return n
end, 1, 2)
fault("ALL: its right-click's menu is for both, the stack whole", function(t, side)
    local L, _, r = twoAndTwo(t, side)
    return L.rmb(r.axe)
end, 1, 5)
same("ALL: and the left list's for its own", function(t, side)
    local L, l = twoAndTwo(t, side)
    return L.rmb(l.book)
end, 7)
same("ALL: B lets go of every list's", function(t, side)
    local L, _, r = twoAndTwo(t, side)
    L.b(r.belt)
    return L.look() .. L.count()
end, "||0")

-- ---------------------------------------------------------------------------
print("-- CARD")
-- ---------------------------------------------------------------------------
fault("CARD: A on a left row: its card, and the row is lit in its own list", function(t, side)
    local L, l = list(t, side)
    L.a(l.book)
    return L.look()
end, "||book", "book||book")
same("CARD: A on a right row", function(t, side)
    local L, _, r = list(t, side)
    L.a(r.axe)
    return L.look()
end, "|axe|axe")
same("CARD: after a click left, A on a right row lights it there, and lets go of every list's marks as before", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.belt); L.click(l.book)
    L.a(r.coat)
    return L.look()
end, "|coat|coat")
fault("CARD: the controller's card left, then a click right: the left row stays, as by the mouse", function(t, side)
    local L, l, r = list(t, side)
    L.a(l.book); L.mouse(); L.click(r.axe)
    return L.look()
end, "|axe|axe", "book|axe|axe")
fault("CARD: A on the open card's row is the menu for that row", function(t, side)
    local L, l = list(t, side)
    L.a(l.book); L.a(l.book)
    return #L.menu .. L.menu[1].name .. L.look()
end, "1book||book", "1bookbook||book")
fault("CARD: it goes with the focus down the left list", function(t, side)
    local L, l = list(t, side)
    L.a(l.book); L.focus(l.cup)
    return L.look()
end, "||cup", "cup||cup")
fault("CARD: from the left list into the right one, and back", function(t, side)
    local L, l, r = list(t, side)
    L.a(l.book); L.focus(r.axe)
    local over = L.look()
    L.focus(l.pen)
    return over .. " " .. L.look()
end, "|axe|axe ||pen", "|axe|axe pen||pen")
fault("CARD: down the left list with one picked right by the mouse: that one stays", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book)
    L.focus(l.cup)
    local with = L.look()
    L.mouse()
    return with .. " " .. L.look()
end, "cup||cup cup||cup", "cup|axe|cup cup|axe|cup")
fault("CARD: into the right list, where one is picked by the mouse: both stay, and the card", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book)
    L.focus(r.coat)
    L.mouse()
    return L.look()
end, "|coat|coat", "book|axe|book")
same("CARD: no card open: the focus picks nothing", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.belt)
    L.focus(l.cup); L.focus(r.coat)
    return L.look()
end, "|axe+belt|")

-- ---------------------------------------------------------------------------
print("-- ENTER")
-- ---------------------------------------------------------------------------
fault("ENTER: one picked left by the mouse: it stays, and its card", function(t, side)
    local L, l, r = list(t, side)
    L.click(l.book)
    local on = L.enter()
    L.mouse()
    return L.look() .. (on == r.axe and " on the first row" or "")
end, "|axe|axe on the first row", "book||book on the first row")
fault("ENTER: one picked in each: both stay", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.coat); L.click(l.book)
    L.enter(); L.mouse()
    return L.look()
end, "|axe|axe", "book|coat|book")
fault("ENTER: one list, no columns: the row picked stays", function(t, side)
    local L, _, r = list(t, side)
    L.content._colStates, L.content._selectedContainers, L.win._mcSelected = nil, nil, {}
    L.frame(2)
    L.click(r.coat)
    L.enter(); L.mouse()
    return L.look()
end, "|axe|axe", "|coat|coat")
same("ENTER: then the card goes with the focus as before", function(t, side)
    local L, _, r = list(t, side)
    L.click(r.coat)
    L.enter(); L.focus(r.belt)
    return L.look()
end, "|belt|belt")

-- ---------------------------------------------------------------------------
print("-- MARKS")
-- ---------------------------------------------------------------------------
same("MARKS: held A in each list: each its own, no card", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(l.book); L.holdA(r.axe); L.holdA(l.cup)
    return L.look() .. L.count()
end, "book+cup|axe|3")
same("MARKS: held A again takes the mark off", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(l.book); L.holdA(r.axe); L.holdA(l.book)
    return L.look() .. L.count()
end, "|axe|1")
same("MARKS: after a click left, held A on a right row marks it there", function(t, side)
    local L, l, r = list(t, side)
    L.click(l.book)
    L.holdA(r.axe); L.mouse()
    return L.look() .. L.count()
end, "book|axe|2")
fault("MARKS: beside one picked right by the mouse", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.belt); L.click(l.book)
    L.holdA(l.cup); L.holdA(r.axe); L.mouse()
    return L.look() .. L.count()
end, "book+cup|axe|3", "book+cup|axe+belt|4")
same("MARKS: a painted run stays in the list it began in", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(l.book); L.paint(l.cup); L.paint(r.axe); L.paint(l.pen)
    return L.look()
end, "book+cup+pen||")
same("MARKS: an open stack's heading marks its six", function(t, side)
    local L, l = list(t, side)
    L.a(l.rag)   -- (a closed stack in his own bags opens on A; the World's opens its menu)
    L.content._colStates[1].expandedStacks = { rag = true }
    L.frame(2)
    L.holdA({ head = "rag", inv = l })
    return L.count() .. (L.win._drawerItem and "card" or "")
end, "6")
fault("MARKS: a Shift-click right after marks left runs from the right list's own last row", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe)
    L.holdA(l.cup)
    L.shift(r.coat)
    return L.look()
end, "cup|axe|", "cup|axe+belt+coat|")
fault("MARKS: and one in the left list from the row marked there", function(t, side)
    local L, l = list(t, side)
    L.holdA(l.book)
    L.shift(l.pen)
    return L.look()
end, "pen||pen", "book+cup+pen||")
fault("MARKS: and from an open stack's heading marked there: the pen and its six", function(t, side)
    local L, l = list(t, side)
    L.content._colStates[1].expandedStacks = { rag = true }
    L.frame(2)
    L.holdA({ head = "rag", inv = l })
    L.shift(l.pen)
    return L.count()
end, 1, 7)

-- ---------------------------------------------------------------------------
print("-- CLEAR")
-- ---------------------------------------------------------------------------
local function clear(L) L.content._selectedItems, L.content._lastClickedItem = {}, nil; L.win._updateDrawer(); L.frame(2) end
fault("CLEAR: an object's card over a left row's: the left list lets go, the right keeps its own", function(t, side)
    local L, l, r = list(t, side)
    L.click(r.axe); L.click(l.book)
    clear(L)
    return L.look()
end, "book||", "|axe|")
same("CLEAR: over a right row's: the right list lets go", function(t, side)
    local L, l, r = list(t, side)
    L.click(l.book); L.click(r.axe)
    clear(L)
    return L.look()
end, "book||")
same("CLEAR: over the controller's card on a left row: nothing is picked", function(t, side)
    local L, l = list(t, side)
    L.a(l.book)
    clear(L)
    return L.look() .. L.count()
end, "||0")

same("CLEAR: and a Shift-click after it is a plain one there", function(t, side)
    local L, _, r = list(t, side)
    L.click(r.axe)
    clear(L)
    L.shift(r.coat)
    return L.look()
end, "|coat|coat")

-- ---------------------------------------------------------------------------
print("-- CLOSE")
-- ---------------------------------------------------------------------------
same("CLOSE: two marked right by the controller, one left: the right two stay marked", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(r.axe); L.holdA(r.belt); L.holdA(l.book)
    L.close()
    return L.look() .. " " .. ZeD.InventoryRenderer.padMarkCountOf(L.content)
end, "|axe+belt| 2")
fault("CLOSE: by the mouse, a card open on the left one: the right two stay, and the card", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(r.axe, r.belt); L.click(l.book)
    L.close()
    return L.look() .. " " .. ZeD.InventoryRenderer.padMarkCountOf(L.content)
end, "||book 1", "|axe+belt|book 2")
same("CLOSE: A on the right list's picture: its two marks stay", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(r.axe); L.holdA(r.belt); L.holdA(l.book)
    L.close(1)
    return L.look()
end, "|axe+belt|")
fault("CLOSE: A on the left one's: its two stay", function(t, side)
    local L, l, r = list(t, side)
    L.holdA(l.book); L.holdA(l.cup); L.holdA(r.axe)
    L.close(2)
    return L.look()
end, "||", "book+cup||")
same("CLOSE: nothing picked right: the card on the left one's thing stays, as before", function(t, side)
    local L, l = list(t, side)
    L.click(l.book)
    L.close()
    return L.look()
end, "||book")

-- ---------------------------------------------------------------------------
print("-- STACK")
-- ---------------------------------------------------------------------------
fault("STACK: A held on a closed stack of four, then a Ctrl-click on it: none of it picked, the other list as it was", function(t, side)
    local L, l, r = list(t, side)
    L.click(l.book); L.holdA(r.nail)
    local n = L.count()
    L.ctrl(r.nail)
    return n .. " " .. L.count() .. " " .. L.look()
end, "5 4 book||", "5 1 book||")
fault("STACK: no columns: the same", function(t, side)
    local L, _, r = list(t, side)
    L.content._colStates, L.content._selectedContainers, L.win._mcSelected = nil, nil, {}
    L.frame(2)
    L.holdA(r.nail); L.ctrl(r.nail)
    return L.count()
end, 3, 0)
same("STACK: a Ctrl-click picks a closed stack and lets it go, and one thing of its own", function(t, side)
    local L, _, r = list(t, side)
    L.ctrl(r.nail, r.axe)
    local n = L.count()
    L.ctrl(r.nail)
    return n .. " " .. L.count() .. " " .. L.look()
end, "5 1 |axe|")

-- ---------------------------------------------------------------------------
print("-- ONE")
-- ---------------------------------------------------------------------------
local function left1(L)   -- (the window's own list taken off beside the left one)
    L.win._mainVisible = false
    L.content._selectedContainers, L.content._inventory = { 2 }, L.left
    L.content._colStates = { L.content._colStates[1] }
    L.frame(3)
end
same("ONE: the left column alone keeps its picks through a press", function(t, side)
    local L, l, r = list(t, side)
    L.ctrl(l.book, l.cup); L.click(r.axe)
    left1(L)
    L.pad(); L.mouse()
    return table.concat(L.content.drawn[l], "+")
end, "book+cup")
same("ONE: no columns: a click, A on another row, the focus on, B on the marks", function(t, side)
    local L, _, r = list(t, side)
    L.content._colStates, L.content._selectedContainers, L.win._mcSelected = nil, nil, {}
    L.frame(2)
    L.click(r.axe)
    local s = L.look()
    L.focus(r.belt); s = s .. " " .. L.look()
    L.a(r.coat); s = s .. " " .. L.look()
    L.holdA(r.axe); s = s .. " " .. L.look()
    L.b(r.axe); return s .. " " .. L.look()
end, "|axe|axe |belt|belt |coat|coat |axe+coat| ||")

print(string.format("column_picks_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
