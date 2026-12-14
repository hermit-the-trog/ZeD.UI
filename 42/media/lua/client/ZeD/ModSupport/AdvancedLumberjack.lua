-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AdvancedLumberjack.lua
-- ============================================================================
-- SUPPORT FOR ADVANCED LUMBERJACK (mod id AdvancedLumberjack, Workshop 3842576676). Client. Dec 14 2026, 1.2.
-- The mod adds two skills, Lumberjack and Chainsaw, with a bonus at each level. A + beside each on the game's Skills
-- page opens a list of them. ZeD shows its own Skills tab, so the game's whole page came back as a second Skills tab
-- just for those two buttons. Here each skill's card on ZeD's tab has what the level gives and what the next one
-- will, in the mod's own words (ZeD.SkillsTab.addExtras, cardLines); the second tab goes (ZeD.StepAside.SUPPORTED).
-- Its volume sliders are in ZeD's Options already (ZeD_MainMenuOptionGroups).
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- Test: ZeDUI/tools/qa/v12_whole_sim.lua (LUMBER)
-- ============================================================================

local MOD_ID = "AdvancedLumberjack"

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

require "ZeD/SkillsTab"
require "ZeD/ZeD_SkillTipLines"

-- the words' name for a skill's levels (the chainsaw's can be another mod's: it has a setting for it), or nil
local function wordsOf(perk)
    local t = perk:getType()
    if Perks.Lumberjack and t == Perks.Lumberjack then return "IGUI_AL_BonusLevel" end
    if Perks.Chainsaw and t == Perks.Chainsaw then
        return ALChainsawExtensions and ALChainsawExtensions.chainsawLevelTextPrefix or "IGUI_AL_ChainBonusLevel"
    end
    return nil
end

ZeD.SkillsTab.addExtras("AdvancedLumberjack", { cardLines = function(_, perk, skill)
    local key = wordsOf(perk)
    if not key then return nil end
    local out = {}
    for n = math.max(1, skill.level), math.min(10, skill.level + 1) do
        out[#out + 1] = { text = getText("IGUI_AL_BonusLevel", n), total = true }
        for _, ln in ipairs(ZeD.SkillTipLines.split(getText(key .. n))) do
            if ln ~= "" then out[#out + 1] = { text = ln } end
        end
    end
    return out
end })

print("[ZeD] ModSupport: Advanced Lumberjack (its bonuses on the skill cards)")
