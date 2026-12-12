-- ZeDUI/tools/qa/dash_extras_sim.lua  (1.2, Dec 10 2026): ZeD_DashExtras.lua and the real dash with no game running.
-- The real ZeD_Dashboard.lua, ZeD_Plate.lua, ZeD_PixelParts.lua, DashPx.lua and VSKDash.lua on vskdash_sim's stubs, with
-- small stand-in mods written here:
--   NONE    no such mod: every reading and every draw as with ZeD_DashExtras.lua not loaded, all designs, Full and Simple
--   OWN     a mod keeps the game's dash from a car and shows its own: ZeD's dash draws nothing and goes away, for that
--           car only; a car the maker dresses the game's dash for: the game's shows, ZeD's goes
--   SWITCH  door, trunk, light switches and a key switch with no key go through a mod's function; the game's own one is
--           not used; a mod's that throws is left alone after
--   MAP     a map screen's drawing: ZeD's dash's place and width, drawn under the plate; gone when the dash goes; three
--           errors and it is not asked again
--   MILES   the mod's odometer on ZeD's, the trip ZeD's own; the library's odometer comes first
--   TIRES   the tire lamp's two limits, a burst tire, the key out, a car not on its list; on the plate and the strip
--   LOCK    a vehicle with no door locks: the lock switch is dead
--   LAMPS   a mod that colors the game's lamps by condition: ZeD's warning lamps are on, by the mod's own option too
--   BEAMS   a high beams mod: the headlight lamp green on low, its own color on high; a mod that throws is said once
-- What it can't show: how it looks, and the real mods (FEATURE_MAP's row).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/dash_extras_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]dash_extras_sim%.lua$", "")
local CLIENT = ROOT .. "42/media/lua/client/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function near(a, b, eps) return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (eps or 0.001) end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as the dash asks
-- ---------------------------------------------------------------------------
local clock = 1000000
local noop = function() end
local env = { simple = false, lampsOn = false, errors = {} }

local LOG = {}
local function logv(x)
    local t = type(x)
    if t == "number" then return string.format("%.4f", x) end
    if t == "table" then return x.path or x.name or string.format("{%s,%s,%s}", tostring(x.r), tostring(x.g), tostring(x.b)) end
    return tostring(x)
