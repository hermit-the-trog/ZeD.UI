-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ImmersiveWeighing.lua
-- ============================================================================
-- SUPPORT FOR IMMERSIVE WEIGHING (Workshop 3791897755). Client.
--
-- The mod keeps a character's weight unknown: it takes the number and its
-- gaining and losing arrows off the game's character screen, and a scale
-- (standing still on one for three seconds) has the character say it. ZeD's
-- Identity tab showed the weight on the license all the same.
--   * With the mod on, the license's weight reads "--" and carries no gaining
--     or losing sign, as a license with no character does
--     (ZeD.IdentityTab.hideWeight). The scale works as before: the mod's own.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "ImmersiveWeighing"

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

ZeD = ZeD or {}
ZeD.IdentityTab = ZeD.IdentityTab or {}   -- (IdentityTab.lua keeps a table made before it runs)
ZeD.IdentityTab.hideWeight = function() return true end
