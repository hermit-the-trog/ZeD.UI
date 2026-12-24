-- ZeDUI/tools/qa/columns_pad_sim.lua  (Dec 23 2026, Build, punch 353: A2, A3, A4, A4b): lists side by side in the Character
-- and the World window, and what is left of them as they close. No game running: both windows' real container buttons,
-- column toggles, ring sync, row stops, their per-frame refresh and the list's own step of a frame, the renderer's column
-- dispatcher and one-column list, FocusManager.lua and SpatialNav.lua; the drawn rows alone are a stand-in, which notes
-- where each thing was drawn. One rule holds after every step: a stop that carries a thing stands where that thing is on
-- screen, and everything on screen has a stop (one: World window; the Character window's own zone lies over a last bag's).
--   BESIDE   two and three lists: Right and Left go to the list on that side, list view and Grid view, and still do once one
--            closes in the same width
--   ONE      one column left of two: in Grid view Down is the cell below and Right the one beside, in list view a scrolled
--            list's stops are the rows on show
--   HEADING  World window, the one crate on show Ctrl-clicked (or A held on it): the list keeps its name, weight, view
--            button and Filter, its picks are counted, and the title is the crate's name; a second crate goes beside it
--   PICKED   World window, two lists, A held on the button of the one on show: a pick now, and let go again after a scroll;
--            the lists look the same, and each has its stops, once
--   WALK     the D-pad held down a list longer than the window, in every list side by side can be: the row it is on is in
--            sight and carries the mark after each press
--   CLOSED   A on a container's button with lists side by side: the columns' stops go with them, so Right from a row
--            leaves the list; the same for A held on the last column, One list turned on, a click on a crate in the world
--            and the columns closed by Go to saved position
--   FOOT     (QA's F5, Dec 24 2026) the one list's foot (Transfer all, Take all, the Worn and held line), its real buttons:
--            side by side none of it is drawn, so none of it is a stop, a click or a wheel's; so too with the list rolled up
--            or hidden beside a tab. Back to one list it is all there again. The Worn and held line, which a column does
--            draw, stays a stop while it is on screen
--   ANY      presses in no order, both windows, both views: the rule above after each
-- Older code: columns_pad_sim.lua <another tree's folder>
-- What it can't show: the real rows, their pictures and the look of the buttons at the foot; where the marks are drawn.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/columns_pad_sim.lua
-- It prints FAIL lines and a last line "columns_pad_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]columns_pad_sim%.lua$", "")
local TREE = arg and arg[1] or ROOT
if TREE ~= "" and not TREE:find("[/\\]$") then TREE = TREE .. "/" end
local CL = TREE .. "42/media/lua/client/ZeD/"

