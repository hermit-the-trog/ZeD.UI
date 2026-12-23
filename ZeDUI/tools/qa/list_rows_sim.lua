-- ZeDUI/tools/qa/list_rows_sim.lua  (1.2, Dec 22 2026, Build): the lists' rows on tapes of their own, the whole list that
-- holds a place for each, and a window's list side at rest: InventoryRenderer.lua's own code for the three (cut from the
-- file) on the real DrawTape.lua and ZeD_Surface.lua, with a small list drawn beside it for real each redraw.
--   SAME    call for call, click zone for click zone: at rest, scrolled, picked, a stack open, the pointer on a row, on a
--           heading and on the bar, a thing waiting and one moving, a button held, the controller's row
--   COST    how many rows are worked out: none at rest but a few in turn; none when a thing leaves the list and the rest
--           move up; only the pointer's; the picked ones at once after a press
--   TURN    a list that is built anew all the time still looks at every row in turn
--   HEAL    a row with a call the tape does not know is drawn for real, the rest plays; a row that failed half way
--   REST    the side at rest: the list is one call of it; what is told of shows at once, the rest within a quarter second
-- What it can't show: the real rows' words and pictures; that is collections/look_tape.lua, in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/list_rows_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]list_rows_sim%.lua$", "")
local CL = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
function require() end
local NOW, DOWN, MX, MY = 100000, {}, -1, -1
getTimestampMs = function() return NOW end
isMouseButtonDown = function(b) return DOWN[b] == true end
getNumActivePlayers = function() return 1 end
getCore = function() return { isKey = function() return false end } end
Events = {}
local EV = {}
for _, n in ipairs({ "OnKeyPressed", "OnKeyStartPressed", "OnMouseDown", "OnRightMouseDown", "OnPreUIDraw", "OnPostUIDraw" }) do
    EV[n] = {}
    Events[n] = { Add = function(f) table.insert(EV[n], f) end }
end
local function fire(n, ...) for _, f in ipairs(EV[n]) do f(...) end end
ISUIElement = { setStencilRect = function(s, ...) return s.javaObject:setStencilRect(...) end,
    clearStencilRect = function(s) return s.javaObject:clearStencilRect() end }
local PAD = { win = nil, cues = false, item = nil }
ZeD = { T = { name = "dark", px = function(n) return n end }, InventoryRenderer = { WORN_KEY = "worn" }, InvTip = {}, Atoms = { covered = function() return false end } }
ZeD.Input = { Focus = { getFocusedWindow = function() return PAD.win end, cuesVisible = function() return PAD.cues end }, Detector = {} }
local QUEUE = nil
ZeD.InvTip.queueMap = function() return QUEUE end
ZeD.playerNumOf = function() return 0 end
assert(loadfile(CL .. "ZeD_Surface.lua"))()
assert(loadfile(CL .. "DrawTape.lua"))()
local DT = ZeD.DrawTape

