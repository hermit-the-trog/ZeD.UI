-- ZeD-UI/42/media/lua/client/ZeD/AnimalsData.lua
-- ============================================================================
-- ANIMALS DATA — client; the Animals tab's read layer.
-- Live getters, skill gate, portrait resolver, action icons. Every UI element
-- in the Animals tab pulls through here — never calls engine getters directly.
-- The game's Java side can throw; reads here sit in pcall, so a missing method
-- or a dead animal comes back as nil/0, never a crash.
--
-- Hunger lives on the Stats object (0.0–1.0 scale), NOT on getData().
-- Thirst has a direct shortcut, animal:getThirst().
-- ============================================================================

require "ZeD/Tr"
require "ZeD/AnimalsDisorderCatalog"

ZeD = ZeD or {}
ZeD.AnimalsData = ZeD.AnimalsData or {}

local AD = ZeD.AnimalsData
local DC = ZeD.AnimalsDisorderCatalog

-- ============================================================================
-- CONSTANTS
-- ============================================================================

AD.PERK_NAME  = "Husbandry"            -- engine perk ID
AD.PERK_LABEL = "Animal Care"          -- user-facing display name

-- Acceptance thresholds (from vanilla ISAnimalContextMenu)
AD.ACCEPT_CALL    = 40
AD.ACCEPT_PETTING = 50

-- ============================================================================
-- SKILL GATE — maps info categories to minimum Husbandry level
-- ============================================================================

local VISIBILITY = {
    -- Always visible (Lv 0)
    species         = 0,
    breed           = 0,
    sex             = 0,
    stage           = 0,
    custom_name     = 0,
    zone_assign     = 0,
    health_text     = 0,    -- "Healthy" / "Sickly" (vanilla getHealthText)
    hunger_text     = 0,
    thirst_text     = 0,
    stress_text     = 0,    -- "Calm" / "Stressed" (vanilla getStressTxt)

    -- Numeric readouts (Lv 3)
    health_num      = 3,
    hunger_num      = 3,
    thirst_num      = 3,
    stress_num      = 3,
    pregnancy_yn    = 3,
    weight_rough    = 3,

    -- Production detail (Lv 5)
    pregnancy_bar   = 5,
    production_state = 5,   -- "milkable", "shearable", etc.
    acceptance_num  = 5,
    male_warning    = 5,

    -- Management detail (Lv 7)
    trough_levels   = 7,
    production_est  = 7,
    disorder_severe = 7,
    mating_calendar = 7,

    -- Expert detail (Lv 9)
    disorder_all    = 9,
    gene_hints      = 9,
    last_milked     = 9,

    -- Debug only
    genome_raw      = 99,
}

AD.VISIBILITY = VISIBILITY

function AD.canSee(player, category)
    if not player then return false end
    local gate = VISIBILITY[category] or 0
    local level = player:getPerkLevel(Perks.Husbandry)
    return level >= gate
end

function AD.getSkillLevel(player)
    if not player then return 0 end
    return player:getPerkLevel(Perks.Husbandry)
end

-- ============================================================================
-- SAFE STAT GETTERS — normalize to 0–100 for display
-- Engine returns 0.0–1.0 for hunger/thirst via Stats object.
-- Stress and health are already 0–100 from engine.
-- ============================================================================

function AD.getHunger(animal)
    if not animal then return 0 end
    -- Primary: Stats object (confirmed in ISAnimalContextMenu)
    local stats = animal.getStats and animal:getStats()
    if stats then
        local ok, val = pcall(function() return stats:get(CharacterStat.HUNGER) end)
        if ok and val then return val * 100 end
    end
    -- Fallback: direct getter (may not exist)
    if animal.getHunger then
        local ok, val = pcall(animal.getHunger, animal)
        if ok and val then return val * 100 end
    end
    return 0
end

function AD.getThirst(animal)
    if not animal then return 0 end
    -- Primary: direct shortcut (confirmed in ISGiveWaterToAnimal)
    if animal.getThirst then
        local ok, val = pcall(animal.getThirst, animal)
        if ok and val then return val * 100 end
    end
    -- Fallback: Stats object
    local stats = animal.getStats and animal:getStats()
    if stats then
        local ok, val = pcall(function() return stats:get(CharacterStat.THIRST) end)
        if ok and val then return val * 100 end
    end
    return 0
