-- ZeDUI/tools/qa/seat_mod_keys_sim.lua  (1.2, Dec 10 2026): what a mod puts on the keys of the game's seat window, on
-- ZeD's seat picker, no game running. The key and button functions are cut out of the real ZeD_SeatChooser.lua.
--   NONE   with the game's own functions the numbers sit and Shift + a number gets out, and Y does nothing
--   MOD    a mod's function gets the keys: its own do what they do, the rest still sit, get out and close; Y is its
--   ERROR  a mod's error is caught, the key still works, and after three the mod is left out
-- Run from the repo root:  lua51 ZeDUI/tools/qa/seat_mod_keys_sim.lua
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local h = assert(io.open("42/media/lua/client/ZeD/ZeD_SeatChooser.lua", "rb"))
local src = h:read("*a"):gsub("\r\n", "\n"); h:close()
local a = src:find("\n%-%- What a mod puts on the keys") or src:find("\nfunction ZeD_SeatChooser:onKeyRelease")
local b = src:find("\nlocal function count%(self%)")

Keyboard = { KEY_1 = 2, KEY_LSHIFT = 42, KEY_RSHIFT = 54, KEY_LMENU = 56 }
Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3 }
local down = {}
function isKeyDown(k) return down[k] == true end
local theirs, logged = {}, 0
ZeD = { StepAside = { ownerOfFn = function(fn) return theirs[fn] and { id = "m" } or nil end } }
local say = print
print = function() logged = logged + 1 end
local said = {}
local car = { getScript = function() return {} end, getMaxPassengers = function() return 4 end }
local function fresh()
    ISVehicleSeatUI = { __index = nil }
    function ISVehicleSeatUI:onKeyRelease(key) self:useSeat(key - Keyboard.KEY_1) end
    function ISVehicleSeatUI:onJoypadDown(button) end
    ZeD_SeatChooser = {}
    assert(loadstring("local S = ...\n" .. src:sub(a, b), "SeatChooser keys"))({})
    local p = setmetatable({ vehicle = car, character = "me", playerNum = 0, joypadSeat = 3 }, { __index = ZeD_SeatChooser })
    function p:useSeat(s) said[#said + 1] = "sit " .. s end
    function p:exitSeat(s) said[#said + 1] = "out " .. s end
    function p:close() said[#said + 1] = "close" end
    said = {}
    return p
end
local function got() local s = table.concat(said, ","); said = {}; return s end

local p = fresh()
p:onKeyRelease(3); ok(got() == "sit 1", "NONE: 2 sits in the second seat")
down[42] = true; p:onKeyRelease(2); down[42] = nil; ok(got() == "out 0", "NONE: Shift + 1 gets out")
p:onKeyRelease(6); ok(got() == "", "NONE: past the last seat nothing")
p:onJoypadDown(3); ok(got() == "", "NONE: Y does nothing")
p:onJoypadDown(0); p:onJoypadDown(2); p:onJoypadDown(1); ok(got() == "sit 2,out 2,close", "NONE: A, X and B")

-- a mod that replaced the keys and wrapped the buttons
local function withMod()
    local q = fresh()
    function ISVehicleSeatUI:wind(n) said[#said + 1] = "wind " .. n .. " " .. self.character end
    function ISVehicleSeatUI:onKeyRelease(key)
        local n = key - Keyboard.KEY_1
        if isKeyDown(Keyboard.KEY_LMENU) then self:wind(n)
        elseif isKeyDown(Keyboard.KEY_LSHIFT) then self:exitSeat(n)
        elseif n < self.vehicle:getMaxPassengers() then self:useSeat(n)
        else said[#said + 1] = "trunk"; self:closeSelf() end
    end
    local old = ISVehicleSeatUI.onJoypadDown
    function ISVehicleSeatUI:onJoypadDown(button)
        old(self, button)
        if button == Joypad.YButton then said[#said + 1] = "trunk " .. self.joypadSeat end
    end
    theirs = { [ISVehicleSeatUI.onKeyRelease] = true, [ISVehicleSeatUI.onJoypadDown] = true }
    return q
end
p = withMod()
down[56] = true; p:onKeyRelease(3); down[56] = nil; ok(got() == "wind 1 me", "MOD: Alt + 2 is the mod's")
p:onKeyRelease(3); ok(got() == "sit 1", "MOD: 2 still sits")
down[42] = true; p:onKeyRelease(2); down[42] = nil; ok(got() == "out 0", "MOD: Shift + 1 still gets out")
p:onKeyRelease(6); ok(got() == "trunk,close", "MOD: past the last seat is the mod's, and it closes the picker")
p:onJoypadDown(3); ok(got() == "trunk 3", "MOD: Y is the mod's")
p:onJoypadDown(0); p:onJoypadDown(2); p:onJoypadDown(1); ok(got() == "sit 2,out 2,close", "MOD: A, X and B stay the picker's")

p = fresh()
local runs = 0
function ISVehicleSeatUI:onKeyRelease() runs = runs + 1; error("theirs") end
theirs = { [ISVehicleSeatUI.onKeyRelease] = true }
for _ = 1, 5 do p:onKeyRelease(3) end
ok(got() == "sit 1,sit 1,sit 1,sit 1,sit 1", "ERROR: the key still sits")
ok(runs == 3, "ERROR: left out after three", runs)
ok(logged == 1, "ERROR: said once", logged)

say("seat_mod_keys_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
