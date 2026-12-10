-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ArmorMakesSense.lua
-- ============================================================================
-- SUPPORT FOR ARMOR MAKES SENSE (mod id ArmorMakesSense, Workshop 3677430162).
-- Client. 1.1, Dec 10 2026: a player asked for it. This file carries the mod's
-- lines on a garment's tooltip; its Burden section in the Equip tab is
-- ModSupport/ArmorMakesSense_Burden.lua. What follows about the mod was read
-- from its own code (core/ArmorMakesSense_UITooltip.lua,
-- ArmorMakesSense_PresentationPolicy.lua).
--
-- The mod makes armor cost the body: weight that tires, gear that makes it
-- hard to breathe. On the game's tooltip of anything worn it adds up to two
-- rows (UITooltip.buildRows, drawn through a wrapper on the item's DoTooltip):
--   * Burden: how heavy the item is to wear, in pips (one per 2 kg of its
--     effective weight, four at most);
--   * Breathing: how much it restricts breathing, in pips, while the mod's
--     breathing model is on.
-- A row with no pip lit is left out. Its own text form, for a shared tooltip
-- controller, is "2/4".
--
-- ZeD's item card replaces the game's tooltip, so those rows only showed while
-- Alt was held. This file hands the card the same rows through the facts
-- panel's general hook (ZeD.ItemFactsPanel.addSource), as ZeD facts rows after
-- the garment's own fabric, condition and speed rows: the mod's label and its
-- pips as words ("2 / 4"), three in the warning color and four in the bad
-- color. ZeD draws no pips of its own. The values are the mod's, asked each
-- time the card builds its model; ZeD stores nothing.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "ArmorMakesSense"

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ItemFactsPanel"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.ArmorMakesSense = S

--- The mod's tooltip rows for one item as ZeD rows, and the group they follow (ZeD.ItemFactsPanel.addSource).
function S.rows(item)
    local AMS = ArmorMakesSense
    if type(AMS) ~= "table" or type(AMS.Core) ~= "table" or not item then return nil end
    local UT = AMS.Core.UITooltip
    if type(UT) ~= "table" or type(UT.buildRows) ~= "function" then return nil end
    local list = UT.buildRows(item)
    if type(list) ~= "table" or #list == 0 then return nil end
    local P = AMS.PresentationPolicy
    local count = (type(P) == "table" and tonumber(P.PIP_COUNT)) or 4
    local rows = {}
    for _, r in ipairs(list) do
        local pips = tonumber(r.pips) or 0
        if r.label ~= nil and pips > 0 then
            local vc = nil
            if pips >= count then vc = "bad" elseif pips >= count - 1 then vc = "warn" end
            rows[#rows + 1] = { label = tostring(r.label), value = string.format("%d / %d", pips, count), valueClass = vc }
        end
    end
    return rows, "garment"
end

ZeD.ItemFactsPanel.addSource("ArmorMakesSense", S.rows)
