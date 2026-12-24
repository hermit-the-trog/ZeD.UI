-- ZeDUI/tools/qa/limberup_nutrition_sim.lua  (Dec 10 2026, 1.1): Limber Up and Nutrition Reborn support, with no game
-- running. Runs the Health tab's exercise list and label (cut from HealthTab.lua) and the real ModSupport/LimberUp.lua
-- and ModSupport/NutritionReborn.lua against stand-ins for the mods written from their sources (Limber Up 1.6.1,
-- Nutrition Reborn 1.8.0; read, not run).
--   * the exercise list: ZeD's seven first, in their order, then every other exercise the game knows, by name; the
--     names from the exercise's own name (a translation key read as one), the id when it has none; filled in place,
--     and again without doubling
--   * Limber Up: the mod off does nothing; on, its moodle goes to ZeD (addExtra) reading LimberUp.currentTier: the
--     step as the level, good; a stretch with no step yet at level 1, neutral; none at all with neither; the mod's
--     own element hidden while ZeD shows it and back after; a failure gives the moodle back to the mod
--   * Nutrition Reborn: the same hand-off; an illness, the gut, an energy tile, well fed, in the mod's order, at the
--     mod's steps; the mod's element hidden and back
--   * the wiring: the English words, plain ASCII files
-- Run from the repo root:  lua51 ZeDUI/tools/qa/limberup_nutrition_sim.lua

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local ROOT = "42/media/lua/client/"

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
print = function() end

-- ---------------------------------------------------------------------------
-- THE GAME AND ZeD AROUND THE PIECES
-- ---------------------------------------------------------------------------
local MODS = {}
function getActivatedMods()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
function require() end
local TEXTS = { IGUI_Squats = "Squats", IGUI_PushUps = "Push-ups", IGUI_SitUps = "Sit-ups", IGUI_Burpees = "Burpees",
    IGUI_BarbellCurl = "Barbell Curl", IGUI_DumbbellPress = "Dumbbell Press", IGUI_BicepsCurl = "Biceps Curl",
    IGUI_Mod_Plank = "Plank", IGUI_LimberUp_Moodle = "Limber" }
