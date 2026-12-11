-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/SurvivalHUD.lua
-- ============================================================================
-- SUPPORT FOR [B42] SURVIVAL HUD (mod id SurvivalHUD, Workshop 3495906499).
-- Client.
--
-- A whole HUD: its hotbar and hand slots give way to ZeD's belt; its needs
-- icons (hunger, thirst, tiredness, temperature, sickness, health, endurance)
-- stay at the bottom of the screen. The mod hides the same needs from the
-- moodles (its HideMoodles, over Moodles in Lua's column), but ZeD draws the
-- moodles itself, so they showed twice. While its needs icons are up, ZeD's
-- moodles leave out the mod's list too (ZeD.Moodles.leaveOut). Its icons show
-- player 1's needs, so the other players of a split screen keep every moodle.
-- ============================================================================

local MOD_ID = "SurvivalHUD"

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

require "ZeD/ZeD_Moodles"

-- the mod's HIDDEN_MOODLES (HUD/MoodlesInLua/HideMoodles.lua)
local KEYS = { HUNGRY = true, ENDURANCE = true, THIRST = true, SICK = true, INJURED = true, TIRED = true,
               HYPERTHERMIA = true, HYPOTHERMIA = true, FOOD_EATEN = true }

local function on(playerNum)
    if playerNum ~= 0 then return false end
    local n = NeedsUI and NeedsUI.instance
    return n ~= nil and n:isVisible() == true
end

ZeD.Moodles.leaveOut({ id = MOD_ID, keys = KEYS, on = on })
print("[ZeD] ModSupport: Survival HUD's needs stay off ZeD's moodles")
