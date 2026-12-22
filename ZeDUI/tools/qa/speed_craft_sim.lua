-- ZeDUI/tools/qa/speed_craft_sim.lua  (Dec 22 2026, Build; QA's speed hunt, the Craft, Build, Cooking and
-- Temperature tabs' files): each kept or spread answer is the answer worked out at once, nothing is worked out again
-- while nothing changed, and each thing an answer rests on drops it. The real files over a stub world, no game running.
-- Where a copy of the files as they were stands beside this one (../base, or the folder in ZED_BASE), both run on the
-- same world and are compared; without it those checks are left out and said so.
--   LIST     the recipe list: the same rows drawn and the same click zones, frame for frame (scrolls, folds, pins)
--   FILTER   the search, Show and Sort; the item names asked once; the words made ahead; the game's favorites
--   TYPES    what is in reach counted by type; nothing counted where no row asks
--   ALTS     the alternatives of an ingredient, listed and drawn
--   CARD     the table looked for once a second (c05-S2); the pad's stops kept on a long list (c05-S1)
--   TAB      the Craft tab: a batch of chosen ingredients counted again only on a change (c05-S3); a bench left
--   INDEX    the recipe answers dropped with a new character (c18-S5)
--   WARM     the Temperature tab's readings asked once (c20-S3)
--   COOK     the Cooking tab: shown or not, the bases, the rows (c04-S2, c04-S3)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_craft_sim.lua
-- It prints FAIL lines and a last line "speed_craft_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_craft_sim%.lua$", "")
local BASE = os.getenv("ZED_BASE") or (ROOT .. "../base/")
if not string.find(BASE, "[/\\]$") then BASE = BASE .. "/" end
local LUA = "42/media/lua/client/ZeD/"
do
    local f = io.open(BASE .. LUA .. "CraftingCore.lua", "rb")
    if f then f:close() else BASE = nil end
end

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
if not BASE then print("(no copy of the old files: the side by side checks are left out)") end
local function noop() end
math.randomseed(20261222)

-- how much work a call is, in the interpreter's own steps (thousands)
local function steps(fn)
    local n = 0
    debug.sethook(function() n = n + 1 end, "", 1000)
    fn()
    debug.sethook()
    return n
end

-- ---------------------------------------------------------------------------
-- the stub world
-- ---------------------------------------------------------------------------
local CLOCK = 100000
getTimestampMs = function() return CLOCK end
require = function() return nil end
local FIRE = {}
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(fn) FIRE[k] = FIRE[k] or {}; table.insert(FIRE[k], fn) end, Remove = noop }
    rawset(t, k, e)
    return e
