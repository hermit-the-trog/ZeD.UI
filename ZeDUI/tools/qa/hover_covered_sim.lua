-- ZeDUI/tools/qa/hover_covered_sim.lua  (Dec 11 2026, QA's Keyboard map bug): ZeD.Atoms.covered and mouseIn with no
-- game running. A window standing over another takes the hover; HUD layers and cards do not; the window's own parts do
-- not cover it; a window not on the screen's list is never said to be covered.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hover_covered_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]hover_covered_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- the cut: Atoms.lua from rootOf to the end of mouseIn
local f = assert(io.open(ROOT .. "42/media/lua/client/ZeD/Atoms.lua", "rb"))
local src = string.gsub(f:read("*a"), "\r", "")
f:close()
local a = assert(string.find(src, "function ZeD.Atoms.rootOf(panel)", 1, true))
local b0 = assert(string.find(src, "function ZeD.Atoms.mouseIn(", a, true))
local _, b = assert(string.find(src, "\nend\n", b0, true))
ZeD = { Atoms = {} }
local MX, MY, NOW = 0, 0, 0
getMouseX = function() return MX end
getMouseY = function() return MY end
getTimestampMs = function() return NOW end
assert(loadstring(string.sub(src, a, b)))()

ZeD_Window = {}; ZeD_Window.__index = ZeD_Window
ISCollapsableWindow = {}; ISCollapsableWindow.__index = ISCollapsableWindow
ISPanel = {}; ISPanel.__index = ISPanel
local KeyMap = setmetatable({}, ZeD_Window); KeyMap.__index = KeyMap

local LIST = {}
UIManager = { getUI = function() return { size = function() return #LIST end, get = function(_, i) return LIST[i + 1] end } end }
local function el(cls, x, y, w, h)
    local t = setmetatable({ x = x, y = y, w = w, h = h, vis = true }, cls)
    local j = { isVisible = function() return t.vis end, getAbsoluteX = function() return t.x end,
        getAbsoluteY = function() return t.y end, getWidth = function() return t.w end, getHeight = function() return t.h end,
        getTable = function() return t end }
    t.javaObject = j
    t.getMouseX = function(self) return MX - self.x end
    t.getMouseY = function(self) return MY - self.y end
    return t
end
local charWin = el(ZeD_Window, 0, 0, 1000, 800)
local list = el(ISPanel, 10, 40, 900, 700); list.parent = charWin
local hud = el(ISPanel, 0, 0, 3840, 2160)          -- a full-screen HUD layer (cards, balloons)
local kmap = el(KeyMap, 300, 100, 600, 400)
LIST = { charWin.javaObject, kmap.javaObject, hud.javaObject }
local function at(x, y) MX, MY = x, y; NOW = NOW + 100 end

at(400, 200)
check("under the Keyboard map: covered", ZeD.Atoms.covered(list) == true)
check("under it: no hover", ZeD.Atoms.mouseIn(list, 0, 0, 900, 700) == false)
check("the map itself: not covered", ZeD.Atoms.covered(kmap) == false)
at(100, 600)
check("beside the map: not covered", ZeD.Atoms.covered(list) == false)
check("beside it: the hover", ZeD.Atoms.mouseIn(list, 0, 0, 900, 700) == true)
at(400, 200); kmap.vis = false
check("the map closed: not covered", ZeD.Atoms.covered(list) == false)
kmap.vis = true
LIST = { kmap.javaObject, charWin.javaObject, hud.javaObject }
NOW = NOW + 100
check("the Character window brought over the map: not covered", ZeD.Atoms.covered(list) == false)
local game = el(ISCollapsableWindow, 350, 150, 100, 100)
LIST = { charWin.javaObject, game.javaObject }
NOW = NOW + 100
check("a game window over it: covered", ZeD.Atoms.covered(list) == true)
local loose = el(ZeD_Window, 0, 0, 100, 100)
check("a window not on the list: never covered", ZeD.Atoms.covered(loose) == false)
LIST = { charWin.javaObject, hud.javaObject }
NOW = NOW + 100
check("only a HUD layer over it: not covered", ZeD.Atoms.covered(list) == false)
-- one read per still pointer: a window that opens shows within 30 ms
LIST = { charWin.javaObject, kmap.javaObject }; NOW = NOW + 100; ZeD.Atoms.covered(list)
LIST = { charWin.javaObject }; check("a still pointer: the read stands", ZeD.Atoms.covered(list) == true)
LIST = { charWin.javaObject, kmap.javaObject }; kmap.vis = false; NOW = NOW + 100; ZeD.Atoms.covered(list); kmap.vis = true
NOW = NOW + 5
check("within 30 ms the read stands", ZeD.Atoms.covered(list) == false)
NOW = NOW + 30
check("after 30 ms the map covers it", ZeD.Atoms.covered(list) == true)

print("hover_covered_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
