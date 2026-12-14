-- ZeDUI/tools/qa/game_map_sim.lua  (1.2, Dec 10 2026): the game's own map on request (ZeD_GameMap.lua), no game running.
-- Runs the real ZeD_GameMap.lua, ZeD_StepAside.lua, ZeD_GameCall.lua, MapsTabExt.lua and Overrides/WorldMap.lua
-- against a stand-in for the game's map and for mods of the kinds the Dec 10 survey found (written here, none copied):
--   FIND     a mod that draws on the map, adds a button, wraps Show, or patches the symbols panel is found, whether it
--            loaded before ZeD or after; one that only wraps Toggle or IsAllowed is not; nor a supported one, nor ZeD
--   BUTTON   with none of them: no extension, nothing left running; with one: a button on the band, its words the
--            game map's, found by the second look too when a mod hooks late
--   OPEN     it opens the game's map (through the mods' own wrappers), not ZeD's; ZeD's unfolded map folds first
--   BACK     Escape, the Map key and HideWorldMap put the game's map away; ZeD's map unfolds again, the World window
--            still the map's own when it was; from the drawer it stays as it was; a death or a closed window: nothing
--   GATE     a mod that will not let the map open: straight back, and the Map key is ZeD's as before
--   42.23    the game makes and closes the map itself (no ZeD or mod function under its calls)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/game_map_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint = print
local LOG = {}

-- ---------------------------------------------------------------------------
-- the game
-- ---------------------------------------------------------------------------
local function event()
    local e = { fns = {} }
    e.Add = function(f) e.fns[#e.fns + 1] = f end
    e.Remove = function(f) for i = #e.fns, 1, -1 do if e.fns[i] == f then table.remove(e.fns, i) end end end
    e.fire = function(...) local l = {}; for i, f in ipairs(e.fns) do l[i] = f end; for _, f in ipairs(l) do f(...) end end
    return e
end

local ACTIVE, ALLOWED, VERSION, OPENED, DEAD, UI, STACKED
local function player() return { isDead = function() return DEAD end } end

-- a chunk written in a mod's file (the closure's file is its chunk name)
local function modFile(path, src) return assert(loadstring(src, "@" .. path)) end
local MODDIR = { MapMod = "C:/Z/mods/MapMod", ZeD_UI = "C:/Z/mods/ZeD-UI", KillCount = "C:/Z/mods/KillCount" }
local function fileOf(fn) return (debug.getinfo(fn, "S").source:gsub("^@", "")) end

-- 42.23's refusal: any function from a mod's file on the stack
local function modOnStack()
    local l = 2
    while true do
        local i = debug.getinfo(l, "S")
        if not i then return false end
        local src = i.source
        if src:find("/mods/", 1, true) or src:find("42/media/lua/client/ZeD", 1, true) then return src end
        l = l + 1
    end
end

