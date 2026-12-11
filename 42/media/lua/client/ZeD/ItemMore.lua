-- ZeD-UI/42/media/lua/client/ZeD/ItemMore.lua
-- ============================================================================
-- MORE FACTS ON BELT SLOTS AND ITEM ROWS (1.2, Dec 11 2026; the extras list's #2). Client; a helper, no component
-- of its own (ZeD_Belt and InventoryRenderer ask it). Mockup: ZeDUI/mockups/v12_item_facts.png.
--
-- What players added Clean HotBar, Item Condition Overlay, Item Details and Dirty Hotbar for, read from the item
-- the way the game's own tooltip reads it:
--   M.edge(item)   a blade's sharpness, else the head's condition (an axe, a hammer): f 0..1 and the game's word
--                  ("Sharpness", "Head Condition"); the thin strip under (rows) or over (slots) the condition strip
--   M.gun(item)    a gun's rounds: "12+1" (in it, and 1 chambered) and whether it is jammed
--   M.holes(item)  a garment's holes (0 for anything else)
--   M.radioOn(item) a radio (a walkie) that is on: the belt lights its lamp (ItemMeter shows a battery radio's
--                  power as its one bar)
-- COST: a few game calls an item, kept a quarter second per item as ItemMeter keeps its bars (rows and slots ask
-- every frame).
-- ============================================================================

ZeD = ZeD or {}
ZeD.ItemMore = ZeD.ItemMore or {}
local M = ZeD.ItemMore

local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, o, ...)
    if ok then return v end
    return nil
end
local function isA(o, cls) local ok, v = pcall(instanceof, o, cls); return ok and v end
local function clamp(v) return math.max(0, math.min(1, v or 0)) end

-- The answers, kept per item for KEEP_MS (the whole table starts over)
M.KEEP_MS = 250
local _kept, _keptAt = {}, 0
local NONE = {}
local function kept(item)
    local now = ZeD._nowMs or (getTimestampMs and getTimestampMs()) or 0
    if now - _keptAt >= M.KEEP_MS or now < _keptAt then _kept, _keptAt = {}, now end
    local r = _kept[item]
    if r == nil then
        local ok, v = pcall(M.read, item)
        r = (ok and v) or NONE
        _kept[item] = r
    end
    return r
end

local _sharp, _head, _gen
local function words()
    if not _sharp or _gen ~= ZeD._trGen then
        _sharp, _head, _gen = getText("Tooltip_weapon_Sharpness"), getText("Tooltip_weapon_HeadCondition"), ZeD._trGen
    end
    return _sharp, _head
end

--- Everything at once, not kept: { edge, edgeWord, rounds, jammed, holes, on }
function M.read(item)
    if item == nil then return NONE end
    local r = {}
    if isA(item, "HandWeapon") then
        local sharp, head = words()
        if call(item, "hasSharpness") then
            local mx = call(item, "getMaxSharpness") or 1
            r.edge, r.edgeWord = clamp((call(item, "getSharpness") or 0) / ((mx > 0) and mx or 1)), sharp
        elseif call(item, "hasHeadCondition") then
            local mx = call(item, "getHeadConditionMax") or 0
            if mx > 0 then r.edge, r.edgeWord = clamp((call(item, "getHeadCondition") or 0) / mx), head end
        end
        if call(item, "isRanged") and (call(item, "getMaxAmmo") or 0) > 0 then
            local n = call(item, "getCurrentAmmoCount") or 0
            r.rounds = call(item, "isRoundChambered") == true and (tostring(n) .. "+1") or tostring(n)
            r.jammed = call(item, "isJammed") == true
        end
    elseif isA(item, "Clothing") then
        r.holes = call(item, "getHolesNumber") or 0
    elseif isA(item, "Radio") then
        local dd = call(item, "getDeviceData")
        r.on = dd ~= nil and call(dd, "getIsTurnedOn") == true
    end
    return r
end

function M.edge(item) local r = kept(item); return r.edge, r.edgeWord end
function M.gun(item) local r = kept(item); return r.rounds, r.jammed end
function M.holes(item) return kept(item).holes or 0 end
function M.radioOn(item) return kept(item).on == true end

--- The edge strip's height (rows and slots): half the compact strip
function M.edgeH() return ZeD.T.px(4) end

--- The rows' tag after the name, or nil: { text, mark } (a gun's rounds or Jammed, a garment's holes)
local _tag = {}
function M.rowTag(item)
    local r = kept(item)
    local T = ZeD.T
    if r.jammed then
        _tag.text, _tag.mark = ZeD.tr("UI_ZeD_Jammed"), T.danger
        return _tag
    end
    if r.rounds then
        _tag.text, _tag.mark = r.rounds, T.info
        return _tag
    end
    if r.holes and r.holes > 0 then
        _tag.text, _tag.mark = getText("Tooltip_clothing_holes") .. " " .. tostring(r.holes), T.warning
        return _tag
    end
    return nil
end

return M
