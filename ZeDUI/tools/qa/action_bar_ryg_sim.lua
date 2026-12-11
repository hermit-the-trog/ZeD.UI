-- ZeDUI/tools/qa/action_bar_ryg_sim.lua  (Dec 11 2026, 1.2 extras #8): the action bar fills red, then yellow, then
-- green as the job goes, a ZeD setup choice (Action bar fill: Accent, the default as before, or Red to green; what RYG
-- Progress Indicator adds). The real drawing of ZeD_ActionBar.lua (drawSimple, drawVerboseBody) and the real option
-- block of Settings.lua run on stubs with a canvas that records each rect. It checks:
--   SET    the option: Accent first and the default, Red to green second; its row in ZeD setup's HUD group; its name
--          key; barFillRyg reads the live pick
--   OFF    Accent: both bars fill with the Dark accent, as before
--   RYG    Red to green: a quarter done is between red and yellow, half is yellow, nine tenths between yellow and
--          green, in the Dark theme's status colours; the colour-blind set when the player has it; the Simple bar's
--          lit segments keep a lighter top line
--   KEEP   done stays the positive colour, stopped grey, a job with no end sweeps in the accent
-- Run from the repo root:  lua51 ZeDUI/tools/qa/action_bar_ryg_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]action_bar_ryg_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = io.open(ROOT .. p, "rb"); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s end
local src = read("42/media/lua/client/ZeD/ZeD_ActionBar.lua")
local set = read("42/media/lua/client/ZeD/Settings.lua")
local groups = read("42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua")

local function hx(h) local n = tonumber(h:sub(2), 16); return { r = math.floor(n / 65536) % 256 / 255, g = math.floor(n / 256) % 256 / 255, b = n % 256 / 255, a = 1 } end
local DARK = { danger = hx("#C45A2A"), warning = hx("#C49A2A"), positive = hx("#7A9A34") }
local CB = { danger = hx("#D9572A"), warning = hx("#F0D060"), positive = hx("#4491E2") }
local ACC, ACCB = hx("#47A18C"), hx("#5CC4AA")

