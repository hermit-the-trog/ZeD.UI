-- ZeDUI/tools/qa/nearby_animals_sim.lua  (Dec 11 2026, 1.2 extras item 11): the Animals tab's Nearby (what Nearby
-- Animals shows), with no game running.
--   SCAN    AnimalsData.nearby: every animal within ten tiles on the character's floor that he can see, penned or
--           not, nearest first; a dead one, one on another floor, one out of sight or out of reach is left out
--   PET     AnimalsData.petted: true only while the game's pet timer runs on an animal that can be petted
--   CACHE   the tab's list (AnimalsTab nearList, cut from the real file) is read once a second
--   OPEN    a row opens the animal's page (AT.openNear, cut); one outside the ranch keeps to ten tiles: the real
--           WorldRoutes.animalLeft steps back past them, a ranch animal is shown from anywhere
--   WIRED   the overview draws Nearby with no zone too, its rows take a click and the controller's A
-- Run from the repo root:  lua51 ZeDUI/tools/qa/nearby_animals_sim.lua
-- It prints FAIL lines and a last line "nearby_animals_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]nearby_animals_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function readFile(p)
    local f = assert(io.open(p, "rb"))
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r", ""))
end
local function cut(src, from)
    local a = string.find(src, from, 1, true)
    assert(a, "not found: " .. from)
    local _, b = string.find(src, "\nend\n", a, true)
    return string.sub(src, a, b)