end })
local function fire(k, ...) for _, fn in ipairs(FIRE[k] or {}) do fn(...) end end
local function list(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, add = function(_, x) t[#t + 1] = x end,
             contains = function(_, x) for _, v in ipairs(t) do if v == x then return true end end return false end }
end
ArrayList = { new = function() return list({}) end }
getText = function(k) return k end
getTextOrNull = function() return nil end
isClient = function() return false end
instanceof = function(o, cls) return type(o) == "table" and o._cls == cls end

-- what is drawn, in order
local DRAWN = {}
local function draw(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    DRAWN[#DRAWN + 1] = table.concat(t, " ")
end
local MX, MY = -1, -1
local PANEL = setmetatable({
    getMouseX = function() return MX end, getMouseY = function() return MY end,
    drawRect = function(_, x, y, w, h) draw("rect", x, y, w, h) end,
    drawText = function(_, s, x, y) draw("text", s, x, y) end,
}, { __index = function() return noop end })
local INK = { r = 1, g = 1, b = 1, a = 1 }
local TT = setmetatable({ px = function(v) return v end, scale = 1, fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF5 = 5,
    fontF1H = 10, fontF2H = 14, fontF3H = 12, buttonH = 20, stripH = 26, sortBarH = 24, selectionA = 0.3, disabledAlpha = 0.4,
    borderW = 1, line = function(v) return v end, sp = { scrollbarW = 10, catHdrH = 15 } }, { __index = function() return INK end })
local TM = { MeasureStringX = function(_, _, s) return 6 * #tostring(s) end, getFontHeight = function() return 14 end }
local function zero() return 0 end
local ATOMS = setmetatable({
    mouseIn = function(_, x, y, w, h) return MX >= x and MX < x + w and MY >= y and MY < y + h end,
    wrapText = function(s) return { s } end, truncateText = function(s) return s end,
    drawTextRight = function(_, s, x, y) draw("right", s, x, y) end,
    drawIcon = function(_, _, x, y) draw("icon", x, y) end,
    drawBadge = function() return 10 end,
}, { __index = function() return zero end })
local MOLS = setmetatable({
    drawCategoryRow = function(_, x, y, w, label, n, open, o) draw("head", label, x, y, w, n, open, o and o.hover); return 15 end,
    drawBand = function() return 0, { buttons = {} } end, drawQtyStepper = function() return 0, {} end,
    drawRecipeRow = function(_, x, y, w, d, sel, hov, pin, fc, idx, o)
        draw("row", d.name, d.displayName, d.status, d.tag, x, y, w, sel, hov, pin, fc, idx, o.focus)
    end,
    drawAltRow = function(_, x, y, w, alt, owned, idx) draw("alt", y, alt.fullType, alt.displayName, alt.have, x, w, owned, idx) end,
    drawEmptyLine = function() draw("empty"); return 14 end,
    drawSortMenuList = function(_, _, _, modes) draw("list", #modes); return 10, 10, {} end,
    bandH = function() return 30 end, buttonW = function() return 60 end, popupListH = function(n) return n * 20 end,
}, { __index = function() return zero end })
local FAVASKS = 0
BaseCraftingLogic = { getFavouriteModDataString = function(n) FAVASKS = FAVASKS + 1; return "craftingFavorite:" .. n end }
local MODDATA = {}
local PLAYER = { getModData = function() return MODDATA end, getPlayerNum = function() return 0 end }
getSpecificPlayer = function() return PLAYER end
local SURFASKS, SURF = 0, nil
ISEntityUI = { FindCraftSurface = function() SURFASKS = SURFASKS + 1; return SURF end }
local ITEMASKS, ITEMGETS = 0, 0
local NAMES = {}
local function script(ft)
    if not NAMES[ft] then return nil end
    return { getDisplayName = function() return NAMES[ft] end, getIcon = function() return ft end }
end
local SM = { FindItem = function(_, ft) ITEMASKS = ITEMASKS + 1; return script(ft) end,
             getItem = function(_, ft) ITEMGETS = ITEMGETS + 1; return script(ft) end }
getScriptManager = function() return SM end
ScriptManager = { instance = SM }
getTexture = function(p) return p end

local function freshZeD()
    ZeD = { tr = function(k) return k end, textCase = function(s) return s end, upper = string.upper, T = TT, TM = TM, Atoms = ATOMS,
            Molecules = MOLS, Focus = { mark = function() return true end }, Help = { set = function(_, t) draw("help", t) end },
            Popups = { opts = function(_, k) return { key = k } end, shownAt = noop }, Safe = { on = function() return false end } }
end
local function loadCC(root)
    freshZeD()
    local ok, err = pcall(dofile, root .. LUA .. "CraftingCore.lua")
    check("CraftingCore.lua loads on the stubs (" .. (root == BASE and "old" or "new") .. ")", ok, err)
    return ZeD.CraftingCore, ZeD
end
local OLD, OLDZ
if BASE then OLD, OLDZ = loadCC(BASE) end
local NEW, NEWZ = loadCC(ROOT)
-- run fn on one side, with that side's ZeD
local function on(side, fn, ...)
    ZeD = (side == OLD) and OLDZ or NEWZ
    DRAWN = {}
    return fn(...)
end
local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b, tostring(a) .. " / " .. tostring(b) end
    for i = 1, math.max(#a, #b) do
        if a[i] ~= b[i] then return false, i .. ": " .. tostring(a[i]) .. " / " .. tostring(b[i]) end
    end
    return true
end

-- ---------------------------------------------------------------------------
-- a catalog of recipes, made twice (each side writes on its own entries)
-- ---------------------------------------------------------------------------
local NTYPES = 300
for i = 1, NTYPES do NAMES["Base.T" .. i] = "Thing " .. ((i * 37) % 300) .. (i % 7 == 0 and " Nail" or "") end
local WORDS = { "Axe", "bandage", "Nail box", "crate", "Drum", "Spear", "wall", "Door", "hinge", "Soap" }
local CATS = { "Carpentry", "Metalwork", "Survival", "Tailoring" }
local function catalog(n)
    local r = {}
    for i = 1, n do
        local inputs = {}
        for k = 1, i % 4 do
            local vt = {}
            for j = 1, 1 + (i * k) % 25 do vt["Base.T" .. ((i * 7 + j * 11 * k) % (NTYPES + 9) + 1)] = true end
            inputs[k] = { name = NAMES["Base.T" .. ((i + k) % NTYPES + 1)], validTypes = vt }
        end
        r[i] = { name = "R" .. i, displayName = WORDS[(i * 3) % 10 + 1] .. " " .. ((i * 31) % 97), category = CATS[i % 4 + 1],
                 inputDefs = inputs, outputDefs = { { name = "Out " .. (i % 50) } }, needLearn = i % 5 == 0, iconTex = "i" .. i }
    end
    table.sort(r, function(a, b)
        if a.displayName ~= b.displayName then return a.displayName < b.displayName end
        return a.name < b.name
    end)
    return r
end
local STAT = { "craftable", "missing", "locked", "station", "unlocked" }
local function rows(cat)
    local r = {}
    for i, e in ipairs(cat) do
        local h = tonumber(string.sub(e.name, 2))
        r[i] = { entry = e, status = STAT[h % 5 + 1], learned = h % 3 ~= 0, hasSkill = h % 7 ~= 0, stationTag = h % 11 == 0 and "Kiln" or nil }
    end
    return r
end
local function scroller()
    return { scrollPos = 0, setScrollPos = function(s, v) s.scrollPos = v end, setBarSize = noop, draw = noop }
end
local function side(CC, n)
    local cat = catalog(n)
    local s = { CC = CC, data = { recipes = rows(cat), flatRecipes = cat }, win = { _playerObj = PLAYER, playerNum = 0 },
                config = { prefix = "craft", pinKey = "ZeD_CraftPins", countKey = "ZeD_CraftCounts" } }
    s.state = { show = "all", sort = "craftable", search = "", pins = {}, activeCat = "all", scroll = scroller(), zones = {}, filterDirty = true }
    return s
end
local function names(l) local o = {}; for i, rd in ipairs(l) do o[i] = rd.entry.name .. ":" .. tostring(rd._sortKey) end return o end
local function flat(t) local o = {}; for k, v in pairs(t) do o[#o + 1] = k .. "=" .. tostring(v) end table.sort(o); return o end
local function zonesOf(st)
    local o = {}
    for i, z in ipairs(st.zones) do o[i] = table.concat({ z.type, tostring(z.id), z.x, z.y, z.w, z.h, tostring(z._scrolled) }, " ") end
    return o
end

-- ---------------------------------------------------------------------------
section("LIST: the recipe list drawn and its zones")
-- ---------------------------------------------------------------------------
local X, Y, W, H = 10, 50, 240, 300
local function frame(s)
    return on(s.CC, function()
        s.last = s.state.zones
        s.state.zones = { { type = "head", id = "h", x = 0, y = 0, w = 1, h = 1 } }
        if s.state.filterDirty then s.CC.refilter(s.data, s.state, s.config, s.win) end
        s.CC.renderRecipeList(PANEL, X, Y, s.w or W, H, s.state, s.config, s.data, PLAYER)
        return DRAWN
    end)
end
MODDATA.ZeD_CraftCounts = { R5 = 3, R17 = 9, R200 = 1, R201 = 40, R33 = 2, R34 = 4, R400 = 7 }
if OLD then
    local a, b = side(OLD, 700), side(NEW, 700)
    local bad, badZ, badHeld = nil, nil, nil
    for f = 1, 400 do
        MX, MY = math.random(0, 260), math.random(30, 380)
        local u = math.random()
        local pos, pin, st = math.random(), "R" .. math.random(1, 700), STAT[math.random(1, 5)]
        local cat = math.random() < 0.5 and "all" or string.lower(CATS[math.random(1, 4)])
        local q = ({ "", "", "na", "nai", "drum", "zzz" })[math.random(1, 6)]
        local show, sort = ({ "all", "known", "ready" })[math.random(1, 3)], ({ "craftable", "known", "name", "freq", "recent" })[math.random(1, 5)]
        local fold = ({ "allCollapsed", "pinnedCollapsed", "freqCollapsed" })[math.random(1, 3)]
        for _, s in ipairs({ a, b }) do
            local t = s.state
            if u < 0.3 then t.scroll.scrollPos = pos
            elseif u < 0.36 then t.pins[#t.pins + 1] = pin; t.filterDirty = true
            elseif u < 0.38 then t.pins = {}; t.filterDirty = true
            elseif u < 0.44 then t[fold] = not t[fold]; t._sectionsStale = true
            elseif u < 0.52 then t.activeCat = cat; t.filterDirty = true
            elseif u < 0.60 then t.search = q; t.filterDirty = true
            elseif u < 0.68 then t.show, t.sort = show, sort; t.filterDirty = true
            elseif u < 0.72 then s.w = (s.w ~= 220) and 220 or W
            elseif u < 0.76 then s.config.readOnly = (not s.config.readOnly) or nil; t.filterDirty = true
            elseif u < 0.80 then t._gpFocusedId = "craft:row:" .. pin; t.selected = pin
            elseif u < 0.84 then t._holdRow = { id = pin, rel = 40 }
            elseif u < 0.90 then for i = 1, 20 do s.data.recipes[i * 7].status = st end; t.filterDirty = true end
        end
        local before = zonesOf(b.state)
        local da, db = frame(a), frame(b)
        local ok, why = same(da, db)
        if not ok and not bad then bad = "frame " .. f .. ", " .. why end
        ok, why = same(zonesOf(a.state), zonesOf(b.state))
        if not ok and not badZ then badZ = "frame " .. f .. ", " .. why end
        ok, why = same(before, zonesOf({ zones = b.last }))
        if not ok and not badHeld then badHeld = "frame " .. f .. ", " .. why end
    end
    check("400 frames: the same rows drawn, in the same places", bad == nil, bad)
    check("  ... the same zones in the same order", badZ == nil, badZ)
    check("  ... last frame's zones left as they were (the follow of the pad's row reads them)", badHeld == nil, badHeld)
    a, b = side(OLD, 3576), side(NEW, 3576)
    frame(a); frame(b)
    local sa, sb = steps(function() frame(a) end), steps(function() frame(b) end)
    print(string.format("   3,576 recipes, nothing changed: a frame's steps %dk -> %dk", sa, sb))
    check("a frame with nothing changed: a small part of the steps", sb * 3 < sa, sa .. " / " .. sb)
end
do
    local s = side(NEW, 3576)
    frame(s)
    local z1 = s.state.zones[4]
    frame(s)
    check("nothing changed: the same zone tables handed back", s.state.zones[4] == z1)
    s.state.scroll.scrollPos = 0.2; frame(s)
    local z2 = s.state.zones[4]
    s.state.scroll.scrollPos = 0.4; frame(s)
    check("a scroll: written into the set before last, no new tables", z2 ~= z1 and s.state.zones[4] == z1)
    local drawn = 0
    for _, d in ipairs(DRAWN) do if string.sub(d, 1, 4) == "row " then drawn = drawn + 1 end end
    check("only the rows in view are drawn", drawn >= 12 and drawn <= 14, drawn)
end
-- (the Journal's list: read only, its rows written over in place twice a second (JournalTab.gatherRecipeData), so a
-- recipe learned moves every one after it along while nothing filters the list again)
do
    local bad = nil
    for _, CC in ipairs({ NEW, OLD }) do
        local s = side(CC, 300)
        s.config = { prefix = "jrecipe", readOnly = true }
        s.win._jrecipeAt = CLOCK + 500
        s.state._focusWin = s.win
        frame(s); frame(s)
        for i = 40, 299 do s.data.recipes[i].entry = s.data.recipes[i + 1].entry end
        s.win._jrecipeAt = CLOCK + 1000
        frame(s)
        local rowsZ = {}
        for _, z in ipairs(s.state.zones) do if z.type == "recipeRow" then rowsZ[#rowsZ + 1] = z.id end end
        for i, rd in ipairs(s.state.filteredCache) do
            if rowsZ[i] ~= rd.entry.name and not bad then bad = (CC == NEW and "new" or "old") .. ", row " .. i .. ": " .. tostring(rowsZ[i]) .. " for " .. rd.entry.name end
        end
    end
    check("the Journal's rows changed in place: each row's click zone is its own recipe's", bad == nil, bad)
end

-- ---------------------------------------------------------------------------
section("FILTER: the search, the names, the favorites")
-- ---------------------------------------------------------------------------
local QUERIES = { "", "n", "na", "nai", "nail", "nailx", "nail", "th", "thing 1", "g 12", "out 4", "carp", "CARP", "zz", "" }
if OLD then
    local a, b = side(OLD, 600), side(NEW, 600)
    local bad = nil
    for r = 1, 300 do
        local q, st = QUERIES[(r - 1) % #QUERIES + 1], STAT[math.random(1, 5)]
        local show, sort = ({ "all", "known", "ready" })[math.random(1, 3)], ({ "craftable", "known", "name", "freq", "recent", "other" })[math.random(1, 6)]
        local i, cat = math.random(1, 600), CATS[math.random(1, 4)]
        for _, s in ipairs({ a, b }) do
            s.state.search, s.state.show, s.state.sort = q, show, sort
            s.data.recipes[i].status = st
            if r % 9 == 0 then s.data.flatRecipes[i].category = cat end
            if r % 13 == 0 then s.data.flatRecipes[i].displayName = "Nailed " .. r end
            s.state.activeCat = (r % 4 == 0) and "survival" or "all"
        end
        local la, ca = on(OLD, OLD.filterAndSort, a.data, a.state, a.config, a.win)
        local lb, cb = on(NEW, NEW.filterAndSort, b.data, b.state, b.config, b.win)
        local ok, why = same(names(la), names(lb))
        local ok2, why2 = same(flat(ca), flat(cb))
        if not (ok and ok2) and not bad then bad = "run " .. r .. " '" .. q .. "': " .. tostring(why or why2) end
    end
    check("300 lists: the same recipes, order and category counts", bad == nil, bad)
end
do
    freshZeD(); dofile(ROOT .. LUA .. "CraftingCore.lua")          -- (a new session: no name known)
    local CC = ZeD.CraftingCore
    local s = side(CC, 900)
    s.state.search = "zzz"
    ITEMASKS = 0
    CC.filterAndSort(s.data, s.state, s.config, s.win)
    check("a first search asks each item's name once", ITEMASKS > 200 and ITEMASKS <= NTYPES + 9, ITEMASKS)
    ITEMASKS = 0
    local reads, real = 0, CC.inputSearchText
    CC.inputSearchText = function(...) reads = reads + 1; return real(...) end
    CC.filterAndSort(s.data, s.state, s.config, s.win)
    check("the list filtered again with the same search: no recipe searched again", reads == 0 and ITEMASKS == 0, reads)
    s.state.search = "zzzz"
    CC.filterAndSort(s.data, s.state, s.config, s.win)
    check("a letter more: the ones it had not found stay out unsearched", reads == 0, reads)
    s.state.search = "nail"
    CC.filterAndSort(s.data, s.state, s.config, s.win)
    check("another word: searched", reads > 300, reads)
    local function has(name)
        for _, rd in ipairs((CC.filterAndSort(s.data, s.state, s.config, s.win))) do if rd.entry.name == name then return true end end
        return false
    end
    local e = s.data.flatRecipes[5]
    s.state.search = "quilting"
    local before = has(e.name)
    e.category = "Quilting"
    local byCat = has(e.name)
    e.category = "Survival"
    local gone = has(e.name)
    e.displayName = "Quilting frame"
    check("a recipe's category or name changed under a standing search: searched again", not before and byCat and not gone and has(e.name))
end
do
    freshZeD(); dofile(ROOT .. LUA .. "CraftingCore.lua")
    local CC = ZeD.CraftingCore
    local s = side(CC, 900)
    local COSTLY = SM.FindItem
    SM.FindItem = function(...) CLOCK = CLOCK + 0.1; return COSTLY(...) end
    CC.textsAdd(s.data.flatRecipes, true)
    ITEMASKS, FAVASKS = 0, 0
    local worst, n = 0, 0
    for _ = 1, 3000 do
        local t = CLOCK
        CC.textsTick()
        worst = math.max(worst, CLOCK - t)
        if CLOCK > t then n = n + 1 end
    end
    check("the words made ahead: over many ticks, about 2 ms of each", n > 10 and worst < 6, n .. " ticks, " .. worst .. " ms at most")
    check("  ... the favorites' keys with them, once each", FAVASKS == 900, FAVASKS)
    ITEMASKS = 0
    s.state.search = "n"
    CC.filterAndSort(s.data, s.state, s.config, s.win)
    check("  ... the first letter then asks the game nothing", ITEMASKS == 0, ITEMASKS)
    FAVASKS = 0
    MODDATA["craftingFavorite:R12"], MODDATA["craftingFavorite:R77"] = true, true
    local added = CC.mergeGameFavourites(s.win, "ZeD_CraftPins", "_craftPins", s.data.flatRecipes)
    local p = {}
    for _, nm in ipairs(s.win._craftPins) do p[nm] = true end
    check("  ... nor the first look at the favorites; both are pinned", FAVASKS == 0 and added and #s.win._craftPins == 2 and p.R12 and p.R77, FAVASKS)
    MODDATA["craftingFavorite:R12"] = nil
    check("  ... and a star taken off unpins", CC.mergeGameFavourites(s.win, "ZeD_CraftPins", "_craftPins", s.data.flatRecipes) and #s.win._craftPins == 1)
    MODDATA["craftingFavorite:R77"] = nil
    local keyOf = BaseCraftingLogic.getFavouriteModDataString
    BaseCraftingLogic.getFavouriteModDataString = function() error("no") end
    check("a game that fails to give the key: none, no error", CC.favKeyOf({ name = "R1" }) == false)
    BaseCraftingLogic.getFavouriteModDataString = keyOf
    SM.FindItem = COSTLY
end

-- ---------------------------------------------------------------------------
section("TYPES: what is in reach, by type")
-- ---------------------------------------------------------------------------
local TYPEASKS = 0
local function item(ft, o)
    o = o or {}
    o._ft = ft
    o.getFullType = function(self) TYPEASKS = TYPEASKS + 1; if self._bad then error("bad item") end return self._ft end
    o.getDisplayName = function(self) return NAMES[self._ft] or self._ft end
    o.getTexture = function(self) return self._ft end
    o.getID = function(self) return self._id or 1 end
    return o
end
local function container(items) return { getItems = function() return list(items) end, _items = items } end
local function world(n)
    local cs = {}
    for c = 1, n do
        local its = {}
        for i = 1, math.random(0, 60) do its[i] = item("Base.T" .. math.random(1, 40), { _bad = math.random() < 0.02 }) end
        cs[c] = container(its)
    end
    cs[#cs + 1] = { getItems = function() error("bad container") end }
    cs[#cs + 1] = container({ item("Base.T1") })
    return list(cs)
end
do
    local w = world(12)
    local want = {}
    for i = 0, w:size() - 1 do
        for _, it in ipairs(w:get(i)._items or {}) do if not it._bad then want[it._ft] = (want[it._ft] or 0) + 1 end end
    end
    check("each type counted; a failing item and a failing container passed over", same(flat(want), flat(NEW.buildTypeCache(w))))
    if OLD then check("  ... as before", same(flat(OLD.buildTypeCache(w)), flat(NEW.buildTypeCache(w)))) end
    check("no containers: an empty count", #flat(NEW.buildTypeCache(nil)) == 0)
    -- the quick scan
    local function scanOf(CC)
        local recipes = {}
        for i = 1, 40 do
            recipes[i] = { status = STAT[i % 5 + 1], fromLogic = i % 4 == 0 or nil,
                           entry = { inputDefs = { { validTypes = { ["Base.T" .. i] = true }, types = { "Base.T" .. i }, amount = i % 6 + 1 } } } }
        end
        local win = { _buildContainers = w }
        for _ = 1, 4 do on(CC, CC.backgroundIngredientScan, { recipes = recipes }, win, "build") end
        local o = {}
        for i, rd in ipairs(recipes) do o[i] = rd.status end
        return o, win, recipes
    end
    local got, win, recipes = scanOf(NEW)
    if OLD then check("the quick scan's answers are the old ones", same((scanOf(OLD)), got)) end
    for _, rd in ipairs(recipes) do rd.fromLogic = true end
    win._buildTypeCache, win._buildContainers = nil, nil
    TYPEASKS = 0
    local gathered = 0
    local real = NEW.countContainers
    NEW.countContainers = function() gathered = gathered + 1; return w end
    for _ = 1, 10 do NEW.backgroundIngredientScan({ recipes = recipes }, win, "build") end
    check("every row answered by the game: nothing in reach is counted", TYPEASKS == 0 and gathered == 0, TYPEASKS)
    NEW.buildTypeCache(w)
    local once = TYPEASKS
    TYPEASKS = 0
    recipes[7].fromLogic, recipes[7].status = nil, "missing"
    recipes[8].fromLogic, recipes[8].status = nil, "missing"
    for _ = 1, 10 do NEW.backgroundIngredientScan({ recipes = recipes }, win, "build") end
    check("  ... two that are not: counted, once", once > 0 and TYPEASKS == once and gathered == 1 and win._buildTypeCache ~= nil, TYPEASKS .. " / " .. once)
    NEW.countContainers = real
end

-- ---------------------------------------------------------------------------
section("ALTS: an ingredient's alternatives")
-- ---------------------------------------------------------------------------
do
    local w = world(10)
    local vt = {}
    for i = 1, 150 do vt["Base.T" .. i] = true end
    vt["Base.Gone"] = true
    local function altsOf(CC)
        local a = on(CC, CC.enumerateAlts, PLAYER, w, { validTypes = vt, amount = 3 })
        local o = { a.totalOwned, a.totalAll }
        for _, l in ipairs({ a.owned, a.other }) do
            local g = {}
            for i, x in ipairs(l) do g[i] = table.concat({ x.displayName, x.fullType, tostring(x.iconTex), x.have, x.need, x.items and #x.items or "-" }, " ") end
            table.sort(g)     -- (names repeat, and table.sort does not say which of two comes first)
            for _, x in ipairs(g) do o[#o + 1] = x end
        end
        return o, a
    end
    local got, alts = altsOf(NEW)
    if OLD then check("the same alternatives as before", same((altsOf(OLD)), got)) end
    ITEMGETS = 0
    check("opened again: the same, no type asked of the game again", same(got, (altsOf(NEW))) and ITEMGETS == 0, ITEMGETS)
    local bad, badZ, most = nil, nil, 0
    for f = 1, 60 do
        MX, MY = math.random(0, 260), math.random(30, 380)
        local pos, pick, own = math.random(), alts.owned[math.random(1, #alts.owned)].fullType, math.random() < 0.3
        local function one(CC)
            local st = { altItems = alts, altScroll = scroller(), altSearch = f % 5 == 0 and "nail" or "", ownedOnly = own, _pickOn = f % 3 ~= 0,
                         selected = "R1", altSlotIdx = 1, picks = { R1 = { pick } }, zones = {}, config = {} }
            st.altScroll.scrollPos = pos
            on(CC, CC.renderAltList, PANEL, X, Y, W, H, st)
            local o, n = {}, 0
            -- (a row under the list's clip is not seen, drawn or not)
            for _, d in ipairs(DRAWN) do
                local y = tonumber(string.match(d, "^alt (%-?%d+)"))
                if y then
                    n = n + 1
                    if y + 24 > Y and y < Y + H then o[#o + 1] = d end
                end
            end
            return o, zonesOf(st), n
        end
        local b, zb, n = one(NEW)
        most = math.max(most, n)
        if OLD then
            local a, za = one(OLD)
            local ok, why = same(a, b)
            if not ok then bad = bad or why end
            ok, why = same(za, zb)
            if not ok then badZ = badZ or why end
        end
    end
    if OLD then
        check("60 frames: the rows in view drawn the same", bad == nil, bad)
        check("  ... the same zones", badZ == nil, badZ)
    end
    check("no more rows drawn than the view holds", most > 5 and most <= 14, most)
end

-- ---------------------------------------------------------------------------
section("CARD: the table in reach, the pad's stops")
-- ---------------------------------------------------------------------------
do
    ZeD = NEWZ
    NEW.shortInputIdx = function() return nil end
    local e = { name = "R1", displayName = "R1", needSurface = true, inputDefs = {}, outputDefs = {} }
    local e2 = { name = "R2", displayName = "R2", needSurface = true, inputDefs = {}, outputDefs = {} }
    local function rd(x) return { entry = x, status = "missing", missingCount = 0, learned = true, hasSkill = true, ingredients = { { name = "a", have = 1, need = 1 } } } end
    local st1 = { zones = {}, cardScroll = scroller() }
    local function card(st, x)
        DRAWN, st.zones = {}, {}
        local ok, err = pcall(NEW.renderCraftCard, PANEL, 0, 0, 240, 400, st, { prefix = "build" }, rd(x), PLAYER)
        if not ok then return "error " .. tostring(err) end
        for _, d in ipairs(DRAWN) do if string.find(d, "NeedsSurface", 1, true) or string.find(d, "Needs a table", 1, true) then return true end end
        return false
    end
    SURF, SURFASKS = nil, 0
    local r1 = card(st1, e)
    check("no table near: the card says so", r1 == true, r1)
    for _ = 1, 60 do CLOCK = CLOCK + 16; card(st1, e) end
    check("  ... and looked for once in that second", SURFASKS == 1, SURFASKS)
    SURF = { "table" }
    CLOCK = CLOCK + 1000
    check("a table put down: the line goes within a second", card(st1, e) == false and SURFASKS == 2, SURFASKS)
    SURF = nil
    check("another recipe: looked for at once", card(st1, e2) == true and SURFASKS == 3, SURFASKS)
    local st2 = { zones = {}, cardScroll = scroller() }
    SURF = { "table" }
    check("another window (split view): its own look", card(st2, e2) == false and SURFASKS == 4 and card(st1, e2) == true, SURFASKS)

    local s = side(NEW, 5000)
    frame(s)
    s.win._craftState = s.state
    local function stops() return NEW.buildFocusables(s.win, s.state, "craft", "ZeD_CraftPins", noop) end
    stops()
    local f1 = s.state._focusCache
    stops()
    check("5,000 recipes: the pad's stops kept from step to step", f1 ~= nil and f1 == s.state._focusCache and f1.made >= 5000, f1 and f1.made)
    if f1 then
        f1.made = 30000
        stops()
        check("  ... let go when far more are held than the list has", s.state._focusCache ~= f1)
    end
end

-- ---------------------------------------------------------------------------
section("TAB: the Craft tab's batch of chosen ingredients, and a bench left")
-- ---------------------------------------------------------------------------
do
    freshZeD()
    local COUNTS, CONTN, ROWN, rowMs, COUNTMS = 0, 0, 0, 0, 1
    local BENCH, MOST, HAVE, INREACH, seenN = nil, 20, 5, 2, nil
    ZeD.Stations = { gen = 1, validate = noop, current = function() return BENCH end, recipeStation = noop, recipeSet = function() return { R3 = true } end }
    ZeD.CraftingCore = setmetatable({
        prebakeInputs = function() return { { name = "a", validTypes = {} } } end, prebakeOutputs = function() return {} end, prebakeSkills = function() return {} end,
        resolveCategory = function() return "cat" end, getInputName = function() return "?" end,
        craftBusy = function() return false end, logicScan = function() return false end,
        createState = function() return { filterDirty = true } end,
        gatherDetail = function(rd, _, win)
            if CONTN ~= seenN then seenN = CONTN; win._c = { "containers" } end
            win._craftTypeCache = { ["Base.T1"] = HAVE, ["Base.T2"] = HAVE }
            rd.ingredients = { { have = HAVE } }
            return win._c
        end,
        pickSig = function(st) return tostring(st.picks.R3 and st.picks.R3[1]) end,
        pickedInReach = function() return INREACH end,
    }, { __index = function() return noop end })
    local CC = ZeD.CraftingCore
    local cut = dofile(ROOT .. "ZeDUI/tools/qa/cc_cut.lua")
    local cutOk, cutErr = pcall(cut, ROOT, CC, { "function CC.due(", "function CC.rowsBegin(", "function CC.refreshRow(", "function CC.perkLevelOf(",
        "function CC.rowsEnd(", "function CC.rowsRun(", "function CC.pickedCraftCount(" })
    check("the pieces of CraftingCore.lua cut", cutOk, cutErr)
    hasAny = function(t) for _ in pairs(t) do return true end return false end   -- (the file's own local, read as a global by the cut piece)
    local realRow = CC.refreshRow
    CC.refreshRow = function(...) ROWN = ROWN + 1; CLOCK = CLOCK + rowMs; return realRow(...) end
    CC.pickedCraftAction = function(_, _, _, _, _, used)
        COUNTS = COUNTS + 1; CLOCK = CLOCK + COUNTMS
        used.n = (used.n or 0) + 1
        return used.n <= HAVE and {} or nil
    end
    local recipes = {}
    for i = 1, 600 do
        recipes[i] = { getName = function() return "R" .. i end, getTranslationName = function() return "R" .. i end,
            getCategory = function() return "cat" end, isAllowBatchCraft = function() return true end, getRequiredSkillCount = function() return 0 end,
            needToBeLearn = function() return false end, getIconTexture = noop, getTimedActionScript = noop }
    end
    ScriptManager.instance.getAllCraftRecipes = function() return list(recipes) end
    HandcraftLogic = { new = function() return { setContainers = noop, setRecipe = noop, canPerformCurrentRecipe = function() return true end,
        getPossibleCraftCount = function() return MOST end } end }
    CharacterTrait = {}
    FIRE = {}
    local ok, err = pcall(dofile, ROOT .. LUA .. "CraftingTab.lua")
    check("CraftingTab.lua loads on the stubs", ok, err)
    fire("OnGameStart")
    local win = { _playerObj = PLAYER }
    local function draw1() CLOCK = CLOCK + 16; ZeD.CraftingTab.render(PANEL, win, 0, 0, 100, 100) end
    draw1()
    local st = win._craftState
    st.selected, st.picks = "R3", { R3 = { "Base.T1" } }
    local function row() return win._craftCache.byName.R3 end
    local function hold() win._craftRowsAt = CLOCK + 1000000; win._craftRowPass = nil; row().status = "craftable" end
    hold()
    draw1()
    check("a pick is counted at once: 5 of the batch of 20", COUNTS == 6 and row().maxBatchQty == 5, COUNTS .. ", " .. tostring(row().maxBatchQty))
    COUNTS = 0
    for _ = 1, 60 do draw1() end
    check("not again while nothing changed", COUNTS == 0 and row().maxBatchQty == 5, COUNTS)
    for _ = 1, 4 do CONTN = CONTN + 1; for _ = 1, 5 do draw1() end end
    check("the containers gathered again, the same in reach: the count stands", COUNTS == 0 and row().maxBatchQty == 5, COUNTS)
    HAVE = 9; CONTN = CONTN + 1
    draw1()
    check("more in reach: counted again, a part a frame, the old count until then", COUNTS > 0 and COUNTS <= 4 and row().maxBatchQty == 5,
        COUNTS .. ", " .. tostring(row().maxBatchQty))
    for _ = 1, 6 do draw1() end
    check("  ... then the new one", COUNTS == 10 and row().maxBatchQty == 9, COUNTS .. ", " .. tostring(row().maxBatchQty))
    local function again(name, fn)
        COUNTS = 0
        fn(); CONTN = CONTN + 1
        for _ = 1, 12 do draw1() end
        check(name .. ": counted again", COUNTS > 0, COUNTS)
        COUNTS = 0; CONTN = CONTN + 1
        for _ = 1, 12 do draw1() end
        check("  ... once", COUNTS == 0, COUNTS)
    end
    again("the game's most changed", function() MOST = 18 end)
    again("a chosen item out of reach", function() INREACH = 1 end)
    COUNTS = 0; CLOCK = CLOCK + 6100; CONTN = CONTN + 1
    for _ = 1, 12 do draw1() end
    check("six seconds on: counted again for what is not seen", COUNTS > 0 and row().maxBatchQty == 9, COUNTS)
    COUNTS = 0
    st.picks.R3[1] = "Base.T2"; draw1()
    check("another pick: counted at once", COUNTS == 10 and row().maxBatchQty == 9, COUNTS)
    -- a slow computer: the containers are gathered again before the count is through
    COUNTMS, HAVE = 5, 15
    local g = 0
    repeat CONTN, g = CONTN + 1, g + 1; for _ = 1, 5 do draw1() end until row().maxBatchQty == 15 or g > 20
    check("a count longer than a gathering goes on in the next one", row().maxBatchQty == 15 and g == 4, g .. " gatherings, " .. tostring(row().maxBatchQty))
    HAVE, g = 12, 0
    repeat CONTN, g, INREACH = CONTN + 1, g + 1, 3 - INREACH; for _ = 1, 3 do draw1() end until row().maxBatchQty == 12 or g > 20
    check("  ... and one that a change keeps cutting short is made whole", row().maxBatchQty == 12 and g == 4, g .. " gatherings, " .. tostring(row().maxBatchQty))
    COUNTMS = 1
    -- a bench bound and left
    st.selected = nil
    local hand = win._craftCache
    BENCH = { kind = "bench", key = "b1", obj = { "bench" } }
    ZeD.Stations.gen = 2
    draw1()
    check("at a bench: its own list", #win._craftCache.recipes == 1 and win._craftCache ~= hand, #win._craftCache.recipes)
    local benchRow = win._craftCache.recipes[1]
    BENCH = nil; ZeD.Stations.gen = 3
    ROWN, rowMs = 0, 0.25
    draw1()
    check("the bench left: the hand's list is back as it stood, a slice of its rows gathered", win._craftCache == hand and #hand.recipes == 600
        and ROWN > 0 and ROWN <= 48, ROWN)
    check("  ... with rows of its own", hand.byName.R3 ~= benchRow)
    local fr = 0
    while win._craftRowPass and fr < 500 do draw1(); fr = fr + 1 end
    check("  ... all of them within a second", ROWN == 600 and fr * 16 < 1000, ROWN .. " in " .. fr .. " frames")
    ROWN = 0
    ZeD.Stations.gen = 4                       -- (an appliance used and left, or the other player's bench)
    win._craftRowsAt = CLOCK + 900
    draw1()
    check("an appliance left: the list stands, its rows gathered at once in slices", win._craftCache == hand and ROWN > 0 and ROWN <= 48, ROWN)
    hasAny = nil
end

-- ---------------------------------------------------------------------------
section("INDEX: the recipe answers and a new character")
-- ---------------------------------------------------------------------------
do
    freshZeD()
    FIRE = {}
    getSandboxOptions = function() return { getOptionByName = function() return { getValue = function() return false end } end } end
    local ok, err = pcall(dofile, ROOT .. LUA .. "RecipeIndex.lua")
    check("RecipeIndex.lua loads on the stubs", ok, err)
    local RI = ZeD.RecipeIndex
    local asked, knows = 0, false
    local p = { getKnownRecipes = function() return list({}) end, isRecipeActuallyKnown = function() asked = asked + 1; return knows end }
    local rec = { recipe = { "r" }, kind = "craft", needLearn = true }
    check("a recipe not known is hidden", RI.visible(p, rec) == false and asked == 1)
    for _ = 1, 50 do RI.visible(p, rec) end
    check("  ... asked once", asked == 1, asked)
    knows = true
    fire("OnCreatePlayer", 0, p)
    check("a new character: asked again", RI.visible(p, rec) == true and asked == 2, asked)
    knows = false
    RI._perkGen = RI._perkGen + 1; CLOCK = CLOCK + 600
    check("a level gained: asked again", RI.visible(p, rec) == false and asked == 3, asked)
end

-- ---------------------------------------------------------------------------
section("WARM: the Temperature tab's readings")
-- ---------------------------------------------------------------------------
do
    BodyPartType = setmetatable({}, { __index = function(_, k) return k end })
    local CALLS = 0
    local function reg(missing)
        local n = {}
        for i, g in ipairs({ "getSkinCelcius", "getBodyResponse", "getPrimaryDelta", "getSecondaryDelta", "getInsulation", "getWindresist",
                             "getBodyWetness", "getClothingWetness" }) do
            if g ~= missing then n[g] = function() CALLS = CALLS + 1; return i * 1.5 end end
            n[g .. "UI"] = function() CALLS = CALLS + 1; return i / 10 end
        end
        return { getNodeForType = function(_, t) if t ~= "Hand_L" then return n end end, getCoreCelcius = function() return 37 end,
                 getTemperatureAir = function() return 3 end, getTemperatureAirAndWind = function() return 2 end, getHeatGenerationUI = function() return 0.4 end }
    end
    local function read(root, missing)
        freshZeD()
        ZeD.CharacterWindow = {}
        local _, err = pcall(dofile, root .. LUA .. "ThermalTab.lua")
        if not (ZeD.ThermalTab and ZeD.ThermalTab.gatherData) then return nil, err end
        CALLS = 0
        local r = reg(missing)
        local d = ZeD.ThermalTab.gatherData({ isFemale = function() return false end,
            getBodyDamage = function() return { getThermoregulator = function() return r end } end })
        local o, parts = { "core=" .. d.coreTemp, "heat=" .. tostring(d.heatGen) }, 0
        for name, nd in pairs(d.nodes) do parts = parts + 1; for k, v in pairs(nd) do o[#o + 1] = name .. "." .. k .. "=" .. v end end
        table.sort(o)
        return o, CALLS, parts
    end
    local n, calls, parts = read(ROOT)
    check("ThermalTab.lua gathers on the stubs", n ~= nil, calls)
    if n then
        check("16 calls a part: each reading once", parts > 10 and calls == parts * 16, calls .. " for " .. tostring(parts))
        if OLD then
            local o, was = read(BASE)
            check("the readings are the old ones", same(o, n))
            print("   calls for " .. parts .. " parts: " .. was .. " -> " .. calls)
            check("  ... where the game lacks one too", same((read(BASE, "getInsulation")), (read(ROOT, "getInsulation"))))
        end
    end
end

-- ---------------------------------------------------------------------------
section("COOK: the Cooking tab")
-- ---------------------------------------------------------------------------
do
    Perks = { Cooking = "Cooking" }
    ZeD_CharacterWindow = { addTab = noop }
    local function derive(b) local c = {}; c.__index = c; setmetatable(c, { __index = b }); c.derive = function(s) return derive(s) end; return c end
    ISBaseTimedAction = derive({}); ISAddItemInRecipe = derive(ISBaseTimedAction)
    ISTimedActionQueue = { getTimedActionQueue = function() return { queue = {}, indexOf = function() return -1 end } end }
    getPlayerInventory = function() return {} end
    getPlayerLoot = getPlayerInventory
    local WORLD, ASKS, ASKMS, LOOKMS = {}, 0, 0, 0
    local function box(name)
        local c = { items = {} }
        c.getType = function() return name end
        c.getContainingItem = noop
        c.getItems = function() return list(c.items) end
        c.getItemsFromFullType = function(_, ft)
            local o = {}
            for _, it in ipairs(c.items) do if it._ft == ft then o[#o + 1] = it end end
            return list(o)
        end
        return c
    end
    local function put(c, ft, o)
        o = o or {}
        o._ft, o._cont, o._cls = ft, c, o.food and "Food" or "x"
        o.getFullType = function(s) CLOCK = CLOCK + LOOKMS; return s._ft end
        o.getDisplayName = function(s) return s._name or s._ft end
        o.getContainer = function(s) return s._cont end
        o.getTex = function() return nil end
        o.isRotten = function(s) return s.rotten == true end
        o.isFresh = function(s) return not s.rotten end
        o.isCooked, o.isBurnt, o.isFrozen = noop, noop, noop
        o.isSpice = function(s) return s.spice == true end
        o.getFoodType = function(s) return s.kind or "Vegetables" end
        o.isNoRecipes = noop
        o.haveExtraItems = function(s) return s.extra ~= nil end
        o.getExtraItems = function(s) return s.extra and list(s.extra) or nil end
        o.getFluidContainer = function(s) return s.fluid and { isEmpty = function() return s.fluid == 0 end } or nil end
        c.items[#c.items + 1] = o
        return o
    end
    -- a dish: its pot, what it takes, the water it wants (what the game's own list goes by: EvolvedRecipe)
    local DISHES = {}
    local function dish(un, pot, takes, water)
        local r = {}
        r.getUntranslatedName = function() return un end
        r.getName = r.getUntranslatedName
        r.isHidden = function() return false end
        r.getBaseItem = function() return pot end
        r.getFullResultItem = function() return pot .. un end
        r.getMinimumWater = function() return water or 0 end
        r.hasMinimumWater = function(_, it) return (it.fluid or 0) >= (water or 0) end
        r.getMaxItems = function() return 4 end
        r.isAllowFrozenItem = function() return false end
        r.needToBeCooked = function() return true end
        r.isCookable = r.needToBeCooked
        r.isResultItem = function(_, it) return it._ft == pot .. un end
        r.getItemsCanBeUse = function(_, _, it, conts)
            ASKS = ASKS + 1; CLOCK = CLOCK + ASKMS
            local o = {}
            if not it.extra then
                if (water or 0) > 0 and (it.fluid or 0) < water then return list(o) end
                if (water or 0) == 0 and it.fluid and it.fluid > 0 then return list(o) end
            end
            for i = 0, conts:size() - 1 do
                for _, x in ipairs(conts:get(i).items) do
                    -- (a dish that holds all it can takes seasoning only: EvolvedRecipe.checkItemCanBeUse)
                    local room = x.spice or not it.extra or #it.extra < r.getMaxItems()
                    if takes[x._ft] and room and (not x.spice or r:isResultItem(it)) then o[#o + 1] = x end
                end
            end
            return list(o)
        end
        r.getPossibleItems = function()
            local o = {}
            for ft in pairs(takes) do o[#o + 1] = ft end
            table.sort(o)
            for i, ft in ipairs(o) do o[i] = { getFullType = function() return ft end } end
            return list(o)
        end
        DISHES[#DISHES + 1] = r
    end
    dish("Stew", "Base.Pot", { ["Base.Carrot"] = true, ["Base.Beef"] = true, ["Base.Salt"] = true }, 5)
    dish("Soup", "Base.Pot", { ["Base.Carrot"] = true, ["Base.Leek"] = true, ["Base.Salt"] = true }, 5)
    dish("Stirfry", "Base.Pan", { ["Base.Carrot"] = true, ["Base.Beef"] = true })
    dish("Beverage", "Base.Cup", { ["Base.Lemon"] = true, ["Base.Cup"] = true })
    getEvolvedRecipes = function() return list(DISHES) end
    ISInventoryPaneContextMenu = { getContainers = function() return list({ unpack(WORLD) }) end, getRealEvolvedItemUse = function() return 5 end }
    local ME = box("none")
    local CHR = { getPlayerNum = function() return 0 end, getInventory = function() return ME end, getPerkLevel = function() return 5 end,
                  getModData = function() return {} end, getUsername = function() return "sim" end }
    local function loadCK(root)
        freshZeD()
        ZeD.CraftingCore = { PANE_W_SPLIT = 240 }
        local ok, err = pcall(dofile, root .. LUA .. "CookingTab.lua")
        check("CookingTab.lua loads on the stubs (" .. (root == BASE and "old" or "new") .. ")", ok, err)
        return ZeD.CookingTab, ZeD
    end
    local OCK, OZ
    if OLD then OCK, OZ = loadCK(BASE) end
    local CK, NZ = loadCK(ROOT)
    local function vis(k, win) ZeD = (k == OCK) and OZ or NZ; return k.visible(win) end
    local function basesOf(s)
        local o = {}
        for _, key in ipairs(s.dishList) do
            for _, b in ipairs(s.bases[key]) do o[#o + 1] = key .. " " .. b.item._ft .. " " .. tostring(b.ok) .. " " .. tostring(b.mine) .. " " .. b.where end
        end
        return o
    end
    local function rowsText(k, s)
        ZeD = (k == OCK) and OZ or NZ
        local o = {}
        for i, g in ipairs(k._test.ingredients(s, CHR)) do
            o[i] = table.concat({ g.id, g.name, g.n, tostring(g.where), tostring(g.why), tostring(g.spice), g.kind }, " ")
            for _, it in ipairs(g.items) do o[i] = o[i] .. "," .. tostring(it.id) end
        end
        return o
    end
    local FOOD = { "Base.Carrot", "Base.Beef", "Base.Leek", "Base.Lemon", "Base.Salt", "Base.Hammer", "Base.Nails", "Base.Cup" }
    local id = 0
    local function randomWorld()
        WORLD = { ME, box("crate"), box("fridge"), box("floor") }
        local full = math.random() < 0.5
        for _, c in ipairs(WORLD) do
            c.items = {}
            for _ = 1, math.random(0, 8) do
                id = id + 1
                local ft = FOOD[math.random(full and 1 or 5, full and 8 or 7)]
                put(c, ft, { food = true, id = id, rotten = math.random() < 0.2, spice = ft == "Base.Salt" })
            end
            for _ = 1, math.random(0, 4) do
                put(c, ({ "Base.Pot", "Base.Pan", "Base.Cup" })[math.random(1, full and 3 or 2)], { fluid = ({ 0, 3, 9 })[math.random(1, 3)] })
            end
            for _ = 1, 2 do
                if math.random() < 0.25 then
                    put(c, "Base.PotStew", { extra = math.random() < 0.5 and { "a" } or { "a", "b", "c", "d" }, fluid = 9 })
                end
            end
        end
    end
    -- the same answers as before: the tab, the bases, the opening dish, the rows
    if OLD then
        local bad, yes = nil, 0
        for r = 1, 300 do
            randomWorld()
            CLOCK = CLOCK + 5000
            local a, b = { _playerObj = CHR }, { _playerObj = CHR }
            local va, vb = vis(OCK, a), vis(CK, b)
            if va then yes = yes + 1 end
            local ok, why = va == vb, tostring(va) .. " / " .. tostring(vb)
            if ok then ok, why = same(basesOf(a._cook), basesOf(b._cook)) end
            if ok then
                ZeD = OZ; local fa = OCK.firstDish(a._cook, CHR)
                ZeD = NZ; local fb = CK.firstDish(b._cook, CHR)
                ok, why = fa == fb, "opens on " .. tostring(fa) .. " / " .. tostring(fb)
                for _, s in ipairs({ a._cook, b._cook }) do
                    s.dish = fa
                    if r % 2 == 0 then s.plan = { { ft = "Base.Carrot", key = "x", name = "x", base = "x" } } end
                end
                if ok and fa then ok, why = same(rowsText(OCK, a._cook), rowsText(CK, b._cook)) end
                -- (with the types kept for the open tab)
                if ok and fa then
                    b._cook.drawnAt, b._cook.scanAt, b._cook.visAt = CLOCK, -1, nil
                    vis(CK, b)
                    ok, why = same(rowsText(OCK, a._cook), rowsText(CK, b._cook))
                    if not b._cook.types then ok, why = false, "no types kept" end
                end
            end
            if not ok and not bad then bad = "world " .. r .. ": " .. tostring(why) end
        end
        check("300 worlds: shown or not, the bases, the opening dish and the rows as before", bad == nil, bad)
        check("  (some show the tab, some do not)", yes > 60 and yes < 290, yes)
    end
    -- like bases are one question
    WORLD = { ME, box("crate") }
    ME.items = {}
    for _ = 1, 30 do put(WORLD[2], "Base.Pan", { fluid = 0 }) end
    for _ = 1, 10 do put(WORLD[2], "Base.Pot", { fluid = 0 }) end
    local win = { _playerObj = CHR }
    ASKS, CLOCK = 0, CLOCK + 5000
    check("40 pots and no food: no tab", vis(CK, win) == false)
    check("  ... three questions, not fifty", ASKS == 3, ASKS)
    ASKS = 0
    for _ = 1, 170 do CLOCK = CLOCK + 16; vis(CK, win) end
    check("nothing changed: not asked again within 3 s", ASKS == 0, ASKS)
    for _ = 1, 90 do CLOCK = CLOCK + 16; vis(CK, win) end
    check("  ... then once more", ASKS == 3, ASKS)
    put(ME, "Base.Carrot", { food = true })
    local t0 = CLOCK
    while not vis(CK, win) and CLOCK - t0 < 5000 do CLOCK = CLOCK + 16 end
    check("a carrot picked up: the tab is there within the look's second", CLOCK - t0 <= 1100, CLOCK - t0)
    ASKS = 0
    for _ = 1, 65 do CLOCK = CLOCK + 16; vis(CK, win) end
    check("a tab that shows: the pan that took it is asked first", ASKS == 1, ASKS)
    table.remove(ME.items)
    t0 = CLOCK
    while vis(CK, win) and CLOCK - t0 < 5000 do CLOCK = CLOCK + 16 end
    check("the carrot eaten: gone within the second", CLOCK - t0 <= 1100, CLOCK - t0)
    -- a pot that is its own question
    put(ME, "Base.Pot", { fluid = 9 })
    put(ME, "Base.Leek", { food = true })
    CLOCK = CLOCK + 1100; vis(CK, win); CLOCK = CLOCK + 16
    check("a pot with water beside ten empty ones: asked for itself", vis(CK, win) == true)
    WORLD[2].items, ME.items = {}, {}
    put(ME, "Base.PotStew", { extra = { "a", "b", "c", "d" }, fluid = 9 })
    put(ME, "Base.Carrot", { food = true })
    local one = { _playerObj = CHR }
    check("a stew that holds all it can: nothing goes in", vis(CK, one) == false)
    put(ME, "Base.PotStew", { extra = { "a" }, fluid = 9 })
    one = { _playerObj = CHR }
    check("  ... one with room beside it: asked for itself", vis(CK, one) == true)
    for _ = 1, 30 do put(WORLD[2], "Base.Pan", { fluid = 0 }) end

    -- slices: every look and question costs time
    for _ = 1, 3000 do put(WORLD[2], "Base.Nails") end
    for i = 1, 40 do dish("D" .. i, "Base.Bowl" .. i, {}); put(WORLD[2], "Base.Bowl" .. i) end
    CK, NZ = loadCK(ROOT)                      -- (the dishes are read once)
    ME.items = {}
    win = { _playerObj = CHR }
    vis(CK, win)
    local s = win._cook
    LOOKMS, ASKMS = 0.004, 1
    local worst, frames = 0, 0
    local before = s.bases
    for _ = 1, 300 do
        CLOCK = CLOCK + 16
        NZ._nowMs = CLOCK
        local c = CLOCK
        for _ = 1, 4 do vis(CK, win) end        -- (the strip asks it several times a frame)
        worst = math.max(worst, CLOCK - c)
        if CLOCK - c > 0.5 then frames = frames + 1 end
    end
    check("3,000 items and 40 dishes: no frame over about 3 ms of it", worst <= 3.3 and frames > 10, string.format("%.2f ms at most, %d frames", worst, frames))
    check("  ... and each look whole", s.bases ~= before and s.reachN == #WORLD[2].items + #ME.items, s.reachN)
    -- (the tab open and drawn before the strip asks: its draw takes the look up itself. The opening is not timed: it
    -- asks every dish for the one to open on)
    ZeD = NZ
    local okR, errR = pcall(CK.render, PANEL, win, 0, 0, 480, 400)
    worst, frames, before = 0, 0, s.bases
    for _ = 1, 300 do
        CLOCK = CLOCK + 16
        NZ._nowMs, ZeD = CLOCK, NZ
        local c = CLOCK
        if okR then okR, errR = pcall(CK.render, PANEL, win, 0, 0, 480, 400) end
        vis(CK, win)
        worst = math.max(worst, CLOCK - c)
        if CLOCK - c > 0.5 then frames = frames + 1 end
    end
    check("  ... nor with the tab open", okR and worst <= 5.3 and frames > 10 and s.bases ~= before,
        tostring(errR) .. string.format(" %.2f ms at most, %d frames", worst, frames))
    -- something moved in the middle of a look: the dish being planned is not lost
    ASKMS = 0
    for i = #WORLD[2].items, 1, -1 do if WORLD[2].items[i]._ft == "Base.Pan" then table.remove(WORLD[2].items, i) end end
    local pot = put(WORLD[2], "Base.Pan", { fluid = 0 })
    put(ME, "Base.Carrot", { food = true })
    s.scanAt, s.visAt = -1, nil
    NZ._nowMs = CLOCK; vis(CK, win)
    s.dish = "Stirfry"
    local lost, moved, lastRun = false, 0, nil
    for _ = 1, 1800 do
        CLOCK = CLOCK + 16; NZ._nowMs = CLOCK
        vis(CK, win)
        if s.scanRun and s.scanRun ~= lastRun then      -- (the pan goes from the crate to the player and back)
            local from, to = pot._cont, pot._cont == ME and WORLD[2] or ME
            for i = #from.items, 1, -1 do if from.items[i] == pot then table.remove(from.items, i) end end
            -- (every other time something else goes the other way, so no count shows it)
            if moved % 4 >= 2 and to.items[1] then
                local x = table.remove(to.items, 1)
                table.insert(from.items, 1, x); x._cont = from
            end
            to.items[#to.items + 1] = pot; pot._cont = to
            moved, lastRun = moved + 1, s.scanRun
        end
        if not s.bases.Stirfry then lost = true end
    end
    check("a pan moved while the look runs: its dish never leaves the lists", moved > 5 and not lost, moved)
    -- ... and one put, half way, from what is still to look through into what was looked through: not missed
    s.dish = nil
    local tot, looks, short, last = #ME.items + #WORLD[2].items, 0, nil, s.bases
    for _ = 1, 900 do
        CLOCK = CLOCK + 16; NZ._nowMs = CLOCK
        vis(CK, win)
        if s.scanRun and s.scanRun ~= lastRun and not s.scanRun.again then
            local x = table.remove(WORLD[2].items)
            ME.items[#ME.items + 1] = x; x._cont = ME
        end
        lastRun = s.scanRun
        if s.bases ~= last then
            looks, last = looks + 1, s.bases
            if s.reachN ~= tot then short = s.reachN end
        end
    end
    check("a thing moved while the look runs: every look counts it", looks > 5 and not short, tostring(short) .. " of " .. tot .. ", " .. looks .. " looks")
    -- after a Make (scanAt -1): whole and at once
    ME.items = {}
    s.scanAt, s.visAt = -1, nil
    local b0 = s.bases
    vis(CK, win)
    check("asked afresh (a Make done): a whole look at once", s.bases ~= b0 and not s.scanRun and s.reachN == #WORLD[2].items)
    LOOKMS, NZ._nowMs = 0, nil

    -- the rows: in view drawn, all stamped, the pop-up's rows only while it is open
    WORLD = { ME, box("crate") }
    ME.items = {}
    put(ME, "Base.Pan", { fluid = 0 })
    for i = 1, 60 do put(WORLD[2], "Base.Beef", { food = true, _name = "Beef " .. i }) end
    local function run(root)
        local K, Z = loadCK(root)
        ZeD = Z
        local w = { _playerObj = CHR, playerNum = 0 }
        CLOCK = CLOCK + 5000
        K.visible(w)
        local out = {}
        for f = 1, 30 do
            CLOCK = CLOCK + 16
            local c = w._cook
            c.listScroll = (f * 53) % 900
            MX, MY = 100, 60 + f * 7
            if f == 9 then c.popup = "dish" elseif f == 12 then c.popup = "base" elseif f == 15 then c.popup = "sort" elseif f == 18 then c.popup = nil end
            DRAWN = {}
            local ok, err = pcall(K.render, PANEL, w, 0, 0, 480, 400)
            if not ok then return nil, err end
            local o = {}
            for _, d in ipairs(DRAWN) do
                local y = tonumber(string.match(d, " (%-?[%d%.]+)$"))
                local kind = string.match(d, "^%a+")
                if kind == "list" or kind == "help" or kind == "head" or kind == "empty" then o[#o + 1] = d
                -- (words well inside the columns: what lies under the clip is not seen, drawn or not)
                elseif (kind == "text" or kind == "right") and y and y > 30 and y < 350 then o[#o + 1] = d end
            end
            for _, z in ipairs(c.zones) do o[#o + 1] = table.concat({ "zone", tostring(z.id), z.x, z.y, z.w, z.h, tostring(z.disabled), tostring(z.why) }, " ") end
            out[f] = { o, n = #DRAWN, modes = c.popup ~= "dish" and #c.dishGeo.modes or 0 }
        end
        return out
    end
    local b, errb = run(ROOT)
    check("the tab renders on the stubs", b ~= nil, errb)
    if b then
        local closed = 0
        for _, f in ipairs(b) do closed = closed + f.modes end
        check("the dish list's rows are made only while it is open", closed == 0, closed)
        if OLD then
            local a, erra = run(BASE)
            check("the old tab renders on the stubs", a ~= nil, erra)
            local bad, na, nb = nil, 0, 0
            for f = 1, a and 30 or 0 do
                local ok, why = same(a[f][1], b[f][1])
                if not ok and not bad then bad = "frame " .. f .. ", " .. why end
                na, nb = na + a[f].n, nb + b[f].n
            end
            check("30 frames: the same words in view, the same zones", bad == nil, bad)
            print(string.format("   60 rows, 30 frames: %d draws -> %d", na, nb))
            check("  ... with fewer draws", nb < na * 0.6, na .. " / " .. nb)
        end
    end
end

print("speed_craft_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
