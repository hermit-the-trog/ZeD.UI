-- ZeDUI/tools/qa/map_layers_sim.lua  (1.2, Dec 10 2026): what mods draw on the game's map, on ZeD's (ZeD_MapLayers.lua),
-- no game running. Runs the real file against the game's own render, prerender, onMouseMove and onRightMouseUp (cut from
-- the game's ISWorldMap.lua when it is on this computer) with small stand-in mods written here:
--   NONE    no such mod: no extension, nothing runs
--   DRAW    marks from a wrapped render and a wrapped prerender land on ZeD's map, at ZeD's map's place and zoom
--   QUIET   the game's own part draws nothing, moves nothing, leaves the world drawn and the game's map as it was
--   POINT   a mod that reads the pointer hears it, from the mouse and the controller; not while the map is dragged
--   MENU    a mod's right-click choice opens; an admin's menu stays and gets it too
--   BARRED  a mod ZeD supports itself is not run twice
--   ERROR   a mod's error is caught, said once, and that function left alone after three; the rest goes on
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_layers_sim.lua
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint = print

-- the game's own four, as written; a copy of their calls when the game is not here
local GAME = nil
local f = io.open("E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua/client/ISUI/Maps/ISWorldMap.lua", "rb")
if f then
    local src = f:read("*a"):gsub("\r", ""); f:close()
    local out = {}
    for _, n in ipairs({ "prerender", "render", "onMouseMove", "onRightMouseUp" }) do
        local a = src:find("function ISWorldMap:" .. n .. "(", 1, true)
        local _, b = src:find("\nend\n", a, true)
        out[#out + 1] = src:sub(a, b)
    end
    GAME = "local TERRAIN_IMAGE = false\nlocal FONT_HGT_LARGE = 20\n" .. table.concat(out, "\n")
else
    GAME = [==[
function ISWorldMap:prerender()
    ISPanelJoypad.prerender(self)
    self.mapAPI:getSymbolsAPIv2():initDefaultAnnotations()
    self.symbolsUI:prerenderMap()
    if self.mapAPI:getBoolean("ColorblindPatterns") ~= getCore():getOptionColorblindPatterns() then MapUtils.initDefaultStyleV3(self) end
    self:renderPrintMedia(); self:renderStashMaps(); self:positionStashMap()
    MapUtils.renderDarkModeOverlay(self)
    self:pickMouseOverStreet()
    if not ISWorldMap.instance then ISWorldMap.instance = self end
end
function ISWorldMap:render()
    getWorld():setDrawWorld(false)
    if self.width ~= getCore():getScreenWidth() then self:setWidth(getCore():getScreenWidth()) end
    self.isometric = self.mapAPI:getBoolean("Isometric")
    self.perspectiveBtn:setImage(nil); self.keyUI:setIso(self.isometric); self:updateJoypad()
    if self.playerNum and (self.playerNum ~= 0 or (JoypadState.players[self.playerNum+1] ~= nil and not wasMouseActiveMoreRecentlyThanJoypad())) then
        self:drawTexture(self.cross, 1, 1, 1, 1, 1, 1)
    end
    ISPanelJoypad.render(self)
end
function ISWorldMap:onMouseMove(dx, dy)
    if self.symbolsUI:onMouseMoveMap(dx, dy) then return true end
    if self.dragging then self.mapAPI:centerOn(0, 0) end
    return true
end
function ISWorldMap:onRightMouseUp(x, y)
    if self.symbolsUI:onRightMouseUpMap(x, y) then return true end
    return false
end]==]
end

local DRAWN, MOVED, RESTYLED, LABELS, WORLD, LOG, EXT, MENU, ACTIVE, ADMIN, MAPUP, PAD
local function fresh(mods, active)
    DRAWN, MOVED, RESTYLED, LABELS, WORLD, LOG, EXT, MENU = {}, 0, 0, 0, true, {}, nil, nil
    ACTIVE, ADMIN, MAPUP, PAD = active or { "MapMod" }, false, false, nil
    print = function(s) LOG[#LOG + 1] = tostring(s) end
    require = function() end
    Events = { OnGameStart = { Add = function() end } }
    UIFont = { Small = 1 }
    Texture = { getWhite = function() return "white" end }
    PZMath = { lerp = function() return 0.5 end }
    JoypadState, Joypad = { players = { [1] = {} } }, { Texture = {} }
    wasMouseActiveMoreRecentlyThanJoypad = function() return false end   -- (so the game's cross is asked for)
    getTexture = function(t) return t end
    getText = function(k) return k end
    isClient = function() return false end
    getDebug = function() return ADMIN end
    getAccessLevel = function() return "" end
    getSpecificPlayer = function() return { isDead = function() return false end } end
    getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end, getOptionColorblindPatterns = function() return true end } end
    getWorld = function() return { setDrawWorld = function(_, v) WORLD = v end,
        getMetaGrid = function() return { isValidChunk = function() return true end } end } end
    getAnimalChunk = function() return nil end
    getActivatedMods = nil
    MapUtils = { renderDarkModeOverlay = function(m) m:drawRect("dark") end, initDefaultStyleV3 = function() RESTYLED = RESTYLED + 1 end, overlayPaper = function() RESTYLED = RESTYLED + 1 end }
    ISUIElement = {}
    ISUIElement.__index = ISUIElement
    function ISUIElement:drawRect(what, x) if self.javaObject then self.javaObject:draw(what, x) end end
    function ISUIElement:drawTexture(tex) self.javaObject:draw("tex:" .. tostring(tex)) end
    function ISUIElement:setWidth() MOVED = MOVED + 1 end
    function ISUIElement:setHeight() MOVED = MOVED + 1 end
    function ISUIElement:getWidth() return self.javaObject.w end
    function ISUIElement:getAbsoluteX() return 100 end
    function ISUIElement:getAbsoluteY() return 50 end
    ISPanelJoypad = setmetatable({ prerender = function(s) if s.background then s:drawRect("background") end end, render = function() end }, ISUIElement)
    ISPanelJoypad.__index = ISPanelJoypad
    ISContextMenu = { get = function(pn, x, y)
        MENU = { x = x, y = y, numOptions = 1, opts = {}, options = {} }
        function MENU:addOption(n) self.opts[#self.opts + 1] = n; self.options[#self.options + 1] = { name = n }; self.numOptions = self.numOptions + 1; return self.options[#self.options] end
        function MENU:setOptionChecked() end
        function MENU:getIsVisible() return self.vis ~= false end
        function MENU:setVisible(v) self.vis = v end
        function MENU:removeOptionByName(n)
            for i, o in ipairs(self.options) do
                if o.name == n then table.remove(self.options, i); table.remove(self.opts, i); self.numOptions = self.numOptions - 1; return end
            end
        end
        return MENU
    end }
    getPlayerContextMenu = function() return MENU end
    ISWorldMap_instance = nil
    ISWorldMap = setmetatable({}, ISPanelJoypad)
    ISWorldMap.__index = ISWorldMap
    assert(loadstring(GAME, "@game/ISWorldMap.lua"))()
    ZeD = { MapsTab = { isMapAdmin = function() return ADMIN end, closePopout = function(w) w.folded = true end },
        MapsTabExt = { pointer = function(mp) if PAD then return PAD, PAD end; return 40, 30 end },
        GameMap = { up = function() return MAPUP end },
        StepAside = {
            mods = function() local l = {}; for _, id in ipairs(ACTIVE) do l[#l + 1] = { id = id } end; return l end,
            ownerOfFn = function(fn) return debug.getinfo(fn, "S").source:find("^@mod") and { id = "MapMod" } or nil end,
        } }
    function ZeD.MapsTab.addExtension(id, d) EXT = d end
    for _, src in ipairs(mods) do assert(loadstring(src, "@mod/a.lua"))() end
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    assert(loadfile("42/media/lua/client/ZeD/ZeD_MapLayers.lua"))()
    ZeD.MapLayers.check()
    local api = { worldToUIX = function(_, x) return x * 2 end, uiToWorldX = function(_, x) return x end, uiToWorldY = function(_, x, y) return y end, getBoolean = function() return false end, centerOn = function() MOVED = MOVED + 1 end,
        getSymbolsAPIv2 = function() return { initDefaultAnnotations = function() LABELS = LABELS + 1 end } end }
    local mp = { javaObject = { w = 600, draw = function(_, what, x) DRAWN[#DRAWN + 1] = { what, x } end }, mapAPI = api,
        getX = function() return 0 end, getY = function() return 0 end, getWidth = function() return 600 end, getHeight = function() return 400 end }
    local win = { playerNum = 0, _mapPopout = {} }
    mp._parentWin = win
    return mp, win
end
local function names() local l = {}; for _, d in ipairs(DRAWN) do l[#l + 1] = d[1] .. (d[2] and ("@" .. d[2]) or "") end; return table.concat(l, " ") end
local function frame(mp, win) EXT.drawMap(mp, win) end

local DRAW = [==[local o = ISWorldMap.render; function ISWorldMap:render() ISWorldMap_instance = self; o(self); self:setStencilRect(0, 0, 1, 1); self:drawRect("mark", self.mapAPI:worldToUIX(7, 7)) end]==]
local PRE = [==[local o = ISWorldMap.prerender; function ISWorldMap:prerender() o(self); self:drawRect("dog", self.mapAPI:worldToUIX(4, 4)) end]==]
local POINT = [==[local o, r = ISWorldMap.onMouseMove, ISWorldMap.render
function ISWorldMap:onMouseMove(dx, dy) o(self, dx, dy); self.at = self:getMouseX() end
function ISWorldMap:render() r(self); if self.at then self:drawRect("label", self.at) end end]==]
local ROUTE = [==[local o = ISWorldMap.onRightMouseUp; function ISWorldMap:onRightMouseUp(x, y)
    local handled = o(self, x, y)
    local c = handled and getPlayerContextMenu(0) or ISContextMenu.get(0, x + self:getAbsoluteX(), y + self:getAbsoluteY())
    c:addOption("Route here")
end]==]
local BAD = [==[local o = ISWorldMap.render; function ISWorldMap:render() o(self); error("bad mod") end]==]

-- NONE
fresh({})
ok(EXT == nil, "NONE: nothing added")

-- DRAW and QUIET
local mp, win = fresh({ DRAW, PRE })
ok(EXT ~= nil, "DRAW: found")
frame(mp, win)
ok(names() == "dog@8 mark@14", "DRAW: the mods' marks and nothing of the game's", names())
ok(WORLD == true, "QUIET: the world is drawn")
ok(MOVED == 0, "QUIET: ZeD's map stays its size", MOVED)
ok(RESTYLED == 0 and LABELS == 0, "QUIET: its style and labels are left")
ok(ISWorldMap_instance == nil and ISWorldMap.instance == nil, "QUIET: the stand-in is not taken for the game's map")
local calledDark = false
local real = MapUtils.renderDarkModeOverlay
frame(mp, win)
ok(MapUtils.renderDarkModeOverlay == real, "QUIET: the game's own functions are put back")
MAPUP = true; DRAWN = {}; frame(mp, win)
ok(#DRAWN == 0, "QUIET: not while the game's own map is up")
mp._zedLayers:close()
ok(win.folded == true, "DRAW: a mod that closes the map folds ZeD's")

-- POINT
mp, win = fresh({ POINT })
frame(mp, win)
ok(names() == "label@40", "POINT: at the mouse", names())
PAD, DRAWN = 200, {}; frame(mp, win)
ok(names() == "label@200", "POINT: at the controller's cursor", names())
PAD, DRAWN, mp.dragging = 300, {}, true; frame(mp, win)
ok(names() == "label@200", "POINT: left alone while the map is dragged", names())

-- MENU
mp, win = fresh({ ROUTE })
ok(EXT.groundMenu(mp, win, 10, 20) == true, "MENU: opened")
ok(MENU and MENU.x == 110 and MENU.y == 70 and MENU.opts[1] == "Route here", "MENU: where it was asked")
ADMIN = true
ISContextMenu.get(0, 1, 1):addOption("Show cell grid")
EXT.groundMenu(mp, win, 10, 20)
ok(MENU.opts[1] == "Show cell grid" and MENU.opts[2] == "Route here" and #MENU.opts == 2, "MENU: joins the menu of the click, the game's admin rows off again", table.concat(MENU.opts, ","))
ISContextMenu.get(0, 1, 1)
EXT.groundMenu(mp, win, 10, 20)
ok(MENU.opts[1] == "Route here" and #MENU.opts == 1, "MENU: an admin with no menu yet: the mod's row alone (ZeD's admin rows follow, MapsTab)", table.concat(MENU.opts, ","))
-- a mod that asks the marks first, as the game does (Wess Admin Tools, Dec 17 2026): its rows for an admin too
local ASK = [==[local o = ISWorldMap.onRightMouseUp; function ISWorldMap:onRightMouseUp(x, y)
    if self.symbolsUI and self.symbolsUI:onRightMouseUpMap(x, y) then return true end
    o(self, x, y)
    local c = getPlayerContextMenu(0)
    if not (c and c:getIsVisible()) then c = ISContextMenu.get(0, x, y) end
    c:addOption("Teleport here (mod)")
    return true
end]==]
mp, win = fresh({ ROUTE, ASK })
ISContextMenu.get(0, 1, 1):setVisible(false)
EXT.groundMenu(mp, win, 10, 20)
ok(table.concat(MENU.opts, ",") == "Route here,Teleport here (mod)", "MENU: an admin gets both mods' rows", table.concat(MENU.opts, ","))
ADMIN = false
ISContextMenu.get(0, 1, 1):setVisible(false)
EXT.groundMenu(mp, win, 10, 20)
ok(table.concat(MENU.opts, ",") == "Route here,Teleport here (mod)", "MENU: a player gets both mods' rows", table.concat(MENU.opts, ","))
ADMIN = true
mp, win = fresh({ DRAW })
ok(EXT.groundMenu(mp, win, 10, 20) == false, "MENU: none without such a mod")

-- BARRED
fresh({ DRAW }, { "POM" })
ok(EXT == nil, "BARRED: Players On Map draws through its support")
fresh({ DRAW }, { "ImmersiveHeldMap" })
ok(EXT == nil, "BARRED: the held map's paper look stays on the held map")
fresh({ DRAW, PRE, ROUTE }, { "ProjectWriting" })
ok(EXT == nil, "BARRED: Project Writing restyles and moves its own map only")
mp, win = fresh({ DRAW, PRE, ROUTE }, { "LootTrackerB42" })
frame(mp, win)
ok(names() == "mark@14", "BARRED: Loot Tracker's support runs the other two", names())
ok(EXT.groundMenu(mp, win, 1, 1) == false, "BARRED: the menu too")

-- ERROR
mp, win = fresh({ BAD, PRE })
for _ = 1, 5 do frame(mp, win) end
ok(#LOG == 1, "ERROR: said once", #LOG)
ok(WORLD == true, "ERROR: the world is drawn still")
DRAWN = {}; frame(mp, win)
ok(names() == "dog@8", "ERROR: the rest goes on", names())

-- MGRS (ModSupport/MGRS_FMCCYAYFGLE.lua): the grid's button, kept in the mod's own file
fresh({})
local file, list = "CellGrid=true,\n", {}
getActivatedMods = function() return { size = function() return 1 end, get = function() return "\\MGRS_FMCCYAYFGLE" end } end
getFileReader = function() local lines = { file:match("[^\n]*") }; return { readLine = function() return table.remove(lines, 1) end, close = function() end } end
getFileWriter = function() file = ""; return { write = function(_, t) file = file .. t end, close = function() end } end
ZeD.tr = function(k) return k end
EXT = nil
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile("42/media/lua/client/ZeD/ModSupport/MGRS_FMCCYAYFGLE.lua"))()
local cell = false
local gm = { mapAPI = { getBoolean = function() return cell end, setBoolean = function(_, k, v) if k == "CellGrid" then cell = v end end } }
EXT.drawMap(gm)
ok(cell == true and EXT.button().on == true, "MGRS: the grid as the mod's file has it")
EXT.button().activate()
EXT.drawMap(gm)
ok(cell == false and file == "CellGrid=false,\n", "MGRS: off, and kept", file)
gm._adminCellGrid = true; EXT.drawMap(gm)
ok(cell == true, "MGRS: an admin's grid stays")
getActivatedMods, EXT = nil, nil
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile("42/media/lua/client/ZeD/ModSupport/MGRS_FMCCYAYFGLE.lua"))()
ok(EXT == nil, "MGRS: nothing without the mod")

-- BAG & BIND (ModSupport/BagAndBind.lua): tied or blindfolded, no map
local oldMods, oldDark = getActivatedMods, ZeD.MapsTab.tooDark
ZeD.MapsTab.tooDark = function() return false end
local plain = ZeD.MapsTab.tooDark
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile("42/media/lua/client/ZeD/ModSupport/BagAndBind.lua"))()
ok(ZeD.MapsTab.tooDark == plain, "BIND: nothing without the mod")
getActivatedMods = function() return { size = function() return 1 end, get = function() return "\\BagAndBind" end } end
local tied = true
BagAndBind = { mapBlocked = function() if tied == "bad" then error("x") end return tied end }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile("42/media/lua/client/ZeD/ModSupport/BagAndBind.lua"))()
ok(ZeD.MapsTab.tooDark({}) == true, "BIND: no map while tied")
tied = false; ok(ZeD.MapsTab.tooDark({}) == false, "BIND: the map once free")
tied = "bad"; ok(ZeD.MapsTab.tooDark({}) == false, "BIND: the mod's error is caught")
getActivatedMods, ZeD.MapsTab.tooDark, BagAndBind = oldMods, oldDark, nil

print = realPrint
print(string.format("map_layers_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
