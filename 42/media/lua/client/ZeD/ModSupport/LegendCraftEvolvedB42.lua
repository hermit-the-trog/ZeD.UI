-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LegendCraftEvolvedB42.lua
-- ============================================================================
-- SUPPORT FOR LEGEND CRAFT EVOLVED (mod id LegendCraftEvolvedB42, Workshop 3432470769). Client.
--
-- The mod upgrades weapons, and it keeps an upgraded weapon from being used up
-- in a recipe: its wrap of the game's craft start (ISEntityUI.HandcraftStartMultiple)
-- refuses the craft and the character says so (ContextMenu_SaveUpgrade). ZeD's
-- Craft tab queues its crafts itself, so that wrap was never asked.
--   * This file puts the same rule on the Craft tab's start
--     (ZeD.CraftingCore.addStartGuard): a craft that would use up a weapon the
--     mod has upgraded (its own test, LCUtils.checkLCStatus) is refused, with the
--     mod's words. A recipe that keeps the weapon (sharpening, a tool kept) is
--     not refused: only what the craft uses up is looked at.
--   * Its upgrades themselves run from its right-click rows, which come into
--     ZeD's item menu through the game's menu event.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "LegendCraftEvolvedB42"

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

require "ZeD/CraftingCore"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.LegendCraftEvolvedB42 = S

--- The mod's words when the craft would use up an upgraded weapon, else nil.
function S.guard(playerObj, logic, used)
    local U = LCUtils
    if not (U and type(U.checkLCStatus) == "function") then return nil end
    for _, item in ipairs(used or {}) do
        local ok, up = pcall(U.checkLCStatus, item)
        if ok and up == true then return getText("ContextMenu_SaveUpgrade") end
    end
    return nil
end

ZeD.CraftingCore.addStartGuard(MOD_ID, S.guard)
