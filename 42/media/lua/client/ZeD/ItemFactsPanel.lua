-- ZeD-UI/42/media/lua/client/ZeD/ItemFactsPanel.lua
-- ============================================================================
-- ITEM FACTS PANEL REGISTRY - client; data only, no drawing.
-- Five item-type Facts panels - each a factory taking (item) and returning
-- a structured panel description, or nil if the item is not its target
-- type. The ItemCard organism gets an item's facts through factsFor(item)
-- instead of branching on item class itself.
--
-- Factory return shape:
--   nil  → this panel doesn't apply to the item
--   {
--     title         = "Nutrition Facts",
--     hasDisclosure = bool, -- 220w only: clothing collapses behind a chevron
--                           -- because zones compete for vertical space; other
--                           -- panels stay always-expanded
--     groups        = { -- separated by thin rules in render
--       { rows = { {label, value, valueClass, isSub, needsProbe, short?}, ... } },
--       (label and short are already translated; short is the 220w label)
--       ...
--     }
--   }
--
-- A group may carry a key ("garment", "macros", "amount"): a mod's rows added
-- through addSource (below, 1.1) can ask to follow that group.
--
-- needsProbe = true → the facts row appends a small "*" badge after the
-- label in the warning color: the value comes from a Java getter not yet
-- confirmed in-game. The flag comes off as each getter is confirmed.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/ZeD_HerbalName"   -- (ZeD.seesNutrition: the game's rule for who reads nutrition, QA K17)
ZeD = ZeD or {}
ZeD.ItemFactsPanel = ZeD.ItemFactsPanel or {}

local M = ZeD.ItemFactsPanel
local safeGet = ZeD.Atoms and ZeD.Atoms.safeGet or function(item, m, ...)
    if not item then return nil end
    local fn = item[m]; if not fn then return nil end
    local ok, r = pcall(fn, item, ...); if ok then return r end; return nil
end

-- ---------------------------------------------------------------------------
-- Internal helpers
-- ---------------------------------------------------------------------------

-- Format a percentage-like int with sign, e.g. "5%" / "-2%" / "+15%"
local function _pct(n, withSign)
    if not n then return nil end
    n = math.floor(n + 0.5)
    if withSign and n > 0 then return "+" .. tostring(n) .. "%" end
    return tostring(n) .. "%"
end

-- A 0..1 value as whole hundredths, rounded: these are floats, and 0.35 reads back as 0.34999...
local function _hundredths(n)
    return math.floor(n * 100 + 0.5)
end

-- Color class from a 0..1 ratio: dim at 0 or nil, bad under 0.3, warn under
-- 0.6, plain up to 0.85, good from there on.
local function _condClass(ratio)
    if not ratio or ratio <= 0 then return "dim" end
    if ratio < 0.3  then return "bad"  end
    if ratio < 0.6  then return "warn" end
    if ratio < 0.85 then return nil    end  -- normal
    return "good"
end

