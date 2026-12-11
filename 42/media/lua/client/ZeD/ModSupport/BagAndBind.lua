-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/BagAndBind.lua
-- ============================================================================
-- SUPPORT FOR BAG & BIND (mod id BagAndBind, Workshop 3825634153). Client.
--
-- A character who is tied up or blindfolded cannot read the game's map; nor ZeD's, where the Map card opens by its
-- own tab too.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "BagAndBind"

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

require "ZeD/MapsTab"

local dark = ZeD.MapsTab.tooDark
function ZeD.MapsTab.tooDark(playerObj)
    local B = BagAndBind
    if playerObj and B and B.mapBlocked then
        local ok, yes = pcall(B.mapBlocked, playerObj)
        if ok and yes then return true end
    end
    return dark(playerObj)
end
