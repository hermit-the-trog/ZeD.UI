-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/RestoreHungerMoodles.lua
-- ============================================================================
-- SUPPORT FOR RESTORE HUNGER MOODLES (Workshop 3808538628). Client.
--
-- The game shows the well-fed moodle only from Stuffed (its third level); the
-- mod brings back the first two (Peckish gone: Satiated, Well Fed), drawn at
-- the foot of Moodles in Lua's column. ZeD draws the moodles itself, from
-- Stuffed as the game does, so the two early ones never showed.
--   * With the mod on, ZeD's moodles show the well-fed moodle from its first
--     level (ZeD.Moodles.foodEatenFrom), in the same pictures as the rest.
--     The mod's own extra drawing is quiet while ZeD draws the column
--     (ZeD_MoodleFrameworks.lua), so it is never shown twice.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "RestoreHungerMoodles"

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
ZeD.Moodles = ZeD.Moodles or {}   -- (ZeD_Moodles.lua keeps a table made before it runs)
ZeD.Moodles.foodEatenFrom = 1
