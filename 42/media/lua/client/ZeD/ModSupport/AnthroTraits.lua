-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AnthroTraits.lua
-- ============================================================================
-- SUPPORT FOR ANTHRO TRAITS (mod id AnthroTraits, Workshop 3025679944). Client.
--
-- The mod's traits change what a food gives a character (a carnivore gets more
-- from meat, a herbivore less; feral digestion and the rest). In the game's
-- tooltip it shows that by drawing the tooltip for a copy of the food carrying
-- the changed figures, and adds a line (more nutritious, less nutritious,
-- poisonous). Under ZeD the line already came to the item card (ItemTipRows),
-- but the card's figures were the food's own.
--   * This file hands ZeD the same copy the mod makes, through
--     ZeD.ItemFactsPanel.addFoodView: the copy of the food (instanceItem,
--     copyFoodFrom) with the mod's own sums put on it
--     (AnthroTraitsFoodUtilities: getAdditionalFoodStats, getFoodStats,
--     add, setToItem). The item card's Nutrition facts and the hover card's
--     hunger and thirst read it.
--   * A copy is kept about a second per food (the mod makes one every frame
--     its tooltip shows), and made again sooner when the food itself changes
--     (a bite, cooking).
-- The mod's older copies (before 42.15) have no food sums: nothing here then.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "AnthroTraits"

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

require "ZeD/ItemFactsPanel"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = { keep = {}, kept = 0 }
ZeD.ModSupport.AnthroTraits = S

local KEEP_MS = 1000   -- a copy is kept this long
local KEEP_MAX = 64    -- copies kept at most; past it the list starts over

-- The mod's food sums, or nil (looked up when used: its files can load after ours).
local function sums()
    if S.atfu ~= nil then return S.atfu or nil end
    local ok, m = pcall(require, "AnthroTraitsFoodUtilities")
    if ok and type(m) == "table" and type(m.getAdditionalFoodStats) == "function" and type(m.getFoodStats) == "function" then
        S.atfu = m
    else
        S.atfu = false
    end
    return S.atfu or nil
end
S._sums = sums

-- what says the food changed: its own hunger, cooked and burnt and rotten
local function signOf(item)
    local ok, s = pcall(function()
        return tostring(item:getHungerChange()) .. "|" .. tostring(item:isCooked()) .. "|" .. tostring(item:isBurnt())
            .. "|" .. tostring(item:isRotten())
    end)
    return ok and s or ""
end

--- The copy of the food with what it gives this player, or nil (the food's own figures stand).
function S.view(item, playerNum)
    local A = sums()
    if not (A and item and instanceof(item, "Food")) then return nil end
    local player = getSpecificPlayer and getSpecificPlayer(playerNum or 0)
    if not player then return nil end
    local now = getTimestampMs and getTimestampMs() or 0
    local sig = signOf(item)
    local k = S.keep[item]
    if k and k.player == player and k.sig == sig and now - k.at < KEEP_MS and now >= k.at then return k.copy end
    local add, extra = A.getAdditionalFoodStats(player, item)
    local copy = nil
    if add then
        local adjusted = A.getFoodStats(item):add(add, true, true)
        copy = instanceItem(item:getFullType())
        if copy then
            copy:copyFoodFrom(item)
            adjusted:setToItem(copy)
            if extra then extra:setToItem(copy) end
        end
    end
    if S.kept >= KEEP_MAX then S.keep, S.kept = {}, 0 end
    if not S.keep[item] then S.kept = S.kept + 1 end
    S.keep[item] = { player = player, sig = sig, at = now, copy = copy or false }
    return copy
end

ZeD.ItemFactsPanel.addFoodView(MOD_ID, function(item, playerNum)
    local copy = S.view(item, playerNum)
    return copy or nil
end)
