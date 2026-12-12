-- ZeD-UI/42/media/lua/client/ZeD/ZeD_DashExtras.lua
-- ============================================================================
-- WHAT OTHER MODS DO WITH THE GAME'S CAR DASHBOARD, on ZeD's - client.
-- (Dec 10 2026, 1.2: one file for many mods; ZeD_Dashboard.lua asks it.)
--
-- ZeD's dash stands in for the game's (ISVehicleDashboard), which stays hidden
-- and so never draws: what a mod draws on it, or does on a press of one of its
-- switches, is lost. What can be carried:
--   A car with a dash of its own (Scrap Copters' helicopters, Golf Cart,
--     PzDrones; Freedom Scooter and others by its maker; AnruisiTown's). The mod keeps the
--     game's dash from coming up for that car and shows its own, or dresses the
--     game's in its own plate. ZeD's dash stays away there, so theirs is the
--     only one up.
--   Switches (Trucksmith's army trucks, and any other). The door, trunk and
--     light switches go through the mod's own function where a mod has put one
--     in (ISVehicleDashboard.onClickDoors, onClickTrunk, onClickHeadlights), and
--     a key switch with no key to turn gives the mod's onClickKeys its turn (the
--     trucks start on a button).
--   Navigator's map screen. The mod's own drawing, on top of ZeD's dash as it
--     sat on top of the game's.
--   Mileage Expansion's miles: ZeD's odometer reads the mod's. (The trip stays
--     ZeD's, which ZeD's own stem zeroes.)
--   TPMS Indicator's tire lamp: the word on the dash's top edge, amber or red by
--     the mod's own two limits; a readout on the simple dash.
--   Tsar's Common Library: a vehicle it says has no door locks has no lock switch.
--   Condition On Dash and Common Sense, which show the engine's and battery's condition on
--     the game's lamps: ZeD's warning lamps, with their condition cards, are on.
--   Nepenthe's High Beams: the headlight lamp is green on low beam, blue on high.
--   Advanced Headlights (ImmersiveHeadlights): the same, from its own test (high beams on, or a flash for a moment).
--
-- Nothing is read until a game starts, and next to nothing without such a mod: a
-- function's file is looked up once. A mod that errs is said once in console.txt
-- and not asked again (three times for the map screen).
-- ============================================================================

ZeD = ZeD or {}
ZeD.DashExtras = ZeD.DashExtras or {}
local X = ZeD.DashExtras

local said = {}
local function warnOnce(what, err)
    if said[what] then return end
    said[what] = true
    print("[ZeD] Dash extras: " .. what .. ": " .. tostring(err))
end

-- ----------------------------------------------------------------------------
-- The game's dashboard functions: which of them a mod has put its own in for
-- ----------------------------------------------------------------------------
local HOME = "isui/isvehicledashboard.lua"
X._known = {}           -- [function] = true when it is a mod's (looked up once)
--- The dashboard's function by this name when a mod has put its own there, or nil.
function X.wrapped(name)
    local fn = ISVehicleDashboard and ISVehicleDashboard[name]
    if type(fn) ~= "function" then return nil end
    local mods = X._known[fn]
    if mods == nil then
        mods = false
        if getFilenameOfClosure then
            local ok, path = pcall(getFilenameOfClosure, fn)
            if ok and path then
                local p = string.lower((string.gsub(tostring(path), "\\", "/")))
                mods = string.find(p, HOME, 1, true) == nil
            end
        end
        X._known[fn] = mods
    end
    return mods and fn or nil
end

local function gameDash(pn) return getPlayerVehicleDashboard and getPlayerVehicleDashboard(pn or 0) or nil end

-- ----------------------------------------------------------------------------
-- A car with a dash of its own
-- ----------------------------------------------------------------------------
local WAIT_MS = 200     -- (a game dash with no car this long after the driver sat down was kept away by a mod)

