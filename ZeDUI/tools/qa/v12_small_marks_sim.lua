-- ZeDUI/tools/qa/v12_small_marks_sim.lua  (Dec 12 2026, Build; 1.2: the two small marks Hermit approved, "Build both")
--   NITRO    Nitro Booster: the nitro's state as a mark on the dash's top edge and a readout on the simple dash
--            (ModSupport/NitroBooster.lua through ZeD.Dashboard.addExtra)
--   WALKIE   Better Walkie Talkies: a walkie's strip on the belt in the mod's colors by its limits
--            (ModSupport/BetterWalkieTalkies.lua through ZeD.Belt.addMeter; B.meterColor takes a color table)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/v12_small_marks_sim.lua
-- It prints FAIL lines and a last line "v12_small_marks_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]v12_small_marks_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src and string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a, true)
    if not b then return nil end
    return string.sub(src, a, b + #to - 1) .. "\n"
end
local function has(src, s) return src ~= nil and string.find(src, s, 1, true) ~= nil end
local function modList(ids)
    return function() return { size = function() return #ids end, get = function(_, i) return ids[i + 1] end } end
end
local REQ = {}
require = function(name) return REQ[name] end
local function support(file, id, setup)
    getActivatedMods = modList({ "\\" .. id })
    if setup then setup() end
    local f, e = loadstring(readFile(Z .. "ModSupport/" .. file) or "", file)
    check(file .. ": loads", f ~= nil, e)
    if f then f() end
    return f
end
NOW = 10000
getTimestampMs = function() return NOW end
instanceof = function(o, cls) return type(o) == "table" and o._cls == cls end

-- ---------------------------------------------------------------------------
print("-- NITRO")
local extras
local function dashSetup()
    extras = {}
    ZeD = { Dashboard = { addExtra = function(id, spec) extras[id] = spec end },
            tr = function(k) return "<" .. k .. ">" end }
end
-- off: nothing put on the dash
getActivatedMods = modList({ "SomethingElse" })
dashSetup()
loadstring(readFile(Z .. "ModSupport/NitroBooster.lua"))()
check("NITRO: off, nothing on the dash", next(extras) == nil)

support("NitroBooster.lua", "NitroBooster", dashSetup)
local spec = extras.NitroBooster
check("NITRO: on, the dash's extra is there", spec ~= nil and spec.state and spec.cell and spec.mark)
local S = ZeD.ModSupport.NitroBooster
local car = {}
local avail, active, ratio = true, false, 0
NitroBooster = { available = function() return avail end, isActive = function(v) return v == car and active end,
                 getCooldownRatio = function(v) return ratio end }
check("NITRO: a passenger sees nothing", spec.state({}, car, false) == nil)
check("NITRO: out of a car, nothing", spec.state({}, nil, true) == nil)
local st = spec.state({}, car, true)
check("NITRO: ready", st and st.what == "ready" and st.back == 1)
active = true
st = spec.state({}, car, true)
check("NITRO: firing", st and st.what == "fire")
active, ratio = false, 0.6
st = spec.state({}, car, true)
check("NITRO: recharging, 40% back", st and st.what == "cool" and math.abs(st.back - 0.4) < 1e-9)
avail = false
check("NITRO: the mod unable to fire: nothing", spec.state({}, car, true) == nil)
avail = true
local saved = NitroBooster; NitroBooster = { available = function() return true end }
check("NITRO: the mod's functions missing: nothing", spec.state({}, car, true) == nil)
NitroBooster = saved

local n1, t1 = spec.cell({ what = "ready", back = 1 })
local _, t2 = spec.cell({ what = "fire", back = 0 })
local _, t3 = spec.cell({ what = "cool", back = 0.47 })
check("NITRO: the simple dash's words", n1 == "Nitro" and t1 == "<UI_ZeD_Nitro_Ready>" and t2 == "<UI_ZeD_Nitro_Firing>" and t3 == "47%",
      tostring(n1) .. " " .. tostring(t1) .. " " .. tostring(t2) .. " " .. tostring(t3))
check("NITRO: blocks lit", S.lit({ what = "ready" }) == 10 and S.lit({ what = "fire" }) == 10
      and S.lit({ what = "cool", back = 0.4 }) == 4 and S.lit({ what = "cool", back = 0.99 }) == 9 and S.lit({ what = "cool", back = 0 }) == 0)

-- the mark, drawn into a recorder
local rects, texts
ZeD.Px = {
    color = function(h) return { hex = h } end,
    text = function(cv, s, x, y, c, font, scale, align, style, shadow) texts[#texts + 1] = { s = s, c = c, shadow = shadow }; return 23 end,
    rect = function(cv, x, y, w, h, c, a) rects[#rects + 1] = { x = x, y = y, w = w, h = h, c = c, a = a } end,
}
local INK = { hex = "ink" }
local function draw(stt, shadow)
    rects, texts = {}, {}
    return spec.mark({}, 100, 2, INK, shadow, stt)
end
local w = draw({ what = "ready", back = 1 }, "#000000")
local green, shadows = 0, 0
for _, r in ipairs(rects) do
    if r.c.hex == S.GREEN then green = green + 1 elseif r.c.hex == "#000000" then shadows = shadows + 1 end
end
check("NITRO: ready: the word in the ink, ten green blocks with their shadows", texts[1].s == "NITRO" and texts[1].c == INK
      and green == 10 and shadows == 10 and w == 23 + 3 + 29, tostring(green) .. "/" .. tostring(shadows) .. " w " .. tostring(w))
check("NITRO: the blocks start 3 past the word, 2 wide on a pitch of 3", rects[2].x == 100 + 23 + 3 and rects[2].w == 2 and rects[2].h == 5
      and rects[4].x == rects[2].x + 3)
draw({ what = "fire", back = 0 }, nil)
local blue = 0
for _, r in ipairs(rects) do if r.c.hex == S.BLUE then blue = blue + 1 end end
check("NITRO: firing: the word and the blocks blue (no shadow on a light edge)", texts[1].c.hex == S.BLUE and blue == 10 and #rects == 10)
draw({ what = "cool", back = 0.4 }, nil)
local ink, faint = 0, 0
for _, r in ipairs(rects) do
    if r.c == INK and r.a == 0.3 then faint = faint + 1 elseif r.c == INK then ink = ink + 1 end
end
check("NITRO: recharging: 4 in the ink, 6 faint", ink == 4 and faint == 6, ink .. "/" .. faint)
ZeD.Px = nil
check("NITRO: no pixel kit, no mark", draw({ what = "ready", back = 1 }) == 0)

local UIJ = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""
check("NITRO: its two words in UI.json", has(UIJ, '"UI_ZeD_Nitro_Ready": "Ready"') and has(UIJ, '"UI_ZeD_Nitro_Firing": "Firing"'))

-- ---------------------------------------------------------------------------
print("-- WALKIE")
local meters
local OPTS = { ShowBatteryIndicator = { v = true, getValue = function(self) return self.v end } }
local T = { positive = { n = "positive" }, warning = { n = "warning" }, danger = { n = "danger" } }
local function beltSetup()
    meters = {}
    ZeD = { T = T, Belt = { addMeter = function(id, fn) meters[id] = fn end } }
    REQ["BetterWalkieTalkies/ClientOptions"] = OPTS
end
getActivatedMods = modList({ "SomethingElse" })
beltSetup()
loadstring(readFile(Z .. "ModSupport/BetterWalkieTalkies.lua"))()
check("WALKIE: off, no meter", next(meters) == nil)
support("BetterWalkieTalkies.lua", "BetterWalkieTalkies", beltSetup)
local meter = meters.BetterWalkieTalkies
check("WALKIE: on, the belt's meter is there", type(meter) == "function")

local function walkie(power, o)
    o = o or {}
    local d = { getIsPortable = function() return o.portable ~= false end, getIsTwoWay = function() return o.twoWay ~= false end,
                getIsBatteryPowered = function() return true end, getHasBattery = function() return o.battery ~= false end,
                getPower = function() return power end }
    local it = { _cls = "Radio", getDeviceData = function() return d end }
    return it, d
end
local function at(p) NOW = NOW + 1000; local it = walkie(p); local f, c = meter(it, "slot"); return f, c and c.n end
local f, c = at(0.8)
check("WALKIE: 80%: green", f == 0.8 and c == "positive")
f, c = at(0.2)
check("WALKIE: 20%: amber (the mod's 'or less')", c == "warning")
f, c = at(0.18)
check("WALKIE: 18%: amber", c == "warning")
f, c = at(0.1)
check("WALKIE: 10%: red", c == "danger")
f, c = at(0.08)
check("WALKIE: 8%: red", f == 0.08 and c == "danger")
NOW = NOW + 1000
local nob = walkie(0.9, { battery = false })
f, c = meter(nob, "hand")
check("WALKIE: no battery in it: empty, red", f == 0 and c.n == "danger")
check("WALKIE: a radio that is not a walkie: left to ZeD", meter((walkie(0.5, { twoWay = false })), "slot") == nil
      and meter((walkie(0.5, { portable = false })), "slot") == nil)
check("WALKIE: anything else: left to ZeD", meter({ _cls = "Food" }, "slot") == nil and meter(nil, "slot") == nil)
-- kept a quarter second
local it, d = walkie(0.8)
NOW = NOW + 1000
f = meter(it, "slot")
d.getPower = function() return 0.05 end
local f2 = meter(it, "slot")
NOW = NOW + 300
local f3, c3 = meter(it, "slot")
check("WALKIE: a reading kept a quarter second", f == 0.8 and f2 == 0.8 and f3 == 0.05 and c3.n == "danger")
OPTS.ShowBatteryIndicator.v = false
check("WALKIE: the mod's battery option off: left to ZeD", meter(it, "slot") == nil)
OPTS.ShowBatteryIndicator.v = true
-- many walkies seen: the kept table starts over (the game's Lua has no weak keys)
local Wsrc = readFile(Z .. "ModSupport/BetterWalkieTalkies.lua")
check("WALKIE: no weak table, a bounded one", not has(Wsrc, "setmetatable") and has(Wsrc, "if nKept > MAX_KEPT then kept, nKept = {}, 1 end"))
for i = 1, 200 do meter((walkie(0.5)), "slot") end
f = meter(it, "slot")
check("WALKIE: still right after 200 walkies", f == 0.05)

-- the belt: a meter's color table is the strip's color; the meter's two values reach the strip
local BS = readFile(Z .. "ZeD_Belt.lua") or ""
local mc = cut(BS, "function B.meterColor(T, kind)", "\nend")
local bm = cut(BS, "function B.meter(item, where)", "\nend")
check("WALKIE: the belt's meter and color found", mc ~= nil and bm ~= nil)
B = { _meters = { { fn = meter } } }
local bt = { info = "info", positive = "pos", text = "text" }
loadstring(mc)(); loadstring(bm)()
check("WALKIE: B.meterColor: a table is its own color; the kinds as before", B.meterColor(bt, T.warning) == T.warning
      and B.meterColor(bt, "fluid") == "info" and B.meterColor(bt, "flat") == "pos" and B.meterColor(bt, "uses") == "text"
      and B.meterColor(bt, nil) == nil)
NOW = NOW + 1000
local bf, bk = B.meter((walkie(0.15)), "slot")
check("WALKIE: B.meter hands the strip the charge and amber", bf == 0.15 and bk == T.warning)
check("WALKIE: the slot and the hands draw in the meter's color", has(BS, "local fc = B.meterColor(T, kind)")
      and has(BS, "condRing(self, b, f, T, B.meterColor(T, kind))"))

print("v12_small_marks_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
