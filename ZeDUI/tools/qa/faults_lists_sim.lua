-- ZeDUI/tools/qa/faults_lists_sim.lua  (Dec 22 2026, Build): the lists' faults of QA's hunt (briefs c06, c08, c09, c24
-- and N8), each shown on the files as they were and gone in today's, with the ordinary case beside it. No game running:
-- the real handlers, column dispatcher, picked line, grid layout and halves are cut from the files (or loaded whole) and
-- run on stand-ins. A click is pressed on one frame and let go on a later one, as a player's is.
--   TAKE     c09-B2: two containers under one key (stacked crates, two bodies on a square) side by side: Take all at the
--            foot of a column, by the mouse or the pad, takes from that column; a container no longer shown is not taken
--   SORT     c09-B1: a click on the last column's sort heading holds; so does the pad's L3 on it, the single list's sort
--            carried into the columns, and a click on another column's
--   PICKS    c09-B3, B4: a click in one column leaves the last column's picks; the card reads the clicked row; the
--            picked line counts a closed stack's every thing in either column, and a pad's row; the pad keeps its one table;
--            rows sent on by the arrow between columns are picked no more
--   ONE      one column left of several (main taken off beside it), drawn by the one list: a heading, a stack's arrow and the
--            bar act on it, its sort and its picks are its own; opened from the one list it keeps that list's sort
--   BARS     c24-B1, B2: a scroll bar let go outside the list lets go; each column's thumb drags its own list
--   STRIP    c24-B3: a bag dragged on a strip sorted by weight or type stays where it was put
--   YKEY     c24-B5: a prompt a player's own layout puts on Y runs; the game's inventory and loot do not
--   EQUIP    c06-S1: a press or a right click on the pinned heading reaches no row under it; in the view all as before;
--            the list's dividers take no press while the doll shows
--   GRID     c08-B1, B4: a thing flicked off an add-on's grid and let go at once is no drop on it; on it, still one; the
--            pad's ghost is asked about again when the layout is made anew, and not on every frame
--   ROLL     N8: a click or a rest on a window over a rolled half's bar leaves it rolled; on the bar itself it comes back
-- The files as they were: FAULTS_BASE, else ../base; without them today's alone.
-- What it can't show: the engine's own picking (isMouseOver, which panel hears a release).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_lists_sim.lua
-- It prints FAIL lines and a last line "faults_lists_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_lists_sim%.lua$", "")
local BASE = (os.getenv("FAULTS_BASE") or (ROOT .. "../base")) .. "/"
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
for i, root in ipairs({ BASE, ROOT }) do
    local t = { root = root, old = i == 1 }
    t.IR, t.CW, t.ET = readFile(root, "InventoryRenderer.lua"), readFile(root, "ZeD_CharacterWindow.lua"), readFile(root, "EquipmentTab.lua")
    t.MO = readFile(root, "Molecules.lua")
    if t.IR and t.CW and t.ET and t.MO then TREES[#TREES + 1] = t
    elseif t.old then print("  (no files to compare with at " .. BASE .. ": today's alone)") end
end
check("today's files are there", TREES[#TREES] ~= nil and not TREES[#TREES].old)

-- run(tree) gives a value: bad on the old file (the fault), good today. same: the one value on both (the ordinary case)
local function fault(name, run, bad, good)
    for _, t in ipairs(TREES) do
        local want = good
        if t.old then want = bad end
        local v = run(t)
        check((t.old and "as it was: " or "") .. name, v == want, "got " .. tostring(v) .. ", want " .. tostring(want))
    end
end
local function same(name, run, v) fault(name, run, v, v) end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local NOW = 1766400000000
getTimestampMs = function() return NOW end
local MX, MY, DOWN, CTRL = -1, -1, false, false
getMouseX = function() return MX end
getMouseY = function() return MY end
isMouseButtonDown = function(b) return b == 0 and DOWN end
isCtrlKeyDown = function() return CTRL end
isShiftKeyDown = function() return false end
isGamePaused = function() return false end
getText = function(k) return k end
require = function() end
JoypadState = { players = {} }
Keyboard, Joypad = { KEY_R = 19 }, { AButton = 0, BButton = 1, XButton = 2 }
Events = setmetatable({}, { __index = function() return { Add = function() end } end })
local PLAYER = { getPlayerNum = function() return 0 end, isAiming = function() return false end, getInventory = function(s) return s.inv end }
getSpecificPlayer = function() return PLAYER end
local COLOR = { r = 0, g = 0, b = 0, a = 1 }
local function px(n) return n end

local function freshZeD()
    ZeD = {
        T = setmetatable({ px = px, stripH = 20, titleBarH = 26, buttonH = 16, closeBoxSz = 14, borderW = 1,
                           sp = { scrollbarW = 12, sm = 4, md = 8 } }, { __index = function() return COLOR end }),
        TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 6 end, getFontHeight = function() return 12 end },
        tr = function(k) return k end, playerNumOf = function() return 0 end, uiSound = function() end,
        Help = { set = function() end }, Surface = { fill = function() end }, Focus = { mark = function() end },
        Atoms = { drawDividerH = function() end, frame = function() end, drawStatusDot = function() end, loadText = function() return "" end,
                  mouseIn = function(p, x, y, w, h) local a, b = p:getMouseX(), p:getMouseY(); return a >= x and a < x + w and b >= y and b < y + h end },
        ContainerGates = { status = function() return nil end },
        InventoryRenderer = {},
    }
end

-- ---------------------------------------------------------------------------
-- THE LIST: two columns side by side, the window's own handlers
-- ---------------------------------------------------------------------------
-- a drag's state (Molecules' DragState, what the handlers ask of it)
local function dragState()
    return { beginPending = function(s, items) s.items, s.pending, s.active = items, true, false end,
             isPending = function(s) return s.pending == true end, isActive = function(s) return s.active == true end,
             checkThreshold = function() return false end, updateGhostPos = function() end,
             cancel = function(s) s.pending, s.active = false, false end,
             complete = function(s) s.pending, s.active = false, false; return s.items end }
end
-- a container: rows of { name, weight, how many }; key: its container key
local function box(key, rows)
    local inv = { key = key, rows = {}, stacks = {} }
    for i, r in ipairs(rows) do
        local items = {}
        for k = 1, r[3] or 1 do
            items[k] = { name = r[1], wt = r[2], getUnequippedWeight = function() return r[2] end, getContainer = function() return inv end }
        end
        inv.rows[i] = items[1]
        inv.stacks[items[1]] = { key = r[1], count = #items, items = items, rep = items[1] }
    end
    function inv:getCapacityWeight() return 1 end
    return inv
end
local W, H, ROW, FOOT = 440, 200, 20, 30

-- what the renderer's cut pieces name from their file
local ENV = "local containerKey = ZeD.InventoryRenderer.containerKey\nlocal function gpFocusedToggle() return nil end\n"
    .. "local function filterElement(el) end\nlocal function filterFrame() end\nlocal function filterEnd() end\n"
    .. "local function renderXferStrip() end\nlocal function renderContainerBar() end\nlocal function getXferW() return 20 end\n"
    .. "local MIN_COL_W, CONTAINER_BAR_H = 100, 20\nlocal _footOpts = {}\nlocal renderItemList = ...\n"
local IR_PARTS = { "function ZeD.InventoryRenderer.onViewZone(", "function ZeD.InventoryRenderer.lootAllOf(",
    "function ZeD.InventoryRenderer.toggleElements(", "function ZeD.InventoryRenderer.drawColumnFoot(", "local function makeColState(",
    "local function rebuildColStates(", "local function syncColStates(", "local function renderMultiColumnContent(", "local function getColumnAtX(" }

local function list(t, boxes)
    freshZeD()
    local L = { taken = nil, tree = t }
    local R = ZeD.InventoryRenderer
    R.containerKey = function(inv) return inv.key end
    R.isGridKey = function() return false end
    R.capacityOf = function() return 10 end
    R.shownCount = function(_, inv) return #inv.rows end
    R.rowClick, R.doubleClick, R.takeOthers = function() return false end, function() return false end, function() return false end
    R.dragItems = function(_, items) return items end
    ZeD.ContainerControls = { PAD_X = 10, lootAllLabel = function() return "Take all" end, headLootEnabled = function() return true end,
        otherInventory = function() return "his bag" end, lootAllFrom = function(_, src) L.taken = src end }
    ZeD.InvFilter = { act = function() end }
    ZeD.Molecules = { buttonW = function() return 60 end,
        drawButton = function(p, x, y, w, h, _, _, _, _, o) p:addHitZone(o.id, x, y, w, h) end }
    ZeD_ScrollbarState = nil
    assert(loadstring(cut(t.MO, "ZeD_ScrollbarState = {}\n", "function ZeD_ScrollbarState:handleMouseWheel(")))()

    local parts = {}
    for i, p in ipairs(IR_PARTS) do parts[i] = fn(t.IR, p) end
    -- (the windows' one list: once the plain draw by another name)
    local ONE = "function ZeD.InventoryRenderer.renderItemList("
    parts[#parts + 1] = t.IR:find(ONE, 1, true) and fn(t.IR, ONE) or "ZeD.InventoryRenderer.renderItemList = renderItemList\n"
    local code = "local function cuesOn() return JoypadState.players[1] ~= nil end\n" .. ENV .. table.concat(parts) .. "ZeD.InventoryRenderer.getColumnAtX = getColumnAtX\n"
        .. "return renderMultiColumnContent, getColumnAtX, rebuildColStates\n"

    -- one column's list: its rows by its sort, a heading of two sorts, a foot, a bar (what renderItemList leaves behind)
    local function renderItemList(self)
        local inv, x, w = self._inventory, self._renderXOffset, self._renderW or W
        self._ccH = FOOT
        self._gv = { key = inv.key, toggles = {}, on = false }
        local flat = {}
        for i, it in ipairs(inv.rows) do flat[i] = it end
        local col, up = self._sortCol, self._sortAsc
        table.sort(flat, function(a, b)
            local p, q = a.name, b.name
            if col == "wt" then p, q = a.wt, b.wt end
            if up then return p < q end
            return p > q
        end)
        self._flatItems, self._stacks = flat, inv.stacks
        self:addHitZone("hdr:name", x, 0, w / 2, ROW)
        self:addHitZone("hdr:wt", x + w / 2, 0, w / 2 - 12, ROW)
        for i, it in ipairs(flat) do self:addHitZone(it, x, i * ROW, w - 12, ROW) end
        local sb = self._scroll
        sb.x, sb.y, sb.height, sb.visible, sb.barSizeRatio = x + w - 12, ROW, H - ROW - FOOT, true, 0.25
        self.drawn[inv] = {}
        for _, it in ipairs(flat) do if self._selectedItems[it] then self.drawn[inv][it] = true end end
        ZeD.InventoryRenderer.drawColumnFoot(self, self._gv, x, w)
        self._viewToggleRects = self._gv.toggles
    end
    ZeD.Molecules.ScrollbarState = ZeD_ScrollbarState
    local render, getColumnAtX, rebuild = assert(loadstring(code, "renderer"))(renderItemList)
    L.rebuild = rebuild

    local content = { _playerObj = PLAYER, _inventory = boxes[1], _selectedItems = {}, _sortCol = "name", _sortAsc = true, _barH = 0,
        _drag = dragState(), _collapsedGroups = {}, _expandedStacks = {}, zones = {}, drawn = {} }
    function content:getWidth() return W end
    function content:getHeight() return H end
    function content:getMouseX() return MX end
    function content:getMouseY() return MY end
    function content:getAbsoluteX() return 0 end
    function content:setCapture() end
    function content:clearHitZones() self.zones = {} end
    function content:addHitZone(id, x, y, w, h) self.zones[#self.zones + 1] = { id = id, x = x, y = y, w = w, h = h } end
    function content:hitZoneAt(x, y)
        for i = #self.zones, 1, -1 do
            local z = self.zones[i]
            if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z end
        end
        return nil
    end
    content._scroll = ZeD_ScrollbarState:new()
    local win = { _mainContent = content, _playerObj = PLAYER, _mcSelected = { 2 }, _containers = {} }
    for i, b in ipairs(boxes) do win._containers[i] = { inventory = b, name = "c" .. i } end
    content._containers, content._selectedContainers = win._containers, {}
    for i = 1, #boxes do content._selectedContainers[i] = i end

    -- the window's own handlers
    ZeD_CharacterWindow = {}
    for _, h in ipairs({ "function ZeD_CharacterWindow.letGoOfDragged(", "function ZeD_CharacterWindow.notePress(",
                         "function ZeD_CharacterWindow.undoPress(", "function ZeD_CharacterWindow.forgetPress(" }) do
        assert(loadstring(fn(t.CW, h)))()
    end
    local function updateDrawer(c)   -- (the card: the one picked row)
        local n, one = 0, nil
        for it in pairs(c._selectedItems) do n = n + 1; one = it end
        L.card = (n == 1 and not c._padMarks) and one or nil
    end
    assert(loadstring("local win, content, getColumnAtX, updateDrawer = ...\n"
        .. "local function countSelected(s) local n = 0; for _ in pairs(s) do n = n + 1 end; return n end\n"
        .. "local function findIndex() end\nlocal function handleDrop() end\n"
        .. cut(t.CW, "    content.zedSelectAll = function(self)", "    content.onRightMouseDown = function"), "handlers"))(win, content, getColumnAtX, updateDrawer)
    assert(loadfile(t.root .. CL .. "InventoryPicked.lua"))()

    L.win, L.content = win, content
    function L.frame(n)
        for _ = 1, n or 1 do
            NOW = NOW + 16
            if L.lone then   -- (the window's own branch for one container)
                content._inventory = win._containers[L.lone].inventory
                content:clearHitZones()
                R.renderItemList(content)
            else render(content) end
        end
    end
    local function inside() return MX >= 0 and MX < W and MY >= 0 and MY < H end
    function L.down(x, y) MX, MY, DOWN = x, y, true; content.onMouseDown(content, x, y); L.frame(2) end
    function L.move(x, y)
        MX, MY = x, y
        if inside() then content.onMouseMove(content, 0, 0) else content.onMouseMoveOutside(content, 0, 0) end
        L.frame()
    end
    function L.up()
        DOWN = false
        if inside() then content.onMouseUp(content, MX, MY) else content.onMouseUpOutside(content, MX, MY) end
        L.frame(2)
    end
    function L.click(x, y) L.down(x, y); L.up() end
    -- the columns shown from now on, by their containers' places (a bag on the strip Ctrl-clicked: mcToggleContainer)
    function L.show(...) L.lone = nil; content._selectedContainers = { ... }; rebuild(content); L.frame(3) end
    -- one container left as a column, main hidden: the window draws the one list
    function L.one(i) L.lone = i; content._selectedContainers = { i }; rebuild(content); L.frame(3) end
    function L.cs(i) return content._colStates[i] end
    -- where the row of a thing is drawn; a zone of column i
    function L.row(it) for _, z in ipairs(content.zones) do if z.id == it then return z.x + 5, z.y + 5 end end end
    function L.zone(i, id)
        local cs = L.cs(i)
        for _, z in ipairs(content.zones) do if z.id == id and z.x >= cs.renderX and z.x < cs.renderX + cs.renderW then return z.x + 5, z.y + 5 end end
    end
    function L.order(i) local s = ""; for _, it in ipairs(L.cs(i).flatItems) do s = s .. it.name end; return s end
    function L.marks(i) local n = 0; for _ in pairs(content.drawn[boxes[i]]) do n = n + 1 end; return n end
    function L.picked() local _, n = ZeD.InventoryPicked.gather(content, content._colStates, PLAYER); return n end
    L.frame(2)
    return L
end

-- ---------------------------------------------------------------------------
print("-- TAKE (c09-B2)")
-- ---------------------------------------------------------------------------
do
    local function crates() return box("obj:10,20,0:crate", { { "a", 1 } }), box("obj:10,20,0:crate", { { "b", 1 } }) end
    local function take(i, how)
        return function(t)
            local a, b = crates()
            local L = list(t, { a, b })
            if how == "mouse" then L.click(L.zone(i, "view:lootall:" .. a.key))
            else
                local el
                for _, e in ipairs(ZeD.InventoryRenderer.toggleElements(L.cs(i).viewToggleRects)) do if e.view == "lootall" then el = e end end
                MX, MY = 5, 5   -- (the pointer left over the first column: the pad's press is not its)
                el.onActivate(L.win, el)
            end
            return L.taken == a and "left" or L.taken == b and "right" or "nothing"
        end
    end
    fault("TAKE: the right crate's button takes from the right crate", take(2, "mouse"), "left", "right")
    same("TAKE: the left crate's button takes from the left", take(1, "mouse"), "left")
    fault("TAKE: the pad's A on the right foot: the right crate", take(2, "pad"), "left", "right")
    same("TAKE: the pad's A on the left foot: the left crate", take(1, "pad"), "left")
    same("TAKE: two containers with keys of their own, the right button: the right one", function(t)
        local a, b = box("obj:1,1,0:crate", { { "a", 1 } }), box("obj:2,1,0:crate", { { "b", 1 } })
        local L = list(t, { a, b })
        L.click(L.zone(2, "view:lootall:" .. b.key))
        return L.taken == b
    end, true)
    -- (the pad's stop outlives its column: the container it holds is gone from the window)
    local a, b = crates()
    local L = list(TREES[#TREES], { a, b })
    ZeD.InventoryRenderer.lootAllOf(L.content, "obj:9,9,0:crate", box("obj:9,9,0:crate", {}))
    check("TAKE: a container that is no column any more is not taken from", L.taken == nil)
    ZeD.InventoryRenderer.lootAllOf(L.content, a.key, box("obj:9,9,0:crate", {}))
    check("TAKE: its key still names the column", L.taken == a)
    L.content._colStates, L.taken = nil, nil
    ZeD.InventoryRenderer.lootAllOf(L.content, a.key, nil)
    check("TAKE: one list: the list's own container", L.taken == L.content._inventory)
end

-- ---------------------------------------------------------------------------
print("-- SORT (c09-B1)")
-- ---------------------------------------------------------------------------
do
    local function two(t)
        return list(t, { box("k1", { { "a", 3 }, { "b", 2 }, { "c", 1 } }), box("k2", { { "a", 3 }, { "b", 2 }, { "c", 1 } }) })
    end
    local function orders(L) return L.order(1) .. "/" .. L.order(2) end
    local function sortBy(i, id, times)
        return function(t)
            local L = two(t)
            for _ = 1, times or 1 do L.click(L.zone(i, id)) end
            L.frame(5)
            return orders(L)
        end
    end
    fault("SORT: Weight over the last column sorts it", sortBy(2, "hdr:wt"), "abc/abc", "abc/cba")
    fault("SORT: a click on the sort it has turns it round", sortBy(2, "hdr:name"), "abc/abc", "abc/cba")
    same("SORT: Weight over the first column sorts that one", sortBy(1, "hdr:wt"), "cba/abc")
    same("SORT: twice, and it is turned round", sortBy(1, "hdr:wt", 2), "abc/abc")
    same("SORT: the pad's L3 on the last column (it writes the panel's own sort)", function(t)
        local L = two(t)
        L.content._sortCol = "wt"
        L.frame(3)
        return orders(L)
    end, "abc/cba")
    same("SORT: the single list's sort goes with it into new columns, though the columns before had the same", function(t)
        local L = two(t)
        L.content._sortCol = "wt"
        L.frame(2)
        L.content._colStates = nil   -- (the columns closed: exitMultiContainer; a bag Ctrl-clicked again)
        L.rebuild(L.content)
        L.frame(3)
        return orders(L)
    end, "abc/cba")
    fault("SORT: the last column closed, the one beside it keeps its own sort", function(t)
        local L = two(t)
        L.click(L.zone(1, "hdr:wt"))
        L.show(1)
        return L.order(1)
    end, "abc", "cba")
end

-- ---------------------------------------------------------------------------
print("-- PICKS (c09-B3, B4)")
-- ---------------------------------------------------------------------------
do
    local function setup(t)
        local bag = box("bag", { { "apple", 0.2, 6 }, { "book", 1 }, { "cup", 1 } })
        local main = box("main", { { "axe", 2 }, { "belt", 1 }, { "coat", 3 }, { "nail", 0.1, 4 } })
        return list(t, { bag, main }), bag, main
    end
    local function ctrl(L, ...)
        CTRL = true
        for _, it in ipairs({ ... }) do L.click(L.row(it)) end
        CTRL = false
    end
    fault("PICKS: three picked in the last column, a click in the bag: the three stay", function(t)
        local L, bag, main = setup(t)
        ctrl(L, main.rows[1], main.rows[2], main.rows[3])
        L.click(L.row(bag.rows[2]))
        return L.marks(2)
    end, 0, 3)
    fault("PICKS: the other way round the bag's three stay", function(t)
        local L, bag, main = setup(t)
        ctrl(L, bag.rows[1], bag.rows[2], bag.rows[3])
        L.click(L.row(main.rows[1]))
        return L.marks(1) .. "/" .. L.marks(2)
    end, "0/1", "3/1")
    same("PICKS: the click opens the clicked row's card, and a second click shuts it", function(t)
        local L, bag = setup(t)
        L.click(L.row(bag.rows[2]))
        local open = L.card == bag.rows[2]
        L.frame(20)
        L.click(L.row(bag.rows[2]))
        return open and L.card == nil and L.marks(1) == 0
    end, true)
    fault("PICKS: a click in the bag, then one in the last column: each keeps its own", function(t)
        local L, bag, main = setup(t)
        L.click(L.row(bag.rows[2]))
        L.click(L.row(main.rows[2]))
        return L.marks(1) .. "/" .. L.marks(2) .. "/" .. tostring(L.card == main.rows[2])
    end, "0/1/true", "1/1/true")
    fault("PICKS: a closed stack of six picked in the bag counts six", function(t)
        local L, bag = setup(t)
        L.click(L.row(bag.rows[1]))
        return L.picked()
    end, 1, 6)
    same("PICKS: a closed stack of four picked in the last column counts four", function(t)
        local L, _, main = setup(t)
        L.click(L.row(main.rows[4]))
        return L.picked()
    end, 4)
    same("PICKS: the stack open, its first row picked: one", function(t)
        local L, bag = setup(t)
        L.cs(1).expandedStacks = { apple = true }
        L.click(L.row(bag.rows[1]))
        return L.picked()
    end, 1)
    fault("PICKS: the pad's row of the bag, written into the panel's picks: its six", function(t)
        local L, bag = setup(t)
        JoypadState.players[1] = {}
        L.content._selectedItems[bag.rows[1]] = true
        L.frame(2)
        local n = L.picked()
        JoypadState.players[1] = nil
        return n
    end, 1, 6)
    -- the arrow between the columns sends the picked rows: their picks go with them, from either column
    local function sent(i)
        return function(t)
            local L, bag, main = setup(t)
            ctrl(L, (i == 1 and bag or main).rows[1], (i == 1 and bag or main).rows[2])
            L.content:addHitZone("xfer:" .. (3 - i), W / 2 - 5, 100, 10, 10)
            L.click(W / 2, 105)
            return L.picked()
        end
    end
    fault("PICKS: sent on from the last column, nothing is picked", sent(2), 2, 0)
    fault("PICKS: and from the bag", sent(1), 2, 0)
    -- (the World window's arrow gives the column a new table and leaves the panel on the old one)
    local function newTable(i)
        return function(t)
            local L, bag, main = setup(t)
            ctrl(L, main.rows[1])
            ctrl(L, (i == 1 and bag or main).rows[2], (i == 1 and bag or main).rows[3])
            L.cs(i).selectedItems = {}
            L.frame(3)
            return L.marks(1) .. "/" .. L.marks(2) .. "/" .. L.picked()
        end
    end
    fault("PICKS: the bag's sent on, the last column keeps its own", newTable(1), "0/0/2", "0/1/1")
    fault("PICKS: the last column's sent on, nothing is picked there", newTable(2), "0/3/3", "0/0/0")
    -- a column closed takes its own picks with it, not another's
    local function three(t)
        local boxes = { box("bag", { { "book", 1 }, { "cup", 1 } }), box("pouch", { { "key", 0.1 } }), box("main", { { "axe", 2 }, { "belt", 1 } }) }
        local L = list(t, boxes)
        ctrl(L, boxes[3].rows[1], boxes[3].rows[2])
        L.click(L.row(boxes[1].rows[1]))
        return L, boxes
    end
    fault("PICKS: the clicked column closed, the last one's two stay", function(t)
        local L = three(t)
        L.show(2, 3)
        return L.marks(3) .. "/" .. L.picked()
    end, "0/1", "2/2")
    fault("PICKS: and when its bag is gone from the list", function(t)
        local L, boxes = three(t)
        L.content._containers = { { inventory = boxes[2], name = "c2" }, { inventory = boxes[3], name = "c3" } }
        L.content._selectedContainers = { 1, 2 }
        L.frame(3)
        return L.marks(3) .. "/" .. L.picked()
    end, "0/1", "2/2")
    fault("PICKS: the last column closed, the one beside it keeps its own", function(t)
        local L, bag, main = setup(t)
        ctrl(L, bag.rows[2], bag.rows[3])
        L.click(L.row(main.rows[1]))
        L.show(1)
        return L.marks(1) .. "/" .. L.picked()
    end, "0/1", "2/2")
    -- the row a Shift-click runs from: the last one clicked
    fault("PICKS: two picked in the last column, then the first clicked alone: a Shift-click runs from it", function(t)
        local L, _, main = setup(t)
        ctrl(L, main.rows[1], main.rows[2])
        L.click(L.row(main.rows[1]))
        return L.cs(2).lastClickedItem == main.rows[1]
    end, false, true)
    same("PICKS: in the bag too", function(t)
        local L, bag = setup(t)
        ctrl(L, bag.rows[2], bag.rows[3])
        L.click(L.row(bag.rows[2]))
        return L.cs(1).lastClickedItem == bag.rows[2]
    end, true)
    same("PICKS: what the window puts on the panel is the last column's (its picks cleared for a card)", function(t)
        local L, _, main = setup(t)
        ctrl(L, main.rows[1], main.rows[2])
        L.content._selectedItems, L.content._lastClickedItem = {}, nil
        L.frame(3)
        return L.marks(2) .. "/" .. L.picked() .. "/" .. tostring(L.cs(2).lastClickedItem)
    end, "0/0/nil")
    -- the pad keeps one table: after a click in the bag, its row in the last column is drawn as picked there
    same("PICKS: with the pad the panel's table is the last column's", function(t)
        local L, bag, main = setup(t)
        L.click(L.row(bag.rows[2]))
        JoypadState.players[1] = {}
        local s = L.content._selectedItems
        for k in pairs(s) do s[k] = nil end
        s[main.rows[2]] = true
        L.frame(2)
        local m = L.marks(2)
        JoypadState.players[1] = nil
        return m
    end, 1)
end

-- ---------------------------------------------------------------------------
print("-- ONE (one column left of several)")
-- ---------------------------------------------------------------------------
do
    local function setup(t)
        local bag = box("bag", { { "a", 3, 6 }, { "b", 2 }, { "c", 1 } })
        local main = box("main", { { "a", 3 }, { "b", 2 }, { "c", 1 } })
        return list(t, { bag, main }), bag, main
    end
    local function names(L) local s = ""; for _, it in ipairs(L.content._flatItems) do s = s .. it.name end; return s end
    fault("ONE: a click on its heading turns its sort round", function(t)
        local L = setup(t)
        L.one(1)
        L.click(W / 2 - 30, 5)   -- (the name's, where the column stood)
        return names(L)
    end, "abc", "cba")
    fault("ONE: it keeps the sort it had as a column", function(t)
        local L = setup(t)
        L.click(L.zone(1, "hdr:wt"))
        L.one(1)
        return names(L)
    end, "abc", "cba")
    fault("ONE: a stack's arrow opens the stack the list draws", function(t)
        local L = setup(t)
        L.one(1)
        L.content:addHitZone("stack:a", 5, 25, 10, 10)
        L.down(8, 28)
        L.up()
        return L.content._expandedStacks.a == true
    end, false, true)
    fault("ONE: its bar takes the press", function(t)
        local L = setup(t)
        L.one(1)
        local sb = L.content._scroll
        L.down(sb.x + 3, sb.y + sb:getThumbY() + 2)
        local d = sb.dragging
        L.up()
        return d == true and not sb.dragging
    end, false, true)
    fault("ONE: what was picked in it as a column is still picked, though the last click was in main", function(t)
        local L, bag, main = setup(t)
        L.click(L.row(bag.rows[2]))
        L.click(L.row(main.rows[1]))
        L.one(1)
        return L.marks(1)
    end, 0, 1)
    same("ONE: a click picks its row and opens its card; main shown again, the bag keeps it", function(t)
        local L, bag = setup(t)
        L.one(1)
        L.click(L.row(bag.rows[2]))
        local a = L.marks(1) .. "/" .. tostring(L.card == bag.rows[2])
        L.show(1, 2)
        return a .. "/" .. L.marks(1) .. "/" .. L.marks(2)
    end, "1/true/1/0")
    same("ONE: opened from the one list, not from columns: that list's sort and its folds go with it", function(t)
        local L = setup(t)
        L.content._colStates, L.content._sortCol, L.content._sortAsc = nil, "wt", true
        local folds = { Food = true }
        L.content._collapsedGroups = folds
        L.one(1)
        return names(L) .. "/" .. tostring(L.content._collapsedGroups == folds)
    end, "cba/true")
    same("ONE: the pad's L3 (the panel's own sort) and its row", function(t)
        local L, bag = setup(t)
        L.one(1)
        JoypadState.players[1] = {}
        L.content._sortCol = "wt"
        L.content._selectedItems[bag.rows[2]] = true
        L.frame(2)
        JoypadState.players[1] = nil
        return names(L) .. "/" .. L.marks(1)
    end, "cba/1")
end

-- ---------------------------------------------------------------------------
print("-- BARS (c24-B1, B2)")
-- ---------------------------------------------------------------------------
do
    local function setup(t)
        local rows = {}
        for i = 1, 5 do rows[i] = { "r" .. i, i } end
        return list(t, { box("k1", rows), box("k2", rows) })
    end
    local function grab(L, i)
        local sb = L.cs(i).scroll
        L.down(sb.x + 3, sb.y + sb:getThumbY() + 2)
        return sb
    end
    local function dragged(i)
        return function(t)
            local L = setup(t)
            local sb = grab(L, i)
            L.move(MX, MY + 30)
            local other = L.cs(3 - i).scroll.scrollPos
            L.up()
            return sb.scrollPos > 0.1 and other == 0
        end
    end
    fault("BARS: the first column's thumb drags its list", dragged(1), false, true)
    same("BARS: the last column's too", dragged(2), true)
    -- let go over the bag strip, then back over the list with no button down: the list stands, its bar at rest
    local function out(i)
        return function(t)
            local L = setup(t)
            local sb = grab(L, i)
            L.move(MX, MY + 10)
            L.move(W + 15, MY)
            L.up()
            local was = sb.scrollPos
            L.move(sb.x + 3, MY + 40)
            return sb.dragging == false and sb.scrollPos == was and L.content._activeScroll == nil
        end
    end
    fault("BARS: let go over the bag strip, the bar lets go (the last column)", out(2), false, true)
    fault("BARS: and the first column's", out(1), false, true)
    fault("BARS: an arrow pressed and let go outside is up again", function(t)
        local L = setup(t)
        local sb = L.cs(2).scroll
        L.down(sb.x + 3, sb.y + 2)
        local was = sb.upPressed
        L.move(W + 15, MY)
        L.up()
        return was and not sb.upPressed
    end, false, true)
    same("BARS: let go inside, as ever", function(t)
        local L = setup(t)
        local sb = grab(L, 2)
        L.move(MX, MY + 30)
        L.up()
        local was = sb.scrollPos
        L.move(MX, MY - 20)
        return was > 0.1 and sb.scrollPos == was
    end, true)
end

-- ---------------------------------------------------------------------------
print("-- STRIP (c24-B3)")
-- ---------------------------------------------------------------------------
do
    local KG, NAMES = { 5, 1, 9, 4 }, { "main", "z", "y", "x" }
    local function strip(t, mode, from, to)
        freshZeD()
        ZeD.PageButtons = { keepOrder = function() end }
        local win = { _containers = {}, _activeTab = "loot", _containerOrder = { 1, 2, 3, 4 }, _containerSortMode = "dist" }
        for i = 1, 4 do win._containers[i] = { isMain = i == 1, name = NAMES[i], inventory = { getCapacityWeight = function() return KG[i] end } } end
        local s = { getMouseY = function() return MY end, setCapture = function() end }
        local shown
        ZeD_CharacterWindow = { _showAlone = function(_, _, idx) shown = idx end }
        assert(loadstring("local win, content, containerStrip = ...\nlocal function mcToggleContainer() end\nlocal TAB_STRIP_W, CONTAINER_STRIP_W = 1, 1\n"
            .. cut(t.CW, "    containerStrip.onMouseUp = function(self, x, y)", "    containerStrip.onMouseMoveOutside"), "strip"))(win, {}, s)
        local sort = assert(loadstring(fn(t.CW, "local function sortContainerOrder(") .. "return sortContainerOrder"))()
        -- the strip's draw: the sort at each half-second look, a new order or a new mode, then its buttons
        local function frame(look)
            local order, m = win._containerOrder, win._containerSortMode or "dist"
            if look or win._sortedOrder ~= order or win._sortedMode ~= m then
                win._sortedOrder, win._sortedMode = order, m
                sort(win._containers, order, m)
            end
            win._stripListEntries, win._stripBtnMidpoints = {}, {}
            for _, ci in ipairs(order) do
                if ci ~= 1 then
                    local n = #win._stripListEntries + 1
                    win._stripListEntries[n], win._stripBtnMidpoints[n] = ci, n * 36 - 18
                end
            end
        end
        frame(true)
        win._containerSortMode = mode
        frame(true)
        MY = from * 36 - 18
        win._stripDrag = { containerIdx = win._stripListEntries[from], startY = MY, active = false }
        frame()
        if to then MY = to * 36 - 30; s.onMouseMove(s, 0, 0); frame() end
        s.onMouseUp(s, 0, MY)
        frame()
        for _ = 1, 3 do frame(true) end
        if not to then return shown .. win._containerSortMode end
        return table.concat(win._stripListEntries, "")
    end
    fault("STRIP: by weight, the lightest dragged to the top stays", function(t) return strip(t, "wt", 3, 1) end, "342", "234")
    fault("STRIP: by type too", function(t) return strip(t, "type", 3, 1) end, "432", "243")
    same("STRIP: in the bags' own order, as ever", function(t) return strip(t, "dist", 3, 1) end, "423")
    same("STRIP: a plain click still shows the bag, the sort kept", function(t) return strip(t, "wt", 1) end, "3wt")
end

-- ---------------------------------------------------------------------------
print("-- YKEY (c24-B5)")
-- ---------------------------------------------------------------------------
do
    local function press(t, what, safe, ours)
        freshZeD()
        local ran = nil
        ISButtonPrompt = {}
        ISButtonPrompt.__index = ISButtonPrompt
        -- (the game's own: ISButtonPrompt.lua)
        function ISButtonPrompt:cmdShowInventory() ran = "inventory" end
        function ISButtonPrompt:cmdShowLoot() ran = "loot" end
        function ISButtonPrompt:onYPress()
            if self.yFunc then self:yFunc(self.yParams[1], self.yParams[2], self.yParams[3], self.yParams[4]) end
        end
        function ISButtonPrompt:setYPrompt(_, func, a, b, c, d) self.yFunc = func; self.yParams = { a, b, c, d } end
        ZeD.Safe = { on = function() return safe == true end }
        ZeD.windowsFor = function() return ours ~= false end
        assert(loadstring(cut(t.CW, "if ISButtonPrompt then\n", "\nend\n") .. "\nend\n"))()
        local bp = setmetatable({ player = 0 }, ISButtonPrompt)
        if what == "interact" then bp:setYPrompt("t", function(_, car) ran = car end, "the car")
        elseif what then bp:setYPrompt("t", ISButtonPrompt[what]) end
        bp:onYPress()
        return tostring(ran)
    end
    fault("YKEY: Interact put on Y runs, with what it was given", function(t) return press(t, "interact") end, "nil", "the car")
    same("YKEY: the game's inventory stays shut", function(t) return press(t, "cmdShowInventory") end, "nil")
    same("YKEY: and its loot", function(t) return press(t, "cmdShowLoot") end, "nil")
    same("YKEY: no prompt on Y: nothing", function(t) return press(t, nil) end, "nil")
    same("YKEY: in safe mode the game's own runs", function(t) return press(t, "cmdShowInventory", true) end, "inventory")
    same("YKEY: and for a split-screen player with the game's windows", function(t) return press(t, "cmdShowLoot", false, false) end, "loot")
end

-- ---------------------------------------------------------------------------
print("-- EQUIP (c06-S1)")
-- ---------------------------------------------------------------------------
do
    local function tab(t, o)
        freshZeD()
        local did = nil
        ZeD.Molecules = { DragState = { new = function() return dragState() end } }
        ZeD.EquipmentTab = { extClick = function() return false end, beltRowClick = function() did = "belt row"; return true end }
        assert(loadstring(cut(t.ET, "local function equipDrag(win)", "-- The click: the slot's item card") .. fn(t.ET, "function ZeD.EquipmentTab.pressSlot(")
            .. fn(t.ET, "function ZeD.EquipmentTab.emptyAt(")))()
        ZeD.JournalTab = { pageRightClick = function() return false end }
        ZeD.Belt = { rightMenu = function() did = "belt menu" end }
        ISInventoryPaneContextMenu = { createMenu = function() did = "menu" end }
        PLAYER.inv = { isInCharacterInventory = function() return true end }
        local win = { _activeTab = "equip", _drawerMode = "tab", _equipExpanded = {}, _equipListExpanded = true, _equipColWidths = { slot = 50 },
            _equipDollShown = o.doll or false, _equipDefenseZone = { x = 0, y = 0, w = 60, h = 30 } }
        if not o.noClip then win._equipRowClip = { y0 = 30, y1 = 200 } end
        -- one of each part at y: under the heading (5) or in the view (100)
        local y = o.y
        if o.part == "div" then
            win._equipDivZones = { { col = "slot", x = 100, y = y, w = 6, h = 20 } }
            -- (EquipmentTab.render: the list's headings, none while the doll or an empty Find result shows)
            win._equipGroupZones = (o.doll or o.none) and {} or { { id = "h", x = 0, y = 160, w = 200, h = 20 } }
        elseif o.part == "group" then win._equipGroupZones = { { id = "g", x = 0, y = y, w = 200, h = 20 } }
        elseif o.part == "belt" then win._equipBeltZones = { { i = 1, action = "attach", x = 0, y = y, w = 200, h = 20, item = {}, btn = { x = 90, y = y, w = 40, h = 20 } } }
        elseif o.part == "slot" then win._equipSlotZones = { { type = "hat", item = {}, x = 0, y = y, w = 200, h = 20 } }
        elseif o.part == "empty" then win._equipListEmpty = { { type = "hat", x = 0, y = y, w = 200, h = 20 } } end
        local self = { setCapture = function() end, getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end }
        local down = assert(loadstring("return function(win, self, x, y)\n"
            .. cut(t.CW, "            if win._activeTab == \"equip\" then\n                -- an add-on's sections", "            -- Journal header: the Page box") .. "\nend"))()
        local drawer = {}
        assert(loadstring("local win, drawer = ...\n" .. cut(t.CW, "    drawer.onRightMouseUp = function(self, x, y)", "\n    end\n") .. "\n    end\n"))(win, drawer)
        local x = o.x or 105
        if o.right then drawer.onRightMouseUp(self, x, y + 5) else down(win, self, x, y + 5) end
        return did or (win._equipColDrag and "div") or (win._equipExpanded.g and "group") or (win._beltPress and "belt")
            or (win._equipPress and "slot") or (win._wearPress and "empty") or (win._equipListExpanded == false and "fold") or "nothing"
    end
    for _, part in ipairs({ "div", "group", "belt", "slot", "empty" }) do
        fault("EQUIP: a press on the heading over a scrolled " .. part .. ": nothing", function(t) return tab(t, { part = part, y = 5 }) end, part, "nothing")
        same("EQUIP: in the view the " .. part .. " takes its press", function(t) return tab(t, { part = part, y = 100 }) end, part)
        same("EQUIP: before the tab's first draw too (" .. part .. ")", function(t) return tab(t, { part = part, y = 5, noClip = true }) end, part)
    end
    same("EQUIP: a belt row off its button, in the view", function(t) return tab(t, { part = "belt", y = 100, x = 20 }) end, "belt row")
    same("EQUIP: the heading itself still folds the list", function(t) return tab(t, { part = "slot", y = 5, x = 20 }) end, "fold")
    fault("EQUIP: a right click on the heading over a scrolled row: no menu", function(t) return tab(t, { part = "slot", y = 5, right = true }) end, "menu", "nothing")
    fault("EQUIP: nor the belt's", function(t) return tab(t, { part = "belt", y = 5, right = true }) end, "belt menu", "nothing")
    same("EQUIP: in the view the row's menu", function(t) return tab(t, { part = "slot", y = 100, right = true }) end, "menu")
    same("EQUIP: and the belt's", function(t) return tab(t, { part = "belt", y = 100, right = true }) end, "belt menu")
    fault("EQUIP: with the doll shown the list's old dividers take no press", function(t) return tab(t, { part = "div", y = 100, doll = true }) end, "div", "nothing")
    fault("EQUIP: nor while the Find text matches nothing", function(t) return tab(t, { part = "div", y = 100, none = true }) end, "div", "nothing")
end

-- ---------------------------------------------------------------------------
print("-- GRID (c08-B1, B4)")
-- ---------------------------------------------------------------------------
do
    local function grid(t)
        freshZeD()
        local G = { drops = {}, asks = 0, ok = true }
        for k, v in pairs({ _drawGridCell = function() end, _drawCatRow = function() end, _containerKeyOf = function(i) return i.name end,
                            isGridKey = function() return true end, catKey = function() return "Misc" end, dragItems = function(_, rows) return rows end,
                            dirtyModels = function() end }) do ZeD.InventoryRenderer[k] = v end
        assert(loadfile(t.root .. CL .. "GridLayout.lua"))()
        local GL = ZeD.GridLayout
        G.GL = GL
        local function inv(name) return { name = name, isInCharacterInventory = function() return true end } end
        local function thingIn(i) return { getContainer = function() return i end, getFullType = function() return "Base.X" end, getName = function() return "X" end } end
        G.bag, G.crate = inv("bag"), inv("crate")
        G.it, G.it2 = thingIn(G.bag), thingIn(G.crate)
        GL.register("qa", {
            layout = function(ctx) return { flat = true, cols = 4, rows = 4, fixed = true, cells = { { item = ctx.inv == G.bag and G.it or G.it2, x = 0, y = 0 } } } end,
            canPlace = function() G.asks = G.asks + 1; return G.ok, "taken" end,
            drop = function(_, ctx, x, y) G.drops[#G.drops + 1] = ctx.inv.name .. x .. "," .. y end,
        })
        local panel = { drawRect = function() end, drawRectBorder = function() end, drawText = function() end, addHitZone = function() end, _playerObj = PLAYER }
        G.panel = panel
        local dragging = true
        panel._drag, panel._dragSourceInv = { items = { G.it }, isActive = function() return dragging end }, G.bag
        ZeD_CharacterWindow = { getWindow = function() return { _contentPanel = panel } end }
        ZeD_WorldWindow = { getWindow = function() return nil end }
        -- both columns drawn on the one panel (or the bag's alone, a list beside it), the pointer at x, y
        function G.frame(x, y, both)
            NOW = NOW + 8
            local cols = both and { { G.bag, G.it, 0 }, { G.crate, G.it2, 300 } } or { { G.bag, G.it, 0 } }
            for _, c in ipairs(cols) do
                local over = x ~= nil and x >= c[3] and x < c[3] + 280
                local GV = { key = c[1].name, on = true, cell = 52, gap = 4, cols = 4, child = {}, player = PLAYER, toggles = {}, xOff = c[3], padX = 10,
                             top = 0, h = 600, visH = 600, sel = {}, ymap = {}, xmap = {}, mouseIn = over, lmx = over and x - c[3] or -1, my = over and y or -1 }
                GL.attach(panel, GV, { flatItems = { c[2] }, stacks = {}, catOrder = {}, catOf = { [c[2]] = "Misc" } }, c[1], PLAYER, false, 24, 280)
                GL.draw(panel, GV, 0, 280, 24)
            end
        end
        function G.release(wait) NOW = NOW + wait; return tostring(GL.takeDrop(panel, { G.it }, G.bag)) .. ":" .. table.concat(G.drops, " ") end
        function G.noDrag() dragging = false end
        return G
    end
    local AT = { 10 + 2 * 56 + 5, 4 + 1 * 56 + 5 }   -- (square 2, 1)
    same("GRID: let go on the grid: placed there", function(t)
        local G = grid(t)
        for _ = 1, 4 do G.frame(AT[1], AT[2]) end
        return G.release(8)
    end, "true:bag2,1")
    fault("GRID: flicked onto the list beside it and let go at once: no drop on the grid", function(t)
        local G = grid(t)
        for _ = 1, 4 do G.frame(AT[1], AT[2]) end
        for _ = 1, 3 do G.frame(400, 100) end
        return G.release(8)
    end, "true:bag2,1", "false:")
    fault("GRID: out of the window and let go at once: the same", function(t)
        local G = grid(t)
        for _ = 1, 4 do G.frame(AT[1], AT[2]) end
        G.frame(nil)
        return G.release(8)
    end, "true:bag2,1", "false:")
    fault("GRID: refused there last, flicked off: the move is made all the same", function(t)
        local G = grid(t)
        G.ok = false
        for _ = 1, 4 do G.frame(AT[1], AT[2]) end
        G.frame(nil)
        return G.release(8)
    end, "true:", "false:")
    same("GRID: onto the next column's grid: placed on that one, then ZeD's move", function(t)
        local G = grid(t)
        for _ = 1, 4 do G.frame(AT[1], AT[2], true) end
        G.frame(300 + AT[1], AT[2], true)
        return G.release(8)
    end, "false:crate2,1")
    same("GRID: and back to the first", function(t)
        local G = grid(t)
        G.frame(300 + AT[1], AT[2], true)
        G.frame(AT[1], AT[2], true)
        return G.release(8)
    end, "true:bag2,1")
    -- the pad's place mode
    local function pad(t)
        local G = grid(t)
        G.noDrag()
        G.frame(nil)
        G.GL.padDrag({ _mainContent = G.panel }, { item = G.it })
        G.frame(nil)
        return G
    end
    fault("GRID: a thing lands under the pad's ghost: the ghost turns, and letting go drops nothing", function(t)
        local G = pad(t)
        G.ok = false
        G.GL.dirty(G.bag)
        G.frame(nil)
        local ok = G.GL._pad[0].ok
        G.GL.padRelease({ _mainContent = G.panel }, { item = G.it })
        return tostring(ok) .. ":" .. #G.drops
    end, "true:1", "false:0")
    same("GRID: nothing landed: let go, it drops there", function(t)
        local G = pad(t)
        G.GL.dirty(G.bag)
        G.frame(nil)
        G.GL.padRelease({ _mainContent = G.panel }, { item = G.it })
        return table.concat(G.drops, " ")
    end, "bag0,0")
    check("GRID: the ghost standing still is not asked about on each frame", (function()
        local G = pad(TREES[#TREES])
        local n = G.asks
        -- (the model stands, as in the game between its beats: one table, one layout)
        local M = { flatItems = { G.it }, stacks = {}, catOrder = {}, catOf = { [G.it] = "Misc" } }
        local function draw()
            local GV = { key = "bag", on = true, cell = 52, gap = 4, cols = 4, child = {}, player = PLAYER, toggles = {}, xOff = 0, padX = 10,
                         top = 0, h = 600, visH = 600, sel = {}, ymap = {}, xmap = {}, mouseIn = false, lmx = -1, my = -1 }
            G.GL.attach(G.panel, GV, M, G.bag, PLAYER, false, 24, 280)
            G.GL.draw(G.panel, GV, 0, 280, 24)
        end
        for _ = 1, 60 do draw() end
        return G.asks - n <= 1
    end)())
end

-- ---------------------------------------------------------------------------
print("-- ROLL (N8)")
-- ---------------------------------------------------------------------------
do
    -- a window 400 wide at 100, 100, the drawer left of 200; half: which is rolled (inv: under its rod, right of the
    -- window; drawer: folded under its part of the title bar). covered: another window lies over the bar
    local function rolled(t, half, covered, how)
        freshZeD()
        MX, MY, DOWN = -500, -500, false
        ZeD_CharacterWindow, ZeD_WorldWindow = nil, nil
        assert(loadfile(t.root .. CL .. "WindowHalves.lua"))()
        local HV = ZeD.Halves
        local win = { _rolled = half == "inv", _dividerX = 200, _drawerOpen = true, _drawerMode = "tab",
            _halves = { side = "left", inv = { rolled = half == "inv" }, drawer = { rolled = half == "drawer" },
                        foldTab = half == "drawer" and "health" or nil, invShown = true, zone = "z" } }
        local function over(x, y, w, h) return not covered and MX >= x and MX < x + w and MY >= y and MY < y + h end
        for k, v in pairs({ getX = 100, getY = 100, getAbsoluteX = 100, getAbsoluteY = 100, getWidth = 400, shownHeight = 300, titleBarHeight = 26 }) do
            win[k] = function() return v end
        end
        win.windowBoxRect = function() return nil end
        win.pointerOn = function() return over(100, 100, 400, 300) end
        win._rod = { isVisible = function() return half == "inv" end, getX = function() return 500 end, getY = function() return 100 end,
            getWidth = function() return 300 end, getHeight = function() return 26 end, isMouseOver = function() return over(500, 100, 300, 26) end }
        HV.drive = function() end
        HV.frameRest(win)
        MX, MY = half == "inv" and 650 or 220, 112
        if how == "click" then
            DOWN = true
            for _ = 1, 3 do NOW = NOW + 16; HV.frameRest(win) end
            DOWN = false
            NOW = NOW + 16
            HV.frameRest(win)
        elseif how == "rest" then
            for _ = 1, 20 do NOW = NOW + 16; HV.frameRest(win) end
        else   -- (the update, ten times a second)
            for _ = 1, 5 do NOW = NOW + 100; HV.update(win) end
        end
        return win._halves[half].rolled
    end
    for _, half in ipairs({ "inv", "drawer" }) do
        for _, how in ipairs({ "click", "rest", "update" }) do
            local w = half .. ", " .. how
            fault("ROLL: a window over the bar: the half stays rolled (" .. w .. ")", function(t) return rolled(t, half, true, how) end, false, true)
            same("ROLL: the bar itself: it comes back (" .. w .. ")", function(t) return rolled(t, half, false, how) end, false)
        end
    end
end

print("faults_lists_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
