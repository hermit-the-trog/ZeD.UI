-- ZeDUI/tools/qa/animals_zone_count_sim.lua  (Nov 12 2026, Build, Q3): a hen just placed in a pen counts in that
-- pen's zone row, as Totals counts her. The game leaves a new animal's getDZone() empty for a while and a zone's
-- getAnimalsConnected() can miss her too; the poller then puts her in the streamed zone whose bounds hold her square.
-- Cuts the REAL counting steps from AnimalsAlertPoller.lua (discoverStart to refreshCache) and runs them on stubs.
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]animals_zone_count_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    print((ok and "ok   " or "FAIL ") .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    if not ok then failed = failed + 1 end
end
local function slurp(p) local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local function cut(src, a, b)
    local i = assert(src:find(a, 1, true), "start not found: " .. a)
    local j = assert(src:find(b, i, true), "end not found: " .. b)
    return src:sub(i, j - 1)
end
local function jlist(t)
    local l = { t = t }
    function l.size() return #t end
    function l.get(_, i) return t[i + 1] end
    function l.iterator()
        local k = 0
        return { hasNext = function() return k < #t end, next = function() k = k + 1; return t[k] end }
    end
    return l
end

local src = slurp("42/media/lua/client/ZeD/AnimalsAlertPoller.lua")
getTimestampMs = function() return 1 end
local PL
getSpecificPlayer = function() return PL end
local AP = assert(loadstring("local AD, AP = ...\nlocal CACHE_ = {}\nlocal function cacheOf() return CACHE_ end\n"
    .. "local function addAlerts() end\nlocal function alertsOf() return {} end\n"
    .. "local function newTotals() return { totalAnimals = 0 } end\n"
    .. "local function addTotals(t) t.totalAnimals = t.totalAnimals + 1 end\n"
    .. "local function computeZoneSummary(z, l) return { zone = z, name = z.getName and z:getName(), count = #l, animals = l } end\n"
    .. cut(src, "local function put(job, zone, obj)", "-- ============================================================================\n-- ALERT COMPUTATION")
    .. cut(src, "local function summaryStep(job, zone)", "-- ============================================================================\n-- EVENT HOOK")
    .. "\nreturn AP"))({ isWild = function() return false end }, {})
-- the animals in reach, each zone's animals and the zones, as one refresh finds them
local function discover(p)
    PL = p
    AP.refreshCache()
    local map = {}
    for _, z in ipairs(AP.getZoneList()) do map[z] = AP.getSummaryOf(z).animals end
    return AP.getAllAnimals(), map, AP.getZoneList()
end

local function animal(x, y, z, dz)
    return { getX = function() return x end, getY = function() return y end, getZ = function() return z or 0 end,
        getDZone = function() return dz end }
end
local function zone(name, x, y, w, h, z, conn)
    return { name = name, isStillStreamed = function() return true end,
        getAnimalsConnected = function() return jlist(conn or {}) end,
        getX = function() return x end, getY = function() return y end, getW = function() return w end,
        getH = function() return h end, getZ = function() return z or 0 end }
end

local CELL = {}
getCell = function() return { getAnimals = function() return jlist(CELL) end } end
local player = { getCurrentSquare = function()
    return { getX = function() return 100 end, getY = function() return 100 end, getZ = function() return 0 end }
end }

-- the hen: inside the coop's bounds, no zone of her own yet, not in the coop's connected list
local hen = animal(105.5, 103.2, 0, nil)
local cow = animal(130.5, 130.5, 0, nil)
local coop = zone("Coop", 102, 100, 6, 6, 0, {})
local field = zone("Field", 120, 120, 20, 20, 0, { cow })
local loft = zone("Loft", 102, 100, 6, 6, 1, {})
local stray = animal(160.5, 160.5, 0, nil)
CELL = { hen, cow, stray }
local ZONES = { loft, coop, field }
DesignationZoneAnimal = { getAllZones = function() return jlist(ZONES) end }

local animals, zoneMap, zoneList = discover(player)
check("TOTALS three animals in reach", #animals == 3, #animals)
check("ZONES every streamed zone listed", #zoneList == 3, #zoneList)
check("HEN counted in the coop (bounds hold her square)", #(zoneMap[coop] or {}) == 1 and zoneMap[coop][1] == hen,
    #(zoneMap[coop] or {}))
check("HEN not counted in the loft above (another floor)", #(zoneMap[loft] or {}) == 0, #(zoneMap[loft] or {}))
check("COW stays in the field (connected list)", #(zoneMap[field] or {}) == 1, #(zoneMap[field] or {}))
local placed = 0
for _, z in ipairs(zoneList) do placed = placed + #(zoneMap[z] or {}) end
check("STRAY outside every zone counts in no zone row", placed == 2, placed)

-- an animal whose own zone is known keeps it, ahead of the bounds
local other = zone("Other", 0, 0, 1, 1, 0, {})
local hen2 = animal(104.5, 101.5, 0, other)
CELL = { hen2 }
ZONES = { coop, other }   -- (the zone is still in the game's list: QA B7-5)
animals, zoneMap, zoneList = discover(player)
check("OWN ZONE wins over bounds", #(zoneMap[other] or {}) == 1 and #(zoneMap[coop] or {}) == 0)

-- a removed zone (still the animal's own, no longer in the game's list) is not drawn or counted (QA B7-5)
ZONES = { coop }
animals, zoneMap, zoneList = discover(player)
check("REMOVED own zone is not shown", zoneMap[other] == nil, tostring(zoneMap[other]))

-- a zone whose bounds cannot be read: no error, the animal just stays unzoned
local broken = { isStillStreamed = function() return true end, getAnimalsConnected = function() return jlist({}) end,
    getX = function() error("no bounds") end }
CELL = { animal(104.5, 101.5, 0, nil) }
ZONES = { broken }
local ok = pcall(discover, player)
check("BROKEN zone bounds: no error", ok)

-- Two zones that touch or overlap are one to the game: each one's getAnimalsConnected holds the animals of both, and its
-- zone window shows that count for each. ZeD gave them all to the first and the other read 0 (Dec 10 2026).
local herd = {}
for i = 1, 7 do herd[i] = animal(125 + i, 125, 0, nil) end
local ranch = zone("Ranch", 100, 100, 40, 40, 0, herd)
local pasture = zone("North Pasture", 120, 120, 20, 20, 0, herd)
for i = 1, 7 do herd[i].getDZone = function() return pasture end end
local far = zone("Ranch", 160, 160, 5, 5, 0, {})
CELL = herd
ZONES = { ranch, pasture, far }
animals, zoneMap, zoneList = discover(player)
check("TOUCHING zones: both count the herd", #zoneMap[ranch] == 7 and #zoneMap[pasture] == 7,
    #zoneMap[ranch] .. ", " .. #zoneMap[pasture])
check("TOUCHING zones: the totals count it once", #animals == 7, #animals)

-- The whole refresh: two zones of one name (the game calls every ranch on its map "Ranch")
for _, z in ipairs(ZONES) do z.getName = function() return z.name end end
PL = player
AP.refreshCache()
check("NAME shared: the second Ranch does not blank the first", AP.getZoneSummary("Ranch").count == 7, AP.getZoneSummary("Ranch").count)
local rows = cut(slurp("42/media/lua/client/ZeD/AnimalsTab.lua"), "    for _, zone in ipairs(zones) do\n", "    -- \226\148\128\226\148\128 TOTALS SECTION")
local shown = {}
local okRows, why = pcall(assert(loadstring("local zones, AP, WPN, drawZoneSummary, rows, win, panel, x, curY, w, pad, top = ...\n"
    .. "local measureZoneCardH, y, bot, focusId = function() return 10 end, 0, 1000, nil\n" .. rows)),
    AP.getZoneList(), function() return AP end, function() return 0 end,
    function(_, _, _, _, sum) shown[#shown + 1] = sum.name .. " " .. sum.count; return 10 end, {}, {}, {}, 0, 0, 100, 4, 0)
check("ROWS: each zone its own count", okRows and table.concat(shown, ", ") == "Ranch 7, North Pasture 7, Ranch 0",
    okRows and table.concat(shown, ", ") or why)
check("ZONE NAME of an animal in both: its own zone's", AP.getZoneNameOf(herd[1]) == "North Pasture", AP.getZoneNameOf(herd[1]))

-- Portraits (Dec 10 2026): every cow drew brown, because the breed's name was searched for a color and the game's breeds
-- name none; several of the game's animal types drew no animal at all. The resolver is cut from AnimalsData.lua.
do
    local AD = {
        getAnimalType = function(a) return a.t end, getBreedName = function(a) return a.b end,
        isFemale = function(a) return a.f == true end, isBaby = function(a) return a.k == true end,
    }
    assert(loadstring("local AD = ...\n" .. cut(slurp("42/media/lua/client/ZeD/AnimalsData.lua"), "local PORTRAITS = {",
        "-- ============================================================================\n-- ACTION ICONS")))(AD)
    local function art(t, b, f, k)
        return (tostring(AD.resolvePortrait({ t = t, b = b, f = f, k = k })):gsub("^media/ui/", ""):gsub("%.png$", ""))
    end
    -- (a mod's animal: its breed's own picture, where the game has it)
    getTexture = function(n) return n == "CDDogPaw_64" or n == "media/textures/Loose_64.png" or nil end
    local function ofMod(icon) return AD.resolvePortrait({ t = "cddogmale", b = "shepherd", getInventoryIconTextureName = function() return icon end }) end
    check("PORTRAIT a mod's dog: its own", ofMod("CDDogPaw_64") == "CDDogPaw_64", ofMod("CDDogPaw_64"))
    check("PORTRAIT a mod's dog: a loose picture, by its whole path", ofMod("Loose_64") == "media/textures/Loose_64.png", ofMod("Loose_64"))
    check("PORTRAIT a mod's animal with no picture: the plain one", ofMod("gone") == "media/ui/Zone_Animal_On.png" and ofMod(nil) == "media/ui/Zone_Animal_On.png", ofMod("gone"))
    for _, w in ipairs({
        { "cow", "angus", true, false, "Item_Head_CowFemale_Black" },
        { "cow", "holstein", true, false, "Item_Head_CowFemale_BlackWhite" },
        { "cow", "simmental", true, false, "Item_Head_CowFemale_Brown" },
        { "bull", "holstein", false, false, "Item_Head_CowMale_BlackWhite" },
        { "cowcalf", "angus", true, true, "Item_Head_CowCalf_Black" },
        { "hen", "leghorn", true, false, "Item_Chicken_HenWhite" },
        { "cockerel", "leghorn", false, false, "Item_Chicken_RoosterWhite" },
        { "cockerel", "rhodeisland", false, false, "Item_Chicken_RoosterBrown" },
        { "chick", "leghorn", true, true, "Item_Chicken_Chick" },
        { "sow", "largeblack", true, false, "Item_Head_PigFemale_Black" },
        { "sow", "landrace", true, false, "Item_Head_PigFemale_Pink" },
        { "ewe", "suffolk", true, false, "Item_Head_Sheep_Black" },
        { "ram", "friesian", false, false, "Item_Head_Sheep_White" },
        { "gobblers", "meleagris", false, false, "Item_Head_Turkey" },
        { "turkeypoult", "meleagris", true, true, "Item_Head_Turkey_Poult" },
        { "rabdoe", "swamp", true, false, "Item_Head_Rabbit_Grey" },
        { "rabkitten", "appalachian", true, true, "Item_Head_Rabbit_Brown_Kit" },
        { "raccoonsow", "grey", true, false, "Item_Head_Raccoon" },
        { "buck", "whitetailed", false, false, "Item_Head_DeerMale" },
        { "cow", "Mod Black and White", true, false, "Item_Head_CowFemale_BlackWhite" },   -- (a mod's breed: its words)
        { "dragon", "red", true, false, "Zone_Animal_On" },
    }) do
        local got = art(w[1], w[2], w[3], w[4])
        check("PORTRAIT " .. w[1] .. " " .. w[2], got == w[5], got)
    end
end

print(string.format("%d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
