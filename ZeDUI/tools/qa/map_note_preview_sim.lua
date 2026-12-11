-- ZeDUI/tools/qa/map_note_preview_sim.lua  (Dec 10 2026; the Maps tab's note under the pointer)
-- The REAL _previewMark, cut out of MapsTab.lua, with the real MapNotes.lua on a stub of the game's map. The engine
-- draws a written note at: the note's scale x the map's world scale x the note letters' line height (40) over the
-- font's own height (WorldMapTextSymbol.getDisplayScale, read from the game's jar, 42.23).
--   SIZE    the note under the pointer is drawn at the written note's size, at any zoom and font height
--   MARK    a symbol's preview keeps its size (the engine sizes those by the world scale alone)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/map_note_preview_sim.lua
-- It prints FAIL lines and a last line "map_note_preview_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]map_note_preview_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, got, want)
    checks = checks + 1
    local same = got == want
    if type(got) == "number" and type(want) == "number" then same = math.abs(got - want) < 1e-6 end
    if not same then
        failed = failed + 1
        print("FAIL " .. name .. " (" .. tostring(got) .. ", not " .. tostring(want) .. ")")
    end
end

ISMap = { SCALE = 0.666 }
dofile(Z .. "MapNotes.lua")
local f = io.open(Z .. "MapsTab.lua", "rb")
local src = f and string.gsub(f:read("*a"), "\r\n", "\n") or ""
if f then f:close() end
local a = string.find(src, "local function _previewMark(", 1, true)
local b = a and string.find(src, "\nend\n", a, true)
check("_previewMark is in MapsTab.lua", a ~= nil and b ~= nil, true)
local chunk = assert(loadstring(string.sub(src, a, b + 4) .. "return _previewMark\n", "=MapsTab.lua (cut)"))
local preview = chunk()

local worldScale, fontH, drawn = 1, 20, nil
local api = { getDisplayScale = function(_, layer, scale, zoom)
    if layer ~= "text-note" then error("another layer: " .. tostring(layer)) end
    return scale * (40 / fontH) * (zoom and worldScale or 1)
end }
local mp = {
    _zedNotesBound = true,
    mapAPI = { getWorldScale = function() return worldScale end, getSymbolsAPIv2 = function() return api end },
    javaObject = {
        DrawTextSdfRotated = function(_, layer, text, x, y, ax, ay, deg, s) drawn = s end,
        DrawSymbol = function(_, tex, x, y, w, h, deg, s) drawn = s end,
    },
    _annotTextures = { house = {} },
}
local ink = { r = 0, g = 0, b = 0 }
for _, zoom in ipairs({ 0.25, 1, 3 }) do
    for _, fh in ipairs({ 20, 27, 40 }) do
        worldScale, fontH, drawn = zoom, fh, nil
        preview(mp, "text", 10, 10, ink, 0.5, "Base here")
        check("SIZE: world scale " .. zoom .. ", letters " .. fh .. " px", drawn, 0.666 * (40 / fh) * zoom)
    end
    drawn = nil
    preview(mp, "house", 10, 10, ink, 0.5)
    check("MARK: world scale " .. zoom, drawn, 0.666 * zoom)
end

print("map_note_preview_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
