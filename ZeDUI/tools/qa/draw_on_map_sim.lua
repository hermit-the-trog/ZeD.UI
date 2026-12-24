-- ZeDUI/tools/qa/draw_on_map_sim.lua  (1.2, Dec 10 2026): Draw On The Map's tools on a paper map (its craftable Drawing
-- Paper is a blank one), no game running. Runs the real ModSupport/DRAW_ON_MAP.lua: a stroke on a paper map goes on that
-- paper and never on the world map; one on the world map goes on the world's; a pen is needed on both.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/draw_on_map_sim.lua
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
require = function() end
getActivatedMods = function() return { size = function() return 1 end, get = function() return "\\DRAW_ON_MAP" end } end
local NOW, CLIENT = 0, false
getTimestampMs = function() return NOW end
isMouseButtonDown = function() return true end
isClient = function() return CLIENT end
ISMap = { SCALE = 0.666 }

local function store()
    local s = { list = {} }
    function s:getSymbolCount() return #self.list end
    function s:addTexture(tex, x, y)
        local sym = { tex = tex, x = x, y = y, setRGBA = function() end, setAnchor = function() end, setScale = function() end }
        self.list[#self.list + 1] = sym
        return sym
    end
    function s:hitTest() return #self.list - 1 end
    function s:getSymbolByIndex(i) return self.list[i + 1] end
    function s:removeSymbolByIndex(i) table.remove(self.list, i + 1) end
    return s
end
local WORLD, PEN, EXT = store(), true, nil
ZeD = { tr = function(k) return k end, T = { px = function(n) return n end },
    MapNotes = { api = function() return WORLD end, panelAPI = function(mp) return mp.store end, canModify = function() return true end, sync = function() end },
    MapsTab = { ink = function() return { write = PEN, erase = true } end, inkColor = function() return { r = 1, g = 0, b = 0 }, 1 end,
        putDownTool = function() end, say = function() end, addExtension = function(_, x) EXT = x end },
    MapsTabExt = { pointer = function() return 5, 5 end } }
local S = assert(loadfile("42/media/lua/client/ZeD/ModSupport/DRAW_ON_MAP.lua"))
S()
S = ZeD.ModSupport.DRAW_ON_MAP

local function map(paper)
    local m = { mapAPI = {}, store = store() }
    function m.mapAPI:uiToWorldX(x) return x end
    function m.mapAPI:uiToWorldY(_, y) return y end
    if paper then m._paperItem = {} end
    return m
end
ok(EXT.paper == true, "the tools are on a paper map too (MapsTabExt leaves others out)")

local win, paper, world = {}, map(true), map(false)
S.arm(win, "draw")
ok(EXT.armed(win) == true, "the pencil is up")
EXT.mouseDown(paper, win, 10, 10); EXT.mouseMove(paper, win, 30, 10); EXT.mouseUp(paper, win, 40, 10)
ok(#paper.store.list > 3 and #WORLD.list == 0, "a stroke on the paper is the paper's", #paper.store.list .. " / " .. #WORLD.list)
local n = #paper.store.list
EXT.mouseDown(world, win, 10, 10); EXT.mouseUp(world, win, 40, 10)
ok(#WORLD.list > 3 and #paper.store.list == n, "a stroke on the world map is the world's")

S.arm(win, "erase")
local was = #WORLD.list
EXT.mouseDown(paper, win, 10, 10); EXT.drawMap(paper, win)
ok(#paper.store.list < n and #WORLD.list == was, "the eraser on the paper takes the paper's")
EXT.mouseUp(paper, win, 10, 10)

-- ON A SERVER (c45-S5): a shared mark is taken off by asking, and stays till the answer. The game sends 300 map
-- messages a second and lets the rest go, so each mark is asked for once, and again only after a second.
CLIENT = true
local shared, sent, sentFor = map(false), 0, {}
local x1, m1, m2 = 10, { isShared = function() return true end, isText = function() return false end }, { isShared = function() return true end, isText = function() return false end }
shared.store.list = { m1, m2 }
function shared.store:hitTest(x) return x < 100 and 0 or 1 end
function shared.store:sendRemoveSymbol(sym) sent = sent + 1; sentFor[sym] = (sentFor[sym] or 0) + 1 end
ZeD.MapsTabExt.pointer = function() return x1, 10 end
EXT.mouseDown(shared, win, 10, 10)
for _ = 1, 30 do EXT.drawMap(shared, win); NOW = NOW + 16 end      -- (half a second on the first mark, no answer yet)
ok(sent == 1 and sentFor[m1] == 1, "a shared mark is asked for once while the server answers", sent)
x1 = 300
for _ = 1, 5 do EXT.drawMap(shared, win); NOW = NOW + 16 end
ok(sentFor[m2] == 1, "the next mark swept is asked for too", sentFor[m2])
x1, NOW = 10, NOW + 1000
EXT.drawMap(shared, win)
ok(sentFor[m1] == 2, "no answer in a second: asked again", sentFor[m1])
EXT.mouseUp(shared, win, 10, 10)
EXT.mouseDown(shared, win, 10, 10); EXT.drawMap(shared, win)
ok(sentFor[m1] == 3, "a new press asks at once", sentFor[m1])
EXT.mouseUp(shared, win, 10, 10)
ok(#shared.store.list == 2, "a shared mark is never taken off here alone")
m1.isShared = function() return false end
EXT.mouseDown(shared, win, 10, 10); EXT.drawMap(shared, win); EXT.mouseUp(shared, win, 10, 10)
ok(shared.store.list[1] ~= m1, "a mark of your own is taken off at once")
CLIENT = false

PEN = false
S.arm(win, "line")
ok(EXT.armed(win) ~= true or S.state(win).tool ~= "line", "no pen, no line")
print(string.format("draw_on_map_sim: %d checks, %d failed", checks, failed))
os.exit(failed > 0 and 1 or 0)