-- ---------------------------------------------------------------------------
-- DefenseFacts - clothing
-- ---------------------------------------------------------------------------
function M.DefenseFacts(item)
    if not item then return nil end
    local isClothing = safeGet(item, "IsClothing")
    if not isClothing and not (instanceof and instanceof(item, "Clothing")) then
        return nil
    end

    -- Defense values (the item's flat figures - any per-zone view is the
    -- organism's business; the factory shows the item-level defense).
    -- Read from the clothing itself: of these
    -- the script item has only insulation and getConditionLowerChance. Same
    -- scales as the game's tooltip: defense 0..100, the thermal three 0..1.
    local biteDef    = safeGet(item, "getBiteDefense")
    local scratchDef = safeGet(item, "getScratchDefense")
    local bulletDef  = safeGet(item, "getBulletDefense")
    local insulation = safeGet(item, "getInsulation")
    local windRes    = safeGet(item, "getWindresistance")
    local waterRes   = safeGet(item, "getWaterResistance")
    -- A multiplier on defense at the neck, and the game ignores it at 1 (every
    -- item that sets none): only a value under 1 says anything.
    local neckProt   = safeGet(item, "getNeckProtectionModifier")
    if neckProt and neckProt >= 1 then neckProt = nil end
    -- The game rolls this 1-in-N only for clothing that cannot get holes; the
    -- rest lose condition per hole, whatever the script says. An explicit
    -- false: a build without the call shows "-", never a wrong figure.
    local condLoss   = nil
    if safeGet(item, "getCanHaveHoles") == false then
        condLoss = safeGet(item, "getConditionLowerChance")
    end

    local panel = {
        title         = ZeD.tr("UI_ZeD_Card_FactsDefense"),
        hasDisclosure = true,  -- 220w: zones compete, defense behind chevron
        groups        = {},
    }

    -- Group 0: the garment itself (D4, Nov 12 2026: the card's top block keeps Kind and Weight only, so the
    -- fabric, the condition and the speed changes show here, once). The condition row is zoneCond: the Zones
    -- heading shows the same overall percent when the garment has zones, and the card then leaves this row out.
    -- mirrorKey: the card colors it while a repair runs (ItemCardOrganism.lua, the state mirror).
    do
        local fab = safeGet(item, "getFabricType")
        if not fab or fab == "" then fab = "Cotton" end
        local fv = ZeD.ItemCard and ZeD.ItemCard.FACT_VALUES      -- (the game keeps the fabric's name in English)
        fab = fv and fv[tostring(fab)] and ZeD.tr(fv[tostring(fab)]) or fab
        local condMax = safeGet(item, "getConditionMax") or 1
        local cond    = safeGet(item, "getCondition") or condMax
        local r       = math.max(0, math.min(1, cond / math.max(1, condMax)))
        local rows = {
            {label = ZeD.tr("UI_ZeD_Card_Fabric"), value = tostring(fab)},
            {label = getText("IGUI_invpanel_Condition"), value = string.format("%d%%", math.floor(r * 100 + 0.5)),
             valueClass = _condClass(r), mirrorKey = "condition", zoneCond = true},
        }
        local combat = safeGet(item, "getCombatSpeedModifier")
        if combat and combat ~= 1.0 then
            local pc = math.floor((combat - 1) * 100 + 0.5)
            rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_Combat"), value = string.format("%+d%%", pc),
                valueClass = pc < 0 and "warn" or (pc > 0 and "good" or nil)}
        end
        local run = safeGet(item, "getRunSpeedModifier")
        if run and run ~= 1.0 then
            local pr = math.floor((run - 1) * 100 + 0.5)
            rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_Run"), value = string.format("%+d%%", pr),
                valueClass = pr < 0 and "warn" or (pr > 0 and "good" or nil)}
        end
        panel.groups[#panel.groups + 1] = { rows = rows, key = "garment" }   -- (key: a mod's rows can follow it, addSource)
    end

    -- Group 1: bite/scratch/bullet. No status mark on these rows - protection
    -- is good news and the number says it; a zero only dims.
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = getText("Tooltip_BiteDefense"),    short = ZeD.tr("IGUI_health_Bite"),
             value = biteDef    and _pct(biteDef)    or "0%",
             valueClass = not ((biteDef    or 0) > 0) and "dim" or nil},
            {label = getText("Tooltip_ScratchDefense"), short = ZeD.tr("IGUI_health_Scratch"),
             value = scratchDef and _pct(scratchDef) or "0%",
             valueClass = not ((scratchDef or 0) > 0) and "dim" or nil},
            {label = getText("Tooltip_BulletDefense"),  short = ZeD.tr("IGUI_health_Bullet"),
             value = bulletDef  and _pct(bulletDef)  or "0%",
             valueClass = not ((bulletDef  or 0) > 0) and "dim" or nil},
        },
    }

    -- Group 2: thermal + water + neck
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = getText("Tooltip_item_Insulation"), value = insulation and string.format("%d / 100", _hundredths(insulation)) or "-",
             valueClass = (not insulation) and "dim" or nil, needsProbe = insulation == nil},
            {label = getText("IGUI_Temp_WindResistance"), short = ZeD.tr("UI_ZeD_Card_ShortWind"),
             value = windRes and string.format("%d / 100", _hundredths(windRes)) or "-",
             valueClass = (not windRes) and "dim" or nil, needsProbe = windRes == nil},
            {label = getText("Tooltip_item_Waterresist"), short = ZeD.tr("UI_ZeD_Card_ShortWaterRes"),
             value = waterRes and string.format("%d / 100", _hundredths(waterRes)) or "-",
             valueClass = "dim"},
            {label = ZeD.tr("UI_ZeD_Card_NeckProt"), short = ZeD.tr("UI_ZeD_Card_ShortNeckProt"),
             value = neckProt and string.format("%d%%", _hundredths(neckProt)) or "-",
             valueClass = "dim"},
        },
    }

    -- Group 3: condition decay
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("UI_ZeD_Card_CondLossHit"), short = ZeD.tr("UI_ZeD_Card_ShortCondHit"),
             value = condLoss and "1 / " .. tostring(condLoss) or "-"},
            {label = ZeD.tr("UI_ZeD_Card_OneInN"), short = ZeD.tr("UI_ZeD_Card_ShortOneInN"),
             value = condLoss and tostring(condLoss) or "-", isSub = true},
        },
    }

    return panel
end

