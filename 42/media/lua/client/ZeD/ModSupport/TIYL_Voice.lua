-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Voice.lua
-- ============================================================================
-- THIS IS YOUR LIFE (Workshop 3773911887): its "This Is Your Voice" lines and its two timed actions, in ZeD's parts.
--
-- Voice. The mod puts a character's lines over the head with addLineChatElement (TIYV.Presentation.showThought and
-- showSpeech), not with Say, so the line never reaches getSayLine, which ZeD's speech bubbles read (ZeD_Bubbles.lua
-- B.poll); under ZeD the line did not show (QA, Dec 1 2026). Here the two functions hand the mod's own words to ZeD's
-- speech bubble (B.say) and still give the engine its line, so the engine's clock (isSpeaking) times the bubble as
-- for any line; the engine's copy is then pushed out with empty lines, as B.poll does, so it is not drawn twice.
--
-- Actions. The mod's design brief and schematic actions have no Type label of ZeD's, so the action bar said
-- "Working"; their labels are the mod's own words (its UI_TIYL_DesignBrief_* keys).
--
-- Safe mode: the mod's own functions run untouched. Without the mod nothing here does anything.
-- ============================================================================
require "ZeD/ZeD_Bubbles"
require "ZeD/ZeD_ActionBar"

ZeD = ZeD or {}

-- the mod's timed action types and the mod's own key for each (read with getText: its words, ZeD's type)
if ZeD.ActionBar then
    ZeD.ActionBar.modLabelKeys = ZeD.ActionBar.modLabelKeys or {}
    ZeD.ActionBar.modLabelKeys.TIYLDesignBriefAction = "UI_TIYL_DesignBrief_Drafting"
    ZeD.ActionBar.modLabelKeys.TIYLStudySchematicAction = "UI_TIYL_DesignBrief_Studying"
end

local function safeOn() return ZeD.Safe and ZeD.Safe.on() end

-- the mod's line, given to ZeD's bubble; returns true when ZeD took it
local function toBubble(player, text)
    local B = ZeD.Bubbles
    if safeOn() or not (B and B.say and player) then return false end
    local ok, local1 = pcall(function() return player:isLocalPlayer() end)
    if not (ok and local1) then return false end
    local pn = player:getPlayerNum()
    pcall(B.say, pn, text)
    return true
end

local function wrap()
    local P = TIYV and TIYV.Presentation
    if not P or P._zedWrapped then return end
    P._zedWrapped = true
    local origThought, origSpeech = P.showThought, P.showSpeech
    -- the mod's own text is kept as it builds it: a thought between asterisks, speech as is
    P.showThought = function(player, textKey)
        if not player then return end
        local text = "*" .. getText(textKey) .. "*"
        origThought(player, textKey)   -- (the engine's line: its clock times ZeD's bubble)
        if toBubble(player, text) then
            for _ = 1, (ZeD.Bubbles.WIPE or 5) do pcall(player.addLineChatElement, player, "") end
        end
    end
    P.showSpeech = function(player, textKey)
        if not player then return end
        local text = getText(textKey)
        origSpeech(player, textKey)
        if toBubble(player, text) then
            for _ = 1, (ZeD.Bubbles.WIPE or 5) do pcall(player.addLineChatElement, player, "") end
        end
    end
end

-- the mod's files load before or after this one: wrap once the game has started (and now, if they are in)
wrap()
if Events and Events.OnGameStart then Events.OnGameStart.Add(wrap) end
