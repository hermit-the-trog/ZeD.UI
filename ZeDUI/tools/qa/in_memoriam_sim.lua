-- ZeDUI/tools/qa/in_memoriam_sim.lua  (Dec 1 2026, punch list 278): In Memoriam with no game running. ZeD_InMemoriam.lua runs
-- against stubs of the game: a fake character for the report builder (every getter the builder asks, some throwing), the game's
-- clock, map and perk lists, KillTracker, and Zomboid/Lua as the game's file calls see it (a reader's readLine drops the line
-- break and gives nil at the end, a writer opened without append empties the file). ZeD.tr reads the real English UI.json.
--   the report read at death (name, sex, profession, dates, the first day worked back from the hours, town, kills by kind,
--   skills, traits, counts), only a client's own player, the line format (every special character round-trips), save, load,
--   delete, the cap of 100 (the oldest goes), a damaged file, a file that will not open or write, the obituary (sentences only
--   for facts that exist, he or she, the wording fixed per name and different between names), the Life Facts rows, the plain text.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/in_memoriam_sim.lua
-- It prints FAIL lines and a last line "in_memoriam_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]in_memoriam_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

-- ---------------------------------------------------------------------------
-- Zomboid/Lua
-- ---------------------------------------------------------------------------
local DISK = {}
local FAIL_READ, FAIL_WRITE = false, false
local function lines(text)
    local out, pos = {}, 1
    while pos <= #text do
        local nl = string.find(text, "\n", pos, true)
        if not nl then out[#out + 1] = string.sub(text, pos); break end
        out[#out + 1] = string.sub(text, pos, nl - 1)
        pos = nl + 1
    end
    return out
end
function getFileReader(name, create)
    if FAIL_READ then error("refused") end
    local text = DISK[name]
    if text == nil then return nil end
    local ls, i = lines(text), 0
    return { readLine = function() i = i + 1; return ls[i] end, close = function() end }
end
function getFileWriter(name, create, append)
    if FAIL_WRITE then error("refused") end
    local buf = {}
    DISK[name] = ""
    return { write = function(_, s) buf[#buf + 1] = s end, close = function() DISK[name] = table.concat(buf) end }
end
local CLOCK = 1764600000
function getTimestamp() CLOCK = CLOCK + 1; return CLOCK end

-- ---------------------------------------------------------------------------
-- the words: the real English file, and the game's own keys the report borrows
-- ---------------------------------------------------------------------------
local EN = {}
do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb"))
    local text = f:read("*a")
    f:close()
    for line in string.gmatch(text, "[^\n]+") do
        local k, v = string.match(line, '^%s*"([%w_]+)":%s*"(.-)",?%s*$')
        if k then EN[k] = v end
    end
end
local GAME = {
    Sandbox_StartMonth_option7 = "July", Sandbox_StartMonth_option8 = "August", Sandbox_StartMonth_option2 = "February",
    Sandbox_StartMonth_option3 = "March", Sandbox_StartMonth_option12 = "December", Sandbox_StartMonth_option1 = "January",
    IGUI_perks_SmallBlade = "Short Blade", IGUI_perks_Blunt = "Long Blunt", IGUI_perks_Firearm = "Firearm",
    UI_Yes = "Yes", MapLabel_Muldraugh = "MULDRAUGH", MapLabel_WestPoint = "WEST POINT", IGUI_WarManager_You = "You",
}
function getText(k) return GAME[k] or EN[k] or k end
local USED = {}
ZeD = { logOnce = function() end }
function ZeD.tr(k, ...)
    USED[k] = true
    local s = GAME[k] or EN[k] or k
    local args = { ... }
    for i = 1, 4 do
        if args[i] ~= nil then s = string.gsub(s, "%%" .. i, (string.gsub(tostring(args[i]), "%%", "%%%%"))) end
    end
    return s
end
require = function() end

-- ---------------------------------------------------------------------------
-- the game around the character
-- ---------------------------------------------------------------------------
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
local GT = { y = 1993, m0 = 7, d0 = 1, h = 14, mi = 5 }
function getGameTime()
    return { getYear = function() return GT.y end, getMonth = function() return GT.m0 end, getDay = function() return GT.d0 end,
             getHour = function() return GT.h end, getMinutes = function() return GT.mi end }
end
local MAP = "Muldraugh, KY"
function getWorld() return { getMap = function() return MAP end } end
-- (the folders the ground comes from: a server's Map=Riverside, KY brings all of Knox County in with them)
LOTS = nil
function getLotDirectories() return { contains = function(_, d) return string.find(LOTS or MAP, d, 1, true) ~= nil end } end
local SERVER = false
function isServer() return SERVER end
Perks = { None = "None", Passiv = "Passiv", Combat = "Combat", Crafting = "Crafting" }
local function perk(name, parent) return { getName = function() return name end, getParent = function() return parent end, getType = function() return name end } end
PerkFactory = { PerkList = jlist({ perk("Passiv", Perks.None), perk("Fitness", Perks.Passiv), perk("Strength", Perks.Passiv),
    perk("Carpentry", Perks.Crafting), perk("Short Blade", Perks.Combat), perk("Cooking", Perks.Crafting), perk("Aiming", Perks.Combat) }) }
CharacterProfessionDefinition = { getCharacterProfessionDefinition = function(p) return { getUIName = function() return p.ui end } end }
CharacterTraitDefinition = { getCharacterTraitDefinition = function(id) return { getLabel = function() return id end } end }
ZeD.MapsSurveyData = { towns = { { key = "MapLabel_WestPoint", x = 11654, y = 6864, size = 2 }, { key = "MapLabel_Muldraugh", x = 10754, y = 9926, size = 2 } } }
local KILLS = { total = 412, data = { weapon = { SmallBlade = 188, Blunt = 121, Firearm = 64, Axe = 0 }, vehicle = 30, fire = 9, explosion = 0 } }
ZeD.KillTracker = { settle = function() end, total = function() return KILLS.total end, data = function() return KILLS.data end }

-- a character: o holds what each getter answers (nil: the getter throws, as a missing Java method would)
local function character(o)
    local p = {}
    local function g(v) return function() if v == nil then error("no such method") end; return v end end
    p.getDescriptor = function()
        return { getForename = g(o.fore), getSurname = g(o.sur), isFemale = g(o.fem or false),
                 getCharacterProfession = g(o.prof and { ui = o.prof, toString = function() return o.profId end, getName = function() return o.prof end }) }
    end
    p.getHoursSurvived = g(o.hrs)
    p.getX, p.getY = g(o.x), g(o.y)
    p.getPlayerNum = g(0)
    p.isLocalPlayer = g(o.isLocal == nil and true or o.isLocal)
    p.getPerkLevel = function(_, t) return (o.skills or {})[t] or 0 end
    p.getCharacterTraits = function() if not o.traits then error("x") end; return { getKnownTraits = function() return jlist(o.traits) end } end
    p.getKnownRecipes = function() if not o.recipes then error("x") end; return jlist(o.recipes) end
    p.getAlreadyReadBook = function() if not o.books then error("x") end; return jlist(o.books) end
    p.getReadLiterature = function() if not o.lit then error("x") end; return jlist(o.lit) end
    p.getNutrition = function() return { getWeight = g(o.weight) } end
    p.getSurvivorKills = g(o.survK or 0)
    p.getModData = g(o.md or {})
    p.getBodyDamage = function() return { IsInfected = g(o.inf or false) } end
    p.isKilledByFall = g(o.fall or false)
    -- (methods are called with ":", so each getter takes self first: wrap them)
    local out = {}
    for k, fn in pairs(p) do out[k] = function(self, ...) return fn(...) end end
    out.getPerkLevel = function(self, t) return (o.skills or {})[t] or 0 end
    return out
end

local function list(n) local t = {}; for i = 1, n do t[i] = "x" .. i end; return t end
local JON = { fore = "Jon", sur = "Zomboid", fem = false, prof = "Burger Flipper", profId = "base:burgerflipper", hrs = 24 * 24 + 5,
    x = 10760, y = 9930, skills = { Fitness = 5, Strength = 5, Carpentry = 6, ["Short Blade"] = 5, Cooking = 4, Aiming = 3 },
    traits = { "Impatient", "Fast Learner" }, recipes = list(38), books = list(4), lit = list(7), weight = 74.4,
    md = { ["Fav:Kitchen Knife"] = 120, ["Fav:Baseball Bat"] = 40, ZeD_Fishing = { fish = 5 } } }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/ZeD_InMemoriam.lua")
local IM = ZeD.InMemoriam

local function hasKey(t, k) for _, v in ipairs(t) do if v == k then return true end end return false end
local function deepEq(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not deepEq(v, b[k]) then return false end end
    for k, _ in pairs(b) do if a[k] == nil then return false end end
    return true
end
local function joined(paras) return table.concat(paras, "\n") end
local function noDot(s) return string.find(s, "\194\183", 1, true) == nil end

-- ---------------------------------------------------------------------------
section("dates")
local okRound = true
for n = IM.dayNumber(1992, 1, 1), IM.dayNumber(2001, 12, 31), 7 do
    local y, m, d = IM.fromDayNumber(n)
    if IM.dayNumber(y, m, d) ~= n then okRound = false end
end
check("day numbers round-trip over ten years", okRound)
check("1996 is a leap year", IM.dayNumber(1996, 3, 1) - IM.dayNumber(1996, 2, 28) == 2)
check("1993 is not", IM.dayNumber(1993, 3, 1) - IM.dayNumber(1993, 2, 28) == 1)
do
    local y, m, d = IM.startDate(1993, 8, 2, 14, 5, 24 * 24 + 5)
    check("24 days and 5 hours before Aug 2 14:05 is July 9", y == 1993 and m == 7 and d == 9, y .. "-" .. m .. "-" .. d)
    y, m, d = IM.startDate(1994, 1, 1, 1, 0, 2)
    check("back over a new year", y == 1993 and m == 12 and d == 31, y .. "-" .. m .. "-" .. d)
    y, m, d = IM.startDate(1996, 3, 1, 12, 0, 24)
    check("back over Feb 29", y == 1996 and m == 2 and d == 29, y .. "-" .. m .. "-" .. d)
end
check("date words", IM.dateText(1993, 8, 2) == "August 2, 1993", IM.dateText(1993, 8, 2))
check("no date without its parts", IM.dateText(1993, nil, 2) == nil)

-- ---------------------------------------------------------------------------
section("the report read at death")
local r = IM.build(character(JON))
check("name", r.name == "Jon Zomboid", r.name)
check("he", r.fem == 0)
check("profession", r.prof == "Burger Flipper" and r.profId == "base:burgerflipper")
check("last day", r.dy == 1993 and r.dm == 8 and r.dd == 2 and r.dh == 14 and r.dmin == 5)
check("first day worked back", r.sy == 1993 and r.sm == 7 and r.sd == 9, tostring(r.sm) .. "/" .. tostring(r.sd))
check("24 days", IM.days(r) == 24)
check("near Muldraugh", r.town == "MapLabel_Muldraugh" and IM.townName(r) == "Muldraugh", IM.townName(r))
check("coordinates", r.x == 10760 and r.y == 9930)
check("kills in all", r.kills == 412)
check("kinds highest first, none at 0", #r.kinds == 5 and r.kinds[1].k == "SmallBlade" and r.kinds[1].n == 188 and r.kinds[5].k == "fire", #r.kinds)
check("skills highest first", r.skills[1].n == "Carpentry" and r.skills[1].l == 6 and #r.skills == 6, r.skills[1].n)
local pas = 0
for _, s in ipairs(r.skills) do if s.pas then pas = pas + 1 end end
check("Fitness and Strength marked passive", pas == 2)
check("traits sorted", r.traits[1] == "Fast Learner" and r.traits[2] == "Impatient")
check("counts", r.recipes == 38 and r.books == 4 and r.lit == 7)
check("weight rounded", r.weight == 74)
check("favorite weapon the most used", r.fav == "Kitchen Knife", r.fav)
check("fish from ZeD's log", r.fish == 5)
check("no survivor kills, no infection, no fall: left out", r.survK == nil and r.inf == nil and r.fall == nil)
check("an id", type(r.id) == "string" and r.id ~= "")

do
    MAP = "Some Mod Map"
    local r2 = IM.build(character(JON))
    check("another map: no town", r2.town == nil and r2.x == 10760)
    MAP, LOTS = "Riverside, KY", "Riverside, KY;Muldraugh, KY"
    check("a server that names another town's map, on the game's own ground: the town", IM.build(character(JON)).town == "MapLabel_Muldraugh")
    MAP, LOTS = "Muldraugh, KY", nil
    local far = {}
    for k, v in pairs(JON) do far[k] = v end
    far.x, far.y = 5000, 14000
    check("far from every town: no town", IM.build(character(far)).town == nil)
end

do
    -- (kills the game counted and no row took go under Other, as in the Journal: 412 less the 397 of the rows)
    ZeD.KillTracker.unsorted = function(zk, total)
        local n = total - zk.fire - zk.vehicle - zk.explosion
        for _, c in pairs(zk.weapon) do n = n - c end
        return n
    end
    KILLS.data.weapon.Firearm = 49
    local r3, sum, other = IM.build(character(JON)), 0, nil
    for _, k in ipairs(r3.kinds) do sum = sum + k.n; if k.k == "Other" then other = k.n end end
    check("kills by kind add up to the total, the rest under Other", sum == 412 and other == 15, tostring(sum) .. " " .. tostring(other))
    KILLS.data.weapon.Firearm, ZeD.KillTracker.unsorted = 64, nil
end

do
    local bare = IM.build(character({}))
    check("nothing readable: a name still", bare.name == "You", bare.name)
    check("nothing readable: no made-up numbers", bare.kills == 412 and bare.hrs == nil and bare.recipes == nil and bare.prof == nil and bare.skills == nil and bare.traits == nil)
end

-- ---------------------------------------------------------------------------
section("the line format")
local nasty = "a|b;c,d\\e\nf=g\r"
check("esc round-trips", IM.unesc(IM.esc(nasty)) == "a|b;c,d\\ef=g" or IM.unesc(IM.esc(nasty)) == "a|b;c,d\\e\nf=g", IM.unesc(IM.esc(nasty)))
check("an escaped field holds none of the separators", not string.find(IM.esc(nasty), "[|;,\n]"))
local back = IM.decode(IM.encode(r))
check("a report round-trips", deepEq(back, r))
local odd = { id = "o|1", name = "Mary;Jane, \"Jo\"", traits = { "A,b", "c;d" }, skills = { { n = "Sk|ill", l = 3, pas = false } }, kinds = { { k = "fire", n = 2 } }, fav = "Bat=1" }
check("odd names round-trip", deepEq(IM.decode(IM.encode(odd)), odd))
check("a line with no id is no report", IM.decode("name=Jon|kills=3") == nil)
check("garbage is no report", IM.decode("%%%") == nil and IM.decode("") == nil)

-- ---------------------------------------------------------------------------
section("save, load, delete")
DISK = {}
IM.reset()
check("no reports at first", IM.count() == 0)
local kept = IM.record(character(JON))
check("record keeps it", kept and IM.count() == 1)
check("the file starts with its header", string.sub(DISK[IM.FILE] or "", 1, #IM.HEADER) == IM.HEADER)
IM.reset()
check("read back after a restart", IM.count() == 1 and deepEq(IM.list()[1], kept))
local s2 = {}
for k, v in pairs(JON) do s2[k] = v end
s2.fore, s2.sur, s2.fem = "Kate", "Baker", true
local kate = IM.record(character(s2))
check("newest first", IM.list()[1].id == kate.id and IM.indexOf(kept.id) == 2)
check("get", IM.get(kate.id) and IM.get(kate.id).name == "Kate Baker")
check("remove", IM.remove(kate.id) and IM.count() == 1)
IM.reset()
check("removed after a restart too", IM.count() == 1 and IM.get(kate.id) == nil)
check("removing what is not there", IM.remove("nope") == false)

SERVER = true
check("never on a server", IM.record(character(JON)) == nil and IM.count() == 1)
SERVER = false
local other = {}
for k, v in pairs(JON) do other[k] = v end
other.isLocal = false
check("never another player's", IM.record(character(other)) == nil and IM.count() == 1)

section("the cap")
DISK = {}
IM.reset()
local first, last
for i = 1, 105 do
    local rr = IM.build(character(JON))
    rr.name = "Survivor " .. i
    IM.add(rr)
    if i == 1 then first = rr.id end
    if i == 105 then last = rr.id end
end
check("at most 100", IM.count() == 100, IM.count())
check("the newest first", IM.list()[1].id == last)
check("the oldest gone", IM.get(first) == nil)
IM.reset()
check("100 after a restart", IM.count() == 100 and IM.list()[1].name == "Survivor 105" and IM.list()[100].name == "Survivor 6")

section("a damaged file")
DISK = { [IM.FILE] = IM.HEADER .. "\nthis is not a report\n" .. IM.encode(kept) .. "\n|||\nid=x\n" }
IM.reset()
check("the readable report kept, the rest dropped", IM.count() == 1 and IM.list()[1].id == kept.id, IM.count())
DISK = { [IM.FILE] = IM.encode(kept) .. "\n" }
IM.reset()
check("no header line: still read", IM.count() == 1)
FAIL_READ = true
IM.reset()
check("a reader that throws: an empty list, no error", pcall(IM.list) and IM.count() == 0)
FAIL_READ = false
FAIL_WRITE = true
IM.reset()
local okAdd, wrote = pcall(IM.add, IM.build(character(JON)))
check("a writer that throws: no error, false", okAdd and wrote == false)
check("the report still in the list this session", IM.count() == 2)
FAIL_WRITE = false

-- ---------------------------------------------------------------------------
section("the obituary")
local ob = IM.obituary(r)
check("three paragraphs", #ob == 3, #ob)
local text = joined(ob)
check("names him and his job", string.find(text, "Jon Zomboid", 1, true) and string.find(text, "Burger Flipper", 1, true))
check("the days", string.find(text, "24 days", 1, true) or string.find(text, "for 24 days", 1, true))
check("where and when", string.find(text, "Muldraugh on August 2, 1993", 1, true))
check("the kills and the kind", string.find(text, "412", 1, true) and string.find(text, "Short Blade accounted for 188", 1, true))
check("the best skill, not a passive one", string.find(text, "Carpentry", 1, true) and not string.find(text, "Fitness", 1, true))
check("books, recipes, fish", string.find(text, "11 books", 1, true) and string.find(text, "38 recipes", 1, true) and string.find(text, "5 fish", 1, true))
check("he", string.find(text, "He ", 1, true) and not string.find(text, "She ", 1, true))
check("no dots", noDot(text))
check("the same character reads the same", joined(IM.obituary(IM.decode(IM.encode(r)))) == text)
do
    local seen = {}
    local kinds = 0
    for _, nm in ipairs({ "Jon Zomboid", "Kate Baker", "Angel Cross", "Mary Smith", "Bob Jones", "Sam Lee", "Ann Wu", "Tom Hill" }) do
        local c = IM.decode(IM.encode(r))
        c.name = nm
        local words = string.gsub(joined(IM.obituary(c)), nm, "NAME")
        if not seen[words] then seen[words] = true; kinds = kinds + 1 end
    end
    check("different names, different wordings", kinds >= 3, kinds)
end
do
    local f = IM.decode(IM.encode(r))
    f.fem = 1
    local t = joined(IM.obituary(f))
    check("she", string.find(t, "She ", 1, true) and not string.find(t, "He ", 1, true) and string.find(t, "Her favorite", 1, true))
end
do
    local u = IM.decode(IM.encode(r))
    u.profId, u.prof = "base:unemployed", "Unemployed"
    check("unemployed: no work, not 'worked as Unemployed'", string.find(joined(IM.obituary(u)), "had no work", 1, true) and not string.find(joined(IM.obituary(u)), "as Unemployed", 1, true))
end
do
    local c = { id = "c", name = "Ed Short", fem = 0, hrs = 5, kills = 0 }
    local t = joined(IM.obituary(c))
    check("under a day", string.find(t, "did not live to see a second day", 1, true), t)
    check("no kills", string.find(t, "never killed a zombie", 1, true))
    check("no date, no town, no job: no such sentences", not string.find(t, "died", 1, true) and not string.find(t, "worked", 1, true))
    c.hrs, c.kills = 30, 1
    t = joined(IM.obituary(c))
    check("one day, one kill", string.find(t, "a single day", 1, true) and string.find(t, "one zombie", 1, true), t)
end
do
    local only = { id = "n", name = "Nobody Known" }
    check("nothing known: no paragraphs", #IM.obituary(only) == 0)
    local fr = IM.facts(only)
    local ks = {}
    for _, row in ipairs(fr) do ks[#ks + 1] = row.k end
    check("nothing known: the label's frame only", table.concat(ks, ",") == "title,serving,thick,mid,rule,thick,foot" or table.concat(ks, ",") == "title,serving,thick,thick,foot", table.concat(ks, ","))
    check("nothing known: plain text still", type(IM.plainText(only)) == "string" and string.find(IM.plainText(only), "Nobody Known", 1, true))
    check("no town: coordinates", (function()
        local c = { id = "p", name = "P", x = 10, y = 20 }
        for _, row in ipairs(IM.facts(c)) do if row.label == "Place of death" then return row.value == "10 x 20" end end
        return false
    end)())
end

-- ---------------------------------------------------------------------------
section("the Life Facts and the plain text")
local rows = IM.facts(r)
local labels = {}
for _, row in ipairs(rows) do if row.label then labels[row.label] = row.value or true end end
check("days survived", labels["Days survived"] == "24")
check("first and last day", labels["First day"] == "July 9, 1993" and labels["Last day"] == "August 2, 1993")
check("zombies killed and each kind", labels["Zombies killed"] == "412" and labels["Long Blunt"] == "121" and labels["Fire"] == "9", tostring(labels["Zombies killed"]) .. "/" .. tostring(labels["Long Blunt"]) .. "/" .. tostring(labels["Fire"]))
check("every skill", labels["Carpentry"] == "6" and labels["Aiming"] == "3" and labels["Fitness"] == "5")
check("traits", labels["Fast Learner"] == "" and labels["Impatient"] == "")
check("books in all and by kind", labels["Books read"] == "11" and labels["Skill books"] == "4" and labels["Other reading"] == "7")
check("weight", labels["Weight at death"] == "74 kg")
check("place", labels["Place of death"] == "Muldraugh")
check("no infection row when not infected", labels["Infected at death"] == nil)
local prev = nil
local doubled = false
for _, row in ipairs(rows) do
    if prev and (prev.k == "rule" or prev.k == "mid") and (row.k == "rule" or row.k == "mid" or row.k == "thick") then doubled = true end
    prev = row
end
check("no rule straight after another", not doubled)
check("the title first, the foot last", rows[1].k == "title" and rows[#rows].k == "foot")
local pt = IM.plainText(r)
check("plain text: the obituary and the label", string.find(pt, "In Memoriam", 1, true) and string.find(pt, ob[1], 1, true) and string.find(pt, "Life Facts", 1, true) and string.find(pt, "Carpentry: 6", 1, true))
check("plain text: the dates line", string.find(pt, "July 9, 1993 to August 2, 1993 | 24 days | Muldraugh", 1, true))
check("plain text: no dots", noDot(pt))
check("the list's line", IM.rowLine(r) == "Burger Flipper | 24 days | 412 killed", IM.rowLine(r))
check("one day reads 1 day", IM.daysText(1) == "1 day")

section("every key the report used is in the English file")
local missing = {}
for k, _ in pairs(USED) do
    if string.sub(k, 1, 7) == "UI_ZeD_" and not EN[k] then missing[#missing + 1] = k end
end
check("no missing keys", #missing == 0, table.concat(missing, ", "))

print("in_memoriam_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