end

-- 0-100 like hunger and thirst (the engine keeps a character's health as 0-1)
function AD.getHealth(animal)
    if not animal then return 0 end
    local ok, val = pcall(animal.getHealth, animal)
    if ok and val then return val * 100 end
    return 0
end

function AD.getStress(animal)
    if not animal then return 0 end
    local ok, val = pcall(animal.getStress, animal)
    if ok and val then return val end
    return 0
end

function AD.getWeight(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getWeight then
        local ok, val = pcall(data.getWeight, data)
        if ok and val then return val end
    end
    return 0
end

-- ============================================================================
-- IDENTITY GETTERS
-- ============================================================================

function AD.getAnimalType(animal)
    if not animal then return "unknown" end
    local ok, val = pcall(animal.getAnimalType, animal)
    return (ok and val) or "unknown"
end

function AD.getDisplayName(animal)
    if not animal then return getText("IGUI_ItemCat_Unknown") end
    -- Custom name first
    local custom = animal.getCustomName and animal:getCustomName()
    if custom and custom ~= "" then return custom end
    -- Fallback: translated type name
    local atype = AD.getAnimalType(animal)
    return getText("IGUI_AnimalType_" .. atype) or atype
end

function AD.getBreedName(animal)
    if not animal then return "" end
    local data = animal.getData and animal:getData()
    if not data then return "" end
    local breed = data.getBreed and data:getBreed()
    if not breed then return "" end
    local ok, val = pcall(breed.getName, breed)
    return (ok and val) or ""
end

-- The breed as the player reads it, "Rhode Island Red" and not the game's own "rhodeisland" (getBreedName, which the
-- portraits go by). A breed the game has no words for, a mod's, keeps its name; "" for none. (punch 353, A17)
function AD.getBreedLabel(animal)
    local breed = AD.getBreedName(animal)
    if breed == "" then return "" end
    return getTextOrNull("IGUI_Breed_" .. breed) or breed
end

function AD.isFemale(animal)
    if not animal then return false end
    local ok, val = pcall(animal.isFemale, animal)
    return ok and val
end

function AD.isBaby(animal)
    if not animal then return false end
    local ok, val = pcall(animal.isBaby, animal)
    return ok and val
end

function AD.isWild(animal)
    if not animal then return true end
    local ok, val = pcall(animal.isWild, animal)
    return ok and val
end

--- The animal's zone name: the zone the poller counted it in (the game's getAnimalsConnected, as the zone rows
-- count), else its own getDZone(), which can stay empty for a while after the animal is placed. pn: whose count (nil:
-- the first player's).
function AD.getZoneName(animal, pn)
    if not animal then return nil end
    local AP = ZeD.AnimalsAlertPoller
    local kept = AP and AP.getZoneNameOf and AP.getZoneNameOf(animal, pn)
    if kept then return kept end
    local zone = animal.getDZone and animal:getDZone()
    if not zone then return nil end
    local ok, val = pcall(zone.getName, zone)
    return (ok and val) or nil
end

-- How far a (squared) when it is alive, on the floor pz, within r2 and in player pn's sight; nil when not
local function seenD2(a, px, py, pz, r2, pn)
    if a:getHealth() <= 0 or math.floor(a:getZ()) ~= pz then return nil end
    local dx, dy = a:getX() - px, a:getY() - py
    local d = dx * dx + dy * dy
    if d > r2 then return nil end
    local sq = a:getCurrentSquare()
    if not (sq and sq:isCouldSee(pn)) then return nil end
    return d
end

local function nearer(p, q) return p.d2 < q.d2 end

--- Every animal within reach tiles on the character's floor that he can see (in his line of sight), penned or
-- not, nearest first: { { animal, d2 } }. From the cell's own list of animals, so no squares are walked.
-- (1.2 extras item 11: what Nearby Animals shows; the Animals tab reads it once a second)
function AD.nearby(player, reach)
    local out = {}
    local cell = getCell and getCell()
    local ok0, list = pcall(function() return cell and cell:getAnimals() end)
    if not (player and ok0 and list) then return out end
    local px, py, pz = player:getX(), player:getY(), math.floor(player:getZ())
    local pn = player:getPlayerNum()
    local r2 = reach * reach
    -- (the cell's list is a LinkedList: get(i) walks from its start each time, so 200 animals were 20,000 steps. Walked
    -- once with its iterator, and with one function for all in place of a new one for each. Dec 22 2026)
    local it = list:iterator()
    while it and it:hasNext() do
        local a = it:next()
        local ok, d2 = pcall(seenD2, a, px, py, pz, r2, pn)
        if ok and d2 then out[#out + 1] = { animal = a, d2 = d2 } end
    end
    table.sort(out, nearer)
    return out
end

--- True while petting would do nothing more: it can be petted and the game's pet timer still runs
-- (IsoAnimal.petTimerDone; the game's right-click Pet shows it only to the debug cheat).
function AD.petted(animal)
    if not animal then return false end
    local ok, v = pcall(function() return animal:canBePet() and not animal:petTimerDone() end)
    return ok and v == true
end

function AD.getDaysSurvived(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getDaysSurvived then
        local ok, val = pcall(data.getDaysSurvived, data)
        if ok and val then return val end
    end
    return 0
end

-- ============================================================================
-- VANILLA TEXT GETTERS — skill-aware formatted strings from engine
-- These are the best source for low-skill display (vague descriptors).
-- ============================================================================

-- (nothing for a baby whose age the game gives as "Baby", from Husbandry 4 up: the rows and the page say Baby in the
-- sex's place already, "Lamb, Baby | Baby". "Juvenile" stays. QA's F4, Dec 24 2026)
function AD.getAgeText(animal, player)
    if not animal or not animal.getAgeText then return "" end
    local lvl = AD.getSkillLevel(player)
    local ok, val = pcall(animal.getAgeText, animal, false, lvl)
    if not (ok and val) or (val == getText("IGUI_Animal_Baby") and AD.isBaby(animal)) then return "" end
    return val
end

function AD.getHealthText(animal, player)
    if not animal or not animal.getHealthText then return "" end
    local lvl = AD.getSkillLevel(player)
    local ok, val = pcall(animal.getHealthText, animal, false, lvl)
    return (ok and val) or ""
end

function AD.getStressText(animal, player)
    if not animal or not animal.getStressTxt then return "" end
    local lvl = AD.getSkillLevel(player)
    local ok, val = pcall(animal.getStressTxt, animal, false, lvl)
    return (ok and val) or ""
end

-- ============================================================================
-- PRODUCTION GETTERS
-- ============================================================================

function AD.getMilkQuantity(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getMilkQuantity then
        local ok, val = pcall(data.getMilkQuantity, data)
        if ok and val then return val end
    end
    return 0
end

function AD.getMaxMilk(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getMaxMilk then
        local ok, val = pcall(data.getMaxMilk, data)
        if ok and val then return val end
    end
    return 0
end

function AD.isUdderUrgent(animal)
    return AD.getMilkQuantity(animal) > AD.getMaxMilk(animal)
end

-- (punch 353, A18) The game's "InHour" counts days, and one never milked counts from the calendar's first day: no
-- number then, so no row.
function AD.getLastMilkedHours(animal)
    if not animal then return nil end
    local data = animal.getData and animal:getData()
    if data and data.getLastTimeMilkedInHour then
        local ok, val = pcall(data.getLastTimeMilkedInHour, data)
        if ok and val and val >= 0 and val < 3650 then return val * 24 end
    end
    return nil
end

function AD.getWoolQuantity(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getWoolQuantity then
        local ok, val = pcall(data.getWoolQuantity, data)
        if ok and val then return val end
    end
    return 0
end

function AD.getMaxWool(animal)
    if not animal then return 0 end
    local data = animal.getData and animal:getData()
    if data and data.getMaxWool then
        local ok, val = pcall(data.getMaxWool, data)
        if ok and val then return val end
    end
    return 0
end

function AD.canBeMilked(animal)
    if not animal or not animal.canBeMilked then return false end
    local ok, val = pcall(animal.canBeMilked, animal)
    return ok and val
end

function AD.canBeSheared(animal)
    if not animal or not animal.canBeSheared then return false end
    local ok, val = pcall(animal.canBeSheared, animal)
    return ok and val
end

--- True when the game's animal menu would offer Milk now: more than 0.1 L in the animal and the breed
-- allows milking (ISAnimalContextMenu doMilkMenu). The alerts, the roster tags and All milkable use this one test.
function AD.hasMilk(animal)
    if not AD.canBeMilked(animal) then return false end
    return AD.getMilkQuantity(animal) > 0.1
end

--- True when the game's menu would offer Shear now: the breed shears and more than one unit of wool
-- (ISAnimalContextMenu doShearMenu).
function AD.hasWool(animal)
    if not AD.canBeSheared(animal) then return false end
    return AD.getWoolQuantity(animal) > 1
end

function AD.getEggsPerDay(animal)
    if not animal or not animal.getEggsPerDay then return 0 end
    local ok, val = pcall(animal.getEggsPerDay, animal)
    return (ok and val) or 0
end

function AD.isLaying(animal)
    if not animal then return false end
    local data = animal.getData and animal:getData()
    if not data or not data.isInLayingEggPeriod then return false end
    if not getGameTime then return false end
    local gt = getGameTime()
    if not gt or not gt.getCalender then return false end
    local cal = gt:getCalender()
    if not cal then return false end
    local ok, val = pcall(data.isInLayingEggPeriod, data, cal)
    return ok and val
end

-- ============================================================================
-- BREEDING GETTERS
-- ============================================================================

function AD.isPregnant(animal)
    if not animal then return false end
    local data = animal.getData and animal:getData()
    if not data or not data.isPregnant then return false end
    local ok, val = pcall(data.isPregnant, data)
    return ok and val
end

function AD.getPregnancyProgress(animal)
    if not animal then return 0, 0 end
    local data = animal.getData and animal:getData()
    if not data then return 0, 0 end
    local current, total = 0, 0
    if data.getPregnancyTime then
        local ok, val = pcall(data.getPregnancyTime, data)
        if ok and val then current = val end
    end
    if data.getPregnantPeriod then
        local ok, val = pcall(data.getPregnantPeriod, data)
        if ok and val then total = val end
    end
    return current, total
end

function AD.isInMatingSeason(animal)
    if not animal or not animal.isInMatingSeason then return false end
    local ok, val = pcall(animal.isInMatingSeason, animal)
    return ok and val
end

function AD.haveMatingSeason(animal)
    if not animal or not animal.haveMatingSeason then return false end
    local ok, val = pcall(animal.haveMatingSeason, animal)
    return ok and val
end

-- ============================================================================
-- RELATIONSHIP GETTERS
-- ============================================================================

function AD.getMother(animal)
    if not animal or not animal.getMother then return nil end
    local ok, val = pcall(animal.getMother, animal)
    return (ok and val) or nil
end

function AD.getBabies(animal)
    if not animal or not animal.getBabies then return nil end
    local ok, val = pcall(animal.getBabies, animal)
    return (ok and val) or nil
end

function AD.getPlayerAcceptance(animal, player)
    if not animal or not player then return 0 end
    if not animal.getPlayerAcceptance then return 0 end
    local ok, val = pcall(animal.getPlayerAcceptance, animal, player)
    return (ok and val) or 0
end

function AD.needsMother(animal)
    if not animal then return false end
    if not AD.isBaby(animal) then return false end
    if not animal.needMom then return false end
    local ok, needsMom = pcall(animal.needMom, animal)
    if not ok or not needsMom then return false end
    local mother = AD.getMother(animal)
    if not mother then return true end
    if mother.isExistInTheWorld then
        local ok2, exists = pcall(mother.isExistInTheWorld, mother)
        -- (in a hutch she is out of the world, not lost: her chicks go in with her. QA's hunt c01-B1, Dec 22 2026)
        if ok2 and not exists and not AD.isInHutch(mother) then return true end
    end
    return false
end

function AD.isInHutch(animal)
    if not animal or not animal.getHutch then return false end
    local ok, val = pcall(animal.getHutch, animal)
    return ok and val ~= nil
end

function AD.attacksOtherMales(animal)
    if not animal or not animal.attackOtherMales then return false end
    local ok, val = pcall(animal.attackOtherMales, animal)
    return ok and val
end

-- ============================================================================
-- DISORDER HELPERS — wraps DisorderCatalog with skill gating
-- ============================================================================

function AD.getVisibleDisorders(animal, player)
    if not animal then return {} end
    local disorders = animal.getGeneticDisorder and animal:getGeneticDisorder()
    if not disorders then return {} end

    local canSeeSevere = AD.canSee(player, "disorder_severe")
    local canSeeAll    = AD.canSee(player, "disorder_all")
    local result = {}

    for i = 0, disorders:size() - 1 do
        local key = string.lower(tostring(disorders:get(i)))
        local entry = DC.lookup(key)
        if entry and (not entry.yield or DC.kindYields(AD.getAnimalType(animal), entry.yield)) then
            local show = false
            if entry.sev == "positive" then
                show = canSeeSevere  -- show positive alongside severe
            elseif entry.sev == "severe" then
                show = canSeeSevere
            elseif entry.sev == "minor" then
                show = canSeeAll
            end
            if show then
                table.insert(result, {
                    key   = key,
                    sev   = entry.sev,
                    label = ZeD.tr(entry.label),   -- the catalog holds text keys
                    desc  = ZeD.tr(entry.desc),
                })
            end
        end
    end
    return result
end

-- ============================================================================
-- CONDITION TAGS — computed status flags for roster row display
-- ============================================================================

function AD.getConditionTags(animal, player)
    local tags = {}
    if AD.isUdderUrgent(animal) and AD.hasMilk(animal) then
        table.insert(tags, { id = "udder_urgent", label = ZeD.tr("UI_ZeD_Animals_TagUdderUrgent"), sev = "danger" })
    end
    if AD.hasMilk(animal) then
        table.insert(tags, { id = "milkable", label = ZeD.tr("UI_ZeD_Animals_TagMilkable"), sev = "good" })
    end
    if AD.hasWool(animal) then
        table.insert(tags, { id = "shearable", label = ZeD.tr("UI_ZeD_Animals_TagWoolReady"), sev = "good" })
    end
    if AD.isLaying(animal) then
        table.insert(tags, { id = "laying", label = ZeD.tr("UI_ZeD_Animals_TagLaying"), sev = "good" })
    end
    if AD.isPregnant(animal) then
        table.insert(tags, { id = "pregnant", label = getText("IGUI_Animal_Pregnant"), sev = "info" })
    end
    if AD.needsMother(animal) then
        table.insert(tags, { id = "orphan", label = ZeD.tr("UI_ZeD_Animals_AlertOrphan"), sev = "danger" })
    end
    if AD.isInHutch(animal) then
        table.insert(tags, { id = "hutch", label = getText("IGUI_DesignationZone_InHutch"), sev = "neutral" })
    end
    return tags
end

-- ============================================================================
-- PORTRAIT ICON RESOLVER
-- Maps (animalType, breed, sex, isBaby) → media/ui/ texture path.
-- Uses Head_ variants for compact roster portraits.
-- ============================================================================

local PORTRAITS = {
    -- Chickens — full body sprites available
    chicken_hen_brown     = "media/ui/Item_Chicken_HenBrown.png",
    chicken_hen_white     = "media/ui/Item_Chicken_HenWhite.png",
    chicken_rooster_brown = "media/ui/Item_Chicken_RoosterBrown.png",
    chicken_rooster_white = "media/ui/Item_Chicken_RoosterWhite.png",
    chicken_chick         = "media/ui/Item_Chicken_Chick.png",

    -- Cows — head variants by breed color + sex
    cow_female_brown       = "media/ui/Item_Head_CowFemale_Brown.png",
    cow_female_black       = "media/ui/Item_Head_CowFemale_Black.png",
    cow_female_blackwhite  = "media/ui/Item_Head_CowFemale_BlackWhite.png",
    cow_male_brown         = "media/ui/Item_Head_CowMale_Brown.png",
    cow_male_black         = "media/ui/Item_Head_CowMale_Black.png",
    cow_male_blackwhite    = "media/ui/Item_Head_CowMale_BlackWhite.png",
    cow_calf_brown         = "media/ui/Item_Head_CowCalf_Brown.png",
    cow_calf_black         = "media/ui/Item_Head_CowCalf_Black.png",
    cow_calf_blackwhite    = "media/ui/Item_Head_CowCalf_BlackWhite.png",

    -- Pigs — head variants
    pig_female_pink        = "media/ui/Item_Head_PigFemale_Pink.png",
    pig_female_black       = "media/ui/Item_Head_PigFemale_Black.png",
    pig_male_pink          = "media/ui/Item_Head_PigMale_Pink.png",
    pig_male_black         = "media/ui/Item_Head_PigMale_Black.png",
    pig_piglet_pink        = "media/ui/Item_Head_PigPiglet_Pink.png",
    pig_piglet_black       = "media/ui/Item_Head_PigPiglet_Black.png",

    -- Sheep — head variants
    sheep_white            = "media/ui/Item_Head_Sheep_White.png",
    sheep_black            = "media/ui/Item_Head_Sheep_Black.png",
    sheep_lamb_white       = "media/ui/Item_Head_SheepLamb_White.png",
    sheep_lamb_black       = "media/ui/Item_Head_SheepLamb_Black.png",

    -- Turkey
    turkey_tom             = "media/ui/Item_Head_Turkey.png",
    turkey_hen             = "media/ui/Item_Head_Turkey.png",    -- same icon, no hen variant
    turkey_poult           = "media/ui/Item_Head_Turkey_Poult.png",

    -- Rabbit — head variants
    rabbit_brown           = "media/ui/Item_Head_Rabbit_Brown.png",
    rabbit_grey            = "media/ui/Item_Head_Rabbit_Grey.png",
    rabbit_kit_brown       = "media/ui/Item_Head_Rabbit_Brown_Kit.png",
    rabbit_kit_grey        = "media/ui/Item_Head_Rabbit_Grey_Kit.png",

    -- Raccoon
    raccoon                = "media/ui/Item_Head_Raccoon.png",

    -- Deer — head variants
    deer_male              = "media/ui/Item_Head_DeerMale.png",
    deer_female            = "media/ui/Item_Head_DeerFemale.png",
    deer_fawn              = "media/ui/Item_Head_DeerFawn.png",

    -- Fallback
    _default               = "media/ui/Zone_Animal_On.png",
}

AD.PORTRAITS = PORTRAITS

-- The game's breeds do not say their color (angus, leghorn): the color of each one's own head item or body
-- (AnimalPartsDefinitions.lua, Definitions/animal). A breed from a mod goes by the color words in its name.
local BREED_COLOR = {
    angus = "black", holstein = "blackwhite", simmental = "brown",
    leghorn = "white", rhodeisland = "brown",
    landrace = "pink", largeblack = "black",
    suffolk = "black", rambouillet = "white", friesian = "white",
    appalachian = "brown", swamp = "grey", cottontail = "grey",
}
-- the game's young, by type
local YOUNG = { chick = true, cowcalf = true, calf = true, piglet = true, lamb = true, turkeypoult = true,
                rabkitten = true, fawn = true }

local function breedColor(breed)
    if BREED_COLOR[breed] then return BREED_COLOR[breed] end
    local black, white = breed:find("black", 1, true), breed:find("white", 1, true)
    if black and white then return "blackwhite" end
    if black then return "black" end
    if white then return "white" end
    if breed:find("grey", 1, true) or breed:find("gray", 1, true) then return "grey" end
    return nil
end

--- Resolve portrait texture path for a given animal.
-- Tries breed-specific → species+sex → species fallback → default.
function AD.resolvePortrait(animal)
    if not animal then return PORTRAITS._default end

    local atype  = string.lower(AD.getAnimalType(animal))
    local breed  = string.lower(AD.getBreedName(animal)):gsub("%s+", "")
    local female = AD.isFemale(animal)
    local baby   = AD.isBaby(animal) or YOUNG[atype] == true
    local color  = breedColor(breed)

    -- Chicken special handling (full body sprites, sex-specific)
    if atype == "chicken" or atype == "rooster" or atype == "hen" or atype == "cockerel" or atype == "chick" then
        if baby then return PORTRAITS.chicken_chick or PORTRAITS._default end
        if female then
            if color == "white" then return PORTRAITS.chicken_hen_white end
            return PORTRAITS.chicken_hen_brown
        else
            if color == "white" then return PORTRAITS.chicken_rooster_white end
            return PORTRAITS.chicken_rooster_brown
        end
    end

    -- Cow
    if atype == "cow" or atype == "bull" or atype == "calf" or atype == "cowcalf" then
        color = color or "brown"
        if baby then return PORTRAITS["cow_calf_" .. color] or PORTRAITS.cow_calf_brown end
        if female then return PORTRAITS["cow_female_" .. color] or PORTRAITS.cow_female_brown end
        return PORTRAITS["cow_male_" .. color] or PORTRAITS.cow_male_brown
    end

    -- Pig
    if atype == "pig" or atype == "sow" or atype == "boar" or atype == "piglet" then
        color = color or "pink"
        if baby then return PORTRAITS["pig_piglet_" .. color] or PORTRAITS.pig_piglet_pink end
        if female then return PORTRAITS["pig_female_" .. color] or PORTRAITS.pig_female_pink end
        return PORTRAITS["pig_male_" .. color] or PORTRAITS.pig_male_pink
    end

    -- Sheep
    if atype == "sheep" or atype == "ewe" or atype == "ram" or atype == "lamb" then
        color = color or "white"
        if baby then return PORTRAITS["sheep_lamb_" .. color] or PORTRAITS.sheep_lamb_white end
        return PORTRAITS["sheep_" .. color] or PORTRAITS.sheep_white
    end

    -- Turkey
    if atype == "turkey" or atype == "turkeyhen" or atype == "gobblers" or atype == "turkeypoult" then
        if baby then return PORTRAITS.turkey_poult end
        return PORTRAITS.turkey_tom
    end

    -- Rabbit
    if atype == "rabbit" or atype == "rabdoe" or atype == "rabbuck" or atype == "rabkitten" then
        color = color or "brown"
        if baby then return PORTRAITS["rabbit_kit_" .. color] or PORTRAITS.rabbit_kit_brown end
        return PORTRAITS["rabbit_" .. color] or PORTRAITS.rabbit_brown
    end

    -- Raccoon
    if atype == "raccoon" or atype == "raccoonsow" or atype == "raccoonboar" or atype == "raccoonkit" then
        return PORTRAITS.raccoon
    end

    -- Deer
    if atype == "deer" or atype == "stag" or atype == "doe" or atype == "buck" or atype == "fawn" then
        if baby then return PORTRAITS.deer_fawn end
        if female then return PORTRAITS.deer_female end
        return PORTRAITS.deer_male
    end

    -- a mod's animal (a dog, a cat): the picture its breed has for it in the inventory, as the game's animal menu shows
    local ok, own = pcall(function() return animal:getInventoryIconTextureName() end)
    if ok and own and own ~= "" then
        if getTexture(own) then return own end
        own = "media/textures/" .. own .. ".png"   -- (a mod's loose picture: the game finds it by its whole path only)
        if getTexture(own) then return own end
    end
    return PORTRAITS._default
end

-- ============================================================================
-- ACTION ICONS — constant paths for detail card action strip
-- ============================================================================

AD.ACTION_ICONS = {
    grab  = "media/ui/AnimalActions_Grab.png",
    kill  = "media/ui/AnimalActions_Kill.png",
    milk  = "media/ui/AnimalActions_Milk.png",
    pet   = "media/ui/AnimalActions_Pet.png",
    rope  = "media/ui/AnimalActions_Rope.png",
    shear = "media/ui/AnimalActions_Shear.png",
    stats = "media/ui/AnimalActions_Stats.png",
}

-- ============================================================================
-- INFRASTRUCTURE ICONS
-- ============================================================================

AD.BUILD_ICONS = {
    hook   = "media/ui/Build_ButcherHook.png",
    trough = "media/ui/Build_TroughMetal.png",
    coop   = "media/ui/Build_Coop.png",
}

-- ============================================================================
-- ZONE ICON
-- ============================================================================

AD.ZONE_ICON_ON  = "media/ui/Zone_Animal_On.png"
AD.ZONE_ICON_OFF = "media/ui/Zone_Animal_Off.png"
