-- ZeDUI/tools/qa/faults_maps_sim.lua  (Dec 22 2026; QA's hunt, the faults in the maps, Journal, fishing and vehicle files)
-- Each fault shown on the files as they were (a folder given as the first word, or ../base/) and gone in the files beside
-- this sim, and the ordinary case next to it still working. The real files or their real pieces run on stubs of the game.
-- Without the old files the new ones are checked alone.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_maps_sim.lua [folder of the old copy]
-- It prints FAIL lines and a last line "faults_maps_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_maps_sim%.lua$", "")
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
local oldNotes = read(OLD, "MapNotes.lua")
local haveOld = oldNotes ~= nil and not string.find(oldNotes, "function M.sync", 1, true)
if not haveOld then print("(no copy of the files as they were: the new ones alone)") end
-- from `from` to the end of the function (or to `to`, left out), "" when it is not there and may be missing
local function cut(src, from, to, missing)
    local a = string.find(src, from, 1, true)
    local b = a and string.find(src, to or "\nend\n", a, true)
    if not b then
        if not missing then error("not found: " .. from, 2) end
        return ""
    end
    return string.sub(src, a, to and b or b + 4)
end
local function run(code, name) return assert(loadstring(code, "=" .. name))() end

-- fn(root) answers whether each named thing is right: { { name, right, true for a fault of the old file, detail } ... }
local function both(what, fn)
    local ok, new = pcall(fn, ROOT)
    check(what .. ": runs", ok, new)
    if not ok then return end
    for _, r in ipairs(new) do check(what .. ": " .. r[1], r[2] == true, r[4]) end
    if not haveOld then return end
    local ok2, old = pcall(fn, OLD)
    check(what .. ": runs on the old file", ok2, old)
    if not ok2 then return end
    for _, r in ipairs(old) do
        if r[3] then check(what .. ": the old file has the fault: " .. r[1], r[2] ~= true)
        else check(what .. ": as before: " .. r[1], r[2] == true, r[4]) end
    end
