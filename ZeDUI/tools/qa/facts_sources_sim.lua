-- ZeDUI/tools/qa/facts_sources_sim.lua  (Dec 10 2026, Build; 1.1, a player's requested mods)
-- The item facts panel's hook for other mods' rows (ZeD.ItemFactsPanel.addSource) and the two files that use it:
--   HOOK      a source's rows are one group of the panel, after the group it names (or at the end); only the
--             fields the card draws are kept; a source that throws is logged once and skipped, the others still
--             run; an item with no panel gets a plain Facts panel; nothing registered: the panel as before; the
--             same id replaces itself in place; registering moves the panel's gen (the card rebuilds)
--   NR        ModSupport/NutritionReborn_Card.lua: nothing when the mod is off or its globals are missing; the mod's
--             figures under its title after the macros, its marks from memory, its "unknown" note, its tooltip
--             option off, a drink after the amount, the insulin vial
--   AMS       ModSupport/ArmorMakesSense.lua: nothing when the mod is off or its globals are missing; its Burden
--             and Breathing pips as "n / 4" after the garment's own rows
-- Run from the repo root:  lua51 ZeDUI/tools/qa/facts_sources_sim.lua
-- It prints FAIL lines and a last line "facts_sources_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]facts_sources_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

function require() end
instanceof = function(o, cls) return type(o) == "table" and o._is ~= nil and o._is[cls] == true end
getText = function(k, a) if a ~= nil then return "T." .. k .. "=" .. tostring(a) end return "T." .. k end
local LOGS = {}
ZeD = { T = {}, tr = function(k) return k end, logOnce = function(k, m) LOGS[#LOGS + 1] = k end }
local PLAYER = { name = "p0" }
getSpecificPlayer = function() return PLAYER end
local ACTIVE = {}
getActivatedMods = function()
    return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end }
end

-- items
local function food(t)
    t = t or {}
    local o = { _is = { Food = true } }
    o.getFullType = function() return t.ft or "Base.Apple" end
    o.getHungerChange = function() return -0.1 end
    o.getThirstChange = function() return 0 end
    o.getCalories = function() return 90 end
    o.getProteins = function() return 1 end
    o.getLipids = function() return 0 end
    o.getCarbohydrates = function() return 20 end
    o.getBoredomChange = function() return 0 end
    o.getUnhappyChange = function() return 0 end
    o.isCooked = function() return false end
    o.isPackaged = function() return t.packaged == true end
    return o
end
local function cloth()
    local o = { _is = { Clothing = true } }
    o.IsClothing = function() return true end
    o.getFullType = function() return "Base.Vest_BulletArmy" end
    o.getCondition = function() return 10 end
    o.getConditionMax = function() return 10 end
    o.getCanHaveHoles = function() return true end
    return o
end
local function drink()
    local fc = { getCapacity = function() return 1 end, getAmount = function() return 0.5 end, isEmpty = function() return false end,
                 isHiddenAmount = function() return false end, getPrimaryFluid = function() return nil end }
    local o = { _is = {} }
    o.getFullType = function() return "Base.WaterBottle" end
    o.getFluidContainer = function() return fc end
    return o
end
local function plain(ft)
    local o = { _is = {} }
    o.getFullType = function() return ft or "Base.Hammer" end
    return o
end

local function groupOf(panel, label)
    for gi, g in ipairs(panel and panel.groups or {}) do
        for _, r in ipairs(g.rows or {}) do if r.label == label then return gi, g, r end end
    end
end
local function groupIndex(panel, key)
    for gi, g in ipairs(panel and panel.groups or {}) do if g.key == key then return gi end end
end

assert(loadfile(CDIR .. "ItemFactsPanel.lua"))()
local FP = ZeD.ItemFactsPanel

-- HOOK: nothing registered, the panel as it was
local base = FP.factsFor(food(), 0)
local nBase = #base.groups
check("HOOK no sources: the food panel as before", base._key == "nutrition" and groupIndex(base, "macros") ~= nil, nBase)
check("HOOK no sources: an item with no panel has none", FP.factsFor(plain(), 0) == nil)

local gen0 = FP.gen or 0
check("HOOK a bad registration is refused", FP.addSource("", function() end) == false and FP.addSource("x", nil) == false)
check("HOOK addSource takes a source", FP.addSource("first", function(item, player, key)
    if key ~= "nutrition" then return nil end
    return { { label = "Iron", value = 3, valueClass = "good", junk = 1 }, { label = "Bad class", value = "1", valueClass = "purple" },
             { value = "no label" }, "not a row" }, "macros"
end) == true)
check("HOOK registering moves the gen", (FP.gen or 0) > gen0)
local p = FP.factsFor(food(), 0)
local gi, g, r = groupOf(p, "Iron")
check("HOOK the rows are added", r ~= nil and r.value == "3" and r.valueClass == "good" and r.junk == nil, r and r.value)
check("HOOK they follow the group they name", gi == groupIndex(p, "macros") + 1 and #p.groups == nBase + 1, gi)
check("HOOK a class the card does not know is dropped", select(3, groupOf(p, "Bad class")).valueClass == nil)
check("HOOK a row with no label is left out", g and #g.rows == 2, g and #g.rows)

-- a second source for the same place comes after the first; one that throws is skipped, logged once
FP.addSource("boom", function() error("broken source") end)
FP.addSource("second", function(item, player, key)
    if key ~= "nutrition" then return nil end
    return { { label = "Calcium", value = "+1" } }, "macros"
end)
p = FP.factsFor(food(), 0)
local giIron = groupOf(p, "Iron")
local giCa = groupOf(p, "Calcium")
check("HOOK a source that throws is skipped, the others still run", giIron ~= nil and giCa ~= nil)
check("HOOK two sources for one place keep their order", giCa == giIron + 1, tostring(giIron) .. " " .. tostring(giCa))
check("HOOK the throw is logged under the source's name", LOGS[#LOGS] == "facts source boom", LOGS[#LOGS])
check("HOOK the card still gets its own rows", groupOf(p, "UI_ZeD_Card_HungerReduction") ~= nil)

-- the same id again replaces itself in place
FP.addSource("first", function(item, player, key)
    if key ~= "nutrition" then return nil end
    return { { label = "Zinc", value = "1" } }, "macros"
end)
p = FP.factsFor(food(), 0)
check("HOOK the same id replaces the earlier one", groupOf(p, "Iron") == nil and groupOf(p, "Zinc") ~= nil)
local nFirst = 0
for _, d in ipairs(FP._sources.list) do if d.id == "first" then nFirst = nFirst + 1 end end
check("HOOK ... once, in its place", nFirst == 1 and FP._sources.list[1].id == "first")

-- an unknown place: at the end; an item with no panel: a plain Facts panel
FP.addSource("tail", function(item, player, key)
    if item:getFullType() == "Base.Hammer" then return { { label = "Heft", value = "Some" } }, "nowhere" end
    if key == "nutrition" then return { { label = "Tail", value = "1" } }, "nowhere" end
end)
p = FP.factsFor(food(), 0)
check("HOOK an unknown place: at the end", groupOf(p, "Tail") == #p.groups)
p = FP.factsFor(plain(), 0)
check("HOOK an item with no panel gets a Facts panel", p and p._key == "sources" and p.title == "UI_ZeD_Card_Facts" and groupOf(p, "Heft") ~= nil)
check("HOOK the source gets the card's player", (function()
    local seen
    FP.addSource("who", function(item, player) seen = player end)
    FP.factsFor(food(), 0)
    return seen == PLAYER
end)())
-- clear the test sources before the ModSupport files
FP._sources = { list = {}, byId = {} }

-- NR: the mod off, nothing registered
ACTIVE = { "SomethingElse" }
ZeD.ModSupport = nil
assert(loadfile(CDIR .. "ModSupport/NutritionReborn_Card.lua"))()
check("NR mod off: the file does nothing", #FP._sources.list == 0 and (ZeD.ModSupport == nil or ZeD.ModSupport.NutritionRebornCard == nil))
check("NR mod off: the food panel as before", #FP.factsFor(food(), 0).groups == nBase)

-- NR: the mod on (a workshop id with its backslash) but its globals missing
ACTIVE = { "\\NutritionReborn" }
NutritionReborn = nil
assert(loadfile(CDIR .. "ModSupport/NutritionReborn_Card.lua"))()
check("NR mod on: the source is registered", FP._sources.byId.NutritionReborn ~= nil)
local nLogs = #LOGS
check("NR globals missing: no rows, no error", #FP.factsFor(food(), 0).groups == nBase and #LOGS == nLogs)

-- NR with the mod's functions
local KNOWN, OPT, GAINS = "exact", true, { protein = 4.2, vitC = -1.4, iron = 0.2, fiber = 7 }
NutritionReborn = {
    T = function(k) return "NR." .. k end,
    opt = function(id) if id == "tooltip" then return OPT end end,
    tracked = function() return { { id = "protein" }, { id = "vitC" }, { id = "iron" }, { id = "fiber" } } end,
    estimateItem = function() return GAINS end,
    estimateFluid = function() return { carbs = 3 } end,
    knowledge = function(player, item) return KNOWN end,
    roughMark = function(v) if v >= 6 then return "+++" elseif v >= 2 then return "++" end return "+" end,
    sandbox = function(name, d) return d end,
    cookMethod = function() return "boiled" end,
    itemDensity = function() return {}, { "a", "b" } end,
    dishBalance = function() return 0 end,
    INSULIN_VIAL = 10,
}
NutritionReborn.tracked = function() return { { id = "protein" }, { id = "vitC" }, { id = "iron" }, { id = "fiber" }, { id = "carbs" } } end
p = FP.factsFor(food(), 0)
local gT = groupOf(p, "NR.UI_NR_Tooltip")
local _, _, rP = groupOf(p, "NR.UI_NR_n_protein")
local _, _, rC = groupOf(p, "NR.UI_NR_n_vitC")
check("NR exact: the mod's title after the macros", gT == groupIndex(p, "macros") + 1, gT)
check("NR exact: the mod's figure, a sub row", rP and rP.value == "+4" and rP.isSub == true, rP and rP.value)
check("NR exact: a loss in the bad color", rC and rC.value == "-1" and rC.valueClass == "bad", rC and rC.value)
check("NR exact: under half a point is left out, as the mod does", groupOf(p, "NR.UI_NR_n_iron") == nil)
local _, _, rCook = groupOf(p, "NR.UI_NR_Cook_boiled")
check("NR the cooking note (no colon in the words: all label)", rCook ~= nil and rCook.value == "")
NutritionReborn.T = function(k) if k == "UI_NR_Cook_boiled" then return "Boiled: most of it stays" end return "NR." .. k end
local _, _, rB = groupOf(FP.factsFor(food(), 0), "Boiled")
check("NR a note with a colon reads as label and value", rB ~= nil and rB.value == "most of it stays", rB and rB.value)

KNOWN = "rough"
p = FP.factsFor(food(), 0)
local _, gR = groupOf(p, "NR.UI_NR_Tooltip_rough")
local _, _, rF = groupOf(p, "NR.UI_NR_n_fiber")
check("NR rough: the mod's memory title and marks", gR ~= nil and rF and rF.value == "+++", rF and rF.value)
check("NR rough: largest first, a loss shows no mark", gR and gR.rows[2].label == "NR.UI_NR_n_fiber" and groupOf(p, "NR.UI_NR_n_vitC") == nil)

KNOWN = "none"
p = FP.factsFor(food(), 0)
local _, gN = groupOf(p, "NR.UI_NR_Tooltip_none")
check("NR none: the unknown title and the note, no figures", gN and #gN.rows == 2 and gN.rows[2].label == "NR.UI_NR_Tooltip_none_tip"
      and groupOf(p, "NR.UI_NR_n_protein") == nil)
check("NR none: no cooking note either", groupOf(p, "Boiled") == nil)

KNOWN, OPT = "exact", false
check("NR the mod's tooltip option off: no rows", #FP.factsFor(food(), 0).groups == nBase)
OPT = true
GAINS = { iron = 0.1 }
check("NR nothing worth a line: no rows", #FP.factsFor(food(), 0).groups == nBase)
GAINS = { protein = 4.2 }

local dp = FP.factsFor(drink(), 0)
local giD = groupOf(dp, "NR.UI_NR_Tooltip")
check("NR a drink: after the amount", dp and dp._key == "liquid" and giD == groupIndex(dp, "amount") + 1, giD)

local vial = plain("NutritionReborn.Insulin")
vial.getModData = function() return { nrU = 3 } end
vial.isFrozen = function() return true end
local vp = FP.factsFor(vial, 0)
check("NR the insulin vial: units left and frozen", vp and groupOf(vp, "T.UI_NR_Insulin_left=3") ~= nil
      and select(3, groupOf(vp, "NR.UI_NR_Insulin_frozen")).valueClass == "bad")
check("NR not food or drink: no rows", FP.factsFor(plain(), 0) == nil)
NutritionReborn.estimateItem = function() error("the mod changed") end
nLogs = #LOGS
p = FP.factsFor(food(), 0)
check("NR the mod throwing: the card keeps its own panel", p and #p.groups == nBase and #LOGS == nLogs + 1)
FP._sources = { list = {}, byId = {} }
NutritionReborn = nil

-- AMS
ACTIVE = { "NutritionReborn" }
ZeD.ModSupport = nil
assert(loadfile(CDIR .. "ModSupport/ArmorMakesSense.lua"))()
check("AMS mod off: the file does nothing", #FP._sources.list == 0)
local nCloth = #FP.factsFor(cloth(), 0).groups
ACTIVE = { "ArmorMakesSense" }
ArmorMakesSense = nil
assert(loadfile(CDIR .. "ModSupport/ArmorMakesSense.lua"))()
check("AMS mod on: the source is registered", FP._sources.byId.ArmorMakesSense ~= nil)
nLogs = #LOGS
check("AMS globals missing: no rows, no error", #FP.factsFor(cloth(), 0).groups == nCloth and #LOGS == nLogs)
local AROWS = { { label = "Burden", pips = 2 }, { label = "Breathing", pips = 4 } }
ArmorMakesSense = { Core = { UITooltip = { buildRows = function() return AROWS end } }, PresentationPolicy = { PIP_COUNT = 4 } }
local cp = FP.factsFor(cloth(), 0)
local giB, _, rBu = groupOf(cp, "Burden")
local _, _, rBr = groupOf(cp, "Breathing")
check("AMS the pips as words", rBu and rBu.value == "2 / 4" and rBu.valueClass == nil, rBu and rBu.value)
check("AMS four of four in the bad color", rBr and rBr.value == "4 / 4" and rBr.valueClass == "bad")
check("AMS after the garment's own rows", giB == groupIndex(cp, "garment") + 1 and cp._key == "defense", giB)
AROWS = {}
check("AMS no pips: no rows", #FP.factsFor(cloth(), 0).groups == nCloth)

print("facts_sources_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
