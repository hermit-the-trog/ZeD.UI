-- ZeDUI/tools/qa/location_header_sim.lua  (Dec 13 2026, Build)
-- ModSupport/LocationHeader.lua on the real MapsTabExt.lua: the mod's place name at the right of the Maps heading, its
-- click and its controller stop center the map, a long name is cut to its room, the mod's own switch takes it away, and
-- the unfolded map (no heading) writes it over the map.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/location_header_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]location_header_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
require = function() end
getText = function(k) return k end
local modOn = false
getActivatedMods = function() return { size = function() return modOn and 1 or 0 end, get = function() return "\\LocationHeader" end } end
UIFont = {}
local WHITE = { r = 1, g = 1, b = 1, a = 1 }
local CH = 8
local help
local T = setmetatable({ px = function(n) return n end, fontF2 = "f2", fontF4 = "f4", accentText = { r = 0.1, g = 0.4, b = 0.3, a = 1 } },
    { __index = function() return WHITE end })
ZeD = { T = T, tr = function(k) return k end, uiSound = function() end,
    TM = { MeasureStringX = function(_, _, s) return #s * CH end, getFontHeight = function() return 16 end },
    Atoms = { mouseIn = function() return false end, surfaceFill = function() end, frame = function() end,
        truncateText = function(s, _, w) if #s * CH <= w then return s end return s:sub(1, math.floor(w / CH) - 1) .. "~" end },
    Molecules = {}, Focus = { mark = function() return true end }, Help = { set = function(_, t) help = t end },
    MapNotes = { api = function() return { store = true } end } }

dofile(Z .. "MapsTabExt.lua")
dofile(Z .. "ModSupport/LocationHeader.lua")
check("the mod off: nothing registered", #ZeD.MapsTabExt.list == 0 and not (ZeD.ModSupport and ZeD.ModSupport.LocationHeader))

modOn = true
local point, name, refreshed = { x = 8000, y = 11000 }, "Rosewood, KY", 0
LocationHeader = { Config = { ENABLED = true }, getDisplayPoint = function() return point end,
    getDisplayName = function() return name end, refreshLabels = function(api) if api.store then refreshed = refreshed + 1 end end }
dofile(Z .. "ModSupport/LocationHeader.lua")
check("the mod on: registered", #ZeD.MapsTabExt.list == 1)

local E = ZeD.MapsTabExt
local at
local win = { _mapExtZones = {}, _playerObj = { getX = function() return 10 end, getY = function() return 20 end },
    _worldMapPanel = { mapAPI = { centerOn = function(_, x, y) at = x .. "," .. y end } } }
local drawn
local panel = { drawText = function(_, s, x, y, r) drawn = { s = s, x = x, y = y, r = r } end, drawRect = function() end }
local function draw(w, foc)
    win._mapExtZones, drawn, help = {}, nil, nil
    E.drawPlace(panel, win, 100, 40, w, 32, "Maps", foc)
end

draw(400)
check("the name on the heading, its right end 8 from the card's", drawn and drawn.s == "Rosewood, KY" and drawn.x == 100 + 400 - 8 - 12 * CH, drawn and drawn.x)
check("in the accent's ink", drawn and drawn.r == 0.1)
check("the labels are the world store's", refreshed > 0)
local z = win._mapExtZones[1]
check("one zone, on the heading", z and z.y == 40 and z.h == 31 and z.x + z.w == 500 and z.x >= 100)
check("a click centers the map on the place", E.onClick(win, 480, 50) == true and at == "8000,11000", at)
at, point = nil, nil
E.onClick(win, 480, 50)
check("no point for it: on the character", at == "10,20", at)
check("a click on the title does nothing", not E.onClick(win, 110, 50))
local els = {}
E.addFocusables(win, els, false)
check("a controller stop that does the same", #els == 1 and els[1].id == "map:ext:place" and els[1].onActivate ~= nil)
draw(400, "map:ext:place")
check("focused: the focus ink and the help line", drawn.r == 1 and help == "IGUI_LH_Header", help)

name = "West Point Riverside Trailer Park, KY"
draw(220)
check("a long name is cut to its room, clear of the title", drawn and drawn.x >= 100 + 8 + 4 * CH + 16 and #drawn.s < #name, drawn and drawn.x)
draw(90)
check("no room: not drawn, no zone", drawn == nil and #win._mapExtZones == 0)
LocationHeader.Config.ENABLED = false
draw(400)
check("switched off in the mod: not drawn", drawn == nil and #win._mapExtZones == 0)
LocationHeader.Config.ENABLED = true

name = "Rosewood, KY"
local over = {}
local mp = { _isPopoutMap = true, getX = function() return 0 end, getY = function() return 0 end, getWidth = function() return 800 end,
    getHeight = function() return 600 end, drawText = function(_, s) over[#over + 1] = s end }
E.drawMapOver(mp, win)
check("the unfolded map: over the map", over[1] == "Rosewood, KY")
over, mp._isPopoutMap = {}, false
E.drawMapOver(mp, win)
check("the drawer's map: only on the heading", #over == 0)
LocationHeader.getDisplayName = function() error("the mod broke") end
draw(400)
check("the mod's error: no name, the tab goes on", drawn == nil)

print(string.format("location_header_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