function getText(k, a) local t = TEXTS[k] or k; if a then t = t .. "(" .. tostring(a) .. ")" end return t end
function getTexture(p) return { path = p } end
local STARTS = {}
Events = { OnGameStart = { Add = function(f) STARTS[#STARTS + 1] = f end }, OnTick = { Add = function() end } }

ZeD = { tr = function(k, a, b, c)
    local s = k
    for _, v in ipairs({ a, b, c }) do s = s .. "|" .. tostring(v) end
    return s
end }
-- (the plain time as Tr.lua writes it, punch 359)
for _, n in ipairs({ "hm", "ms" }) do assert(loadstring(slurp("42/media/lua/shared/ZeD/Tr.lua"):match("function ZeD%." .. n .. "%(.-\nend\n")))() end
ZeD.HealthTab = {}

-- ZeD's moodles, as far as the hand-off leans on them
local EXTRAS, SHOWN = {}, true
ZeD.Moodles = {
    addExtra = function(spec) EXTRAS[spec.id] = spec end,
    extrasShown = function(pn) return SHOWN and (pn or 0) == 0 end,
}

-- an element of the mods' own
local function element()
    return { vis = true, isVisible = function(self) return self.vis end, setVisible = function(self, v) self.vis = v end }
end

-- ---------------------------------------------------------------------------
-- 1. the exercise list (cut from HealthTab.lua)
-- ---------------------------------------------------------------------------
local SRC = slurp(ROOT .. "ZeD/HealthTab.lua")
local a = assert(SRC:find("local EXERCISES = {", 1, true), "EXERCISES")
local b = assert(SRC:find("-- Session length", a, true), "Session length")
local piece = SRC:sub(a, b - 1) .. "\nreturn EXERCISES\n"

FitnessExercises = { exercisesType = {
    squats = { type = "squats", name = "Squats" }, pushups = { type = "pushups" }, situp = { type = "situp" },
    burpees = { type = "burpees" }, barbellcurl = { type = "barbellcurl", item = "Base.BarBell" },
    dumbbellpress = { type = "dumbbellpress" }, bicepscurl = { type = "bicepscurl" },
} }
local EX = assert(loadstring(piece))()
ok(#EX == 7 and EX[1] == "squats" and EX[7] == "bicepscurl", "1: the game alone: ZeD's seven")
ok(#STARTS == 1, "1: read again at each game start")

-- Limber Up's four (LimberUp_Exercise.lua: the name already translated), and one with a key for a name, one with none
local T = FitnessExercises.exercisesType
T.stretching = { type = "stretching", name = "Toe Touch Stretch", stiffness = "" }
T.overhandstretch = { type = "overhandstretch", name = "Overhead Stretch", stiffness = "" }
T.donkeykicks = { type = "donkeykicks", name = "Donkey Kicks", stiffness = "" }
T.backstretch = { type = "backstretch", name = "Back Stretch", stiffness = "" }
T.plank = { type = "plank", name = "IGUI_Mod_Plank" }
T.zzz = { type = "zzz" }
STARTS[1]()
ok(#EX == 13, "1: the others join (13)")
local want = { "squats", "pushups", "situp", "burpees", "barbellcurl", "dumbbellpress", "bicepscurl",
    "backstretch", "donkeykicks", "overhandstretch", "plank", "stretching", "zzz" }
local same = true
for i, id in ipairs(want) do if EX[i] ~= id then same = false end end
ok(same, "1: ZeD's seven first, then the others by name")
ok(ZeD.HealthTab.exerciseLabel("stretching") == "Toe Touch Stretch", "1: a mod's exercise by its own name")
ok(ZeD.HealthTab.exerciseLabel("plank") == "Plank", "1: a name that is a key is translated")
ok(ZeD.HealthTab.exerciseLabel("zzz") == "zzz", "1: no name: the id")
ok(ZeD.HealthTab.exerciseLabel("pushups") == "Push-ups", "1: ZeD's own keep the game's word")
ZeD.HealthTab.refreshExercises()
ok(#EX == 13, "1: read again: no doubles")
T.plank = nil
ZeD.HealthTab.refreshExercises()
ok(#EX == 12 and EX[11] == "stretching", "1: one gone from the game: gone from the list")
FitnessExercises = nil
ZeD.HealthTab.refreshExercises()
ok(#EX == 7, "1: no game list: ZeD's seven")
ok(SRC:find("nk.n ~= #EXERCISES or", 1, true) ~= nil and SRC:find("n = #EXERCISES, pick = natPick }", 1, true) ~= nil, "1: the pop-up's width measured again when the list grows")

-- ---------------------------------------------------------------------------
-- 2. Limber Up's moodle
-- ---------------------------------------------------------------------------
local function load(rel) assert(loadfile(ROOT .. rel))() end
MODS = { "SomeOtherMod" }
load("ZeD/ModSupport/LimberUp.lua")
ok(ZeD.ModSupport == nil or ZeD.ModSupport.LimberUp == nil, "2: the mod off: nothing set up")
ok(EXTRAS.LimberUp == nil, "2: the mod off: no moodle source")

-- the mod (Core.lua: currentTier, tierSecondsLeft, TIERS, TIER_NAMES, tierPercent; Strain.lua: isStretching;
-- Moodle.lua: LimberUp.Moodle, LimberUp.moodleInstance)
local TIER, BUSY = 0, false
LimberUp = { TIERS = 4, TIER_NAMES = { "Warming up", "Warmed up", "Limber", "LIMBER - NO STRAIN" } }
function LimberUp.currentTier() return TIER end
function LimberUp.tierSecondsLeft() return 150 end
function LimberUp.tierPercent(t) return ({ 25, 50, 75, 100 })[t] end
function LimberUp.isStretching() return BUSY end
function LimberUp.totalStiffness() return 0.5 end
function LimberUp.isOurExercise(t) return t == "stretching" end
local OWN_DREW = 0
LimberUp.Moodle = { render = function() OWN_DREW = OWN_DREW + 1 end }

MODS = { "\\LimberUp" }
load("ZeD/ModSupport/LimberUp.lua")
local LS = ZeD.ModSupport.LimberUp
ok(LS ~= nil and EXTRAS.LimberUp ~= nil, "2: the mod on (a workshop id with its backslash): its moodle goes to ZeD")
local P = { getPlayerNum = function() return 0 end }
local list = EXTRAS.LimberUp.list
local out = {}
list(P, 0, 48, out)
ok(#out == 0, "2: no step, no stretch: no moodle")
TIER = 2
out = {}
list(P, 0, 48, out)
local m = out[1]
ok(#out == 1 and m.level == 2 and m.gbn == 1, "2: the step read from currentTier is the level, a good moodle")
ok(m.key == "LimberUp:Limber" and m.name == "Limber", "2: its key and the mod's own word for it")
ok(m.tex and m.tex.path == "media/ui/LimberUp/Mood_Limber_48.png", "2: the mod's picture at the slot's size")
ok(m.desc:find("UI_ZeD_LimberUp_Step|Warmed up|50|0:03", 1, true) ~= nil, "2: the note: the step, its cut, the time left")
ok(m.desc:find("UI_ZeD_LimberUp_Easing", 1, true) ~= nil, "2: the note: strain easing")
TIER = 4
out = {}
list(P, 0, 64, out)
ok(out[1].level == 4 and out[1].desc:find("UI_ZeD_LimberUp_Top|0:03", 1, true) ~= nil, "2: the top step")
ok(out[1].tex.path == "media/ui/LimberUp/Mood_Limber_64.png", "2: 64 px")
TIER, BUSY = 0, true
out = {}
list(P, 0, 50, out)
ok(#out == 1 and out[1].level == 1 and out[1].gbn == 0, "2: stretching with no step: level 1, neutral")
ok(out[1].tex.path == "media/ui/LimberUp/Mood_Limber_64.png", "2: between sizes: the next one up")
out = {}
list(P, 1, 48, out)
ok(#out == 0, "2: only for the first player, as the mod")

-- its own element
local el = element()
LimberUp.moodleInstance = el
LS.tick()
ok(el.vis == false, "2: the mod's own hidden while ZeD shows it")
LimberUp.Moodle.render({})
ok(OWN_DREW == 0, "2: the mod's own draws nothing while ZeD shows it")
SHOWN = false
LS.tick()
ok(el.vis == true, "2: ZeD not showing extras: the mod's own back")
LimberUp.Moodle.render({})
ok(OWN_DREW == 1, "2: and drawing")
LS.tick()
el.vis = false
LS.tick()
ok(el.vis == false, "2: one ZeD did not hide is left alone")
SHOWN = true
el.vis = true
-- a failure: the mod's own comes back
LS.tick()
function LimberUp.currentTier() error("boom") end
out = {}
list(P, 0, 48, out)
ok(#out == 0 and LS.broken == true, "2: reading the mod fails: nothing half-made, marked broken")
LS.tick()
ok(el.vis == true and LS.inZeD() == false, "2: broken: the mod's own back")
LimberUp = nil
LS.broken = false
out = {}
list(P, 0, 48, out)
ok(#out == 0, "2: the mod's table missing: nothing, no error")

-- ---------------------------------------------------------------------------
-- 3. Nutrition Reborn's moodles
-- ---------------------------------------------------------------------------
MODS = { "NutritionReborn" }
local function tint(level, good)
    local k = ({ 0.4, 0.7, 1 })[level] or 1
    local c = good and { 0.2, 0.9, 0.2 } or { 0.9, 0.1, 0.1 }
    return { 0.5 + (c[1] - 0.5) * k, 0.5 + (c[2] - 0.5) * k, 0.5 + (c[3] - 0.5) * k }
end
local NR_DREW = 0
NR_Moodles = { render = function() NR_DREW = NR_DREW + 1 end }
NutritionReborn = {
    T = function(k) return k end,
    getState = function() return {} end,
    isKnown = function(_, id) return id == "scurvy" end,
    knowsCure = function() return false end,
    Diseases = { { id = "anemia", stages = {} }, { id = "scurvy", stages = { {}, { gums = true } } } },
    Hangover = {}, Withdrawal = {}, Sequela = {},
    ui = { tint = tint,
        diseaseName = function(_, id) return "d:" .. id end,
        effectLine = function() return "effects" end,
        energyTiles = function() return { { icon = "n_fat", c = tint(1, true), head = "Keto", body = "keto tip" } } end,
        healKey = function() return "slow" end, healWhy = function() return "why" end, sequelaLine = function() return "seq" end },
    last = { stages = { anemia = 0, scurvy = 2 }, gut = { full = 1 }, wellFed = true, peak = true },
}
NutritionReborn.moodles = element()
P.isDead = function() return false end
load("ZeD/ModSupport/NutritionReborn.lua")
local NS = ZeD.ModSupport.NutritionReborn
ok(NS ~= nil and EXTRAS.NutritionReborn ~= nil, "3: the mod on: its moodles go to ZeD")
out = {}
EXTRAS.NutritionReborn.list(P, 0, 48, out)
ok(#out == 4, "3: four lit: scurvy, a full gut, keto, well fed")
ok(out[1].key == "NR:d_scurvy" and out[1].level == 3 and out[1].gbn == 2, "3: an illness at stage 2: level 3, bad")
ok(out[1].name == "d:scurvy - UI_NR_stage_2" and out[1].desc == "effects\nUI_NR_CureUnknown", "3: its words, the rest a line each")
ok(out[1].tex.path == "media/ui/NutritionReborn/scurvy.png", "3: the mod's picture")
ok(out[2].key == "NR:gut_full" and out[2].level == 3, "3: the gut at 1: the mod's step 2, level 3")
ok(out[3].key == "NR:energy_n_fat" and out[3].level == 2 and out[3].gbn == 1, "3: an energy tile: its colour read back (step 1, good)")
ok(out[4].key == "NR:wellfed" and out[4].level == 4 and out[4].gbn == 1 and out[4].desc == "", "3: well fed at its peak")
NS.tick()
ok(NutritionReborn.moodles.vis == false, "3: the mod's own hidden while ZeD shows them")
NR_Moodles.render({})
ok(NR_DREW == 0, "3: the mod's own draws nothing while ZeD shows them")
SHOWN = false
NS.tick()
NR_Moodles.render({})
ok(NutritionReborn.moodles.vis == true and NR_DREW == 1, "3: ZeD not showing extras: the mod's own back")
SHOWN = true
NutritionReborn.last = nil
out = {}
EXTRAS.NutritionReborn.list(P, 0, 48, out)
ok(#out == 0 and not NS.broken, "3: no reading yet: none, no error")
NutritionReborn.last = { stages = { scurvy = 1 }, gut = 5 }   -- (a shape the mod might change to)
out = { { key = "game" } }
EXTRAS.NutritionReborn.list(P, 0, 48, out)
ok(#out == 1 and NS.broken == true, "3: reading fails: nothing half-made, marked broken")
NS.tick()
ok(NutritionReborn.moodles.vis == true, "3: broken: the mod's own shown")

-- ---------------------------------------------------------------------------
-- 4. the wiring
-- ---------------------------------------------------------------------------
local UI = slurp("42/media/lua/shared/Translate/EN/UI.json")
for _, k in ipairs({ "Easing", "Name", "Progress", "Step", "Stretching", "Top" }) do
    ok(UI:find('"UI_ZeD_LimberUp_' .. k .. '":', 1, true) ~= nil, "4: the words are in the English strings: " .. k)
end
for _, f in ipairs({ "ZeD/ModSupport/LimberUp.lua", "ZeD/ModSupport/NutritionReborn.lua" }) do
    ok(not slurp(ROOT .. f):find("[\128-\255]"), "4: plain ASCII (Kahlua): " .. f)
end
ok(not piece:find("[\128-\255]"), "4: plain ASCII (Kahlua): the exercise list in HealthTab.lua")

io.write("limberup_nutrition_sim: " .. (pass + fail) .. " checks, " .. fail .. " failed\n")
if fail > 0 then os.exit(1) end