end
local function logger(name)
    return function(_, ...)
        local a = { name }
        for i = 1, select("#", ...) do a[#a + 1] = logv((select(i, ...))) end
        LOG[#LOG + 1] = table.concat(a, " ")
    end
end
local function recorder(fixed)
    return setmetatable(fixed or {}, { __index = function(t, k)
        local f = function(...)
            local a = { k }
            for i = 1, select("#", ...) do
                local x = select(i, ...)
                if type(x) ~= "table" or x.name or x.r then a[#a + 1] = logv(x) end
            end
            LOG[#LOG + 1] = table.concat(a, " ")
        end
        rawset(t, k, f)
        return f
    end })
end

local function installGlobals()
    Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
    getTimestampMs = function() return clock end
    getText = function(k) return k end
    getTextOrNull = function() return nil end
    getGameSpeed = function() return 1 end
    getGameTime = function() return { getHour = function() return 10 end, getMinutes = function() return 8 end } end
    getPlayerScreenLeft, getPlayerScreenTop = function() return 0 end, function() return 0 end
    getPlayerScreenWidth, getPlayerScreenHeight = function() return 1920 end, function() return 1080 end
    getPlayerVehicleDashboard = nil
    getCell = function() return nil end
    getCore = function() return { getOptionTemperatureDisplayCelsius = function() return true end, getOptionClock24Hour = function() return true end } end
    instanceof = function() return true end
    isMouseButtonDown = function() return false end
    SandboxVars = {}
    UIFont = {}
    Texture = { getSharedTexture = function(path) return { path = path, isReady = function() return true end } end }
    ISUIHandler = nil
    ZeD_Panel = {}
    ZeD_Panel.__index = ZeD_Panel
    setmetatable(ZeD_Panel, { __index = function(_, k)
        if type(k) == "string" and k:sub(1, 4) == "draw" then return logger(k) end
        return nil
    end })
    function ZeD_Panel:derive() local c = {}; c.__index = c; return setmetatable(c, { __index = ZeD_Panel }) end
    function ZeD_Panel:new(x, y, w, h) return { _x = x, _y = y, _w = w, _h = h } end
    function ZeD_Panel:getX() return self._x end
    function ZeD_Panel:getY() return self._y end
    function ZeD_Panel:getWidth() return self._w end
    function ZeD_Panel:getHeight() return self._h end
    function ZeD_Panel:setX(v) self._x = v end
    function ZeD_Panel:setY(v) self._y = v end
    function ZeD_Panel:setWidth(v) self._w = v end
    function ZeD_Panel:setHeight(v) self._h = v end
    function ZeD_Panel:getMouseX() return -1 end
    function ZeD_Panel:getMouseY() return -1 end
    function ZeD_Panel:isMouseOver() return false end
    function ZeD_Panel:setVisible() end
    function ZeD_Panel:isVisible() return true end
    function ZeD_Panel:initialise() end
    function ZeD_Panel:addToUIManager() end
end

local function installZeD()
    ZeD = { _trGen = 0, ModSupport = nil }
    local defaults = {}
    ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
    ZeD.tr = function(key, ...)
        local s = defaults[key] or key
        for i = 1, select("#", ...) do s = string.gsub(s, "%%" .. i, (string.gsub(tostring((select(i, ...))), "%%", "%%%%"))) end
        return s
    end
    ZeD.upper, ZeD.textCase = string.upper, function(s) return s end
    ZeD.logOnce = function(key, msg) env.errors[#env.errors + 1] = tostring(key) .. ": " .. tostring(msg) end
    ZeD.Safe = { on = function() return false end, register = noop }
    ZeD.Settings = { dashSimple = function() return env.simple end, dashLampsOn = function() return env.lampsOn end }
    ZeD.RadioOps = { read = function() return nil end }
    local T = { scale = 1, fontF1 = "F1", fontF2 = "F2", fontF4 = "F4", fillBarH = 8, buttonH = 20, px = function(n) return n end }
    ZeD.T = setmetatable(T, { __index = function(t, k)
        local c = { r = 0.5, g = 0.5, b = 0.5, a = 1, name = k }
        rawset(t, k, c)
        return c
    end })
    ZeD.TM = { getFontHeight = function() return 10 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end }
    ZeD.Atoms = recorder({ mouseIn = function() return false end })
    ZeD.Molecules = recorder({ buttonW = function(s) return #tostring(s) * 6 + 20 end })
    ZeD.Surface = recorder()
end

local REAL = { ["ZeD/DashPx"] = true, ["ZeD/ZeD_PixelParts"] = true, ["ZeD/PixelFonts"] = true,   -- (PixelFontsExt: the game's wide chars)
               ["ZeD/ZeD_Plate"] = true }
local byteChar = string.char
string.char = function(...)     -- (the game's strings are wide; a wide char is one "?" here)
    local out = {}
    for i = 1, select("#", ...) do
        local c = select(i, ...)
        out[i] = c > 255 and "?" or byteChar(c)
    end
    return table.concat(out)
end
local loaded = {}
require = function(name)
    if REAL[name] and not loaded[name] then
        loaded[name] = true
        ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
        dofile(CLIENT .. name .. ".lua")
    end
end

-- a fresh game with this ZeD_Dashboard.lua (source text); withV: the file's ModSupport/VSKDash.lua too
local function boot(source, withV)
    loaded = {}
    VSK = nil
    ZeD_Dashboard = nil
    installGlobals()
    installZeD()
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    if withV then dofile(CLIENT .. "ZeD/ModSupport/VSKDash.lua") end
    local f, err = loadstring(source, "=ZeD_Dashboard")
    assert(f, err)
    f()
    return ZeD.Dashboard
end

-- the car
local Car = {}
Car.__index = Car
local function part(c) return { getCondition = function() return c end, getItemType = function() return nil end,
    getModData = function() return {} end, isContainer = function() return false end } end
local function tankPart(f) return { getCondition = function() return 100 end, getItemType = function() return nil end,
    isContainer = function() return true end, getContainerContentAmount = function() return f * 100 end,
    getContainerCapacity = function() return 100 end } end
function Car:isEngineRunning() return self.running or false end
function Car:isEngineStarted() return self.running or false end
function Car:getEngineState() return self.running and "Running" or "Idle" end
function Car:isKeysInIgnition() return self.keysIn or false end
function Car:isHotwired() return self.hotwired or false end
function Car:getCurrentSpeedKmHour() return self.kmh or 0 end
function Car:getEngineSpeed() return self.rpm or 0 end
function Car:getTransmissionNumberLetter() return self.gear or "1" end
function Car:getBatteryCharge() return self.charge or 0.8 end
function Car:getHeadlightsOn() return self.lights or false end
function Car:getHeadlightCanEmmitLight() return self.lights or false end
function Car:isRegulator() return self.cruise or false end
function Car:getRegulatorSpeed() return 50 end
function Car:hasLightbar() return false end
function Car:getId() return self.id or 7 end
function Car:getScriptName() return self.script end
function Car:getScript() local s = self.script; return { getCarModelName = function() return s end, getName = function() return s end } end
function Car:getMaxPassengers() return 2 end
function Car:isDriver() return self.passenger ~= true end
function Car:getModData() return self.md or {} end
function Car:getPartById(id)
    if id == "GasTank" then return tankPart(self.fuel or 0.6) end
    if id == "Engine" then return part(self.engine or 90) end
    if id == "Battery" then return part(self.battery or 90) end
    if id == "Heater" then return self.heater and part(self.heater) or nil end
    return nil
end
local function newCar(t) return setmetatable(t or {}, Car) end


function Car:isAnyDoorLocked() return false end
function Car:getKeyId() return 3 end
function Car:setKeysInIgnition(v) self.keysIn = v end
local f0 = assert(io.open(CLIENT .. "ZeD/ZeD_Dashboard.lua", "rb"))
local SOURCE = f0:read("*a")
f0:close()

-- the game's dashboard class and one player's dash; which functions are the game's own, by the file they say
local PRESSED, ORDERS, VISIBLE, SHUT = {}, {}, nil, 0
local FILE = {}
local function game(fn) FILE[fn] = "E:/PZ/media/lua/client/Vehicles/ISUI/ISVehicleDashboard.lua"; return fn end
local vd, chr, car
local HOOKS = {}
local hasKey = true
local MODS = {}
local GETTEXT = nil
local function start(withX, simple)
    HOOKS = {}
    env.simple = simple or false
    boot(SOURCE, true)
    Events = setmetatable({}, { __index = function(_, k)
        return { Add = function(f) HOOKS[k] = HOOKS[k] or {}; table.insert(HOOKS[k], f) end, Remove = noop }
    end })
    getFilenameOfClosure = function(fn) return FILE[fn] or "C:\\Steam\\workshop\\content\\108600\\1\\mods\\A\\media\\lua\\client\\A.lua" end
    getActivatedMods = function()
        return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
    end
    ISVehicleDashboard = {}
    for _, n in ipairs({ "onClickDoors", "onClickTrunk", "onClickHeadlights", "onClickKeys", "setVehicle", "onEnterVehicle" }) do
        local name = n
        ISVehicleDashboard[n] = game(function() PRESSED[#PRESSED + 1] = "game " .. name end)
    end
    ISVehicleMenu = { onToggleHeadlights = function() ORDERS[#ORDERS + 1] = "lights" end,
        onToggleTrunkLocked = function() ORDERS[#ORDERS + 1] = "trunk" end,
        onStartEngine = function() ORDERS[#ORDERS + 1] = "start" end, onShutOff = function() ORDERS[#ORDERS + 1] = "stop" end }
    ISVehiclePartMenu = { onLockDoors = function() ORDERS[#ORDERS + 1] = "doors" end }
    local pn0 = 0
    chr = { getVehicle = function() return car end, getPlayerNum = function() return pn0 end, isLocalPlayer = function() return true end,
        getInventory = function() return { haveThisKeyId = function() if hasKey then return true end; return nil end } end }
    vd = { playerNum = 0, character = chr, vis = true }
    function vd:isVisible() return self.vis end
    function vd:setVisible(v) self.vis = v end
    function vd:getAbsoluteX() return 684 end
    function vd:getAbsoluteY() return 959 end
    getPlayerVehicleDashboard = function() return vd end
    getSpecificPlayer = function() return chr end
    MileageExpansionAPI, LAWLYTPMS, ConceVehicleDash, SandboxVars = nil, nil, nil, {}
    ZeD.DashExtras = nil
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    if withX then dofile(CLIENT .. "ZeD/ZeD_DashExtras.lua") end
end
local function go() if ZeD.DashExtras then ZeD.DashExtras.setup() end end
local inst
local function drive(c)
    car = c
    vd.vehicle = c
    PRESSED, ORDERS = {}, {}
    inst = ZeD_Dashboard:new(0)
    inst.shown = true
    function inst:setVisible(v) self.shown = v end
    function inst:isVisible() return self.shown end
    function inst:getAbsoluteX() return self._x end
    function inst:getAbsoluteY() return self._y end
    inst.hist = {}
end
local function frame(ms)
    clock = clock + (ms or 100)
    LOG = {}
    inst:prerender()
    return LOG
end
local function drawn(word) for _, s in ipairs(LOG) do if s:find(word, 1, true) then return true end end return false end
local function keysOf(t)
    local out = {}
    for k, v in pairs(t or {}) do
        if type(v) == "number" or type(v) == "string" or type(v) == "boolean" then out[#out + 1] = k .. "=" .. tostring(v) end
    end
    table.sort(out)
    return table.concat(out, " ")
end
local realPrint = print
local SAID = {}
print = function(s)
    s = tostring(s)
    if s:find("^%[ZeD%] Dash extras") then SAID[#SAID + 1] = s elseif not s:find("^%[ZeD%]") then realPrint(s) end
end

-- NONE
local SCRIPTS = { "Base.CarLuxury", "Base.CarNormal", "Base.SportsCar", "Base.PickUpTruck", "Base.ModernCar", "Base.SmallCar",
    "Base.Van", "Base.CarTaxi", "Base.VanAmbulance", "Base.CarLightsPolice", "Base.SUV", "Base.OffRoad" }
local function sweep(withX)
    local out = {}
    for _, simple in ipairs({ false, true }) do
        clock = 1000000
        start(withX, simple)
        go()
        for _, s in ipairs(SCRIPTS) do
            for _, on in ipairs({ false, true }) do
                drive(newCar({ script = s, keysIn = on, running = on, rpm = 2000, kmh = on and 40 or 0 }))
                for _ = 1, 3 do
                    frame(137)
                    local st = inst._st
                    if st then st.modKey = nil end
                    out[#out + 1] = s .. tostring(on) .. "\n" .. keysOf(st) .. "\n" .. table.concat(LOG, "\n")
                end
            end
        end
    end
    return out
end
local a, b = sweep(false), sweep(true)
local differ = 0
for i = 1, #a do if a[i] ~= b[i] then differ = differ + 1 end end
check("NONE as without the file (" .. #a .. " frames)", #a == #b and #a > 100 and differ == 0, differ)
check("NONE nothing said", #SAID == 0, SAID[1])

-- OWN: a mod's own dash for its car
start(true); go()
ISVehicleDashboard.setVehicle = function() end        -- (a mod's: no game file)
go()
drive(newCar({ script = "Base.Copter" }))
vd.vehicle = nil
frame()
check("OWN first frame: nothing drawn, not gone yet", #LOG == 0 and inst.shown)
frame(150); frame(150)
check("OWN ZeD's dash goes away", inst.shown == false and #LOG == 0)
drive(newCar({ script = "Base.CarNormal" }))
frame(); frame(150); frame(150)
check("OWN any other car has ZeD's", inst.shown ~= false and #LOG > 0)
start(true); go()
drive(newCar({ script = "Base.CarNormal" }))
vd.vehicle = nil
frame(); frame(300)
check("OWN no mod in it: ZeD's dash stays though the game's has no car", inst.shown ~= false and #LOG > 0)
ConceVehicleDash = { registry = { ["Base.Scoot"] = {} } }
drive(newCar({ script = "Base.Scoot" }))
vd.vis = true
frame()
check("OWN a dressed game dash: it shows, ZeD's goes", inst.shown == false and vd.vis == true and #LOG == 0)
drive(newCar({ script = "Base.CarNormal" }))
frame()
check("OWN and not for another car", inst.shown ~= false and vd.vis == false)
for _, mark in ipairs({ "m3a1SkinActive", "k82Active", "sdkfz251SkinActive" }) do
    vd[mark], vd.vis = true, true
    frame()
    check("OWN the game dash marked as dressed (" .. mark .. "): it shows, ZeD's goes", inst.shown == false and vd.vis == true)
    vd[mark] = false
    drive(newCar({ script = "Base.CarNormal" }))
    frame()
    check("OWN and no longer (" .. mark .. ")", inst.shown ~= false and vd.vis == false)
end
-- (AnruisiTown's helicopter: the game's dash has the car, the mod's panel stands in its place)
start(true); go()
AnruisHUD = { panel = {} }
drive(newCar({ script = "Base.AnruisSky" }))
frame()
check("OWN a flight panel in the dash's place: ZeD's goes, the game's stays away", inst.shown == false and vd.vis == false and #LOG == 0)
drive(newCar({ script = "Base.AnruisM113" }))
frame()
check("OWN and not for its other vehicles", inst.shown ~= false and #LOG > 0)
AnruisHUD = nil

-- SWITCH
start(true); go()
drive(newCar({ script = "Base.CarNormal" }))
frame()
inst:_fire("lock"); inst:_fire("trunk"); inst:_fire("lights")
check("SWITCH no mod: ZeD's own", table.concat(ORDERS, ",") == "doors,trunk,lights" and #PRESSED == 0, table.concat(ORDERS, ","))
for _, n in ipairs({ "onClickDoors", "onClickTrunk", "onClickHeadlights", "onClickKeys" }) do
    ISVehicleDashboard[n] = function(self) PRESSED[#PRESSED + 1] = n .. tostring(self == vd) end
end
ORDERS = {}
inst:_fire("lock"); inst:_fire("trunk"); inst:_fire("lights")
check("SWITCH a mod's: its own function, with the game's dash", table.concat(PRESSED, ",") == "onClickDoorstrue,onClickTrunktrue,onClickHeadlightstrue" and #ORDERS == 0, table.concat(PRESSED, ","))
PRESSED = {}
frame(3000)
inst:_fire("ignition")
check("SWITCH with the key in the pocket the key switch is ZeD's", #PRESSED == 0)
car.keysIn = false
hasKey = false
frame(3000)
local live = false
for _, h in ipairs(inst._hit) do if h.id == "ignition" then live = h.enabled end end
check("SWITCH no key: the key switch is live", live == true)
inst:_fire("ignition")
check("SWITCH no key: the mod's start", PRESSED[1] == "onClickKeystrue", PRESSED[1])
hasKey = true
PRESSED, ORDERS = {}, {}
vd.vehicle = newCar({ script = "Base.Other" })
inst:_fire("lock")
check("SWITCH the game's dash on another car: ZeD's own", ORDERS[1] == "doors" and #PRESSED == 0)
vd.vehicle = car
ORDERS, SAID = {}, {}
ISVehicleDashboard.onClickDoors = function() error("their bug") end
inst:_fire("lock"); inst:_fire("lock")
check("SWITCH a mod's that throws: said once, then ZeD's own", #SAID == 1 and table.concat(ORDERS, ",") == "doors", #SAID .. " " .. table.concat(ORDERS, ","))
start(true); go()
hasKey = false
drive(newCar({ script = "Base.CarNormal" }))
frame()
for _, h in ipairs(inst._hit) do if h.id == "ignition" then live = h.enabled end end
check("SWITCH no mod, no key: a dead key switch, as ever", live == false)
hasKey = true

-- MAP
local NAV, navThrows = {}, false
local function navDraw(dash)
    NAV[#NAV + 1] = { x = dash:getAbsoluteX(), y = dash:getAbsoluteY(), w = dash.width, car = dash.vehicle, pn = dash.playerNum, at = #LOG }
    if navThrows then error("their bug") end
    if not dash.vehicle then return end
    dash._navKept = 7
    dash:drawTexture({ path = "navscreen" }, 10, -90, 1, 1, 1, 1)
end
local oldRequire = require
require = function(n) if n == "NavigatorRadio/MonitorRender" then return { draw = navDraw } end return oldRequire(n) end
MODS = { "\\Navigator" }
start(true); go()
check("MAP found", ZeD.DashExtras.nav ~= nil)
drive(newCar({ script = "Base.CarNormal" }))
frame(); frame()
local last = NAV[#NAV]
check("MAP drawn at ZeD's dash's place", last and last.x == inst._x and last.y == inst._y and last.w == inst._w and last.car == car and last.pn == 0, last and (last.x .. "," .. last.y))
check("MAP not the game's", last and last.y ~= 959)
check("MAP what the mod keeps stays on the game's dash", vd._navKept == 7)
check("MAP under the plate (drawn first)", LOG[1] and LOG[1]:find("navscreen", 1, true) ~= nil, LOG[1])
env.simple = true
frame(); frame()
check("MAP the simple strip too", drawn("navscreen"))
env.simple = false
vd.vehicle = nil
NAV = {}
ZeD.Dashboard._instances[0] = inst
car = nil
ZeD.Dashboard.hide(chr)
check("MAP out of the car: asked once more, with no car", #NAV == 1 and NAV[1].car == nil)
navThrows, NAV, SAID = true, {}, {}
drive(newCar({ script = "Base.CarNormal" }))
for _ = 1, 6 do frame() end
check("MAP three errors and no more, said once, the dash drawn", #NAV == 3 and #SAID == 1 and #LOG > 0, #NAV .. " " .. #SAID)
MODS = {}
require = oldRequire

-- MILES
start(true)
local KM = 1609.344
MileageExpansionAPI = { getVehicleOdometerValue = function() return KM end }
go()
drive(newCar({ script = "Base.CarNormal", keysIn = true, running = true }))
frame(); frame()
check("MILES the mod's, in miles", inst._st.odo and near(inst._st.odo, 1000), inst._st.odo)
check("MILES the trip is ZeD's own", inst._st.tripMiles == nil)
KM = 3218.688
frame(300)
check("MILES they move", near(inst._st.odo, 2000), inst._st.odo)
env.simple = true
frame(); frame()
check("MILES the simple strip too", near(inst._st.odo, 2000))
env.simple = false
ZeD.ModSupport.VSKDash.read = function() return { lamps = {}, list = {}, cells = {}, odoMiles = 55 } end
frame(300)
check("MILES the library's odometer comes first", near(inst._st.odo, 55), inst._st.odo)
ZeD.ModSupport.VSKDash.read = function() return nil end
MileageExpansionAPI.getVehicleOdometerValue = function() error("their bug") end
SAID = {}
frame(300); frame(300)
check("MILES an error: ZeD's own again", #SAID == 1 and not near(inst._st.odo, 2000))

-- TIRES
local TIRES = { 1, 1, 1, 1 }
local COND = 50
local function tireCar(t)
    local c = newCar(t)
    function c:getPartCount() return 5 end
    function c:getPartByIndex(i)
        if i == 0 then return { getCategory = function() return "door" end } end
        return { getCategory = function() return "tire" end, getCondition = function() return COND end,
            getContainerCapacity = function() return 40 end, getContainerContentAmount = function() return TIRES[i] * 40 end }
    end
    return c
end
start(true)
LAWLYTPMS = {}
SandboxVars = { LTPMS = { ThresholdOne = 0.75, ThresholdTwo = 0.5 } }
ISVehicleDashboard.getTPMSWhitelist = function(_, v) return v.script ~= "Base.CarTaxi" end
go()
drive(tireCar({ script = "Base.CarNormal", keysIn = true, running = true }))
frame()
check("TIRES all full: no lamp", inst._xs == nil)
TIRES[2] = 0.7
frame(1100)
local x = inst._xs and inst._xs[1]
check("TIRES a low one: on, the first limit", x and x.st.what == "on" and x.st.text == "< 75%", x and x.st.text)
local amber = ZeD.Px.color(ZeD.Dashboard.LAMP_COLOR.worn)
check("TIRES on the plate in amber", drawn(string.format("%.4f %.4f %.4f", amber.r, amber.g, amber.b)))
TIRES[3] = 0.4
frame(1100)
check("TIRES lower: the second limit", inst._xs and inst._xs[1].st.what == "warn" and inst._xs[1].st.text == "< 50%")
COND = 0
frame(1100)
check("TIRES a burst one", inst._xs and inst._xs[1].st.what == "error" and inst._xs[1].st.text == "0%")
env.simple = true
frame(); frame()
check("TIRES on the simple strip", drawn("TPMS: 0%"))
env.simple = false
car.keysIn, car.running = false, false
frame(1100)
check("TIRES the key out: no lamp", inst._xs == nil)
drive(tireCar({ script = "Base.CarTaxi", keysIn = true, running = true }))
frame(1100)
check("TIRES a car not on the mod's list: no lamp", inst._xs == nil)

-- LOCK
MODS = { "tsarslib" }
start(true); go()
local c = newCar({ script = "Base.CarNormal" })
local parts = Car.getPartById
function c:getPartById(id)
    if id == "TCLConfig" then return { getTable = function() return { disableDoorLocker = "1" } end } end
    return parts(self, id)
end
drive(c)
frame()
local lockLive = nil
for _, h in ipairs(inst._hit) do if h.id == "lock" then lockLive = h.enabled end end
check("LOCK no door locks: the switch is dead", lockLive == false, lockLive)
drive(newCar({ script = "Base.CarNormal" }))
frame()
for _, h in ipairs(inst._hit) do if h.id == "lock" then lockLive = h.enabled end end
check("LOCK any other car's works", lockLive == true, lockLive)

-- LAMPS
local function engLampOf() return inst._st.lampsOn, inst._st.engLamp end
local worn = { script = "Base.CarNormal", keysIn = true, running = true, engine = 40 }
MODS = {}
start(true); go(); drive(newCar(worn)); frame()
check("LAMPS no mod: as the setting says", inst._st.lampsOn == false)
MODS = { "\\ConditionOnDash" }
start(true); go(); drive(newCar(worn)); frame()
check("LAMPS the mod on: on, the worn engine's color", inst._st.lampsOn == true and inst._st.engLamp == ZeD.Dashboard.LAMP_COLOR.worn, inst._st.engLamp)
MODS = { "\\BB_CommonSense" }
start(true); SandboxVars = { CommonSense = { PartsHighlighter = false } }; go(); drive(newCar(worn)); frame()
check("LAMPS its option off: as the setting says", inst._st.lampsOn == false)
start(true); SandboxVars = { CommonSense = { PartsHighlighter = true } }; go(); drive(newCar(worn)); frame()
check("LAMPS its option on: on", inst._st.lampsOn == true)
MODS = {}

-- BEAMS
start(true); go()
local lit = { script = "Base.CarNormal", keysIn = true, running = true, lights = true }
drive(newCar(lit)); frame()
check("BEAMS no mod: the lamp's own color", inst._st.hiBeam == true)
local HIGH, beamThrows = false, false
NepHBO7 = { getModData = function() if beamThrows then error("their bug") end return { highBeamsOn = HIGH } end }
start(true); go(); drive(newCar(lit)); frame()
local low = ZeD.Dashboard.LAMP_COLOR.low
check("BEAMS low: green", low ~= nil and inst._st.hiBeam == low, inst._st.hiBeam)
local g = ZeD.Px.color(low or "#000000")
local green = string.format("%.4f %.4f %.4f", g.r, g.g, g.b)
check("BEAMS low: on the plate", drawn(green))
HIGH = true
frame()
check("BEAMS high: the lamp's own color", inst._st.hiBeam == true and not drawn(green))
HIGH = false
car.lights = false
frame()
check("BEAMS lights off: dark", inst._st.hiBeam == false)
car.lights = true
env.simple = true
frame(); frame()
check("BEAMS on the simple strip", inst._st.hiBeam == low and #LOG > 0)
env.simple = false
SAID, beamThrows = {}, true
frame(); frame()
check("BEAMS a mod that throws: said once, the lamp's own color", #SAID == 1 and inst._st.hiBeam == true, #SAID)
NepHBO7 = nil

check("no error out of the dash", #env.errors == 0, env.errors[1])
realPrint("dash_extras_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