end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as these pieces ask
-- ---------------------------------------------------------------------------
local realPrint = print
local NOW, HELD, CLIENT = 100000, false, false
local function buttonDown(b) return b == 0 and HELD end
isMouseButtonDown = buttonDown
function getTimestampMs() return NOW end
function isClient() return CLIENT end
function getText(k) return k end
function require() end
function instanceof(o, c) return type(o) == "table" and o._is ~= nil and o._is[c] == true end
local function list(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
-- (the game's rawget goes on to the class a table comes from)
local realRawget = rawget
function rawget(t, k)
    local v = realRawget(t, k)
    if v ~= nil then return v end
    local mt = getmetatable(t)
    if mt and type(mt.__index) == "table" then return rawget(mt.__index, k) end
    return nil
end
-- (the game goes on to the next listener when one throws, and keeps the one that threw; fire: how many threw)
local function events()
    return setmetatable({}, { __index = function(t, k)
        local ev = { list = {} }
        function ev.Add(fn) ev.list[#ev.list + 1] = fn end
        function ev.Remove(fn) for i = #ev.list, 1, -1 do if ev.list[i] == fn then table.remove(ev.list, i) end end end
        function ev.fire(...)
            local bad, now = 0, {}
            for i, fn in ipairs(ev.list) do now[i] = fn end
            for _, fn in ipairs(now) do if not pcall(fn, ...) then bad = bad + 1 end end
            return bad
        end
        t[k] = ev
        return ev
    end })
end
local function quiet(fn, ...)
    print = function() end
    local r = { pcall(fn, ...) }
    print = realPrint
    if not r[1] then error(r[2], 2) end
    return r[2]
end
local function idle() end
local function anything() return setmetatable({}, { __index = function() return idle end }) end

-- ---------------------------------------------------------------------------
-- c11-B2: a paper map's marks go to the server; c12-B6: a mark's menu is its player's
-- ---------------------------------------------------------------------------
local function store()
    local st = { syms = {} }
    local function new(text)
        local s = { text = text }
        function s:setRGBA(r, g, b, a) self.r, self.g, self.b, self.a = r, g, b, a end
        function s:getRed() return self.r end
        function s:getGreen() return self.g end
        function s:getBlue() return self.b end
        function s:isText() return self.text ~= nil end
        function s:isShared() return false end
        function s:isUserDefined() return true end
        function s:canClientModify() return true end
        for _, k in ipairs({ "setAnchor", "setScale", "setRotation", "setMatchPerspective", "setMinZoom", "setMaxZoom" }) do s[k] = idle end
        function s:setTranslatedText(t) self.text = t end
        st.syms[#st.syms + 1] = s
        return s
    end
    st.api = { addTexture = function() return new(nil) end, addTranslatedText = function(_, t) return new(t) end,
               getDefaultTextLayerID = function() return "text-note" end, getSymbolCount = function() return #st.syms end,
               getSymbolByIndex = function(_, i) return st.syms[i + 1] end, removeSymbolByIndex = function(_, i) table.remove(st.syms, i + 1) end,
               sendModifySymbol = idle }
    return st
end
both("marks on a map", function(root)
    ISMap = { SCALE = 0.666 }
    MapSymbolDefinitions = nil
    Events = events()
    ZeD = { tr = function(k) return k end, MapsTab = {} }
    dofile(root .. DIR .. "MapNotes.lua")
    local src = read(root, "MapsTab.lua")
    local place, menu = run([[
        local function _mapInk() return { erase = true, write = true, pen = { true, true } } end
        local function _toolAllowed() return true end
        local function _editAllowed() return true end
        local function _inkSay() end
        local function _inkColor() return 1 end
        local function _nextInkColor(i) return i + 1 end
        local function _optionNeeds() end
        local function _canShare() return false end
        local function _openSharing() end
        ]] .. cut(src, "function ZeD.MapsTab.noteWords(win)", nil, true) .. cut(src, "local function _placeAnnotationAt(mp, uiX, uiY)")
        .. cut(src, "local function _openAnnotContextMenu(mp, absX, absY, sym, api, fromPad)")
        .. "return _placeAnnotationAt, _openAnnotContextMenu", "MapsTab.lua (cut)")
    local paper, world = store(), store()
    local sent = 0
    local item = { syncItemFields = function() sent = sent + 1 end }
    local man = { playSoundLocal = idle, getPlayerNum = function() return 1 end }
    local function map(st, it)
        local win = {}
        return { _parentWin = win, _paperItem = it, playerObj = man, playerNum = 1, store = st,
                 mapAPI = { uiToWorldX = function(_, x) return x end, uiToWorldY = function(_, _, y) return y end } }, win
    end
    local N = ZeD.MapNotes
    N.panelAPI = function(mp) return mp.store.api end
    N.api = function() return world.api end
    N.SYMBOL_BY_ICON.star = "Star"
    local whose, opts
    ISContextMenu = { get = function(pn)
        whose, opts = pn, {}
        return { addOption = function(_, name, t, fn) opts[name] = function() fn(t) end; return {} end }
    end }
    local pm, pw = map(paper, item)
    local r = {}
    pw._mapActiveTool = "star"
    place(pm, 5, 5)
    r[1] = { "a mark on a paper is sent once", sent == 1 and #paper.syms == 1, true, sent }
    pw._mapActiveTool = "text"
    pw._mapTextEntry = { getText = function() return "Cache here" end }
    sent = 0; place(pm, 6, 6)
    r[2] = { "a note on a paper is sent once", sent == 1 and paper.syms[2].text == "Cache here", true, sent }
    pw._mapEdit = { sym = paper.syms[2], api = paper.api }
    pw._mapActiveTool = "text"
    pw._mapTextEntry.getText = function() return "Empty now" end
    sent = 0; place(pm, 6, 6)
    r[3] = { "its new words are sent", sent == 1 and paper.syms[2].text == "Empty now", true, sent }
    menu(pm, 0, 0, paper.syms[1], paper.api)
    sent = 0; opts.UI_ZeD_Map_ChangeColor()
    r[4] = { "its new color is sent", sent == 1, true, sent }
    sent = 0; opts.ContextMenu_Delete()
    r[5] = { "a mark taken off is sent", sent == 1 and #paper.syms == 1, true, sent }
    r[6] = { "the second player's mark opens the second player's menu", whose == 1, true, whose }
    local wm, ww = map(world, nil)
    ww._mapActiveTool = "star"
    sent = 0; place(wm, 5, 5)
    r[7] = { "a mark on the world map: made, nothing sent as an item", #world.syms == 1 and sent == 0, false }
    N.addSymbol = function() return nil end
    pw._mapEdit, pw._mapActiveTool = nil, "star"
    sent = 0; place(pm, 5, 5)
    r[8] = { "a mark that was not made sends nothing", sent == 0, false }
    return r
end)
both("whose map it is", function(root)
    ISUIElement = { new = function() return {} end }
    local WM = run("local ZeD_WorldMap = {}\n" .. cut(read(root, "MapsTab.lua"), "function ZeD_WorldMap:new(x, y, w, h, playerObj)")
        .. "return ZeD_WorldMap", "MapsTab.lua (new)")
    local mp = WM:new(0, 0, 10, 10, { getPlayerNum = function() return 1 end })
    return { { "the map carries its player's number", mp.playerNum == 1, true, mp.playerNum },
             { "a map with no player still opens", WM:new(0, 0, 10, 10, nil).dragging == false, false } }
end)

-- ---------------------------------------------------------------------------
-- c12-B7: an empty note box previews the word it will place
-- ---------------------------------------------------------------------------
both("the note's preview", function(root)
    ZeD = { tr = function() return "Note" end, MapsTab = {}, MapNotes = { inksOn = function() return { {} } end } }
    local shown
    PREVIEW = function(_, _, _, _, _, _, text) shown = text end
    local src = read(root, "MapsTab.lua")
    local WM = run("local ZeD_WorldMap = {}\nlocal _previewMark = PREVIEW\nlocal function _focusedEl() return nil end\nlocal function _inkShown() return 1 end\n"
        .. cut(src, "function ZeD.MapsTab.noteWords(win)", nil, true) .. cut(src, "function ZeD_WorldMap:renderToolCursor()")
        .. "return ZeD_WorldMap", "MapsTab.lua (preview)")
    local words = ""
    local mp = { _parentWin = { _mapActiveTool = "text", _mapTextEntry = { getText = function() return words end } },
                 getMouseX = function() return 5 end, getMouseY = function() return 5 end, getWidth = function() return 100 end, getHeight = function() return 100 end }
    WM.renderToolCursor(mp)
    local empty = shown
    words = "Base"
    WM.renderToolCursor(mp)
    return { { "an emptied box shows the word the click will write", empty == "Note", true, empty },
             { "typed words show as typed", shown == "Base", false, shown } }
end)

-- ---------------------------------------------------------------------------
-- c12-B1, B2, B5: the side list, and a hold on the map
-- ---------------------------------------------------------------------------
local function extensions(root)
    ZeD = { MapsTab = {}, tr = function(k) return k end, uiSound = idle, Focus = { mark = idle }, Help = { set = idle }, Molecules = anything() }
    ZeD.T = setmetatable({ px = function(n) return n end, sp = { scrollbarW = 8 }, buttonH = 20, checkboxSz = 12, hair = 1, selectionA = 1 },
        { __index = function() return {} end })
    ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #s * 6 end }
    ZeD.Atoms = anything()
    ZeD.Atoms.wrapText = function(s) return { s } end
    ZeD.Atoms.mouseIn = function() return false end
    ZeD.Atoms.truncateText = function(s) return s end
    dofile(root .. DIR .. "MapsTabExt.lua")
    return ZeD.MapsTabExt
end
both("the side list", function(root)
    local E = extensions(root)
    local hit, rows = nil, {}
    for i = 1, 30 do rows[i] = { key = "r" .. i, title = "Row " .. i, activate = function() hit = i end } end
    ZeD.MapsTab.addExtension("qa", { side = function() return { key = "qa", title = "QA", rows = rows } end })
    local win = { _mapSideOpen = true }
    -- the map 300 tall at y = 40 in the tab: the toolbar above it, the band under it
    local function frame(focId)
        win._mapExtZones, win._mapSideZone = {}, nil
        E.drawSide(anything(), win, 200, 0, 200, 300, 0, 40, focId, true)
    end
    local function click(y) hit = nil; frame(); return E.onClick(win, 250, y) end
    local r = {}
    r[1] = { "a click on the band under the list is the band's", click(345) == false and hit == nil, true, hit }
    r[2] = { "a click on a row in view is the row's", click(70) == true and hit == 1, false, hit }
    E.wheel(win, 250, 60, 3)   -- (three clicks of the wheel: 90 px)
    r[3] = { "scrolled, a click on the toolbar is the toolbar's", click(30) == false and hit == nil, true, hit }
    r[4] = { "scrolled, the row under the pointer takes its click", click(70) == true and hit == 3, false, hit }
    -- the controller: down the list a row at a time
    win._mapSideScroll = 0
    local lost = nil
    for i = 1, 30 do
        frame("map:side:qa:r" .. i); frame("map:side:qa:r" .. i)
        for _, z in ipairs(win._mapExtZones) do
            if z.id == "map:side:qa:r" .. i and (z.y < 40 or z.y + z.h > 340) then lost = lost or i end
        end
    end
    r[5] = { "the row with the controller's mark is in view", lost == nil, true, lost }
    win._mapSideScroll = 400
    frame("map:side:qa:r30"); frame("map:side:qa:r30")
    r[6] = { "the wheel is not fought while the mark stays", win._mapSideScroll == 400, false, win._mapSideScroll }
    frame("map:side:qa:r1"); frame("map:side:qa:r1")
    r[7] = { "back on the first row the list is at its top", win._mapSideScroll == 0, true, win._mapSideScroll }
    return r
end)
both("a hold on the map let go elsewhere", function(root)
    local E = extensions(root)
    local win = {}
    local drawn, ended = 0, 0
    ZeD.MapsTab.addExtension("pen", { armed = function() return true end, mouseDown = function() return true end,
        mouseMove = function() drawn = drawn + 1 end, mouseUp = function() ended = ended + 1 end })
    local src = read(root, "MapsTab.lua")
    local WM = run("local ZeD_WorldMap = {}\nlocal Ext = ZeD.MapsTabExt\n" .. cut(src, "function ZeD_WorldMap:onMouseUp(x, y)")
        .. cut(src, "function ZeD_WorldMap:onMouseMoveOutside(dx, dy)") .. "return ZeD_WorldMap", "MapsTab.lua (mouse)")
    local x = 100
    local mp = setmetatable({ _parentWin = win, getMouseX = function() return x end, getMouseY = function() return 100 end,
                              getX = function() return 0 end, getY = function() return 0 end }, { __index = WM })
    local function press() HELD, drawn, ended = true, 0, 0; E.mouseDown(mp, win, x, 100); mp.dragging, mp.dragMoved = true, true end
    -- an ordinary stroke: pressed, drawn over three frames, let go
    press()
    for i = 1, 3 do x = 100 + i; E.mouseMove(mp, win) end
    HELD = false
    mp:onMouseUp(x, 100)
    local plain = drawn == 3 and ended == 1 and mp._extCapture == nil and mp.dragging == false
    -- let go over a window beside the map: the map hears nothing, then the pointer comes back
    press()
    E.mouseMove(mp, win)
    HELD, drawn = false, 0
    mp:onMouseMoveOutside(1, 0)
    for i = 1, 5 do x = 100 + i; E.mouseMove(mp, win) end
    local beside, n = drawn == 0 and ended == 1 and mp._extCapture == nil, drawn
    mp._extCapture = nil
    -- let go over a window that lies on the map itself
    press()
    HELD = false
    for i = 1, 5 do E.mouseMove(mp, win) end
    return { { "an ordinary stroke", plain, false }, { "nothing is drawn with no button held", beside, true, n },
             { "... nor when it was let go over a window on the map", drawn == 0 and ended == 1 and mp.dragging == false, true, drawn } }
end)

-- ---------------------------------------------------------------------------
-- c11-B1, B4: Journal > Recipes (the lists' code of the Craft tab is the one beside this sim in both runs)
-- ---------------------------------------------------------------------------
both("the Journal's recipes", function(root)
    ZeD = { CraftingCore = {}, JournalTab = {} }
    local CC = ZeD.CraftingCore
    local cc = read(ROOT, "CraftingCore.lua")
    local code = "local ROWS_FRAME_MS, ROWS_STALE_MS, BG_BATCH_SIZE, _phaseN = 3, 500, 15, 0\nlocal CC = ZeD.CraftingCore\n"
    for _, f in ipairs({ "due(", "rowsBegin(", "refreshRow(", "rowsEnd(", "rowsRun(", "countWithTypes(", "quickCraftCheck(", "backgroundIngredientScan(", "buildTypeCache(" }) do
        code = code .. cut(cc, "function CC." .. f)
    end
    run(code, "CraftingCore.lua (cut)")
    CC.slotNeed = function(inp) return inp.need end
    local bag = {}
    local cont = { getItems = function() return list(bag) end, getContentsWeight = function() return #bag end }
    CC.countContainers = function() return list({ cont }) end
    local function thing(t) return { getFullType = function() return t end } end
    local known, entries = {}, {}
    for i = 1, 100 do
        local rec = { i = i }
        entries[i] = { name = "R" .. i, recipe = rec, needLearn = i > 50, inputDefs = { { validTypes = { ["Base.T" .. i] = true }, need = 1 } } }
        known[rec] = i <= 50
    end
    ENTRIES = entries
    local win = { _playerObj = { isRecipeKnown = function(_, rec) return known[rec] end }, _jrecipeState = {} }
    local sorted, rows = 0, nil
    CC.render = function(_, _, _, _, _, _, state, _, data)
        if state.filterDirty then sorted = sorted + 1; state.filterDirty = false end
        rows = data
    end
    local src = read(root, "JournalTab.lua")
    local head = "local _jFlatRecipes, _jCategories = ENTRIES, {}\nlocal _noRecipes, _noCategories = {}, {}\nlocal _jrecipeConfig = {}\n"
        .. "local function buildJournalRecipeCatalog() return true end\nlocal function _gatherJRecipeDetail() end\n"
    if string.find(src, "local function jRecipeRow", 1, true) then   -- (the rows in place, the first list made by rowsRun)
        head = head .. cut(src, "local function jRecipeRow", "\nlocal JROWS_MS") .. "\nlocal JROWS_MS, JPAGE_MS = 1000, 5\nlocal function recipesAhead() return true end\n"
    end
    local render = run(head .. cut(src, "function ZeD.JournalTab.gatherRecipeData(playerObj, win)")
        .. cut(src, "local JSCAN_MS = 5000", "\nlocal function getJRecipeState(win)", true) .. "\n" .. cut(src, "local function getJRecipeState(win)")
        .. cut(src, "local function renderRecipes(panel, win, x, y, w, h)") .. "return renderRecipes", "JournalTab.lua (cut)")
    local function draw(ms) for _ = 1, ms / 8 do NOW = NOW + 8; render(nil, win, 0, 0, 0, 0) end end
    local function status(i) return rows.recipes[i].status end
    bag = { thing("Base.T3"), thing("Base.T40") }
    draw(3000)
    local green, dim, all = 0, 0, 1250   -- (ten seconds of frames)
    for _ = 1, all do
        draw(8)
        if status(3) == "craftable" and status(40) == "craftable" then green = green + 1 end
        if status(4) == "missing" and status(60) == "locked" then dim = dim + 1 end
    end
    local r = { { "one he has the things for reads so on every frame", green == all, true, green .. " of " .. all },
                { "one he has not reads missing, an unknown one locked", dim == all, true, dim .. " of " .. all } }
    bag = { thing("Base.T4") }
    draw(8000)
    r[3] = { "what he carries changed: both dots follow", status(3) == "missing" and status(4) == "craftable", true, status(3) .. " " .. status(4) }
    sorted = 0
    draw(12000)
    r[4] = { "nothing changed: the list is not sorted again", sorted == 0, false, sorted }
    known[entries[60].recipe] = true
    draw(2500)
    r[5] = { "one learned: its row turns and the list is filtered again", status(60) ~= "locked" and sorted > 0, true, sorted }
    known[entries[60].recipe] = false
    draw(8000)
    r[6] = { "a row not known any more is locked, whatever the scan said", status(60) == "locked", false, status(60) }
    return r
end)

-- ---------------------------------------------------------------------------
-- c11-B6: the kill rows
-- ---------------------------------------------------------------------------
local bothFold = read(ROOT, "KillFold.lua") and both or function() end   -- (1.2's file: the stable line has no such fold)
bothFold("the kill rows", function(root)
    Events = events()
    WeaponCategory = { AXE = "AXE" }
    ZeD = { tr = function(k) return k end, T = {} }
    local man = { _is = { IsoGameCharacter = true }, md = {}, kills = 0 }
    function man:getModData() return self.md end
    function man:getZombieKills() return self.kills end
    function man:getVehicle() return self.car end
    function getSpecificPlayer(n) return n == 0 and man or nil end
    dofile(root .. DIR .. "KillTracker.lua")
    dofile(root .. DIR .. "KillFold.lua")
    Events.OnGameStart.fire()
    local id = 0
    local function dies(by, target, state, weapon)
        id = id + 1
        local n = id
        local z = { getID = function() return n end, isOnFire = function() return false end, getAttackedBy = function() return by end,
                    getActionStateName = function() return state or "walktoward" end, getTarget = function() return target end }
        if weapon then Events.OnHitZombie.fire(z, by, "Head", weapon) end
        if by then by.kills = by.kills + 1 end
        Events.OnZombieDead.fire(z)
    end
    local ORDER = { { key = "Axe", tr = "Axe" }, { key = "Other", tr = "Other" } }
    local function view()
        local v = ZeD.KillFold.ownView(ZeD.KillTracker.data(man), ZeD.KillTracker.total(man), ORDER)
        local by, sum = {}, 0
        for _, row in ipairs(v.rows) do by[row.label], sum = row.count, sum + row.count end
        return by.UI_ZeD_Journal_KillVehicle, by.Axe, by.Other, sum
    end
    local axe = { getType = function() return "Axe" end, getFullType = function() return "Base.Axe" end,
                  getScriptItem = function() return { containsWeaponCategory = function(_, c) return c == "AXE" end } end,
                  getExplosionPower = function() return 0 end, getExplosionRange = function() return 0 end }
    dies(man, nil, nil, axe)
    local car, ax, other, sum = view()
    local r = { { "an axe's kill", ax == 1 and sum == 1, false } }
    -- at the wheel: one lying down, then one killed outright by the impact, still walking as it dies
    man.car = { getDriver = function() return man end }
    dies(man, man, "onground")
    car, ax, other, sum = view()
    r[2] = { "one on the ground under the car", car == 1 and sum == 2, false }
    dies(man, man)
    car, ax, other, sum = view()
    r[3] = { "one killed standing by the car is the car's", car == 2 and sum == 3, true, car }
    man.car = { getDriver = function() return nil end }   -- (a seat, no one at the wheel)
    dies(man)
    car, ax, other, sum = view()
    r[4] = { "a kill no row knows is under Other: the rows add up", sum == 4 and ZeD.KillTracker.total(man) == 4 and other >= 1, true, sum }
    r[5] = { "nothing of it is stored", (man.md.ZeD_Kills.weapon.Other or 0) == 0, false }
    man.car = nil
    dies(nil)
    r[6] = { "another's kill adds nothing", ZeD.KillTracker.total(man) == 4 and select(4, view()) <= 4, false }
    return r
end)

-- ---------------------------------------------------------------------------
-- c07-B1: the bait used, on a server; c07-B2: the mouse held on the line's keys
-- ---------------------------------------------------------------------------
local function fishing(root)
    Events = events()
    Perks = { Fishing = 1 }
    local lost
    Fishing = { States = { PickupFish = { start = function(self) if lost then self.manager.fishingRod.rodItem.md.fishing_Lure = nil end end }, Cast = { start = idle } },
                FishingRod = { isReel = idle, isReleaseLine = idle } }
    ZeD = { tr = function(k) return k end }
    function getGameTime()
        return { getYear = function() return 1993 end, getMonth = function() return 6 end, getDay = function() return 8 end, getHour = function() return 9 end,
                 getMinutes = function() return 0 end, getWorldAgeHours = function() return 40 end, getTimeOfDay = function() return 9 end }
    end
    dofile(root .. DIR .. "FishingLog.lua")
    local L = ZeD.FishingLog
    L.tackle = function() return nil end
    L.install()
    local function person(pn, id)
        return { md = {}, getModData = function(s) return s.md end, getPerkLevel = function() return 0 end, getPlayerNum = function() return pn end,
                 getUsername = function() return "one" .. pn end, getOnlineID = function() return id end }
    end
    local man, second = person(0, 7), person(1, 9)
    local rod = { md = {}, getModData = function(s) return s.md end, getScriptItem = function() return { getDisplayName = function() return "Rod" end } end }
    local fish = { getFullType = function() return "Base.Pike" end, getName = function() return "Pike" end, getActualWeight = function() return 1 end, getModData = function() return {} end }
    local mgr = { player = man, fishingRod = { rodItem = rod, bobber = { getX = function() return 1 end, getY = function() return 1 end, fish = { fishItem = fish } } } }
    local function land(used, two)
        mgr.player = two and second or man
        rod.md.fishing_Lure, mgr.fishingRod.bobber.lure, lost = "Base.Worm", "Base.Worm", used
        Fishing.States.PickupFish.start({ manager = mgr })
    end
    local function worms(two)
        local tr = L.data(two and second or man).trip
        return tr and tr.baits["Base.Worm"] or 0
    end
    return worms, land, function(two) mgr.player = two and second or man; Fishing.States.Cast.start({ manager = mgr }) end
end
both("the bait used", function(root)
    CLIENT = false
    local worms, land = fishing(root)
    land(true); land(false)
    local r = { { "alone: the catch that took the worm counts it", worms() == 1, false, worms() } }
    CLIENT = true
    local cast
    worms, land, cast = fishing(root)
    local function word(who) Events.OnServerCommand.fire("fishing", "consumeLure", { playerOnlineId = who, rodId = 3 }) end
    cast(); land(false); word(7)
    r[2] = { "on a server: the server's word counts it", worms() == 1, true, worms() }
    word(7)
    r[3] = { "a second word with no catch counts nothing", worms() <= 1, false, worms() }
    cast(); land(false); word(8); cast(); word(7)
    r[4] = { "another player's word, or one after the next cast, counts nothing", worms() <= 1, false, worms() }
    -- (split screen on a server: both land, and one casts again, before the server's words come)
    worms, land, cast = fishing(root)
    cast(); cast(true); land(false); land(false, true); word(7); word(9)
    r[5] = { "two players land together: each one's bait is counted", worms() == 1 and worms(true) == 1, true, worms() .. " " .. worms(true) }
    cast(); land(false); cast(true); word(7)
    r[6] = { "the second player's cast leaves the first one's bait to be counted", worms() == 2, true, worms() }
    CLIENT = false
    return r
end)
both("Reel in held with the mouse", function(root)
    ZeD = { Input = {}, Molecules = { drawBand = function()
        return 1, { buttons = { { x = 0, y = 0, w = 50, h = 20 }, { x = 60, y = 0, w = 50, h = 20 } }, lead = {} }
    end } }
    local pulls = {}
    LOG = { pull = function(id) pulls[#pulls + 1] = id end }
    ST = { sy = 0, sh = 0, scroll = {}, band = {} }
    local src = read(root, "FishingTab.lua")
    local FT = run("local FT = {}\nlocal Log = LOG\nlocal _bandSpec = {}\nlocal function state() return ST end\nlocal function focusOf() return nil end\nlocal function sound() end\nlocal function pick() end\n"
        .. cut(src, "function FT.drawBand(panel, win, st, s, x, y, w)") .. cut(src, "function FT.onClick(win, x, y)") .. "return FT", "FishingTab.lua (cut)")
    FT.band = function() return { buttons = { { id = "reel" }, { id = "release" } }, lead = {} } end
    FT.press = function(_, id) pulls[#pulls + 1] = "press " .. id end
    local mx, right = 0, false
    isMouseButtonDown = function(b) return b == 0 and HELD or b == 1 and right end
    local panel = { getMouseX = function() return mx end, getMouseY = function() return 5 end }
    local function frames(n) for _ = 1, n do FT.drawBand(panel, {}, ST, {}, 0, 0, 200) end end
    frames(1)
    local r = {}
    mx, HELD = 10, true   -- (the ordinary press: down on Reel in, held, let go)
    FT.onClick({}, 10, 5); frames(4)
    r[1] = { "pressed on Reel in and held: the line comes in", #pulls == 5 and pulls[5] == "reel", false, #pulls }
    HELD, pulls = false, {}
    frames(3)
    r[2] = { "let go: no more", #pulls == 0, false, #pulls }
    right = true   -- (the game's own let out)
    frames(3)
    r[3] = { "the right button held over Reel in pulls nothing", #pulls == 0, true, #pulls }
    right, pulls = false, {}
    mx, HELD = 150, true   -- (the game's own reel, pressed in the world, sliding over the key)
    frames(1); mx = 70; frames(3)
    r[4] = { "a press from elsewhere sliding over Let out line pulls nothing", #pulls == 0, true, #pulls }
    HELD = false
    isMouseButtonDown = buttonDown
    return r
end)

-- ---------------------------------------------------------------------------
-- c07-B4: a new character's finds; c07-B5: the machine's prompt on the Interact button
-- ---------------------------------------------------------------------------
both("Recent finds", function(root)
    Events = events()
    ISSearchManager = { spotIcon = idle }
    ISForageAction = nil
    ScriptManager = { instance = { FindItem = idle } }
    ZeD = { tr = function(k) return k end, ForagingTab = { _findQueues = {} } }
    local src = read(root, "ForagingTab.lua")
    run("local function angleToBearing() return 'N' end\nlocal FINDS_MAX = 20\nlocal _origSpotIcon\n"
        .. string.sub(src, (string.find(src, "local function installForageHook()", 1, true))), "ForagingTab.lua (cut)")
    ZeD.ForagingTab.dropFind = idle
    Events.OnGameStart.fire()
    Events.OnCreatePlayer.fire(0, {})
    local function find(pn, id)
        ISSearchManager.spotIcon({ player = pn, character = { getX = function() return 0 end, getY = function() return 0 end } }, { iconID = id, xCoord = 3, yCoord = 4, itemType = "Base.Worm" })
    end
    find(0, "a"); find(1, "b")
    local Q = ZeD.ForagingTab._findQueues
    local r = { { "a find is listed", Q[0] ~= nil and #Q[0] == 1, false } }
    Events.OnCreatePlayer.fire(0, {})
    r[2] = { "a new character starts with none", Q[0] == nil or #Q[0] == 0, true }
    r[3] = { "the other player's stay", Q[1] ~= nil and #Q[1] == 1, false }
    find(0, "c")
    r[4] = { "and his own come", Q[0][1].id == "c", false }
    return r
end)
both("a machine's prompt", function(root)
    JoypadButton = { A = "A", B = "B", X = "X", Y = "Y", LeftBump = "LB", RightBump = "RB" }
    local on = "A"
    CharacterJoypadButtonBinding = { Interact = { getJoypadButton = function() return on end } }
    ZeD = { tr = function(k) return k end }
    ISButtonPrompt = { zedFacePop = "press" }
    ISWorldObjectContextMenu = { getMoveableDisplayName = function(o) return o.name end }
    local far = { getObjects = function() return list({ { name = "Washer", machine = true } }) end }
    local here = { getObjects = function() return list({}) end, getAdjacentSquare = function() return far end, isSomethingTo = function() return false end }
    function getSpecificPlayer() return { getVehicle = idle, getCurrentSquare = function() return here end } end
    local src = read(root, "FacePop.lua")
    local from = string.find(src, "local NONE_MS = 100", 1, true) and "local NONE_MS = 100" or "function FP.padPrompt(bp, dir)"
    local fn = run("local FP = { on = function() return true end }\nlocal TF = { showingObj = function() return false end }\nlocal function now() return getTimestampMs() end\nlocal function isMachine(o) return o.machine == true end\n"
        .. cut(src, from, "\n-- the hooks, once each") .. "\nreturn FP.padPrompt", "FacePop.lua (cut)")
    local function ask(game)
        NOW = NOW + 1000
        local bp = { player = 0, xPrompt = game }
        function bp:setAPrompt(s, f) self.aPrompt, self.aFunc = s, f end
        function bp:setXPrompt(s, f) self.xPrompt, self.xFunc = s, f end
        function bp:setButtonBindingPrompt(b, ...) if b:getJoypadButton() == "X" then self:setXPrompt(...) else self:setAPrompt(...) end end
        fn(bp, "N")
        return bp
    end
    local bp = ask()
    local r = { { "Interact on A, as it comes: the washer's name on A", bp.aPrompt == "Washer" and bp.aFunc == "press" and bp.xPrompt == nil, false } }
    on = "X"
    bp = ask()
    r[2] = { "Interact moved to X: its name on X", bp.xPrompt == "Washer" and bp.xFunc == "press" and bp.aPrompt == nil, true, tostring(bp.aPrompt) .. " " .. tostring(bp.xPrompt) }
    bp = ask("Turn on")
    r[3] = { "... and the game's own Turn on there stays alone", bp.xPrompt == "Turn on" and bp.aPrompt == nil, true, bp.aPrompt }
    return r
end)

-- ---------------------------------------------------------------------------
-- c11-B3: the Survey map on another world
-- ---------------------------------------------------------------------------
both("the Survey map", function(root)
    -- (42.23's IsoMetaGrid: the world's map name, a list split at each ";", or one map and all its map.info's lots name;
    -- a folder with no map.info is left out of one map's)
    local world, drew
    local LOTS = { ["Muldraugh, KY"] = {}, ["Riverside, KY"] = { "Muldraugh, KY" }, ["Another County, OH"] = {} }
    function getWorld() return { getMap = function() return world end } end
    function getLotDirectories()
        local dirs = {}
        local function add(m)
            for _, d in ipairs(dirs) do if d == m then return end end
            if not LOTS[m] then return end
            dirs[#dirs + 1] = m
            for _, l in ipairs(LOTS[m]) do add(l) end
        end
        if string.find(world, ";", 1, true) then for m in string.gmatch(world, "[^;]+") do dirs[#dirs + 1] = m end else add(world) end
        return { contains = function(_, m) for _, d in ipairs(dirs) do if d == m then return true end end return false end }
    end
    ZeD = { MapsSurveyData = { lakes = { { tex = "l", x1 = 0, y1 = 0, x2 = 1, y2 = 1 } } } }
    DREW = function(k) return function() drew[k] = true end end
    local src = read(root, "MapsSurvey.lua")
    local M = run([[
        local M = {}
        local MINZ, Z_BRIDGE_MIN, Z_PLACE_MIN, Z_SHIELD_MIN, Z_SHIELD_MAX, Z_TOWN_MAX = 0, 15, 15, 12.5, 17.5, 13.5
        local function rgb() return 0, 0, 0 end
        local inkRGB = rgb
        local function lakeName(i) return "lake" .. i end
        local function clearFills() end
        local function zoomOf() return 13 end
        local function pxPerSquare() return 1 end
        local function viewMoved() end
        local drawZone, drawGrid, drawBridges, drawPlaces = DREW("zone"), DREW("grid"), DREW("bridges"), DREW("places")
        local drawShields, drawTowns, drawScale = DREW("shields"), DREW("towns"), DREW("scale")
        ]] .. cut(src, "local function knox(mp)", nil, true) .. cut(src, "function M.lakes(mp, pal)") .. cut(src, "function M.drawMap(mp, win)") .. "return M", "MapsSurvey.lua (cut)")
    M.palette = function() return { lake = "" } end
    -- (all of Knox County's, none of it, the scale bar)
    local function show(w)
        world, drew = w, {}
        local lakes = 0
        local style = { indexOfLayer = function() return 1 end, getLayerByName = idle, moveLayer = idle, newTextureLayer = function() lakes = lakes + 1; return anything() end }
        local mp = { style = "survey", mapAPI = { getStyleAPI = function() return style end } }
        M.lakes(mp, M.palette())
        M.drawMap(mp, {})
        local n = lakes + (drew.zone and 1 or 0) + (drew.grid and 1 or 0) + (drew.towns and 1 or 0) + (drew.shields and 1 or 0)
        return n == 5 and drew.scale == true, n == 0 and drew.scale == true
    end
    return { { "Knox County: its lakes, towns, grid and edge", (show("Muldraugh, KY")), false },
             { "... with a map mod beside it", (show("SomeTown;Muldraugh, KY")), false },
             { "... from a town's map that brings it in", (show("Riverside, KY")), false },
             { "... and when the game has no answer", (show(nil)), false },
             { "another world: none of them, the scale bar stays", select(2, show("Another County, OH")), true },
             { "... two of them as well", select(2, show("Another County, OH;Its Harbor")), true } }
end)

-- ---------------------------------------------------------------------------
-- c13-B2: split screen, another player's look at a car
-- ---------------------------------------------------------------------------
both("looks at cars", function(root)
    local src = read(root, "MechanicsTab.lua")
    ZeD = {}
    Events = events()
    local MT, INSP = run([[
        local MT = {}
        local INSP, PIN, KEEP_TILES = {}, {}, 6
        local function st(w) w._mech = w._mech or { vehicles = {} }; return w._mech end
        local function currentEntry() return nil end
        local function setMechOpen(v, on) v.open = on end
        local function distTo(c, v) return math.abs(c.x - v.x) end
        local function carGone(v) return v.gone == true end
        function MT.buildVehicles() return {} end
        function MT.modClose() end
        ]] .. cut(src, "local function endInspection(vid, chr, gone)") .. cut(src, "function MT.endLooks(chr)")
        .. cut(src, "function MT.closeHoodLook(chr, vehicle, part)") .. cut(src, "function MT.refresh(win)") .. cut(src, "function MT.openFromAction(chr, vehicle, usedHood)") .. "return MT, INSP", "MechanicsTab.lua (cut)")
    local one = { x = 0, getPlayerNum = function() return 0 end }
    local two = { x = 50, getPlayerNum = function() return 1 end }
    local function car(id, x) return { x = x, getId = function() return id end } end
    local win = { _playerObj = one, _activeTab = "vehicle" }
    -- (split view off, as it ships: the second player gets no window of ZeD's)
    ZeD_WorldWindow = { isOpen = function(pn) return pn == 0 end, open = idle, getWindow = function(pn) return pn == 0 and win or nil end }
    local mine, theirs = car(1, 2), car(2, 51)
    local r = { { "a look opens on the first player's window", MT.openFromAction(one, mine) == true and INSP[1] ~= nil and mine.open == true, false } }
    MT.refresh(win)
    r[2] = { "... and lasts while he is near", INSP[1] ~= nil, false }
    r[3] = { "the second player gets the game's window and leaves no look behind", MT.openFromAction(two, theirs) == false and INSP[2] == nil, true }
    theirs.open, INSP[2] = true, { vehicle = theirs, chr = two }   -- (split view on: his own look)
    MT.refresh(win)
    r[4] = { "the first player's window does not end the second's look", INSP[2] ~= nil and theirs.open == true, true }
    INSP[2] = { vehicle = theirs, chr = two }
    MT.endLooks(one)
    r[5] = { "nor does its closing, which ends his own", INSP[2] ~= nil and INSP[1] == nil and mine.open == false, true }
    MT.openFromAction(one, mine)
    one.x = 20
    MT.refresh(win)
    r[6] = { "walked away: his own look ends", INSP[1] == nil and mine.open == false, false }
    -- E at the open hood of a car that is looked at
    local hood = { getDoor = function() return { isOpen = function() return true end } end }
    one.x = 0
    MT.openFromAction(one, mine)
    r[7] = { "the second player's E at the hood is the game's, the first one's look goes on",
             MT.closeHoodLook(two, mine, hood) == false and INSP[1] ~= nil and mine.open == true, true }
    if not INSP[1] then MT.openFromAction(one, mine) end
    r[8] = { "his own E ends it", MT.closeHoodLook(one, mine, hood) == true and INSP[1] == nil and mine.open == false, false }
    r[9] = { "a car nobody looks at: the game's", MT.closeHoodLook(one, mine, hood) == false, false }
    return r
end)

-- ---------------------------------------------------------------------------
-- c44-B6: a quick note on a server
-- ---------------------------------------------------------------------------
both("a quick note", function(root)
    ISBaseTimedAction = { new = function(self, c) return setmetatable({ character = c }, { __index = self }) end, perform = idle, stop = idle }
    function ISBaseTimedAction:derive() return setmetatable({}, { __index = self }) end
    ZeD = { tr = function(k) return k end }
    ItemTag = nil
    function syncItemFields(_, it) it.synced = true end
    quiet(dofile, root .. DIR .. "ZeD_WriteNoteAction.lua")
    -- LuaTimedActionNew, start (42.23's jar): on a client a class with complete() is handed to the server, which has no
    -- such class and turns it down, and the client's update stops it. Without one the client does it all.
    local function play(client)
        local it = { pages = {}, getType = function() return "Notebook" end, seePage = function(s, i) return s.pages[i] end,
                     addPage = function(s, i, t) s.pages[i] = t end, getPageToWrite = function() return 10 end }
        local a = ZeD_WriteNoteAction.new(ZeD_WriteNoteAction, { playSound = idle }, it, 1, "Water at the farm", nil)
        if client and a.complete ~= nil then a:stop() else a:perform() end
        return it.pages[1] ~= nil and string.find(it.pages[1], "Water at the farm", 1, true) ~= nil and it.synced == true
    end
    return { { "alone: written", play(false), false }, { "on a server: written and sent", play(true), true } }
end)

-- ---------------------------------------------------------------------------
-- c50-B1: a find's own pointer place; c51-B3: the map key's retry
-- ---------------------------------------------------------------------------
both("a find's pointer", function(root)
    ZeD = { Safe = { on = function() return false end, fault = idle } }
    getTexture = idle
    ISSearchManager = nil
    ISBaseIcon = { renderPinIcon = idle, addWorldMarker = idle }
    ISBaseIcon.__index = ISBaseIcon   -- (the game's derive: a class's metatable is the base itself)
    function ISBaseIcon:setWorldMarkerPosition() self.placed = "base" end
    local SUBS = { "ISWorldItemIcon", "ISStashIcon", "ISWorldItemIconTrack" }
    for _, n in ipairs(SUBS) do
        local cls = setmetatable({}, ISBaseIcon)
        cls.__index = cls
        function cls:setWorldMarkerPosition() self.placed = n end
        _G[n] = cls
    end
    local file = assert(loadfile(root .. DIR .. "Overrides/ForagePins.lua"))
    local r = {}
    for pass = 1, 2 do   -- (the second time: the file loaded again)
        quiet(file)
        local own = true
        for _, n in ipairs(SUBS) do
            local icon = setmetatable({}, _G[n])
            icon:setWorldMarkerPosition()
            own = own and icon.placed == n
        end
        r[pass] = { pass == 1 and "ground items and tracks keep their own place" or "... and after a reload", own, true }
    end
    local icon = setmetatable({}, ISBaseIcon)
    icon:setWorldMarkerPosition()
    r[3] = { "a plain find has the base's", icon.placed == "base", false }
    return r
end)
both("the Map key", function(root)
    Events = events()
    ISWorldMap_instance = nil
    ISWorldMap = { ShowWorldMap = idle, HideWorldMap = function() ISWorldMap_instance:close() end, ToggleWorldMap = idle }   -- (Hide as the game's: ISWorldMap.lua 1574)
    function getSpecificPlayer() return {} end
    local strip, popped, bad, at = {}, 0, false, nil
    local win = { _actionTabStrip = strip, _activeTab = "maps" }
    ZeD_WorldWindow = { isOpen = function() return true end, open = idle, getWindow = function() return win end }
    ZeD = { tr = function(k) return k end, Safe = { on = function() return false end }, windowsFor = function() return true end,
            MapsTab = { isAllowed = function() return true end, tooDark = function() return false end,
                        openPopout = function() if bad then error("no map") end; popped = popped + 1 end } }
    quiet(dofile, root .. DIR .. "Overrides/WorldMap.lua")
    local function ticks(n) return quiet(function() local b = 0; for _ = 1, n do b = b + Events.OnTick.fire() end return b end) end
    ISWorldMap.ShowWorldMap(0, 120, 130, 18)
    ticks(2)
    strip._hitZones = { { id = "tab:maps", x = 0, y = 0 } }
    win._worldMapPanel = { mapAPI = { centerOn = function(_, x) if type(x) ~= "number" then error("no centerOn for that") end; at = x end, setZoom = idle } }
    ticks(3)
    local r = { { "asked for a place: the map unfolds and looks there, and the asking ends", popped == 1 and at == 120 and #Events.OnTick.list == 0, false } }
    ISWorldMap.ShowWorldMap(0, {}, {})
    local b = ticks(100)
    r[2] = { "a place that is no number fails once", b == 1 and #Events.OnTick.list == 0, true, b }
    strip._hitZones, bad, Events.OnTick.list = nil, true, {}
    ISWorldMap.ShowWorldMap(0)
    strip._hitZones = { { id = "tab:maps", x = 0, y = 0 } }
    ticks(100)
    r[3] = { "a map that fails to unfold is not asked for on every tick", #Events.OnTick.list == 0, true, #Events.OnTick.list }
    local fine, why = pcall(ISWorldMap.HideWorldMap, 0)
    r[4] = { "a mod puts the map away where the game's was never made: nothing thrown", fine, true, why }
    local closed = 0
    ISWorldMap_instance = { isVisible = function() return false end, close = function() closed = closed + 1 end }
    pcall(ISWorldMap.HideWorldMap, 0)
    ISWorldMap_instance = nil
    r[5] = { "the game's own map is put away by the game", closed == 1, false, closed }
    return r
end)

print("faults_maps_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
