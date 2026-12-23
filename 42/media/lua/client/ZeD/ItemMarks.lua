-- ZeD-UI/42/media/lua/client/ZeD/ItemMarks.lua
-- ============================================================================
-- YOUR OWN MARK, AND NEW ON THINGS NEVER PICKED UP (1.2, Dec 11 2026; the extras list's #4). Client; a helper (the
-- lists ask it; the item card's chip and the right-click row are its own). Mockup: ZeDUI/mockups/v12_item_marks.png.
--
-- What players added Has Been Read's marks and Known And Collected for:
--   * Mine: a flag the player puts on a kind of thing (every Claw Hammer; a book by its title, a map, a tape by its
--     recording), from the card's flag chip (after Favorite, No craft and Dispose) or the right-click Mark / Unmark
--     (one thing or many picked). Every list shows the flag after the name; the grid a small flag at the cell's right.
--   * New (ZeD setup, "Mark things never picked up", off by default): a kind this character has never carried gets a
--     New tag after its name (in the grid a small sparkle). Carried once, by any way the game puts it in the character's
--     inventory or a bag they carry (picked up, made, found), and it goes.
-- KEPT: the character's mod data, ZeDMine and ZeDHad: { [kind] = true }, a kind a short string. Shows only: nothing
-- the character does changes.
-- COST: a list row asks twice a frame, kept per item for half a second. New: nothing while off; on, the character's
-- inventory (and the bags in it) is read again at most once a second after the game says a container changed.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/ItemCard"

ZeD = ZeD or {}
ZeD.ItemMarks = ZeD.ItemMarks or {}
local K = ZeD.ItemMarks

K.MINE, K.HAD = "ZeDMine", "ZeDHad"
K.KEEP_MS, K.SCAN_MS = 500, 1000
K.rev = K.rev or 0

local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, o, ...)
    if ok then return v end
    return nil
end

--- The kind a mark goes on: a tape by its recording, a map by its map, a titled book or a flier by its title, the
--- rest by its full type
function K.key(item)
    if item == nil then return nil end
    if call(item, "isRecordedMedia") then
        local id = call(call(item, "getMediaData"), "getId")
        if id then return "m:" .. tostring(id) end
    end
    if call(item, "IsMap") then
        local id = call(item, "getMapID")
        if id then return "p:" .. tostring(id) end
    end
    if call(item, "IsLiterature") and call(item, "hasModData") then
        local md = item:getModData()
        if type(md.literatureTitle) == "string" then return "t:" .. md.literatureTitle end
        if type(md.printMedia) == "table" and type(md.printMedia.title) == "string" then return "t:" .. md.printMedia.title end
    end
    return call(item, "getFullType")
end

-- the player's table name, or nil (made when make)
local function list(p, name, make)
    local md = p and call(p, "getModData")
    if type(md) ~= "table" then return nil end
    local t = md[name]
    if type(t) ~= "table" then
        if not make then return nil end
        t = {}
        md[name] = t
    end
    return t
end
local function send(p) pcall(function() p:transmitModData() end) end

--- "Mark things never picked up" (ZeD setup, off by default)
function K.newOn()
    local S = ZeD.Settings
    return S and S.newMarksOn and S.newMarksOn() or false
end

