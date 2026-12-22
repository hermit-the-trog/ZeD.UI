-- ZeDUI/tools/qa/map_dark_inks_sim.lua  (Dec 10 2026; marks on the dark Survey map)
-- The REAL MapNotes.lua on a stub of the game's marks, drawn in the engine's order: the map's parent draws
-- (M.lighten), the engine copies the marks' colors, the map's Lua draws (M.unlighten).
--   DARK   on dark and high contrast Survey all five inks are drawn light (4.5 to 1 or better; red 3 to 1, a thick line)
--   KEPT   the marks' own colors, their see-through level and the map's own labels are as they were after each frame
--   ELSE   the light Survey map, the other styles and a paper map draw the game's inks
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_dark_inks_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]map_dark_inks_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name) end
end

ISMap = { SCALE = 0.666 }
function getTimestampMs() return 100000 end   -- (the game's clock: frames of one map in view)
local postDraw
Events = { OnPostUIDraw = { Add = function(f) postDraw = f end } }
dofile(Z .. "MapNotes.lua")
local M = ZeD.MapNotes
local base = "dark"
ZeD.MapsSurvey = { key = function() return base end }

local function mark(r, g, b, mine, a)
    return { r = r, g = g, b = b, a = a or 1, isUserDefined = function() return mine end,
        getRed = function(s) return s.r end, getGreen = function(s) return s.g end, getBlue = function(s) return s.b end,
        getAlpha = function(s) return s.a end,
        setRGBA = function(s, x, y, z, w) s.r, s.g, s.b, s.a = x, y, z, w end }
end
local marks = {}
for _, k in ipairs(M.INKS) do marks[#marks + 1] = mark(k.r, k.g, k.b, true, 0.75) end
marks[#marks + 1] = mark(0.2, 0.2, 0.2, false)     -- a label of the map's own
marks[#marks + 1] = mark(0.9, 0.5, 0.0, true)      -- another mod's orange
marks[#marks + 1] = mark(0.16, 0.16, 0.16, true)   -- and its near-black
local api = { getSymbolCount = function() return #marks end, getSymbolByIndex = function(_, i) return marks[i + 1] end }
local mp = { style = "survey", _zedNotesBound = true, mapAPI = { getSymbolsAPIv2 = function() return api end } }

local function frame()
    M.lighten(mp)
    local drawn = {}
    for i, s in ipairs(marks) do drawn[i] = { s.r, s.g, s.b, s.a } end
    M.unlighten()
    return drawn
end
local function lum(c)
    local function f(v) return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
    return 0.2126 * f(c[1]) + 0.7152 * f(c[2]) + 0.0722 * f(c[3])
end
local function ownColors(what)
    for i, k in ipairs(M.INKS) do
        local s = marks[i]
        check(what .. ": " .. k.item .. " keeps its color", s.r == k.r and s.g == k.g and s.b == k.b and s.a == 0.75)
    end
    check(what .. ": the label and the other color keep theirs", marks[6].r == 0.2 and marks[7].r == 0.9 and marks[7].g == 0.5 and marks[8].r == 0.16)
end

local ground = lum({ 0x34 / 255, 0x36 / 255, 0x3A / 255 })   -- MapsSurvey's dark ground
for _, b in ipairs({ "dark", "hicon" }) do
    base = b
    for n = 1, 2 do
        local d = frame()
        for i, k in ipairs(M.INKS) do
            local c = (lum(d[i]) + 0.05) / (ground + 0.05)
            check(b .. ": " .. k.item .. " reads (" .. string.format("%.1f", c) .. ")", c >= (k.item == "RedPen" and 3 or 4.5))
            check(b .. ": " .. k.item .. " keeps its see-through level", d[i][4] == 0.75)
        end
        check(b .. ": the map's own label and another mod's color are left", d[6][1] == 0.2 and d[7][1] == 0.9)
        ownColors(b .. " " .. n)
    end
end
M.lighten(mp); M.lighten(mp); M.unlighten()   -- (a frame the map did not draw)
ownColors("twice")
M.lighten(mp); postDraw()                     -- (an item card hid the map: the frame ends without it)
ownColors("hidden")
base = "dark"; M.lighten(mp); base = "light"; frame()
ownColors("theme changed between")

local function asIs(what)
    local d = frame()
    for i, k in ipairs(M.INKS) do check("ELSE " .. what .. ": " .. k.item, d[i][1] == k.r and d[i][2] == k.g and d[i][3] == k.b) end
    check("ELSE " .. what .. ": the toolbar's inks too", M.inksOn(mp) == M.INKS)
end
base = "light"; asIs("light Survey")
base = "dark"
mp.style = "color"; asIs("Color"); mp.style = "paper"; asIs("Paper"); mp.style = "survey"
mp._paperItem = {}; asIs("a paper map"); mp._paperItem = nil
check("the toolbar's inks on dark Survey", M.inksOn(mp) == M.INKS_ON_DARK)
check("no map yet", M.inksOn(nil) == M.INKS)

-- the order in MapsTab.lua that the above copies
local f = io.open(Z .. "MapsTab.lua", "rb")
local src = string.gsub(f:read("*a"), "\r\n", "\n"); f:close()
check("the map's Lua hands the colors back first", string.find(src, "function ZeD_WorldMap:render()\n    ZeD.MapNotes.unlighten()", 1, true) ~= nil)
check("the parent lightens a map about to show", string.find(src, "else\n            ZeD.MapNotes.lighten(mp)", 1, true) ~= nil)

print(string.format("map_dark_inks_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
