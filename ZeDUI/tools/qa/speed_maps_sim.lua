-- ZeDUI/tools/qa/speed_maps_sim.lua  (Dec 22 2026; the hunt for frame falls, the maps, Journal, fishing and vehicle files)
-- Each kept answer in these files against the work it stands in for, on stubs of the game:
--   the answer is the one worked out afresh; nothing is asked again while nothing changed; each thing it hangs on drops it.
-- With the files as they were beside the new ones (a folder given as the first word, or ../base/) both are run and compared.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_maps_sim.lua [folder of the old copy]
-- It prints FAIL lines and a last line "speed_maps_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_maps_sim%.lua$", "")
local DIR = "42/media/lua/client/ZeD/"
local OLD = (arg and arg[1]) or (ROOT .. "../base/")
if not string.find(OLD, "[/\\]$") then OLD = OLD .. "/" end

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function read(root, file)
    local f = io.open(root .. DIR .. file, "rb")
    if not f then return nil end
    local s = string.gsub(f:read("*a"), "\r\n", "\n")
    f:close()
    return s
end
-- from `from` to the first `to` after it (`to` itself left out when it starts a comment line)
local function cut(src, from, to, what)
    local a = src and string.find(src, from, 1, true)
    local b = a and string.find(src, to, a, true)
    if what then check("found: " .. what, b ~= nil) end
    if not b then return "" end
    if string.find(to, "^\n%-%-") then return string.sub(src, a, b) end
    return string.sub(src, a, b + #to - 1)
end
local function run(code, name)
    local f, err = loadstring(code, "=" .. name)
    if not f then check(name .. " compiles", false, err); return nil end
    local r = { pcall(f) }
    check(name .. " runs", r[1], r[2])
    return r[2], r[3], r[4], r[5]
end
local oldNotes = read(OLD, "MapNotes.lua")
local haveOld = oldNotes ~= nil and not string.find(oldNotes, "marksOf", 1, true)
if not haveOld then print("(no copy of the files as they were: the new ones alone)") end

local NOW = 100000
function getTimestampMs() return NOW end
local realPrint = print
local function quietly(fn, ...)
    print = function() end
    local r = { pcall(fn, ...) }
    print = realPrint
    if not r[1] then error(r[2], 2) end
    return r[2]
end
local calls = 0
local function deep(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not deep(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

-- ---------------------------------------------------------------------------
-- MapNotes: the marks drawn light on the dark Survey map (c11-S2)
-- ---------------------------------------------------------------------------
local function notesPart()
    ISMap = { SCALE = 0.666 }
    Events = { OnPostUIDraw = { Add = function() end } }
    local function sym(r, g, b, mine, a)
        local s = { r = r, g = g, b = b, a = a or 1 }
        s.isUserDefined = function() calls = calls + 1; return mine end
        s.getRed = function() calls = calls + 1; return s.r end
        s.getGreen = function() calls = calls + 1; return s.g end
        s.getBlue = function() calls = calls + 1; return s.b end
        s.getAlpha = function() calls = calls + 1; return s.a end
        s.setRGBA = function(_, x, y, z, w) calls = calls + 1; s.r, s.g, s.b, s.a = x, y, z, w end
        return s
    end
    local function world(root)
        ZeD = {}
        dofile(root .. DIR .. "MapNotes.lua")
        local M = ZeD.MapNotes
        local survey = { key = function() return "dark" end }
        local syms = {}
        for i = 1, 300 do syms[i] = sym(0.2, 0.2, 0.2, false) end                 -- the map's own labels
        for i = 1, 40 do
            local k = M.INKS[(i % #M.INKS) + 1]
            syms[300 + i] = sym(k.r, k.g, k.b, true, 0.5 + i / 100)
        end
        syms[341] = sym(0.9, 0.5, 0, true)                                        -- no ink of the game's
        local api = { getSymbolCount = function() calls = calls + 1; return #syms end,
                      getSymbolByIndex = function(_, i) calls = calls + 1; return syms[i + 1] end }
        local mp = { style = "survey", _zedNotesBound = true, mapAPI = { getSymbolsAPIv2 = function() return api end } }
        return { M = M, syms = syms, mp = mp, frame = function()
            ZeD.MapNotes, ZeD.MapsSurvey = M, survey
            calls = 0
            M.lighten(mp)
            local c = calls
            local drawn = {}
            for i, s in ipairs(syms) do drawn[i] = { s.r, s.g, s.b, s.a } end
            calls = c
            M.unlighten()
            c = calls
            local own = {}
            for i, s in ipairs(syms) do own[i] = { s.r, s.g, s.b, s.a } end
            return drawn, own, c
        end }
    end
    local n = world(ROOT)
    local o = haveOld and world(OLD) or nil
    local function each(fn) fn(n); if o then fn(o) end end
    local function both(what)
        local d, own, c = n.frame()
        if o then
            local d2, own2 = o.frame()
            check("marks, " .. what .. ": drawn as before", deep(d, d2))
            check("marks, " .. what .. ": put back as before", deep(own, own2))
        end
        return c
    end
    both("first frame")
    local c = both("the same marks")
    check("marks: six questions a mark and none a label", c <= 41 * 6 + 24 + 1, c)
    each(function(w) w.syms[301].r, w.syms[301].g, w.syms[301].b = 0.9, 0.5, 0 end)
    local d = n.frame()
    check("marks: one recolored is drawn in its color on that frame", d[301][1] == 0.9 and d[301][2] == 0.5)
    both("one recolored")
    each(function(w) local k = w.M.INKS[1]; w.syms[#w.syms + 1] = sym(k.r, k.g, k.b, true, 1) end)
    both("one added")
    each(function(w) table.remove(w.syms, 310) end)
    both("one removed")
    each(function(w)
        table.remove(w.syms, 305)
        local k = w.M.INKS[2]
        w.syms[#w.syms + 1] = sym(k.r, k.g, k.b, true, 1)
    end)
    for _ = 1, math.ceil(#n.syms / 24) + 1 do n.frame() end
    both("one removed and one added in the same frame, within a turn of the check")
    -- (while the map was away: a mark is gone and another come, and the gone one's object stands for a third mark)
    for _ = 1, 30 do NOW = NOW + 8; n.frame() end
    both("the map shown for a while")
    each(function(w)
        local i = 320
        local gone = table.remove(w.syms, i)
        local k = w.M.INKS[3]
        w.syms[#w.syms + 1] = sym(k.r, k.g, k.b, true, 1)
        local x = w.syms[i + 5]   -- (the engine's wrappers: two objects, one mark under them)
        gone.getRed = function() calls = calls + 1; return x.r end
        gone.getGreen = function() calls = calls + 1; return x.g end
        gone.getBlue = function() calls = calls + 1; return x.b end
        gone.setRGBA = function(_, r, g, b, a) calls = calls + 1; x.r, x.g, x.b, x.a = r, g, b, a end
    end)
    NOW = NOW + 1000
    both("the map shown again, one mark gone and another come")
    local item = {}
    MapItem = { getSingleton = function() return item end }
    check("a kept map of this world is used", n.M.isBound({ _zedItem = item }) == true)
    check("one of another world is not", n.M.isBound({ _zedItem = {} }) == false and n.M.isBound({}) == false)
end
notesPart()

-- ---------------------------------------------------------------------------
-- MapsTab: the pens (c12-S3)
-- ---------------------------------------------------------------------------
local function pensPart()
    ItemTag = { get = function(l) return "tag:" .. l end, ERASER = "tag:eraser" }
    ResourceLocation = { of = function(s) return s end }
    CharacterTrait = { ILLITERATE = "ill" }
    ZeD = {}
    local TYPES = { "Base.Pencil", "Base.Pen", "Base.BluePen", "Base.RedPen", "Base.GreenPen" }
    local PENS = "local MAP_COLOR_PENS = {}\nfor i, t in ipairs({ 'Base.Pencil', 'Base.Pen', 'Base.BluePen', 'Base.RedPen', 'Base.GreenPen' }) do MAP_COLOR_PENS[i] = { item = t } end\n"
    local function load(root, what)
        return run(PENS .. cut(read(root, "MapsTab.lua"), "local function _invHasPen", "\n-- vanilla's line over the character's head", what)
            .. "\nreturn _mapInk", "the pens in " .. root)
    end
    local walks = 0
    local function player(has)
        local inv = { containsTagRecurse = function(_, t) walks = walks + 1; return has[t] == true end,
                      containsTypeRecurse = function(_, t) walks = walks + 1; return has[t] == true end }
        return { getInventory = function() return inv end, hasTrait = function() return has.ill == true end }
    end
    local ink = load(ROOT, "the pens")
    local oldInk = haveOld and load(OLD) or nil
    local has = { ["Base.Pen"] = true }
    local p = player(has)
    local function same(a, what)
        local ok, write = true, false
        for i, t in ipairs(TYPES) do
            local want = has[t] == true or has["tag:" .. t] == true
            write = write or want
            ok = ok and a.pen[i] == want
        end
        ok = ok and a.write == write and a.erase == (has["Base.Eraser"] == true or has["tag:eraser"] == true) and a.literate == not has.ill
        check("pens, " .. what, ok)
        if oldInk then
            local b = oldInk(p, true)
            check("pens, " .. what .. ": as the old file reads them",
                deep(a.pen, b.pen) and a.write == b.write and a.erase == b.erase and a.literate == b.literate)
        end
    end
    same(ink(p), "first look")
    local most, total = 0, 0
    has["Base.Pen"], has["Base.RedPen"], has["Base.Eraser"] = nil, true, true
    for _ = 1, 140 do
        NOW = NOW + 8
        walks = 0
        ink(p)
        most, total = math.max(most, walks), total + walks
    end
    check("pens: two walks of the bags in a frame at most", most <= 2, most)
    check("pens: about one round a second with no tool in hand", total <= 15, total)
    same(ink(p), "changed, a second later")
    has["Base.RedPen"], has["tag:Base.BluePen"] = nil, true
    for _ = 1, 38 do NOW = NOW + 8; ink(p, nil, true) end
    same(ink(p, nil, true), "changed, a quarter second later with a tool in hand")
    has["Base.Eraser"] = nil
    same(ink(p, true), "an action asks at once")
    local two = player({ ["Base.GreenPen"] = true })
    local b = ink(two)
    walks = 0
    ink(p); ink(two); ink(p)
    check("pens: two players keep an answer each", walks == 0 and ink(two).pen[5] and not ink(p).pen[5] and b == ink(two), walks)
    NOW = NOW + 60000
    has["Base.Pencil"] = true
    same(ink(p), "the tab shown again after a while")
end
pensPart()

-- ---------------------------------------------------------------------------
-- MapsTab: the kept maps (c12-S1) and a map that cannot be built (c12-S5)
-- ---------------------------------------------------------------------------
local function keptMaps()
    local made, gone, bound = 0, {}, true
    GONE = function(m) gone[#gone + 1] = m end
    ZeD = { MapsTab = { _openPops = {} }, T = {}, uiSound = function() end, MapNotes = { isBound = function() return bound end } }
    ZeD_WorldMap = { new = function(_, x, y, w, h, who)
        made = made + 1
        local m = { playerObj = who }
        for _, f in ipairs({ "initialise", "instantiate", "setX", "setY", "setWidth", "setHeight" }) do m[f] = function() end end
        m.setVisible = function(s, v) s.vis = v end
        m.detachFromParent = function(s) s.parent = nil end
        m._reopen = function(s) s.reopened = (s.reopened or 0) + 1; if s.bad then error("bad") end end
        return m
    end }
    local src = read(ROOT, "MapsTab.lua")
    local step = run("local MAP_RETRY_MS = 1000\n"
        .. "local Ext = { isPopout = function(w, p) return p.pop == true end, mapMade = function() end, mapGone = function(m) GONE(m) end }\n"
        .. "ZeD.MapsTab._spare, ZeD.MapsTab._drawerMap, ZeD.MapsTab._ready = {}, {}, {}\n"
        .. cut(src, "function ZeD.MapsTab.closePopout(win, keepWorld)", "\nend\n", "closePopout")
        .. "return function(win, panel)\nlocal x, mapY, w, mapH = 0, 0, 10, 10\n"
        .. cut(src, "    local retry = win._worldMapFailed",
            "            win._worldMapFailed, win._worldMapFailedAt, win._worldMapWait = false, nil, nil\n        end\n    end\n", "the map step") .. "end", "the map step")
    if not step then return end
    local who = { playSoundLocal = function() end }
    local function drawer() return { addChild = function(pn, m) m.parent = pn end } end
    local function pop() local d = drawer(); d.pop = true; d.removeFromUIManager = function() end; return d end
    local function unfold(win)   -- (what openPopout leaves)
        win._worldMapPanelInline, win._worldMapPanel, win._mapPopout = win._worldMapPanel, nil, pop()
        step(win, win._mapPopout)
    end
    local w1, d1 = { _playerObj = who }, drawer()
    step(w1, d1)
    local dm = w1._worldMapPanel
    check("the drawer's map is made", made == 1 and dm ~= nil and dm.parent == d1)
    step(w1, d1)
    check("and stays", made == 1 and w1._worldMapPanel == dm and dm.reopened == nil)
    unfold(w1)
    local um = w1._worldMapPanel
    check("the unfolded map is made", made == 2 and um ~= dm)
    ZeD.MapsTab.closePopout(w1, true)
    check("folded: the drawer's map is back", w1._worldMapPanel == dm)
    unfold(w1)
    check("unfolded again: the same map", made == 2 and w1._worldMapPanel == um and um.reopened == 1)
    ZeD.MapsTab.closePopout(w1, true)            -- the World window closes with the map unfolded: the drawer's is still its own
    local w2, d2 = { _playerObj = who }, drawer()
    step(w2, d2)
    check("a new World window takes the drawer's map", made == 2 and w2._worldMapPanel == dm and dm.parent == d2 and dm._parentWin == w2)
    check("and the old window let go of it, the extensions told", w1._worldMapPanel == nil and gone[#gone] == dm)
    unfold(w2)
    check("and the unfolded one", made == 2 and w2._worldMapPanel == um)
    ZeD.MapsTab.closePopout(w2, true)
    local g = #gone
    ZeD.MapsTab.closePopout(w2, true)            -- the World window closes, no map unfolded
    check("closing with the map folded lets go of it once", w2._worldMapPanel == nil and dm.parent == nil and #gone == g + 1)
    ZeD.MapsTab.closePopout(w2, true)
    check("closing with nothing to put away is nothing", #gone == g + 1)
    local w3 = { _playerObj = {} }
    step(w3, drawer())
    check("another character gets a new map", made == 3 and w3._worldMapPanel ~= dm)
    bound = false
    local w4 = { _playerObj = w3._playerObj }
    step(w4, drawer())
    check("another world gets a new map", made == 4)
    bound = true
    w4._worldMapPanel.bad = true
    local w5 = { _playerObj = w3._playerObj }
    step(w5, drawer())
    check("a kept map that fails is let go and a new one made", made == 5 and w5._worldMapPanel ~= nil and not w5._worldMapPanel.bad)
    local w6 = { _playerObj = w3._playerObj, playerNum = 1 }
    step(w6, drawer())
    check("the other player's window has its own", made == 6 and w6._worldMapPanel ~= w5._worldMapPanel)

    do
    -- (the drop hunt, Dec 22 2026) the map made as the game started: whichever opens first takes it, once
    local function ready(p) local m = ZeD_WorldMap:new(0, 0, 9, 9, p); m._zedReady = true; ZeD.MapsTab._ready[0] = m; return m end
    ZeD.MapsTab._spare, ZeD.MapsTab._drawerMap = {}, {}
    local r1, n0 = ready(who), made
    local w6 = { _playerObj = who }
    step(w6, drawer())
    check("the tab takes the map made ahead", made == n0 and w6._worldMapPanel == r1 and r1.reopened == 1 and ZeD.MapsTab._ready[0] == nil)
    check("and keeps it for the next World window", ZeD.MapsTab._drawerMap[0] == r1 and not r1._isPopoutMap)
    unfold(w6)
    check("the unfolded map is then its own", made == n0 + 1 and w6._worldMapPanel ~= r1)
    ZeD.MapsTab._spare, ZeD.MapsTab._drawerMap = {}, {}
    local r2, n1 = ready(who), made
    local w7 = { _playerObj = who }
    unfold(w7)
    check("the unfolded map takes it when it opens first", made == n1 and w7._worldMapPanel == r2 and r2._isPopoutMap == true)
    ZeD.MapsTab.closePopout(w7, true)
    check("and keeps it between unfolds", ZeD.MapsTab._spare[0] == r2 and ZeD.MapsTab._drawerMap[0] == nil)
    ZeD.MapsTab._spare, ZeD.MapsTab._drawerMap = {}, {}
    ready({})
    local n2 = made
    local w8 = { _playerObj = who }
    step(w8, drawer())
    check("not another character's", made == n2 + 1 and not w8._worldMapPanel._zedReady and ZeD.MapsTab._ready[0] == nil)
    end
    ZeD_WorldMap.new = function() made = made + 1; error("no map") end
    local w7, tries = { _playerObj = who, playerNum = 2 }, {}
    made = 0
    local t0 = NOW
    quietly(function()
        for _ = 1, 1300 do
            local before = made
            step(w7, drawer())
            if made > before then tries[#tries + 1] = NOW - t0 end
            NOW = NOW + 100
        end
    end)
    check("a map that fails is tried after 1, 2, 4 seconds and on to half a minute",
        tries[1] == 0 and tries[2] == 1000 and tries[3] == 3000 and tries[4] == 7000 and tries[#tries] - tries[#tries - 1] == 30000,
        table.concat(tries, " "))
end
keptMaps()

-- A kept map shown again (ZeD_WorldMap:_reopen): what changed on the player's other map while it was away.
local function reopened()
    local admin, watched, asked = true, 0, 0
    ZeD = { MapsTab = {}, Scale = { root = function() return 1 end }, MapsSurvey = { watch = function() watched = watched + 1 end } }
    ZeD_WorldMap = { _zoomTo = function() end, requestStyle = function(m, st) asked = asked + 1; m.style = st; m._styleWanted = m.held and st or nil end }
    ADMIN = function() return admin end
    local src = read(ROOT, "MapsTab.lua")
    run("local function savedStyle(md) return md.ZeD_MapStyle or 'survey' end\n" .. cut(src, "function ZeD_WorldMap:_reopen()", "\nend\n", "_reopen")
        .. "function ZeD.MapsTab.isMapAdmin() return ADMIN() end\n"
        .. cut(src, "ZeD.MapsTab._adminKeep = ", "\n-- the menu at (absX", "the admin's switches"), "a kept map shown again")
    local md = {}
    local who = { getModData = function() return md end, getX = function() return 1 end, getY = function() return 2 end, getPlayerNum = function() return 0 end }
    local function map()
        local on = { HideUnvisited = true }
        local m = { playerObj = who, style = "survey", on = on, mapAPI = { setBoolean = function(_, k, v) on[k] = v end, centerOn = function() end } }
        return setmetatable(m, { __index = ZeD_WorldMap })
    end
    local function flip(m, field)   -- (as the admin's menu does)
        m._adminTaken = true
        m[field] = not m[field] or nil
        ZeD.MapsTab.applyAdminView(m)
    end
    local a, b = map(), map()
    flip(a, "_adminShowAll")
    b:_reopen()
    check("a map shown again: the whole map, switched on on the other one", b.on.HideUnvisited == false and b._adminShowAll == true)
    flip(b, "_adminShowAll"); flip(b, "_adminCellGrid")
    a:_reopen()
    check("and the other way: off again, and a grid on", a.on.HideUnvisited == true and a.on.CellGrid == true and a._adminShowAll == nil)
    flip(a, "_adminCellGrid")
    b:_reopen()
    check("all off on one: off on the other, and none kept", b.on.CellGrid == false and not b._adminViewOn and ZeD.MapsTab.adminKept(b) == nil)
    flip(a, "_adminShowAll")
    admin = false
    b:_reopen()
    check("someone no longer an admin gets the plain map", b.on.HideUnvisited == true and ZeD.MapsTab.adminKept(b) == nil)
    watched, asked = 0, 0
    b:_reopen()
    check("a map shown again: Survey's colors looked at before it is drawn", watched == 1 and asked == 0)
    md.ZeD_MapStyle, b.held = "color", true
    b:_reopen()
    check("not while another style waits for its turn", asked == 1 and b.style == "color" and watched == 1)
end
reopened()

-- ---------------------------------------------------------------------------
-- MapsTab: the stash maps' bounds (c12-S4)
-- ---------------------------------------------------------------------------
local function stashPart()
    local sets = 0
    ZeD = { MapsTab = {} }
    ZeD_WorldMap = {}
    local bapi = { clearData = function() end, getStyleAPI = function() return { clear = function() end } end,
        getMinXInSquares = function() return 1 end, getMinYInSquares = function() return 2 end,
        getMaxXInSquares = function() return 3 end, getMaxYInSquares = function() return 4 end }
    UIWorldMap = { new = function() return { getAPIv3 = function() return bapi end } end }
    LootMaps = { Init = { A = function() sets = sets + 1 end, B = function() sets = sets + 1 end, Bad = function() sets = sets + 1; error("bad") end } }
    run(cut(read(ROOT, "MapsTab.lua"), "ZeD.MapsTab._stash = {", "\nend\n", "the stash maps"), "the stash maps")
    local m = setmetatable({}, { __index = ZeD_WorldMap })
    local a = m:getStashMapBounds("A")
    check("a stash map's bounds", a.x1 == 1 and a.y1 == 2 and a.x2 == 4 and a.y2 == 5)
    check("one is set up a frame", m:getStashMapBounds("B") == nil and sets == 1)
    m._stashAsked = nil
    check("the next on the next frame", m:getStashMapBounds("A") == a and m:getStashMapBounds("B").x1 == 1 and sets == 2)
    m._stashAsked = nil
    local bad = quietly(m.getStashMapBounds, m, "Bad")
    m._stashAsked = nil
    check("one that fails has no bounds and is not set up again", bad.x1 == nil and m:getStashMapBounds("Bad") == bad and sets == 3)
    check("a name with no map: no bounds", m:getStashMapBounds("None").x1 == nil and m:getStashMapBounds("None").x1 == nil)
    local m2 = setmetatable({}, { __index = ZeD_WorldMap })
    check("another map of ZeD's asks no more", m2:getStashMapBounds("A") == a and sets == 3)
    LootMaps.Init.A = function() sets = sets + 1 end
    check("a mod's new setup for a map is run", m2:getStashMapBounds("A") ~= a and sets == 4)
end
stashPart()

-- ---------------------------------------------------------------------------
-- MapsTabExt.onPaper (c12-S2), FlyerMap's places (c07-S3), MapsSurvey.watch (c11-S3)
-- ---------------------------------------------------------------------------
local function smallOnes()
    local function on(root, from)
        return run("local E = {}\n" .. string.gsub(cut(read(root, "MapsTabExt.lua"), from, "\nlocal function call(", "onPaper"), "\nlocal function call%($", "\n") .. "return E.onPaper", "onPaper in " .. root)
    end
    local new = on(ROOT, "local function paperOne")
    local old = haveOld and on(OLD, "function E.onPaper") or nil
    local mp, paperMap, win, paperWin = {}, { _paperItem = 1 }, {}, { _mapPaperItem = 1, _mapPopout = 1 }
    local cases = { { mp, win, false }, { paperMap, win, true }, { mp, paperWin, true }, { win, nil, false }, { paperWin, nil, true },
                    { "a", paperMap, true }, { { _mapPaperItem = 1 }, 5, false }, { nil, paperMap, false } }
    for i, t in ipairs(cases) do
        check("onPaper " .. i, new(t[1], t[2]) == t[3] and (not old or old(t[1], t[2]) == t[3]))
    end

    local function rects(root)
        return run("local _rects, _rectsFrom\nlocal function key(id, j, k) return id .. ':' .. j .. ':' .. k end\n"
            .. cut(read(root, "FlyerMap.lua"), "local function placeRects(defs)", "\nend\n", "placeRects") .. "return placeRects", "placeRects in " .. root)
    end
    local r = rects(ROOT)
    local good = { a = { location1 = { { x1 = 1, x2 = 2, y1 = 3, y2 = 4 } }, location2 = { { x1 = 5, x2 = 6, y1 = 7, y2 = 8 } } } }
    check("the flyers' places", deep(r(good), { 1, 3, 3, 5, "a:1:1", 5, 7, 7, 9, "a:2:1" }))
    if haveOld then check("the flyers' places as before", deep(r(good), rects(OLD)(good))) end
    local ok, out = pcall(r, { a = { location1 = { { x1 = 1 }, "no", { x1 = 1, x2 = 2, y1 = 3, y2 = 4 } } } })
    check("a bad row is passed over and the next one kept", ok and #out == 5 and out[5] == "a:1:3", out)

    local tries, faults, base, bad = 0, 0, "dark", true
    ZeD = { Safe = { fault = function() faults = faults + 1 end } }
    BASE = function() return base, false end
    RESTYLE = function(m) tries = tries + 1; if bad then error("no layer") end; m._zedSurveyKey = base end
    local W = run("local M = { key = function() return BASE() end, restyle = function(m) RESTYLE(m) end }\n"
        .. cut(read(ROOT, "MapsSurvey.lua"), "function M.watch(mp)", "\nend\n", "watch") .. "return M", "watch")
    local sm = { style = "survey" }
    for _ = 1, 5 do W.watch(sm) end
    check("a restyle that fails is tried once and told once", tries == 1 and faults == 1, tries)
    base = "light"; bad = false
    for _ = 1, 5 do W.watch(sm) end
    check("the next look is tried", tries == 2 and sm._zedSurveyKey == "light", tries)
    base = "dark"
    W.watch(sm)
    check("and the first look again", tries == 3 and sm._zedSurveyKey == "dark", tries)
end
smallOnes()

-- ---------------------------------------------------------------------------
-- The printed page and its words (c37-S2)
-- ---------------------------------------------------------------------------
local function printPart()
    function string.split(s, sep)
        local out, i = {}, 1
        while true do
            local a, b = string.find(s, sep, i, true)
            if not a then out[#out + 1] = string.sub(s, i); break end
            out[#out + 1] = string.sub(s, i, a - 1)
            i = b + 1
        end
        return out
    end
    function string.trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
    UIFont = { SdfOldRegular = "R", SdfOldBold = "B", SdfOldItalic = "I" }
    local measured = 0
    local tm = { getFontHeight = function() return 32 end, MeasureStringX = function(_, _, s)
        measured = measured + 1
        local n = 0
        for i = 1, #s do n = n + 9 + (s:byte(i) % 7) end
        return n
    end }
    function getTextManager() return tm end
    local TEXTS = {}
    function getTextOrNull(k) return TEXTS[k] end
    function getTexture(k) return k end
    local words = {}
    for i = 1, 260 do words[i] = ({ "the", "county", "road-", "Frankfort", "of", "storms", "and", "a" })[i % 8 + 1] end
    TEXTS.info = "<type:parent,width:805,height:910><type:texture,x:10,y:10,width:300,height:90,texture:pic>"
        .. "<type:text,x:400,y:40,pivotX:0.5,font:SdfOldBold>THE DAILY PAGE^SECOND ROW"
        .. "<type:text,x:40,y:120,autoWidth:360,font:SdfOldBold>STORM HITS KNOX COUNTY"
        .. "<type:text,x:40,y:200,autoWidth:360,font:SdfOldRegular>" .. table.concat(words, " ")
        .. "<type:text,x:500,y:300,autoWidth:200,scaleY:0.5,font:SdfOldItalic>a small line of print here"
    TEXTS.text = "STORM HITS KNOX COUNTY\\nFRANKFORT - The storm came.\\n[image] - A road\\n(continued on page 2)\\nMore, see page 3\\nPlain words."
    local m = { id = "p1", info = "info", text = "text" }
    local function load(root)
        ZeD = { paperTone = function(c) return c end, tr = function(k) return k end, upper = string.upper }
        dofile(root .. DIR .. "ZeD_PrintPage.lua")
        return ZeD.Print
    end
    local function paint(P, k)
        local log = {}
        local panel = setmetatable({}, { __index = function(_, name) return function(_, ...) log[#log + 1] = { name, ... } end end })
        P.draw(panel, P.page(m), 5, 7, k)
        return log
    end
    local function near(a, b)
        if #a ~= #b then return false end
        for i = 1, #a do
            for j = 1, math.max(#a[i], #b[i]) do
                local x, y = a[i][j], b[i][j]
                if type(x) == "number" and type(y) == "number" then
                    if math.abs(x - y) > 0.0001 then return false end
                elseif x ~= y then return false end
            end
        end
        return true
    end
    local P = load(ROOT)
    measured = 0
    local first = paint(P, 0.3)
    local setting = measured
    measured = 0
    local again = paint(P, 0.3)
    check("the page: painted again the same, nothing measured", near(first, again) and #first > 200 and measured == 0, measured)
    local w = P.words(m)
    check("the words: kept while the text is the same", P.words(m) == w and #w == 6 and w[1].kind == "head" and w[2].dateline == "FRANKFORT", #w)
    if haveOld then
        local O = load(OLD)
        measured = 0
        check("the page: as the old file paints it", near(first, paint(O, 0.3)))
        check("the page: setting it measures a tenth of what it did, or less", setting * 10 <= measured, setting .. " of " .. measured)
        check("the page at another size", near(paint(P, 1.25), paint(O, 1.25)))
        check("the words: as before", deep(P.words(m), O.words(m)))
    end
    TEXTS.text = "Another language."
    check("the words: another language is read", P.words(m)[1].text == "Another language." and #P.words(m) == 1)
    TEXTS.text = nil
    check("no words", #P.words(m) == 0)
end
printPart()

-- ---------------------------------------------------------------------------
-- The Vehicle tab's parts, the overall condition and the list's order (c13-S2)
-- ---------------------------------------------------------------------------
local function vehiclePart()
    local reads = 0
    local function part(id, cat, cond, o)
        local pt = { id = id, cond = cond, item = {} }
        local typ = { isEmpty = function() return false end }
        local function r(v) reads = reads + 1; return v end
        pt.getId = function() return r(pt.id) end
        pt.getCategory = function() return r(cat) end
        pt.getCondition = function() return r(pt.cond) end
        pt.getItemType = function() return r(not o.fixed and typ or nil) end
        pt.getInventoryItem = function() return r(pt.item or nil) end
        pt.getTable = function(_, k) return r(o[k]) end
        pt.getWindow = function() return r(nil) end
        pt.getDoor = function() return r(pt.door) end
        pt.isContainer = function() return r(false) end
        pt.getItemContainer = function() return r(nil) end
        pt.getArea = function() return r("") end
        return pt
    end
    local parts = { part("Frame", "nodisplay", 80, { fixed = true }) }
    for i = 1, 4 do
        parts[#parts + 1] = part("Tire" .. i, "tire", 50 + i, { install = {}, uninstall = {} })
        parts[#parts + 1] = part("Brake" .. i, "brakes", 60 + i, { install = {}, uninstall = { requireUninstalled = "Tire" .. i } })
    end
    for i = 1, 30 do parts[#parts + 1] = part("Part" .. i, i % 2 == 0 and "bodywork" or "engine", 100 - i, { install = {} }) end
    local car = { getId = function() return 7 end, getPartCount = function() return #parts end,
                  getPartByIndex = function(_, i) return parts[i + 1] end,
                  getPartById = function(_, id) for _, p in ipairs(parts) do if p.id == id then return p end end end }
    local testLang = false
    ZeD = { tr = function(k) return k end, trTestOn = function() return testLang end }
    function getText(k) return k end
    local function load(root)
        local s = read(root, "MechanicsTab.lua")
        local mine = root == ROOT
        local cached, overall, grouped = run("local MT = {}\nlocal CAT_RANK = { tire = 1, brakes = 2, bodywork = 3, engine = 4 }\n"
            .. "local function now() return getTimestampMs() end\nlocal function partName(id) return 'n' .. id end\nlocal function round(n) return n end\n"
            .. "local function catLabel(c) return c .. (ZeD.trTestOn() and '~' or '') end\nlocal function mechLevel(c) return c.lv end\n"
            .. cut(s, "local function isMissing(part)", string.find(s, "\n-- the name the player gave the car", 1, true) and "\n-- the name the player gave the car"
                or "\nlocal function vehicleName(", mine and "the parts" or nil):gsub("\nlocal function vehicleName%($", "")   -- (the stable line has no names for cars)
            .. "\n" .. cut(s, "local COND_LEVEL = 4", "\n-- The part that has to be dealt with", mine and "the list's order" or nil)
            .. "\nreturn cachedParts, overallCond, groupedParts", "the parts in " .. root)
        return { cached = cached, overall = overall, grouped = grouped }
    end
    local new, old = load(ROOT), haveOld and load(OLD) or nil
    if not new.cached then return end
    local chr = { lv = 5 }
    local function flat(gs)
        local o = {}
        for _, g in ipairs(gs) do
            o[#o + 1] = g.label
            for _, r in ipairs(g.rows) do
                o[#o + 1] = r.p.id .. "/" .. r.depth .. "/" .. r.p.cond .. "/" .. tostring(r.p.missing) .. "/" .. tostring(r.p.locked)
            end
        end
        return table.concat(o, " ")
    end
    local s = { sort = "section" }
    local function compare(what)
        local list = new.cached(s, car, chr)
        local got, ov = flat(new.grouped(s, list, chr)), new.overall(car, s)
        local f = { sort = s.sort }   -- (what a read of every part gives)
        check("parts, " .. what, got == flat(new.grouped(f, new.cached(f, car, chr), chr)), got)
        check("parts, " .. what .. ": the overall condition", ov == new.overall(car), ov .. " " .. new.overall(car))
        if old then
            f = { sort = s.sort }
            check("parts, " .. what .. ": as the old file lists them", flat(old.grouped(f, old.cached(f, car, chr), chr)) == got and old.overall(car) == ov)
        end
    end
    compare("first look")
    local g = new.grouped(s, s.partsCache.list, chr)
    local most = 0
    for _ = 1, 32 do NOW = NOW + 8; reads = 0; new.cached(s, car, chr); most = math.max(most, reads) end
    check("parts: the order is kept while nothing changed", new.grouped(s, s.partsCache.list, chr) == g)
    reads = 0
    new.cached({}, car, chr)
    check("parts: a frame reads a few parts, not all", most * 8 < reads, most .. " of " .. reads)
    reads = 0
    new.overall(car, s)
    check("parts: the overall condition asks the parts nothing more", reads == 0, reads)
    local function quarter() for _ = 1, 33 do NOW = NOW + 8; new.cached(s, car, chr) end end
    parts[5].cond = 3; parts[1].cond = 10
    quarter(); compare("two conditions changed, a quarter second later")
    parts[2].item = false
    quarter(); compare("a tire taken off")
    s.sort = "cond"
    compare("sorted by condition")
    parts[20].cond = 1
    quarter(); compare("sorted by condition, one changed")
    chr.lv = 1
    compare("the sort not earned")
    chr.lv = 5
    s.sort = "section"
    compare("by section again")
    testLang = true
    compare("the test language on")
    testLang = false
    s.sort = "cond"
    parts[12].door = { isLocked = function() return true end, isOpen = function() return false end, isLockBroken = function() return false end }
    quarter(); compare("a door locked")
    parts[#parts] = part("Part30", "engine", 44, { install = {} })
    quarter(); compare("another part in that place")
    parts[#parts + 1] = part("Extra", "engine", 5, { install = {} })
    compare("a part more")
    local held = s.partsCache
    s.partsCache = nil
    parts[7].cond = 2
    compare("after an action, all of them at once")
    check("parts: after an action all are read again", s.partsCache ~= held)
    for i = 1, 3 do NOW = NOW + 400; parts[3].cond = parts[3].cond - 1; compare("slow frame " .. i) end
    local other = { getId = function() return 8 end, getPartCount = car.getPartCount, getPartByIndex = car.getPartByIndex, getPartById = car.getPartById }
    held = s.partsCache
    new.cached(s, other, chr)
    check("parts: another car is read at once", s.partsCache ~= held and s.partsCache.vid == 8)
end
vehiclePart()

-- ---------------------------------------------------------------------------
-- The animal trailer's page (c13-S1)
-- ---------------------------------------------------------------------------
local function trailerPart()
    CharacterStat = { THIRST = "t", HUNGER = "h", STRESS = "s" }
    local asks = 0
    local function animal(id, kind)
        local a = { id = id, thirst = 0.1, kind = kind }
        a.getAnimalID = function() return id end
        a.getAnimalTrailerSize = function() asks = asks + 1; return 20 end
        a.isDead = function() asks = asks + 1; return false end
        a.getStats = function() return { get = function(_, w) asks = asks + 1; return w == "t" and a.thirst or 0 end } end
        return a
    end
    local list = { animal(1, "cow"), animal(2, "hen"), animal(3, "cow") }
    local jl = { size = function() return #list end, get = function(_, i) return list[i + 1] end }
    local vid = 9
    local v = { getId = function() return vid end, getAnimals = function() return jl end }
    AD_ = { getDisplayName = function(a) if a.bad then error("a mod's animal") end; return "n" .. a.id end, getStress = function() return 0 end, getHealth = function() return 90 end,
            getAnimalType = function(a) return a.kind end, isFemale = function() return true end, isBaby = function() return false end }
    ZeD = { T = { accent = { r = 1 }, info = { r = 2 }, text = { r = 3 }, textDim = { r = 4 } }, currentBase = "dark",
            colorBlend = function(a, b, k) return { a, b, k } end }
    local function load(root)
        local src = read(root, "MechTrailer.lua")
        return run("local TR = {}\nlocal THIRST_MIN, HUNGER_MIN = 0.3, 0.3\nlocal function H() return { now = getTimestampMs } end\n"
            .. "local function AD() return AD_ end\nlocal function txt(k, f) return f end\n"
            .. cut(src, "local function call(o, m, ...)", "\nend\n")
            .. cut(src, "local function animalId(a)", "\n-- Portrait for an animal", root == ROOT and "TR.prepare" or nil)
            .. "\nreturn TR.prepare", "TR.prepare in " .. root)
    end
    local new, old = load(ROOT), haveOld and load(OLD) or nil
    local s, chr = {}, {}
    local function same(what)
        local kept = s.trModels
        new(s, v, chr)
        check("trailer, " .. what .. ": made again", s.trModels ~= kept)
        if old then
            local o = {}
            old(o, v, chr)
            check("trailer, " .. what .. ": as before", deep(s.trModels, o.trModels) and deep(s.trColors, o.trColors) and deep(s.trGroups, o.trGroups))
        end
    end
    same("first look")
    check("trailer: the three animals in two kinds", #s.trModels == 3 and #s.trGroups == 2 and s.trGroups[1].size == 40)
    asks = 0
    local kept, boxes = s.trModels, s.trBoxes
    boxes.x = 1
    NOW = NOW + 200
    new(s, v, chr)
    check("trailer: nothing asked again within the quarter second", asks == 0 and s.trModels == kept and s.trBoxes == boxes, asks)
    list[1].thirst = 0.9
    NOW = NOW + 60
    same("one thirsty, a quarter second later")
    check("trailer: the containers are read again then", s.trBoxes.x == nil and s.trModels[1].tags[1].sev == "danger")
    list[4] = animal(4, "pig"); same("one put in")
    table.remove(list, 1); same("one taken out")
    list[1], list[2] = list[2], list[1]; same("two in each other's place")
    ZeD.T.accent = { r = 9 }; same("another accent")
    ZeD.currentBase = "light"; same("another theme")
    s.partsCache = { models = {} }; same("an action ended")
    vid = 10; same("another trailer")
    kept = s.trModels
    new(s, v, {})
    check("trailer: another character", s.trModels ~= kept)
    local s2 = {}
    list[1].bad = true
    local ok = pcall(new, s2, v, chr)
    list[1].bad = nil
    check("trailer: one that failed to read is read again on the next frame", not ok and pcall(new, s2, v, chr) and #s2.trModels == #list)
end
trailerPart()

-- ---------------------------------------------------------------------------
-- The Journal's look through the bags (c29-S2), a long log's lines, the recipe catalog in slices
-- ---------------------------------------------------------------------------
local function journalPart()
    local scans = 0
    ZeD = {}
    GATHER = { st = {}, scan = function() scans = scans + 1 end }
    local gather = run("local P = {}\nlocal function st() return GATHER.st end\nlocal function scan() GATHER.scan() end\nlocal function isRead() end\nlocal function readEntry() end\n"
        .. cut(read(ROOT, "ZeD_JournalReaders.lua"), "local function gather(win, force)", "\nend\n", "gather") .. "return gather", "gather")
    local win = { _playerObj = { getInventory = function() return {} end } }
    for _ = 1, 125 do
        for _ = 1, 3 do gather(win) end
        NOW = NOW + 8
    end
    check("Journal: two looks through the bags a second, asked three times a frame", scans == 2, scans)
    gather(win, true)
    check("Journal: at once when asked", scans == 3)

    local j = read(ROOT, "JournalTab.lua")
    ZeD = { T = { scale = 1 }, TM = { MeasureStringX = function(_, _, s) return #s * 6 end }, JournalTab = {} }
    WRAPS = 0
    local lineCount, wrapped = run("local function wrapText(t, f, w)\nWRAPS = WRAPS + 1\nlocal out, n = {}, math.floor(w / 6)\n"
        .. "while #t > 0 do out[#out + 1] = t:sub(1, n); t = t:sub(n + 1) end\nreturn out\nend\n"
        .. cut(j, "local _wrap = {", "\n--- An entry's height down", "the log's lines") .. "\nreturn lineCount, wrappedLines", "the log's lines")
    local e = { text = string.rep("words and ", 40) }
    local guess = lineCount(e, "F", 300, NOW)
    check("log: past the frame's time a guess, nothing wrapped", WRAPS == 0 and math.abs(guess - 8) <= 1, guess)
    check("log: with time, its real lines", lineCount(e, "F", 300, NOW + 3) == 8 and WRAPS == 1)
    check("log: known after that, time or none", lineCount(e, "F", 300, NOW) == 8 and #wrapped(e, "F", 300) == 8 and WRAPS == 1)
    e.text = "short"
    check("log: an entry rewritten is wrapped again", #wrapped(e, "F", 300) == 1 and WRAPS == 2)
    ZeD.T.scale = 2
    wrapped(e, "F", 300)
    check("log: another text size too", WRAPS == 3)

    local function recipe(i)
        local lv = i * 7 % 11
        return { getRequiredSkillCount = function() return i % 3 end,
                 getRequiredSkill = function() return { getPerk = function() return { getName = function() return "P" .. i % 4 end } end, getLevel = function() return lv end } end,
                 getName = function() return "r" .. i % 180 end, getTranslationName = function() return "Name " .. (i * 37 % 91) end,
                 needToBeLearn = function() return i % 5 == 0 end, getIconTexture = function() return "t" .. i end,
                 getTooltip = function() return i % 2 == 0 and "tip" or "" end }
    end
    local all = {}
    for i = 1, 200 do all[i] = recipe(i) end
    all[50].getName = function() error("a mod's bad recipe") end
    local function jlist(a, b) return { size = function() return b - a + 1 end, get = function(_, i) return all[a + i] end } end
    function getText(k) return k .. "<br>x" end
    ScriptManager = { instance = { getAllCraftRecipes = function() return jlist(1, 150) end } }
    BuildLogic = { new = function() return { getAllBuildableRecipes = function() return jlist(151, 200) end } end }
    local function none() return {} end
    local CC = { resolveCategory = function(_, k) return k or "Misc" end, prebakeInputs = none, prebakeOutputs = none, prebakeSkills = none }
    local function load(root)
        ZeD = { JournalTab = {}, CraftingCore = CC }
        return run(cut(read(root, "JournalTab.lua"), "local _jRecipeCatalog ", "\n-- ============================================================================\n-- DATA GATHERING", root == ROOT and "the catalog" or nil)
            .. "\nreturn function(p, stop) return buildJournalRecipeCatalog(p, stop), _jFlatRecipes, _jCategories, _jRecipeCatalog end", "the catalog in " .. root)
    end
    local function names(l)
        local o = {}
        for i, x in ipairs(l) do o[i] = x.name .. x.source .. x.displayName end
        return table.concat(o, ",")
    end
    local done, f1, c1, g1 = load(ROOT)({}, nil)
    check("recipes: made in one go when asked to", done == true and #f1 == 179, #f1)
    local sliced = load(ROOT)
    local slices, f2, c2 = 0, nil, nil
    repeat done, f2, c2 = sliced({}, NOW); slices = slices + 1 until done or slices > 5000
    check("recipes: in slices, the same list", done and slices > 200 and names(f1) == names(f2) and deep(c1, c2), slices)
    local ordered = true
    for i = 2, #f1 do if f1[i].displayName < f1[i - 1].displayName then ordered = false end end
    check("recipes: in order of name", ordered)
    if haveOld then
        local _, f3, c3, g3 = load(OLD)({}, nil)
        local function set(l)
            local o = {}
            for _, x in ipairs(l) do
                o[x.name] = x.source .. x.displayName .. x.category .. tostring(x.requiredLevel) .. tostring(x.needLearn) .. tostring(x.description) .. x.iconTex
            end
            return o
        end
        local inOrder = #f1 == #f3
        for i = 1, #f1 do if f1[i].displayName ~= f3[i].displayName then inOrder = false end end
        check("recipes: as the old file makes them", deep(set(f1), set(f3)) and deep(c1, c3) and #g1 == #g3 and inOrder)
    end
end
journalPart()

-- ---------------------------------------------------------------------------
-- Fishing: the bags (one walk), the water (c07-S4), the rod's line
-- ---------------------------------------------------------------------------
local function fishingPart()
    IsoFlagType = { water = "water" }
    ArrayList = { new = function() return {} end }
    local walks, squares = 0, 0
    local function item(t)
        return { getFullType = function() return t end, getName = function() return t end, isBroken = function() return false end,
                 getContainer = function() return { getContainingItem = function() return nil end } end }
    end
    local items = { item("Base.Worm"), item("Base.Hat"), item("Base.Worm") }
    local wet = { ["105,103"] = true }
    local cell = { getGridSquare = function(_, x, y)
        squares = squares + 1
        return { getProperties = function() return { has = function() return wet[x .. "," .. y] == true end } end }
    end }
    local function setup()
        Fishing = { IsLure = function(t) return t == "Base.Worm" end }
        function getCell() return cell end
        function instanceof() return false end
        Events = setmetatable({}, { __index = function() return { Add = function() end, Remove = function() end } end })
        ZeD = { tr = function(k) return k end }
    end
    local px, py = 100, 100
    local inv = { getAllEvalRecurse = function(_, f)
        walks = walks + 1
        for _, i in ipairs(items) do f(i) end
        return { size = function() return #items end, get = function(_, i) return items[i + 1] end }
    end }
    local p = { getPlayerNum = function() return 0 end, getX = function() return px + 0.5 end, getY = function() return py + 0.5 end,
                getZ = function() return 0 end, getInventory = function() return inv end }
    setup()
    local ok, err = pcall(quietly, dofile, ROOT .. DIR .. "FishingLog.lua")
    check("FishingLog.lua loads", ok, err)
    local L = ZeD.FishingLog
    if ok then
        NOW = NOW + 10000
        L.isRod = function(it) return it == items[2] end
        local b, r = L.baits(p), L.rodInBags(p)
        check("fishing: the bait and the rod from one walk of the bags", walks == 1 and #b == 1 and b[1].n == 2 and r == items[2], walks)
        items[4] = item("Base.Worm")
        check("fishing: a key press walks them now", L.baits(p, true)[1].n == 3 and walks == 2)
        items[4] = nil
        NOW = NOW + 600
        check("fishing: half a second later they are walked again", L.baits(p)[1].n == 2 and walks == 3)
        squares = 0
        local w = L.water(p)
        check("fishing: the nearest water", w and w.x == 105 and w.y == 103 and w.d == 6, w and w.d)
        local once = squares
        for _ = 1, 6 do NOW = NOW + 600; L.water(p) end
        check("fishing: not looked for again while he stands", squares == once, squares)
        px = 101; NOW = NOW + 600
        w = L.water(p)
        check("fishing: a step looks again", squares > once and w and w.d == 5)
        if haveOld then
            setup()
            quietly(dofile, OLD .. DIR .. "FishingLog.lua")
            local same, n = true, 0
            for x = 88, 118, 3 do
                for y = 90, 116, 4 do
                    px, py, n = x, y, n + 1
                    NOW = NOW + 6000
                    local a, c = L.water(p), ZeD.FishingLog.water(p)
                    if not ((not a and not c) or (a and c and a.x == c.x and a.y == c.y and a.d == c.d and a.dir == c.dir)) then same = false end
                end
            end
            check("fishing: the water as the old file finds it, from " .. n .. " places", same)
        end
    end

    -- the line: the same pixels in fewer rectangles
    local function line(root)
        return run(string.gsub(cut(read(root, "Overrides/Fishing.lua"), "local function pxLine", "\nend\n", root == ROOT and "the line" or nil), "$", "return pxLine"), "the line in " .. root)
    end
    local new, old = line(ROOT), haveOld and line(OLD) or nil
    local function pixels(fn, x0, y0, x1, y1)
        local n, at = 0, {}
        fn({ drawRect = function(_, x, y, w, h)
            n = n + 1
            for i = 0, w / 2 - 1 do for j = 0, h / 2 - 1 do at[(x / 2 + i) .. "," .. (y / 2 + j)] = true end end
        end }, 0, 0, 2, x0, y0, x1, y1, { r = 1, g = 1, b = 1 })
        return at, n
    end
    local same = true
    for i = 0, 60 do
        local x1, y1 = i * 7 % 41 - 20, i * 11 % 37 - 18
        local a, n1 = pixels(new, 3, 2, x1, y1)
        local count = 0
        for _ in pairs(a) do count = count + 1 end
        local dx, dy = math.abs(x1 - 3), math.abs(y1 - 2)
        if count ~= math.max(dx, dy) + 1 or n1 > math.min(dx, dy) + 1 then same = false end
        if old and not deep(a, (pixels(old, 3, 2, x1, y1))) then same = false end
    end
    check("the rod's line: the same pixels, a rectangle a row", same)
end
fishingPart()

-- ---------------------------------------------------------------------------
-- The controller's prompt at a machine (c07-S1), the forage zone and radius (c07-S2), the Survey's spots while dragging
-- ---------------------------------------------------------------------------
local function promptPart()
    local looks = 0
    local sqs = {}
    local function square(name, objs)
        local s = { objs = objs }
        s.getObjects = function() looks = looks + 1; return { size = function() return #s.objs end, get = function(_, i) return s.objs[i + 1] end } end
        s.getAdjacentSquare = function(_, dir) return s[dir] end
        s.isSomethingTo = function(_, o) return s.wall == o end
        sqs[name] = s
        return s
    end
    square("a", {}); square("b", {}); square("n", {})
    sqs.a.N, sqs.b.N = sqs.n, sqs.n
    local on, showing, at, inCar = true, nil, sqs.a, false
    ZeD = { tr = function(k) return k end }
    ISButtonPrompt = { zedFacePop = "press" }
    JoypadButton = { A = "A", B = "B", X = "X", Y = "Y", LeftBump = "LB", RightBump = "RB" }
    CharacterJoypadButtonBinding = { Interact = { getJoypadButton = function() return JoypadButton.A end } }
    ISWorldObjectContextMenu = { getMoveableDisplayName = function(o) return o.name end }
    local p = { getVehicle = function() return inCar or nil end, getCurrentSquare = function() return at end }
    function getSpecificPlayer() return p end
    FACE = { on = function() return on end, showing = function(o) return showing == o end }
    local function load(root)
        local src = read(root, "FacePop.lua")
        local from = root == ROOT and "local NONE_MS = 100" or "function FP.padPrompt(bp, dir)"
        return run("local FP = { on = FACE.on }\nlocal TF = { showingObj = function(_, o) return FACE.showing(o) end }\nlocal function now() return getTimestampMs() end\n"
            .. "local function isMachine(o) return o.machine == true end\n" .. cut(src, from, "\n-- the hooks, once each", root == ROOT and "padPrompt" or nil) .. "\nreturn FP.padPrompt", "padPrompt in " .. root)
    end
    local new, old = load(ROOT), haveOld and load(OLD) or nil
    local nb = {}
    local function ask(fn, bp, dir, busy)
        bp.player, bp.aPrompt = 0, busy
        bp.setAPrompt = function(s, w, f, o) s.aPrompt = w; s.got = tostring(w) .. tostring(f) .. o.name end
        bp.setButtonBindingPrompt = function(s, _, ...) s:setAPrompt(...) end   -- (Interact on A, the game's default)
        bp.got = nil
        fn(bp, dir)
        return bp.got
    end
    local function same(what, dir, busy)
        local a = ask(new, nb, dir, busy)
        local l = looks
        if old then check("prompt, " .. what .. ": as before", a == ask(old, {}, dir, busy), a) end
        looks = l
        return a
    end
    check("prompt: no machine", same("none", "N") == nil and same("none, no way faced", nil) == nil)
    looks = 0
    for _ = 1, 50 do ask(new, nb, "N"); ask(new, nb, nil) end
    check("prompt: asked a hundred times in a frame, the squares are not looked at again", looks == 0, looks)
    local oven = { name = "Oven", machine = true }
    sqs.n.objs = { { name = "Wall" }, oven }
    NOW = NOW + 101
    check("prompt: a machine put there is named a tenth of a second later", same("a machine ahead", "N") == "OvenpressOven")
    check("prompt: a prompt of the game's stays", same("busy", "N", "Turn on") == nil)
    showing = oven
    check("prompt: Close while it shows", same("showing", "N") == "UI_ZeD_ClosepressOven")
    showing = nil
    sqs.a.wall = sqs.n
    check("prompt: nothing through a wall", same("a wall between", "N") == nil)
    at = sqs.b
    check("prompt: a step asks again at once", same("another square", "N") == "OvenpressOven")
    inCar = true; NOW = NOW + 101
    check("prompt: none in a car", same("in a car", "N") == nil)
    inCar = false
    check("prompt: out of the car at once", same("out of the car", "N") == "OvenpressOven")
    on = false
    check("prompt: none with faces off", same("faces off", "N") == nil)
    on = true
    check("prompt: faces on at once", same("faces on", "N") == "OvenpressOven")

    -- the zone in one lookup, and the radius the game keeps
    local zone, lookups = { name = "Forest" }, 0
    forageSystem = { getDefinedZoneAt = function() lookups = lookups + 1; return zone end }
    function getTextOrNull(k) return k == "IGUI_SearchMode_Zone_Names_Forest" and "The woods" or nil end
    local f = read(ROOT, "ForagingTab.lua")
    local getZone, getRadius = run("local ZONE_FRIENDLY_NAMES = { Farm = 'Farm land' }\n" .. cut(f, "local function getZone(win)", "\nend\n", "getZone")
        .. cut(f, "local function getRadius(win)", "\nend\n", "getRadius") .. "return getZone, getRadius", "the forage zone")
    local who = { getX = function() return 1 end, getY = function() return 2 end }
    local win = { _playerObj = who }
    local k, n = getZone(win)
    check("forage: the zone's key and name in one lookup", k == "Forest" and n == "The woods" and lookups == 1)
    zone = { name = "Farm" }
    k, n = getZone(win)
    check("forage: a name of ZeD's", k == "Farm" and n == "Farm land")
    zone = { name = "Moon" }
    k, n = getZone(win)
    check("forage: a mod's zone by its own name", k == "Moon" and n == "Moon")
    zone = nil
    k, n = getZone(win)
    check("forage: no zone", k == nil and n == "UI_ZeD_Forage_Unknown")
    local worked = 0
    local mgr = { radius = 6.5, getOverlayRadius = function(m) worked = worked + 1; m.radius = 7; return 7 end }
    ISSearchManager = { players = { [who] = mgr } }
    check("forage: the radius is asked for, not the number kept from the last search", getRadius(win) == 7 and worked == 1)
    mgr.radius = 0
    check("forage: worked out before the manager ran", getRadius(win) == 7 and worked == 2)
    mgr.isOverride = true
    check("forage: and while a mod's view stands in for it", getRadius(win) == 7 and worked == 3)
    check("forage: no manager", getRadius({ _playerObj = {} }) == 0 and getRadius({}) == 0)

    -- the Survey map's spots
    local spots = run("local function viewMoved() end\n" .. cut(read(ROOT, "MapsSurvey.lua"), "local function spots(mp, list, name)", "\nend\n", "spots") .. "return spots", "spots")
    local cx, cy, z, tilt, asked = 9000, 8000, 3, 0, 0
    local api = { getCenterWorldX = function() return cx end, getCenterWorldY = function() return cy end,
                  worldToUIX = function(_, x, y) asked = asked + 1; return 400 + (x - cx) * z + (y - cy) * tilt end,
                  worldToUIY = function(_, x, y) asked = asked + 1; return 300 + (y - cy) * z - (x - cx) * tilt end }
    local list = {}
    for i = 1, 342 do list[i] = { x = i * 53 % 19200, y = i * 97 % 15600 } end
    local mp = { mapAPI = api, _zedViewN = 0 }
    for _, t in ipairs({ { 9000, 8000, 3, 0 }, { 9010.5, 7990.25, 3, 0 }, { 100, 50, 0.02, 0 }, { 9000, 8000, 3, 1.5 } }) do
        cx, cy, z, tilt = t[1], t[2], t[3], t[4]
        mp._zedViewN = mp._zedViewN + 1
        asked = 0
        local xs, ys = spots(mp, list, "places")
        local count, ok = asked, true
        for i, q in ipairs(list) do
            if math.abs(xs[i] - api:worldToUIX(q.x, q.y)) > 0.01 or math.abs(ys[i] - api:worldToUIY(q.x, q.y)) > 0.01 then ok = false end
        end
        check("Survey: the places' spots at zoom " .. z .. (tilt ~= 0 and ", a tilted map" or ""), ok)
        if tilt == 0 then check("Survey: a few questions, not two a place", count <= 6, count) end
        asked = 0
        spots(mp, list, "places")
        check("Survey: none while the view holds", asked == 0)
    end
end
promptPart()

print("speed_maps_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
