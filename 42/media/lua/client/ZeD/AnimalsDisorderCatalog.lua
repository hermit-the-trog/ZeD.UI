-- ZeD-UI/42/media/lua/client/ZeD/AnimalsDisorderCatalog.lua
-- ============================================================================
-- DISORDER CATALOG — client. Mostly a data table: engine disorder strings
-- mapped to human-readable labels. Three severity tiers control skill-gated
-- reveal:
--   "positive" — always shown when disorders are visible
--   "severe"   — revealed at Husbandry 7+
--   "minor"    — revealed at Husbandry 9+
-- ============================================================================

ZeD = ZeD or {}
ZeD.AnimalsDisorderCatalog = ZeD.AnimalsDisorderCatalog or {}

-- ---------------------------------------------------------------------------
-- CATALOG
-- Key = engine disorder string (lowercase, from animal:getGeneticDisorder())
-- ---------------------------------------------------------------------------

-- label / desc are TEXT KEYS (UI_ZeD_Animals_Dis_<Name>_Label / _Desc); the reader
-- translates them where they are shown (ZeD.AnimalsData.getVisibleDisorders).
-- Only the traits the game acts on (punch 352, the director's pick, Dec 23 2026): of the 28 names in its
-- AnimalGenomeDefinitions.lua, 42.23's animal classes read these 18. The other ten are names and no more (bully, weak,
-- bony, growSlow, slowWalking, brave, idiot, feeble, blind and strong), so an animal's page does not show them.
-- yield: a trait of eggs, milk or wool, by the field of the game's AnimalDefinitions that gives an animal some (kindYields).
local CATALOG = {
    -- Positive traits
    fertile       = { sev = "positive", label = "UI_ZeD_Animals_Dis_Fertile_Label",       desc = "UI_ZeD_Animals_Dis_Fertile_Desc" },

    -- Severe (revealed at Husbandry 7)
    sterile       = { sev = "severe",   label = "UI_ZeD_Animals_Dis_Sterile_Label",       desc = "UI_ZeD_Animals_Dis_Sterile_Desc" },
    noeggs        = { sev = "severe",   label = "UI_ZeD_Animals_Dis_NoEggs_Label",        desc = "UI_ZeD_Animals_Dis_NoEggs_Desc", yield = "eggsPerDay" },
    nomilk        = { sev = "severe",   label = "UI_ZeD_Animals_Dis_NoMilk_Label",        desc = "UI_ZeD_Animals_Dis_NoMilk_Desc", yield = "udder" },
    nowool        = { sev = "severe",   label = "UI_ZeD_Animals_Dis_NoWool_Label",        desc = "UI_ZeD_Animals_Dis_NoWool_Desc", yield = "maxWool" },
    dieatbirth    = { sev = "severe",   label = "UI_ZeD_Animals_Dis_WeakBirth_Label",     desc = "UI_ZeD_Animals_Dis_WeakBirth_Desc" },

    -- Minor (revealed at Husbandry 9)
    poorfertility = { sev = "minor",    label = "UI_ZeD_Animals_Dis_LowFertility_Label",  desc = "UI_ZeD_Animals_Dis_LowFertility_Desc" },
    poormilk      = { sev = "minor",    label = "UI_ZeD_Animals_Dis_LowMilk_Label",       desc = "UI_ZeD_Animals_Dis_LowMilk_Desc", yield = "udder" },
    poorwool      = { sev = "minor",    label = "UI_ZeD_Animals_Dis_LowWool_Label",       desc = "UI_ZeD_Animals_Dis_LowWool_Desc", yield = "maxWool" },
    smalleggs     = { sev = "minor",    label = "UI_ZeD_Animals_Dis_SmallEggs_Label",     desc = "UI_ZeD_Animals_Dis_SmallEggs_Desc", yield = "eggsPerDay" },
    dwarf         = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Dwarfism_Label",      desc = "UI_ZeD_Animals_Dis_Dwarfism_Desc" },
    poorlife      = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Fragile_Label",       desc = "UI_ZeD_Animals_Dis_Fragile_Desc" },
    skinny        = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Skinny_Label",        desc = "UI_ZeD_Animals_Dis_Skinny_Desc" },
    gluttonous    = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Gluttonous_Label",    desc = "UI_ZeD_Animals_Dis_Gluttonous_Desc" },
    highthirst    = { sev = "minor",    label = "IGUI_Animal_Thirsty",       desc = "UI_ZeD_Animals_Dis_Thirsty_Desc" },
    highstress    = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Anxious_Label",       desc = "UI_ZeD_Animals_Dis_Anxious_Desc" },
    fidget        = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Restless_Label",      desc = "UI_ZeD_Animals_Dis_Restless_Desc" },
    craven        = { sev = "minor",    label = "UI_ZeD_Animals_Dis_Craven_Label",        desc = "UI_ZeD_Animals_Dis_Craven_Desc" },
}

ZeD.AnimalsDisorderCatalog.CATALOG = CATALOG

--- The catalog entry for an engine disorder string, or nil for one we don't know.
function ZeD.AnimalsDisorderCatalog.lookup(key)
    if not key then return nil end
    return CATALOG[string.lower(tostring(key))]
end

--- True when this kind of animal gives eggs, milk or wool (yield, a field of the game's AnimalDefinitions). The game hands
-- its trait names out at random, whatever the animal is (AnimalGene.doMutation), so a cow can be given "no eggs". The whole
-- kind counts: a chick grows into a hen, and a bull passes "no milk" on to his calves. Kept per kind: the page asks every frame.
local YIELDS = {}
function ZeD.AnimalsDisorderCatalog.kindYields(animalType, yield)
    local all = AnimalDefinitions and AnimalDefinitions.animals
    local def = all and animalType and all[animalType]
    if not def then return true end      -- not an animal the game describes: nothing to go by
    local key = (def.group or animalType) .. ":" .. yield
    if YIELDS[key] == nil then
        local has = false
        for _, d in pairs(all) do
            local v = (d == def or (def.group and d.group == def.group)) and d[yield]
            if v == true or (type(v) == "number" and v > 0) then has = true; break end
        end
        YIELDS[key] = has
    end
    return YIELDS[key]
end

--- True when the animal carries the named disorder.
function ZeD.AnimalsDisorderCatalog.hasDisorder(animal, disorderKey)
    local disorders = animal and animal.getGeneticDisorder and animal:getGeneticDisorder()
    if not disorders then return false end
    local target = string.lower(tostring(disorderKey))
    for i = 0, disorders:size() - 1 do
        if string.lower(tostring(disorders:get(i))) == target then
            return true
        end
    end
    return false
end