-- ----------------------------------------------------------------------------
-- What a row shows, kept per item
-- ----------------------------------------------------------------------------
local _kept, _keptAt, _keptRev = {}, 0, -1   -- (by player, then by item: split screen's players each their own)
local NONE, MINE, NEW, BOTH = {}, { mine = true }, { new = true }, { mine = true, new = true }
--- { mine = true?, new = true? } of an item for player p (a shared table: read it, never change it)
function K.state(p, item)
    if not (p and item) then return NONE end
    local now = ZeD._nowMs or getTimestampMs()
    if now - _keptAt >= K.KEEP_MS or now < _keptAt or _keptRev ~= K.rev then
        _kept, _keptAt, _keptRev = {}, now, K.rev
    end
    local byItem = _kept[p]
    if byItem == nil then byItem = {}; _kept[p] = byItem end
    local s = byItem[item]
    if s == nil then
        local newOn = K.newOn()
        local mine, had = list(p, K.MINE), newOn and list(p, K.HAD) or nil
        if newOn and not had then K.wake() end   -- (just switched on: the first reading, at the next tick)
        s = NONE
        if mine or had then
            local k = K.key(item)
            if k then
                local m, n = mine ~= nil and mine[k] == true, had ~= nil and not had[k]
                s = (m and n and BOTH) or (m and MINE) or (n and NEW) or NONE
            end
        end
        byItem[item] = s
    end
    return s
end

--- Is every one of items marked?
function K.allMine(p, items)
    local mine = list(p, K.MINE)
    if not mine then return false end
    for _, it in ipairs(items) do
        local k = K.key(it)
        if k and not mine[k] then return false end
    end
    return true
end

--- Marks every kind among items, or takes the mark off them all when every one has it
function K.toggle(p, items)
    if not (p and items and #items > 0) then return end
    local off = K.allMine(p, items)
    local mine = list(p, K.MINE, true)
    for _, it in ipairs(items) do
        local k = K.key(it)
        if k then mine[k] = (not off) or nil end
    end
    K.rev = K.rev + 1
    send(p)
end

-- ----------------------------------------------------------------------------
-- New: what the character has carried
-- ----------------------------------------------------------------------------
-- (Dec 22 2026, the hitch hunt: the whole of it was read in one tick, bags in it and bags in those, half a dozen
-- guarded calls a thing: with 500 things carried, 3,000 calls, each second while things were moved. Now K.SLICE things
-- a tick; what was new goes in at the end, together, so the marks change once.)
K.SLICE = 40
local function reading(p) return { p = p, boxes = { call(p, "getInventory") }, depth = { 0 }, b = 1, i = 0, new = {} } end
-- reads on; true when all of it was read
local function readOn(r, had)
    local left = K.SLICE
    while r.b <= #r.boxes do
        local items = call(r.boxes[r.b], "getItems")
        local n = items and items:size() or 0
        while r.i < n do
            if left <= 0 then return false end
            left = left - 1
            local it = items:get(r.i)
            r.i = r.i + 1
            local k = K.key(it)
            if k and not (had and had[k]) then r.new[k] = true end
            if r.depth[r.b] < 2 and instanceof(it, "InventoryContainer") then
                local box = call(it, "getInventory")
                if box then
                    local at = #r.boxes + 1
                    r.boxes[at] = box
                    r.depth[at] = r.depth[r.b] + 1
                end
            end
        end
        r.b, r.i = r.b + 1, 0
    end
    return true
end

--- Puts every kind the character carries now in their record, a part each call; true when it is done
function K.record(r)
    if not readOn(r, list(r.p, K.HAD)) then return false end
    local had = list(r.p, K.HAD, true)
    if not had then return true end
    local added = false
    for k in pairs(r.new) do had[k] = true; added = true end
    if added then K.rev = K.rev + 1; send(r.p) end
    return true
end

local reads = {}   -- (the readings on their way, one a character)
local dirty, nextAt = true, 0
function K.onContainerUpdate() if K.newOn() then dirty = true end end
-- what a character carries, read cheaply: the count of things on them and their weight. A pickup through the game's
-- own transfer action did not always send OnContainerUpdate (QA, Dec 11 2026: twigs and a branch stayed New), so a
-- change here wakes the read too.
local sig = {}
local function signature(p)
    local inv = call(p, "getInventory")
    if not inv then return nil end
    local items = call(inv, "getItems")
    return tostring(items and items:size() or 0) .. ":" .. tostring(call(inv, "getCapacityWeight") or 0)
end
function K.onTick()
    if #reads > 0 then
        if not K.newOn() then reads, sig = {}, {}; return end   -- (switched off half way: read again once it is on)
        local ok, done = pcall(K.record, reads[1])
        if done or not ok then table.remove(reads, 1) end
        return
    end
    local now = getTimestampMs()
    if now + 60000 < nextAt then nextAt = now end   -- (the clock set back)
    if now < nextAt then return end
    if not dirty then
        if not K.newOn() then return end
        nextAt = now + K.SCAN_MS
        for pn = 0, math.max(0, (getNumActivePlayers and getNumActivePlayers() or 1) - 1) do
            local p = getSpecificPlayer(pn)
            local s = p and signature(p)
            if s and s ~= sig[pn] then sig[pn] = s; dirty = true end
        end
        if not dirty then return end
    end
    nextAt = now + K.SCAN_MS
    dirty = false
    if not K.newOn() then return end
    for pn = 0, math.max(0, (getNumActivePlayers and getNumActivePlayers() or 1) - 1) do
        local p = getSpecificPlayer(pn)
        if p and not call(p, "isDead") then reads[#reads + 1] = reading(p) end
    end
    if #reads > 0 then return K.onTick() end   -- (the first part now)
end
--- The setting switched on: read the inventories now
function K.wake() dirty, nextAt = true, 0 end

-- ----------------------------------------------------------------------------
-- Drawing
-- ----------------------------------------------------------------------------
--- The room after a row's name the marks take (0: none)
function K.rowW(s)
    if s == nil or not (s.mine or s.new) then return 0 end
    local T = ZeD.T
    local w = 0
    if s.mine then w = w + T.px(12) + T.px(6) end
    if s.new then w = w + ZeD.Atoms.tagW(ZeD.tr("UI_ZeD_Mark_New"), true) + T.px(6) end
    return w
end

local _tagOpts = {}
--- A row's marks from x: the flag, then New. Returns the x after them.
function K.drawRow(el, s, x, y, rowH, focusTxt)
    local T = ZeD.T
    if s.mine then
        local q = T.px(12)
        local c = focusTxt or T.accentText or T.accent
        ZeD.Atoms.drawPxIcon(el, "flag", x, y + math.floor((rowH - q) / 2), q, 1, c)
        x = x + q + T.px(6)
    end
    if s.new then
        local word = ZeD.tr("UI_ZeD_Mark_New")
        _tagOpts.textColor = focusTxt or T.textDim
        ZeD.Molecules.drawTag(el, x, y + math.floor((rowH - T.px(16)) / 2), word, T.accentText or T.accent, _tagOpts)
        x = x + ZeD.Atoms.tagW(word, true) + T.px(6)
    end
    return x
end

--- A grid cell's marks, down its right side from x (the cell's right edge), y
function K.drawGrid(el, s, right, y)
    local T = ZeD.T
    local q = T.px(10)
    local c = T.accentText or T.accent
    if s.mine then
        ZeD.Atoms.drawPxIcon(el, "flag", right - q - T.px(2), y, q, 1, c)
        y = y + q + T.px(2)
    end
    if s.new then ZeD.Atoms.drawPxIcon(el, "sparkle", right - q - T.px(2), y, q, 1, c) end
end

-- ----------------------------------------------------------------------------
-- The card's chip, the right-click row, the events
-- ----------------------------------------------------------------------------
local function cardPlayer(pn) return getSpecificPlayer(pn or 0) end

ZeD.ItemCard.addMark("zedmark", {
    order = 100, icon = "flag", label = "UI_ZeD_Mark_Chip",
    state = function(item, pn)
        local p = cardPlayer(pn)
        if not (p and item) then return nil end
        return { on = K.allMine(p, { item }), hint = ZeD.tr("UI_ZeD_Mark_Hint", tostring(call(item, "getDisplayName") or "")) }
    end,
    activate = function(card, rect, pad)
        local p = cardPlayer(card and card.playerNum)
        if p and card.item then K.toggle(p, { card.item }) end
    end,
})
ZeD.ItemCard.addGen("zedmark", function() return K.rev end)

function K.onFillInventory(pn, context, raw)
    if ZeD.Safe and ZeD.Safe.on() then return end
    local p = getSpecificPlayer(pn)
    if not (p and context and raw) then return end
    local ok, items = pcall(ISInventoryPane.getActualItems, raw)
    if not ok or type(items) ~= "table" or #items == 0 then return end
    local opt = context:addOption(ZeD.tr(K.allMine(p, items) and "UI_ZeD_Mark_Remove" or "UI_ZeD_Mark_Add"), p,
        function() K.toggle(p, items) end)
    -- (its group by name: Mark and Unmark stand in one place, in every language)
    if opt then opt.zedPx, opt.zedCategory = "flag", "INFO" end
end

if ZeD.PxIcon and ZeD.PxIcon.addWarm then pcall(ZeD.PxIcon.addWarm, { "flag", "sparkle" }) end
if Events and not _G._zedItemMarksHooked then
    _G._zedItemMarksHooked = true
    Events.OnFillInventoryObjectContextMenu.Add(function(...) return ZeD.ItemMarks.onFillInventory(...) end)
    if Events.OnContainerUpdate then Events.OnContainerUpdate.Add(function() ZeD.ItemMarks.onContainerUpdate() end) end
    Events.OnTick.Add(function() ZeD.ItemMarks.onTick() end)
    if Events.OnCreatePlayer then Events.OnCreatePlayer.Add(function() ZeD.ItemMarks.wake() end) end
end

return K
