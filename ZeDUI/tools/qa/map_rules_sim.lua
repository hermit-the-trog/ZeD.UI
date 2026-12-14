-- ZeDUI/tools/qa/map_rules_sim.lua  (punch list 322, Dec 14 2026): whether there is a world map, asked through what a
-- mod put round the game's own question. The real pieces of MapsTab.lua on stand-ins, no game running.
--   GAME    the game's answer is the answer, yes and no, and a mod's no counts (a trait that takes the map away)
--   MOD     a mod's version that throws: the game's own rule stands in, the mod's is not asked on every frame, it is
--           asked again after half a minute, and a version that works again is the answer again
--   ONE     no other file asks ISWorldMap.IsAllowed for itself
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_rules_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]map_rules_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local src = read(Z .. "MapsTab.lua")
local a = src:find("local ASK_AGAIN_MS", 1, true)
local b = src:find("\nend\n", src:find("function ZeD.MapsTab.tooDark", 1, true), true)
check("the rules are found", a ~= nil and b ~= nil)

local NOW, MODE = 5000, "Sandbox"
getTimestampMs = function() return NOW end
getCore = function() return { getGameMode = function() return MODE end, getDebug = function() return false end } end
isAdmin = function() return false end
SandboxVars = { Map = { AllowWorldMap = true, MapNeedsLight = true } }
ZeD = { MapsTab = {} }
local said = 0
local out = print
print = function(s) if tostring(s):find("stands in", 1, true) then said = said + 1 else out(s) end end
assert(loadstring(src:sub(a, b + 4), "@MapsTab rules"))()
local M = ZeD.MapsTab
local dark = { tooDarkToRead = function() return true end, getVehicle = function() return nil end }

-- GAME
local asked = 0
ISWorldMap = { IsAllowed = function() asked = asked + 1; return true end, NeedsLight = function() return true end }
check("GAME yes", M.isAllowed() == true)
check("GAME asked each time", M.isAllowed() and asked == 2, asked)
check("GAME too dark", M.tooDark(dark) == true)
ISWorldMap.IsAllowed = function() return false end
check("GAME a mod's no counts", M.isAllowed() == false)
ISWorldMap.NeedsLight = function() return false end
check("GAME no light needed", M.tooDark(dark) == false)

-- MOD
local function broken() asked = asked + 1; error("attempted index: traits of non-table: null") end
asked = 0
ISWorldMap.IsAllowed, ISWorldMap.NeedsLight = broken, broken
check("MOD the game's own rule stands in", M.isAllowed() == true)
for _ = 1, 100 do M.isAllowed() end
check("MOD not asked on every frame", asked == 1, asked)
check("MOD the light the same way", M.tooDark(dark) == true)
SandboxVars.Map.AllowWorldMap = false
check("MOD ... the sandbox's no", M.isAllowed() == false)
SandboxVars.Map.AllowWorldMap = true
MODE = "Tutorial"
check("MOD ... no map in the Tutorial", M.isAllowed() == false)
MODE = "Sandbox"
check("MOD the log says it once a question", said == 2, said)
NOW = NOW + 30001; asked = 0
M.isAllowed()
check("MOD asked again after half a minute", asked == 1, asked)
check("MOD ... and not said again", said == 2, said)
ISWorldMap.IsAllowed = function() return false end
check("MOD another version is asked at once", M.isAllowed() == false)

-- ONE
for _, f in ipairs({ "PaperMap.lua", "ZeD_DpadWheels.lua", "ZeD_GameMap.lua", "Overrides/WorldMap.lua" }) do
    check("ONE " .. f .. " asks MapsTab.isAllowed", not read(Z .. f):find("ISWorldMap.IsAllowed()", 1, true))
end
print = out
print("map_rules_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