-- ---------------------------------------------------------------------------
-- THE FILE'S OWN CODE
-- ---------------------------------------------------------------------------
local f = assert(io.open(CL .. "InventoryRenderer.lua", "rb"))
local SRC = f:read("*a"):gsub("\r\n", "\n")
f:close()
local function cut(from, to)
    local a = SRC:find(from, 1, true)
    local b = a and SRC:find(to, a + #from, true)
    if not b then error("not found: " .. from .. " .. " .. to) end
    return SRC:sub(a, b - 1)
end
local CODE = [[
local DT, G = ZeD.DrawTape, ...
local _rowKeep, _hardGen = {}, 0
local function ccMarked(self, item) return self._ccMarks[item] == true end
local function cookState(item) return item.cook end
local function cuesOn() return G.pad.cues end
local function padOffHeads() return not G.padOnHeads end
local function gpFocusedItem(item) return G.pad.cues and item == G.pad.item end
local function gpFocusedHead(key) return G.pad.cues and key == G.pad.item end
local function drawGridHint(self) if self._gridHintCand then G.hints = G.hints + 1 end end
]] .. cut("local U = {}\n", "-- One cell: the icon") .. [[
local function drawGridCell(self, GV, item, cx, cy) return G.cell(self, GV, item, cx, cy, U, DT) end
]] .. cut('local WHOLE = "whole list"\n', "-- the band under the list") .. [[
-- a small list, laid out as renderItemList does it: a heading, column words, rows, a scroll bar
local function renderItemList(self)
    local xOff, rowH, contentTop, h, colW = 0, 20, 30, self.h, self.w
    local scroll, st, T, nameX = self._scroll, { a = .1, r = 1, g = 1, b = 1 }, ZeD.T, 40
    local M = self.list.M
    self._stacks, self._headOf, self._childParent, self._catOf = M.stacks, M.headOf, M.childParent, M.catOf
    local total = M.rows * rowH
    local visibleH = h - contentTop
    scroll.y, scroll.height, scroll.visible = contentTop, visibleH, total > visibleH
    local scrollX = scroll.visible and colW - 14 or colW
    scroll.x = scrollX
    self._gv = { on = self.list.grid, key = "box", toggles = {} }
    self._viewToggleRects = self._gv.toggles
    self._gridHintCand = nil
    self._tp = DT.sheet(self, self.list, M, T, xOff, colW, h, scrollX)
    if self._tp then self._tp.q = ZeD.InvTip.queueMap(self) end
    if listTaped(self, scroll) then return end
    if not self.plain then G.heads = G.heads + 1 end
    self:drawText(self._containerInfo.name, 4, 4, 1, 1, 1, 1, "F4")
    ZeD.Surface.claim(self, 0, 20, colW, 10)
    self:clearHitZones()
    self._gv.toggles[1] = { id = "view", x = 80 }
    self:addHitZone("hdr:name", 0, 20, colW, 10)
    self:setStencilRect(0, contentTop, scrollX, visibleH)
    local itemRenderYMap = {}
    self._itemRenderYMap = itemRenderYMap
    local y = contentTop - math.floor(scroll.scrollPos * math.max(0, total - visibleH))
    local rowIdx = 0
    local selectedItems = self._selectedItems
    local mx, my = self:getMouseX(), self:getMouseY()
    local localMx = mx - xOff
    local mouseInCol = localMx >= 0 and localMx < colW and my >= 0 and my < h
    local function dR(x, y1, w, ht, a, r, g, b) self:drawRect(xOff + x, y1, w, ht, a, r, g, b) end
    local function hZ(id, x, y1, w, ht) self:addHitZone(id, xOff + x, y1, w, ht) end
    local function drawHeadRow(hs, hfo, pointed)
        if pointed or hfo then dR(0, y, scrollX, rowH, .3, 1, 1, 0) end
        self:drawText(hs.rep.name .. " (" .. hs.count .. ")", nameX, y + 3, 1, 1, 1, 1, "F2")
    end
    local function drawRowBody(item, stackInfo, isSelected, pointed)
        if not self.plain then G.real = G.real + 1; G.drawn[item] = (G.drawn[item] or 0) + 1 end
        if isSelected then dR(0, y, scrollX, rowH, .5, 0, 0, 1) elseif pointed then dR(0, y, scrollX, rowH, .3, 1, 1, 0) end
        if gpFocusedItem(item) then self:drawRectBorder(0, y, scrollX, rowH, 1, 1, 1, 1) end
        if item.boom then error("boom") end
        if item.odd then self.javaObject:DrawOddThing(1, y) end
        self:drawText(item.name .. (stackInfo and stackInfo.count > 1 and (" x" .. stackInfo.count) or ""), nameX, y + 3, 1, 1, 1, 1, "F2")
        local d = self._tp and self._tp.q
        d = QUEUEMAP() and QUEUEMAP()[item]
        if d then self:drawText("Moving", 90, y + 3, 1, 1, 1, 1, "F1"); if d > 0 then dR(0, y + 18, scrollX * d, 2, 1, 1, .5, 0) end
        else self:drawText(item.cat or "Tool", 90, y + 3, 1, 1, 1, 1, "F1") end
        if item.cook then dR(100, y + 6, item.cook, 4, 1, 1, 0, 0) end
        if pointed and item.book then self._gridHintCand = { key = item } end
    end
]] .. cut("    local function drawItemRow(item, o)", "    -- GRID: the cells draw in drawGridList") .. [[
    if self.list.grid then
        local GV = self._gv
        GV.xOff, GV.sel, GV.mouseIn, GV.lmx, GV.my = xOff, selectedItems, mouseInCol, localMx, my
        for i, item in ipairs(M.flat) do
            local cx, cy = ((i - 1) % 3) * 30, y + math.floor((i - 1) / 3) * 30
            if cy + 30 > contentTop and cy < h then drawGridCell(self, GV, item, cx, cy) end
        end
    else
        for _, item in ipairs(M.flat) do
            if item == M.catAt then
                local hover = mouseInCol and my >= y and my < y + rowH
                U.head(self, y, rowH, hover)
                self:drawText("v Weapons", 4, y + 3, 1, 1, hover and 0 or 1, 1, "F1")
                hZ("cat:w", 0, y, scrollX, rowH)
                y, rowIdx = y + rowH, rowIdx + 1
            end
            drawItemRow(item)
        end
    end
    self:clearStencilRect()
    local onBar = mx >= scroll.x and mx < colW and my >= contentTop
    dR(scroll.x, contentTop + scroll.scrollPos * 50, 14, 20, 1, onBar and 1 or .5, .5, .5)
    drawGridHint(self)
    if self._wlOn then
        listKept(self, scroll, xOff, function(o, mx1, my1, in1)
            y, mx, my, localMx, mouseInCol = o.y, mx1, my1, mx1 - xOff, in1
            selectedItems = self._selectedItems
            drawItemRow(o.item, o)
        end)
    end
end
]] .. cut("-- does the pointer show on the side in a way", "-- ============================================================================\n-- SELECTION HELPERS") .. [[
G.hard = function() _hardGen = _hardGen + 1 end
return renderItemList, U
]]
QUEUEMAP = function() return QUEUE end
local G = { pad = PAD, heads = 0, real = 0, hints = 0, drawn = {} }
function G.cell(self, GV, item, cx, cy, U, tapes)
    local ax, o, op, at = GV.xOff + cx, GV.unit, nil, nil
    if not o then self._rowN = (self._rowN or 0) + 1; self._rowI = self._rowN; if self._wlOn then op, at = tapes.hole(self, cy, ax) end end
    local over = GV.mouseIn and GV.lmx >= cx and GV.lmx < cx + 30 and GV.my >= cy and GV.my < cy + 30 and GV.my >= 30
    local taped, tp = U.taped(self, item, nil, nil, ax, cy, GV.sel[item], over, 1)
    if taped ~= true then
        if not self.plain then G.real = G.real + 1 end
        self:drawRect(ax, cy, 30, 30, over and .5 or .2, 1, 1, GV.sel[item] and 1 or 0)
        self:drawText(item.name, ax + 2, cy + 2, 1, 1, 1, 1, "F5")
        if taped then tp = U.kept(self, item, tp) else tp = nil end
    end
    if o then if not over then o.t = tp end; return end
    if op then tapes.filled(self); U.note(self, op, at, item, tp, ax, ax + 30, cy + 30) end
    self:addHitZone(item, ax, cy, 30, 30)
end
local renderItemList, U = assert(loadstring(CODE, "@list"))(G)

-- ---------------------------------------------------------------------------
-- THE STAND-INS
-- ---------------------------------------------------------------------------
local out = {}
local JAVA = setmetatable({}, { __index = function(_, name)
    return function(_, ...)
        local t = {}
        for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
        out[#out + 1] = name .. " " .. table.concat(t, " ")
        return 0
    end
end })
local claimed = {}
do
    local claim0 = ZeD.Surface.claim
    ZeD.Surface.claim = function(p, x, y, w, h) out[#out + 1] = "claim " .. x .. " " .. y .. " " .. w .. " " .. h; return claim0(p, x, y, w, h) end
end
local Panel = {}
Panel.__index = Panel
function Panel:getWidth() return self.w end
function Panel:getHeight() return self.h end
function Panel:getX() return 5 end
function Panel:getY() return 30 end
function Panel:getMouseX() return MX end
function Panel:getMouseY() return MY end
function Panel:isMouseOver() return MX >= 0 and MX < self.w and MY >= 0 and MY < self.h end
function Panel:drawText(s, x, y, r, g, b, a, font) self.javaObject:DrawText(font, s, x, y, r, g, b, a) end
function Panel:drawRect(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
function Panel:drawRectBorder(x, y, w, h, a, r, g, b)
    self:drawRect(x, y, w, 1, a, r, g, b); self:drawRect(x, y + h - 1, w, 1, a, r, g, b)
end
function Panel:setStencilRect(...) return ISUIElement.setStencilRect(self, ...) end
function Panel:clearStencilRect() return ISUIElement.clearStencilRect(self) end
function Panel:clearHitZones() self._hitZones = {} end
function Panel:addHitZone(id, x, y, w, h) local z = self._hitZones; z[#z + 1] = { id = id, x = x, y = y, w = w, h = h } end

local LIST, WIN = nil, nil
-- the model of a list of things: rows, stacks, the open stack's header
local function build(items, open)
    local M = { flat = {}, stacks = {}, headOf = {}, childParent = {}, catOf = {}, rows = 0 }
    for _, it in ipairs(items) do
        M.flat[#M.flat + 1] = it
        M.rows = M.rows + 1
        M.catOf[it] = it.cat
        if it.n then M.stacks[it] = { key = it.name, count = it.n, rep = it } end
        if open == it then
            M.headOf[it] = { key = it.name, count = 3, rep = it }
            M.rows = M.rows + 1
        end
    end
    M.catAt = items[4]
    M.rows = M.rows + 1
    return M
end
local function things(n)
    local t = {}
    for i = 1, n do t[i] = { name = "Thing " .. i, n = i % 5 == 0 and i or nil } end
    return t
end
local WEIGHT = 10
local function newList(n)
    LIST = { items = things(n) }
    LIST.M = build(LIST.items)
    LIST.getItems = function() return { size = function() return #LIST.items end } end
    LIST.getCapacityWeight = function() return WEIGHT end
end
local A, B      -- the panel under test, and its plain twin, which draws everything for real
local function newPanels(n)
    newList(n or 20)
    WIN = { _containers = { { inventory = LIST } }, _activeContainer = 1, _mcSelected = {} }
    local shared = { w = 100, h = 230, javaObject = JAVA, list = LIST, _selectedItems = {}, _containerInfo = { name = "Crate" },
        _scroll = { scrollPos = 0 }, _hitZones = {}, _inventory = LIST, _ccH = 0, _expandedStacks = {}, _playerObj = {}, parent = WIN, _stillW = 2 }
    A, B = setmetatable({}, Panel), setmetatable({}, Panel)
    for k, v in pairs(shared) do A[k], B[k] = v, v end
    A.own, B.plain = JAVA, true
    G.real, G.heads, G.hints, G.drawn = 0, 0, 0, {}
    QUEUE, PAD.win, PAD.cues, PAD.item, G.padOnHeads, MX, MY, DOWN = nil, nil, false, nil, false, -1, -1, {}
end
local function zones(p)
    for _, z in ipairs(p._hitZones) do out[#out + 1] = "zone " .. tostring(type(z.id) == "table" and z.id.name or z.id) .. " " .. z.x .. " " .. z.y .. " " .. z.w .. " " .. z.h end
    out[#out + 1] = "toggles " .. #(p._viewToggleRects or {})
end
local function draw(p) renderItemList(p) end
-- one redraw: both draw; returns whether they drew the same (and how many rows were worked out)
local bad = nil
local function redraw(ms, drawA)
    NOW = NOW + (ms or 16)
    for i = 1, 1 do fire("OnPreUIDraw") end
    out = {}
    DT.off = true; draw(B); DT.off = false
    zones(B)
    local want = out
    out = {}
    local r0 = G.real
    local ok, e = pcall(drawA or draw, A)
    zones(A)
    fire("OnPostUIDraw")
    local same = #want == #out
    for i = 1, math.min(#want, #out) do if want[i] ~= out[i] then same = false; bad = i .. ": " .. want[i] .. " / " .. out[i]; break end end
    if #want ~= #out and not bad then bad = #want .. " / " .. #out end
    return same, G.real - r0, ok, e
end
local function redraws(n, ms, drawA)
    local all, rows, most = true, 0, 0
    for _ = 1, n do
        local same, r = redraw(ms, drawA)
        all, rows, most = all and same, rows + r, math.max(most, r)
    end
    return all, rows, most
end

-- ---------------------------------------------------------------------------
-- SAME and COST
-- ---------------------------------------------------------------------------
newPanels(20)
local same, rows = redraw()
check("SAME the first draw", same, bad)
local shown = rows
check("COST the first draw works every row in view out", shown == 9, shown)
same, rows = redraws(10)
check("SAME at rest", same, bad); bad = nil
check("COST at rest no row is worked out", rows == 0, rows)
local h0 = G.heads
redraws(12)
check("COST nor the heading", G.heads - h0 <= 1, G.heads - h0)
same, rows, most = redraws(60)
check("SAME over a second", same, bad); bad = nil
check("COST the rows are looked at again a few in a redraw", rows > 0 and most <= 2, rows .. " at most " .. tostring(most))

-- the pointer on a row, moving down the list
MX = 20
local n = 0
for y = 32, 200, 4 do
    MY = y
    local ok, r = redraw()
    if not ok then check("SAME the pointer at " .. y, false, bad); bad = nil end
    n = n + r
end
check("COST the pointer along the list: its own row, and those whose time is up", n < 43 * 2, n)
MX, MY = 20, 60
redraws(3)
h0 = G.heads
same = redraws(10)
check("SAME resting on a row", same, bad); bad = nil
check("COST the heading is not worked out for it", G.heads - h0 <= 1, G.heads - h0)
MY = 95     -- (the category's heading lights)
same = redraws(5)
check("SAME on a heading among the rows", same, bad); bad = nil
MX = 95     -- (the scroll bar)
same = redraws(5)
check("SAME on the scroll bar", same, bad); bad = nil
MX, MY = 20, 25
same = redraws(5)
check("SAME on the column heads", same, bad); bad = nil
MX, MY = -1, -1
redraws(3)

-- scrolled, picked, a stack open
A._scroll.scrollPos = 0.43
same = redraws(5)
check("SAME scrolled", same, bad); bad = nil
A._scroll.scrollPos = 0
redraws(3)
A._selectedItems[LIST.items[3]] = true
A._selectedItems[LIST.items[5]] = true
same, rows = redraws(1)
check("SAME picked", same, bad); bad = nil
check("COST the picked ones are worked out at once, and no more than two in turn", rows >= 2 and rows <= 4, rows)
same = redraws(5)
check("SAME picked, at rest", same, bad); bad = nil
for k in pairs(A._selectedItems) do A._selectedItems[k] = nil end
LIST.M = build(LIST.items, LIST.items[5])
same = redraws(6)
check("SAME a stack open under its header", same, bad); bad = nil
MX, MY = 20, 30 + 5 * 20 + 5
same = redraws(4)
check("SAME the pointer on an open stack's header", same, bad); bad = nil
MX, MY = -1, -1
LIST.M = build(LIST.items)
redraws(4)

-- a thing leaves the list: the others move up, none of them worked out again
redraws(8)
G.drawn = {}
table.remove(LIST.items, 2)
LIST.M = build(LIST.items)
same, rows = redraw()
check("SAME a thing gone, the rest one row up", same, bad); bad = nil
check("COST only the row that came into view (and those whose turn it is)", rows <= 3, rows)
-- forty things leave one after another, a quarter second apart: the list never works its rows out at once
newPanels(60)
redraws(20)
local worst, all, late = 0, true, {}
for k = 1, 40 do
    QUEUE = {}
    for i = 1, 41 - k do QUEUE[LIST.items[i]] = 0 end
    for j = 1, 15 do
        QUEUE[LIST.items[1]] = j / 15
        local ok, r = redraw()
        if k > 1 or j > 1 then worst = math.max(worst, r) end
        all = all and ok
    end
    table.remove(LIST.items, 1)
    LIST.M = build(LIST.items)
end
check("SAME forty things moving out", all, bad); bad = nil
check("COST ... never more than the moving one, the one that came into view and two in turn", worst <= 5, worst)
QUEUE = nil

-- TURN: a list built anew every 200 ms still looks at every row
newPanels(20)
redraws(5)
G.drawn = {}
for _ = 1, 10 do
    LIST.M = build(LIST.items)
    redraws(12)
end
local least = 999
for i = 1, 8 do least = math.min(least, G.drawn[LIST.items[i]] or 0) end
check("TURN every row is looked at though the list is built anew all the time", least >= 2, least)

-- a press on the interface: held, the rows still play; let go, all are looked at again; the picked at once
newPanels(20)
redraws(20)
DOWN[0] = true
MX, MY = 20, 60
G.real = 0
same, rows = redraws(6)
check("SAME a button held on the list", same, bad); bad = nil
check("COST the rows play while it is held", rows <= 6 + 12, rows)
A._selectedItems[LIST.items[2]] = true
LIST.items[2].name = "Renamed"
LIST.items[7].name = "Renamed too"
DOWN[0] = nil
MX, MY = -1, -1
redraws(1)
local at2 = G.drawn[LIST.items[2]]
same = redraws(1)
check("COST what a click did to a picked thing shows in the next redraw", G.drawn[LIST.items[2]] >= 1 and (function()
    for _, l in ipairs(out) do if l:find("Renamed x", 1, true) or l:find("Renamed ", 1, true) then return true end end end)(), at2)
redraws(30)
same = redraw()
check("SAME half a second after a press all is as drawn for real", same, bad); bad = nil
A._selectedItems[LIST.items[2]] = nil
-- a key: everything anew
redraws(10)
LIST.items[4].name = "Keyed"
fire("OnKeyPressed", 30)
same = redraw()
check("SAME a key: at once", same, bad); bad = nil

-- waiting, moving, cooking
redraws(10)
QUEUE = { [LIST.items[1]] = 0.2, [LIST.items[2]] = 0, [LIST.items[3]] = 0 }
all = true
for i = 1, 10 do QUEUE[LIST.items[1]] = 0.2 + i / 20; all = redraw() and all end
check("SAME one moving, two waiting", all, bad); bad = nil
redraws(4)
G.real = 0
_, rows = redraws(5)
check("COST the moving one alone is drawn for real", rows <= 5 + 4, rows)
QUEUE = nil
same = redraws(3)
check("SAME the queue empty again", same, bad); bad = nil
LIST.items[1].cook = 10
LIST.M = build(LIST.items)
redraws(60)
LIST.items[1].cook = 20
redraws(25)
same = redraw()
check("SAME what cooks shows within 0.4 s", same, bad); bad = nil
LIST.items[1].cook = nil
redraws(60)

-- the controller's row
PAD.win, PAD.cues, PAD.item = {}, true, LIST.items[3]
A._gpFocusedRowItem, B._gpFocusedRowItem = LIST.items[3], LIST.items[3]
same = redraws(12)
check("SAME the controller's mark on a row", same, bad); bad = nil
PAD.item = LIST.items[4]
A._gpFocusedRowItem, B._gpFocusedRowItem = LIST.items[4], LIST.items[4]
same = redraws(12)
check("SAME ... on the next one", same, bad); bad = nil
PAD.win, PAD.cues, PAD.item = nil, false, nil
A._gpFocusedRowItem, B._gpFocusedRowItem = nil, nil
same = redraws(12)
check("SAME ... and gone", same, bad); bad = nil

-- the grid
newPanels(24)
LIST.grid = true
same = redraws(20)
check("SAME the grid", same, bad); bad = nil
MX, MY = 45, 75
same = redraws(5)
check("SAME the pointer on a cell", same, bad); bad = nil
MX, MY = -1, -1
redraws(8)
table.remove(LIST.items, 3)
LIST.M = build(LIST.items)
G.real = 0
same, rows = redraw()
check("SAME a thing gone: each cell moves along", same, bad); bad = nil
check("COST ... none worked out but the last and those in turn", rows <= 3, rows)
A._selectedItems[LIST.items[1]] = true
same = redraws(3)
check("SAME a cell picked", same, bad); bad = nil

-- ---------------------------------------------------------------------------
-- HEAL
-- ---------------------------------------------------------------------------
newPanels(20)
LIST.items[2].odd = true
same, rows = redraws(10)
check("HEAL a row with a call no tape knows is drawn as it is", same, bad); bad = nil
_, rows = redraws(5)
check("HEAL ... for real each time, the rest plays", rows >= 5 and rows <= 15, rows)
LIST.items[2].odd = nil
newPanels(20)
redraws(5)
LIST.items[3].boom = true
A._selectedItems[LIST.items[3]] = true
local function safe(p) local ok = pcall(draw, p); if not ok and p == B then return end end
NOW = NOW + 16
fire("OnPreUIDraw")
local okA = pcall(draw, A)
fire("OnPostUIDraw")
check("HEAL a row that fails", not okA)
LIST.items[3].boom = nil
same = redraw()
check("HEAL ... leaves nothing behind for the next redraw", same, bad); bad = nil
same = redraws(5)
check("HEAL ... nor later", same and A.javaObject == JAVA, bad); bad = nil

-- ---------------------------------------------------------------------------
-- REST: the side of the window
-- ---------------------------------------------------------------------------
local sides = 0
local function side(p) sides = sides + 1; renderItemList(p); p:drawText("side", 1, 1, 1, 1, 1, 1, "F1") end
local plain = draw
draw = function(p) if p == B then renderItemList(p); p:drawText("side", 1, 1, 1, 1, 1, 1, "F1") else renderItemList(p) end end
local function rested(p) ZeD.InventoryRenderer.rested(p, WIN, side) end
newPanels(20)
same = redraws(6, 16, rested)
check("REST drawn the same", same, bad); bad = nil
sides = 0
same, rows = redraws(30, 16, rested)
check("REST the same over half a second", same, bad); bad = nil
check("REST the side is drawn for real only now and then", sides <= 5, sides)
check("REST its rows in turn all the same", rows >= 1 and rows <= 30, rows)
-- the pointer on a row of a side at rest: it lights at once, and the side rests on
MX, MY = 20, 60
same = redraw(16, rested)
check("REST the pointer lights its row at once", same, bad); bad = nil
redraws(4, 16, rested)
sides = 0
all = true
for y = 32, 80, 2 do MY = y; all = redraw(16, rested) and all end
check("REST the pointer along the rows: as drawn for real", all, bad); bad = nil
check("REST ... and the side rests", sides <= 4, sides)
MX = 95
all = redraws(4, 16, rested)
check("REST the pointer on the bar", all, bad); bad = nil
MX, MY = -1, -1
redraws(8, 16, rested)
-- told of: at once
local function atOnce(name, change)
    redraws(12, 16, rested)
    change()
    local ok = redraw(16, rested)
    check("REST at once: " .. name, ok, bad); bad = nil
end
atOnce("a thing more", function() table.insert(LIST.items, 2, { name = "New" }); LIST.M = build(LIST.items) end)
atOnce("the scroll", function() A._scroll.scrollPos = 0.5 end)
atOnce("a row picked", function() A._selectedItems[LIST.items[12]] = true end)
atOnce("a thing's weight", function() WEIGHT = 11; LIST.items[9].name = "Heavier"; LIST.M = build(LIST.items); DT.drop() end)
atOnce("something worn (hardGen)", function() G.hard(); LIST.M = build(LIST.items) end)
atOnce("another container", function()
    newList(8); A.list, B.list, A._inventory = LIST, LIST, LIST
    WIN._containers = { { inventory = LIST } }
end)
-- a thing begins to move with the side at rest: its bar runs on every redraw
redraws(14, 16, rested)
sides = 0
all = true
for i = 1, 12 do
    QUEUE = { [LIST.items[1]] = i / 12, [LIST.items[2]] = 0 }
    all = redraw(16, rested) and all
end
check("REST what moves is drawn on every redraw", all, bad); bad = nil
check("REST ... with the side at rest", sides <= 3, sides)
QUEUE = nil
-- not told of: within a quarter of a second
redraws(14, 16, rested)
A._containerInfo.name = "Crate, on fire"
local took = nil
for i = 1, 30 do if redraw(16, rested) then took = i * 16; break end end
check("REST the heading's words within a quarter second", took ~= nil and took <= 260, took)
bad = nil
-- a press: for real while it is held and a little after
redraws(14, 16, rested)
DOWN[0] = true
sides = 0
redraws(4, 16, rested)
check("REST for real while a button is held", sides == 4, sides)
DOWN[0] = nil
redraws(4, 16, rested)
check("REST ... and a little after", sides == 8, sides)
-- the controller's mark in this window
redraws(20, 16, rested)
PAD.win, PAD.cues = WIN, true
sides = 0
redraws(6, 16, rested)
check("REST for real with the controller's mark in the window", sides == 6, sides)
PAD.win, PAD.cues = nil, false
-- side by side: every number of every column
WIN._mcSelected, WIN._mainVisible = { 1 }, true
local two = { items = {}, getItems = function(s) return { size = function() return s.k or 3 end } end, getCapacityWeight = function() return 1 end }
A._colStates = { { inventory = LIST, scroll = { scrollPos = 0 }, selectedItems = {} }, { inventory = two, scroll = { scrollPos = 0 }, selectedItems = {} } }
local function cols(p) sides = sides + 1; p:drawText("columns", 1, 1, 1, 1, 1, 1, "F1") end
local function restedCols(p) ZeD.InventoryRenderer.rested(p, WIN, cols) end
local function now(name, change)
    for _ = 1, 14 do NOW = NOW + 16; fire("OnPreUIDraw"); restedCols(A); fire("OnPostUIDraw") end
    sides = 0
    NOW = NOW + 1; fire("OnPreUIDraw"); restedCols(A); fire("OnPostUIDraw")
    local before = sides
    change()
    sides = 0
    NOW = NOW + 1; fire("OnPreUIDraw"); restedCols(A); fire("OnPostUIDraw")
    check("REST side by side at once: " .. name, sides == 1, before .. " " .. sides)
end
now("a thing more in the second", function() two.k = 4 end)
now("the second's scroll", function() A._colStates[2].scroll.scrollPos = 0.2 end)
now("a row picked in the second", function() A._colStates[2].selectedItems[1] = true end)

-- a side at rest whose panel was drawn otherwise in between (QA's proof draws it for real beside the kept drawing): a
-- row's silent change still shows in its turn, and stays
newPanels(20)
redraws(60, 16, rested)
A._tp = nil
LIST.items[8].name = "Thing 8 (Worn)"
local lastBad = 0
for i = 1, 160 do
    if not redraw(16, function(p) p._tp = nil; rested(p) end) then lastBad = i end
end
check("REST a silent change shows within 0.7 s and does not come and go", lastBad <= 44, lastBad .. " redraws")

print("list_rows_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
