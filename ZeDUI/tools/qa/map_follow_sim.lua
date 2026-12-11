-- ZeDUI/tools/qa/map_follow_sim.lua  (Dec 11 2026, 1.2 extras item 9): the map follows you as you walk (what Auto
-- Center Map does), with no game running. Cuts ZeD_WorldMap:_follow from the real MapsTab.lua and runs it on a fake
-- map and character:
--   FOLLOW  with the switch on, each step he takes moves the map's center as far; standing still moves nothing
--   OFFSET  a drag (or the pad's pan) keeps its offset: the map follows from where it was left
--   HELD    while the mouse drags the map nothing moves it, and no jump comes after
--   OFF     with the switch off nothing moves, and turning it on later starts from where he stands (no jump)
--   PAPER   a paper map (an item read) never follows
--   WIRED   the map calls it each frame it draws; a reopened map starts from him; the switch in ZeD setup's Windows
--           group (item 1 Off, item 2 On, off for a new player), its name and help in the English
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_follow_sim.lua
-- It prints FAIL lines and a last line "map_follow_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]map_follow_sim%.lua$", "")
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

local SRC = readFile(Z .. "MapsTab.lua")
local ZeD_WorldMap = {}
ZeD = { Settings = {} }
local ON = true
ZeD.Settings.mapFollowOn = function() return ON end
assert(loadstring("local ZeD_WorldMap = ...\n" .. cut(SRC, "function ZeD_WorldMap:_follow()")))(ZeD_WorldMap)

local P = { x = 100, y = 200 }
function P:getX() return self.x end
function P:getY() return self.y end
local centers = 0
local function newMap()
    local m = setmetatable({ playerObj = P, cx = 100, cy = 200 }, { __index = ZeD_WorldMap })
    m.mapAPI = {
        getCenterWorldX = function() return m.cx end,
        getCenterWorldY = function() return m.cy end,
        centerOn = function(_, x, y) centers = centers + 1; m.cx, m.cy = x, y end,
    }
    return m
end
local function walk(dx, dy) P.x, P.y = P.x + dx, P.y + dy end

section("FOLLOW")
local m = newMap()
m:_follow()
check("FOLLOW the first frame only notes where he is", centers == 0 and m.cx == 100)
walk(3, -2); m:_follow()
check("FOLLOW a step moves the map as far", m.cx == 103 and m.cy == 198, m.cx .. "," .. m.cy)
centers = 0
m:_follow()
check("FOLLOW standing still moves nothing", centers == 0)

section("OFFSET")
m.cx, m.cy = 150, 260     -- he drags the map to look elsewhere
walk(1, 1); m:_follow()
check("OFFSET the map follows from where he left it", m.cx == 151 and m.cy == 261, m.cx .. "," .. m.cy)

section("HELD")
m.dragging = true
walk(5, 0); m:_follow()
check("HELD a drag in progress: not moved", m.cx == 151)
m.dragging = false
m:_follow()
check("HELD after the drag: no jump for the steps during it", m.cx == 151, m.cx)
walk(2, 0); m:_follow()
check("HELD and it follows again", m.cx == 153, m.cx)

section("OFF")
ON = false
walk(10, 10); m:_follow()
check("OFF nothing moves", m.cx == 153 and m.cy == 261)
ON = true
m:_follow()
check("OFF then on: no jump for the steps taken while off", m.cx == 153 and m.cy == 261, m.cx .. "," .. m.cy)
walk(-1, 0); m:_follow()
check("OFF then on: follows from there", m.cx == 152)

section("PAPER")
local paper = newMap()
paper._paperItem = {}
paper:_follow(); walk(4, 4); paper:_follow()
check("PAPER a paper map never follows", paper.cx == 100 and paper.cy == 200)
ZeD.Settings.mapFollowOn = nil
local bare = newMap()
bare:_follow(); walk(1, 0); bare:_follow()
check("no setting loaded: nothing moves", bare.cx == 100)

section("WIRED")
local render = cut(SRC, "function ZeD_WorldMap:render()")
check("WIRED the map follows each frame it draws", render:find("self:_follow()", 1, true) ~= nil)
check("WIRED a reopened map starts from him", cut(SRC, "function ZeD_WorldMap:_reopen()"):find("self._followX = nil", 1, true) ~= nil)
local SET = readFile(Z .. "Settings.lua")
check("WIRED the switch: onSwitch (Off first, the default), item 2 is On",
    SET:find('ZeD.Settings.mapFollowOption = onSwitch("mapFollow", "UI_ZeD_Settings_MapFollow", "UI_ZeD_Settings_MapFollowTip")', 1, true) ~= nil
    and SET:find("ZeD.Settings.mapFollowOption:getValue() or 1) == 2", 1, true) ~= nil)
check("WIRED its name key for ZeD setup", SET:find('mapFollow = "UI_ZeD_Settings_MapFollow"', 1, true) ~= nil)
local IDS = string.match(SET, "local IDS = (%b{})")
check("WIRED not an addition: the presets leave it", IDS ~= nil and IDS:find("mapFollow", 1, true) == nil)
local GRP = readFile(Z .. "ZeD_MainMenuOptionGroups.lua")
local win = string.match(GRP, '{ "UI_ZeD_Options_ZedWindows", (%b{})')
check("WIRED in ZeD setup's Windows group as a checkbox", win ~= nil and win:find('{ "mapFollow", "onoff" }', 1, true) ~= nil)
local EN = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
check("WIRED its name and help in the English", EN:find('"UI_ZeD_Settings_MapFollow": "', 1, true) ~= nil
    and EN:find('"UI_ZeD_Settings_MapFollowTip": "', 1, true) ~= nil)

print("map_follow_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
