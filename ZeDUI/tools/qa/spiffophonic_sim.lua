-- ZeDUI/tools/qa/spiffophonic_sim.lua  (1.2, Dec 12 2026, Build): Spiffophonic Sound's button sounds on ZeD's radios
-- (ModSupport/SpiffophonicSoundB42.lua, O.listen in ZeD_RadioOps.lua), no game running.
-- The real ZeD_RadioOps.lua and RtvFace.lua's keys; the mod and the game's radio window modules are stand-ins here,
-- written to their shape (the sound first, then the game's own work behind doWalkTo).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/spiffophonic_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]spiffophonic_sim%.lua$", "")
local DIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, d)
    checks = checks + 1
    if not ok then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local PRINTED = {}
print = function(s) PRINTED[#PRINTED + 1] = tostring(s) end
local function noop() end
local ANY = setmetatable({}, { __index = function() return noop end })
function require() end
local ACTIVE = {}
function getActivatedMods() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
function instanceof(v, c) return type(v) == "table" and v.class == c end
function getTimestampMs() return 1000 end
function getText(k) return k end
getTextOrNull = getText
Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
local SOUNDS, QUEUE, RAN = {}, {}, {}
function getSoundManager() return { playUISound = function(_, s) SOUNDS[#SOUNDS + 1] = s end } end
ISTimedActionQueue = { add = function(a) QUEUE[#QUEUE + 1] = a end }
local FETCH = 0
ISInventoryPaneContextMenu = { transferIfNeeded = function() FETCH = FETCH + 1 end }
luautils = { walkAdj = function() return true end }
ISRadioAction = {}
ISRadioAction.__index = ISRadioAction
function ISRadioAction:new(mode, chr, dev, arg) return setmetatable({ mode = mode, device = dev, deviceData = dev:getDeviceData(), arg = arg }, ISRadioAction) end
for _, m in ipairs({ "ToggleOnOff", "TogglePlayMedia", "MuteVolume", "UnMuteVolume", "SetVolume" }) do
    ISRadioAction["isValid" .. m] = function() return true end
    ISRadioAction["perform" .. m] = function(a)
        RAN[#RAN + 1] = m
        if m == "ToggleOnOff" then a.deviceData.on = not a.deviceData.on end
        if m == "TogglePlayMedia" then a.deviceData.playing = not a.deviceData.playing end
    end
end
ISDeviceBatteryAction = { new = function(_, c, r, i) return { battery = true, out = r } end, getDeviceDataParameter = function() return 1 end }
ISDeviceMediaAction = { new = function(_, c, r, i) return { media = true, out = r } end }

-- the game's window modules: each asks doWalkTo (or the remote) before it queues anything
local function queued(kind) return function(self) if self.deviceData:canPlayerRemoteInteract(self.player) or self:doWalkTo() then ISTimedActionQueue.add({ game = kind }) end end end
RWMPower = { toggleOnOff = queued("power"), removeBattery = function(self) if self:doWalkTo() then ISTimedActionQueue.add({ game = 1 }) end end, addBattery = function(self, l) for _ in ipairs(l) do ISTimedActionQueue.add({ game = 1 }) end end }
RWMGridPower = { toggleOnOff = queued("grid") }
RWMMedia = { togglePlayMedia = queued("play"), removeMedia = function(self) if self:doWalkTo() then ISTimedActionQueue.add({ game = 1 }) end end,
    addMediaAux = function(self, item)
        if item:getWorldItem() and not luautils.walkAdj() then return end
        ISInventoryPaneContextMenu.transferIfNeeded(self.player, item)
        if self:doWalkTo() then ISTimedActionQueue.add({ game = 1 }) end
    end }
RWMVolume = { addHeadphone = function(self, l) for _ in ipairs(l) do ISTimedActionQueue.add({ game = 1 }) end end, removeHeadphone = function(self) if self:doWalkTo() then ISTimedActionQueue.add({ game = 1 }) end end,
    onSpeakerButton = function(self, m) queued("mute")(self); self.volumeBar:setEnableControls(not m) end }

-- the mod, as a stand-in of its shape: a sound by the set's name and kind, then the game's own function, put in as the
-- game starts
local function modLoads()
    local old = { p = RWMPower.toggleOnOff, m = RWMMedia.togglePlayMedia, s = RWMVolume.onSpeakerButton, ai = RWMMedia.addMediaAux,
        ro = RWMMedia.removeMedia, ab = RWMPower.addBattery, rb = RWMPower.removeBattery, ah = RWMVolume.addHeadphone, rh = RWMVolume.removeHeadphone }
    local KIND = { ["ValuTech Radio"] = "Radio", ["ValuTech TV"] = "ValuTechTV" }
    local function dev(w, verb)
        local k = KIND[w.deviceData:getDeviceName()]
        if k then w.player:getEmitter():playSound("SSsfx_" .. verb .. (w.deviceType == "VehiclePart" and "Vehicle" or "") .. k) end
    end
    local function disc(w, verb)
        local t = w.deviceData:getMediaType()
        local n = t == 0 and (w.deviceType == "VehiclePart" and "CDVehicle" or "CD") or (t == 1 and "VHS") or nil
        if n then w.player:getEmitter():playSound("SSsfx_" .. verb .. n) end
    end
    function RWMPower.toggleOnOff(w) dev(w, w.deviceData:getIsTurnedOn() and "TurnOff" or "TurnOn"); old.p(w) end
    function RWMMedia.togglePlayMedia(w) dev(w, w.deviceData:isPlayingMedia() and "Stop" or "Play"); old.m(w) end
    function RWMVolume.onSpeakerButton(w, m) dev(w, m and "Mute" or "Unmute"); old.s(w, m) end
    function RWMMedia.addMediaAux(w, it) disc(w, "Insert"); old.ai(w, it) end
    function RWMMedia.removeMedia(w) disc(w, "Remove"); old.ro(w) end
    function RWMPower.addBattery(w, l) w.player:getEmitter():playSound("SSsfx_InsertBattery"); old.ab(w, l) end
    function RWMPower.removeBattery(w) w.player:getEmitter():playSound("SSsfx_RemoveBattery"); old.rb(w) end
    function RWMVolume.addHeadphone(w, l) old.ah(w, l); getSoundManager():playUISound("SSsfx_InsertHeadphones") end
    function RWMVolume.removeHeadphone(w) old.rh(w); getSoundManager():playUISound("SSsfx_RemoveHeadphones") end
end

local function radio(class, name, mt)
    local dd = { on = false, playing = false, media = false, vol = 0.5 }
    function dd:getDeviceName() return name end
    function dd:getIsTurnedOn() return self.on end
    function dd:isPlayingMedia() return self.playing end
    function dd:StopPlayMedia() self.playing = false end
    function dd:getMediaType() return mt end
    function dd:getMediaIndex() return 1 end
    function dd:hasMedia() return self.media end
    function dd:getDeviceVolume() return self.vol end
    function dd:canBePoweredHere() return true end
    function dd:getIsBatteryPowered() return true end
    function dd:getPower() return 1 end
    function dd:canPlayerRemoteInteract() return true end
    return { class = class, dd = dd, getDeviceData = function(s) return s.dd end, getId = function() return 5 end, getVehicle = function() return nil end, getSquare = function() return nil end }
end
local chr = { getEmitter = function() return { playSound = function(_, s) SOUNDS[#SOUNDS + 1] = s end } end, getInventory = function() return { getItems = function() return nil end } end }

ZeD = { T = ANY, tr = function(k) return k end, trDefaults = noop, Atoms = ANY, logOnce = function() error("a mod's error went to ZeD.logOnce (safe mode)") end }
assert(loadfile(DIR .. "ZeD_RadioOps.lua"))()
local O = ZeD.RadioOps
O.poweredHere = function() return true end
O.reach = function() return "now" end
local function load() assert(loadfile(DIR .. "ModSupport/SpiffophonicSoundB42.lua"))() end
local function clear() SOUNDS, QUEUE, RAN, FETCH = {}, {}, {}, 0 end
local function one(name, sound, work)
    check(name .. ": its sound, once", #SOUNDS == 1 and SOUNDS[1] == sound, table.concat(SOUNDS, ","))
    check(name .. ": done once, by ZeD", #RAN + #QUEUE == work and (not QUEUE[1] or QUEUE[1].game == nil), #RAN + #QUEUE)
    clear()
end

load()
check("without the mod: nothing listens", next(O.ears) == nil)
ACTIVE = { "\\SpiffophonicSoundB42" }
load()
check("with it on: one ear", O.ears.SpiffophonicSoundB42 ~= nil)
local r = radio("InventoryItem", "ValuTech Radio", 0)
clear(); O.power(chr, r)
check("the mod not yet in (its start has not run): silent, the set turns on", #SOUNDS == 0 and r.dd.on == true and #QUEUE == 0)
modLoads()

clear(); O.power(chr, r); one("off", "SSsfx_TurnOffRadio", 1)
O.power(chr, r); one("on", "SSsfx_TurnOnRadio", 1)
O.playStop(chr, r); one("play", "SSsfx_PlayRadio", 1)
O.mute(chr, r); one("mute", "SSsfx_MuteRadio", 1)
r.dd.vol = 0
O.mute(chr, r); one("unmute", "SSsfx_UnmuteRadio", 1)
O.volStep(chr, r, 1)
check("the volume has none", #SOUNDS == 0)
local car = radio("VehiclePart", "ValuTech Radio", 0)
clear(); O.power(chr, car); one("a car's", "SSsfx_TurnOnVehicleRadio", 1)
O.insert(chr, car, { disc = true })
check("a disc is fetched once", FETCH == 1, FETCH)
one("a disc into a car", "SSsfx_InsertCDVehicle", 1)
car.dd.media = true
O.eject(chr, car); one("out of it", "SSsfx_RemoveCDVehicle", 1)
check("the game's fetch is back", ISInventoryPaneContextMenu.transferIfNeeded(1, 2) == nil and FETCH == 1)
clear()
for what, sound in pairs({ batteryIn = "SSsfx_InsertBattery", batteryOut = "SSsfx_RemoveBattery", phonesIn = "SSsfx_InsertHeadphones", phonesOut = "SSsfx_RemoveHeadphones" }) do
    O.heard(what, chr, r); one(what, sound, 0)
end
local tv = radio("IsoObject", "ValuTech TV", 1)
O.heard("mediaIn", chr, tv); one("a tape into a TV", "SSsfx_InsertVHS", 0)
O.power(chr, tv); one("a TV with the remote in hand", "SSsfx_TurnOnValuTechTV", 1)
local odd = radio("InventoryItem", "Some Mod's Radio", 0)
O.power(chr, odd)
check("a set the mod does not know: silent, and works", #SOUNDS == 0 and odd.dd.on == true)
clear()
RWMPower.toggleOnOff = function() error("broken") end
O.power(chr, r); O.power(chr, r)
local n = 0
for _, p in ipairs(PRINTED) do if p:find("broken", 1, true) then n = n + 1 end end
check("the mod's error: said once, the set still works", n == 1 and #RAN == 2, n .. " " .. #RAN)
-- every button of ZeD's radio faces goes through an ear
local f = assert(io.open(DIR .. "RtvFace.lua", "rb")); local src = f:read("*a"); f:close()
for _, w in ipairs({ "batteryIn", "batteryOut", "mediaIn", "mediaOut", "phonesIn", "phonesOut" }) do check("RtvFace says " .. w, src:find('"' .. w .. '"', 1, true) ~= nil) end

io.write("spiffophonic_sim: " .. checks .. " checks, " .. failed .. " failed\n")
os.exit(failed == 0 and 0 or 1)
