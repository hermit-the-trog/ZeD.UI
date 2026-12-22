-- ZeD-UI/42/media/lua/client/ZeD/ItemTipRows.lua
-- ============================================================================
-- OTHER MODS' TOOLTIP LINES ON THE ITEM CARD (1.2, Dec 10 2026: "Built for the
-- biggest collections!"). Client.
--
-- Many mods add lines to the game's item tooltip. ZeD's card replaces that
-- tooltip (it only shows while Alt is held), so players never saw the lines.
-- This file reads them and hands them to the card as ordinary facts rows, for
-- any mod, with no list of mods:
--   ZeD.ItemFactsPanel.addSource("tooltip", R.rows, true)   (asked last)
--
-- HOW: one ISToolTipInv of its own, never added to the screen, renders the
-- card's item. Every mod's wrapper around the tooltip runs as it would under
-- the pointer. For the length of that one call the methods mods draw with are
-- swapped for recorders, which keep the words and draw nothing:
--   * the tooltip's own (ObjectTooltip): DrawText, DrawTextRight,
--     DrawProgressBar..., and its layout rows (addItem, setLabel, setValue,
--     setProgress: what Starlit Library hands to mods);
--   * the panel's (UIElement): self:drawText and the rest, and the two drawn
--     rectangles of a hand-made bar.
-- The swap is made on the class's method table, which only Lua calls go
-- through. The game draws its own lines inside Java, so they are never seen
-- here: what is recorded is what mods added. Java itself draws nothing either:
-- the tooltip is left in its measuring mode throughout.
--   * a mod that changes the item's own text line while the tooltip draws
--     (setTooltip, or modData.Tooltip) is caught by comparing that text.
-- The item's own text line (what the game's tooltip ends with: a script's
-- "Tooltip =", setTooltip, modData.Tooltip) comes first, for a mod's item or a
-- text a mod gave the game's item (R._ownText; no tooltip is drawn for it).
-- What can't be read: pictures, and bars or pips drawn any other way (the row
-- then shows its label alone), and what a mod draws straight to the screen.
--
-- NOT TWICE: a row whose label is already on the card, one of the game's own
-- tooltip labels (some mods list the game's lines again; a lone one is the
-- mod's own), or the item's name is left out.
--
-- COST: no mod has touched the tooltip: a few comparisons and the item's text
-- (R.routes, R._ownText). Otherwise an item is read when its card opens and about once a
-- second while it stays open, less often when a reading is slow. A reading
-- that throws twice on one kind of item is not tried on it again, and six
-- throws in all end it for the session. The card never sees the error.
-- ============================================================================

require "ISUI/ISToolTipInv"
require "ZeD/ItemFactsPanel"

ZeD = ZeD or {}
ZeD.ItemTipRows = ZeD.ItemTipRows or {}
local R = ZeD.ItemTipRows

local MAX_ROWS  = 24
local BEAT_MS   = 1000    -- a reading is kept this long at least
local BEAT_MAX  = 10000   -- and this long at most
local BEAT_MUL  = 200     -- kept 200 times as long as it took
local TRIES     = 2       -- errors on one kind of item before it is left alone
local TRIES_ALL = 6       -- errors in all before this stops

-- ---------------------------------------------------------------------------
-- Is there anything to read?
-- ---------------------------------------------------------------------------

-- A Lua function (a mod's) rather than one of the game's Java methods. Kahlua writes a Lua function as
-- "closure 0x..." and a Java one as "function 0x...". (R._isLua: the sim's own, plain Lua has no such difference)
function R._isLua(fn)
    return fn ~= nil and string.find(tostring(fn), "closure", 1, true) ~= nil
end

-- The file a Lua function was loaded from, with forward slashes, or nil.
local function fileOf(fn)
    if not getFilenameOfClosure then return nil end
    local ok, name = pcall(getFilenameOfClosure, fn)
    if not ok or type(name) ~= "string" then return nil end
    return (string.gsub(name, "\\", "/"))
end

-- Is fn one of the game's own ISToolTipInv methods? (a file of the same name inside a mod is not)
local function isGames(fn)
    local f = fileOf(fn)
    if not f then return false end
    if string.find(f, "/mods/", 1, true) or string.find(f, "/workshop/", 1, true) then return false end
    return f == "ISToolTipInv.lua" or string.find(f, "ISUI/ISToolTipInv.lua", 1, true) ~= nil
end

-- What mods draw from by overriding it on the tooltip's class; the game leaves these to ISUIElement.
local CLASS_KEYS = { "drawRect", "drawRectBorder", "setHeight", "setWidth", "drawText" }

local seen = { top = nil, on = false, set = nil }
local function renderWrapped()
    local top, set = ISToolTipInv.render, ISToolTipInv.setItem
    if top ~= seen.top or set ~= seen.set then
        seen.top, seen.set = top, set
        -- ZeD's own render wraps what was there at boot (Overrides/Tooltip.lua keeps both)
        local V = ISToolTip and ISToolTip._zedVanilla
        local base = top
        if V and V.zedInvRender == top then base = V.invRender end
        seen.on = not isGames(base) or (set ~= nil and not isGames(set))
    end
    if seen.on then return true end
    -- (Dec 21 2026: "on the tooltip's class" is "other than what its parent class has". The game's rawget goes on to a
    -- table's class, so it answered with ISUIElement's drawRect and this said yes for every item with no mod on: the
    -- card read the game's tooltip about once a second for nothing.)
    local base = getmetatable(ISToolTipInv)
    for i = 1, #CLASS_KEYS do
        local k = CLASS_KEYS[i]
        local v = rawget(ISToolTipInv, k)
        if v ~= nil and (type(base) ~= "table" or v ~= base[k]) then return true end
    end
    return false
end

local function methodsOf(obj)
    local mt = obj ~= nil and getmetatable(obj) or nil
    local idx = type(mt) == "table" and mt.__index or nil
    return type(idx) == "table" and idx or nil
end

--- Could any mod add a line to this item's tooltip? (cheap: asked each time the card builds its model)
function R.routes(item)
    if not (ISToolTipInv and ISToolTipInv.render) then return false end
    if renderWrapped() then return true end
    -- a mod's own DoTooltip on the item's class
    local idx = methodsOf(item)
    return idx ~= nil and (R._isLua(idx.DoTooltip) or R._isLua(idx.DoTooltipEmbedded))
end

-- ---------------------------------------------------------------------------
-- The recorders
-- ---------------------------------------------------------------------------

-- The reading in progress, nil between readings:
--   tip, jo   the probe's ObjectTooltip and its UIElement (only their calls are recorded)
--   list      what was recorded, in order: { row = true, label, value, lc, vc } a layout row,
--             { src, al, x, y, tx, text, c, frac } a drawn text (src "t" the tooltip's, "p" the panel's)
--   items     a layout row's Java object -> its record
--   measuring, mark   the measuring pass: what it recorded is dropped when it ends
--   rect      the last thin rectangle drawn (half of a hand-made bar)
local A = nil

local function srcOf(o)
    if o == A.tip then return "t" end
    if o == A.jo then return "p" end
    return nil
end

local function addText(o, al, text, x, y, r, g, b)
    if text == nil or type(y) ~= "number" then return end
    local tx = nil
    if o == A.tip then tx = o:getX() end
    A.list[#A.list + 1] = { src = srcOf(o), al = al, x = tonumber(x) or 0, y = y, tx = tx,
                            text = tostring(text), c = { r, g, b } }
end

-- The drawing methods take (font, text, x, y, r, g, b, a), (text, x, y, r, g, b, a), or with a zoom after y.
local function textRecorder(al)
    return function(o, a1, a2, a3, a4, a5, a6, a7, a8, a9)
        if type(a1) == "string" and type(a2) == "number" then
            addText(o, al, a1, a2, a3, a4, a5, a6)
        elseif a9 ~= nil then
            addText(o, al, a2, a3, a4, a6, a7, a8)
        else
            addText(o, al, a2, a3, a4, a5, a6, a7)
        end
    end
end

-- A bar beside a text: the last text on that line of the same panel takes its fraction.
local function addBar(o, y, frac)
    if type(y) ~= "number" or type(frac) ~= "number" or frac ~= frac then return end
    local src = srcOf(o)
    for i = #A.list, 1, -1 do
        local e = A.list[i]
        if e.src == src then
            if y >= e.y - 4 and y - e.y <= 24 and e.frac == nil then
                e.frac = math.max(0, math.min(1, frac))
            end
            return
        end
    end
end

-- A bar drawn by hand is two thin rectangles: the whole and the filled part over it, or the filled part and the rest.
local function onRect(o, tex, x, y, w, h)
    local last = A.rect
    A.rect = nil
    if tex ~= nil or type(h) ~= "number" or h < 2 or h > 20 or type(w) ~= "number" or type(x) ~= "number" then return end
    if last and last.o == o and last.y == y and last.h == h then
        if last.x == x and last.w > 0 and w <= last.w then
            addBar(o, y, w / last.w)
            return
        end
        if math.abs(x - last.x - last.w) <= 1 and last.w + w > 0 then
            addBar(o, y, last.w / (last.w + w))
            return
        end
    end
    A.rect = { o = o, x = x, y = y, w = w, h = h }
end

-- The methods that mean something (every other Draw... and stencil method is silenced while a reading runs).
local SPECIAL = {
    DrawText               = textRecorder("L"),
    DrawTextUntrimmed      = textRecorder("L"),
    drawTextWithBackground = textRecorder("L"),
    DrawTextCentre         = textRecorder("C"),
    DrawTextRight          = textRecorder("R"),
    DrawProgressBar        = function(o, x, y, w, h, f) addBar(o, y, f) end,
    DrawTextureScaledColor = onRect,
    DrawValueRight         = function(o, v, x, y, highGood)
        local n = tonumber(v) or 0
        local s = tostring(math.floor(n))
        if n > 0 then s = "+" .. s end
        local good = (n > 0) == (highGood and true or false)
        addText(o, "R", s, x, y, good and 0 or 1, good and 1 or 0, 0)
    end,
    DrawValueRightNoPlus   = function(o, v, x, y)
        addText(o, "R", tostring(tonumber(v) or ""), x, y, 1, 1, 1)
    end,
}
local function silent() end

-- One swapped method table: names, our functions, and what was there before. A method some mod replaced while ours
-- stood in it is left to the mod, and never swapped again (its function may call ours, which passes on).
local slots = {}
local function addSlot(idx, name, make)
    local s = { idx = idx, name = name }
    s.fn = make(s)
    slots[#slots + 1] = s
end
local function slotsOn()
    for i = 1, #slots do
        local s = slots[i]
        if not s.lost then
            -- (tested before it is kept: ours noted as its own original called itself without end; c10-B6)
            local cur = s.idx[s.name]
            if cur == s.fn then s.lost = true else s.orig = cur; s.idx[s.name] = s.fn end
        end
    end
end
local function slotsOff()
    for i = #slots, 1, -1 do
        local s = slots[i]
        if not s.lost then
            if s.idx[s.name] == s.fn then s.idx[s.name] = s.orig else s.lost = true end
        end
    end
end

-- A drawing method: recorded or silenced for the probe, passed on for anything else.
local function drawSlot(name)
    local special = SPECIAL[name] or silent
    return function(s)
        return function(o, ...)
            if A and (o == A.tip or o == A.jo) then return special(o, ...) end
            return s.orig(o, ...)
        end
    end
end

-- A layout method: always passed on, and noted on the row's record.
local function rowSlot(note)
    return function(s)
        return function(o, ...)
            local ret = s.orig(o, ...)
            if A then note(o, ret, ...) end
            return ret
        end
    end
end
local function noteRow(fn)
    return rowSlot(function(it, ret, ...)
        local e = A.items[it]
        if e then fn(e, ...) end
    end)
end

-- What the item's own text line says now (the two places a mod can change it).
local function textLine(item)
    local md = nil
    if item.hasModData and item:hasModData() then md = item:getModData().Tooltip end
    return item.getTooltip and item:getTooltip() or nil, type(md) == "string" and md or nil
end
local function checkTextLine()
    local a, b = textLine(A.item)
    if a ~= A.text1 and type(a) == "string" and a ~= "" then A.note = getText(a) end
    if b ~= A.text2 and b ~= nil and b ~= "" then A.note = getText(b) end
end

local function dropMeasured()
    if A.mark then
        for i = #A.list, A.mark + 1, -1 do A.list[i] = nil end
    end
    A.mark = nil
end

local function hookDraws(idx)
    local names = {}
    for k in pairs(idx) do
        if type(k) == "string" and (string.sub(k, 1, 4) == "Draw" or string.sub(k, 1, 4) == "draw"
            or string.find(k, "tencil", 1, true)) then names[#names + 1] = k end
    end
    for _, k in ipairs(names) do addSlot(idx, k, drawSlot(k)) end
end

-- Every table the recorders swap into (once; false when one can't be reached).
local function makeSlots(probe)
    local tipIdx, joIdx = methodsOf(probe.tooltip), methodsOf(probe.javaObject)
    if not (tipIdx and joIdx) or tipIdx == joIdx then return false end
    local layout = probe.tooltip:beginLayout()
    local it = layout:addItem()
    local layIdx, itIdx = methodsOf(layout), methodsOf(it)
    probe.tooltip:endLayout(layout)
    if not (layIdx and itIdx) then return false end

    hookDraws(tipIdx)
    hookDraws(joIdx)
    -- the probe stays in measuring mode for Java; mods are told what the caller asked for
    addSlot(tipIdx, "setMeasureOnly", function(s)
        return function(o, v)
            if not (A and o == A.tip) then return s.orig(o, v) end
            checkTextLine()
            if v then
                if not A.mark then A.mark = #A.list end
            else
                dropMeasured()
            end
            A.measuring = v and true or false
        end
    end)
    addSlot(tipIdx, "isMeasureOnly", function(s)
        return function(o)
            if A and o == A.tip then return A.measuring end
            return s.orig(o)
        end
    end)
    addSlot(layIdx, "addItem", rowSlot(function(_, item)
        local e = { row = true }
        A.items[item] = e
        A.list[#A.list + 1] = e
    end))
    addSlot(itIdx, "setLabel", noteRow(function(e, text, r, g, b) e.label = text; e.lc = { r, g, b } end))
    addSlot(itIdx, "setValue", noteRow(function(e, text, r, g, b)
        e.value, e.class, e.vc = text, nil, { r, g, b }
    end))
    addSlot(itIdx, "setValueRight", noteRow(function(e, v, highGood)
        local n = math.floor(tonumber(v) or 0)
        e.value = (n > 0 and "+" or "") .. tostring(n)
        e.class = ((n > 0) == (highGood and true or false)) and "good" or "bad"
    end))
    addSlot(itIdx, "setValueRightNoPlus", noteRow(function(e, v) e.value = tostring(v) end))
    addSlot(itIdx, "setProgress", noteRow(function(e, f) e.frac = tonumber(f) end))
    return true
end

-- ---------------------------------------------------------------------------
-- One reading
-- ---------------------------------------------------------------------------
local probe = nil       -- the hidden tooltip (false: it can't be made here)

local function makeProbe(item)
    local p = ISToolTipInv:new(item)
    p:initialise()
    if not p.javaObject then p:instantiate() end
    if not makeSlots(p) then return false end
    return p
end

--- Runs the item's tooltip once, unseen; returns ok, what was recorded (A above, or nil), the error.
function R._read(item, player)
    -- (asked again from inside a reading, by a mod whose tooltip asks for a card's facts: nothing to add; c10-B6)
    if A then return true, nil, nil end
    if probe == nil then
        local ok, p = pcall(makeProbe, item)
        probe = ok and p or false
        if not ok and ZeD.logOnce then ZeD.logOnce("ItemTipRows: no probe", p) end
    end
    if not probe then return false, nil, nil end
    local idx = methodsOf(item)
    local doTip = idx and rawget(idx, "DoTooltip")
    local doEmb = idx and rawget(idx, "DoTooltipEmbedded")
    local text1, text2 = textLine(item)
    local rec = { tip = probe.tooltip, jo = probe.javaObject, list = {}, items = {}, item = item,
                  text1 = text1, text2 = text2, measuring = false }
    probe.tooltip:setMeasureOnly(true)   -- (the real one: Java draws nothing from here on)
    A = rec
    slotsOn()
    local ok, err = pcall(function()
        if probe._zedItem ~= item then probe._zedItem = item; probe:setItem(item) end
        probe.item = item
        if player then probe:setCharacter(player) end
        -- (mods read the player's number from the list the tooltip is for: the game's own inventory list)
        local pdata = player and getPlayerInventory and getPlayerInventory(player:getPlayerNum()) or nil
        probe.owner = pdata and pdata.inventoryPane or nil
        probe.followMouse, probe.anchorBottomLeft, probe.contextMenu = false, nil, nil
        probe:setX(100)
        probe:setY(100)
        probe:render()
    end)
    slotsOff()
    A = nil
    if not ok and idx then
        -- an error half way leaves a mod's one-render DoTooltip in the class (Starlit puts it back after its render)
        if rawget(idx, "DoTooltip") ~= doTip then idx.DoTooltip = doTip end
        if rawget(idx, "DoTooltipEmbedded") ~= doEmb then idx.DoTooltipEmbedded = doEmb end
    end
    if rec.note then
        -- (a text the mod left in place is the item's own line from now on, not one it adds)
        local now1, now2 = textLine(item)
        if now1 ~= text1 or now2 ~= text2 then rec.note = nil end
    end
    rec.tx = probe.x
    return ok, rec, err
end

-- ---------------------------------------------------------------------------
-- From what was recorded to the card's rows
-- ---------------------------------------------------------------------------
local function trim(s)
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

-- rich-text marks out; a line mark becomes a new line
local function plain(s)
    s = tostring(s)
    if string.find(s, "<", 1, true) then
        s = string.gsub(s, "<[Bb][Rr]%s*/?>", "\n")
        s = string.gsub(s, "<LINE>", "\n")
        s = string.gsub(s, "<[A-Z]+[^<>]*>", "")
    end
    if string.find(s, "[img=", 1, true) then s = string.gsub(s, "%[img=[^%]]*%]", "") end
    return s
end

local function norm(s)
    s = string.lower(trim(plain(s)))
    s = string.gsub(s, "[:%s]+", " ")
    return trim(s)
end

-- A color as the card's value class: green good, red bad, orange and yellow warn, grey dim; the tooltip's white and
-- cream, and anything else, none.
local function classOf(c)
    if not c then return nil end
    local r, g, b = tonumber(c[1]), tonumber(c[2]), tonumber(c[3])
    if not (r and g and b) then return nil end
    if r > 1 or g > 1 or b > 1 then r, g, b = r / 255, g / 255, b / 255 end
    if g - r > 0.2 and g - b > 0.2 then return "good" end
    if r > 0.7 and g >= 0.35 and r - g > 0.2 and g - b > 0.15 then return "warn" end
    if r - g > 0.25 and r - b > 0.25 and g < 0.5 then return "bad" end
    if r > 0.7 and g >= 0.4 and r - b > 0.35 and r >= g - 0.1 then return "warn" end
    local hi, lo = math.max(r, g, b), math.min(r, g, b)
    if hi - lo < 0.12 and hi < 0.75 then return "dim" end
    return nil
end

local function percent(f)
    return tostring(math.floor(f * 100 + 0.5)) .. "%"
end

-- One line of words -> label, value, isSub.
local function splitLine(s)
    local isSub = false
    local first2 = string.sub(s, 1, 2)
    if first2 == "- " or first2 == "* " or first2 == "  " then isSub = true end
    s = trim(s)
    if string.sub(s, 1, 2) == "- " or string.sub(s, 1, 2) == "* " then s = trim(string.sub(s, 3)) end
    -- "+12  Protein": the figure first
    local num, rest = string.match(s, "^([%+%-][%+%-%d%.]*)%s%s+(%S.*)$")
    if num and rest then return rest, num, isSub end
    local at = string.find(s, ":", 1, true)
    if at and at > 1 and at <= 40 then
        local l, v = trim(string.sub(s, 1, at - 1)), trim(string.sub(s, at + 1))
        if l ~= "" and (at == #s or string.sub(s, at + 1, at + 1) == " ") then return l, v, isSub end
    end
    return s, "", isSub
end

local LONG_LABEL, LONG_VALUE = 34, 26   -- letters a row has room for; longer, the line wraps

local function pushRow(out, label, value, class, isSub)
    label, value = trim(plain(label or "")), trim(plain(value or ""))
    if string.sub(label, -1) == ":" then label = trim(string.sub(label, 1, -2)) end
    if label == "" then label, value = value, "" end
    if label == "" then return end
    if value == "" and class == "warn" then class = nil end   -- (a mod's yellow heading is not a warning)
    local row = { label = label, value = value, valueClass = class, isSub = isSub or nil }
    if #value > LONG_VALUE then
        row.name = label
        row.label, row.value, row.wrap = label .. ": " .. value, "", true
    elseif value == "" and #label > LONG_LABEL then
        row.wrap = true
    end
    out[#out + 1] = row
end

-- A drawn or noted text that may hold several lines.
local function pushLines(out, text, c, isSub, value, vc)
    local n = 0
    local lines = {}
    for line in string.gmatch(plain(text), "[^\n]+") do
        if trim(line) ~= "" then lines[#lines + 1] = line end
    end
    for i, line in ipairs(lines) do
        local l, v, sub = splitLine(line)
        local cls = classOf(c)
        if i == #lines and value ~= nil and value ~= "" then
            v = (v ~= "" and (v .. " ") or "") .. value
            cls = classOf(vc) or (v == value and nil or cls)
        end
        pushRow(out, l, v, cls, isSub or sub)
        n = n + 1
    end
    return n
end

--- What a reading recorded -> rows, in the order drawn.
function R._rowsOf(rec)
    local out = {}
    if rec.note then pushLines(out, rec.note, nil, false) end
    local list, used = rec.list, {}

    -- a box drawn beside the tooltip (its own X) is another item's, unless it names this one or is all there is
    local aside, beside, named = 0, 0, false
    local name = rec.item and rec.item.getDisplayName and norm(rec.item:getDisplayName()) or nil
    local function away(e) return e.tx ~= nil and rec.tx ~= nil and math.abs(e.tx - rec.tx) > 40 end
    for _, e in ipairs(list) do
        if away(e) then
            aside = aside + 1
            if norm(e.text) == name then named = true end
        else
            beside = beside + 1
        end
    end
    local dropAside = aside > 0 and beside > 0 and not named

    local headX = {}   -- the x of each panel's last whole-width line: further right under it is a sub line
    for i, e in ipairs(list) do
        if used[i] or (dropAside and away(e)) then
            -- (taken by an earlier line, or another item's)
        elseif e.row then
            local class = e.class or classOf(e.vc)
            if e.value == nil then class = classOf(e.lc) end
            local value = e.value
            local label = e.label ~= nil and trim(tostring(e.label)) or ""
            if value ~= nil and trim(tostring(value)) == "" then value = nil end
            if value == nil and e.frac and label ~= "" then value = percent(e.frac); class = nil end   -- (no label: a rule)
            if label ~= "" and (value == nil or value == "") then
                pushLines(out, tostring(e.label), e.lc, false)
            else
                pushRow(out, e.label, value, class, false)
            end
        else
            -- the texts on the same line of the same panel, left to right, are its value
            local x0, value, vc = e.x, nil, nil
            local frac = e.frac
            for j = i + 1, #list do
                local o = list[j]
                if not used[j] and o.src == e.src and away(o) == away(e) and math.abs(o.y - e.y) <= 2
                    and (o.al == "R" or o.x > x0 + 8) and e.al ~= "R" then
                    used[j] = true
                    value = value and (value .. " " .. o.text) or o.text
                    vc = vc or o.c
                    frac = frac or o.frac
                end
            end
            if value == nil and frac then value = percent(frac) end
            local isSub = false
            if e.al == "L" then
                local hx = headX[e.src]
                if hx and value == nil and e.x >= hx + 6 and e.x <= hx + 60 then isSub = true
                else headX[e.src] = e.x end
            end
            pushLines(out, e.text, e.c, isSub, value, vc)
        end
    end
    return out
end

-- The game's own tooltip labels: a mod that lists them again adds nothing here.
local GAME_KEYS = {
    "Tooltip_weapon_Condition", "Tooltip_weapon_Sharpness", "Tooltip_weapon_HandleCondition",
    "Tooltip_weapon_HeadCondition", "Tooltip_weapon_Damage", "Tooltip_weapon_Range", "Tooltip_weapon_Repaired",
    "Tooltip_weapon_Type", "Tooltip_weapon_AmmoCount", "Tooltip_weapon_CanBeMountOn", "Tooltip_weapon_ContainsClip",
    "Tooltip_weapon_NoClip", "Tooltip_weapon_NoRoundChambered", "Tooltip_weapon_SpentRounds",
    "Tooltip_weapon_SpentRoundChambered", "Tooltip_weapon_Jammed", "Tooltip_weapon_Unusable_at_max_exertion",
    "Tooltip_weapon_NoMaintenanceXp", "Tooltip_item_FireMode", "Tooltip_head_Repaired", "Tooltip_handle_Repaired",
    "Tooltip_ScratchDefense", "Tooltip_BulletDefense", "Tooltip_BiteDefense", "Tooltip_NeckProtection",
    "Tooltip_clothing_bloody", "Tooltip_clothing_dirty", "Tooltip_clothing_wet", "Tooltip_clothing_holes",
    "Tooltip_Wetness", "Tooltip_item_Windresist", "Tooltip_item_Waterresist", "Tooltip_item_Insulation",
    "Tooltip_item_Discomfort", "Tooltip_item_VisionImpariment", "Tooltip_item_HearingImpariment",
    "Tooltip_RunSpeedModifier", "Tooltip_CombatSpeedModifier", "Tooltip_CantSprintEquipped",
    "Tooltip_NoTank", "Tooltip_NoFilter",
    "Tooltip_item_Weight", "Tooltip_item_StackWeight", "Tooltip_item_Equipped", "Tooltip_item_Unequipped",
    "Tooltip_item_Attached", "Tooltip_item_Unattached", "Tooltip_item_Contains", "Tooltip_item_Spices",
    "Tooltip_item_Fatigue", "Tooltip_item_TwoHandWeapon", "Tooltip_item_TaintedWater", "Tooltip_item_TaintedWater_Plastic",
    "Tooltip_item_IsFavouriteInput", "Tooltip_item_CanResearch", "Tooltip_item_CanResearchPlural",
    "Tooltip_container_Capacity", "Tooltip_container_Weight_Reduction", "Tooltip_container_Max_Item_Size",
    "Tooltip_food_Nutrition", "Tooltip_food_Hunger", "Tooltip_food_Thirst", "Tooltip_food_Calories",
    "Tooltip_food_Carbs", "Tooltip_food_Prots", "Tooltip_food_Fat", "Tooltip_food_Unhappiness", "Tooltip_food_Boredom",
    "Tooltip_food_Stress", "Tooltip_food_Endurance", "Tooltip_food_MinutesToCook", "Tooltip_food_MilkType",
    "Tooltip_food_fertilized", "Tooltip_food_SlightDanger_uncooked", "Tooltip_food_Dangerous_uncooked",
    "Tooltip_food_CookedInMicrowave", "Tooltip_food_CookToRemoveUnhappiness", "Tooltip_food_BetterHot",
    "Tooltip_fishing_line", "Tooltip_fishing_hook", "Tooltip_fishing_bait", "Tooltip_fishing_line_Condition",
    "Tooltip_IsFishingLure", "Tooltip_Literature_LearnedRecipes", "Tooltip_Literature_XpMultiplier",
    "Tooltip_literature_HasBeenRead", "Tooltip_literature_NotBeenRead", "Tooltip_literature_AlreadyKnown",
    "Tooltip_literature_Number_of_Pages", "Tooltip_literature_Stress_Reduction", "Tooltip_literature_Boredom_Reduction",
    "Tooltip_media_title", "Tooltip_media_author", "Tooltip_TrapControllerID", "Tooltip_tainted",
    "IGUI_invpanel_Remaining", "IGUI_invpanel_FreezingTime", "IGUI_invpanel_Cooking", "IGUI_invpanel_Burning",
    "IGUI_CurrentTime", "IGUI_AlarmIsSetFor", "Fluid_Amount", "Fluid_Mixture", "Fluid_Fluids", "Fluid_Properties",
}
local gameLabels, gameStamp = nil, nil
local function gameSet()
    local stamp = ZeD._trGen or 0
    if gameLabels and gameStamp == stamp then return gameLabels end
    gameLabels, gameStamp = {}, stamp
    for _, k in ipairs(GAME_KEYS) do
        local t = getText(k, "%1")   -- (two of them take a %1: given it back, so the game logs no missing argument)
        if type(t) == "string" and t ~= k then gameLabels[norm(t)] = true end
    end
    return gameLabels
end

--- The rows that say something the card doesn't already (panel: the card's facts so far, or nil).
function R._newRows(rows, panel, item)
    local have = {}
    for _, g in ipairs(panel and panel.groups or {}) do
        for _, r in ipairs(g.rows or {}) do
            if r.label ~= nil then have[norm(r.label)] = true end
            if r.short ~= nil then have[norm(r.short)] = true end
        end
    end
    for _, m in ipairs({ "getDisplayName", "getName" }) do
        local ok, n = pcall(function() return item[m](item) end)
        if ok and type(n) == "string" then have[norm(n)] = true end
    end
    have[norm(ZeD.tr("UI_ZeD_Weight"))] = true
    have[norm(ZeD.tr("UI_ZeD_Card_Kind"))] = true
    if instanceof(item, "HandWeapon") or instanceof(item, "Clothing") then   -- (the card has their condition)
        have[norm(getText("Tooltip_weapon_Condition"))] = true
    end
    local games = gameSet()
    local again = {}     -- the game's labels among them: two or more, and the mod lists the game's lines again
    local nAgain = 0
    -- (the game says Capacity of a bag or a liquid alone: on anything else, Plysken's batteries, it is the mod's own)
    local cap = nil
    if not instanceof(item, "InventoryContainer") and not (item.getFluidContainer and item:getFluidContainer()) then
        cap = norm(getText("Tooltip_container_Capacity"))
    end
    for _, r in ipairs(rows) do
        local l = norm(r.name or r.label)
        if l ~= cap and games[l] and not again[l] then again[l] = true; nAgain = nAgain + 1 end
    end
    if nAgain < 2 then again = {} end
    local out, seenRow = {}, {}
    for i, r in ipairs(rows) do
        local l = norm(r.name or r.label)
        local k = norm(r.label) .. "|" .. norm(r.value)
        if l ~= "" and not have[l] and not again[l] and not seenRow[k] then
            seenRow[k] = true
            out[#out + 1] = r
            if #out >= MAX_ROWS then break end
        elseif r.isSub and #out > 0 and out[#out] == rows[i - 1] and not out[#out].isSub
            and out[#out].value == "" and not (rows[i + 1] and rows[i + 1].isSub) then
            out[#out] = nil   -- (a heading whose only line was left out)
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- The source
-- ---------------------------------------------------------------------------
-- per player: the last KEEP readings, newest first, each { item, rows, at, due }. (Dec 22 2026, QA's hunt c10-S1: it was
-- one a player, and two open cards on two things threw each other's reading out: a hidden tooltip on every model.)
local kept = {}
local KEEP = 3

-- The kept reading of one thing, or nil.
local function keptFor(list, item)
    for i = 1, #list do
        if list[i].item == item then return list[i] end
    end
    return nil
end

-- A new reading goes in front, in place of the thing's old one; the oldest leaves.
local function keep(list, c)
    local n = #list
    local at = n < KEEP and n + 1 or KEEP
    for i = 1, n do
        if list[i].item == c.item then at = i; break end
    end
    for i = at, 2, -1 do list[i] = list[i - 1] end
    list[1] = c
end
local fails, failsAll = {}, 0

local function menuOpen()
    local c = ISContextMenu and ISContextMenu.instance
    return c ~= nil and c.visibleCheck and true or false
end

-- The one text the game itself puts on an item of its own (Fish.lua, FishingNet.lua).
local FISH = "Tooltip_Fishing_TooSmallForSlicing"
local OWN_LINES = 8

--- The item's own text line as rows, when a mod wrote it: a mod's item, or a text that is not the one in the script of
--- the game's item. nil when there is none.
function R._ownText(item)
    local text = item.getTooltip and item:getTooltip() or nil
    if type(text) ~= "string" or text == "" then return nil end
    local id = item.getModID and item:getModID() or nil
    if id == nil or id == "pz-vanilla" then
        local si = item.getScriptItem and item:getScriptItem() or nil
        if not si or text == si:getTooltip() or text == FISH or text == getText(FISH) then return nil end
    end
    local words = getText(text)
    if string.find(words, "^Tooltip_[%w_]+$") then return nil end   -- (a key with no words)
    local out = {}
    pushLines(out, words, nil, false)
    for i = #out, OWN_LINES + 1, -1 do out[i] = nil end
    return #out > 0 and out or nil
end

-- What mods' tooltip code adds (a kept reading, or a new one), or nil.
local function readRows(item, player)
    if failsAll >= TRIES_ALL or not R.routes(item) then return nil end
    local pn = player and player:getPlayerNum() or 0
    local now = getTimestampMs()
    local list = kept[pn]
    if not list then list = {}; kept[pn] = list end
    local c = keptFor(list, item)
    -- (the tooltip draws nothing behind a right-click menu: what it said before stands)
    if not (c and now >= c.at and now < c.due) and not menuOpen() then
        local ft = item:getFullType()
        if (fails[ft] or 0) >= TRIES then return nil end
        local ok, rec, err = R._read(item, player)
        local took = getTimestampMs() - now
        if not ok then
            fails[ft] = (fails[ft] or 0) + 1
            failsAll = failsAll + 1
            if ZeD.logOnce then ZeD.logOnce("ItemTipRows: a mod's tooltip failed on " .. tostring(ft), err) end
        end
        c = { item = item, at = now, rows = rec and R._rowsOf(rec) or {},
              due = now + math.max(BEAT_MS, math.min(BEAT_MAX, took * BEAT_MUL)) }
        keep(list, c)
        R._reads = (R._reads or 0) + 1   -- (QA)
        R._took = took
    end
    return c and c.rows or nil
end

--- The rows for one item on the card (ZeD.ItemFactsPanel.addSource: item, player, the panel's key, the panel).
function R.rows(item, player, key, panel)
    if R._off or not (item and item.getFullType) then return nil end
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on() then return nil end
    -- (The Coroner shows its picture of a carried corpse whenever a tooltip of one is drawn)
    if item.isHumanCorpse and item:isHumanCorpse() then return nil end
    local rows = readRows(item, player)
    local own = R._ownText(item)
    if own then
        for _, r in ipairs(rows or {}) do own[#own + 1] = r end
        rows = own
    end
    if not rows or #rows == 0 then return nil end
    rows = R._newRows(rows, panel, item)
    return #rows > 0 and rows or nil
end

ZeD.ItemFactsPanel.addSource("tooltip", function(...) return R.rows(...) end, true)
