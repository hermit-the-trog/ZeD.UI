-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ProximityInventory.lua
-- ============================================================================
-- SUPPORT FOR PROXIMITY INVENTORY (mod id ProximityInventory; Workshop
-- 2847184718, and the copy 3669550831). Client.
--
-- The mod lists everything in reach in one container of the game's loot
-- window. ZeD has that list of its own (ZeD setup, Nearby loot: One list;
-- NearbyLoot.lua), which the mod's container must not double. This file gives
-- it the mod's key (Force selected, Numpad 0 unless changed), which otherwise
-- only changes the hidden window. In safe mode the key is the mod's again.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "ProximityInventory"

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

require "ZeD/Settings"

local ok, P = pcall(require, "ProximityInventory/ProximityInventory")
if not ok or type(P) ~= "table" or type(P.OnToggleForceSelected) ~= "function" then return end

local own = P.OnToggleForceSelected
function P.OnToggleForceSelected(...)
    if ZeD.Safe and ZeD.Safe.on() then return own(...) end
    ZeD.Settings.flipNearbyLoot()
end

print("[ZeD] ModSupport: Proximity Inventory (its key switches Nearby loot to One list and back)")
