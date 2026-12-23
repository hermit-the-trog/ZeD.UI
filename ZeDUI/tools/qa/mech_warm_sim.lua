-- ZeDUI/tools/qa/mech_warm_sim.lua  (the drop hunt, Dec 22 2026): a car's pictures load a few at a time.
-- Run from the repo root: lua ZeDUI/tools/qa/mech_warm_sim.lua
-- MechanicsTab.lua's own lines (the pictures, MT.warm, the figure's wrapper) on stand-ins for the game: one picture a
-- tick from when a car comes in reach; a draw that misses some loads for TEX_MS and leaves the rest to the next; each
-- picture is loaded once; outside a draw a picture is there at once.
local pass, fail = 0, 0
local function check(ok, what, got)
    if ok then pass = pass + 1 else fail = fail + 1; print("FAIL " .. what .. (got ~= nil and " (" .. tostring(got) .. ")" or "")) end
end
local fh = assert(io.open("42/media/lua/client/ZeD/MechanicsTab.lua", "rb"))
local src = fh:read("*a"):gsub("\r\n", "\n"); fh:close()
local function cut(a, b)
    local i = assert(src:find(a, 1, true), a)
    local j = assert(src:find(b, i, true), b)
    return src:sub(i, j - 1)
end
local block = cut("local overlayInfo, partImgs, tex\n", '-- (Columns spread, Dec 2 2026; Hermit: "Space')
local wrapper = cut("local function drawFigure(...)\n", "\nend\n") .. "\nend\n"

-- the game's side: a clock that moves with every picture loaded (2 ms each), a tick, a car
local clock, loads, times = 0, {}, 0
local ticks = {}
_G.Events = { OnTick = { Add = function(f) ticks[#ticks + 1] = f end,
    Remove = function(f) for i, g in ipairs(ticks) do if g == f then table.remove(ticks, i) end end end } }
local function tick() for _, f in ipairs({ unpack(ticks) }) do f() end end
_G.Texture = { getSharedTexture = function(path) clock = clock + 2; loads[path] = (loads[path] or 0) + 1; times = times + 1; return { path = path } end }
_G.getTexture = function() return nil end
_G.ISCarMechanicsOverlay = { CarList = { car = { imgPrefix = "4door_" }, odd = { imgPrefix = "tank_" } },
    PartList = { Battery = { img = "battery" }, Tires = { multipleImg = true, img = { "tire_l", "tire_r" } }, Engine = { img = "engine" } } }
local layers = {}
for _, k in ipairs({ "base", "battery", "tire_l", "tire_r", "engine" }) do layers["4door_" .. k] = {} end
_G.ZeD = { MechFigs = { unions = { ["4door_"] = {} }, layers = layers, parts = {} } }
local function carOf(name, ids)
    return { getScriptName = function() return name end, getScript = function() return nil end,
        getPartCount = function() return #ids end, getPartByIndex = function(_, i) return { getId = function() return ids[i + 1] end } end }
end
local env = [[
local MT = {}
local function now() return CLOCK() end
]] .. block .. [[
local want = {}
local function drawFigureNow(...) local got = 0; for _, n in ipairs(want) do if tex(n) then got = got + 1 end end; return got end
]] .. wrapper .. [[
return MT, drawFigure, function(n) return tex(n) end, function(w) want = w end
]]
_G.CLOCK = function() return clock end
local MT, draw, tex, setWant = assert(loadstring(env))()

local car = carOf("car", { "Battery", "Tires", "Engine", "Odd" })
MT.warm(car)
check(times == 0, "nothing loads in the frame the car comes in reach", times)
check(#ticks == 1, "one tick waits", #ticks)
tick(); check(times == 1, "one picture a tick", times)
MT.warm(car); check(#ticks == 1, "the same body is not asked for twice", #ticks)
for _ = 1, 40 do tick() end
check(times == 9, "the base and four parts, shape and outline each", times)
check(#ticks == 0, "the tick is gone when all are there", #ticks)
local twice = 0
for _, n in pairs(loads) do if n > 1 then twice = twice + 1 end end
check(twice == 0, "none loaded twice", twice)
MT.warm(carOf("odd", { "Battery" })); check(#ticks == 0, "a car with no figure asks for nothing", #ticks)
MT.warm(carOf("none", { "Battery" })); check(#ticks == 0, "a car the game has no figure for neither", #ticks)

-- a draw that finds nothing loaded: a few a redraw, all of them in the end, each once
local w = {}
for i = 1, 20 do w[i] = "van_part" .. i end
setWant(w)
local t0, before = clock, times
local got = draw()
check(clock - t0 <= 6, "a draw stops loading after its few ms", clock - t0)
check(got > 0 and got < 20, "it shows what it has", got)
local n = 1
while got < 20 and n < 50 do got = draw(); n = n + 1 end
check(got == 20, "the rest joins it", got)
check(n <= 12, "within a few redraws", n)
check(times - before == 20, "each once", times - before)
clock = clock + 100
check(tex("suv_base") ~= nil, "outside a draw a picture is there at once")
print(string.format("mech_warm_sim: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