-- a car whose maker dresses the game's dash (Freedom Scooter's shared file: its list, by the car's script; the M3A1
-- Halftrack's, Kubelwagen's and Sd.Kfz.251's maker marks the dash itself while that car has it)
local function dressed(vehicle, vd)
    if vd.m3a1SkinActive == true or vd.k82Active == true or vd.sdkfz251SkinActive == true then return true end
    local c = ConceVehicleDash
    if type(c) ~= "table" or type(c.registry) ~= "table" then return false end
    return c.registry[vehicle:getScriptName()] ~= nil
end

-- AnruisiTown's helicopter: its flight panel stands where the dash does, and the mod puts the game's dash away under it
-- (the panel is the first player's only).
local function flightPanel(inst, vehicle)
    local h = AnruisHUD
    if type(h) ~= "table" or h.panel == nil or (inst.playerNum or 0) ~= 0 then return false end
    return string.find(tostring(vehicle:getScriptName()), "AnruisSky", 1, true) ~= nil
end

--- For the driver: "theirs" while a mod has a dash of its own up for this car (ZeD's stays away), "wait" while it
--- cannot be told yet, else nil. vd: the game's dash for this player.
function X.ownDash(inst, vehicle, vd)
    if not vd then return nil end
    local okP, panel = pcall(flightPanel, inst, vehicle)
    if okP and panel then return "theirs" end
    if vd.vehicle ~= nil then
        inst._noDashAt = nil
        local ok, yes = pcall(dressed, vehicle, vd)
        if ok and yes and vd.vehicle == vehicle then
            if not vd:isVisible() then vd:setVisible(true) end
            return "theirs"
        end
        return nil
    end
    if not (X.wrapped("setVehicle") or X.wrapped("onEnterVehicle")) then return nil end
    local now = getTimestampMs()
    if not inst._noDashAt or inst._noDashCar ~= vehicle then inst._noDashAt, inst._noDashCar = now, vehicle end
    return (now - inst._noDashAt < WAIT_MS) and "wait" or "theirs"
end

-- ----------------------------------------------------------------------------
-- The switches
-- ----------------------------------------------------------------------------
X.failed = {}           -- [name] = true: a mod's switch that threw is left alone, and ZeD's own works
--- Press the game dashboard's switch `name` (onClickDoors...) when a mod has put its own there. True when it did it.
function X.press(name, chr, vehicle)
    if X.failed[name] then return false end
    local fn = X.wrapped(name)
    local vd = fn and gameDash(chr:getPlayerNum()) or nil
    if not vd or vd.vehicle ~= vehicle or vd.character ~= chr then return false end
    local ok, err = pcall(fn, vd)
    if not ok then
        X.failed[name] = true
        warnOnce(name, err)
    end
    return true         -- (done or half done: ZeD's own press on top would undo it)
end

-- ----------------------------------------------------------------------------
-- This frame's readings (ZeD_Dashboard:prerender, the driver's)
-- ----------------------------------------------------------------------------
local KM_PER_MILE = 1.609344
local MILES_MS = 250
local LOCK_MS = 1000

local function miles(inst, st, vehicle)
    local pub = st.pub
    -- (Vehicle Kit Library's odometer comes first; its table is kept between polls, so ours is told from its)
    if pub and pub.odoMiles and pub ~= inst._xMilesIn then return end
    local now = getTimestampMs()
    if inst._xMilesCar ~= vehicle or not inst._xMilesAt or now - inst._xMilesAt >= MILES_MS then
        inst._xMilesCar, inst._xMilesAt = vehicle, now
        local km = tonumber(MileageExpansionAPI.getVehicleOdometerValue(vehicle))
        inst._xMiles = km and km >= 0 and km / KM_PER_MILE or nil
    end
    if not inst._xMiles then return end
    if not pub then
        pub = inst._xPub or { lamps = {}, list = {}, cells = {} }
        inst._xPub, st.pub = pub, pub
    end
    pub.odoMiles, inst._xMilesIn = inst._xMiles, pub
end

-- (the library's word for a vehicle with no doors to lock, on a part of its own)
local function noLock(inst, vehicle)
    local now = getTimestampMs()
    if inst._xLockCar ~= vehicle or not inst._xLockAt or now - inst._xLockAt >= LOCK_MS then
        inst._xLockCar, inst._xLockAt = vehicle, now
        local part = vehicle:getPartById("TCLConfig")
        local t = part and part:getTable("TCLConfig") or nil
        inst._xNoLock = t ~= nil and t.disableDoorLocker == "1"
    end
    return inst._xNoLock
end

-- Advanced Headlights (ImmersiveHeadlights, 1.2, Dec 12 2026): high beams on, a flash for a moment, or Nepenthe's
-- high beams under its care: its own test on the game's dash (ISVehicleDashboard.prerender turns the lamp blue)
local function ihHigh(vehicle)
    local IH = ImmersiveHeadlights
    if IH.isHigh(vehicle) then return true end
    local C, id = IH.cl, vehicle:getId()
    local f = C and C.flashUntil and C.flashUntil[id]
    if f and f > getTimestampMs() then return true end
    local car = C and C.cars and C.cars[id]
    return car ~= nil and car.nepHigh == true
end

function X.frame(inst, st, vehicle)
    st.modKey = X.wrapped("onClickKeys") ~= nil and not X.failed.onClickKeys
    if X.milesOn then
        local ok, err = pcall(miles, inst, st, vehicle)
        if not ok then X.milesOn = false; warnOnce("Mileage Expansion", err) end
    end
    if X.lockOn then
        local ok, r = pcall(noLock, inst, vehicle)
        if ok then st.noLock = r else X.lockOn = false; warnOnce("Tsar's Common Library", r) end
    end
    if X.beamsOn then
        local ok, md = pcall(NepHBO7.getModData, vehicle)
        if ok then st.lowBeam = not (type(md) == "table" and md.highBeamsOn)
        else X.beamsOn, st.lowBeam = false, nil; warnOnce("Nepenthe's High Beams", md) end
    end
    if X.ihOn then
        local ok, hi = pcall(ihHigh, vehicle)
        if ok then st.lowBeam = not hi
        else X.ihOn, st.lowBeam = false, nil; warnOnce("Advanced Headlights", hi) end
    end
end

-- ----------------------------------------------------------------------------
-- Navigator's map screen: the mod's own drawing, with ZeD's dash's place and width in place of the game's. The
-- stand-in is the game's dash for everything else, so what the mod keeps there, it finds there.
-- ----------------------------------------------------------------------------
local FAILS = 3
local function standIn(inst, vd)
    local s = inst._xStand
    if s and inst._xStandOf == vd then return s end
    local own = {
        getAbsoluteX = function() return inst:getAbsoluteX() end,
        getAbsoluteY = function() return inst:getAbsoluteY() end,
        getX = function() return inst:getX() end,
        getY = function() return inst:getY() end,
        getWidth = function() return inst:getWidth() end,
        drawTexture = function(_, ...) return inst:drawTexture(...) end,
        setStencilRect = function(_, ...) return inst:setStencilRect(...) end,
        clearStencilRect = function() return inst:clearStencilRect() end,
    }
    s = setmetatable({}, {
        __index = function(_, k)
            if k == "width" then return inst:getWidth() end
            return own[k] or vd[k]
        end,
        __newindex = function(_, k, v) vd[k] = v end,
    })
    inst._xStand, inst._xStandOf = s, vd
    return s
end

--- Draw what a mod draws on top of the dash; also when ZeD's dash goes away, so the mod puts it away too.
function X.draw(inst)
    local nav = X.nav
    if not nav then return end
    local vd = gameDash(inst.playerNum)
    if not vd then return end
    local ok, err = pcall(nav.draw, standIn(inst, vd))
    if not ok then
        warnOnce("Navigator", err)
        X.navFails = (X.navFails or 0) + 1
        if X.navFails >= FAILS then X.nav = nil end
        -- (it may have stopped with its clip on)
        pcall(inst.clearStencilRect, inst)
    end
end

-- ----------------------------------------------------------------------------
-- TPMS Indicator: the tire lamp, by the mod's rule (its two limits, the cars it is for)
-- ----------------------------------------------------------------------------
local TIRE_MS = 1000
local LAMP = "TPMS"     -- (the mod's own word for it)
local tires = {}        -- [player] = { vehicle, at, st }

-- "error" (a tire gone), "warn", "on" or nil, and the limit passed as a share
local function tireState(vd, vehicle)
    if not ISVehicleDashboard.getTPMSWhitelist(vd, vehicle) then return nil end
    local one, two = SandboxVars.LTPMS.ThresholdOne or 0, SandboxVars.LTPMS.ThresholdTwo or 0
    local least = 1
    for i = 0, vehicle:getPartCount() - 1 do
        local p = vehicle:getPartByIndex(i)
        if p and p:getCategory() == "tire" then
            if p:getCondition() <= 0 then return "error", 0 end
            local cap = p:getContainerCapacity() or 0
            if cap > 0 then least = math.min(least, p:getContainerContentAmount() / cap) end
        end
    end
    if least > one then return nil end
    if least > two then return "on", one end
    return "warn", two
end

function X.tireState(chr, vehicle, driver)
    if not driver then return nil end
    if not (vehicle:isEngineRunning() or vehicle:isKeysInIgnition()) then return nil end
    local pn = chr:getPlayerNum()
    local t = tires[pn]
    if not t then t = {}; tires[pn] = t end
    local now = getTimestampMs()
    if t.vehicle ~= vehicle or not t.at or now - t.at >= TIRE_MS then
        t.vehicle, t.at, t.st = vehicle, now, nil
        local vd = gameDash(pn)
        local what, share = nil, nil
        if vd then what, share = tireState(vd, vehicle) end
        if what then t.st = { what = what, text = (what == "error" and "" or "< ") .. tostring(math.floor(share * 100)) .. "%" } end
    end
    return t.st
end
function X.tireCell(st) return LAMP, st.text end
function X.tireMark(cv, x, y, ink, shadow, st)
    local P, C = ZeD.Px, ZeD.Dashboard.LAMP_COLOR
    -- (a slow leak holds steady; worse blinks, as the mod's lamp)
    local half = math.floor(getTimestampMs() / (ZeD.Dashboard.BLINK_MS or 500))
    if st.what ~= "on" and half - 2 * math.floor(half / 2) == 1 then return P.textWidth(LAMP, "35", 1) end
    return P.text(cv, LAMP, x, y, P.color(st.what == "error" and C.poor or C.worn), "35", 1, "l", nil, shadow)
end

-- ----------------------------------------------------------------------------
-- Set up at each game start: every mod's file has run by then
-- ----------------------------------------------------------------------------
local function modOn(id)
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if (string.gsub(tostring(list:get(i)), "^\\", "")) == id then return true end
    end
    return false
end

function X.setup()
    X._known, X.failed, tires = {}, {}, {}
    X.nav, X.navFails = nil, 0
    X.milesOn = type(MileageExpansionAPI) == "table" and type(MileageExpansionAPI.getVehicleOdometerValue) == "function"
    X.lockOn = modOn("tsarslib")
    X.beamsOn = type(NepHBO7) == "table" and type(NepHBO7.getModData) == "function"
    X.ihOn = type(ImmersiveHeadlights) == "table" and type(ImmersiveHeadlights.isHigh) == "function"
    local cs = type(SandboxVars) == "table" and SandboxVars.CommonSense or nil
    X.lamps = modOn("ConditionOnDash")
        or (type(cs) == "table" and cs.PartsHighlighter == true and (modOn("BB_CommonSense") or modOn("BB_CommonSenseRoy")))
    if modOn("Navigator") then
        local ok, m = pcall(require, "NavigatorRadio/MonitorRender")
        if ok and type(m) == "table" and type(m.draw) == "function" then X.nav = m
        else warnOnce("Navigator", "its map screen was not found") end
    end
    if type(LAWLYTPMS) == "table" and type(SandboxVars) == "table" and type(SandboxVars.LTPMS) == "table"
        and ISVehicleDashboard and type(ISVehicleDashboard.getTPMSWhitelist) == "function"
        and ZeD.Dashboard and ZeD.Dashboard.addExtra then
        ZeD.Dashboard.addExtra("LAWLYTPMS", { state = X.tireState, cell = X.tireCell, mark = X.tireMark })
    end
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(X.setup) end

return X
