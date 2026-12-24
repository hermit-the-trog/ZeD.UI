-- ZeDUI/tools/qa/columns_at_rest_sim.lua  (1.2 alone, Dec 23 2026, punch 346): lists side by side at rest, with each list's
-- own picks. Two World windows go in step through the same presses: one at rest as in the game, the other drawn for real in
-- every redraw. Each redraw they must draw the same, call for call, with the same click places, and hold the same picks.
--   REST    left alone, the columns are played back; the width settled, one list or several
--   HANDS   the mouse (a click, a tap, Ctrl, Shift), the controller (its focus, A, held A, a painted run, X, B, the first
--           touch) and the mouse again, in no order, with columns opened and closed, widths, things and containers coming
--           and going, at 20 to 144 redraws a second
--   TOLD    what no press tells of shows in the next redraw: the picks the window lets go of for an object's card opened
--           after a walk to it, a container out of reach, one back in reach, one locked; and the columns rest again after it
--   ALONE   the crate on show picked as a column with none beside it (a Ctrl-click on its own button): one list, at rest
--           and told of as one
-- The code under test: DrawTape.lua and InventoryRenderer.lua's rows, columns, picks and rest (list_rows_sim.lua's own
-- stand-ins for the game), the World window's mouse handlers, its rows' stops and its columns, FocusManager's first touch.
-- What it can't show: the real rows' words and pictures; that is collections/look_tape.lua, in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/columns_at_rest_sim.lua [seeds] [another tree's folder, for its Lua]
-- It prints FAIL lines and a last line "columns_at_rest_sim: N checks, M failed", and exits 1 if any failed.
local function readAll(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s end
local HERE = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]columns_at_rest_sim%.lua$", "")
local SEEDS, TREE = tonumber(arg and arg[1]) or 4, arg and arg[2] or HERE
local src = readAll(HERE .. "ZeDUI/tools/qa/list_rows_sim.lua")
src = src:sub(1, assert(src:find("-- ---------------------------------------------------------------------------\n-- SAME and COST", 1, true), "list_rows_sim's stand-ins") - 1)
local function rep(from, to)
    local a, b = src:find(from, 1, true)
    assert(a, "not in list_rows_sim: " .. from); assert(not src:find(from, b + 1, true), "twice: " .. from)
    src = src:sub(1, a - 1) .. to .. src:sub(b + 1)
end
rep([[string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]list_rows_sim%.lua$", "")]], string.format("%q", TREE))
-- (its small list as a column of several: its own container, place and width)
rep("local function renderItemList(self)\n    local xOff, rowH, contentTop, h, colW = 0, 20, 30, self.h, self.w",
    "local function renderItemList(self)\n    self.list = self._inventory\n    local xOff, rowH, contentTop, h, colW = self._renderXOffset or 0, 20, 30, self.h, self._renderW or self.w")
rep("    self:clearHitZones()\n", "    if not self._skipClearHitZones then self:clearHitZones() end\n    self._flatItems, self._invRowItems, self._openHeads = M.flat, M.flat, {}\n")
rep("item == G.pad.item end\nlocal function gpFocusedHead", "item.name == G.pad.item end\nlocal function gpFocusedHead")
rep('    self:drawText(self._containerInfo.name, 4, 4, 1, 1, 1, 1, "F4")', '    self:drawText(self._inventory.key .. (self._compactMode and " column" or ""), xOff + 4, 4, 1, 1, 1, 1, "F4")')
-- (the columns' own code beside it)
rep("local CODE = [[", "local function fn1(from) return cut(from, '\\nend\\n') .. '\\nend\\n' end\nlocal CODE = [[")
rep("return renderItemList, U\n]]", [==[
local containerKey = function(inv) return inv.key end
local function filterFrame() end
local function filterEnd() end
local function renderXferStrip(self, x) self:drawRect(x, 0, 2, self.h, 1, 1, 1, 1) end
local function renderContainerBar() end
local function getXferW() return 20 end
local MIN_COL_W, CONTAINER_BAR_H = 100, 20
]] .. fn1('local function makeColState(') .. fn1('local function rebuildColStates(') .. fn1('local function syncColStates(')
.. (SRC:find('local function keepPlaces(', 1, true) and fn1('local function keepPlaces(') or '')
.. fn1('local function renderMultiColumnContent(') .. fn1('local function getColumnAtX(') .. fn1('function ZeD.InventoryRenderer.renderItemList(')
.. cut('local function padSel(w, el)', '-- (Nov 16 2026, punch list 256) A category')
.. (SRC:find('function ZeD.InventoryRenderer.mainSpan(', 1, true) and fn1('function ZeD.InventoryRenderer.mainSpan(') or '') .. [[
return renderItemList, U, renderMultiColumnContent, getColumnAtX, rebuildColStates, syncColStates
]]]==])
rep("local renderItemList, U = assert(", "local renderItemList, U, renderMC, getColumnAtX, rebuild, syncCols = assert(")
rep("ZeD.playerNumOf = function() return 0 end", [==[ZeD.playerNumOf = function() return 0 end
ZeD.tr = function(k) return k end
ZeD.T.stripH, ZeD.T.rowH, ZeD.T.sp = 20, 20, {}
ZeD.Atoms.loadText = function() return "" end
ZeD.ContainerGates = { status = function() return nil end, seen = function() end }
ZeD.Molecules = { ScrollbarState = { new = function() return { scrollPos = 0, hitY = function() end, handleMouseUp = function() end, setScrollPos = function(s, v) s.scrollPos = v end } end } }
ZeD.GridLayout = { active = function() return nil end, padButtons = function() end }
ZeD.ContainerControls = { moveToOther = function() return true end }
ZeD.NearbyLoot = { on = function() return false end }
]==])

local TEST = [==[
local SEEDS, TREE, print0 = ...
-- (the windows' own words about the controller's stacks are not this sim's)
print = function(s, ...) if not tostring(s):find("stack row", 1, true) then print0(s, ...) end end
local R = ZeD.InventoryRenderer
local function no() return false end
local function none() return {} end
R.containerKey = function(inv) return inv.key end
R.isGridKey, R.rowClick, R.doubleClick, R.takeOthers, R.catElements, R.toggleElements = no, no, no, no, none, none
R.capacityOf = function() return 10 end
R.shownCount = function(_, inv) return #inv.items end
R.dragItems = function(_, items) return items end
R.rebuildColStates, R.syncColStates = rebuild, syncCols
ZeD.Input.Focus.markOffscreen, ZeD.Input.Focus.focusPrimarySoon = no, no
ISInventoryPaneContextMenu = { createMenu = no }
local CTRL, SHIFT = false, false
isCtrlKeyDown, isShiftKeyDown = function() return CTRL end, function() return SHIFT end
getMouseX, getMouseY = function() return MX end, function() return MY end
getText = function(k) return k end
local PLAYER = { getPlayerNum = function() return 0 end, getInventory = no }
getSpecificPlayer = function() return PLAYER end
local function readF(rel) local f = assert(io.open(CL .. rel, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s end
local CW, WW, FM = readF("ZeD_CharacterWindow.lua"), readF("ZeD_WorldWindow.lua"), readF("Input/FocusManager.lua")
local function cutS(s, from, to) local a = assert(s:find(from, 1, true), from); local b = assert(s:find(to, a + #from, true), to); return s:sub(a, b - 1) end
local function fnS(s, from) return cutS(s, from, "\nend\n") .. "\nend\n" end
ZeD_CharacterWindow, ZeD_WorldWindow = {}, { getWindow = no }
for _, h in ipairs({ "letGoOfDragged(", "notePress(", "undoPress(", "forgetPress(" }) do assert(loadstring(fnS(CW, "function ZeD_CharacterWindow." .. h)))() end
assert(loadstring(fnS(WW, "function ZeD_WorldWindow._colCount(win)")))()
assert(loadfile(CL .. "InventoryPicked.lua"))()
local ensureEntry = assert(loadstring("local Focus, _fresh = {}, function() end\n"
    .. "local function _resolveZoneIdx(w, name) for i, z in ipairs(w._focusRing) do if z.zone == name then return i end end end\n"
    .. "local function _clampIdx(i, els) return math.max(1, math.min(i or 1, #els)) end\nlocal function _fireCb(_, f, w, e) if f then f(w, e) end end\n"
    .. fnS(FM, "local function _focusLive(w)") .. fnS(FM, "function Focus.ensureEntry(w)") .. "return Focus.ensureEntry\n", "focus"))()

-- ---------------------------------------------------------------------------
-- ONE WINDOW: four containers in reach, the Floor the last. real: drawn for real in every redraw
-- ---------------------------------------------------------------------------
local function box(key, n)
    local inv = { key = key, items = {}, isInCharacterInventory = no, getCapacityWeight = function(s) return #s.items end }
    function inv.getItems()
        return { size = function() return #inv.items end, contains = function(_, it) for _, x in ipairs(inv.items) do if x == it then return true end end return false end }
    end
    for i = 1, n do
        inv.items[i] = { name = key .. i, n = i % 5 == 0 and i or nil, getContainer = function() return inv end, getUnequippedWeight = function() return 1 end }
    end
    inv.M = build(inv.items)
    return inv
end
local function window(real)
    local W = { boxes = { box("crate", 12), box("bag", 7), box("shelf", 6), box("floor", 9) }, reals = 0 }
    local content = setmetatable({ w = 440, h = 230, javaObject = JAVA, _playerObj = PLAYER, _inventory = W.boxes[1], _selectedItems = {}, _scroll = ZeD.Molecules.ScrollbarState:new(),
        _hitZones = {}, _ccH = 0, _expandedStacks = {}, _collapsedGroups = {}, _sortCol = "name", _sortAsc = true, _barH = 0, _stillW = 2, plain = real, setCapture = no }, Panel)
    content._drag = { isPending = function(s) return s.pending == true end, isActive = no, beginPending = function(s) s.pending = true end, cancel = function(s) s.pending = false end }
    function content:hitZoneAt(x, y)
        for _, z in ipairs(self._hitZones) do if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z end end
    end
    local win = { _kind = "world", _mainContent = content, _playerObj = PLAYER, _activeTab = "loot", _mainVisible = true, _mcSelected = {}, _activeContainer = 1, setWidth = no, getWidth = function() return 0 end }
    content.parent = win
    W.win, W.content = win, content
    -- the containers in reach but for one (out), as _refreshContainers takes them: the picks and the one on show by the object
    function W.reach(out)
        local old, new = win._containers, {}
        for i, b in ipairs(W.boxes) do if i ~= out then new[#new + 1] = { inventory = b, name = b.key, isFloor = b.key == "floor" } end end
        win._containers = new
        local function now(idx) for i, c in ipairs(new) do if old[idx] and c.inventory == old[idx].inventory then return i end end end
        if not old then return end
        local act, mc = now(win._activeContainer), {}
        for _, i in ipairs(win._mcSelected) do mc[#mc + 1] = now(i) end
        win._mcSelected, win._activeContainer = mc, act or 1
        if #mc == 0 and not win._mainVisible then win._mainVisible = true end
        if not act and #mc == 0 then content._selectedItems, content._lastClickedItem = {}, nil end
    end
    W.reach()
    local function updateDrawer()
        local n, one = 0, nil
        for it in pairs(content._selectedItems) do n = n + 1; one = it end
        if n == 0 then content._padMarks = nil end
        win._drawerItem = n == 1 and not content._padMarks and one or nil
    end
    win._updateDrawer = updateDrawer
    assert(loadstring("local win, content, getColumnAtX, updateDrawer = ...\nlocal function countSelected(s) local n = 0; for _ in pairs(s) do n = n + 1 end; return n end\n"
        .. "local function handleDrop() end\nlocal function tryStripDrop() return false end\nlocal function tryFloorTransfer() return false end\nlocal "
        .. fnS(SRC, "function findIndex(flatItems, item)") .. cutS(WW, "    content.zedSelectAll = function(self)", "    content.onRightMouseDown = function"), "handlers"))(win, content, getColumnAtX, updateDrawer)
    ZeD.Halves = { showList = function() end }   -- (the window's width as the columns close: window_width_keep_sim)
    local buildMC, buildMain, exit, toggle = assert(loadstring("local _buildWorldMCColumnFocusables, _buildWorldInvRowFocusables, exitWorldMC, mcToggleWorldContainer, _syncWorldRingZones\n"
        .. "local CONTAINER_STRIP_W, ACTION_TAB_STRIP_W = 0, 0\nlocal function getMcCapacity() return 2 end\nlocal function getR() return ZeD.InventoryRenderer end\n"
        .. "local function snapWorldColumns() end\nlocal function settleCapPush() end\nlocal function dropObjectCard() end\n"
        .. fnS(WW, "_buildWorldMCColumnFocusables = function(win, slot)") .. fnS(WW, "_buildWorldInvRowFocusables = function(win)") .. fnS(WW, "local function enterWorldMC(win, content)")
        .. fnS(WW, "exitWorldMC = function(") .. fnS(WW, "mcToggleWorldContainer = function(win, content, cIdx)")
        .. "return _buildWorldMCColumnFocusables, _buildWorldInvRowFocusables, exitWorldMC, mcToggleWorldContainer", "window"))()
    -- its list side: which lists show, as content._listNow has it
    local function listNow(self)
        W.reals = W.reals + 1
        local mc, main = win._mcSelected, win._mainVisible
        if #mc > 0 and ZeD_WorldWindow._colCount(win) >= 2 then
            local sel, there = {}, not main
            for _, ci in ipairs(mc) do sel[#sel + 1] = ci; there = there or ci == win._activeContainer end
            if not there then sel[#sel + 1] = win._activeContainer end
            self._selectedContainers, self._containers, self._defaultHdrYOffset = sel, win._containers, 20
            renderMC(self)
        else
            local v = win._activeContainer
            if #mc > 0 then
                v = mc[1]
                self._selectedContainers, self._containers = { v }, win._containers
                syncCols(self)
            end
            self._inventory = win._containers[v].inventory
            R.renderItemList(self)
        end
    end
    function W.draw()
        if #win._mcSelected == 0 and content._colStates then exit(win, content) end
        if real then listNow(content) else R.rested(content, win, listNow) end
    end
    function W.column(ci) if win._containers[ci] then toggle(win, content, ci); updateDrawer() end end
    function W.alone(ci)
        if not win._containers[ci] then return end
        if #win._mcSelected > 0 then exit(win, content, ci) end
        win._activeContainer, win._mainVisible = ci, true
    end
    function W.stop(name)
        local lists, cols = { buildMain(win) }, content._colStates and #content._colStates or 1
        for i = 1, cols - 1 do lists[#lists + 1] = buildMC(win, i) end
        for _, l in ipairs(lists) do for _, e in ipairs(l) do if e.item and e.item.name == name then return e end end end
    end
    -- the first touch: its focus still to land, as the windows open
    function W.enter()
        win._focusRing, win._focusIdx, win._focusEntryZone, win._focusPendingEntry = { { zone = "main", focusable = true, elements = buildMain(win) } }, 1, "main", true
        ensureEntry(win)
    end
    function W.letGo() content._selectedItems, content._lastClickedItem = {}, nil; updateDrawer() end
    function W.picks()
        local t = {}
        for i, cs in ipairs(content._colStates or {}) do for it in pairs(cs.selectedItems) do t[#t + 1] = i .. it.name end end
        for it in pairs(content._selectedItems) do t[#t + 1] = "on the panel " .. it.name end
        table.sort(t)
        return table.concat(t, ", ") .. "; card " .. tostring(win._drawerItem and win._drawerItem.name) .. "; last " .. tostring(content._lastClickedItem and content._lastClickedItem.name)
    end
    return W
end

-- ---------------------------------------------------------------------------
-- THE TWO IN STEP
-- ---------------------------------------------------------------------------
local W1, W2, both, MS, wrong, first
local function start() W1, W2 = window(false), window(true); both, MS, wrong, first = { W1, W2 }, 16, 0, nil; PAD.on, PAD.cues, PAD.item, MX, MY, DOWN = false, false, nil, -1, -1, {} end
local function each(f) for _, W in ipairs(both) do f(W) end end
local function lines()      -- (a surface claimed again after a side played back is claimed beside its calls: not compared)
    local t = {}
    for _, l in ipairs(out) do if l:sub(1, 6) ~= "claim " then t[#t + 1] = l end end
    out = {}
    return t
end
local function redraw2()
    NOW = NOW + MS
    PAD.win = PAD.on and W1.win or nil
    fire("OnPreUIDraw")
    out = {}
    DT.off = true; W2.draw(); DT.off = false
    zones(W2.content)
    local want = lines()
    W1.draw()
    zones(W1.content)
    local got = lines()
    fire("OnPostUIDraw")
    for i = 1, math.max(#want, #got) do
        if want[i] ~= got[i] then wrong = wrong + 1; first = first or tostring(want[i]) .. " / " .. tostring(got[i]); return false end
    end
    return true
end
local function run(n) local ok = true; for _ = 1, n do ok = redraw2() and ok end; return ok end
local function mouse() PAD.on, PAD.cues, PAD.item = false, false, nil end
local function press(held, down, up) mouse(); DOWN[0] = true; if down then each(down) end; run(held); DOWN[0] = nil; if up then each(up) end end
local function at(name) for _, z in ipairs(W2.content._hitZones) do if type(z.id) == "table" and z.id.name == name then return z.x + z.w - 5, z.y + 5 end end end
local function down(W) W.content:onMouseDown(MX, MY) end
local function up(W) W.content:onMouseUp(MX, MY) end
local function click(name, how, held)
    MX, MY = at(name)
    CTRL, SHIFT = how == "ctrl", how == "shift"
    if held then press(held, down, up) else mouse(); each(down); each(up) end      -- (nil: over before the next redraw)
    CTRL, SHIFT = false, false
end
local function pad(name, what)
    MX, MY = -1, -1
    ZeD.Input.Detector.padMs = NOW
    PAD.on, PAD.cues = true, true
    each(function(W)
        if not name then W.enter(); PAD.item = (W.content._gpFocusedRowItem or {}).name; return end
        local el = W.stop(name)
        if not el then return end
        PAD.item = name
        if what == "onPaint" then W.win._gpPaint = { adding = true, col = el.colIdx } end
        if (W.content._gpFocusedRowItem or {}).name ~= name then el.onFocus(W.win, el); el = W.stop(name) end
        if what and el[what] then el[what](W.win, el, W.win._gpPaint) end
        W.win._gpPaint = nil
    end)
end
local function away() MX, MY = -1, -1 end
local function columns(n) start(); press(3, nil, function(W) W.column(4); if n > 2 then W.column(2) end end); run(30) end   -- (the Floor beside the crate, or the bag too)
local function rests(name)
    MS = 16
    run(20)
    local r0 = W1.reals
    local ok = run(60)
    check(name .. ": as drawn for real", ok, first)
    check(name .. ": and at rest", W1.reals - r0 <= 8, W1.reals - r0 .. " of 60 redraws for real")
end

-- ---------------------------------------------------------------------------
-- REST
-- ---------------------------------------------------------------------------
start(); rests("REST one list")
columns(2); rests("REST two columns")
click("floor2", nil, 3); away(); rests("REST ... one picked in one of them")
click("crate3", nil, 3); away(); rests("REST ... and one in the other")
columns(3); click("bag1", nil, 2); click("floor3", "ctrl", 2); away(); rests("REST three columns, picks in two")
pad("bag2", "onHoldActivate"); run(3); mouse(); rests("REST ... marked by the controller, then the mouse")
pad(); run(3); mouse(); rests("REST ... after the controller's first touch")
press(2, nil, function(W) W.column(2) end); rests("REST ... a column closed")
press(2, nil, function(W) W.column(1) end); rests("REST ... the container on show picked as well")

-- ---------------------------------------------------------------------------
-- ALONE (A2, punch 353)
-- ---------------------------------------------------------------------------
start(); press(3, nil, function(W) W.column(1) end); rests("ALONE")
click("crate3", nil, 3); away(); rests("ALONE ... one picked in it")
do  -- (its foot is the one list's: Same type looks through what is across a little in each real draw, so none is played back)
    each(function(W) W.content._cc = { kindJob = {} } end)
    run(20)
    local r0 = W1.reals
    local ok = run(60)
    check("ALONE ... Same type looking through what is across: drawn for real each time", ok and W1.reals - r0 == 60, W1.reals - r0 .. " of 60")
    each(function(W) W.content._cc = nil end)
end
rests("ALONE ... and at rest after it")
press(2, nil, function(W) W.column(2) end); rests("ALONE ... another beside it")

-- ---------------------------------------------------------------------------
-- TOLD
-- ---------------------------------------------------------------------------
for _, n in ipairs({ 2, 3 }) do
    local tag = "TOLD " .. n .. " columns: "
    for _, name in ipairs({ "floor2", "crate2" }) do
        columns(n)
        click("crate4", nil, 2); click("floor4", nil, 2); click(name, nil, 2); away(); run(45)
        each(function(W) W.letGo() end)
        check(tag .. "the picks let go of for an object's card, " .. name .. "'s list the last clicked: dark in the next redraw", run(1), first)
        rests(tag .. "after that")
    end
    -- (the crate on show, with the bag or the bag and the shelf picked beside it: the bag takes its place, a column already)
    start(); press(3, nil, function(W) W.column(2); if n > 2 then W.column(3) end end); run(45)
    each(function(W) W.reach(1) end)
    check(tag .. "the crate on show out of reach: its things are gone in the next redraw", run(1), first)
    rests(tag .. "after that")
    each(function(W) W.reach() end)
    check(tag .. "and back in reach", run(1), first)
    rests(tag .. "after that")
    -- (locked to him while he looks: still listed, in its old place, but no longer the one on show)
    start(); press(3, nil, function(W) W.column(2); if n > 2 then W.column(3) end end); run(45)
    each(function(W) W.win._activeContainer = 4 end)
    check(tag .. "the crate on show locked: the Floor's list in its place in the next redraw", run(1), first)
    rests(tag .. "after that")
end

-- ---------------------------------------------------------------------------
-- HANDS
-- ---------------------------------------------------------------------------
local rnd = math.random
local OPS = {}
local function row() local t = {}; for _, z in ipairs(W2.content._hitZones) do if type(z.id) == "table" then t[#t + 1] = z.id.name end end; return t[rnd(math.max(1, #t))] end
for _, how in ipairs({ "plain", "ctrl", "shift" }) do
    OPS[#OPS + 1] = function() local r = row(); if r then click(r, how, rnd(0, 6)); if rnd(3) > 1 then run(rnd(0, 3)); away() end end end
    OPS[#OPS + 1] = function() local r = row(); if r then click(r, how); if rnd(3) > 1 then run(rnd(0, 3)); away() end end end
end
for _, what in ipairs({ "onFocus", "onActivate", "onHoldActivate", "onPaint", "onContextMenu", "onCancel" }) do
    OPS[#OPS + 1] = function() local r = row(); if r then pad(r, what) end end
end
OPS[#OPS + 1] = function() pad() end
OPS[#OPS + 1] = mouse
OPS[#OPS + 1] = function() run(rnd(10, 60)) end
OPS[#OPS + 1] = OPS[#OPS]
OPS[#OPS + 1] = function() local ci = rnd(4); away(); press(rnd(0, 6), nil, function(W) W.column(ci) end) end
OPS[#OPS + 1] = OPS[#OPS]
OPS[#OPS + 1] = function() local ci = rnd(4); away(); press(rnd(0, 6), nil, function(W) W.alone(ci) end) end
OPS[#OPS + 1] = function() for _ = 1, rnd(8) do local w = math.max(300, W1.content.w + (rnd(2) == 1 and 7 or -7)); each(function(W) W.content.w = w end); run(1) end end
OPS[#OPS + 1] = function()
    local b = rnd(4)
    local i = rnd(#W1.boxes[b].items)
    if #W1.boxes[b].items < 3 then return end
    each(function(W)
        local inv, c = W.boxes[b], W.content
        local it = table.remove(inv.items, i)
        it.getContainer = no
        inv.M = build(inv.items)
        c._selectedItems[it] = nil
        for _, cs in ipairs(c._colStates or {}) do cs.selectedItems[it] = nil end
        W.win._updateDrawer()
    end)
end
OPS[#OPS + 1] = function() each(function(W) W.letGo() end) end
OPS[#OPS + 1] = function() local o = rnd(2) == 1 and rnd(3) or nil; each(function(W) W.reach(o) end) end
for seed = 1, SEEDS do
    math.randomseed(seed)
    start()
    local apart, was = nil, W1.reals
    for step = 1, 400 do
        if step % 50 == 0 then MS = ({ 7, 16, 16, 16, 33, 50 })[rnd(6)] end
        OPS[rnd(#OPS)]()
        run(rnd(25))
        if W1.picks() ~= W2.picks() then apart = "step " .. step .. ": " .. W1.picks() .. " / " .. W2.picks(); break end
    end
    check("HANDS " .. seed .. ": every redraw as drawn for real", wrong == 0, wrong .. " not, the first " .. tostring(first))
    check("HANDS " .. seed .. ": the same picks, card and last row", apart == nil, apart)
    mouse(); away(); wrong, first = 0, nil
    rests("HANDS " .. seed .. ": left alone")
end
print0("columns_at_rest_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
]==]
-- (in a function of its own: the stand-ins' locals are near a function's limit)
local f, e = loadstring(src .. "\nreturn function(...)\n" .. TEST .. "\nend\n", "@columns_at_rest_sim")
if not f then error(e) end
f()(SEEDS, TREE, print)
