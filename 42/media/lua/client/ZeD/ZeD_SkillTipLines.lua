-- ZeD-UI/42/media/lua/client/ZeD/ZeD_SkillTipLines.lua
-- ============================================================================
-- OTHER MODS' WORDS ON THE GAME'S SKILL TOOLTIP, IN ZeD'S SKILL CARD (client; Dec 14 2026, 1.2)
-- The game's Skills page shows a tooltip over each skill's bar, worked out by ISSkillProgressBar:updateTooltip into
-- one text (self.message). Mods add their lines to it: what a level gives (Detailed Skill Tooltips), a manual's XP
-- (RealismV), an aiming bonus while prone (Lethal Stealth). ZeD's Skills tab has no such bar, so those lines had no
-- place, and the game's whole page came back as a second Skills tab just for them (ZeD_ModPages). Here the mods'
-- own function runs on a stand-in bar for the skill pointed at, and what it adds beyond the game's own words goes in
-- the row's card, through the tab's general hook (ZeD.SkillsTab.addExtras, cardLines).
--
-- Only with a mod's function in place: told by the function itself, once, about the first time a card is asked for.
-- The game's own words are left out (the card has the level and its XP already), and so are Skill Recovery Journal's
-- when ZeD's own support carries them. Worked out at most twice a second, for the one skill pointed at.
--
-- Test: ZeDUI/tools/qa/skill_tip_lines_sim.lua
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/SafeMode"
require "ZeD/SkillsTab"
require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.SkillTipLines = ZeD.SkillTipLines or {}
local L = ZeD.SkillTipLines

local KEEP_MS = 500        -- a skill's lines are kept this long
local MAX_LINES = 16

L.off = nil                -- nil: not looked yet; true: nobody's function but the game's, or it kept failing
local fails = 0

local function word(key, ...)
    local ok, s = pcall(getText, key, ...)
    return ok and s or nil
end

-- "a <LINE> <RGB:1,1,1> b" as its lines, the tags gone; an empty one marks a gap
function L.split(message)
    local out = {}
    local text = tostring(message):gsub("<BR>", " <LINE> <LINE> ")
    local from = 1
    while true do
        local a, b = text:find("<LINE>", from, true)
        local piece = text:sub(from, (a or 0) - 1)
        piece = piece:gsub("<[^<>]*>", " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
        out[#out + 1] = piece
        if not a then return out end
        from = b + 1
    end
end

-- the game's own lines for this skill at this level, as its function words them
local function gamesOwn(perk, bar, at)
    local own = {}
    local function add(s) if s and s ~= "" then for _, ln in ipairs(L.split(s)) do own[ln] = true end end end
    local name, id = perk:getName(), tostring(perk:getId())
    local T = type(xpSystemText) == "table" and xpSystemText or {}      -- (the game's table of these words)
    add(name .. " " .. (T.lvl or word("IGUI_XP_level") or "") .. " " .. (at + 1))
    add(T.unlocked or word("IGUI_XP_UnLocked"))
    add(T.locked or word("IGUI_XP_Locked"))
    if round then add(word("IGUI_XP_tooltipxp", round(bar.xp, 2), bar.xpForLvl)) end
    -- (a translation's own copy of the function looks the description up by the skill's name)
    for _, k in ipairs({ id, name }) do
        add(word("IGUI_perks_" .. k .. "_Description"))
        add(word("IGUI_perks_" .. k .. "_Description" .. (at + 1)))
    end
    for _, p in ipairs({ "75%", "100%", "125%" }) do add(word("IGUI_XP_tooltipxpboost", p)) end
    local xp = bar.char:getXp()
    local m = xp and xp:getMultiplier(perk:getType()) or 0
    if m > 0 and round then add(word("IGUI_skills_Multiplier", round(m, 2))) end
    return own
end

--- What the mods add, from the whole text: its lines without the game's own.
function L.added(message, own)
    local out, skipping = {}, false
    for _, ln in ipairs(L.split(message)) do
        if ln == "" then
            skipping = false
        elseif ln == "Skill Recovery Journal" and ZeD.ModSupport and ZeD.ModSupport.SkillRecoveryJournal then
            skipping = true                 -- (its lines, to the next gap: ZeD's own support shows them)
        elseif not skipping and not own[ln] and #out < MAX_LINES then
            out[#out + 1] = { text = ln }
        end
    end
    return out
end

-- true when a mod's function words the tooltip
local function modded()
    if L.off == nil then
        local fn = ISSkillProgressBar and ISSkillProgressBar.updateTooltip
        L.owner = fn and ZeD.StepAside.ownerOfFn(fn, ZeD.StepAside.mods()) or nil
        L.off = L.owner == nil
        if L.owner then print("[ZeD] Skill card: " .. tostring(L.owner.name) .. "'s lines of the skill tooltip show there") end
    end
    return not L.off
end

local kept = {}            -- the last skill asked for: { perk, level, at, lines }

--- The lines mods add to the game's tooltip for a skill, or nil. skill: the tab's row ({ level = n }).
function L.lines(char, perk, skill)
    if not (char and perk) or ZeD.Safe.on("charinfo") or not modded() then return nil end
    local level = skill and skill.level or char:getPerkLevel(perk:getType())
    local t = getTimestampMs()
    if kept.perk == perk and kept.level == level and kept.char == char and math.abs(t - (kept.at or 0)) < KEEP_MS then return kept.lines end
    local ok, r = pcall(function()
        local bar = setmetatable({ char = char, perk = perk, level = level, xp = 0, xpForLvl = 0, message = nil, playerNum = char:getPlayerNum() },
            { __index = ISSkillProgressBar })
        bar.xpForLvl = ISSkillProgressBar.getXpForLvl(perk, level)
        bar.xp = math.min(ISSkillProgressBar.getPerkXp(bar) or 0, bar.xpForLvl or 0)
        local at = math.min(level, 9)          -- the level being worked on (the last one, with all ten)
        bar:updateTooltip(at)
        return bar.message and L.added(bar.message, gamesOwn(perk, bar, at)) or {}
    end)
    if not ok then
        fails = fails + 1
        -- (its own line, not ZeD.logOnce: that counts towards ZeD's safe mode, and this error is the mod's)
        if fails == 1 then print("[ZeD] Skill card: " .. tostring(L.owner and L.owner.name) .. "'s tooltip lines: " .. tostring(r)) end
        if fails >= 5 then L.off = true end
        r = nil
    end
    kept.perk, kept.level, kept.char, kept.at, kept.lines = perk, level, char, t, r
    return r
end

ZeD.SkillsTab.addExtras("SkillTipLines", { cardLines = function(char, perk, skill) return L.lines(char, perk, skill) end })
