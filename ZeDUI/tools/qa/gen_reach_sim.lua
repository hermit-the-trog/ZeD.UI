-- ZeDUI/tools/qa/gen_reach_sim.lua  (Dec 11 2026, 1.2 extras #6): the squares a generator powers, outlined from its
-- card (what Better Generator Info adds), with no game running. The real ObjectCardPower.lua runs on Lua 5.1 with a
-- forgiving stand-in for everything else and a small fake of the game's reach test and its area highlights.
--   the edge's runs cover exactly the powered squares that touch an unpowered one, worked out once per range
--   the card's body draws the Reach row; while on, the edge is outlined on his floor for his player number, in the
--   positive colour running and the dim one off
--   a floor the power does not reach: no outline, "Not this floor"
--   the switch turns it off and on, kept in the player's mod data only while off
--   the row's words in Russian and Ukrainian begin with a capital, as every other tile count alone on its row
-- Each check fails on the code before this work.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/gen_reach_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]gen_reach_sim%.lua$", "")
local CLIENT = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

-- the forgiving world: a global or field nobody set takes any call
local autoMT = {}
local function auto() return setmetatable({}, autoMT) end
autoMT.__index = function() return auto() end
autoMT.__call = function() return auto() end
autoMT.__concat = function() return "" end
autoMT.__unm = function() return 0 end
for _, m in ipairs({ "__add", "__sub", "__mul", "__div", "__mod", "__pow" }) do autoMT[m] = function() return 0 end end
setmetatable(_G, { __index = function(t, k)
    if k == "arg" then return nil end
    local s = auto(); rawset(t, k, s); return s
end })

