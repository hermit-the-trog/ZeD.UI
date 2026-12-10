-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/NutritionReborn_Card.lua
-- ============================================================================
-- SUPPORT FOR NUTRITION REBORN (mod id NutritionReborn, Workshop 3848118948).
-- (1.1 merge, Dec 10 2026: the food and drink rows on the item card live here; the moodles in NutritionReborn.lua.)
-- Client. 1.1, Dec 10 2026: a player asked for it. What follows about the mod
-- was read from its own code (NR_UI.lua, NR_Knowledge.lua, NR_Core.lua).
--
-- The mod tracks up to ten nutrients (protein, carbohydrates, fats, fiber,
-- vitamins, iron, calcium, electrolytes; the sandbox can leave some out) and
-- adds a block under the game's item tooltip for food and drinks
-- (ISToolTipInv:render): what eating all of the item would give each nutrient,
-- as much as the character can know of it (NR.knowledge):
--   * "exact": the figures (a label to read, or a nutritionist or dietitian),
--     under "Nutrition (whole item)";
--   * "rough": "+", "++" or "+++" for each gain, from memory (tasted before,
--     a cook, the picture on the box), under "Nutrition (from memory)";
--   * "none": "Nutrition: unknown" and a note to taste it.
-- Then, where something is known, how the cooking changed it, a balanced dish,
-- and "Natural remedy" for a rich plant (also for someone whose journal has
-- that remedy). Its insulin vial shows the units left, and whether it froze.
-- The mod's option "tooltip" switches the food block off.
--
-- ZeD's item card replaces the game's tooltip, so that block only showed while
-- Alt was held. This file hands the card the same lines through the facts
-- panel's general hook (ZeD.ItemFactsPanel.addSource), as ZeD rows: the mod's
-- title, then each nutrient as a row under it with the mod's figure or marks
-- (a loss in the bad color, as the mod draws it red), after the card's own
-- Calories and macros on food, after the amount on a drink. The words are the
-- mod's own translations. The same knowledge rules: what the mod hides, the card
-- hides. ZeD stores nothing; the numbers are the mod's, asked each time the card
-- builds its model. The mod's moodles are not this file's business.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "NutritionReborn"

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
local S = {}
ZeD.ModSupport.NutritionRebornCard = S

local INSULIN = "NutritionReborn.Insulin"

-- The mod's words for a key (its NR.T keeps each translation once; getText when that is missing).
local function word(NR, key, arg)
    if arg ~= nil then return getText(key, arg) end
    if type(NR.T) == "function" then return NR.T(key) end
    return getText(key)
end

-- One of the mod's notes as a row: "Boiled: most of the vitamin C stays in the broth" reads as the label
-- "Boiled" and the value after the colon, so a long note wraps as a value does; a note with no colon is
-- all label. (string.find, not a pattern capture: Kahlua hands an empty capture back as nil)
local function noteRow(text, vc)
    text = tostring(text or "")
    local at = string.find(text, ":", 1, true)
    if at and at > 1 and at < #text then
        local label = text:sub(1, at - 1):gsub("%s+$", "")
        local value = text:sub(at + 1):gsub("^%s+", "")
        if label ~= "" and value ~= "" then return { label = label, value = value, valueClass = vc } end
    end
    return { label = text, value = "", valueClass = vc }
end

