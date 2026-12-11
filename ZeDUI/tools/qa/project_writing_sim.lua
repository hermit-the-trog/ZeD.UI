-- ZeDUI/tools/qa/project_writing_sim.lua  (1.2, Dec 11 2026): Project Writing's freehand ink on ZeD's map
-- (ModSupport/ProjectWriting.lua through MapsTabExt's drawMap), no game running. Stand-ins for the mod's NW_MapDoc,
-- NW_Brush and NW_NetClient and for ZeD's map panel.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/project_writing_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local CLOCK, EXT, RENDERED, READS, STORE
local function fresh(active, withMod)
    CLOCK, EXT, RENDERED, READS, PRINTED = 5000, nil, {}, 0, {}
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getTimestampMs = function() return CLOCK end
    getSpecificPlayer = function() return { getPlayerNum = function() return 0 end } end
    ZeD = { MapsTab = { addExtension = function(id, def) EXT = def; def.id = id end } }
    NW_MapDoc, NW_Brush, NW_NetClient = nil, nil, nil
    if withMod then withMod() end
    assert(loadfile(ROOT .. "ModSupport/ProjectWriting.lua"))()
    return ZeD.ModSupport and ZeD.ModSupport.ProjectWriting
end
local function theMod()
    STORE = { world = { { w = 3, c = "blue", pts = { 1, 1, 2, 2 } } }, paper = { { w = 2, c = "red", pts = { 5, 5, 6, 6 } } } }
    NW_MapDoc = { strokes = function(stand, player)
        READS = READS + 1
        return stand.mapObj and STORE.paper or STORE.world
    end }
    NW_Brush = { ZOOM_REF = 18, penScale = function(z, ref) return z / ref end,
        render = function(ui, s, toX, toY, pen) RENDERED[#RENDERED + 1] = { ui = ui, s = s, x = toX(s.pts[1], s.pts[2]), pen = pen } end }
    NW_NetClient = { strokes = function() return { { w = 3, c = "black", pts = { 9, 9, 8, 8 } } } end }
end
local api = { getZoomF = function() return 18 end, getBaseZoom = function() return 9 end,
              worldToUIX = function(_, x) return x * 10 end, worldToUIY = function(_, _, y) return y * 10 end }
local win = { _playerObj = { getPlayerNum = function() return 0 end } }

-- without the mod: nothing registered
fresh({ "ZeD_UI" })
ok(EXT == nil, "no mod: no map extension")

-- with the mod
local S = fresh({ "ZeD_UI", "ProjectWriting" }, theMod)
ok(EXT and EXT.drawMap and EXT.paper == true, "an extension that draws on the map, paper maps too")
local mp = { mapAPI = api }
EXT.drawMap(mp, win)
ok(#RENDERED == 2, "the world map: the player's stroke and a shared one", #RENDERED)
ok(RENDERED[#RENDERED].s.c == "blue" and RENDERED[#RENDERED].x == 10, "the player's own ink, in the map's coordinates, on top")
ok(RENDERED[1].ui == mp and RENDERED[1].pen == 1, "drawn by the mod's brush on ZeD's map at its pen width")
EXT.drawMap(mp, win)
ok(READS == 1, "the store read once a second, not every frame", READS)
CLOCK = CLOCK + 1000
EXT.drawMap(mp, win)
ok(READS == 2, "read again after a second (ink added on the game's map shows)", READS)

-- a paper map: its own ink, no shared strokes, its own zoom
RENDERED = {}
local paper = { mapAPI = api, _paperItem = {} }
EXT.drawMap(paper, win)
ok(#RENDERED == 1 and RENDERED[1].s.c == "red", "a paper map: the item's ink only", #RENDERED)
ok(RENDERED[1].pen == 2, "a paper map's pen follows its own base zoom", RENDERED[1].pen)

-- the mod's errors: said once, left alone after three
NW_Brush.render = function() error("boom") end
for _ = 1, 5 do EXT.drawMap(mp, win) end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("[ZeD] ProjectWriting: ", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)
local n = READS
CLOCK = CLOCK + 5000
EXT.drawMap(mp, win)
ok(READS == n, "after three errors nothing is asked")

print = realPrint
print(string.format("project_writing_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