-- ---------------------------------------------------------------------------
-- WHAT A FOOD GIVES THIS PLAYER (1.2, Dec 12 2026). A mod whose traits change what a food gives (Anthro Traits: a
-- carnivore gets more from meat) shows it in the game's tooltip by drawing it for a copy of the food with the changed
-- figures. Its support file hands the card and the hover card that copy here:
--   ZeD.ItemFactsPanel.addFoodView(id, fn)   fn(item, playerNum) -> the item to read the figures from, or nil
-- The first view that answers wins; none, the food itself. Asked inside pcall.
-- ---------------------------------------------------------------------------
M.foodViews = M.foodViews or {}
function M.addFoodView(id, fn)
    M.gen = (M.gen or 0) + 1   -- (a card showing a food builds again)
    for _, v in ipairs(M.foodViews) do
        if v.id == id then v.fn = fn; return end
    end
    M.foodViews[#M.foodViews + 1] = { id = id, fn = fn }
end
function M.foodItem(item, playerNum)
    for _, v in ipairs(M.foodViews) do
        local ok, got = pcall(v.fn, item, playerNum)
        if ok and got then return got end
    end
    return item
end

-- ---------------------------------------------------------------------------
-- NutritionFacts - food
-- ---------------------------------------------------------------------------
function M.NutritionFacts(item, playerNum)
    if not item then return nil end
    if not (instanceof and instanceof(item, "Food")) then return nil end
    item = M.foodItem(item, playerNum)   -- (a mod that changes what a food gives this player: its figures, below)

    local hunger   = safeGet(item, "getHungerChange")
    local thirst   = safeGet(item, "getThirstChange")
    local cal      = safeGet(item, "getCalories")
    local protein  = safeGet(item, "getProteins")
    local fat      = safeGet(item, "getLipids")
    local carbs    = safeGet(item, "getCarbohydrates")
    -- (no poison row: the game's food tooltip never shows poison, and the card showed "Sickness risk +10%" on a
    -- poisonous berry the game hides, with or without Herbalist; QA K3, Nov 25 2026)
    local boredom  = safeGet(item, "getBoredomChange")
    local happy    = safeGet(item, "getUnhappyChange")

    local panel = {
        title         = ZeD.tr("UI_ZeD_Card_FactsNutrition"),
        hasDisclosure = false,
        groups        = {},
    }

    -- Group 1: hunger + thirst (the two primary needs the food addresses)
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("UI_ZeD_Card_HungerReduction"), value = hunger and string.format("%+d", -math.floor(hunger * 100 + 0.5)) or "-"},
            {label = ZeD.tr("UI_ZeD_Card_ThirstReduction"), value = thirst and string.format("%+d", -math.floor(thirst * 100 + 0.5)) or "-"},
        },
    }

    -- Group 2: macro nutrients, only where the game's tooltip lists them: a Nutritionist, or a packaged food whose
    -- label the player can read (Food.DoTooltip; ZeD_HerbalName.lua). A packaged food the player can't read gets the
    -- game's one Nutrition line with the reason, as the tooltip does (QA K17, Nov 25 2026)
    local seen, why = true, nil
    if ZeD.seesNutrition then
        seen, why = ZeD.seesNutrition(item, getSpecificPlayer and getSpecificPlayer(playerNum or 0) or nil)
    end
    if seen then
        panel.groups[#panel.groups + 1] = {
            key = "macros",   -- (a mod's nutrients follow it, addSource; the same key on the reason's group below)
            rows = {
                {label = getText("Tooltip_food_Calories"), value = cal     and tostring(math.floor(cal     + 0.5))             or "-"},
                {label = getText("Tooltip_food_Prots"),    value = protein and string.format("%d g", math.floor(protein + 0.5)) or "-"},
                {label = getText("Tooltip_food_Fat"),      value = fat     and string.format("%d g", math.floor(fat     + 0.5)) or "-"},
                {label = getText("Tooltip_food_Carbs"),    value = carbs   and string.format("%d g", math.floor(carbs   + 0.5)) or "-"},
            },
        }
    elseif why then
        panel.groups[#panel.groups + 1] = {
            key = "macros",
            rows = { {label = getText("Tooltip_food_Nutrition"), value = getText(why), valueClass = "dim"} },
        }
    end

    -- Group 3: secondary effects
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = getText("Tooltip_food_Boredom"),    value = boredom and string.format("%+d", math.floor(boredom + 0.5)) or "-",
             valueClass = (boredom or 0) > 0 and "warn" or nil},
            {label = ZeD.tr("UI_ZeD_Card_Happiness"),    value = happy   and string.format("%+d", math.floor(-happy  + 0.5)) or "-"},
        },
    }

    -- Group 4: its state, cooked and fresh (D4: here, once, no longer in the card's top block). mirrorKey: the card
    -- colors the Cooked row while it cooks (ItemCardOrganism.lua, the state mirror).
    do
        local cooked = safeGet(item, "isCooked")
        local burnt  = safeGet(item, "isBurnt")
        local raw    = safeGet(item, "isbDangerousUncooked")
        local cookedStr, cookedClass
        if burnt      then cookedStr, cookedClass = getText("Tooltip_food_Burnt"),  "bad"
        elseif cooked then cookedStr, cookedClass = getText("Tooltip_food_Cooked"), "good"
        elseif raw    then cookedStr, cookedClass = ZeD.tr("UI_ZeD_Card_Raw"),     "bad"
        else               cookedStr, cookedClass = "-",                           "dim" end
        local rows = {
            {label = getText("Tooltip_food_Cooked"), value = cookedStr, valueClass = cookedClass, mirrorKey = "cooked"},
        }
        if safeGet(item, "isRotten") then
            rows[#rows + 1] = {label = getText("Tooltip_food_Fresh"), value = getText("Tooltip_food_Rotten"), valueClass = "bad"}
        elseif safeGet(item, "isFresh") and (safeGet(item, "getOffAge") or 0) < 1000000000 then   -- (not on what never goes off; c30-B2)
            rows[#rows + 1] = {label = getText("Tooltip_food_Fresh"), value = getText("Tooltip_food_Fresh"), valueClass = "good"}
        elseif (safeGet(item, "getOffAge") or 0) > 0 and (safeGet(item, "getOffAgeMax") or 0) < 1000000000 then
            -- neither fresh nor rotten: stale, as the loot card says (QA B10-3)
            rows[#rows + 1] = {label = getText("Tooltip_food_Fresh"), value = getText("Tooltip_food_Stale"), valueClass = "warn"}
        end
        -- one row for freezing: "Frozen" once solid, "Freezing" with its percent while it freezes or thaws. Warn
        -- only while frozen and the food is not one meant to be frozen (the penalties need the flag) (QA B10-3)
        do
            local frozen = safeGet(item, "isFrozen")
            local ftime  = safeGet(item, "getFreezingTime") or 0
            if frozen or ftime > 0 then
                local good = false
                if frozen then
                    local ok, tagged = pcall(function() return ItemTag and item:hasTag(ItemTag.GOOD_FROZEN) end)
                    good = (ok and tagged) or safeGet(item, "getType") == "Icecream"
                end
                local value
                if ftime > 0 and ftime < 100 then value = string.format("%d%%", math.floor(ftime + 0.5))
                else value = getText("Tooltip_food_Frozen") end
                rows[#rows + 1] = {label = frozen and getText("Tooltip_food_Frozen") or getText("IGUI_invpanel_FreezingTime"),
                    value = value, valueClass = (frozen and not good) and "warn" or nil}
            end
        end
        panel.groups[#panel.groups + 1] = { rows = rows }
    end

    return panel
end

-- ---------------------------------------------------------------------------
-- CombatFacts - weapons
-- ---------------------------------------------------------------------------
function M.CombatFacts(item, playerNum)
    if not item then return nil end
    if not (instanceof and instanceof(item, "HandWeapon")) then return nil end

    local dmgMin    = safeGet(item, "getMinDamage")
    local dmgMax    = safeGet(item, "getMaxDamage")
    local rangeMin  = safeGet(item, "getMinRange")
    local rangeMax  = safeGet(item, "getMaxRange")
    local swingTime = safeGet(item, "getSwingTime")
    local knockback = safeGet(item, "getPushBackMod")
    local cond      = safeGet(item, "getCondition")
    local condMax   = safeGet(item, "getConditionMax")
    local critChance= safeGet(item, "getCriticalChance")
    -- the ammo's own name ("9mm Rounds"); getAmmoType is an AmmoType object, which tostring
    -- would print as its registry id ("base:bullets_9mm")
    local ammoType
    if ZeD.Atoms and ZeD.Atoms.ammoOf then
        local _, an = ZeD.Atoms.ammoOf(item)
        ammoType = an
    else
        ammoType = safeGet(item, "getAmmoType")
    end

    local panel = {
        title         = ZeD.tr("UI_ZeD_Card_FactsCombat"),
        hasDisclosure = false,
        groups        = {},
    }

    -- Group 1: damage + reach
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = getText("Tooltip_weapon_Damage"), value = (dmgMin and dmgMax) and string.format("%.1f - %.1f", dmgMin, dmgMax) or "-"},
            {label = getText("Tooltip_weapon_Range"),  value = (rangeMin and rangeMax) and string.format("%.1f - %.1f m", rangeMin, rangeMax) or "-"},
            {label = ZeD.tr("UI_ZeD_Card_Swing"),      value = swingTime and ZeD.tr("UI_ZeD_Card_SwingSeconds", string.format("%.2f", swingTime)) or "-"},
        },
    }

    -- Group 2: handling + crit
    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("UI_ZeD_Card_Knockback"),  value = knockback   and string.format("%.2f", knockback)   or "-"},
            {label = ZeD.tr("UI_ZeD_Card_CritPct"),    value = critChance  and string.format("%d%%", critChance)  or "-"},
        },
    }

    -- Group 3: durability + ammo. A gun's rounds loaded follow its ammo's name ("9mm Rounds | 5 / 15"; D4: here,
    -- once, no longer in the card's top block). mirrorKey: the card colors Condition while a repair runs.
    local ratio  = (cond and condMax and condMax > 0) and (cond / condMax) or nil
    local hasAmmo = ammoType and ammoType ~= ""
    local ammoStr = hasAmmo and tostring(ammoType) or "-"
    if hasAmmo then
        local cap = safeGet(item, "getMaxAmmo")
        if cap then ammoStr = ammoStr .. " | " .. string.format("%d / %d", safeGet(item, "getCurrentAmmoCount") or 0, cap) end
    end
    -- a jammed gun says so on its own row under Condition, as a bag shows Tainted (QA B5-11, B8-1): beside the
    -- rounds it made the line wider than the narrow card (QA B8-1)
    local jammed = safeGet(item, "isJammed") == true
    local g3rows = {
        {label = getText("Tooltip_weapon_Condition"), value = (cond and condMax) and string.format("%d / %d", cond, condMax) or "-",
         valueClass = _condClass(ratio), mirrorKey = "condition"},
    }
    -- the label alone with the red square, no value (QA B8-1)
    if jammed then g3rows[#g3rows + 1] = {label = (ZeD.ItemCard and ZeD.ItemCard.jammedWords and ZeD.ItemCard.jammedWords()) or ZeD.tr("UI_ZeD_Jammed"),
                                            value = "", valueClass = "bad"} end   -- (names the Rack key: KISS #54)
    -- (1.2, the extras list's #7) a blade's sharpness, else a head's condition, in the game's own words
    if safeGet(item, "hasSharpness") then
        local sh, shMax = safeGet(item, "getSharpness"), safeGet(item, "getMaxSharpness")
        local r = (sh and shMax and shMax > 0) and (sh / shMax) or nil
        g3rows[#g3rows + 1] = {label = getText("Tooltip_weapon_Sharpness"), value = r and string.format("%d%%", math.floor(r * 100 + 0.5)) or "-",
                               valueClass = _condClass(r)}
    elseif safeGet(item, "hasHeadCondition") then
        local hc, hcMax = safeGet(item, "getHeadCondition"), safeGet(item, "getHeadConditionMax")
        g3rows[#g3rows + 1] = {label = getText("Tooltip_weapon_HeadCondition"), value = (hc and hcMax) and string.format("%d / %d", hc, hcMax) or "-",
                               valueClass = _condClass((hc and hcMax and hcMax > 0) and (hc / hcMax) or nil)}
    end
    g3rows[#g3rows + 1] = {label = getText("Tooltip_weapon_Ammo"), value = ammoStr,
                           valueClass = (not hasAmmo) and "dim" or nil}
    panel.groups[#panel.groups + 1] = { rows = g3rows }

    -- Group 4 (1.2, the extras list's #7): how far it is heard and how often it wears, as the game rolls them. A hit
    -- (zombie or anything but a tree) loses condition 1 in (its chance + the character's maintenance bonus, the
    -- Maintenance level and half the weapon's own skill); a shot 1 in its chance, no bonus; a tree hit rolls twice,
    -- 1 in (the chance, doubled for an axe, + the character's bonus) and then the hit's own.
    local g4 = M.wearRows(item, getSpecificPlayer and getSpecificPlayer(playerNum or 0) or nil)
    if g4 then panel.groups[#panel.groups + 1] = { rows = g4 } end

    return panel
end

--- The noise and wear rows of a weapon for character chr (nil: no bonus), or nil
function M.wearRows(item, chr)
    local rows = {}
    local radius = safeGet(item, "getSoundRadius")
    if radius and radius > 0 then
        rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_NoiseReach"),
                           value = ZeD.tr(radius == 1 and "UI_ZeD_Veh_TilesOne" or "UI_ZeD_Veh_Tiles", radius)}
    end
    local clc = safeGet(item, "getConditionLowerChance")
    local cmax = safeGet(item, "getConditionMax")
    if clc and clc > 0 and cmax and cmax > 0 then
        if safeGet(item, "isRanged") then
            rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_WearShot"), value = ZeD.tr("UI_ZeD_Card_OneIn", clc)}
        else
            local bonus = (chr and safeGet(item, "getMaintenanceMod", false, chr)) or 0
            local hit = clc + bonus
            rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_WearHit"), value = ZeD.tr("UI_ZeD_Card_OneIn", hit)}
            local tree = safeGet(item, "getTreeDamage")
            if tree and tree > 0 then
                local axe = Perks and safeGet(item, "getPerk") == Perks.Axe
                local first = clc * (axe and 2 or 1) + ((chr and safeGet(chr, "getMaintenanceMod")) or 0)
                rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_WearTree"), value = ZeD.tr("UI_ZeD_Card_OneIn", math.max(1, first) * hit)}
            end
        end
    end
    if #rows == 0 then return nil end
    return rows
end

-- ---------------------------------------------------------------------------
-- ContainerFacts - bags / boxes / cooking pots. The capacity is the card's
-- character's (playerNum): getEffectiveCapacity, so Organized holds more and
-- Disorganized less, as the game checks a transfer and shows it in its own
-- tooltip and inventory (the bare getCapacity ignores both traits).
-- ---------------------------------------------------------------------------
function M.ContainerFacts(item, playerNum)
    if not item then return nil end
    local inv = safeGet(item, "getInventory")
    if not inv then return nil end

    local chr     = getSpecificPlayer and getSpecificPlayer(playerNum or 0) or nil
    local cap     = safeGet(inv, "getEffectiveCapacity", chr) or safeGet(inv, "getCapacity") or safeGet(item, "getCapacity")
    local current = safeGet(inv, "getContentsWeight")
    local nItems  = safeGet(inv, "getItems")
    local count   = nItems and safeGet(nItems, "size") or nil
    local reduce  = safeGet(item, "getWeightReduction")

    local fillRatio = (cap and cap > 0 and current) and (current / cap) or nil

    local panel = {
        title         = ZeD.tr("UI_ZeD_Card_FactsContainer"),
        hasDisclosure = false,
        groups        = {},
    }

    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("Tooltip_container_Capacity"), value = (current and cap) and ZeD.Atoms.loadText(current, cap) or "-",
             valueClass = _condClass(fillRatio and (1 - fillRatio) or nil)},
            {label = ZeD.tr("UI_ZeD_Card_Items"), value = count and tostring(count) or "-"},
        },
    }

    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("UI_ZeD_Card_WeightReduction"), value = reduce and string.format("%d%%", reduce) or "-",
             valueClass = (reduce and reduce > 0) and "good" or "dim"},
        },
    }

    return panel
end

-- ---------------------------------------------------------------------------
-- LiquidFacts - a liquid container: what is in it, exactly (punch list 152; the director, Nov 11 2026: hovering
-- shows the level, "It's not until you inspect it ... where you see how much is in it"). Each liquid and how much of
-- it, largest first; the game's "Tainted" on it where the game's tooltip shows that; the total in the container's
-- capacity; "Empty" or "Unknown" (the game's words) where so. The water card's rules (ObjectCardFluid.lua,
-- ZeD.Fluid). First in the list, so a saucepan of water shows its water, then its combat facts below.
-- ---------------------------------------------------------------------------
function M.LiquidFacts(item, playerNum)
    if not item then return nil end
    local fc = ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item) or safeGet(item, "getFluidContainer")
    if not fc then return nil end
    local cap = safeGet(fc, "getCapacity") or 0
    if cap <= 0 then return nil end
    local FL = ZeD.Fluid
    local function word(k, fb) local t = getTextOrNull and getTextOrNull(k); return t or fb end
    local L = (FL and FL.L) or function(v) return string.format("%.2f L", v or 0) end
    local hidden = safeGet(fc, "isHiddenAmount")
    local liquids = {}
    if FL and FL.liquidsOf then
        local ok, v = pcall(FL.liquidsOf, fc)
        if ok and type(v) == "table" then liquids = v end
    end
    local tainted = false
    if FL and FL.taintedShown then
        local ok, v = pcall(FL.taintedShown, fc, liquids)
        tainted = ok and v == true
    end
    local panel = { title = ZeD.tr("UI_ZeD_Card_FactsLiquid"), hasDisclosure = false, groups = {} }
    local rows = {}
    if safeGet(fc, "isEmpty") then
        rows[#rows + 1] = { label = word("Fluid_Empty", "Empty"), value = "-", valueClass = "dim" }
    elseif #liquids == 0 then
        local pf = safeGet(fc, "getPrimaryFluid")
        local nm = pf and (safeGet(pf, "getTranslatedName") or safeGet(pf, "getFluidTypeString")) or word("Fluid_Mixture", "Mixture")
        rows[#rows + 1] = { label = tostring(nm), value = hidden and word("Fluid_Unknown", "Unknown") or L(safeGet(fc, "getAmount") or 0),
                            valueClass = tainted and "bad" or nil }
    else
        for _, l in ipairs(liquids) do
            rows[#rows + 1] = { label = tostring(l.name), value = hidden and "?" or L(l.amt),
                                valueClass = (tainted and (l.tainted or l.poison)) and "bad" or nil }
        end
    end
    panel.groups[#panel.groups + 1] = { rows = rows }
    local total = { label = ZeD.tr("UI_ZeD_Card_Amount"),
                    value = hidden and word("Fluid_Unknown", "Unknown") or (L(safeGet(fc, "getAmount") or 0) .. " / " .. L(cap)) }
    local g2 = { rows = { total }, key = "amount" }   -- (key: a mod's rows for the drink follow it, addSource)
    if tainted then g2.rows[#g2.rows + 1] = { label = word("Tooltip_tainted", "Tainted"), value = "", valueClass = "bad" } end
    panel.groups[#panel.groups + 1] = g2
    -- (a pot or a bottle swung is a weapon too: its combat facts follow)
    local combat = M.CombatFacts and M.CombatFacts(item, playerNum)   -- (its wear rows are this player's; c10-B8)
    if combat then for _, g in ipairs(combat.groups or {}) do panel.groups[#panel.groups + 1] = g end end
    return panel
end

-- ---------------------------------------------------------------------------
-- ReadingFacts - books / magazines / recipe sources
-- ---------------------------------------------------------------------------
function M.ReadingFacts(item, playerNum)
    if not item then return nil end
    if not (instanceof and instanceof(item, "Literature")) then return nil end

    local skill        = safeGet(item, "getSkillTrained")
    local lvlMin       = safeGet(item, "getLvlSkillTrained")
    local lvlMax       = safeGet(item, "getMaxLevelTrained")
    local pages        = safeGet(item, "getNumberOfPages")
    local recipes      = safeGet(item, "getLearnedRecipes")
    local recipeCount  = recipes and safeGet(recipes, "size")

    -- The pages read live on the character (the game's tooltip reads them there);
    -- a book with none, such as a magazine, has no progress to show.
    -- (the card's character, playerNum; with none, the game's player 1 as before)
    local player       = (playerNum and getSpecificPlayer and getSpecificPlayer(playerNum)) or (getPlayer and getPlayer())
    local fullType     = safeGet(item, "getFullType")
    local pagesRead    = nil
    if pages and pages > 0 then
        local RM = ZeD.ReadMarks
        pagesRead = player and fullType and (RM and RM.pagesRead and RM.pagesRead(player, item)
                or safeGet(player, "getAlreadyReadPages", fullType))
            or safeGet(item, "getAlreadyReadPages")
    end

    -- ReadMarks holds the game's own test (a skill book past your level counts as
    -- read). It asks compute, not state: state answers nil while read marks are off in setup.
    local alreadyRead  = false
    local marks = ZeD.ReadMarks
    if player and marks and marks.compute then
        local ok, status = pcall(marks.compute, player, item)
        alreadyRead = ok and status ~= nil and status.st == "r"
    end

    local readRatio = pagesRead and (pagesRead / pages) or nil

    local panel = {
        title         = ZeD.tr("UI_ZeD_Card_FactsReading"),
        hasDisclosure = false,
        groups        = {},
    }

    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = getText("IGUI_Skill"),       value = (skill and skill ~= "")
                 and ((ZeD.SkillsTab and ZeD.SkillsTab.perkName) and ZeD.SkillsTab.perkName(skill) or tostring(skill)) or "-",   -- (as the game names it, in the player's language)
             valueClass = (not skill or skill == "") and "dim" or nil},
            {label = ZeD.tr("UI_ZeD_Card_LevelRange"), value = (lvlMin and lvlMax and lvlMin >= 0) and string.format("%d - %d", lvlMin, lvlMax) or ZeD.tr("UI_ZeD_Card_Any"),
             valueClass = (not (lvlMin and lvlMax and lvlMin >= 0)) and "dim" or nil},
        },
    }

    panel.groups[#panel.groups + 1] = {
        rows = {
            {label = ZeD.tr("UI_ZeD_Card_Progress"), value = pagesRead and string.format("%d / %d", pagesRead, pages) or "-",
             valueClass = readRatio and (readRatio >= 1 and "good" or (readRatio > 0 and "warn" or "dim")) or nil,
             mirrorKey = "progress"},   -- (the card colors it while the character reads)
            {label = ZeD.tr("UI_ZeD_Card_Read"),     value = alreadyRead and getText("IGUI_Yes") or getText("IGUI_No"),
             valueClass = alreadyRead and "dim" or nil},
        },
    }

    if recipeCount and recipeCount > 0 then
        panel.groups[#panel.groups + 1] = {
            rows = {
                {label = getText("IGUI_LiteratureUI_Recipes"), value = tostring(recipeCount)},
            },
        }
    end

    return panel
end

-- ---------------------------------------------------------------------------
-- UsesFacts - a drainable with no other panel (a battery, thread, a lighter):
-- how much is left (D4, Nov 12 2026: the card's top block keeps Kind and
-- Weight only, so Remaining shows here). Last in the registry: food, clothing,
-- weapons and liquids that drain have their own panels.
-- ---------------------------------------------------------------------------
function M.UsesFacts(item)
    if not item then return nil end
    if not (instanceof and instanceof(item, "DrainableComboItem")) then return nil end
    -- (a drainable's getter on 42.23, as ItemMeter reads it; getUsedDelta is a garment's. Dec 22 2026, c10-B1)
    local used = safeGet(item, "getCurrentUsesFloat") or safeGet(item, "getUsedDelta")
    if not used then return nil end
    local r = math.max(0, math.min(1, used))
    return {
        title         = ZeD.tr("UI_ZeD_Card_Facts"),
        hasDisclosure = false,
        groups        = {
            { rows = {
                {label = getText("IGUI_invpanel_Remaining"), value = string.format("%d%%", math.floor(r * 100 + 0.5)),
                 valueClass = _condClass(r)},
            } },
        },
    }
end

-- ---------------------------------------------------------------------------
-- Registry + dispatch
-- ---------------------------------------------------------------------------
-- Priority order: most-specific first. ContainerFacts last so a bag-of-food
-- shows NutritionFacts on the food, not the bag's container stats.
M._registry = {
    {key = "liquid",    factory = M.LiquidFacts},   -- (first: a liquid container's liquid before a weapon's combat)
    {key = "reading",   factory = M.ReadingFacts},
    {key = "nutrition", factory = M.NutritionFacts},
    {key = "combat",    factory = M.CombatFacts},
    {key = "defense",   factory = M.DefenseFacts},
    {key = "container", factory = M.ContainerFacts},
    {key = "uses",      factory = M.UsesFacts},     -- (last: only a drainable no panel above takes)
}

--- Dispatch: find the first factory that produces a non-nil panel.
--- @param item PZ inventory item
--- @param playerNum whose card it is (handed on to each factory; a factory that takes only the item ignores it)
--- @return panel | nil
function M.factsFor(item, playerNum)
    if not item then return nil end
    local panel = nil
    for _, entry in ipairs(M._registry) do
        -- (guarded: an add-on's factory that throws took the card down on every frame; Dec 22 2026, c10-B7)
        local ok, p = pcall(entry.factory, item, playerNum)
        if not ok and ZeD.logOnce then ZeD.logOnce("item facts " .. tostring(entry.key), p) end
        panel = ok and p or nil
        if panel then
            panel._key = entry.key
            break
        end
    end
    -- (1.1: the rows other mods add, below; none registered, the panel is as it was)
    if #M._sources.list > 0 then panel = M.addSourceRows(panel, item, playerNum) end
    return panel
end

-- ---------------------------------------------------------------------------
-- Sources: rows another mod adds to an item's facts (1.1, Dec 10 2026: a
-- player's requested mods). Other mods add lines to the game's item tooltip,
-- and ZeD's card replaces that tooltip, so those lines only showed while Alt
-- was held. A ModSupport file hands the card the same facts here instead:
--   ZeD.ItemFactsPanel.addSource(id, fn)
--     fn(item, player, key, panel) -> rows, after
--       player  the card's character (IsoPlayer, or nil)
--       key     the item's own panel ("nutrition", "defense", "liquid"...), or nil when it has none
--       panel   the panel so far, with the rows of the sources before this one, to read (never to change), or nil
--       rows    a list of { label, value, valueClass?, isSub?, short? }, the same rows as the panel's own,
--               or { label, wrap = true }: a long text on as many lines as it needs (label and value already in words; valueClass nil, "good", "warn", "bad" or "dim"), or nil
--       after   the key of the panel's group to follow ("macros"...); nil or not found: at the end
-- Each source's rows are one group of the panel, drawn by the card like the
-- panel's own rows (a thin rule above, ZeD.Molecules.drawFactsRow). An item
-- with no panel of its own gets a plain "Facts" panel for them. Each source
-- runs in pcall: one that throws is logged once and left out, never the card.
-- The card asks again each time it builds its model (a few times a second
-- while it shows), so the rows follow the other mod's numbers. The same id
-- registered again replaces the earlier one in its place. last = true: asked after all the others, however late they
-- register (ItemTipRows.lua, which leaves out what they already said).
-- ---------------------------------------------------------------------------
M._sources = M._sources or { list = {}, byId = {} }

--- @param id string the source's name (one per mod: "NutritionReborn")
--- @param fn function(item, player, key) -> rows|nil, after|nil
--- @param last boolean|nil  asked after the sources without it
--- @return true when taken
function M.addSource(id, fn, last)
    if type(id) ~= "string" or id == "" or type(fn) ~= "function" then return false end
    local S = M._sources
    local old = S.byId[id]
    local def = { id = id, fn = fn, last = last and true or nil }
    S.byId[id] = def
    local at = nil
    if old then
        for i, d in ipairs(S.list) do
            if d == old then at = i; break end
        end
    end
    if at then
        S.list[at] = def
    else
        at = #S.list + 1
        if not last then
            while at > 1 and S.list[at - 1].last do at = at - 1 end
        end
        table.insert(S.list, at, def)
    end
    M.gen = (M.gen or 0) + 1   -- a card showing an item builds its model again (ItemCardOrganism.lua)
    return true
end

-- One row from a source, copied into the panel's own shape (only the fields the card draws; a label is needed).
local CLASSES = { good = true, warn = true, bad = true, dim = true }
local function sourceRow(r)
    if type(r) ~= "table" or r.label == nil then return nil end
    local vc = r.valueClass
    return {
        label = tostring(r.label),
        value = r.value ~= nil and tostring(r.value) or "",
        valueClass = (vc and CLASSES[vc]) and vc or nil,
        isSub = r.isSub and true or nil,
        short = r.short ~= nil and tostring(r.short) or nil,
        wrap = r.wrap and true or nil,
    }
end

--- The sources' rows into panel (made when the item has none); returns the panel, or nil when it had none and no
--- source gave a row.
function M.addSourceRows(panel, item, playerNum)
    local player = getSpecificPlayer and getSpecificPlayer(playerNum or 0) or nil
    local key = panel and panel._key or nil
    for _, src in ipairs(M._sources.list) do
        local ok, rows, after = pcall(src.fn, item, player, key, panel)
        if not ok then
            if ZeD.logOnce then ZeD.logOnce("facts source " .. src.id, rows) end
        elseif type(rows) == "table" then
            local clean = {}
            for _, r in ipairs(rows) do
                local c = sourceRow(r)
                if c then clean[#clean + 1] = c end
            end
            if #clean > 0 then
                if not panel then
                    panel = { title = ZeD.tr and ZeD.tr("UI_ZeD_Card_Facts") or "Facts", hasDisclosure = false,
                              groups = {}, _key = "sources" }
                end
                local group = { rows = clean, source = src.id }
                local at = #panel.groups + 1
                if after ~= nil then
                    local found = false
                    for i, g in ipairs(panel.groups) do
                        if g.key == after then at = i + 1; found = true end   -- (the last group of that key)
                    end
                    -- (it takes the key too, so a second source that asks for the same place comes after it)
                    if found then group.key = after end
                end
                table.insert(panel.groups, at, group)
            end
        end
    end
    return panel
end

--- Late-register or override a factory, so an add-on mod can card its own
--- item types. Inserts at the given priority index (1 = first), or appends
--- when priority is nil.
--- @param key      string key for the panel type
--- @param factory  function(item, playerNum) -> panel|nil (playerNum: whose card; may be ignored)
--- @param priority integer | nil
function M.register(key, factory, priority)
    if not key or not factory then return end
    M.gen = (M.gen or 0) + 1   -- a card showing an item builds its model again (ItemCardOrganism.lua)
    -- Drop any existing entry with the same key
    for i = #M._registry, 1, -1 do
        if M._registry[i].key == key then
            table.remove(M._registry, i)
        end
    end
    local entry = {key = key, factory = factory}
    if priority and priority >= 1 and priority <= #M._registry + 1 then
        table.insert(M._registry, priority, entry)
    else
        table.insert(M._registry, entry)
    end
end
