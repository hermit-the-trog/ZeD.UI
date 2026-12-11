-- ZeDUI/tools/qa/viewpoint_sim.lua  (1.2, Dec 11 2026): Project Viewpoint gives the mouse back over ZeD's windows
-- (ModSupport/Viewpoint.lua), no game running. Viewpoint's own test is stood in for: its jar's GamePopups looks over
-- the screen's list for a shown window whose class name (Type, up the class chain) is on its list.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/viewpoint_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

-- Viewpoint 0.1.7's list (viewpoint.interact.GamePopups.TYPES, read with javap)
local TYPES = {}
for _, n in ipairs({ "ISRadialMenu", "ISModalDialog", "ISModalRichText", "ISTextBox", "ISAlarmClockDialog", "ISDigitalCode",
                     "ISVehicleSeatUI", "ISContextMenu", "ISOvenUI", "ISMicrowaveUI", "ISBBQInfoWindow",
                     "ISCampingInfoWindow", "ISGeneratorInfoWindow", "ISFluidInfoUI", "ISFluidTransferUI",
                     "ISBaseEntityWindow", "ISHandcraftWindow", "ISRadioWindow", "ISVehicleMechanics", "ISVehicleACUI",
                     "ISLightbarUI", "ISFarmingWindow", "ISAnimalUI", "ISHutchUI", "ISFeedingTroughUI", "ISButcherHookUI",
                     "ISAnimalTracksUI", "ISAnimalGenomeUI", "ISTradingUI", "ISWorldMap", "ISMap", "ISGarmentUI",
                     "ISMakeUpUI", "ISLiteratureUI", "ISExtendedPlacementUI", "ISSleepDialog", "ISBombTimerDialog",
                     "ISCharacterInfoWindow" }) do TYPES[n] = true end

local UI = {}           -- the screen's list: stand-ins for the Java elements
local function jel(t) return { t = t, vis = true, isVisible = function(s) return s.vis end, getTable = function(s) return s.t end } end
local function drop(j) for i = #UI, 1, -1 do if UI[i] == j then table.remove(UI, i) end end end

-- GamePopups.up(): a shown element whose table, or a class above it, has a Type on the list (rawget, 16 deep)
local function vpUp()
    for _, j in ipairs(UI) do
        if j.vis then
            local t, n = j:getTable(), 0
            while t ~= nil and n < 16 do
                local ty = rawget(t, "Type")
                if type(ty) == "string" and TYPES[ty] then return true end
                t, n = getmetatable(t), n + 1
            end
        end
    end
    return false
end

local NOW, TICKS
local function fresh(active, javaOn)
    PRINTED, UI, NOW, TICKS = {}, {}, 1000, {}
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getTimestampMs = function() return NOW end
    Events = { OnTick = { Add = function(f) TICKS[#TICKS + 1] = f end } }
    UIManager = { getUI = function() return jlist(UI) end }
    ISBaseObject = {}
    ISBaseObject.__index = ISBaseObject
    function ISBaseObject:derive(ty) local o = {}; setmetatable(o, self); self.__index = self; o.Type = ty; return o end
    ISUIElement = ISBaseObject:derive("ISUIElement")
    function ISUIElement:new(x, y, w, h)
        local o = {}; setmetatable(o, self); self.__index = self
        o.x, o.y, o.width, o.height = x, y, w, h
        return o
    end
    function ISUIElement:addToUIManager() self.javaObject = self.javaObject or jel(self); drop(self.javaObject); UI[#UI + 1] = self.javaObject end
    function ISUIElement:removeFromUIManager() if self.javaObject then drop(self.javaObject) end end
    function ISUIElement:setVisible(v) self.javaObject.vis = v end
    ISPanel = ISUIElement:derive("ISPanel")
    ZeD_Window = ISPanel:derive("ZeD_Window")
    ZeD_Prompt = ZeD_Window:derive("ZeD_Prompt")
    ZeD_ChatWindow = ZeD_Window:derive("ZeD_ChatWindow")
    ZeD = {}
    Viewpoint = javaOn ~= false and { Loot = {} } or nil
    assert(loadfile(ROOT .. "ModSupport/Viewpoint.lua"))()
end
local function tick(ms) NOW = NOW + (ms or 200); for _, f in ipairs(TICKS) do f() end end
local function open(cls) local w = cls:new(10, 10, 400, 300); w:addToUIManager(); return w end

-- without the mod: nothing is added
fresh({ "ZeD_UI" })
ok(ZeD.Viewpoint == nil and #TICKS == 0, "no mod: nothing runs")

-- with it: no ZeD window, no marker
fresh({ "ZeD_UI", "\\Viewpoint" })
ok(#TICKS == 1, "one tick handler")
tick()
ok(#UI == 0 and not vpUp(), "nothing open: the camera keeps the mouse")

-- the Character window opens: Viewpoint sees a window from its list
local charWin = open(ZeD_Window)
ok(not vpUp(), "a ZeD window alone is not on Viewpoint's list (the loss)")
tick()
ok(vpUp(), "with ZeD's window open Viewpoint gives the mouse back")
local m = ZeD.Viewpoint and ZeD.Viewpoint.Marker
local mk
for _, j in ipairs(UI) do if getmetatable(j.t) == m then mk = j.t end end
ok(mk ~= nil and mk.width == 0 and mk.height == 0, "the marker has no size")
ok(mk and mk.render == nil and mk.prerender == nil, "the marker draws nothing")

-- read ten times a second, not every tick
charWin:removeFromUIManager()
tick(50)
ok(vpUp(), "within a tenth of a second: as it was")
tick(100)
ok(not vpUp() and #UI == 0, "the last window closed: the mouse goes back to the camera")

-- a hidden window, a prompt, the chat
local hidden = open(ZeD_Window)
hidden:setVisible(false)
tick()
ok(not vpUp(), "a hidden ZeD window does not count")
hidden:removeFromUIManager()
local chat = open(ZeD_ChatWindow)
tick()
ok(not vpUp(), "ZeD's chat does not count (the game's chat is not on the list)")
local prompt = open(ZeD_Prompt)
tick()
ok(vpUp(), "a ZeD prompt counts")
prompt:removeFromUIManager()
chat:removeFromUIManager()
tick()
ok(not vpUp(), "and closes again")

-- Viewpoint's Java not running (no ZombieBuddy): nothing is put up
fresh({ "ZeD_UI", "Viewpoint" }, false)
open(ZeD_Window)
tick()
ok(#UI == 1, "no Viewpoint Java: no marker")

-- an error: said once; after three the marker is left down for the session
fresh({ "ZeD_UI", "Viewpoint" })
open(ZeD_Window)
tick()
ok(vpUp(), "up before the errors")
local getUI = UIManager.getUI
UIManager.getUI = function() error("boom") end
for _ = 1, 5 do tick() end
UIManager.getUI = getUI
local said = 0
for _, l in ipairs(PRINTED) do if l:find("[ZeD] Viewpoint: ", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)
tick()
ok(not vpUp(), "after three errors the marker is down and stays down")

print = realPrint
print(string.format("viewpoint_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
