-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/Horse.lua
-- ============================================================================
-- SUPPORT FOR HORSE MOD (mod id Horse, Workshop 3661336777). Client.
--
-- The mod's poses for a horse on a butcher hook or in a trailer ask for the
-- animation variable isHorse on the figure, and the mod sets it on the game's
-- two windows only. ZeD's hook card (ObjectCardHook.lua) and trailer view
-- (MechTrailer.lua) draw figures of their own and hand each new one here:
--   ZeD.animalFigure(figure, animal)
-- ============================================================================

local MOD_ID = "Horse"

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

ZeD = ZeD or {}

-- the mod's own kinds of horse (HorseMod/Utils, isHorse)
local HORSES = { stallion = true, mare = true, filly = true }

function ZeD.animalFigure(figure, animal)
    if not HORSES[animal:getAnimalType()] then return end
    figure:setVariable("isHorse", true)
end
print("[ZeD] ModSupport: Horse Mod's hook and trailer poses")
