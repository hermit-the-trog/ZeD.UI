-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/EURY_CRAFTING.lua
-- ============================================================================
-- SUPPORT FOR BETTER CRAFTING (mod id EURY_CRAFTING, Workshop 3618123324). Client.
--
-- The mod adds a sort to the game's crafting and building windows: the most XP first. It is the last choice in the
-- Sort list of ZeD's Craft and Build tabs, under the mod's own name for it, with the mod's own figures (the XP this
-- character would get, its traits, books and the world's XP setting counted). The XP on the card: ZeD_CraftExtras.lua.
--
-- Test: ZeDUI/tools/qa/craft_extras_sim.lua
-- ============================================================================

local MOD_ID = "EURY_CRAFTING"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/CraftingCore"

local BC = require("EURY_CRAFTING/CraftingXP")
if type(BC) ~= "table" or type(BC.getRecipeXPAwards) ~= "function" or type(BC.getEffectiveXP) ~= "function" then return end

local KEEP_MS = 5000                  -- a skill's multiplier is worked out again after this
local awards = {}                     -- recipe -> the mod's list of what it awards
local mults, multsAt, multsFor = {}, 0, nil   -- skill -> its multiplier, for one character

local function score(recipe, playerObj)
    local now = getTimestampMs()
    if multsFor ~= playerObj or now - multsAt > KEEP_MS or now < multsAt then mults, multsAt, multsFor = {}, now, playerObj end
    local list = awards[recipe]
    if not list then list = BC.getRecipeXPAwards(recipe) or {}; awards[recipe] = list end
    local best = 0
    for _, a in ipairs(list) do
        if a.perk and a.amount then
            local m = mults[a.perk]
            if not m then
                m = BC.getEffectiveXP(playerObj, a.perk, 1) or 1
                mults[a.perk] = m
            end
            best = math.max(best, a.amount * m)
        end
    end
    return best
end

local words = getTextOrNull("IGUI_BetterCrafting_BestXPGain") or "Best XP Gain"
ZeD.CraftingCore.addSort("bestxp", function() return words end, score)

print("[ZeD] ModSupport: Better Crafting (its XP sort in the Craft and Build tabs)")