function getTimestampMs() return 1000000 end
function getText(k) return k end
function instanceof(o, cls) return type(o) == "table" and o._class == cls end
function require() return true end
SandboxVars = { GeneratorTileRange = 20 }
-- the game's reach test (IsoGenerator.isPoweringSquare): the centres within the range, on the floors in reach
local ASKED = 0
IsoGenerator = { isPoweringSquare = function(gx, gy, gz, x, y, z)
    ASKED = ASKED + 1
    if math.abs(z - gz) > 3 then return false end
    local dx, dy = (x + 0.5) - (gx + 0.5), (y + 0.5) - (gy + 0.5)
    return dx * dx + dy * dy <= SandboxVars.GeneratorTileRange * SandboxVars.GeneratorTileRange
end }
local HL = {}
function addAreaHighlightForPlayer(pn, x1, y1, x2, y2, z, r, g, b, a)
    HL[#HL + 1] = { pn = pn, x1 = x1, y1 = y1, x2 = x2, y2 = y2, z = z, r = r, g = g, b = b, a = a }
end

ZeD = setmetatable({}, { __index = function() return auto() end })
ZeD.Safe = { on = function() return false end, register = function() end }
function ZeD.tr(k, a) if a ~= nil then return k .. "(" .. tostring(a) .. ")" end return k end
function ZeD.trDefaults() end
function ZeD.logOnce(where, err) print("logOnce " .. tostring(where) .. ": " .. tostring(err)) end
ZeD.Settings = { devicesSimple = function() return false end }
local POS, DIM = { r = 0.1, g = 0.9, b = 0.2, a = 1 }, { r = 0.6, g = 0.6, b = 0.6, a = 0.65 }
ZeD.T = setmetatable({ positive = POS, textDim = DIM, warning = { r = 1, g = 1, b = 0 } }, autoMT)

local function ocall(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end
ZeD.ObjectCards = { kinds = {}, call = ocall, ui = auto(), LEASH = 6, CARD_W = 480 }
local OC = ZeD.ObjectCards
function OC.register(def) OC.kinds[def.id] = def end
function OC.faceZone() end
ZeD.Plate = { draw = function() end, cue = function() end, hoverKey = function() end, markKey = function() end,
    centre = function() return 0 end, controls = function() return {} end }
ZeD.Px = { canvas = function() return {} end, tex = function() return nil end, pick = function() return { w = 100, h = 50 } end,
           kFit = function() return 1 end }
ZeD.PhysPx = { items = {}, fallback = { generator = "gen" }, plates = { gen = { w = 100, h = 50 } }, texdir = "" }

local function generator(x, y, z, on)
    local sq = { getX = function() return x end, getY = function() return y end, getZ = function() return z end,
                 isOutside = function() return true end }
    return { _class = "IsoGenerator", sq = sq, on = on,
             getSquare = function(self) return self.sq end,
             getMinAffectedLevel = function() return math.max(-32, z - 3) end,
             getMaxAffectedLevel = function() return math.min(31, z + 3) end }
end
local function player(pn, z)
    local p = { md = {}, z = z, pn = pn }
    function p:getModData() return self.md end
    function p:getPlayerNum() return self.pn end
    function p:getZ() return self.z + 0.4 end   -- (half way up the stairs: the square's floor counts)
    function p:getCurrentSquare() local zz = self.z; return { getZ = function() return zz end } end
    return p
end
local card = setmetatable({ zone = function() end, focusOf = function() return nil end, drawText = function() end }, autoMT)

ZeD.ObjectCardPower = {}
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local f, err = loadfile(CLIENT .. "ObjectCardPower.lua")
check("ObjectCardPower.lua loads", f ~= nil, err)
if f then local ok, e = pcall(f); check("ObjectCardPower.lua runs", ok, e) end
local PW = ZeD.ObjectCardPower
local def = OC.kinds.generator
check("the reach functions are there", type(PW.reachRuns) == "function" and type(PW.reachRow) == "function")
if type(PW.reachRuns) ~= "function" or not def then
    print("gen_reach_sim: " .. checks .. " checks, " .. failed .. " failed")
    os.exit(1)
end

-- the row the card draws, as the plain card's row would draw it
local ROWS = {}
ZeD.ObjectCardPlain.row = function(c, x, y, w, r) ROWS[#ROWS + 1] = r; return 30 end

-- ---------------------------------------------------------------------------
-- the edge
-- ---------------------------------------------------------------------------
do
    local runs = PW.reachRuns(20)
    local R = 20
    local function powered(x, y) return x * x + y * y <= R * R end
    local want, got, extra = {}, {}, 0
    for y = -R - 2, R + 2 do
        for x = -R - 2, R + 2 do
            if powered(x, y) and not (powered(x - 1, y) and powered(x + 1, y) and powered(x, y - 1) and powered(x, y + 1)) then
                want[x .. "," .. y] = true
            end
        end
    end
    for _, r in ipairs(runs) do
        for x = r[1], r[2] do
            local k = x .. "," .. r[3]
            if not want[k] or got[k] then extra = extra + 1 end
            got[k] = true
        end
    end
    local missing = 0
    for k in pairs(want) do if not got[k] then missing = missing + 1 end end
    check("the runs cover every edge square", missing == 0, missing)
    check("the runs cover nothing else, once each", extra == 0, extra)
    check("about 60 runs for 20 tiles, not one a square", #runs > 20 and #runs < 120, #runs)
    local asked = ASKED
    PW.reachRuns(20)
    check("worked out once per range", ASKED == asked, ASKED - asked)
end

-- ---------------------------------------------------------------------------
-- the card draws the row and the outline
-- ---------------------------------------------------------------------------
local g = generator(100, 200, 0, true)
local t = { obj = g, d = { on = true, fuel = 5, max = 10, cond = 80, conn = true, items = {}, cans = {} } }
local p1 = player(0, 1)
do
    HL, ROWS = {}, {}
    local ok, e = pcall(def.body, card, 0, 0, 480, t, p1)
    check("the card's body draws", ok, e)
    check("the body has the Reach row", ROWS[1] ~= nil and ROWS[1].label == "UI_ZeD_Power_Reach")
    local r = ROWS[1] or {}
    check("the row says the range", r.value == "UI_ZeD_Power_ReachTiles(20)", r.value)
    check("the row's switch is on", r.ctl and r.ctl.kind == "switch" and r.ctl.on == true and r.ctl.fid == "gen:reach")
    check("the outline is drawn", #HL == #PW.reachRuns(20), #HL)
    local h = HL[1] or {}
    check("on his floor, for his player", h.z == 1 and h.pn == 0, tostring(h.z) .. " " .. tostring(h.pn))
    check("around the generator", h.x1 and h.x1 >= 100 - 22 and h.x2 <= 100 + 23 and h.y1 >= 200 - 22, h.x1)
    check("in the positive colour while it runs", h.r == POS.r and h.g == POS.g, h.r)
    check("one square tall, the run's width", h.y2 == h.y1 + 1 and h.x2 > h.x1)
end
do
    HL, ROWS = {}, {}
    t.d.on = false
    pcall(def.body, card, 0, 0, 480, t, p1)
    check("off: the dim colour", HL[1] and HL[1].r == DIM.r, HL[1] and HL[1].r)
    t.d.on = true
end
do
    HL, ROWS = {}, {}
    local p2 = player(1, 0)
    PW.reachRow(card, 0, 0, 480, t, p2)
    check("the second player's outline is his", HL[1] and HL[1].pn == 1 and HL[1].z == 0)
end
do
    HL, ROWS = {}, {}
    local high = player(0, 5)
    PW.reachRow(card, 0, 0, 480, t, high)
    check("a floor out of reach: no outline", #HL == 0, #HL)
    check("a floor out of reach: says so", ROWS[1] and ROWS[1].value == "UI_ZeD_Power_ReachNotHere", ROWS[1] and ROWS[1].value)
end

-- ---------------------------------------------------------------------------
-- the switch
-- ---------------------------------------------------------------------------
do
    HL, ROWS = {}, {}
    PW.reachRow(card, 0, 0, 480, t, p1)
    local run = ROWS[1] and ROWS[1].ctl and ROWS[1].ctl.run
    check("the switch can act", type(run) == "function")
    if run then run(card, p1) end
    check("off is kept in his mod data", p1.md.ZeD_GenReachOff == true)
    HL, ROWS = {}, {}
    PW.reachRow(card, 0, 0, 480, t, p1)
    check("off: no outline", #HL == 0, #HL)
    check("off: the switch reads off", ROWS[1] and ROWS[1].ctl.on == false)
    if ROWS[1] then ROWS[1].ctl.run(card, p1) end
    check("on again: nothing kept", p1.md.ZeD_GenReachOff == nil)
    HL = {}
    PW.reachRow(card, 0, 0, 480, t, p1)
    check("on again: the outline is back", #HL > 0)
end

for _, l in ipairs({ "RU", "UA" }) do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json", "rb"))
    local s = f:read("*a"); f:close()
    local function word(k) return string.match(s, '"' .. k .. '"%s*:%s*"([^"]*)"') end
    local reach, car = word("UI_ZeD_Power_ReachTiles"), word("UI_ZeD_Veh_Tiles")
    check(l .. ": the reach is worded as the car's tile count", reach ~= nil and reach == car, tostring(reach) .. " / " .. tostring(car))
end

print("gen_reach_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
