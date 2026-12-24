-- ZeDUI/tools/qa/fx_mapkey.lua  (Dec 24 2026, QA; tag fx_mapkey): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua, on a
-- small screen (-Mode windowed -Width 1280 -Height 800; fx_mapkey.txt). Two faults the release test found at that size after punch 351:
-- 1. Maps, Survey, Key, Symbols: the key's panel stays inside the map (it was 199 tall on a map of 192).
-- 2. a note set down at the controller's cursor: with the tool put away the note's strip goes, the map grows, and the note should still
--    lie within the cursor's reach (MapsTab.gpFindAnnotAtCursor). It says how far the note is from the cursor before and after.
-- PUTS BACK: the map's style, its key and its page, the note, the tab, the windows. PICTURES: zqa_fx_mapkey_1_symbols_<size>, _2_note_<size>.
if not RT then error("fx_mapkey: rt_kit.lua first") end
local Q = RT.make("fx_mapkey")
Q.maxMs = 60000
local p, pn = RT.p, RT.pn
local MT, N = ZeD.MapsTab, ZeD.MapNotes
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local S = { ok = true }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail) if not ok then S.ok = false; Q.check(false, what, detail) end; return ok end
local function win() return RT.ww() end
local function map() local w = win(); return w and w._worldMapPanel end
local function zone(list, id) for _, z in ipairs((win() or {})[list] or {}) do if z.id == id then return z end end return nil end
local function ext(id) local z = zone("_mapExtZones", id); if z then ZeD.MapsTabExt.onClick(win(), z.x + 2, z.y + 2) end; return z ~= nil end
local function shoot(name) getCore():TakeFullScreenshot("zqa_fx_mapkey_" .. name .. "_" .. SIZE .. ".png") end
local function off()
    local m = map()
    local x, y = m.mapAPI:worldToUIX(S.note:getWorldX(), S.note:getWorldY()), m.mapAPI:worldToUIY(S.note:getWorldX(), S.note:getWorldY())
    return math.sqrt((x - m._gpCursorX) ^ 2 + (y - m._gpCursorY) ^ 2)
end
local function r1(n) return string.format("%.1f", n) end

Q.step(20, function()
    ZEDQA_HOME("fx_mapkey")
    S.was = RT.isOpen()
    RT.pairOpen()
    RT.give("Base.Pencil")
    RT.worldTab("maps")
end)
waitFor(10, 400, function() local m = map(); return m ~= nil and m:isReallyVisible() and not m._styleWanted end, function(ok)
    if not need(ok, "set-up: the Maps tab draws its map") then return end
    S.style, S.page, S.open = map().style, win()._mapKeyPage, win()._mapKeyOpen
    MT.setStyle(win(), "survey")
end)
waitFor(20, 400, function() local m = map(); return m.style == "survey" and not m._styleWanted and zone("_mapExtZones", "map:ext:key") ~= nil end, function(ok)
    if not need(ok, "set-up: the Survey map and its Key button are up") then return end
    win()._mapKeyOpen = false
    ext("map:ext:key")
end)
waitFor(5, 200, function() return zone("_mapExtZones", "map:key:page:symbols") ~= nil end, function(ok)
    if need(ok, "set-up: the Key button opens the key") then ext("map:key:page:symbols") end
end)
step(10, function()
    local z, m = zone("_mapExtZones", "map:key:panel"), map()
    if not need(z ~= nil, "set-up: the key's Symbols page is up") then return end
    Q.check(z.h <= m:getHeight() and z.w <= m:getWidth(), "Maps, Survey, Key, Symbols: the key fits on the map",
        "the key " .. r1(z.w) .. " by " .. r1(z.h) .. ", the map " .. m:getWidth() .. " by " .. m:getHeight() .. ", scale " .. tostring(ZeD.T.scale))
end)
step(20, function() shoot("1_symbols") end)
Q.waitMs(1500)
step(5, function()
    ext("map:key:close")
    local m = map()
    m.mapAPI:centerOn(p:getX() - 60, p:getY() - 60)
    m:_zoomTo(18)
    S.words = "QA map note " .. tostring(ZombRand(100000))
    win()._mapActiveTool = "text"
end)
step(60, function() if win()._mapTextEntry then win()._mapTextEntry:setText(S.words) end end)
step(10, function()
    local m = map()
    m:seedGpCursor()
    m._gpCursorX, m._gpCursorY = math.floor(m:getWidth() / 2), math.floor(m:getHeight() / 2)
    S.h1 = m:getHeight()
    MT.gpPlaceAtCursor(win())
    S.note = N.findByText(S.words)
    if S.note and S.note.sym then S.note = S.note.sym end
    need(S.note ~= nil, "set-up: the note is set down at the cursor")
end)
step(10, function() S.d1 = off(); win()._mapActiveTool = nil end)
step(20, function()
    local hit = MT.gpFindAnnotAtCursor(win())
    Q.check(hit ~= nil and N.textOf(hit.sym) == S.words, "Maps, controller: with the note tool put away the cursor still finds the note it set down",
        "the note lies " .. r1(S.d1) .. " from the cursor with the tool in hand, " .. r1(off()) .. " after, the reach " .. ZeD.T.px(16)
        .. "; the map " .. S.h1 .. " tall with the note's strip, " .. map():getHeight() .. " without")
    shoot("2_note")
end)
Q.waitMs(1500)
Q.mark()
Q.step(5, function()
    local w = win()
    w._mapActiveTool = nil
    if S.note then pcall(function() N.remove(S.note, N.api()) end) end
    Q.check(S.words == nil or N.findByText(S.words) == nil, "put back: the note is gone")
    w._mapKeyOpen, w._mapKeyPage = S.open, S.page
    if S.style then MT.setStyle(w, S.style) end
    RT.worldTab("loot")
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