-- ---------------------------------------------------------------------------
-- SET: the option block, on a stub of ModOptions
-- ---------------------------------------------------------------------------
local sa = set:find("ZeD.Settings.barFillOption = ", 1, true)
local sb = sa and set:find("ZeD.Settings.barFillRyg = function", sa, true)
local se = sb and set:find("\n", sb, true)
check("SET: the option block is there", sa and sb and se)
ZeD = { Settings = {}, tr = function(k) return k end }
local opt = { items = {}, element = nil, v = 1 }
function opt:addItem(name, default) self.items[#self.items + 1] = { name = name, default = default } end
function opt:getValue() return self.v end
local made = {}
local opts = { addComboBox = function(_, id, name, tip) made[#made + 1] = { id = id, name = name, tip = tip }; return opt end }
if sa and se then
    local fn = assert(loadstring("local opts, liveIdx = ...\n" .. set:sub(sa, se)))
    fn(opts, function(o) local el = o.element; return (el and el.selected) or o:getValue() end)
end
check("SET: one option, barFill, with its name and help keys", made[1] and made[1].id == "barFill" and made[1].name == "UI_ZeD_Settings_BarFill"
    and made[1].tip == "UI_ZeD_Settings_BarFillTip")
check("SET: Accent first and the default", opt.items[1] and opt.items[1].name == "UI_ZeD_Settings_BarFillAccent" and opt.items[1].default == true)
check("SET: Red to green second", opt.items[2] and opt.items[2].name == "UI_ZeD_Settings_BarFillRyg" and opt.items[2].default == false)
local ryg = ZeD.Settings.barFillRyg
check("SET: barFillRyg off on the default", type(ryg) == "function" and ryg() == false)
opt.element = { selected = 2 }
check("SET: barFillRyg follows the live pick in ZeD setup", type(ryg) == "function" and ryg() == true)
opt.element = nil
check("SET: the row in the HUD group", groups:find('{ "hudFade", "radio" }, { "barFill", "radio" }', 1, true) ~= nil)
check("SET: its name key for ZeD setup", set:find('barFill = "UI_ZeD_Settings_BarFill"', 1, true) ~= nil)

-- ---------------------------------------------------------------------------
-- the drawing, on a recording canvas
-- ---------------------------------------------------------------------------
local da = src:find("local function R(cv, x, y, w, h, c, a)", 1, true)
local db = src:find("-- This player's HUD alpha", 1, true)
local ta = src:find("function AB.trackAccent(T)", 1, true)
check("the drawing is found", da and db and ta)
if not (da and db) then print("action_bar_ryg_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
local RECTS = {}
local P = { rect = function(cv, x, y, w, h, c, a) RECTS[#RECTS + 1] = { x = x, y = y, w = w, h = h, c = c } end,
            text = function() end, textWidth = function(s) return #tostring(s) * 6 end }
ZeD = { tr = function(k) return k end, logOnce = function() end, upper = string.upper,
        Settings = { barFillRyg = function() return RYG end },
        AccentColors = { teal = { dark = { accent = ACC, bright = ACCB } } },
        statusSet = function(base, key)
            if base ~= "dark" then return nil end
            return key == "cb" and CB or DARK
        end }
local AB = { _ends = {}, _dim = hx("#8A8A90"), _legend = hx("#AAAAAA"), drawIcon = function() end, ICON_U = 7 }
local fn = assert(loadstring("local AB, P = ...\n" .. src:sub(da, db - 1)))
fn(AB, P)
local T = { accentKey = "teal", statusKey = "standard", positive = DARK.positive, borderS = hx("#383838"), text = hx("#DADADA"),
            accent = ACC }
local cv = { el = {} }

local function near(c, want, tol) return c and math.abs(c.r - want.r) < (tol or 0.01) and math.abs(c.g - want.g) < (tol or 0.01) and math.abs(c.b - want.b) < (tol or 0.01) end
local function between(c, a, b)
    if not c then return false end
    local function in1(v, x, y) return v >= math.min(x, y) - 0.001 and v <= math.max(x, y) + 0.001 end
    return in1(c.r, a.r, b.r) and in1(c.g, a.g, b.g) and in1(c.b, a.b, b.b) and not near(c, a) and not near(c, b)
end
-- the fill of the Detailed bar: the rect drawn inside the frame (y = py + 19, 4 high)
local function verboseFill(st)
    RECTS = {}
    AB.drawVerboseBody(cv, T, st, 1, 0, 4, 3, 80)
    for _, r in ipairs(RECTS) do if r.y == 3 + 18 + 1 and r.h == 4 and r.w >= 2 and r.c ~= AB.TRACK_SEG then return r.c end end
    return nil
end
-- the lit segments of the Simple bar: the 4 x 5 rects at y 2 not in the empty segment's grey
local function simpleLit(st)
    RECTS = {}
    AB.drawSimple(cv, T, st, 1, 0)
    local lit, tops = {}, {}
    for _, r in ipairs(RECTS) do
        if r.y == 2 and r.w == 4 and r.h == 5 and r.c ~= AB.TRACK_SEG then lit[#lit + 1] = r.c end
        if r.y == 2 and r.w == 4 and r.h == 1 then tops[#tops + 1] = r.c end
    end
    return lit, tops
end
local function job(frac, phase) return { phase = phase or "work", frac = frac, qi = 0, qn = 1, label = "RIPPING", item = "SHEET" } end

-- OFF
RYG = false
check("OFF: Detailed fills with the Dark accent", verboseFill(job(0.3)) == ACC)
local lit = simpleLit(job(0.3))
check("OFF: Simple's lit segments in the accent (three and the pulsing next)", #lit == 4 and lit[1] == ACC and lit[4] == ACC, #lit)

-- RYG
RYG = true
local c = verboseFill(job(0.25))
check("RYG: a quarter done is between red and yellow", between(c, DARK.danger, DARK.warning), c and (c.r .. "," .. c.g .. "," .. c.b))
c = verboseFill(job(0.0001))
check("RYG: at the start, red", near(c, DARK.danger, 0.02))
c = verboseFill(job(0.5))
check("RYG: half done, yellow", near(c, DARK.warning))
c = verboseFill(job(0.9))
check("RYG: nine tenths, between yellow and green", between(c, DARK.warning, DARK.positive))
c = verboseFill({ phase = "work", frac = 0.5, qi = 2, qn = 4, label = "RIPPING", item = "SHEET" })
check("RYG: a queue goes by the whole job (2.5 of 4 is past yellow)", between(c, DARK.warning, DARK.positive))
local tops
lit, tops = simpleLit(job(0.55))
check("RYG: Simple's lit segments take the fill (five and the pulsing next)", #lit == 6 and lit[1] == AB._ryg and lit[6] == AB._ryg, #lit)
check("RYG: ... with a lighter top line", #tops == 6 and tops[1] == AB._rygB and tops[1].g > AB._ryg.g)
T.statusKey = "cb"
c = verboseFill(job(1 - 0.0001))
check("RYG: the colour-blind set's green near the end", near(c, CB.positive, 0.02), c and (c.r .. "," .. c.g .. "," .. c.b))
T.statusKey = "standard"

-- KEEP
c = verboseFill(job(1, "done"))
check("KEEP: done is the positive colour", c == T.positive)
c = verboseFill(job(0.4, "stopped"))
check("KEEP: stopped is grey", c == AB.TRACK_DIM)
RECTS = {}
AB.drawVerboseBody(cv, T, { phase = "work", noend = true, qi = 0, qn = 1, label = "CHOPPING", item = "", el = 3 }, 1, 500, 4, 3, 80)
local sweep = nil
for _, r in ipairs(RECTS) do if r.y == 22 and r.h == 4 and r.w > 1 and r.c ~= AB.TRACK_SEG then sweep = r.c end end
check("KEEP: a job with no end sweeps in the accent", sweep == ACC)

print("action_bar_ryg_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