-- The insulin vial: units left, and a frozen vial that no longer works (as the mod's tooltip).
local function insulinRows(NR, item)
    local md = item.getModData and item:getModData() or nil
    local units = (md and md.nrU) or NR.INSULIN_VIAL
    if units == nil then return nil end
    local rows = { noteRow(word(NR, "UI_NR_Insulin_left", units)) }
    if (md and md.nrDead) or (item.isFrozen and item:isFrozen()) then
        rows[2] = { label = word(NR, "UI_NR_Insulin_frozen"), value = "", valueClass = "bad" }
    end
    return rows
end

--- The rows for one item on the card, and the group they follow (ZeD.ItemFactsPanel.addSource).
function S.rows(item, player)
    local NR = NutritionReborn
    if type(NR) ~= "table" or not item or not item.getFullType then return nil end
    local ft = item:getFullType()
    if ft == INSULIN then return insulinRows(NR, item) end
    -- the mod's own switch for its food block
    if type(NR.opt) == "function" then
        local ok, on = pcall(NR.opt, "tooltip")
        if ok and not on then return nil end
    end
    if type(NR.tracked) ~= "function" then return nil end

    local isFood = instanceof(item, "Food")
    local gains, after
    if isFood then
        if type(NR.estimateItem) ~= "function" then return nil end
        gains, after = NR.estimateItem(item), "macros"
    else
        local fc = item.getFluidContainer and item:getFluidContainer() or nil
        if not fc or type(NR.estimateFluid) ~= "function" then return nil end
        gains, after = NR.estimateFluid(fc), "amount"
    end
    if type(gains) ~= "table" then return nil end

    -- what this character can read of it: figures, a rough memory, or nothing (NR_Knowledge.lua)
    local p = player or getSpecificPlayer(0)
    local known = "exact"
    if type(NR.knowledge) == "function" and p then known = NR.knowledge(p, item) end

    local shown = {}
    for _, n in ipairs(NR.tracked()) do
        local v = gains[n.id]
        if type(v) == "number" and math.abs(v) >= 0.5 then shown[#shown + 1] = { id = n.id, v = v } end
    end
    if #shown == 0 then return nil end   -- (the mod shows no block either)

    local titleKey = known == "exact" and "UI_NR_Tooltip" or (known == "rough" and "UI_NR_Tooltip_rough" or "UI_NR_Tooltip_none")
    local rows = { { label = word(NR, titleKey), value = "" } }
    if known == "none" then
        rows[2] = { label = word(NR, "UI_NR_Tooltip_none_tip"), value = "", isSub = true }
    else
        if known == "rough" then table.sort(shown, function(a, b) return a.v > b.v end) end
        for _, e in ipairs(shown) do
            local value
            if known == "exact" then
                value = string.format("%+d", math.floor(e.v + 0.5))
            elseif e.v > 0 and type(NR.roughMark) == "function" then
                value = NR.roughMark(e.v)
            end
            if value then
                rows[#rows + 1] = { label = word(NR, "UI_NR_n_" .. e.id), value = value,
                                    valueClass = e.v < 0 and "bad" or nil, isSub = true }
            end
        end
    end

    -- how it was cooked, and a balanced dish (the mod's Cooking option)
    local sandbox = type(NR.sandbox) == "function" and NR.sandbox or function(_, d) return d end
    if known ~= "none" and isFood and sandbox("Cooking", true) then
        if type(NR.cookMethod) == "function" then
            local method = NR.cookMethod(item)
            if method and method ~= "raw" then rows[#rows + 1] = noteRow(word(NR, "UI_NR_Cook_" .. tostring(method))) end
        end
        if type(NR.itemDensity) == "function" and type(NR.dishBalance) == "function" then
            local _, fams = NR.itemDensity(item)
            local tier = fams and NR.dishBalance(fams) or 0
            if tier and tier > 0 then rows[#rows + 1] = noteRow(word(NR, "UI_NR_Dish_" .. tostring(tier))) end
        end
    end

    -- a plant or a cut far richer than its kind; someone with this remedy in their journal knows it on sight
    if type(NR.ItemExtra) == "table" and NR.ItemExtra[ft] and sandbox("Remedies", true) then
        local herbalist = false
        if type(NR.remedyId) == "function" and type(NR.journal) == "function" and type(NR.getState) == "function" and p then
            local remedy = NR.remedyId(ft)
            local j = remedy ~= nil and NR.journal(NR.getState(p)) or nil
            herbalist = j ~= nil and type(j.rem) == "table" and j.rem[remedy] == true
        end
        if known ~= "none" or herbalist then rows[#rows + 1] = noteRow(word(NR, "UI_NR_Remedy"), "good") end
    end

    return rows, after
end

ZeD.ItemFactsPanel.addSource("NutritionReborn", S.rows)