end
local function jlist(t)
    return { size = function() return #t end, iterator = function()
        local k = 0
        return { hasNext = function() return k < #t end, next = function() k = k + 1; return t[k] end }
    end }
end

-- ---------------------------------------------------------------------------
-- THE GAME, FAKED
-- ---------------------------------------------------------------------------
local NOW = 100000
function getTimestampMs() return NOW end
local CELL, scans = {}, 0
function getCell() return { getAnimals = function() scans = scans + 1; return jlist(CELL) end } end

local P = { x = 100.5, y = 100.5, z = 0 }
function P:getX() return self.x end
function P:getY() return self.y end
function P:getZ() return self.z end
function P:getPlayerNum() return 0 end
function getSpecificPlayer(n) if n == 0 then return P end end

-- o: x, y, z, health, seen, pet ("no" can't be petted, "timer" petted lately), zone
local function animal(name, o)
    local a = { name = name, o = o }
    function a:getX() return o.x end
    function a:getY() return o.y end
    function a:getZ() return o.z or 0 end
    function a:getHealth() return o.health or 1 end
    function a:getCurrentSquare() return { isCouldSee = function(_, pn) return pn == 0 and o.seen ~= false end } end
    function a:canBePet() return o.pet ~= "no" end
    function a:petTimerDone() return o.pet ~= "timer" end
    function a:isExistInTheWorld() return true end
    function a:getHutch() return nil end
    function a:getVehicle() return nil end
    function a:isHeld() return false end
    function a:getDZone() return o.zone end
    return a
end

-- ---------------------------------------------------------------------------
-- SCAN and PET: the real AnimalsData.lua
-- ---------------------------------------------------------------------------
local realRequire = require
require = function() end
ZeD = {}
dofile(Z .. "AnimalsData.lua")
require = realRequire
local AD = ZeD.AnimalsData

section("SCAN")
local cow    = animal("cow", { x = 104.5, y = 100.5, zone = { getName = function() return "Pasture" end } })       -- 4 tiles, penned
local hen    = animal("hen", { x = 101.5, y = 101.5, pet = "timer" })          -- 1.4 tiles, petted lately
local deer   = animal("deer", { x = 108.5, y = 106.5, pet = "no" })            -- 10 tiles, wild
local far    = animal("far", { x = 111.5, y = 100.5 })                         -- 11 tiles
local above  = animal("above", { x = 101.5, y = 100.5, z = 1 })                -- the floor above
local hidden = animal("hidden", { x = 102.5, y = 100.5, seen = false })        -- behind a wall
local dead   = animal("dead", { x = 100.5, y = 102.5, health = 0 })
CELL = { cow, far, hen, above, hidden, deer, dead }
local list = AD.nearby(P, 10)
local names = {}
for _, e in ipairs(list) do names[#names + 1] = e.animal.name end
check("SCAN within ten tiles he can see, penned or not, nearest first", table.concat(names, ",") == "hen,cow,deer",
    table.concat(names, ","))
P.z = 1.4
list = AD.nearby(P, 10)
check("SCAN on the floor above: only the one up there", #list == 1 and list[1].animal == above, #list)
P.z = 0
check("SCAN no player: nothing", #AD.nearby(nil, 10) == 0)
local bad = animal("bad", { x = 100.5, y = 100.5 })
bad.getCurrentSquare = function() error("java") end
CELL = { bad, hen }
check("SCAN an animal whose reading throws is left out, the rest stay", #AD.nearby(P, 10) == 1)

section("PET")
check("PET petted lately: true", AD.petted(hen) == true)
check("PET timer done: false", AD.petted(cow) == false)
check("PET can't be petted: false", AD.petted(deer) == false)
check("PET nil: false", AD.petted(nil) == false)

-- ---------------------------------------------------------------------------
-- CACHE and OPEN: cut from the real AnimalsTab.lua
-- ---------------------------------------------------------------------------
local SRC = readFile(Z .. "AnimalsTab.lua")
local shown = {}
local AT = { showAnimal = function(win, a) shown[#shown + 1] = a; win._shown = a end }
ZeD.AnimalsAlertPoller = { getZoneNameOf = function() return nil end }
local chunk = "local AT, AD0 = ...\nlocal function AD() return AD0 end\nlocal function WPN(win) return (win and win.playerNum) or 0 end\n"
    .. string.match(SRC, "\n(local NEAR_REACH *= *%d+)") .. "\n"
    .. string.match(SRC, "\n(local NEAR_EVERY_MS *= *%d+)") .. "\n"
    .. cut(SRC, "local function nearList(win)") .. "\n"
    .. cut(SRC, "function AT.openNear(win, animal)") .. "\nreturn nearList"
local nearList = assert(loadstring(chunk))(AT, AD)

section("CACHE")
CELL = { cow, hen }
local win = {}
scans = 0
local a1 = nearList(win)
NOW = NOW + 400
local a2 = nearList(win)
check("CACHE the cell is read once inside a second", scans == 1 and a1 == a2, scans)
NOW = NOW + 700
nearList(win)
check("CACHE and again after it", scans == 2, scans)
CELL = { hen }
NOW = NOW + 1100
local l3 = nearList(win)
check("CACHE the Petted mark is read with the list", l3[1] and l3[1].petted == true)

section("OPEN")
-- the real reach check (WorldRoutes)
local WSRC = readFile(Z .. "WorldRoutes.lua")
local wchunk = "local WR = {}\nWR.ANIMAL_REACH = 5\nWR.ANIMAL_REACH_IN = 4\n"
    .. cut(WSRC, "local function dist2d(chr, o)") .. "\n"
    .. cut(WSRC, "function WR.animalInReach(chr, animal, reach)") .. "\n"
    .. cut(WSRC, "function WR.animalLeft(win, animal)") .. "\nreturn WR"
local WR = assert(loadstring(wchunk))()

win = {}
AT.openNear(win, deer)
check("OPEN the deer's page shown", win._shown == deer)
check("OPEN a wild animal keeps a ten-tile reach", win._zedAnimalReach and win._zedAnimalReach.reach == 10 and win._zedAnimalReach.chr == P)
check("OPEN at ten tiles it stays", WR.animalLeft(win, deer) == false)
deer.o.x = 112.5
check("OPEN past ten tiles it steps back", WR.animalLeft(win, deer) == true and win._zedAnimalReach == nil)
win = { _zedAnimalReach = { animal = hen } }
AT.openNear(win, cow)
check("OPEN a ranch animal: no reach (shown from anywhere, as the ranch is)", win._shown == cow and win._zedAnimalReach == nil)
check("OPEN the game's own reach is unchanged with none given", WR.animalInReach(P, animal("x", { x = 106.5, y = 100.5 })) == false)

-- ---------------------------------------------------------------------------
-- WIRED: the overview, the clicks and the controller
-- ---------------------------------------------------------------------------
section("WIRED")
local ov = cut(SRC, "local function renderRanchOverview(panel, win, x, y, w, h)")
check("WIRED the overview reads the list", ov:find("local near = nearList(win)", 1, true) ~= nil)
check("WIRED no zones but animals near: no empty page", ov:find("if #zones == 0 and #near == 0 then", 1, true) ~= nil)
local iN, iZ = ov:find("UI_ZeD_Animals_SecNearby", 1, true), ov:find("UI_ZeD_Animals_SecZones", 1, true)
check("WIRED Nearby draws above Zones", iN and iZ and iN < iZ)
check("WIRED a zone-less page still says so", ov:find("UI_ZeD_Animals_NoZonesYet", 1, true) ~= nil)
check("WIRED a click on a row opens it", SRC:find("if hitZone(nz, x, y) then\n                AT.openNear(win, nz.animal)", 1, true) ~= nil)
check("WIRED the rows are cleared with the other views' zones", SRC:find("win._animalsNearZones = nil", 1, true) ~= nil)
local WW = readFile(Z .. "ZeD_WorldWindow.lua")
check("WIRED the controller: a stop per row, A opens it",
    WW:find('id = "animals:near:" .. tostring(nz.i)', 1, true) ~= nil and WW:find("AT.openNear(w, el.animal)", 1, true) ~= nil)
local EN = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
check("WIRED the two words are in the English", EN:find('"UI_ZeD_Animals_SecNearby": "Nearby"', 1, true) ~= nil
    and EN:find('"UI_ZeD_Animals_Petted": "Petted"', 1, true) ~= nil)

print("nearby_animals_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
