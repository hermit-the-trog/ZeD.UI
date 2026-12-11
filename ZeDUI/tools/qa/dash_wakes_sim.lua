-- ZeDUI/tools/qa/dash_wakes_sim.lua  (Dec 11 2026, 1.2 extras #10): a faded HUD comes back up when the car needs a
-- look (what Minimal Car Dashboard adds). The real D.alerts of ZeD_Dashboard.lua runs on a stub of ZeD.HudFade with
-- the dash's own readings (st) frame after frame. It checks:
--   EACH   the fuel going under 15% with the power on, the battery flat with the key on, the engine stopping, the
--          engine under 30% and a hit that takes a tenth off it each wake the driver's HUD, by his player number
--   ONCE   each wakes as it starts, not every frame it lasts; it wakes again only after it has cleared
--   QUIET  normal driving, a full tank with the key out, a slow wear of the engine wake nothing; another car starts
--          afresh (no stall from the last one)
--   WIRE   the dash asks every frame it draws for the driver, after its readings are derived
-- Run from the repo root:  lua51 ZeDUI/tools/qa/dash_wakes_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]dash_wakes_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_Dashboard.lua", "rb"); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local wa = src:find("local function hudWake(pn, why)", 1, true)
local wb = wa and src:find("\nend\n", wa, true)
local aa = src:find("D.ALERT_FUEL, D.ALERT_ENGINE, D.ALERT_HIT", 1, true)
local ab = aa and src:find("\nend\n", src:find("function D.alerts", aa, true) or aa, true)
check("the pieces are found", wa and wb and aa and ab)
if not (wa and wb and aa and ab) then print("dash_wakes_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end

local WOKE = {}
ZeD = { HudFade = { wake = function(pn, why) WOKE[#WOKE + 1] = { pn = pn, why = why } end } }
local D = {}
local fn = assert(loadstring("local D = ...\n" .. src:sub(wa, wb + 4) .. src:sub(aa, ab + 4)))
fn(D)

local carA, carB = {}, {}
local dash = { playerNum = 1 }
-- one frame of the dash's readings: running, key in, power, fuel 0..1, battery 0..1, engine condition
local function frame(car, o)
    local st = { running = o.run or false, keysIn = o.key or false, hotwired = false, power = o.power or false,
                 fuelRaw = o.fuel or 0.6, battRaw = o.batt or 0.9, engineCond = o.eng or 90 }
    WOKE = {}
    local why = D.alerts(dash, st, car)
    return why, WOKE[1]
end
local RUN = { run = true, key = true, power = true }
local function with(t, extra) local o = {}; for k, v in pairs(t) do o[k] = v end; for k, v in pairs(extra) do o[k] = v end; return o end

-- QUIET
local why = frame(carA, { fuel = 0.9 })
check("QUIET: a parked car, key out, wakes nothing", why == nil)
why = frame(carA, RUN)
check("QUIET: starting and driving wakes nothing", why == nil)
local any = false
for i = 1, 20 do if frame(carA, with(RUN, { eng = 90 - i * 0.5 })) then any = true end end
check("QUIET: the engine wearing slowly wakes nothing", not any)

-- EACH and ONCE: fuel
local w
why, w = frame(carA, with(RUN, { fuel = 0.14 }))
check("EACH: the fuel under 15% wakes", why == "fuel", why)
check("EACH: ... the driver's HUD, by his player number", w and w.pn == 1 and w.why == "car fuel", w and w.why)
why = frame(carA, with(RUN, { fuel = 0.13 }))
check("ONCE: still low next frame, no second wake", why == nil, why)
frame(carA, with(RUN, { fuel = 0.5 }))
why = frame(carA, with(RUN, { fuel = 0.1 }))
check("ONCE: low again after a fill, it wakes again", why == "fuel", why)
frame(carA, with(RUN, { fuel = 0.5 }))

-- stall
why = frame(carA, { key = true, power = true, fuel = 0.5 })
check("EACH: the engine stopping wakes", why == "stall", why)
why = frame(carA, { key = true, power = true, fuel = 0.5 })
check("ONCE: stopped next frame, no second wake", why == nil, why)

-- battery
why = frame(carA, { key = true, batt = 0, fuel = 0.5 })
check("EACH: the battery flat with the key on wakes", why == "battery", why)
why = frame(carA, { key = true, batt = 0, fuel = 0.5 })
check("ONCE: still flat, no second wake", why == nil, why)
why = frame(carA, { key = false, batt = 0, fuel = 0.5 })
check("QUIET: a flat battery with the key out is no news", why == nil, why)

-- engine low, and a hit
frame(carA, with(RUN, { eng = 60 }))
why = frame(carA, with(RUN, { eng = 55 }))
check("QUIET: a 5 point knock wakes nothing", why == nil, why)
why = frame(carA, with(RUN, { eng = 42 }))
check("EACH: a hit that takes a tenth off the engine wakes", why == "hit", why)
why = frame(carA, with(RUN, { eng = 41 }))
check("ONCE: no second wake for the same hit", why == nil, why)
for e = 40, 31, -1 do frame(carA, with(RUN, { eng = e })) end
why = frame(carA, with(RUN, { eng = 29 }))
check("EACH: the engine going under 30% wakes", why == "engine", why)
why = frame(carA, with(RUN, { eng = 28 }))
check("ONCE: still under, no second wake", why == nil, why)

-- another car
frame(carA, RUN)
why = frame(carB, { key = false, fuel = 0.5 })
check("QUIET: another car is no stall of the last one", why == nil, why)

-- WIRE
local pa = src:find("function ZeD_Dashboard:prerender()", 1, true)
local pass = pa and src:find("if not self._driver then self:setVisible(false)", pa, true)
local der = pa and src:find("D.derive(st, self._mem, dt)", pa, true)
local call = pa and src:find("D.alerts(self, st, vehicle)", pa, true)
check("WIRE: the dash asks every frame, for the driver, after the readings are derived", pass and der and call and pass < der and der < call)

print("dash_wakes_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
