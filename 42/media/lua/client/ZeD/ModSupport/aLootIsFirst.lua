-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/aLootIsFirst.lua
-- ============================================================================
-- SUPPORT FOR LOOT IS FIRST (mod id aLootIsFirst, Workshop 3032216726). Client.
--
-- The mod orders the game's lists by Name and by Category so that plain loot
-- comes first, then bags, then favorites (bags before the rest), then what is
-- attached to the belt. It does it in the game's own sort functions, which
-- ZeD's lists do not use: here ZeD's lists take the same order
-- (InventoryRenderer.setRank), the column's own order within. By Category it
-- holds inside each category, as ZeD keeps a category under one heading. The
-- mod's "extended sorting" switch counts: off, only the belt's things go last.
-- Worn and held things already stand last in ZeD.
--
-- Test: ZeDUI/tools/qa/loot_is_first_sim.lua
-- ============================================================================

local MOD_ID = "aLootIsFirst"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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

require "ZeD/InventoryRenderer"

local function rank(item)
    local r = 0
    local o = LootIsFirstSorter and LootIsFirstSorter.options
    if o and o.extendedSorting then
        local bag = item:IsInventoryContainer()
        if item:isFavorite() then r = bag and 2 or 3 elseif bag then r = 1 end
    end
    if item:getAttachedSlot() > -1 then r = r + 4 end
    return r
end

ZeD.InventoryRenderer.setRank(MOD_ID, rank)

print("[ZeD] Loot Is First support loaded")
return rank