local function fresh(active, before)
    ACTIVE, ALLOWED, OPENED, DEAD, UI, STACKED = active, true, 0, false, {}, nil
    LOG = {}
    print = function(s) LOG[#LOG + 1] = tostring(s) end
    require = function() end
    instanceof = function() return true end
    getFilenameOfClosure = fileOf
    getFirstLineOfClosure = function(fn) return debug.getinfo(fn, "S").linedefined end
    getActivatedMods = function() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
    getModInfoByID = function(id)
        id = id:gsub("^\\", "")
        return { getDir = function() return MODDIR[id] or ("C:/Z/mods/" .. id) end, getName = function() return id .. " name" end, getId = function() return id end }
    end
    getModFileReader = function() return nil end
    getFileReader, getFileWriter = function() return nil end, function() return nil end
    getTimestampMs = function() return 0 end
    getGameSpeed = function() return 1 end
    getText, getTextOrNull = function(k) return k end, function(k) return k end
    getCore = function() return { isKey = function() return false end, isTutorial = function() return false end } end
    getSpecificPlayer = player
    KeybindId = { MAP = 1 }
    MainScreen = { instance = { inGame = true } }
    Events = { OnTick = event(), OnTickEvenPaused = event(), OnGameStart = event(), OnMainMenuEnter = event() }
    -- the list the engine updates, as far as GameCall needs it
    ISUIElement = {}
    ISUIElement.__index = ISUIElement
    function ISUIElement:new() return setmetatable({ kids = {} }, self) end
    function ISUIElement:initialise() end
    function ISUIElement:instantiate() end
    function ISUIElement:addChild(c) self.kids[#self.kids + 1] = c end
    function ISUIElement:addToUIManager() UI[#UI + 1] = self end
    function ISUIElement:removeFromUIManager() for i = #UI, 1, -1 do if UI[i] == self then table.remove(UI, i) end end end
    ISButton = setmetatable({}, { __index = ISUIElement })
    ISButton.__index = ISButton
    function ISButton:new(_, _, _, _, _, target, fn) return setmetatable({ kids = {}, target = target, onclick = fn, enable = true }, self) end
    function ISButton:forceClick()
        if not self.enable then return end
        self.onclick(self.target, self, self.onClickArgs[1], self.onClickArgs[2], self.onClickArgs[3], self.onClickArgs[4])
    end
    -- the game's map
    ISWorldMap_instance = nil
    ISWorldMap = assert(loadstring([==[
        local W = {}
        W.__index = W
        function W.IsAllowed() return SIM_ALLOWED() end
        function W:isVisible() return self.vis == true end
        function W:createChildren() self.buttons = { "close" } end
        function W:render() self.drawn = "map" end
        function W:close() SIM_GUARD("saveOptions"); self.vis = false; SIM_CLOSED() end
        function W:onRightMouseUp() end
        function W.ShowWorldMap(pn, cx, cy, zoom)
            if not W.IsAllowed() then return end
            if not ISWorldMap_instance then
                ISWorldMap_instance = setmetatable({}, W)
                ISWorldMap_instance:createChildren()
                SIM_GUARD("initDefaultAnnotations")
                if cx and cy then ISWorldMap_instance.center = { cx, cy } end
            end
            ISWorldMap_instance.vis = true
        end
        function W.HideWorldMap(pn) if not W.IsAllowed() then return end; ISWorldMap_instance:close() end
        function W.ToggleWorldMap(pn)
            if ISWorldMap_instance and ISWorldMap_instance:isVisible() then ISWorldMap.HideWorldMap(pn) else ISWorldMap.ShowWorldMap(pn) end
        end
        function W.checkKey(key) return false end
        return W
    ]==], "@E:/Game/media/lua/client/ISUI/Maps/ISWorldMap.lua"))()
    SIM_ALLOWED = function() return ALLOWED end
    SIM_CLOSED = function() end
    SIM_GUARD = function(what)
        if VERSION >= 23 then
            local src = modOnStack()
            if src then STACKED = what .. ": " .. src; error(what .. " is not available to mods") end
        end
    end
    ISWorldMapSymbols = { prerender = assert(loadstring("return function() end", "@E:/Game/media/lua/x.lua"))() }
    ISWorldMapKey, WorldMapOptions = { render = ISWorldMapSymbols.prerender }, {}
    -- ZeD around the piece
    ZeD = { tr = function(k) return k end, T = { px = function(v) return v end }, Safe = { on = function() return false end },
            windowsFor = function(pn) return pn == 0 end, MapsTab = { isAllowed = function() return ISWorldMap.IsAllowed() == true end },
            Compat = { atLeast = function(_, minor) return VERSION >= minor end } }
    local win = { playerNum = 0, _activeTab = "maps" }
    ZeD.MapsTab.openPopout = function(w) OPENED = OPENED + 1; w._mapPopout = {} end
    ZeD.MapsTab.closePopout = function(w, keep) w._mapPopout = nil; w._closedKeep = keep; w._mapOwnsWindow = nil end
    ZeD_WorldWindow = { getWindow = function() return win.gone and nil or win end, isOpen = function() return not win.gone and not win.shut end, open = function() end }
    win._actionTabStrip = { _hitZones = { { id = "tab:maps", x = 0, y = 0 } } }
    if before then before() end
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_GameCall.lua", "MapsTabExt.lua", "Overrides/WorldMap.lua", "ZeD_MapLayers.lua", "ZeD_GameMap.lua" }) do
        assert(loadfile(ROOT .. f))()
    end
    return win
end
VERSION = 22

local function ticks(n)
    for _ = 1, n do
        Events.OnTick.fire()
        Events.OnTickEvenPaused.fire()
    end
end
-- one pass of the engine's update: each element, then its children
local function engine()
    local l = {}
    for i, e in ipairs(UI) do l[i] = e end
    for _, e in ipairs(l) do
        if e.update then e:update() end
        for _, c in ipairs(e.kids or {}) do if c.update then c:update() end end
    end
end
local function ext() for _, d in ipairs(ZeD.MapsTabExt.list) do if d.id == "gamemap" then return d end end end
local function start() Events.OnGameStart.fire(); ticks(601) end

-- the stand-in mods, each a file of MapMod's
local DRAW = [==[local o = ISWorldMap.render; function ISWorldMap:render() o(self); self.mark = true end]==]
local BUTTON = [==[local o = ISWorldMap.createChildren; function ISWorldMap:createChildren() o(self); table.insert(self.buttons, "legend") end]==]
local SHOW = [==[local o = ISWorldMap.ShowWorldMap; ISWorldMap.ShowWorldMap = function(...) o(...); if ISWorldMap_instance then ISWorldMap_instance.shown = (ISWorldMap_instance.shown or 0) + 1 end end]==]
local SYM = [==[local o = ISWorldMapSymbols.prerender; function ISWorldMapSymbols:prerender() o(self) end]==]
local TOGGLE = [==[local o = ISWorldMap.ToggleWorldMap; ISWorldMap.ToggleWorldMap = function(pn) return o(pn) end; ISWorldMap.IsAllowed = function() return true end]==]
local GATE = [==[local o = ISWorldMap.ShowWorldMap; ISWorldMap.ShowWorldMap = function(...) if BLIND then return end return o(...) end]==]
local function mod(src, dir) return modFile((dir or "C:/Z/mods/MapMod/42") .. "/media/lua/client/a.lua", src) end

-- ---------------------------------------------------------------------------
-- FIND
-- ---------------------------------------------------------------------------
local function found(list, before, after)
    fresh(list, before)
    if after then after() end
    local f = ZeD.GameMap.find()
    local n, only = 0, nil
    for id in pairs(f) do n = n + 1; only = id end
    return n, only
end
ok(found({ "ZeD_UI" }) == 0, "FIND: the game's and ZeD's own functions count for nothing")
for name, src in pairs({ draw = DRAW, button = BUTTON, show = SHOW, symbols = SYM }) do
    local n, id = found({ "ZeD_UI", "MapMod" }, nil, mod(src))
    ok(n == 1 and id == "MapMod", "FIND: a mod after ZeD: " .. name, n)
    n, id = found({ "\\MapMod", "\\ZeD_UI" }, mod(src))
    ok(n == 1 and id == "MapMod", "FIND: a mod before ZeD (workshop ids): " .. name, n)
end
ok(found({ "ZeD_UI", "MapMod" }, nil, mod(TOGGLE)) == 0, "FIND: a mod that only says whether the map may open is not one")
ok(found({ "MapMod", "ZeD_UI" }, mod(TOGGLE)) == 0, "FIND: nor before ZeD")
ok(found({ "ZeD_UI", "KillCount" }, nil, mod(DRAW, "C:/Z/mods/KillCount/42")) == 0, "FIND: nor a mod ZeD supports")
fresh({ "ZeD_UI", "MapMod" }, mod(DRAW))
getFilenameOfClosure = nil
local n0 = 0; for _ in pairs(ZeD.GameMap.find()) do n0 = n0 + 1 end
ok(n0 == 0, "FIND: a game that cannot say whose function it is: none, no error")

-- ---------------------------------------------------------------------------
-- BUTTON
-- ---------------------------------------------------------------------------
fresh({ "ZeD_UI" })
start()
ok(ext() == nil, "BUTTON: no such mod: none")
ok(#Events.OnTickEvenPaused.fns == 0 or ZeD.GameMap._back == nil, "BUTTON: nothing under way")
local before = #Events.OnTick.fns
ticks(50)
ok(#Events.OnTick.fns == before, "BUTTON: the look is over")
fresh({ "ZeD_UI", "MapMod" }, nil)
mod(BUTTON)()
Events.OnGameStart.fire(); ticks(61)
ok(ext() ~= nil, "BUTTON: there a second into the game")
local b = ext() and ext().button({})
ok(b and b.text == "UI_ZeD_Map_GameMap" and b.icon == "map", "BUTTON: the game map's words and the map icon")
fresh({ "ZeD_UI", "MapMod" })
Events.OnGameStart.fire(); ticks(100)
ok(ext() == nil, "BUTTON: a late mod: not yet")
mod(DRAW)(); ticks(501)
ok(ext() ~= nil, "BUTTON: found by the second look")

-- ---------------------------------------------------------------------------
-- OPEN and BACK
-- ---------------------------------------------------------------------------
for _, order in ipairs({ "before", "after" }) do
    local w
    if order == "before" then w = fresh({ "MapMod", "ZeD_UI" }, function() mod(BUTTON)(); mod(SHOW)() end)
    else w = fresh({ "ZeD_UI", "MapMod" }); mod(BUTTON)(); mod(SHOW)() end
    start()
    -- the Map key is ZeD's still
    ISWorldMap.ToggleWorldMap(0)
    ok(OPENED == 1 and w._mapPopout ~= nil, order .. ": the Map key opens ZeD's map")
    w._mapOwnsWindow = true
    ext().button(w).activate(w)
    local m = ISWorldMap_instance
    ok(m and m:isVisible(), order .. ": the button opens the game's map")
    ok(m.buttons[2] == "legend" and m.shown == 1, order .. ": with what the mods put on it", m.shown)
    ok(w._mapPopout == nil and w._closedKeep == true, order .. ": ZeD's folded, the World window kept")
    ticks(3)
    ok(OPENED == 1 and m:isVisible(), order .. ": it stays up")
    ISWorldMap.ToggleWorldMap(0)   -- the Map key
    ok(not m:isVisible() and w._mapPopout == nil, order .. ": the Map key puts the game's map away")
    ticks(2)
    ok(OPENED == 2 and w._mapPopout ~= nil and w._mapOwnsWindow == true, order .. ": back on ZeD's unfolded map")
    ok(#Events.OnTickEvenPaused.fns <= 1 and ZeD.GameMap._back == nil, order .. ": nothing left running")
    ISWorldMap.ToggleWorldMap(0)
    ok(w._mapPopout == nil and not m:isVisible(), order .. ": the Map key folds ZeD's again")
    ZeD.MapsTab.openPopout(w)
    ZeD.GameMap.open(w)
    m:close()   -- Escape, B or its Close: the game's own
    ticks(2)
    ok(w._mapPopout ~= nil, order .. ": Escape comes back too")
    ZeD.MapsTab.closePopout(w)
    local o = OPENED
    ZeD.GameMap.open(w)   -- from the drawer's map
    ok(m:isVisible(), order .. ": opened from the drawer")
    ISWorldMap.HideWorldMap(0); ticks(2)
    ok(OPENED == o and w._mapPopout == nil, order .. ": the drawer's map as it was")
end

local w = fresh({ "ZeD_UI", "MapMod" }); mod(DRAW)(); start()
ZeD.MapsTab.openPopout(w); ZeD.GameMap.open(w); DEAD = true
local o = OPENED
ISWorldMap_instance:close(); ticks(2)
ok(OPENED == o, "BACK: not for the dead")
w = fresh({ "ZeD_UI", "MapMod" }); mod(DRAW)(); start()
ZeD.MapsTab.openPopout(w); ZeD.GameMap.open(w); w.shut = true; o = OPENED
ISWorldMap_instance:close(); ticks(2)
ok(OPENED == o, "BACK: not onto a closed window")
w = fresh({ "ZeD_UI", "MapMod" }); mod(DRAW)(); start()
ALLOWED = false; ZeD.GameMap.open(w)
ok(ISWorldMap_instance == nil and ZeD.GameMap._back == nil, "OPEN: not where the map is not allowed")

-- GATE
w = fresh({ "ZeD_UI", "MapMod" }); mod(GATE)(); start()
BLIND = true
ZeD.MapsTab.openPopout(w); ZeD.GameMap.open(w); ticks(1)
ok(ISWorldMap_instance == nil and w._mapPopout ~= nil, "GATE: a mod that keeps it shut: ZeD's map again")
BLIND = nil
-- a mod whose wrapper errors
w = fresh({ "ZeD_UI", "MapMod" }); mod([==[local o = ISWorldMap.ShowWorldMap; ISWorldMap.ShowWorldMap = function(...) error("bad mod") end]==])(); start()
ok(pcall(ZeD.GameMap.open, w), "GATE: a mod's error is caught")
ok(ZeD.GameMap._asking == false, "GATE: and the Map key is ZeD's again")

-- ---------------------------------------------------------------------------
-- 42.23
-- ---------------------------------------------------------------------------
VERSION = 23
w = fresh({ "ZeD_UI", "MapMod" }); mod(DRAW)(); start()
ZeD.MapsTab.openPopout(w)
ZeD.GameMap.open(w)
ok(not ZeD.GameMap.up(), "42.23: the game makes it, a moment later")
ticks(3); engine(); ticks(2); engine()
ok(ZeD.GameMap.up() and STACKED == nil, "42.23: made with only the game's functions under it", STACKED)
ok(ISWorldMap_instance.center == nil, "42.23: the map keeps its own view")
ISWorldMap.ToggleWorldMap(0)
engine(); ticks(2)
ok(not ZeD.GameMap.up() and STACKED == nil, "42.23: closed by the game", STACKED)
ok(w._mapPopout ~= nil, "42.23: back on ZeD's map")
ok(#UI == 0, "42.23: no button left in the list", #UI)
w = fresh({ "ZeD_UI", "MapMod" }); mod(BUTTON:gsub("createChildren", "onRightMouseUp"):gsub("table.insert%b()", ""))(); mod(SHOW)(); start()
ZeD.GameMap.open(w); engine(); ticks(1)
ok(ZeD.GameMap.up() and ISWorldMap_instance.shown == 1 and STACKED == nil, "42.23: a mod that wraps Show still has its turn", STACKED)
VERSION = 22

print = realPrint
-- the words, in every language
local langs = 0
for _, l in ipairs({ "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }) do
    local f = io.open("42/media/lua/shared/Translate/" .. l .. "/UI.json", "rb")
    if f and f:read("*a"):find('"UI_ZeD_Map_GameMap": "', 1, true) then langs = langs + 1 end
    if f then f:close() end
end
ok(langs == 28, "the words in 28 languages", langs)
print("game_map_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
