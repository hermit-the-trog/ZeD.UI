-- An animal's page names the traits its kind can have (QA's read, Dec 23 2026: "No eggs" on a cow, "No milk" on a hen).
-- The game hands its trait names out at random. AnimalsData and the catalog run as they are, over the game's own animals.
--   lua51 ZeDUI/tools/qa/animal_traits_sim.lua
local ROOT = (debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/"
local PZ = os.getenv("PZ_LUA") or "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- the game's animals, from its own files (a small copy of them where the game is not installed)
AnimalDefinitions = nil
function copyTable(t) if type(t) ~= "table" then return t end; local o = {}; for k, v in pairs(t) do o[k] = copyTable(v) end; return o end
local real = 0
for _, n in ipairs({ "Chicken", "Cow", "Deer", "Mouse", "Pig", "Rabbit", "Raccoon", "Rat", "Sheep", "Turkey" }) do
    local f = io.open(PZ .. "/shared/Definitions/animal/" .. n .. "Definitions.lua", "rb")
    if f then f:close(); dofile(PZ .. "/shared/Definitions/animal/" .. n .. "Definitions.lua"); real = real + 1 end
end
if real == 0 then
    print("the game's files are not here: a small copy of its animals")
    AnimalDefinitions = { animals = {
        chick = { group = "chicken" }, hen = { group = "chicken", eggsPerDay = 1 }, cockerel = { group = "chicken" },
        cowcalf = { group = "cow" }, cow = { group = "cow", udder = true }, bull = { group = "cow" },
        sow = { group = "pig", udder = true }, boar = { group = "pig" }, buck = { group = "deer" },
        lamb = { group = "sheep" }, ewe = { group = "sheep", udder = true, maxWool = 20 }, ram = { group = "sheep", maxWool = 20 },
    } }
end

package.path = ROOT .. "42/media/lua/client/?.lua;" .. ROOT .. "42/media/lua/shared/?.lua;" .. package.path
package.loaded["ZeD/Tr"] = true
ZeD = { tr = function(k) return k end }
getText = function(k) return k end
Perks = { Husbandry = "Husbandry" }
dofile(ROOT .. "42/media/lua/client/ZeD/AnimalsDisorderCatalog.lua")
package.loaded["ZeD/AnimalsDisorderCatalog"] = true
dofile(ROOT .. "42/media/lua/client/ZeD/AnimalsData.lua")
local AD = ZeD.AnimalsData
AD.canSee = function() return true end

local function beast(kind, traits)
    return { getAnimalType = function() return kind end,
        getGeneticDisorder = function() return { size = function() return #traits end, get = function(_, i) return traits[i + 1] end } end }
end
-- the letters of what the page shows, of these seven: egg traits E e, milk M m, wool W w, and D, a trait of any animal
local ALL = { "noEggs", "smallEggs", "noMilk", "poorMilk", "noWool", "poorWool", "dwarf" }
local LETTER = { noeggs = "E", smalleggs = "e", nomilk = "M", poormilk = "m", nowool = "W", poorwool = "w", dwarf = "D" }
local function shown(kind)
    local s = ""
    for _, v in ipairs(AD.getVisibleDisorders(beast(kind, ALL), {})) do s = s .. LETTER[v.key] end
    return s
end
for _, r in ipairs({
    { "hen", "EeD" }, { "cockerel", "EeD" }, { "chick", "EeD" },         -- (a rooster passes it on, a chick grows into it)
    { "cow", "MmD" }, { "bull", "MmD" }, { "cowcalf", "MmD" },
    { "sow", "MmD" }, { "boar", "MmD" },                                 -- (a sow's milk is for her piglets)
    { "ewe", "MmWwD" }, { "ram", "MmWwD" }, { "lamb", "MmWwD" },
    { "buck", "D" },
}) do
    local s = shown(r[1])
    check("a " .. r[1] .. " shows what its kind can have", s == r[2], s)
    check("a " .. r[1] .. " the second time (kept)", shown(r[1]) == s)
end
check("a mod's animal the definitions do not name shows them all", shown("dragon") == "EeMmWwD", shown("dragon"))
local keep = AnimalDefinitions
AnimalDefinitions = nil
check("no definitions at all: as before", shown("cow") == "EeMmWwD", shown("cow"))
AnimalDefinitions = keep
-- a mod's animal with no group stands for itself
AnimalDefinitions.animals.ostrich = { eggsPerDay = 2 }
AnimalDefinitions.animals.camel = { udder = true, maxWool = 0 }
check("a mod's bird of no group", shown("ostrich") == "EeD", shown("ostrich"))
check("a mod's milker of no group", shown("camel") == "MmD", shown("camel"))

print(string.format("animal_traits_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
