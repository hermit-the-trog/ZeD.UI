-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ComfortableDryingRack.lua
-- ============================================================================
-- B42 COMFORTABLE DRYING RACK HANDLING GETS ITS RACKS (punch 307, the director, Dec 9 2026: "Build the rack fix for
-- 1.0.25"). Client.
--
-- The mod (Workshop 3800366689, mod id B42CDRH, by Antikristianos; read from its 1.6 code) brings its own window
-- for the game's seven plant and leather drying racks: it wraps ISEntityUI.OpenWindow and opens the game's rack
-- window with its panel inside. ZeD wraps the same open and draws racks in its own Craft tab
-- (StationMachine.lua), so with both on, ZeD's view won either way and the mod did nothing.
--
-- With the mod on, ZeD leaves the racks the mod names (its B42CDRH.capacity) to it: ZeD.Stations.classify calls
-- them nothing, so the Craft tab's station list skips them and ZeD's open hook hands the open on, to the mod.
-- Every other station (benches, ovens, other mods' machines) stays ZeD's.
-- ============================================================================

local MOD_ID = "B42CDRH"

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

require "ZeD/Stations"

--- True for a rack the mod handles (asked when a drying rack is classified, not for every object).
function ZeD.Stations.handsOff(obj)
    local C = B42CDRH
    if not (C and C.capacity) then return false end
    local ok, cap = pcall(C.capacity, obj)
    return ok and cap and true or false
end

print("[ZeD] ModSupport: Comfortable Drying Rack Handling has its racks")
