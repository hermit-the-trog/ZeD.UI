-- ZeD-UI/42/media/lua/client/ZeD/RowMarks.lua
-- ============================================================================
-- THE MARKS OTHER MODS DRAW ON THE GAME'S INVENTORY ROWS (1.2, Dec 10 2026).
-- Client; a helper, no component of its own (InventoryRenderer asks it).
--
-- Many mods mark the rows of the game's inventory list: a book not read yet,
-- a seed in season, an alarm that is set, a rarity. ZeD's lists stand in for
-- that list, so players never saw the marks. This file reads them, for any
-- mod, with no list of mods.
--
-- HOW: one ISInventoryPane of its own, never shown, is given a few of the
-- rows in view, and the game's row drawing (ISInventoryPane.renderdetails,
-- with every mod's wrapper around it) is run on it. Three things make that
-- safe and cheap:
--   * the pane's javaObject is a Lua table (JO). Every drawing method of the
--     game's UI ends at javaObject, so what mods draw lands there: pictures,
--     words and bars are kept, the rest does nothing. Nothing is drawn.
--   * the game's own drawing is skipped: its first call is updateScrollbars
--     and one of its last is setScrollWidth, so between those two the pane's
--     list is empty. What lands in JO is therefore what mods added.
--   * at that second call the row's name and category words are drawn the way
--     the game draws them, so a mod that changes those (a color, a season, the
--     rounds in a box) is seen by the difference.
-- ISInventoryPane.drawItemDetails (an open stack's rows) is run too, when a mod
-- works on it; the game's own words there are left out by their labels. So is
-- ISUIElement.drawItemIcon: a mod that tints the things' pictures there (Obvious
-- Skill Tapes) gives the row a square of that color.
--
-- WHAT A ROW SHOWS: at most two things: pictures first, then one short word or
-- a colored square. A word is drawn only where the name leaves it room. A
-- changed category stands in the Category column. In the grid: the pictures
-- and the square, down the cell's left side.
--
-- COST: no mod works on those functions: a few comparisons a row, nothing more.
-- Otherwise only rows in view are read, a few at a time (R._batch, from how
-- long readings take), each again after a second or so. Six errors end it for
-- the session.
-- ============================================================================

require "ISUI/ISInventoryPane"
require "ZeD/Tokens"
require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.RowMarks = ZeD.RowMarks or {}
local R = ZeD.RowMarks

local KEEP_MS   = 1000    -- a row's marks are read again after this
local GAP_MS    = 60      -- between two readings, at least
local GAP_MUL   = 50      -- and this many times as long as the last one took
local STALE_MS  = 500     -- a row not asked for in this long has left the view
local SWAP_MS   = 30000   -- rows not seen for this long (at most twice) are forgotten
local BATCH_MAX = 8
local ERRORS    = 6
local STACK_MAX = 50      -- the most of a stack's items a mod is shown (as the game's list)

