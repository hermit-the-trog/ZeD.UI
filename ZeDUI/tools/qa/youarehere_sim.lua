-- ZeDUI/tools/qa/youarehere_sim.lua  (Dec 7 2026, Build): You Are Here support (punch 301), with no game running.
-- Runs the real ModSupport/YouAreHere.lua and MapsTabExt.lua, and MapsTab's own pencilOn, initSurvey, applyStyle,
-- savedStyle and setStyle (cut from the file), against a stand-in for the mod written from its 0.3.5 source (read, not
-- run): YouAreHere.isRunning(), YouAreHere.DrawnMap.isOwnMap(mapUI) / .window, and its MapUtils.overlayPaper wrapper,
-- which draws its sketch only on a map whose Type is "ISWorldMap" (or its own hand-drawn map).
--   * the mod off: the file does nothing (no pencil hook, no map extension)
--   * the Maps tab while the mod runs: the pencil style whatever was saved; the game's map setup runs with ZeD's map
--     standing in for "ISWorldMap" (the mod's sketch is drawn) and the Type is ZeD's again after, on an error too;
--     Survey's colours are not laid over it; no other style can be picked; with the mod not running, Survey as before
--   * the hand-drawn map in ZeD's paper window: the mod's key closes it through .wrap:close(); once put away the mod
--     lets go of it; it opens on the character at zoom 18 (tried again while the map's world is not loaded), street
--     names from zoom 15; a world map is left alone
--   * the wiring in the files: the style choice and its band hidden, street names in render, closePopout's mapGone,
--     the key's words with no Show survey button, the words in the English strings
-- Run from the repo root:  lua51 ZeDUI/tools/qa/youarehere_sim.lua

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local ROOT = "42/media/lua/client/"

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
print = function() end

-- ---------------------------------------------------------------------------
-- THE GAME AND ZeD AROUND THE PIECE
-- ---------------------------------------------------------------------------
local MODS = { "\\YouAreHere1993" }
function getActivatedMods()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
function require() end
getTimestampMs = function() return 0 end

local LOG
local function log(s) LOG[#LOG + 1] = s end
local function has(s) for _, x in ipairs(LOG) do if x == s then return true end end return false end

-- the mod (its 0.3.5 behaviour, as read)
local RUNNING = true
YouAreHere = { DrawnMap = {} }
function YouAreHere.isRunning() return RUNNING end
function YouAreHere.DrawnMap.isOwnMap(mapUI)
    local item = mapUI.mapObj
    return item ~= nil and item:getMapID() == "YouAreHereDrawn"
end

-- ZeD's map tab, as far as the support file leans on it
ZeD = { tr = function(k) return k end, T = { px = function(n) return n end } }
ZeD.MapsTab = {}
local CLOSED
function ZeD.MapsTab.closePopout(win) CLOSED = win; win._mapPopout = nil; win._worldMapPanel = nil end

local function load(rel) assert(loadfile(ROOT .. rel))() end
load("ZeD/MapsTabExt.lua")
local Ext = ZeD.MapsTabExt

-- ---------------------------------------------------------------------------
-- 1. the mod off
-- ---------------------------------------------------------------------------
MODS = { "SomeOtherMod" }
load("ZeD/ModSupport/YouAreHere.lua")
ok(ZeD.ModSupport == nil or ZeD.ModSupport.YouAreHere == nil, "1: the mod off: nothing set up")
ok(ZeD.MapsTab.pencil == nil, "1: the mod off: no pencil hook")
ok(#Ext.list == 0, "1: the mod off: no map extension")

MODS = { "\\YouAreHere1993" }
load("ZeD/ModSupport/YouAreHere.lua")
local Y = ZeD.ModSupport and ZeD.ModSupport.YouAreHere
ok(Y ~= nil and ZeD.MapsTab.pencil ~= nil, "1: the mod on (a workshop id with its backslash): set up")
ok(#Ext.list == 1 and Ext.list[1].id == "youarehere" and Ext.list[1].paper == true, "1: one map extension, on paper maps too")

-- ---------------------------------------------------------------------------
-- 2. the Maps tab: MapsTab's own functions, cut from the file
-- ---------------------------------------------------------------------------
local SRC = slurp(ROOT .. "ZeD/MapsTab.lua")
local chunk = "local ZeD_WorldMap, scaleLabels, initPaper, initColor, paperFile = ...\nlocal PAPER_MAX_ZOOM = 16.0\n"
    .. cut(SRC, "local function pencilOn(")
    .. cut(SRC, "local function loadLabels(")
    .. cut(SRC, "local function initSurvey(")
    .. cut(SRC, "function ZeD_WorldMap:applyStyle(")
    .. cut(SRC, "local function savedStyle(")
    .. cut(SRC, "function ZeD.MapsTab.setStyle(")
    .. "return pencilOn, initSurvey, savedStyle\n"
local ZeD_WorldMap = { Type = "ZeD_WorldMap" }
ZeD_WorldMap.__index = ZeD_WorldMap
function ZeD_WorldMap:requestStyle(style) log("requestStyle:" .. style); self.style = style end
local pencilOn, initSurvey, savedStyle = assert(loadstring(chunk))(ZeD_WorldMap,
    function(mp) log("scaleLabels") end, function(mp) log("initPaper") end, function(mp) log("initColor") end,
    function() return "paper.zip" end)
ZeD.uiSound = function() end

-- the game's map setup, with the mod's paper wrapper on it
local REFUSES = false
ZeD.Compat = { refuses = function(what) return REFUSES and what == "initDefaultAnnotations" end }
local SKETCH_FAIL = false
MapUtils = {
    initDefaultMapData = function(mp) log("data") end,
    initDefaultStreetData = function(mp) log("streets") end,
    initDefaultStyleV3 = function(mp) log("style") end,
    overlayPaper = function(mapUI)
        log("paper")
        -- (the mod's wrapper: its sketch on the game's map, or its own)
        if (mapUI.Type == "ISWorldMap" or YouAreHere.DrawnMap.isOwnMap(mapUI)) and YouAreHere.isRunning() then
            if SKETCH_FAIL then error("sketch failed") end
            log("sketch")
        end
    end,
}
ISWorldMap = { initDataAndStyle = function(self)
    MapUtils.initDefaultMapData(self); MapUtils.initDefaultStreetData(self); MapUtils.initDefaultStyleV3(self)
    MapUtils.overlayPaper(self); log("annotations")
end }
-- (Dec 9 2026, RC3: the labels are loaded by the game's mini-map prerender, run by the game through ZeD.GameCall, on a
-- stand-in holding the map's API; the sim's game call runs it at once)
ISMiniMapInner = { prerender = function(self)
    self:drawTextureScaled(); if self.mapAPI then log("annotations") end
end }
ZeD.GameCall = { call = function(target, fn, args, opts) fn(target, {}); if opts and opts.done then opts.done() end; return true end }
ZeD.MapsSurvey = { restyle = function(mp) log("restyle:" .. tostring(mp.Type)) end }
ZeD.Safe = { fault = function() end }

local function newMap()
    local b = {}
    local mp = setmetatable({ bools = b }, ZeD_WorldMap)
    mp.mapAPI = {
        getStyleAPI = function() return { clear = function() end } end,
        clearImages = function() end, clearData = function() end,
        setBoolean = function(_, k, v) b[k] = v end,
        setBoundsFromWorld = function() end,
    }
    return mp
end

-- 2a. the mod running
LOG, RUNNING, REFUSES = {}, true, false
ok(pencilOn() == true, "2: the mod running: pencil on")
ok(savedStyle({ ZeD_MapStyle = "color" }) == "pencil" and savedStyle(nil) == "pencil", "2: the pencil style whatever was saved")
local mp = newMap()
mp:applyStyle(savedStyle({ ZeD_MapStyle = "color" }))
ok(mp.style == "pencil" and mp.paper == false, "2: the map takes the pencil style")
ok(has("sketch"), "2: the mod draws its sketch on ZeD's map")
ok(not has("restyle:ZeD_WorldMap") and not has("restyle:ISWorldMap"), "2: Survey's colours are not laid over the sketch")
ok(rawget(mp, "Type") == nil and mp.Type == "ZeD_WorldMap", "2: the map is ZeD's again after the setup")
ok(mp.bools.HideUnvisited == true, "2: ground not explored stays hidden")
ok(mp.bools.ShowStreetNames == false and mp.bools.PlaceNames == false, "2: street names wait for zoom 15; no place names")

LOG = {}
REFUSES = true   -- (42.23: the game's own setup runs on ZeD's map)
mp = newMap()
mp:applyStyle("pencil")
ok(has("sketch") and has("annotations") and not has("restyle:ZeD_WorldMap"), "2: 42.23's route draws the sketch too")
ok(rawget(mp, "Type") == nil, "2: 42.23: the Type is ZeD's again")
REFUSES = false

LOG = {}
SKETCH_FAIL = true
mp = newMap()
local okCall = pcall(function() mp:applyStyle("pencil") end)
ok(not okCall and rawget(mp, "Type") == nil and mp.Type == "ZeD_WorldMap", "2: a failed setup still gives the map back its Type")
SKETCH_FAIL = false

-- the style can't be changed while the mod runs
LOG = {}
mp = newMap(); mp.style = "pencil"
local md = { ZeD_MapStyle = "color" }
local win = { _worldMapPanel = mp, _playerObj = { getModData = function() return md end } }
ZeD.MapsTab.setStyle(win, "survey")
ok(mp.style == "pencil" and not has("requestStyle:survey") and md.ZeD_MapStyle == "color",
    "2: no other style picked; the saved one kept for later")

-- 2b. the mod not running (a server, the Tutorial, the whole map known)
LOG, RUNNING = {}, false
ok(pencilOn() == false, "2: the mod not running: pencil off")
ok(savedStyle({ ZeD_MapStyle = "color" }) == "color", "2: not running: the saved style")
mp = newMap()
mp:applyStyle("pencil")
ok(mp.style == "survey" and not has("sketch") and has("restyle:ZeD_WorldMap"), "2: not running: a pencil ask is Survey, coloured")
LOG = {}
mp = newMap()
mp:applyStyle("survey")
ok(not has("sketch") and has("restyle:ZeD_WorldMap") and rawget(mp, "Type") == nil, "2: not running: Survey as before")
ZeD.MapsTab.setStyle(win, "survey")
ok(has("requestStyle:survey"), "2: not running: the styles can be picked")
RUNNING = true

-- a pencil hook that throws counts as off
local keep = ZeD.MapsTab.pencil
ZeD.MapsTab.pencil = { active = function() error("boom") end }
ok(pencilOn() == false, "2: a hook that fails: pencil off")
ZeD.MapsTab.pencil = keep

-- ---------------------------------------------------------------------------
-- 3. the hand-drawn map in ZeD's paper window
-- ---------------------------------------------------------------------------
local function item(id) return { getMapID = function() return id end } end
local function paperMap(id, playerAt)
    local b = {}
    local z = 12.0
    local api = { _zoomFails = 0 }
    function api:centerOn(x, y) b._center = { x, y } end
    function api:setZoom(v) if api._zoomFails > 0 then api._zoomFails = api._zoomFails - 1; error("no world") end; z = v end
    function api:getZoomF() return z end
    function api:setBoolean(k, v) b[k] = v; b._sets = (b._sets or 0) + 1 end
    local m = { mapAPI = api, mapObj = item(id), _paperItem = item(id), bools = b,
                playerObj = { getX = function() return playerAt[1] end, getY = function() return playerAt[2] end } }
    m.setZoomTo = function(v) z = v end
    return m
end

local D = YouAreHere.DrawnMap
local own = paperMap("YouAreHereDrawn", { 10600, 9700 })
win = { _mapPopout = { name = "pop" }, _mapPaperItem = own._paperItem }
own._parentWin = win
win._worldMapPanel = own
D.window = own   -- (the mod's Init sets it)
Ext.mapMade(own, win)
ok(own.wrap ~= nil and type(own.wrap.close) == "function", "3: the hand-drawn map gets the mod's .wrap:close()")

own.mapAPI._zoomFails = 1
Ext.drawMapUnder(own, win)
ok(not own._yahCentered, "3: the map's world not loaded yet: tried again")
Ext.drawMapUnder(own, win)
ok(own._yahCentered == true and own.bools._center[1] == 10600 and own.mapAPI:getZoomF() == 18.0,
    "3: it opens on the character at zoom 18")
ok(own.bools.ShowStreetNames == true, "3: zoom 18: street names on")
own.setZoomTo(14.0)
Ext.drawMapUnder(own, win)
ok(own.bools.ShowStreetNames == false, "3: zoomed out past 15: street names off")
local sets = own.bools._sets
own.setZoomTo(13.0)
Ext.drawMapUnder(own, win)
ok(own.bools._sets == sets, "3: set on a change only")
local center = own.bools._center
own.setZoomTo(16.0)
Ext.drawMapUnder(own, win)
ok(own.bools._center == center, "3: centred once (the player can look around)")

CLOSED = nil
own.wrap.close()
ok(CLOSED == win, "3: the mod's key puts it away through ZeD's window")
Ext.mapGone(own, win)
ok(D.window == nil, "3: put away: the mod lets go of it, so its key opens it again")

D.window = own
CLOSED = nil
own.wrap.close()
ok(CLOSED == nil and D.window == nil, "3: a stale close: nothing closes, the mod lets go")

-- another paper map, and the world map, are left alone
local other = paperMap("MuldraughMap", { 1, 2 })
local w2 = { _mapPopout = {}, _mapPaperItem = other._paperItem, _worldMapPanel = other }
D.window = nil
Ext.mapMade(other, w2)
Ext.drawMapUnder(other, w2)
ok(other.wrap == nil and other._yahCentered == nil and other.bools.ShowStreetNames == nil, "3: another paper map is left alone")
D.window = own
Ext.mapGone(other, w2)
ok(D.window == own, "3: another map put away: the mod keeps its own")
local world = paperMap("YouAreHereDrawn", { 1, 2 }); world._paperItem = nil
Ext.drawMapUnder(world, { _worldMapPanel = world })
ok(world._yahCentered == nil, "3: the world map is not moved")

-- (Dec 22 2026: the buildings in color, which the mod lays over its sketch as the game's own maps draw)
local colored = {}
world.yahSketched = true
Ext.drawMapUnder(world, { _worldMapPanel = world })
ok(#colored == 0, "3: an older version of the mod has no colors: nothing asked")
YouAreHere.Sketch = { keepColour = function(m) colored[#colored + 1] = m end }
Ext.drawMapUnder(world, { _worldMapPanel = world })
own.yahSketched = true
Ext.drawMapUnder(own, win)
ok(#colored == 2 and colored[1] == world and colored[2] == own, "3: ZeD's map and the hand-drawn one ask for the mod's colors as they draw")
Ext.drawMapUnder(other, w2)
ok(#colored == 2, "3: a map without the sketch does not")
RUNNING = false
Ext.drawMapUnder(world, { _worldMapPanel = world })
ok(#colored == 2, "3: nor with the mod not running")
RUNNING = true
YouAreHere.Sketch = nil

-- ---------------------------------------------------------------------------
-- 4. the wiring in the files
-- ---------------------------------------------------------------------------
local choice = cut(SRC, "local function _styleChoice(")
ok(choice:find("or pencilOn() then win._mapStyleMenuOpen = nil; return end", 1, true) ~= nil, "4: no style choice while pencil")
local bandH = cut(SRC, "local function _bandH(")
ok(bandH:find("not win._mapPaperItem and not pencilOn()", 1, true) ~= nil, "4: no empty band while pencil")
local render = cut(SRC, "function ZeD_WorldMap:render(")
ok(render:find('self.style == "pencil" and not self._paperItem', 1, true) ~= nil
    and render:find("PENCIL_STREET_ZOOM", 1, true) ~= nil, "4: render sets the pencil map's street names by zoom")
ok(SRC:find("local PENCIL_STREET_ZOOM = 15.0", 1, true) ~= nil, "4: street names from zoom 15")
local close = cut(SRC, "function ZeD.MapsTab.closePopout(")
ok(close:find("if big then Ext.mapGone(big, win) end", 1, true) ~= nil, "4: closePopout tells the extensions")
ok(SRC:find("ZeD.MapsTab.pencilOn = pencilOn", 1, true) ~= nil, "4: pencilOn shared")
local KEY = slurp(ROOT .. "ZeD/MapsTabKey.lua")
ok(KEY:find('(style == "pencil" and "UI_ZeD_Map_KeyPencil")', 1, true) ~= nil, "4: the key says what the pencil map is")
ok(KEY:find('if style ~= "pencil" then\n            local label = ZeD.tr("UI_ZeD_Map_ShowSurvey")', 1, true) ~= nil,
    "4: no Show survey button on the pencil map")
local UI = slurp("42/media/lua/shared/Translate/EN/UI.json")
ok(UI:find('"UI_ZeD_Map_KeyPencil":', 1, true) ~= nil, "4: the words are in the English strings")
local SUP = slurp(ROOT .. "ZeD/ModSupport/YouAreHere.lua")
ok(not SUP:find("[\128-\255]"), "4: the support file is plain ASCII (Kahlua)")

io.write("youarehere_sim: " .. (pass + fail) .. " checks, " .. fail .. " failed\n")
if fail > 0 then os.exit(1) end