local checks, failed, said = 0, 0, {}
local function check(name, ok, detail)
    checks = checks + 1
    if ok then return end
    failed = failed + 1
    if not said[name] then said[name] = true; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function readFile(rel)
    local f = assert(io.open(CL .. rel, "rb"), rel)
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src:find(from, 1, true)
    local b = a and src:find(to, a + #from, true)
    if not b then error("not found: " .. from .. " .. " .. to) end
    return src:sub(a, b - 1)
end
local function fn(src, from) return cut(src, from, "\nend\n") .. "\nend\n" end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local NOW, PAD, CTRL = 1766400000000, true, false
getTimestampMs = function() return NOW end
local TICKS = {}
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(f) if k == "OnTick" then TICKS[#TICKS + 1] = f end end, Remove = noop }
    rawset(t, k, e)
    return e
end })
LuaEventManager = { AddEvent = noop }
triggerEvent, require = noop, noop
getSoundManager = function() return { playUISound = noop } end
isDebugEnabled = function() return false end
isCtrlKeyDown = function() return CTRL end
getMouseX, getMouseY = function() return -1 end, function() return -1 end
getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
getText = function(k) return k end
local PLAYER = { getPlayerNum = function() return 0 end }
getSpecificPlayer = function() return PLAYER end
getJoypadData = noop
getMaxActivePlayers = function() return 4 end
JoypadState = { players = {}, joypads = {}, controllers = {} }
local realPrint = print
print = function(s, ...) if type(s) == "string" and s:sub(1, 5) == "[ZeD." then return end realPrint(s, ...) end
ZeD = { Input = { Detector = { getMode = function() return PAD and "gamepad" or "kbm" end } } }
assert(loadfile(CL .. "Input/SpatialNav.lua"))()
assert(loadfile(CL .. "Input/FocusManager.lua"))()
local Focus = ZeD.Input.Focus
local soonTick = TICKS[1]   -- (FocusManager's first: the landings that wait for their stops)

local ROW, HEAD, CELL, GAP, BAR, H = 20, 40, 40, 4, 14, 320   -- (row 1 and row 2 over the rows, a grid cell, the scroll bar)
local ONELIST = false
ZeD.T = setmetatable({ px = function(n) return n end, scale = 1, stripH = 20, sortBarH = 20, rowH = ROW, sp = { catHdrH = 24 } },
    { __index = function() return {} end })
ZeD.tr = function(k, a) return a ~= nil and (k .. ":" .. tostring(a)) or k end
ZeD.playerNumOf = function() return 0 end
ZeD.uiSound = noop
ZeD.screenOf = function() return 1920, 1080, 0 end
ZeD.screenLeftOf = function() return 0 end
ZeD.logOnce = function(w, e) error(w .. ": " .. tostring(e)) end
ZeD.Atoms = { loadText = function(a, b) return tostring(a) .. " / " .. tostring(b) end }
ZeD.ContainerGates = { status = noop }
ZeD.Molecules = { ScrollbarState = { new = function() return { scrollPos = 0, setScrollPos = function(s, v) s.scrollPos = v end } end } }
ZeD.GridLayout = { active = noop, padButtons = noop }
ZeD.NearbyLoot = { on = function() return ONELIST end, tick = noop }
ZeD.InvFilter = { active = noop }
ZeD.ContainerControls = {}
ZeD.PageButtons = { keepOrder = noop }
ZeD.InventoryRenderer = {}
ZeD_CharacterWindow, ZeD_WorldWindow = {}, { getWindow = noop }
local R = ZeD.InventoryRenderer
R.capacityOf = function() return 10 end
R.shownCount = function(_, inv) return #inv.things end
R.padItemButtons = function(el) return el end
-- (the window's width as its list shows again: WindowHalves, window_width_keep_sim's own)
ZeD.Halves = { showList = function(win) win:setWidth(72 + win._baseInvW) end, foldedTab = noop }

-- the foot's own file, whole, and what it asks of the game
local MOVED, WORN, OTHER, MAIN, WIDE = 0, false, nil, nil, false
getPlayerHotbar, instanceof = noop, function() return false end
isGamePaused, isClient = function() return false end, function() return false end
ItemType, ItemTag = {}, {}
Translator = { getLanguage = function() return { name = function() return "EN" end } end }
luautils = { walkToContainer = function() return true end }
ISTimedActionQueue = { add = function() MOVED = MOVED + 1 end }
ISInventoryTransferUtil = { newInventoryTransferAction = function() return {} end }
ISInventoryPaneContextMenu = { onDropItems = function(t) MOVED = MOVED + #t end, onMoveItemsTo = function(t) MOVED = MOVED + #t end }
PLAYER.getInventory = function() return MAIN end
PLAYER.getWornItems = function() return { size = function() return 2 end } end
PLAYER.getPrimaryHandItem, PLAYER.getSecondaryHandItem = noop, noop
ZeD.T.buttonH, ZeD.T.disabledAlpha = 20, 0.5
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #s * 6 end }
ZeD.Focus = { mark = noop }
ZeD.PxIcon = { has = function() return true end }
ZeD.ItemRules = { filter = function(t) return t end }
ZeD.ContainerGates.get, ZeD.ContainerGates.refuses = noop, noop
ZeD.NearbyLoot.isProxy = noop
ZeD.Atoms.mouseIn = function(p, x, y, w, h) local mx, my = p:getMouseX(), p:getMouseY(); return mx >= x and mx < x + w and my >= y and my < y + h end
ZeD.Atoms.truncateText = function(s) return s end
ZeD.Atoms.drawScrollArrow = noop
local MOL = ZeD.Molecules
MOL.bandH, MOL.buttonW = function() return 30 end, function(l) return WIDE and 330 or #l * 6 + 10 end
MOL.drawBand, MOL.drawButton, MOL.drawIconButton = noop, noop, noop
R.lootAllOf = function(_, _, inv) MOVED = MOVED + #inv.things end
R.hardGen, R.carWindowShut, R.wornListed = function() return 0 end, noop, function() return not WORN end
ZeD_WorldWindow.isOpen, ZeD_WorldWindow.getWindow = function() return OTHER ~= nil end, function() return OTHER end
ZeD.Curtain = { padElement = function(w, px, py) return { x = w:getWidth() - px, y = 2 - py, w = 60, h = 16, id = "curtain:unroll", onActivate = noop } end }
assert(loadfile(CL .. "ContainerControls.lua"))()
local CT = ZeD.ContainerControls

local IR, CW, WW = readFile("InventoryRenderer.lua"), readFile("ZeD_CharacterWindow.lua"), readFile("ZeD_WorldWindow.lua")
assert(loadfile(CL .. "InventoryPicked.lua"))()

-- a container: its things, one of them never two
local no = function() return false end
local function box(name, n)
    local inv = { name = name, things = {} }
    function inv:getCapacityWeight() return #self.things end
    function inv:getItems() return { size = function() return #inv.things end, get = function(_, i) return inv.things[i + 1] end } end
    function inv:getType() return name == "floor" and "floor" or "crate" end
    function inv:isEmpty() return #self.things == 0 end
    function inv:isEmptyOrUnwanted() return #self.things == 0 end
    inv.getOutermostContainer, inv.getContainingItem, inv.getParent = noop, noop, noop
    inv.hasRoomFor, inv.isItemAllowed = function() return true end, function() return true end
    for i = 1, n do
        inv.things[i] = { name = name .. i, getContainer = function() return inv end, getUnequippedWeight = function() return 1 end,
            getFullType = function() return "Base.T" .. i end, getClothingItemExtra = noop, isFavorite = no, isEquipped = no, isUnwanted = no,
            isItemType = no, hasTag = no }
    end
    return inv
end

-- the list's own step that follows the pad's row (its rows stand where they were drawn a frame ago)
local follow = assert(loadstring("local cuesOn, rowH = ...\nreturn function(self, scroll, totalContentH, visibleH, contentTop)\n"
    .. cut(IR, "    local itemRenderYMap = self._itemRenderYMap or {}\n", "    -- (Nov 15 2026, add-on hooks: the pad's place mode keeps") .. "end\n", "@follow"))(function() return PAD end, ROW)

-- the foot's room and its drawing, as the list asks for them (the drawn buttons alone are nothing here)
local footLayout, footDraw = assert(loadstring(fn(IR, "local function ccLayout(") .. fn(IR, "local function ccDraw(") .. "return ccLayout, ccDraw\n", "@foot"))()
R.drawColumnFoot = function(self, GV, x, w)
    local t = { view = "lootall", key = self._inventory.name, x = x + w - 60, y = H - 25, w = 50, h = 20, inv = self._inventory }
    self.colFoot, self.seen["view:lootall:" .. t.key] = t, t
end

-- ONE LIST DRAWN: what renderItemList leaves behind, and what the player sees (self.seen: thing -> its place)
local function renderItemList(self)
    local inv, x, w = self._inventory, self._renderXOffset or 0, self._renderW or self:getWidth()
    local top = (self._hdrYOffset or 0) > 0 and self._hdrYOffset + 20 or 20   -- (the heading, then the columns' names)
    local ys, xs, bottom = {}, {}, H
    self.colFoot = nil
    if self.foot then
        footLayout(self, top, 0, w)
        bottom = H - self._ccH
        if self._ccH > 0 then footDraw(self, w, x) end
        if not self._skipClearHitZones then self:clearHitZones() end
        if self._ccH > 0 and not self._compactMode then CT.addZones(self) end
        self._wornLine = not self.grid and CT.wornLineOn(self)
    end
    local cols = self.grid and math.max(1, math.floor((w - BAR + GAP) / (CELL + GAP))) or 1
    local step = self.grid and CELL + GAP or ROW
    local tall = math.ceil(#inv.things / cols) * step + (self.foot and self._wornLine and ROW or 0)
    self._gv = { on = self.grid, cell = CELL }
    follow(self, self._scroll, tall, bottom - top, top)
    local off = tall > bottom - top and math.floor(self._scroll.scrollPos * (tall - (bottom - top))) or 0
    for i, it in ipairs(inv.things) do
        local r = math.floor((i - 1) / cols)
        ys[it] = top + r * step - off
        if self.grid then xs[it] = x + ((i - 1) % cols) * step end
        local h = self.grid and CELL or ROW
        if ys[it] + h > top and ys[it] < bottom then
            self.seen[it] = { x = xs[it] or x, y = ys[it], w = self.grid and CELL or w - BAR, h = h, col = inv, r = r, c = (i - 1) % cols }
        end
    end
    if self.foot then
        if self._wornLine then CT.drawWornLine(self, x, top + tall - ROW - off, w - BAR, ROW, top, bottom) end
        -- (what is drawn of it now, by the presses it answers to)
        for _, h2 in ipairs(self._cc and self._cc.hits or {}) do
            if not self._compactMode or h2.key == "wornline" then self.seen["cc:" .. h2.key] = { x = h2.x, y = h2.y, w = h2.w, h = h2.h } end
        end
    end
    self._flatItems, self._invRowItems, self._stacks, self._openHeads = inv.things, inv.things, {}, {}
    self._itemRenderYMap, self._itemRenderXMap, self._gridCell = ys, xs, self.grid and CELL or nil
    self._rowView = self._rowView or {}
    self._rowView.top, self._rowView.bottom = top, bottom
    self._viewToggleRects = {}
    if (self._hdrYOffset or 0) > 0 then
        self._viewToggleRects[1] = { view = "grid", key = inv.name, x = x + w - 40, y = 2, w = 16, h = 16, inv = inv }
        self.seen["view:grid:" .. inv.name] = self._viewToggleRects[1]
    end
    if self.colFoot then self._viewToggleRects[#self._viewToggleRects + 1] = self.colFoot end
    self.heads[#self.heads + 1] = { inv = inv, info = (self._hdrYOffset or 0) > 0 and self._containerInfo or nil }
end

local parts = {}
for _, p in ipairs({ "local function makeColState(", "local function rebuildColStates(", "local function syncColStates(",
    "local function renderMultiColumnContent(", "function ZeD.InventoryRenderer.renderItemList(" }) do parts[#parts + 1] = fn(IR, p) end
if IR:find("local function keepPlaces(", 1, true) then table.insert(parts, 1, fn(IR, "local function keepPlaces(")) end   -- (none on older code)
local drawColumns = assert(loadstring("local renderItemList = ...\nlocal cuesOn = function() return true end\n\n"
    .. "local function filterFrame() end\nlocal function filterEnd() end\nlocal function renderXferStrip() end\nlocal function renderContainerBar() end\n"
    .. "local function getXferW() return 34 end\nlocal MIN_COL_W, CONTAINER_BAR_H = 100, 20\n" .. table.concat(parts)
    .. cut(IR, "local function padSel(w, el)", "-- (KISS #30) Is this row's thing in the player's own bags")
    .. cut(IR, "function ZeD.InventoryRenderer.headElements(", "-- (Nov 16 2026, punch list 256) A category's heading as a controller stop"):gsub("onFocus = headFocus[^\n]*\n", "\n")
    .. cut(IR, "local function filterOf(w)", "-- is this item the controller's focused")
    .. (IR:find("function ZeD.InventoryRenderer.mainSpan(", 1, true) and fn(IR, "function ZeD.InventoryRenderer.mainSpan(") or "")
    .. (IR:find("function ZeD.InventoryRenderer.keepPadRow(", 1, true) and fn(IR, "function ZeD.InventoryRenderer.keepPadRow(") or "")
    .. "ZeD.InventoryRenderer.rebuildColStates, ZeD.InventoryRenderer.syncColStates = rebuildColStates, syncColStates\nreturn renderMultiColumnContent\n", "@renderer"))(renderItemList)
R.renderMultiColumnContent = function(self)
    self.multi = true
    drawColumns(self)
    self.multi = nil
end
R.catElements = function() return {} end
R.MIN_COL_W, R.COMFORT_COL_W, R.getXferW = 140, 220, function() return 34 end

-- ---------------------------------------------------------------------------
-- THE TWO WINDOWS
-- ---------------------------------------------------------------------------
local STUBS = "local TAB_STRIP_W, CONTAINER_STRIP_W, ACTION_TAB_STRIP_W, CONTAINER_BTN_SZ = 36, 36, 36, 36\n"
    .. "local function getR() return ZeD.InventoryRenderer end\nlocal function round(v) return v end\n"
local charCode = STUBS
    .. cut(CW, "local function getMcCapacity(win)", "local function getColumnAtX(")
    .. cut(CW, "local function enterMultiContainer(win, content)", "-- The wheel over the bag column")
    .. cut(CW, "-- Forward-declarations for helpers _syncRingZonesToActiveTab references.", "-- Switch active tab from a gamepad-nav context.")
    .. "local function _switchTabForNav() end\nlocal function _shutTabLists() end\n_buildPanelFocusables = function() return {} end\n"
    .. cut(CW, "local function _focusFirstRowSoon(w, inv)", "-- The strip's landing (FocusManager zone.landOn)")
    .. cut(CW, "_buildInvRowFocusables = function(win, old)", "-- Item card action strip focusables."):gsub("^_buildInvRowFocusables", "local _buildInvRowFocusables\n%0")
    .. cut(CW, "ZeD_CharacterWindow.WAITING = ", "-- The item card's stops, once a frame")
    .. fn(CW, "_clearGpFocusState = function(w)")
    .. "local win, content, r = ...\nlocal W = {}\n"
    .. "function W.list(self)\nlocal mcSel = win._mcSelected or {}\n" .. cut(CW, "        local colCount = #mcSel + (win._mainVisible and 1 or 0)\n\n        if #mcSel > 0 and colCount >= 2 then", "        if ZeD.ContainerControls then\n            local okF") .. "end\n"
    .. "function W.foot(self)\n" .. cut(CW, "        if ZeD.ContainerControls then\n            local okF", "        -- the controller's stops (a function of its own") .. "end\n"
    .. "function W.side(invW)\n" .. cut(CW, "        if invW <= 0 and content._focusRefresh then", "        -- Container strip stays right of inventory") .. "end\n"
    .. "function W.rolled()\nlocal Focus, containerStrip = ZeD.Input.Focus, win._containerStrip\n" .. cut(CW, "            Focus.setRingZoneElements(win, \"charMainInv\", {})\n            Focus.setZoneFocusable(win, \"charMainInv\", false)\n            win._invStopsStale", "        end,\n") .. "end\n"
    .. "function W.stops(self, waits)\nlocal Focus = ZeD.Input.Focus\n_refreshCharStripFocus(win, Focus)\nZeD_CharacterWindow._mainInvStops(win, self, Focus, waits)\n_refreshCharMCZones(win, Focus, waits)\nend\n"
    .. "W.sync, W.toggle, W.alone, W.exit, W.close = _syncRingZonesToActiveTab, mcToggleContainer, ZeD_CharacterWindow._showAlone, exitMultiContainer, ZeD_CharacterWindow.closeColumns\nreturn W\n"

local worldCode = STUBS .. "local function dropObjectCard() end\nlocal function settleCapPush() end\nlocal function getWorldActiveScroll() end\n"
    .. "local _buildWorldInvRowFocusables, _buildWorldPanelFocusables, _buildWorldLootFocusables, _buildWorldMCColumnFocusables, _clearGpFocusState, _syncWorldRingZones, exitWorldMC, mcToggleWorldContainer\n"
    .. "ZeD_WorldWindow._extTabs = {}\n"
    .. fn(WW, "local function _worldStripListOrder(win, force)")
    .. cut(WW, "_buildWorldLootFocusables = function(win)", "-- The item card closes once its item has left the containers")
    .. cut(WW, "_buildWorldMCColumnFocusables = function(win, slot)", "-- Build inventory-row focusables for the World Window's active container.")
    .. "_buildWorldPanelFocusables = function() return {} end\n"
    .. fn(WW, "_buildWorldInvRowFocusables = function(win)")
    .. cut(WW, "local function getMcCapacity(win)", "local function getColumnAtX(")
    .. cut(WW, "local function enterWorldMC(win, content)", "-- Fill the `_switchWorldTabForNav` slot forward-declared above.")
    .. cut(WW, "local function snapWorldColumns(win)", "-- ============================================================================\n-- PERSISTENCE")
    .. fn(WW, "local function _holdWorldView(win)") .. fn(WW, "function ZeD_WorldWindow._rowGeoChanged(win, c)")
    .. "local function _closeCardIfItemGone() end\nlocal _worldWins = {}\n"
    .. fn(WW, "function ZeD_WorldWindow.selectContainer(")
    .. "local win, content, r = ...\n_worldWins[0] = win\nlocal W = {}\n"
    .. "function W.before(self)\n" .. cut(WW, "        _holdWorldView(win)\n        -- (One list: columns close when it is turned on", "        if #(win._mcSelected or {}) == 0 and self._colStates then")
    .. cut(WW, "        if #(win._mcSelected or {}) == 0 and self._colStates then\n            exitWorldMC(win, self)", "\n        end\n") .. "\n        end\nend\n"
    .. "function W.list(self)\n" .. cut(WW, "        local colsBefore = self._colStates\n", "        if ZeD.ContainerControls then\n            local okF") .. "end\n"
    .. "function W.foot(self)\n" .. cut(WW, "        if ZeD.ContainerControls then\n            local okF", "        -- the controller's stops (a function of its own") .. "end\n"
    .. "function W.side(invW)\n" .. cut(WW, "        if invW <= 0 and content._focusRefresh then", "        containerStrip:setVisible(not win._rolled)") .. "end\n"
    .. "function W.rolled()\nlocal Focus, containerStrip = ZeD.Input.Focus, win._containerStrip\n" .. cut(WW, "            Focus.setRingZoneElements(win, \"worldMainInv\", {})\n            Focus.setZoneFocusable(win, \"worldMainInv\", false)\n            local el = ZeD.Curtain", "        end,\n") .. "end\n"
    .. cut(WW, "    content._listStopsRefresh = function(self, Focus, waits)\n", "    content._focusRefresh = function(self)")
    .. "function W.stops(self, waits) content._listStopsRefresh(self, ZeD.Input.Focus, waits) end\n"
    .. "W.sync, W.toggle, W.alone, W.exit, W.close = _syncWorldRingZones, mcToggleWorldContainer, ZeD_WorldWindow._showAlone, exitWorldMC, ZeD_WorldWindow.closeColumns\nreturn W\n"

-- opts: grid, n (things in each container), names (how many containers besides the window's own)
local function open(side, opts)
    opts = opts or {}
    local char = side == "char"
    local S = { side = side }
    local win = { _activeTab = "loot", _mainVisible = true, _mcSelected = {}, _playerObj = PLAYER, playerNum = 0, _baseInvW = 372,
        _anchorRightEdge = 900, minimumWidth = 0, x = char and 456 or 960, width = 444, _drawerEffW = 0, _invDrawerOpen = true,
        _kind = side, _activeContainer = 1, _zedLabel = side }
    function win:getWidth() return self.width end
    function win:setWidth(v) self.width = v end
    function win:getX() return self.x end
    function win:setX(v) self.x = v end
    function win:getY() return 100 end
    function win:getBodyY() return 26 end
    function win:isVisible() return true end
    -- the Character window's own inventory first; the World window's Floor last
    local sizes = opts.sizes or { 14, 9, 11, 7 }
    local names = char and { "main", "bagA", "bagB", "bagC" } or { "crateA", "crateB", "crateC", "floor" }
    win._containers = {}
    for i, nm in ipairs(names) do
        S[nm] = box(nm, sizes[i])
        win._containers[i] = { inventory = S[nm], name = nm, isMain = char and i == 1 or nil, isFloor = (not char and i == 4) or nil }
        S[nm].at = i
    end
    if opts.floorAlone then win._activeContainer = 4 end
    local content = { _playerObj = PLAYER, _inventory = win._containers[win._activeContainer].inventory, _selectedItems = {}, _sortCol = "name", _sortAsc = true,
        _collapsedGroups = {}, _expandedStacks = {}, grid = opts.grid, w = 372, seen = {}, heads = {} }
    content._scroll = ZeD.Molecules.ScrollbarState:new()
    function content:getWidth() return self.w end
    function content:getHeight() return H end
    function content:getX() return 36 end
    function content:getY() return 26 end
    content.foot, content._ccWin, content.zones = opts.foot, win, {}
    if opts.foot then content._ccSide = side end
    MAIN = char and S.main or box("mine", 4)
    OTHER = char and opts.foot and { _mainContent = { _ccEntry = {}, _inventory = box("across", 5) }, _containers = {} } or nil
    function content:clearHitZones() self.zones = {} end
    function content:addHitZone(id, x, y, w, h) self.zones[#self.zones + 1] = { id = id, x = x, y = y, w = w, h = h } end
    function content:getMouseX() return self.mx or -1 end
    function content:getMouseY() return self.my or -1 end
    function content:isMouseOver() return self.mx ~= nil end
    content.drawRect, content.drawRectBorder, content.drawText, content.setStencilRect, content.clearStencilRect = noop, noop, noop, noop, noop
    function content:isVisible() return true end
    local function strip(x)
        return { getX = function() return x() end, getY = function() return 26 end, isVisible = function() return true end,
                 getWidth = function() return 36 end, getHeight = function() return H end }
    end
    win._mainContent, win._contentPanel = content, content
    win._containerStrip = strip(function() return char and win.width - 36 or 0 end)
    win._tabStripPanel, win._actionTabStrip = strip(function() return 0 end), strip(function() return win.width - 36 end)
    win._stripLay = { listY = 40, scroll = 0, listH = 400, entries = char and { 2, 3, 4 } or { 1, 2, 3 } }
    local tabs = { { id = "tab:loot", x = 0, y = 0, w = 36, h = 400 } }
    local z = char and { "charTabBar", "charTabContent", "charMainInv", "charItemCard", "charContainerStrip" }
        or { "worldContainerStrip", "worldMainInv", "worldItemCard", "worldTabContent", "worldTabBar" }
    win._focusRing = {}
    for i, name in ipairs(z) do
        local t = name:sub(-6) == "TabBar"
        win._focusRing[i] = { zone = name, focusable = t, elements = t and tabs or {}, focusedElementIdx = 1 }
    end
    win._focusIdx = char and 3 or 2
    win._focusEntryZone = char and "charMainInv" or "worldMainInv"
    local chunk = assert(loadstring(char and charCode or worldCode, "@" .. side))
    local W = chunk(win, content, R)
    S.win, S.content, S.W = win, content, W
    -- (what the controller reads between frames: the stops that waited for the mouse)
    win._focusFresh = function() if win._invStopsStale or win._sideStopsStale then W.stops(content, false) end end

    function S.frame(n)
        for _ = 1, n or 1 do
            NOW = NOW + 16
            local waits = Focus.stopsMayWait(win)
            if char then content.w = win.width - 72 end   -- (its drawer sets the list's width before the list draws, the World's after)
            content.seen, content.heads = {}, {}
            if W.before then W.before(content) end
            W.list(content)
            if opts.foot then W.foot(content) end
            W.stops(content, waits)
            if not char then content.w = win.width - 72 end
            soonTick()
        end
    end
    local function zone(name) for _, q in ipairs(win._focusRing) do if q.zone == name then return q end end end
    -- the foot's stops, by their button: nil when it has none
    function S.footStops()
        local q, t = zone(side .. "Ctl"), {}
        for i, e in ipairs(q and q.focusable and q.elements or {}) do t[i] = e.ccKey end
        return #t > 0 and table.concat(t, " ") or nil
    end
    function S.footZones()   -- (what a click can land on)
        local n = 0
        for _, q in ipairs(content.zones) do if tostring(q.id):sub(1, 3) == "cc:" then n = n + 1 end end
        return n
    end
    -- the D-pad down n times, then A on what it is on: what that was
    function S.downA(n)
        for _ = 1, n do win._navLast = nil; Focus.dispatchJoypadDir(win, "down"); S.frame() end
        local e, q = Focus.getFocusedElement(win), Focus.getFocusedZone(win)
        MOVED = 0
        if e and e.onActivate and not e.item then e.onActivate(win, e) end
        return e and (e.item and e.item.name or tostring(q.zone .. " " .. tostring(e.id))) or "nothing"
    end
    -- the focus put on a thing's row, or on a container's button
    function S.on(it)
        for zi, q in ipairs(win._focusRing) do
            if q.focusable then
                for ei, e in ipairs(q.elements) do
                    if e.item == it then
                        win._focusIdx, q.focusedElementIdx, win._navLast = zi, ei, nil
                        if e.onFocus then e.onFocus(win, e) end
                        S.frame()
                        return true
                    end
                end
            end
        end
        return false
    end
    function S.button(name)
        local q = zone(char and "charContainerStrip" or "worldContainerStrip")
        for ei, e in ipairs(q.elements) do
            if e.containerIdx == S[name].at then
                for zi, x in ipairs(win._focusRing) do if x == q then win._focusIdx = zi end end
                q.focusedElementIdx, win._navLast = ei, nil
                return e
            end
        end
        error("no button " .. name)
    end
    function S.tapA(name) local e = S.button(name); e.onActivate(win, e); S.frame(4) end
    function S.holdA(name) local e = S.button(name); e.onHoldActivate(win, e); S.frame(4) end
    function S.click(name) W.alone(win, content, S[name].at); S.frame(4) end
    function S.ctrl(name) W.toggle(win, content, S[name].at); S.frame(4) end
    -- where a press goes: the thing's name, the button's, or what the stop is
    local function word(z2, el, id)
        if not z2 then return "nothing" end
        if el and el.item then return el.item.name end
        if el and el.containerIdx and z2:find("Strip") then return "button " .. win._containers[el.containerIdx].name end
        return z2 == "window" and z2 or tostring(id)
    end
    function S.look(dir)
        win._navLast = nil
        local p = Focus.previewMove(win, dir)
        return p.err and "threw" or word(p.zone, p.el, p.id)
    end
    function S.shown()   -- the lists on screen, left to right
        local t = {}
        for i, h in ipairs(content.heads) do t[i] = h.inv.name end
        return table.concat(t, "+")
    end
    -- the rule: every thing's stop where the thing is, every thing in sight with a stop. nil when it holds
    function S.wrong()
        local has = {}
        for _, q in ipairs(win._focusRing) do
            if q.focusable then
                for _, e in ipairs(q.elements) do
                    local key = e.item or (e.isViewToggle and e.id) or (e.ccKey and "cc:" .. e.ccKey)
                    if key then
                        local at = content.seen[key]
                        local name = e.item and e.item.name or key
                        if at then
                            if has[key] and not char then return q.zone .. ": " .. name .. " has a stop in another list's too" end
                            has[key] = true
                            local inX = e.x >= at.x - 0.5 and e.x + e.w <= at.x + at.w + BAR + 0.5
                            if not inX or math.abs(e.y - at.y) > 0.5 then
                                return string.format("%s: %s's stop at %d,%d, the thing at %d,%d", q.zone, name, e.x, e.y, at.x, at.y)
                            end
                        else
                            local on = false
                            for _, h in ipairs(content.heads) do if e.item and h.inv == e.item:getContainer() then on = true end end
                            if not on then return q.zone .. ": " .. name .. " is not on screen" end
                            if not e.offscreen then return q.zone .. ": " .. name .. " is out of sight and its stop does not say so" end
                        end
                    end
                end
            end
        end
        for key in pairs(content.seen) do
            if not has[key] then return (type(key) == "table" and key.name or key) .. " has no stop" end
        end
        return nil
    end
    Focus.claimFocus(win)
    Focus.padUsed(0)
    W.sync(win, content)
    S.frame(3)
    return S
end
local SIDES = { "char", "world" }
local VIEWS = { { "list", false }, { "grid", true } }
-- the window's own list and two others, by window
local NAMES = { char = { "main", "bagA", "bagB", "bagC" }, world = { "crateA", "crateB", "crateC", "floor" } }

do
    local w = open("char")
    check("SIM: the Character window's list opens and the rule holds", w.shown() == "main" and w.wrong() == nil, w.wrong())
    w = open("world")
    check("SIM: the World window's too", w.shown() == "crateA" and w.wrong() == nil, w.wrong())
    check("SIM: a row's Down is the row below", w.on(w.crateA.things[2]) and w.look("down") == "crateA3", w.look("down"))
end

-- ---------------------------------------------------------------------------
section("BESIDE")
-- ---------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
    local own, a, b = NAMES[side][1], NAMES[side][2], NAMES[side][3]
    for _, v in ipairs(VIEWS) do
        local tag = "BESIDE (" .. side .. ", " .. v[1] .. "): "
        local w = open(side, { grid = v[2] })
        w.holdA(a)
        check(tag .. "two: every stop where its thing is", w.wrong() == nil, w.wrong())
        -- (a row, or the last cell of a grid's row; back from the first)
        local function edge(name, last)
            local best
            for _, it in ipairs(w[name].things) do
                local s = w.content.seen[it]
                if s and s.r == 1 and (not best or (last and s.c > w.content.seen[best].c)) then best = it end
            end
            return best
        end
        w.on(edge(a, true))
        local to = w.look("right")
        check(tag .. "two: Right from the left list goes to the right one", to:find("^" .. own) ~= nil, to)
        w.on(edge(own, false))
        to = w.look("left")
        check(tag .. "two: Left from the right list goes to the left one", to:find("^" .. a) ~= nil, to)
        w.on(edge(own, true))
        to = w.look("right")
        check(tag .. "two: Right from the right list leaves the lists", to:find(side == "char" and "^button" or "^tab") ~= nil, to)
        w.holdA(b)
        check(tag .. "three: every stop where its thing is", w.shown() == a .. "+" .. b .. "+" .. own and w.wrong() == nil, w.wrong() or w.shown())
        w.on(edge(b, true))
        to = w.look("right")
        check(tag .. "three: Right from the middle one goes to the last", to:find("^" .. own) ~= nil, to)
        w.on(edge(own, false))
        to = w.look("left")
        check(tag .. "three: Left from the last goes to the middle one", to:find("^" .. b) ~= nil, to)
        -- (no room to widen, a small screen: three lists turned to two in the same width)
        w = open(side, { grid = v[2] })
        w.holdA(a); w.holdA(b)
        local wide = w.win.width
        w.win.setWidth = noop
        w.holdA(a)
        check(tag .. "three to two in the same width: every stop where its thing is", w.win.width == wide and w.shown() == b .. "+" .. own and w.wrong() == nil, w.wrong() or w.shown())
    end
end

-- ---------------------------------------------------------------------------
section("ONE")
-- ---------------------------------------------------------------------------
-- the window's own list beside one, then hidden: A held on it (the Character window's inventory, the World window's Floor)
for _, side in ipairs(SIDES) do
    local own = side == "char" and "main" or "floor"
    local a = NAMES[side][2]
    for _, v in ipairs(VIEWS) do
        local tag = "ONE (" .. side .. ", " .. v[1] .. "): "
        local w = open(side, { grid = v[2], floorAlone = true, sizes = side == "char" and { 14, 60, 11, 7 } or { 9, 60, 11, 14 } })
        w.holdA(a)
        check(tag .. "two lists side by side", w.shown() == a .. "+" .. own, w.shown())
        w.holdA(own)
        check(tag .. "the window's own let go: the other alone", w.shown() == a and #w.win._mcSelected == 1, w.shown())
        check(tag .. "every stop where its thing is", w.wrong() == nil, w.wrong())
        check(tag .. "with its heading's button", w.content.seen["view:grid:" .. a] ~= nil)
        local t = w[a].things
        w.on(t[2])
        if v[2] then
            local cols = 0
            for i = 1, #t do if w.content.seen[t[i]] and w.content.seen[t[i]].r == 0 then cols = i end end
            check(tag .. "Right is the next cell", w.look("right") == a .. "3", w.look("right"))
            check(tag .. "Down is the cell below", w.look("down") == a .. (2 + cols), w.look("down") .. ", " .. cols .. " in a row")
        else
            check(tag .. "Down is the next row", w.look("down") == a .. "3", w.look("down"))
        end
        w.on(t[1])
        check(tag .. "Left from its edge leaves the list, never the row it is on", not w.look("left"):find("^" .. a), w.look("left"))
        -- scrolled to its foot: the row after the last on show is the next thing, and Right leaves from any row
        w.content._colStates[1].scroll.scrollPos = 1
        w.frame(2)
        check(tag .. "scrolled down, every stop where its thing is", w.wrong() == nil, w.wrong())
        w.holdA(own)
        check(tag .. "the window's own back beside it", w.shown() == a .. "+" .. own and w.wrong() == nil, w.wrong() or w.shown())
    end
end

-- ---------------------------------------------------------------------------
section("HEADING")
-- ---------------------------------------------------------------------------
for _, how in ipairs({ "ctrl", "holdA" }) do
    for _, v in ipairs(VIEWS) do
        local tag = "HEADING (" .. how .. ", " .. v[1] .. "): "
        local w = open("world", { grid = v[2] })
        w[how]("crateA")
        local h = w.content.heads[1]
        check(tag .. "the crate on show alone", w.shown() == "crateA", w.shown())
        check(tag .. "its name and its weight over the list", h.info and h.info.name == "crateA" and h.info.stats == "14 / 10" and h.info.count ~= "", h.info and h.info.name or "no heading")
        check(tag .. "the view button", w.content.seen["view:grid:crateA"] ~= nil)
        check(tag .. "the title is the crate's name", w.win._titleBase == "crateA", w.win._titleBase)
        check(tag .. "the foot's buttons are for it, as for one list", w.content._ccEntry == w.win._containers[1])
        check(tag .. "the stops are where the rows are", w.wrong() == nil, w.wrong())
        w.content._selectedItems[w.crateA.things[1]], w.content._selectedItems[w.crateA.things[2]] = true, true
        w.frame(2)
        check(tag .. "two picked are counted", tostring(w.win._statusLine):find("2", 1, true) ~= nil, w.win._statusLine)
        w[how]("crateB")
        check(tag .. "a second crate goes beside it", w.shown() == "crateA+crateB", w.shown())
        check(tag .. "and the title counts two", w.win._titleBase == "UI_ZeD_World_ContainersMany:2", w.win._titleBase)
        w[how]("crateB")
        h = w.content.heads[1]
        check(tag .. "that one let go, the crate with its heading again", w.shown() == "crateA" and h.info and h.info.name == "crateA", h.info and h.info.name or "no heading")
        w[how]("crateA")
        check(tag .. "let go too, the one list as it was", w.shown() == "crateA" and #w.win._mcSelected == 0 and w.content.heads[1].info.name == "crateA", w.shown())
        check(tag .. "and its stops", w.wrong() == nil, w.wrong())
    end
end

-- ---------------------------------------------------------------------------
section("PICKED")
-- ---------------------------------------------------------------------------
for _, v in ipairs(VIEWS) do
    local tag = "PICKED (" .. v[1] .. "): "
    local w = open("world", { grid = v[2], sizes = { 60, 9, 11, 7 } })
    w.holdA("crateB")
    check(tag .. "two lists side by side", w.shown() == "crateB+crateA" and w.wrong() == nil, w.wrong() or w.shown())
    w.holdA("crateA")
    check(tag .. "the one on show picked too: the same lists, a stop for each thing", w.shown() == "crateB+crateA" and #w.win._mcSelected == 2 and w.wrong() == nil, w.wrong() or w.shown())
    w.content._colStates[2].scroll.scrollPos = 1
    w.frame(2)
    check(tag .. "scrolled", w.wrong() == nil, w.wrong())
    w.holdA("crateA")
    check(tag .. "let go again: the same lists, and its stops", w.shown() == "crateB+crateA" and #w.win._mcSelected == 1 and w.wrong() == nil, w.wrong() or w.shown())
    w.on(w.crateB.things[v[2] and 4 or 3])
    local to = w.look("right")
    check(tag .. "Right from the left list goes to it", to:find("^crateA") ~= nil, to)
end

-- ---------------------------------------------------------------------------
section("WALK")
-- ---------------------------------------------------------------------------
for _, c in ipairs({
    { "char", "one list", {}, "main" },
    { "char", "a bag beside the main list, on the bag", { "bagA" }, "bagA" },
    { "char", "a bag beside the main list, on the main list", { "bagA" }, "main" },
    { "char", "a bag, the main list let go", { "bagA", "main" }, "bagA" },
    { "char", "two bags, the main list let go, on the left", { "bagA", "bagB", "main" }, "bagA" },
    { "char", "two bags, the main list let go, on the right", { "bagA", "bagB", "main" }, "bagB" },
    { "world", "one list", {}, "crateA" },
    { "world", "a crate beside the one on show, on the crate", { "crateB" }, "crateB" },
    { "world", "a crate beside the one on show, on that", { "crateB" }, "crateA" },
    { "world", "both picked, on the left", { "crateB", "crateA" }, "crateB" },
    { "world", "both picked, on the right", { "crateB", "crateA" }, "crateA" },
    { "world", "the one on show picked", { "crateA" }, "crateA" },
}) do
    for _, v in ipairs(VIEWS) do
        local w = open(c[1], { grid = v[2], sizes = { 60, 60, 60, 60 } })
        for _, name in ipairs(c[3]) do w.holdA(name) end
        w.on(w[c[4]].things[1])
        local bad, was, steps = nil, nil, 0
        for i = 1, 70 do
            w.win._navLast = nil
            Focus.dispatchJoypadDir(w.win, "down")
            w.frame(3)
            local it = (Focus.getFocusedElement(w.win) or {}).item
            if it == nil or it == was then break end   -- (the list's foot)
            was, steps = it, steps + 1
            if it:getContainer() ~= w[c[4]] then bad = "on to " .. it.name
            elseif not w.content.seen[it] then bad = it.name .. " is out of sight"
            elseif w.content._gpFocusedRowItem ~= it then bad = it.name .. " has no mark" end
            if bad then break end
        end
        check("WALK (" .. c[1] .. ", " .. v[1] .. "): " .. c[2] .. ": Down to its foot, the row in sight and marked", bad == nil and w.content.seen[w[c[4]].things[60]] ~= nil and steps >= (v[2] and 6 or 59),
            bad or ("stopped after " .. steps .. " on " .. tostring(was and was.name)))
    end
end

-- ---------------------------------------------------------------------------
section("CLOSED")
-- ---------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
    local own, a, b = NAMES[side][1], NAMES[side][2], NAMES[side][3]
    for _, v in ipairs(VIEWS) do
        local tag = "CLOSED (" .. side .. ", " .. v[1] .. "): "
        -- (what Right means from a row of the one list: the Character window's bags, the World window's tabs)
        local function alone(w, name, what)
            check(tag .. what .. ": that list alone", w.shown() == name, w.shown())
            check(tag .. what .. ": no stop but its own", w.wrong() == nil, w.wrong())
            for _, q in ipairs(w.win._focusRing) do
                if q.zone:find("MC%d+$") then check(tag .. what .. ": no list's stops left over", false, q.zone) end
            end
            if not v[2] then
                w.on(w[name].things[3])
                local to = w.look("right")
                check(tag .. what .. ": Right from a row leaves the list", to:find(side == "char" and "^button" or "^tab") ~= nil, to)
            end
        end
        for _, pick in ipairs({ own, a, b }) do
            local w = open(side, { grid = v[2] })
            w.holdA(a)
            check(tag .. "two lists side by side", w.shown() == a .. "+" .. own, w.shown())
            check(tag .. "their stops where they are", w.wrong() == nil, w.wrong())
            w.tapA(pick)
            local at = Focus.getFocusedElement(w.win)
            check(tag .. "A on " .. pick .. "'s button: the focus on its first row", at and at.item == w[pick].things[1], at and at.id)
            alone(w, pick, "A on " .. pick .. "'s button")
        end
        local w = open(side, { grid = v[2] })
        w.holdA(a)
        w.holdA(a)
        local at = Focus.getFocusedElement(w.win)
        check(tag .. "A held on the last column's button: the focus stays on the button", at and at.containerIdx == w[a].at, at and at.id)
        alone(w, own, "A held on the last column's button")
        w = open(side, { grid = v[2] })
        w.holdA(a)
        w.win.setWidth = noop   -- (no room to give or take: the same width with one list as with two)
        w.holdA(a)
        alone(w, own, "the same in a window that keeps its width")
        w = open(side, { grid = v[2] })
        w.holdA(a)
        w.W.close(w.win)
        w.frame(4)
        alone(w, own, "closed by Go to saved position")
        w = open(side, { grid = v[2] })
        w.holdA(a)
        w.on(w[a].things[2])
        w.click(b)
        alone(w, b, "a click on another container")
        if side == "world" then
            w = open(side, { grid = v[2] })
            w.holdA(a)
            ZeD_WorldWindow.selectContainer(w[b], nil, 0)
            w.frame(4)
            alone(w, b, "a crate clicked in the world")
            w = open(side, { grid = v[2] })
            w.holdA(a)
            w.win._containers[0] = { inventory = box("near", 6), name = "near", isNearby = true }
            w.win._activeContainer, ONELIST = 0, true
            w.frame(4)
            check(tag .. "One list turned on: no list's stops left over", w.wrong() == nil and w.shown() == "near", w.wrong() or w.shown())
            ONELIST = false
        end
    end
end

-- ---------------------------------------------------------------------------
section("FOOT")
-- ---------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
    local own, a, b = NAMES[side][1], NAMES[side][2], NAMES[side][3]
    local all = side == "char" and "xfer" or "take"   -- (Transfer all, Take all)
    for _, v in ipairs(VIEWS) do
        local tag = "FOOT (" .. side .. ", " .. v[1] .. "): "
        local w = open(side, { grid = v[2], foot = true })
        local n = #w[own].things
        local stops = w.footStops()
        check(tag .. "SIM: one list: its buttons are stops and clicks, where they are drawn", stops and stops:find(all, 1, true) and w.footZones() > 0 and w.wrong() == nil, w.wrong() or stops)
        w.on(w[own].things[n])
        local on = w.downA(1)
        check(tag .. "SIM: Down past the last row is " .. all .. ", and A on it moves them all", on:find(all .. "$") and MOVED == n, on .. ", " .. MOVED .. " moved")
        -- a second list beside it: the foot is gone
        w.holdA(a)
        check(tag .. "two lists: no stop on a button that is not drawn", w.footStops() == nil, w.footStops())
        check(tag .. "two lists: every stop where its thing is", w.shown() == a .. "+" .. own and w.wrong() == nil, w.wrong() or w.shown())
        check(tag .. "two lists: no click on one", w.footZones() == 0, w.footZones())
        for _, name in ipairs({ a, own }) do
            local t = w[name].things
            w.on(t[#t])
            on = w.downA(1)
            if side == "char" then
                check(tag .. "Down past " .. name .. "'s last row stays on it, and A moves nothing", on == t[#t].name and MOVED == 0, on .. ", " .. MOVED .. " moved")
            else
                check(tag .. "Down past " .. name .. "'s last row is that list's own Take all, and A takes from it", on:find("view:lootall:" .. name, 1, true) ~= nil and MOVED == #t, on .. ", " .. MOVED .. " moved")
            end
        end
        -- three, and back to two in a window that keeps its width
        w.holdA(b)
        check(tag .. "three lists: the same", w.footStops() == nil and w.wrong() == nil, w.wrong())
        w.holdA(b); w.holdA(a)
        -- one again
        check(tag .. "one list again: its buttons as they were", w.shown() == own and w.footStops() == stops and w.footZones() > 0 and w.wrong() == nil, w.wrong() or w.footStops())
        w.on(w[own].things[n])
        on = w.downA(1)
        check(tag .. "and A on " .. all .. " moves them all again", on:find(all .. "$") and MOVED == n, on .. ", " .. MOVED .. " moved")
        -- the pad on the foot as a Ctrl-click puts a list beside it: to a row in sight
        w.ctrl(a)
        local z = Focus.getFocusedZone(w.win)
        check(tag .. "the pad on it as a click puts a list beside it: it goes to a list", z and (z.zone:find("MainInv$") or z.zone:find("MC%d+$")) and Focus.getFocusedElement(w.win) ~= nil, z and z.zone)
        -- the list rolled up beside a tab (WindowCurtain.lua), and hidden beside one: the foot is not on screen either
        for _, how in ipairs({ "rolled up", "hidden" }) do
            w = open(side, { grid = v[2], foot = true })
            w.win._activeTab, w.win._rolled = "health", how == "rolled up" or nil
            for _ = 1, 3 do
                if w.win._rolled then w.W.rolled() end
                w.W.side(0)
            end
            check(tag .. "the list " .. how .. " beside a tab: no stop on its buttons", w.footStops() == nil, w.footStops())
            w.win._activeTab, w.win._rolled = "loot", nil
            w.frame(3)
            check(tag .. "down again: they are back", w.footStops() == stops, w.footStops())
        end
        -- more buttons than fit: the foot scrolls sideways under the wheel, and only while it is there
        WIDE = true
        w = open(side, { grid = v[2], foot = true })
        w.content.mx, w.content.my = 100, H - 15
        check(tag .. "SIM: buttons wider than the list: the wheel over them is theirs", CT.wheel(w.content, 1) == true)
        w.holdA(a)
        check(tag .. "two lists: the wheel there is the list's", CT.wheel(w.content, 1) == false)
        WIDE = false
    end
end
-- the Worn and held line stands in a column too
do
    WORN = true
    local w = open("char", { foot = true, sizes = { 6, 3, 4, 5 } })
    check("FOOT: SIM: the Worn and held line under the one list", w.footStops():find("wornline", 1, true) ~= nil and w.wrong() == nil, w.wrong() or w.footStops())
    w.holdA("bagA")
    check("FOOT: beside a bag it is the foot's only stop, where it is drawn", w.footStops() == "wornline" and w.wrong() == nil, w.wrong() or w.footStops())
    check("FOOT: and a click on it finds it", w.footZones() == 1, w.footZones())
    local tab = nil
    ZeD_CharacterWindow.openTab = function(_, id) tab = id end
    for _, q in ipairs(w.win._focusRing) do if q.zone == "charCtl" then q.elements[1].onActivate(w.win, q.elements[1]) end end
    check("FOOT: A on it opens the Equipment tab", tab == "equip", tab)
    w.holdA("bagB"); w.holdA("main")
    check("FOOT: his own list let go, two bags left: no stop on a line that is not there", w.shown() == "bagA+bagB" and w.footStops() == nil, w.footStops())
    check("FOOT: and no list's stops but those", w.wrong() == nil, w.wrong())
    w.holdA("bagA"); w.holdA("bagB")
    w.tapA("main")
    check("FOOT: his own list alone again: the line and the buttons", w.shown() == "main" and w.footStops():find("xfer", 1, true) and w.footStops():find("wornline", 1, true) and w.wrong() == nil, w.wrong() or w.footStops())
    WORN = false
end

-- ---------------------------------------------------------------------------
section("ANY")
-- ---------------------------------------------------------------------------
for _, foot in ipairs({ false, true }) do
    local SEED = 20261223
    local function rnd(n) SEED = (SEED * 16807) % 2147483647; return SEED % n + 1 end
    for _, side in ipairs(SIDES) do
        for _, v in ipairs(VIEWS) do
            local w = open(side, { grid = v[2], sizes = { 22, 9, 40, 0 }, foot = foot })
            local bad, trail = nil, {}
            for i = 1, 400 do
                local what, name = rnd(7), NAMES[side][rnd(4)]
                PAD = rnd(4) > 1
                if PAD then Focus.padUsed(0) end
                local did
                if what <= 2 then w.tapA(name); did = "A " .. name
                elseif what <= 4 then w.holdA(name); did = "hold A " .. name
                elseif what == 5 then w.click(name); did = "click " .. name
                elseif what == 6 then w.ctrl(name); did = "Ctrl " .. name
                else
                    local cs = w.content._colStates
                    local s = cs and cs[rnd(#cs)].scroll or w.content._scroll
                    s.scrollPos = (rnd(11) - 1) / 10
                    did = "scroll"
                end
                trail[#trail + 1] = did
                w.frame(3)
                w.win._focusFresh(w.win)
                local e = w.wrong()
                -- (a list with nothing in it has no row to stand on)
                if e then bad = "step " .. i .. ", " .. table.concat(trail, ", ", math.max(1, #trail - 3)) .. ": " .. e; break end
            end
            PAD = true
            check("ANY (" .. side .. ", " .. v[1] .. (foot and ", with the foot" or "") .. "): 400 presses, every stop where its thing is after each", bad == nil, bad)
        end
    end
end

print(string.format("columns_pad_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