R._batch = R._batch or 4
R._reads, R._took, R._worst = 0, 0, 0   -- (for QA: readings so far, the last one's ms, the longest)

-- ---------------------------------------------------------------------------
-- Is there anything to read?
-- ---------------------------------------------------------------------------
local seen = {}
local modList
local function isMods(fn)
    modList = modList or ZeD.StepAside.mods()
    return ZeD.StepAside.ownerOfFn(fn, modList) ~= nil
end

local cache, older, swapAt = {}, {}, 0   -- player number -> item -> its record (entry, below)
local queue = {}

--- Does any mod draw on the game's rows? (asked for every row: a few comparisons)
function R.on()
    local P = ISInventoryPane
    if not P or R._dead then return false end
    local rows, details, text, icon = P.renderdetails, P.drawItemDetails, P.drawText, P.drawItemIcon
    if rows ~= seen.rows or details ~= seen.details or text ~= seen.text or icon ~= seen.icon then
        seen.rows, seen.details, seen.text, seen.icon = rows, details, text, icon
        seen.readRows = isMods(rows) or (ISUIElement ~= nil and text ~= ISUIElement.drawText and isMods(text))
        seen.readDetails = isMods(details)
        seen.readIcons = icon ~= nil and isMods(icon)
        cache, older, queue = {}, {}, {}
        R.gen = (R.gen or 0) + 1
    end
    return seen.readRows or seen.readDetails or seen.readIcons
end

-- ---------------------------------------------------------------------------
-- The stand-in pane
-- ---------------------------------------------------------------------------
local W, H = 720, 10000
local HDR, ROW = 20, 40     -- its header's and a row's height

-- The reading in progress, nil between readings:
--   rows    the pane's list        out   what was found, a table a row
--   stage   0, then 1 (the game's drawing began), then 2 (it is over)
--   row     the row whose details are drawn, or nil (a row is told by its y)
--   icon    the thing's own picture, while a mod draws it
--   want    the words being drawn as the game draws them
--   rect    the last thin rectangle (half of a bar)
local A = nil

local function rowAt(y)
    local i = A.row
    if not i then
        if type(y) ~= "number" or y ~= y then return nil end
        i = math.floor((y - HDR) / ROW) + 1
    end
    return A.out[i]
end

local function trim(s)
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

-- text without the name in it; nil when the name is not in it
local function without(text, name)
    if not name or name == "" then return nil end
    local s, e = string.find(text, name, 1, true)
    if not s then return nil end
    return trim(string.sub(text, 1, s - 1) .. string.sub(text, e + 1))
end

local function onWanted(w, text, r, g, b)
    local o = A.out[w.row]
    if w.cat then
        if text ~= w.text and text ~= "" then o.cat = text end
        return
    end
    if text ~= w.text then
        local rest = without(text, w.text)
        if rest and rest ~= "" then o.suffix = rest end
    end
    if r and g and b and (math.abs(r - w.r) > 0.02 or math.abs(g - w.g) > 0.02 or math.abs(b - w.b) > 0.02) then
        o.color = { r = r, g = g, b = b }
    end
end

-- (font, text, x, y, r, g, b, a), or with a zoom after y
local function onText(_, _, text, x, y, c1, c2, c3, c4, c5)
    if not A or text == nil then return end
    text = tostring(text)
    local r, g, b = c1, c2, c3
    if c5 ~= nil then r, g, b = c2, c3, c4 end
    if A.want then
        local w = A.want
        A.want = nil
        onWanted(w, text, r, g, b)
        return
    end
    local o = rowAt(y)
    text = trim(text)
    if not o or text == "" then return end
    local list = A.row and o.details or o.words
    list[#list + 1] = { text = text, r = r, g = g, b = b }
end

local function onTexture(_, tex, x, y, a1, a2, a3, a4, a5, a6)
    if not A or A.row or tex == nil then return end
    local o = type(y) == "number" and rowAt(y + 4) or nil   -- (a picture may stand a little over its row's top)
    if not o then return end
    if tex == A.icon then o.tint = { r = a3, g = a4, b = a5 } end   -- (DrawTextureScaledAspect: w, h, r, g, b, a)
    for _, t in ipairs(o.tex) do if t == tex then return end end
    o.tex[#o.tex + 1] = tex
end

local function onBar(y, frac)
    local o = rowAt(y)
    if not o then return end
    frac = math.max(0, math.min(1, frac))
    if A.row then
        local d = o.details[#o.details]
        if d and d.bar == nil then d.bar = frac end
    else
        o.bar = o.bar or frac
    end
end

-- A bar is two thin rectangles: the whole and the filled part over it, or the filled part and the rest.
local function onRect(x, y, w, h)
    local last = A.rect
    A.rect = nil
    if type(h) ~= "number" or h < 2 or h > 12 or type(w) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then return end
    if last and last.y == y and last.h == h then
        if last.x == x and last.w > 0 and w <= last.w then return onBar(y, w / last.w) end
        if math.abs(x - last.x - last.w) <= 1 and last.w + w > 0 then return onBar(y, last.w / (last.w + w)) end
    end
    A.rect = { x = x, y = y, w = w, h = h }
end

-- What stands for the pane's Java object: the drawing calls that mean something, the few answers the game's own
-- Lua asks for, and (through __index) nothing at all for any other method: 0 from a get, false from an is.
local JO = {
    DrawText = onText, DrawTextUntrimmed = onText, DrawTextCentre = onText, DrawTextRight = onText,
    DrawTexture = onTexture, DrawTextureColor = onTexture, DrawTextureScaled = onTexture,
    DrawTextureScaledUniform = onTexture, DrawTextureScaledAspect = onTexture, DrawTextureScaledAspect2 = onTexture,
    DrawTextureScaledAspect3 = onTexture,
    DrawTextureScaledColor = function(o, tex, x, y, w, h)
        if tex ~= nil then return onTexture(o, tex, x, y) end
        if A then onRect(x, y, w, h) end
    end,
    getWidth = function() return W end,
    getHeight = function() return H end,
    isVisible = function() return true end,
    isReallyVisible = function() return true end,
    clampToParentX = function(_, v) return v end,
    clampToParentY = function(_, v) return v end,
}
local function zero() return 0 end
local function no() return false end
local function nothing() end
setmetatable(JO, { __index = function(_, k)
    local head = string.sub(tostring(k), 1, 3)
    if head == "get" then return zero end
    if string.sub(head, 1, 2) == "is" then return no end
    return nothing
end })

-- every stack is shut: one row each
local SHUT = setmetatable({}, { __index = function() return true end })

-- the row's name and category, drawn as the game draws them
local NAME = { r = 0.7, g = 0.7, b = 0.7 }
local function drawWords(p)
    for i, v in ipairs(A.rows) do
        local y = (i - 1) * ROW + HDR + (ROW - p.fontHgt) / 2
        local o = A.out[i]
        if o.name then
            A.want = { row = i, text = o.name, r = NAME.r, g = NAME.g, b = NAME.b }
            p:drawText(o.name, p.column2 + 8, y, NAME.r, NAME.g, NAME.b, 1, p.font)
        end
        if v.cat then
            local word = getText("IGUI_ItemCat_" .. v.cat)
            A.want = { row = i, text = word, cat = true }
            p:drawText(word, p.column3 + 8, y, 0.6, 0.6, 0.8, 1, p.font)
        end
        A.want = nil
    end
end

-- the stand-in's base, also ListRefresh.lua's: a list that draws nothing
function R.newPane(box)
    local p = ISInventoryPane:new(0, 0, W, H, box, 1)
    p.javaObject = JO
    p.headerHgt, p.itemHgt = HDR, ROW
    p.column2, p.column3, p.column4 = HDR * 2 + 1, 400, W
    p.collapsed = SHUT
    p.mode = "details"
    p.refreshContainer = nothing
    return p
end

local function makePane(box)
    local p = R.newPane(box)
    p.updateScrollbars = function(self)
        if A and A.stage == 0 then A.stage = 1; self.itemslist = {} end
    end
    p.setScrollWidth = function(self)
        if not A or A.stage ~= 1 then return end
        A.stage = 2
        self.itemslist = A.rows
        for i, v in ipairs(A.rows) do self.items[i] = v end
        drawWords(self)
    end
    return p
end

-- ---------------------------------------------------------------------------
-- From what was found to the row's marks
-- ---------------------------------------------------------------------------
-- the words the game's own drawItemDetails says
local gameWords, conditionWord
local function isGameWord(s)
    if not gameWords then
        gameWords = {}
        for _, k in ipairs({ "Condition", "Remaining", "Melting", "Cooking", "Burnt", "Burning", "FreezingTime", "Nutrition" }) do
            gameWords[getText("IGUI_invpanel_" .. k)] = true
        end
        conditionWord = getText("IGUI_invpanel_Condition")
    end
    return gameWords[s] == true
end
local function label(s) return trim((string.gsub(s, ":%s*$", ""))) end
local function percent(f) return tostring(math.floor(f * 100 + 0.5)) .. "%" end

-- the one word of what drawItemDetails drew: a count (12/15) before any other number, a number before words, a
-- bar's percent last
local function detailWord(o, item)
    local best, score = nil, 0
    for _, d in ipairs(o.details) do
        local text = without(d.text, o.name) or d.text
        if d.bar == nil and text ~= "" and tonumber(text) == nil and not isGameWord(label(text)) then
            local n = 1
            if string.find(text, "/", 1, true) then n = 3 elseif string.find(text, "%d") then n = 2 end
            if n > score then best, score = label(text), n end
        end
    end
    if best then return best end
    for _, d in ipairs(o.details) do
        if d.bar then
            local s = label(d.text)
            if not isGameWord(s) or (s == conditionWord and not instanceof(item, "HandWeapon")) then return percent(d.bar) end
        end
    end
    return nil
end

local function colorful(c)
    if not (c and c.r and c.g and c.b) then return nil end
    if math.max(c.r, c.g, c.b) - math.min(c.r, c.g, c.b) < 0.15 then return nil end
    return { r = c.r, g = c.g, b = c.b, a = 1 }
end

-- { tex = { up to two pictures }, word = a short word or nil, color = the square's or nil, cat = the Category cell's
-- words or nil }, or nil
local function marksOf(o, item)
    local word, color
    for _, w in ipairs(o.words) do
        if tonumber(w.text) == nil then word, color = w.text, colorful(w); break end
    end
    word = word or o.suffix or detailWord(o, item) or (o.bar and percent(o.bar))
    color = color or colorful(o.color) or colorful(o.tint)
    local icon = item:getTex()
    local tex = {}
    for _, t in ipairs(o.tex) do
        if t ~= icon and #tex < 2 then tex[#tex + 1] = t end
    end
    if #tex == 2 then word, color = nil, nil end
    if #tex == 0 and not word and not color and not o.cat then return nil end
    return { tex = tex, word = word, color = color, cat = o.cat }
end

-- the same marks, read again?
local function sameColor(a, b)
    if a == nil or b == nil then return a == b end
    return a.r == b.r and a.g == b.g and a.b == b.b
end
local function sameMarks(a, b)
    if a == nil or b == nil then return a == b end
    return a.word == b.word and a.cat == b.cat and a.tex[1] == b.tex[1] and a.tex[2] == b.tex[2] and sameColor(a.color, b.color)
end
R._sameMarks = sameMarks   -- (the sim's)
R.gen = R.gen or 0         -- counts up when a row's marks change

-- ---------------------------------------------------------------------------
-- One reading
-- ---------------------------------------------------------------------------
local pane = nil

function R.pageOf(box, player, pn)
    local inv = getPlayerInventory and getPlayerInventory(pn) or nil
    local mine = box and player and box:isInCharacterInventory(player)
    if mine or not getPlayerLoot then return inv end
    return getPlayerLoot(pn) or inv
end

local function readRows(batch)
    local pn, box = batch[1].pn, batch[1].box
    local player = getSpecificPlayer(pn)
    if not player then return end
    if not pane then pane = makePane(box or player:getInventory()) end
    local p = pane
    p.player = pn
    p.inventory = box or player:getInventory()
    local page = R.pageOf(box, player, pn)
    p.parent, p.inventoryPage = page or {}, page or {}
    p.hotbar = getPlayerHotbar and getPlayerHotbar(pn) or nil
    p.selected, p.items = {}, {}
    local rows, out = {}, {}
    for i, e in ipairs(batch) do
        local item = e.item
        local items = { item }
        if e.stack then
            for k = 1, math.min(#e.stack, STACK_MAX) do items[k + 1] = e.stack[k] end
        else
            items[2] = item
        end
        local name = item:getName(player)
        rows[i] = { items = items, count = #items, name = name or "?", invPanel = p,
                    cat = item:getDisplayCategory() or item:getCategory(), weight = item:getUnequippedWeight(),
                    equipped = player:isEquipped(item) }
        out[i] = { name = name, tex = {}, words = {}, details = {} }
    end
    p.itemslist = rows
    A = { rows = rows, out = out, stage = 0 }
    if seen.readRows then
        p:renderdetails(false)
        if A.stage == 0 then error("the game's rows are drawn some other way") end
    end
    A.rect = nil
    if seen.readDetails then
        for i, e in ipairs(batch) do
            if not e.stack then
                A.row = i
                p:drawItemDetails(e.item, i - 1, 0, 0, false)
            end
        end
    end
    if seen.readIcons then
        for i, e in ipairs(batch) do
            A.row, A.icon = nil, e.item:getTex()
            p:drawItemIcon(e.item, 0, HDR + (i - 1) * ROW + 4, 1, 32, 32)
        end
    end
    -- (Dec 21 2026: marks read the same keep their table, so the row's draw tape stands, DrawTape.lua; a row whose
    -- marks changed counts R.gen up, and a whole list at rest starts over, InventoryRenderer's listSame)
    for i, e in ipairs(batch) do
        local m = marksOf(out[i], e.item)
        if not sameMarks(e.marks, m) then e.marks = m; R.gen = R.gen + 1 end
    end
end

local errors = 0
--- Reads the rows of batch now (their records, all of one player and one container).
function R._read(batch)
    local t0 = getTimestampMs()
    local ok, err = pcall(readRows, batch)
    A = nil
    if not ok then
        errors = errors + 1
        pane = nil   -- (a mod may have left its own drawing function on it)
        for _, e in ipairs(batch) do e.marks = nil end
        R.gen = R.gen + 1
        if ZeD.logOnce then ZeD.logOnce("RowMarks: a mod's inventory row marks failed", err) end
        if errors >= ERRORS then R._dead = true; cache, older, queue = {}, {}, {} end
    end
    local now = getTimestampMs()
    local took = now - t0
    R._reads, R._took = R._reads + 1, took
    if took > R._worst then R._worst = took end
    if took > 2 then R._batch = math.max(1, math.floor(R._batch / 2))
    elseif took < 2 and R._batch < BATCH_MAX then R._batch = R._batch + 1 end
    for _, e in ipairs(batch) do e.due = now + (ok and KEEP_MS or KEEP_MS * 30) end
    return now, took
end

local nextAt = 0
--- A list is about to draw: reads the next few rows, when some wait and it is time.
function R.pump()
    if not R.on() then return end
    local now = getTimestampMs()
    if now - swapAt >= SWAP_MS or now < swapAt then cache, older, swapAt = {}, cache, now end
    if #queue == 0 or (now < nextAt and nextAt - now <= SWAP_MS) then return end
    -- the one waiting longest, and with it those of the same player and container
    local batch, keep = {}, {}
    for _, e in ipairs(queue) do
        local first = batch[1]
        if now - e.asked > STALE_MS then
            e.queued = false
        elseif not first or (#batch < R._batch and e.pn == first.pn and e.box == first.box) then
            e.queued = false
            batch[#batch + 1] = e
        else
            keep[#keep + 1] = e
        end
    end
    queue = keep
    if #batch == 0 then return end
    local at, took = R._read(batch)
    nextAt = at + math.max(GAP_MS, took * GAP_MUL)
end

--- The marks of an item on el (a list, whose player they are for), or nil: none, or not read yet. stack: a shut
--- stack's items (nil for one item).
function R.of(item, el, stack)
    if item == nil or not R.on() then return nil end
    local pn = ZeD.playerNumOf(el) or 0
    local c = cache[pn]
    if not c then c = {}; cache[pn] = c end
    local e = c[item]
    if not e then
        e = older[pn] and older[pn][item] or { item = item, pn = pn, due = 0 }
        c[item] = e
    end
    local now = ZeD._nowMs or getTimestampMs()
    e.asked = now
    local n = stack and #stack or 1
    if e.n ~= n then e.n, e.due = n, 0 end
    e.stack = n > 1 and stack or nil
    if not e.queued and now >= e.due then
        e.queued = true
        e.box = item:getContainer()
        queue[#queue + 1] = e
    end
    return e.marks
end

-- ---------------------------------------------------------------------------
-- On ZeD's rows
-- ---------------------------------------------------------------------------
local function picSize() return ZeD.T.px(12) end

local function drawPic(el, tex, x, y, size)
    el:drawTextureScaledAspect(tex, x, y, size, size, 1, 1, 1, 1)
end

--- The room a row's pictures take after its name, in px (a word takes only what is left).
function R.roomOf(m)
    if not m then return 0 end
    return #m.tex * (picSize() + ZeD.T.px(4))
end

local _tagOpts = {}
--- A row's marks from x, right its name column's end. Returns the x after them.
function R.draw(el, m, x, y, rowH, right, focusTxt)
    local T = ZeD.T
    local s = picSize()
    for _, t in ipairs(m.tex) do
        drawPic(el, t, x, y + math.floor((rowH - s) / 2), s)
        x = x + s + T.px(4)
    end
    if m.word then
        local w = ZeD.Atoms.tagW(m.word, m.color ~= nil)
        if x + w <= right then
            _tagOpts.textColor = focusTxt or T.textDim
            ZeD.Molecules.drawTag(el, x, y + math.floor((rowH - T.px(16)) / 2), m.word, m.color, _tagOpts)
            return x + w + T.px(6)
        end
    end
    if m.color then
        local q = T.px(6)
        if x + q <= right then
            ZeD.Atoms.drawStatusDot(el, x, y + math.floor((rowH - q) / 2), m.color, q)
            x = x + q + T.px(6)
        end
    end
    return x
end

--- A grid cell's marks, down from x, y.
function R.drawGrid(el, m, x, y)
    local T = ZeD.T
    local s = picSize()
    for _, t in ipairs(m.tex) do
        drawPic(el, t, x, y, s)
        y = y + s + T.px(1)
    end
    if m.color then ZeD.Atoms.drawStatusDot(el, x + T.px(1), y + T.px(1), m.color, T.px(6)) end
end

return R
