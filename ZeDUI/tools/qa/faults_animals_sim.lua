-- ZeDUI/tools/qa/faults_animals_sim.lua  (Dec 22 2026, Build; QA's bug hunt, the animals, object cards and stations)
-- Each fault shown on the file as it was (git show BASE, or a folder with that copy as the first argument) and gone in
-- the file as it is, with the ordinary case beside it working in both. The real files load, or the real functions are
-- cut from them, on Lua 5.1 stubs of the game. A click is pressed on one frame and let go on a later one.
--   HUTCH   hens on the perches and nest boxes of a hutch are in the zone's count; no Feed reaches in (c01-B1)
--   NAMES   two zones both called Ranch open their own page; Rename and Remove act on the open one (c01-B2)
--   SPLIT   a second player draws with his own view and keeps the first one's run (c02-B5, c01-B4)
--   OVER    a press on another window draws no corner (N10)
--   PAGES   back from an animal of no zone, a refused Save, Rename let go, empty heads, the arrow, yields
--           (c02-B2, B3, B4, B6, B7, B8); the help line on Back says where it goes, and nothing for a bird
--           its hutch's card opened, whose Back is that card again (QA's F3, Dec 24 2026)
--   AGE     a lamb's row, its page and its row in a trailer say Baby once (QA's F4, Dec 24 2026)
--   CARD    a click through a window or a menu, the scroll bar's strip, a short tap, a name read as a number, a pour
--           kept while the arrows step away (c16-B1, B2, B3, B5, c15-B3)
--   FIRE    recipe clippings are kept from the fire (N1)
--   ROWS    the trough's Add pressed three times, the lock in the second player's window, the turn slider's right end
--           (c16-B4, c15-B2, c15-B4)
--   STATION a press on the band, the oven's own window on a 1080 screen, the pad in a long list, a mod's own open
--           function (c19-B1, c19-B3, c20-B2, c50-B7)
-- What it can't show: the look, the game's own lists and windows.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_animals_sim.lua [folder of the old copy]

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_animals_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local BASE = "e4cc515d2"   -- before the fixes
local DIR = "42/media/lua/client/ZeD/"
local out = print
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local _src = {}
local function src(file, old)
    local k = (old and "old:" or "new:") .. file
    if _src[k] then return _src[k] end
    local f
    if not old then f = assert(io.open(ROOT .. DIR .. file, "rb"))
    elseif arg[1] then f = assert(io.open(arg[1] .. "/" .. DIR .. file, "rb"))
    else f = io.popen('git -C "' .. ROOT .. '" show ' .. BASE .. ":" .. DIR .. file .. " 2>NUL", "rb") end
    local s = f and f:read("*a") or ""
    if f then f:close() end
    s = s:gsub("\r\n", "\n"):gsub("^\239\187\191", "")
    _src[k] = s
    return s
end
local function cut(s, a, b)
    local i = assert(s:find(a, 1, true), "start not found: " .. a)
    local _, j = s:find(b or "\nend\n", i, true)
    assert(j, "end not found: " .. tostring(b))
    return s:sub(i, j)
end
local function chunk(s, name, ...) return assert(loadstring(s, "@" .. name))(...) end
local function noop() end
local function jlist(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, isEmpty = function() return #t == 0 end,
        iterator = function()
            local k = 0
            return { hasNext = function() return k < #t end, next = function() k = k + 1; return t[k] end }
        end }
end

-- fault(name, run): run(old) gives true when the thing works, false when it does not. same(name, run): works in both
local haveOld = src("AnimalsTab.lua", true) ~= ""
local function try(run, old)
    local ok, r, why = pcall(run, old)
    if not ok then return nil, r end
    return r, why
end
local function fault(name, run)
    local r, why = try(run, false)
    check(name, r == true, why)
    if haveOld then
        local o, whyO = try(run, true)
        check(name .. ": the old file has the fault", o == false, o == nil and ("could not run: " .. tostring(whyO)) or "it worked")
    end
end
local function same(name, run)
    local r, why = try(run, false)
    check(name, r == true, why)
    if haveOld then
        local o, whyO = try(run, true)
        check(name .. ": as before", o == true, whyO)
    end
end

-- ---------------------------------------------------------------------------
-- THE GAME AND ZeD, FAKED
-- ---------------------------------------------------------------------------
local NOW, MX, MY, DOWN = 100000, -1, -1, false
getTimestampMs = function() return NOW end
getMouseX = function() return MX end
getMouseY = function() return MY end
isMouseButtonDown = function() return DOWN end
require = noop
print = noop
getText = function(k) return k end
getTextOrNull = noop
getTexture = noop
getDebug = function() return false end
instanceof = function(o, c) return type(o) == "table" and o._is == c end
Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; t[k] = e; return e end })
SandboxVars, Perks = {}, {}
ItemTag = setmetatable({}, { __index = function(_, k) return k end })
CharacterStat = { ENDURANCE = 1 }
Keyboard = { KEY_ESCAPE = 1, KEY_BACK = 14 }
ISWorldObjectContextMenu = { disableWorldMenu = false }
JoypadState = { players = {} }
local function class(base)
    local c = setmetatable({}, { __index = base })
    c.__index = c
    function c.derive(self) return class(self) end
    return c
end
local WHITE = { r = 1, g = 1, b = 1, a = 1 }
local function zed(more)
    local T = setmetatable({ px = function(v) return v end, buttonH = 22, stripH = 37, inputH = 24, fillBarH = 8, disabledAlpha = 0.5,
        sp = { scrollbarW = 12, inputPadX = 6 }, fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF4 = 4, fontF5 = 5 },
        { __index = function() return WHITE end })
    ZeD = {
        T = T, TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s or "") * 7 end },
        tr = function(k, n) return n and (k .. " " .. tostring(n)) or k end, trDefaults = noop, logOnce = noop,
        textCase = function(s) return s end, btnCase = function(s) return s end,
        Atoms = setmetatable({ textCase = function(s) return s end, truncateText = function(s) return s end },
            { __index = function() return noop end }),
        Molecules = setmetatable({}, { __index = function() return function() return 0 end end }),
        Help = { set = noop }, Focus = { mark = noop }, Px = { k = function() return 1 end }, Plate = {}, PhysPx = {},
        CraftingCore = { truncText = function(s) return s end, barPress = function() return false end }, Safe = { on = function() return false end },
        StepAside = { ownerOfFn = noop },
    }
    for k, v in pairs(more or {}) do ZeD[k] = v end
    return ZeD
end
local function player(n)
    local p = { n = n, _is = "IsoPlayer" }
    function p:getPlayerNum() return n end
    function p:getX() return 100.5 end
    function p:getY() return 200.5 end
    function p:getZ() return 0 end
    function p:isDead() return false end
    function p:getVehicle() return nil end
    function p:getCurrentSquare() return { getX = function() return 100 end, getY = function() return 200 end, getZ = function() return 0 end } end
    p.setSeeDesignationZone, p.resetSelectedZonesForHighlight, p.addSelectedZoneForHighlight = noop, noop, noop
    return p
end
local P0, P1 = player(0), player(1)
getSpecificPlayer = function(n) return n == 0 and P0 or (n == 1 and P1 or nil) end
getPlayer = function() return P0 end

-- ---------------------------------------------------------------------------
-- HUTCH and NAMES: the poller's count
-- ---------------------------------------------------------------------------
local function beast(f)
    f = f or {}
    local a = { f = f }
    function a:getX() return f.x or 105.5 end
    function a:getY() return f.y or 205.5 end
    function a:getZ() return 0 end
    function a:getDZone() return nil end
    function a:isDead() return f.dead == true end
    function a:getHutch() return f.hutch end
    return a
end
local function pen(name, id, conn, hutches)
    local z = { streamed = true }
    function z:getName() return self.name or name end
    function z:setName(n) self.name = n end
    function z:getId() return id end
    function z:isStillStreamed() return self.streamed end
    function z:getAnimalsConnected() return jlist(conn or {}) end
    function z:getHutchsConnected() return jlist(hutches or {}) end
    function z:getX() return 0 end
    function z:getY() return 0 end
    function z:getZ() return 0 end
    function z:getW() return 1 end
    function z:getH() return 1 end
    return z
end
-- (perches 0 to n - 1; nest boxes 0 to m, as the game counts them)
local function hutch(perch, nest)
    return { getMaxAnimals = function() return 4 end, getMaxNestBox = function() return 2 end,
        getAnimal = function(_, i) return perch[i] end, getAnimalInNestBox = function(_, i) return nest[i] end }
end
local CELL, ZONES = {}, {}
getCell = function() return { getAnimals = function() return jlist(CELL) end,
    getGridSquare = function(_, x, y, z) return { getX = function() return x end, getY = function() return y end, getZ = function() return z end } end } end
local ZONESTUB = { getAllZones = function() return jlist(ZONES) end, new = noop, removeZone = noop,
    getZoneByName = function(n) for _, z in ipairs(ZONES) do if z:getName() == n then return z end end return nil end }
DesignationZoneAnimal = ZONESTUB
local function poller(old)
    -- (the facts of an animal the count asks for: none hungry, none in milk)
    local AD = setmetatable({ isWild = function() return false end, getAnimalType = function() return "hen" end },
        { __index = function(_, k) return function() if k:find("^get") then return 0 end return false end end })
    zed({ AnimalsData = AD })
    chunk(src("AnimalsAlertPoller.lua", old), "AnimalsAlertPoller.lua")
    return ZeD.AnimalsAlertPoller
end
local yard = beast()
fault("HUTCH the hens on the perches and in the nest boxes count", function(old)
    CELL = { yard }
    ZONES = { pen("Coop", 1, { yard }, { hutch({ [0] = beast(), [2] = beast() }, { [2] = beast() }) }) }
    local AP = poller(old); AP.refreshCache()
    local n, t = AP.getSummaryOf(ZONES[1]).count, AP.getTotals().totalAnimals
    return n == 4 and t == 4, n .. " in the zone, " .. t .. " in all"
end)
same("HUTCH a dead one lying in it does not", function(old)
    CELL = { yard }
    ZONES = { pen("Coop", 1, { yard }, { hutch({ [0] = beast({ dead = true }) }, {}) }) }
    local AP = poller(old); AP.refreshCache()
    return AP.getSummaryOf(ZONES[1]).count == 1
end)
same("HUTCH a pen with none counts its yard", function(old)
    CELL = { yard }; ZONES = { pen("Coop", 1, { yard }) }
    local AP = poller(old); AP.refreshCache()
    return AP.getSummaryOf(ZONES[1]).count == 1 and AP.getZoneSummary("Coop").zone == ZONES[1]
end)
local function orphan(old, hutchOf, there)
    zed()
    chunk(src("AnimalsData.lua", old), "AnimalsData.lua")
    local mum = { getHutch = function() return hutchOf end, isExistInTheWorld = function() return there end, isDead = function() return false end }
    local chick = { isBaby = function() return true end, needMom = function() return true end, getMother = function() return mum end }
    return ZeD.AnimalsData.needsMother(chick)
end
fault("HUTCH a chick whose mother is in the hutch has not lost her", function(old) return orphan(old, {}, false) == false end)
same("HUTCH a chick whose mother is gone has", function(old) return orphan(old, nil, false) == true and orphan(old, nil, true) == false end)
local function ranches()
    CELL = {}
    ZONES = { pen("Ranch", 11, { beast() }), pen("Ranch", 22, { beast(), beast() }), pen("Barn", 33, {}) }
end
local function keyOf(AP, z) local s = AP.getSummaryOf(z); return s.key or s.name end
fault("NAMES each Ranch has its own page", function(old)
    ranches()
    local AP = poller(old); AP.refreshCache()
    for _, z in ipairs(ZONES) do if AP.getZoneSummary(keyOf(AP, z)).zone ~= z then return false end end
    return #AP.getAnimalsInZone(keyOf(AP, ZONES[2])) == 2
end)
same("NAMES a zone alone with its name keeps it", function(old)
    ranches()
    local AP = poller(old); AP.refreshCache()
    return AP.getZoneSummary("Barn").zone == ZONES[3] and AP.getZoneSummary("Ranch").zone == ZONES[1]
end)
do
    ranches()
    local AP = poller(false); AP.refreshCache()
    local k = keyOf(AP, ZONES[2])
    ZONES[1].streamed = false; AP.refreshCache()
    check("NAMES the second's page stays its own with the first out of reach", keyOf(AP, ZONES[2]) == k and AP.getZoneSummary(k).zone == ZONES[2])
end

-- ---------------------------------------------------------------------------
-- the Animals tab, the whole file
-- ---------------------------------------------------------------------------
local LIT
local function tab(old, AD, more)
    NOW, MX, MY, DOWN = NOW + 5000, -1, -1, false
    LIT = {}
    DesignationZoneAnimal = ZONESTUB
    screenToIsoX = function(pn, x) return x + pn * 1000 end
    screenToIsoY = function(pn, _, y) return y + pn * 1000 end
    addAreaHighlightForPlayer = function(pn) LIT[#LIT + 1] = pn end
    ZeD_WorldWindow, ZeD_CharacterWindow = nil, nil
    zed({ AnimalsData = AD or {}, AnimalsStressInference = { inferSources = function() return { "Noise" } end } })
    for k, v in pairs(more or {}) do ZeD[k] = v end
    chunk(src("AnimalsTab.lua", old) .. "\nZeD._t = { mouse = updateZoneCreateMouse, back = navigateBack, cancel = cancelRename,"
        .. " commit = commitRename, factors = YIELD_FACTORS, breeding = drawBreedingSection, production = drawProductionSection,"
        .. " vitals = drawVitalsSection, band = drawZoneBand, bar = drawBackBar,"
        .. " row = animalRowModel, head = drawAnimalHeader }", "AnimalsTab.lua")
    return ZeD.AnimalsTab, ZeD._t
end
local function box(text)
    local e = { text = text, visible = true, keys = true }
    function e:getText() return self.text end
    function e:setText(t) self.text = t end
    function e:setVisible(v) self.visible = v end
    function e:unfocus() self.keys = false end
    return e
end
local function zonePage(old, z, name)
    ranches()
    local AP = poller(old); AP.refreshCache()
    local AT, L = tab(old, {}, { AnimalsAlertPoller = AP })
    local win = { playerNum = 0, _animalsRenaming = true, _animalsRenameEntry = box(name) }
    local st = AT.getState(win)
    st.view, st.zoneName = "zone", keyOf(AP, ZONES[z])
    return AT, L, win, st
end
-- (Check zone, WorldRoutes.lua, hands navigate the plain name)
same("NAMES a plain name opens the loaded Ranch, the first one out of reach", function(old)
    ranches()
    ZONES[1].streamed = false
    local AP = poller(old); AP.refreshCache()
    local AT = tab(old, {}, { AnimalsAlertPoller = AP })
    local win = { playerNum = 0 }
    AT.navigate(win, "zone", "Ranch", nil)
    local s = AP.getZoneSummary(AT.getState(win).zoneName)
    return s ~= nil and s.zone == ZONES[2], AT.getState(win).zoneName
end)
same("NAMES a name no zone has opens a page of that name", function(old)
    ranches()
    local AP = poller(old); AP.refreshCache()
    local AT = tab(old, {}, { AnimalsAlertPoller = AP })
    local win = { playerNum = 0 }
    AT.navigate(win, "zone", "Pasture", nil)
    return AT.getState(win).zoneName == "Pasture"
end)
fault("NAMES Rename on the second Ranch names the second", function(old)
    local _, L, win = zonePage(old, 2, "Goats")
    L.commit(win)
    return ZONES[2]:getName() == "Goats" and ZONES[1]:getName() == "Ranch", ZONES[1]:getName() .. ", " .. ZONES[2]:getName()
end)
same("NAMES Rename on a zone alone with its name", function(old)
    local _, L, win, st = zonePage(old, 3, " Shed ")
    L.commit(win)
    return ZONES[3]:getName() == "Shed" and st.zoneName == "Shed" and win._animalsRenaming == false
end)
same("NAMES a name another zone holds is refused", function(old)
    local _, L, win = zonePage(old, 3, "Ranch")
    L.commit(win)
    return ZONES[3]:getName() == "Barn" and win._animalsRenaming == true
end)
fault("PAGES a refused Save keeps the pad on Save", function(old)
    local AT, _, win = zonePage(old, 3, "Ranch")
    AT.zoneAct(win, "save", true)
    return win._animalsNavFocusTarget == nil, win._animalsNavFocusTarget
end)
same("PAGES a Save that takes lands on Rename", function(old)
    local AT, _, win = zonePage(old, 3, "Shed")
    AT.zoneAct(win, "save", true)
    return win._animalsNavFocusTarget ~= nil and win._animalsRenaming == false
end)
fault("PAGES Cancel lets the keyboard go", function(old)
    local _, L, win = zonePage(old, 3, "Barn")
    L.cancel(win)
    return win._animalsRenameEntry.visible == false and win._animalsRenameEntry.keys == false
end)
fault("PAGES Back lets the keyboard go", function(old)
    local _, L, win, st = zonePage(old, 3, "Barn")
    L.back(win)
    return st.view == "overview" and win._animalsRenameEntry.keys == false
end)
local function back(old, zoneName)
    local AT, L = tab(old)
    local win = { playerNum = 0 }
    local st = AT.getState(win)
    st.view, st.submode, st.zoneName, st.animalRef = "animal", "ranch", zoneName, {}
    L.back(win)
    return st.view
end
fault("PAGES Back from an animal of no zone goes to the overview", function(old) local v = back(old, nil); return v == "overview", v end)
same("PAGES Back from an animal in a zone goes to its zone", function(old) return back(old, "Barn") == "zone" end)
-- what the help line says with the pointer on Back
local CARDS = {}   -- the cards Back asked for
local function onBack(L, win)
    local said
    ZeD.T.hair, ZeD.Atoms.mouseIn = 1, function() return true end
    ZeD.Help.set = function(_, s) said = s end
    L.bar(setmetatable({}, { __index = function() return noop end }), win, 0, 0, 300)
    return said
end
local function backSays(old, view, submode, zoneName)
    local AT, L = tab(old)
    local win = { playerNum = 0 }
    local st = AT.getState(win)
    st.view, st.submode, st.zoneName, st.animalRef = view, submode, zoneName, {}
    return onBack(L, win)
end
fault("PAGES Back on an animal of no zone says the overview", function(old)
    local s = backSays(old, "animal", "ranch", nil)
    return s == "UI_ZeD_Animals_HelpBackOverview", s
end)
same("PAGES Back says its zone, the butcher list and the overview", function(old)
    return backSays(old, "animal", "ranch", "Barn") == "UI_ZeD_Animals_HelpBackZone Barn"
        and backSays(old, "animal", "butcher", nil) == "UI_ZeD_Animals_HelpBackButcher"
        and backSays(old, "animal", "butcher", "Barn") == "UI_ZeD_Animals_HelpBackButcher"
        and backSays(old, "zone", "ranch", "Barn") == "UI_ZeD_Animals_HelpBackOverview"
end)
-- a bird opened as its hutch's card opens it (ObjectCardHutch.showBird: the way back first, then the page), the card
-- standing (up) or gone when Back asks for it
local function bird(old, zoneName, up)
    local AT, L = tab(old, { getZoneName = function(a) return a.pen end },
        { ObjectCards = { backTo = function(_, entry) CARDS[#CARDS + 1] = entry; return up end } })
    CARDS = {}
    local win, hen, card = { playerNum = 0 }, { pen = zoneName }, {}
    AT.setReturnCard(win, card, hen)
    AT.showAnimal(win, hen)
    return AT, L, win, hen, card
end
for _, zone in ipairs({ "Coop", "" }) do
    local at = zone == "" and "of no zone" or "in a zone"
    local zn = zone ~= "" and zone or nil
    local usual = zn and "UI_ZeD_Animals_HelpBackZone Coop" or "UI_ZeD_Animals_HelpBackOverview"
    fault("PAGES Back on a bird its hutch's card opened, " .. at .. ", names no other page", function(old)
        local _, L, win, _, card = bird(old, zn, true)
        local s = onBack(L, win)
        ZeD.AnimalsTab.goBack(win)
        return s == nil and CARDS[1] == card, s
    end)
    -- (at BASE Back named the zone alone, so an animal of none read "Back to")
    local as = zn and same or fault
    as("PAGES ... the same bird from a list, " .. at .. ", the card up again since: Back says its usual place", function(old)
        local AT, L, win, hen = bird(old, zn, true)
        AT.goBack(win)
        AT.showAnimal(win, hen)
        local s = onBack(L, win)
        AT.goBack(win)
        return s == usual and #CARDS == 1 and AT.getState(win).view == (zn and "zone" or "overview"), s
    end)
    as("PAGES ... another animal opened after it, " .. at .. ": the usual place", function(old)
        local AT, L, win = bird(old, zn, true)
        AT.showAnimal(win, { pen = zn })
        local s = onBack(L, win)
        AT.goBack(win)
        return s == usual and #CARDS == 0, s
    end)
end
same("PAGES ... and the zone's own page, from that bird: the overview", function(old)
    local AT, L, win = bird(old, "Coop", true)
    AT.navigate(win, "zone", "Coop", nil)
    return onBack(L, win) == "UI_ZeD_Animals_HelpBackOverview"
end)

-- AGE: the real AnimalsData.lua under the row and the page's head; the game's own words for an age (IsoAnimal.getAgeText,
-- 42.23: a baby is Juvenile below Husbandry 4, from there Baby in the first half of its growing up)
local function lamb(months, baby)
    local a = {}
    function a:isBaby() return baby end
    function a:isFemale() return true end
    function a:getAnimalType() return baby and "lamb" or "ewe" end
    function a:getAgeText(_, lvl)
        if not baby then return months .. " months" end
        return getText((lvl >= 4 and months < 2) and "IGUI_Animal_Baby" or "IGUI_Animal_Juvenile")
    end
    return a
end
local function says(old, a, husbandry)
    Perks.Husbandry = "Husbandry"
    local p = { getPerkLevel = function() return husbandry end, getPlayerNum = function() return 0 end }
    zed()
    chunk(src("AnimalsData.lua", old), "AnimalsData.lua")
    local AD = ZeD.AnimalsData
    AD.resolvePortrait, AD.getDisplayName, AD.getBreedLabel = noop, function() return "Woolly" end, noop
    AD.getConditionTags, AD.canSee, AD.getWeight = function() return {} end, function() return false end, function() return 0 end
    local _, L = tab(old, AD)
    local words = {}
    L.head(setmetatable({ drawText = function(_, s) words[#words + 1] = s end }, { __index = function() return noop end }), 0, 0, 300, a, p)
    return L.row({}, a, p).info, table.concat(words, "; "), AD.getAgeText(a, p)
end
local BABY = "IGUI_AnimalType_lamb, IGUI_Animal_Baby"
fault("AGE a young lamb's row says Baby once", function(old) local r = says(old, lamb(1, true), 4); return r == BABY, r end)
fault("AGE ... and its page", function(old) local _, h = says(old, lamb(1, true), 4); return h == "Woolly; " .. BABY, h end)
same("AGE below Husbandry 4 it is Baby and Juvenile, as the game says", function(old)
    local r, h = says(old, lamb(1, true), 3)
    return r == BABY .. " | IGUI_Animal_Juvenile" and h == "Woolly; " .. BABY .. "; IGUI_Animal_Juvenile", r
end)
same("AGE a half grown one the same", function(old) local r = says(old, lamb(3, true), 8); return r == BABY .. " | IGUI_Animal_Juvenile", r end)
same("AGE a grown one keeps its age", function(old)
    local r, h = says(old, lamb(14, false), 8)
    return r == "IGUI_AnimalType_ewe, IGUI_Animal_Female | 14 months" and h:find("14 months", 1, true) ~= nil, r
end)
check("AGE the trailer's rows ask the same place", src("MechTrailer.lua"):find('local age = ad.getAgeText(m.a,', 1, true) ~= nil)

-- drawing a zone by the mouse: one frame's look, then the button down
local function draws(old, pn, over)
    local AT, L = tab(old)
    UIManager = { getUI = function() return jlist(over and { {
        getTable = function() return over end, isVisible = function() return true end, isPointOver = function() return true end } } or {}) end }
    local win = { playerNum = pn }
    AT.startZoneCreate(win)
    MX, MY, DOWN = 300, 400, false
    L.mouse(win)
    DOWN = true
    L.mouse(win)
    local zc = win._zoneCreate
    return zc.phase == "drawing", zc
end
same("SPLIT the first player's press starts his corner", function(old)
    local d, zc = draws(old, 0)
    return d and zc.startX == 300 and zc.startY == 400
end)
fault("SPLIT the second player's zone is not started by the first one's press", function(old) return (draws(old, 1)) == false end)
fault("SPLIT the second player's cursor is lit in his own view", function(old)
    local AT, L = tab(old)
    local win = { playerNum = 1 }
    AT.startZoneCreate(win)
    win._zoneCreate.cursorX, win._zoneCreate.cursorY = 5, 5
    L.mouse(win)
    return #LIT == 1 and LIT[1] == 1, LIT[1]
end)
fault("OVER a press on another window draws no corner", function(old) return (draws(old, 0, { titleBarHeight = noop })) == false end)
same("OVER a see-through layer over the world does not stop it", function(old) return (draws(old, 0, {})) == true end)

-- the sections
local function pencil()
    local p = { words = {} }
    p.drawText = function(_, s) p.words[#p.words + 1] = tostring(s) end
    return setmetatable(p, { __index = function() return noop end })
end
local function data(sees, f)
    return setmetatable({ canSee = function(_, k) return sees[k] == true end }, { __index = function(_, k)
        return function() local v = f[k]; if v == nil then return false end; return v end end })
end
-- the section's height, and how much of it was drawn (its head and its words)
local function section(old, which, sees, f)
    f.getMaxMilk, f.getMaxWool, f.getEggsPerDay = 0, 0, 0
    local _, L = tab(old, data(sees, f))
    local heads = 0
    local function head() heads = heads + 1; return 20 end
    ZeD.Molecules.drawSectionHeader, ZeD.Molecules.drawCategoryRow = head, head
    local p = pencil()
    local h = L[which](p, 0, 0, 300, {}, P0)
    return h, heads + #p.words
end
fault("PAGES no Breeding head with nothing under it", function(old)
    local h, drawn = section(old, "breeding", { pregnancy_yn = true }, {})
    return h == 0 and drawn == 0, drawn
end)
same("PAGES a pregnant one has her Breeding section", function(old) return (section(old, "breeding", { pregnancy_yn = true }, { isPregnant = true })) > 20 end)
fault("PAGES no Production head for one laying with no eggs a day", function(old)
    local _, drawn = section(old, "production", { production_state = true }, { isLaying = true })
    return drawn == 0, drawn
end)
fault("PAGES every yield is keyed by an animal the game has", function(old)
    local _, L = tab(old)
    -- (AnimalDefinitions.animals, 42.23)
    local GAME = {}
    for n in string.gmatch("bull cow cowcalf ram ewe lamb sow boar piglet hen cockerel chick turkeyhen gobblers turkeypoult rabdoe rabbuck rabkitten "
        .. "buck doe fawn raccoonsow raccoonboar raccoonkit rat ratfemale ratbaby mouse mousefemale mousepups", "%a+") do GAME[n] = true end
    for k in pairs(L.factors) do if not GAME[k] then return false, k end end
    return L.factors.cockerel ~= nil and L.factors.gobblers ~= nil and L.factors.rabdoe ~= nil
end)
fault("PAGES the stress sources' arrow is drawn, not written", function(old)
    local _, L = tab(old, data({}, { getStress = 50, getHunger = 0, getThirst = 0, getHealth = 100, getStressText = "", getHungerText = "",
        getThirstText = "", getHealthText = "" }))
    local arrows = 0
    ZeD.Atoms.drawTriangleRight = function() arrows = arrows + 1 end
    local p = pencil()
    L.vitals(p, 0, 0, 300, {}, P0)
    local all = table.concat(p.words, "/")
    if not all:find("Noise", 1, true) then error("no sources line: " .. all) end
    return arrows == 1 and not all:find("\226\134\146", 1, true), all
end)

-- ---------------------------------------------------------------------------
-- AnimalsQuick: feeding into a hutch, another player's run
-- ---------------------------------------------------------------------------
local HALTS
local function quick(old)
    zed()
    HALTS = {}
    local s = src("AnimalsQuick.lua", old)
    return chunk("local HALTS = ...\nlocal AQ, HAS = {}, { milk = true }\n"
        .. "local function ocall(o, m) return o[m] and o[m](o) end\nlocal function wants() return true end\nlocal function onTick() end\n"
        .. "local function halt(r, why) HALTS[#HALTS + 1] = why; AQ.run = nil end\nlocal function foodItems() return {} end\nlocal function firstTaken() return true end\n"
        .. "function AQ.wantsFood() return true end\nfunction AQ.findFood() return {} end\nfunction AQ.can() return true end\nfunction AQ.tick() end\n"
        .. cut(s, "function AQ.canFeed(") .. cut(s, "function AQ.start(") .. "\nreturn AQ", "AnimalsQuick", HALTS)
end
fault("HUTCH Feed says a hen shut in is out of reach", function(old) return (quick(old).canFeed(P0, beast({ hutch = {} }), "corn")) == false end)
same("HUTCH a hen in the yard can be fed", function(old) return (quick(old).canFeed(P0, beast(), "corn")) == true end)
fault("SPLIT the second player's press leaves the first one's run", function(old)
    local AQ = quick(old)
    AQ.start(P0, "milk", { beast() })
    local first = AQ.run
    return (AQ.start(P1, "milk", { beast() })) == false and AQ.run == first and #HALTS == 0
end)
same("SPLIT his own second press takes the first one's place", function(old)
    local AQ = quick(old)
    AQ.start(P0, "milk", { beast() })
    local first = AQ.run
    return AQ.start(P0, "milk", { beast() }) == true and AQ.run ~= first and #HALTS == 1
end)

-- the band of one player's zone page, a moment after the first player's run ended
local function runWords(old, pn)
    zed()
    local AQ = { run = { player = P0, verb = "milk", done = 3, list = { 1, 2, 3 } } }
    chunk("local AQ, onTick, now = ...\n" .. cut(src("AnimalsQuick.lua", old), "local function finish(") .. "\nreturn finish", "finish",
        AQ, noop, function() return NOW + 5000 end)("Milked 3 of 3", "done")
    AQ.prune, AQ.newSelection, AQ.countWhere = function() return {} end, function() return { set = {} } end, function() return 0 end
    ranches()
    local AP = poller(old); AP.refreshCache(0); AP.refreshCache(1)
    local _, L = tab(old, {}, { AnimalsAlertPoller = AP, AnimalsQuick = AQ, Disclose = { split = function(v) return v, {} end } })
    local words
    ZeD.Molecules.buttonW = function() return 60 end
    ZeD.Molecules.drawBand = function(_, _, _, _, o) words = o.status and o.status.text or "none"; return 20, { lead = {}, buttons = {} } end
    L.band({}, { playerNum = pn }, 0, 0, 600, { view = "zone", zoneName = "Barn" })
    return words
end
same("SPLIT the first player's band says how his run went", function(old) local w = runWords(old, 0); return w == "Milked 3 of 3", w end)
fault("SPLIT the second player's band does not", function(old) local w = runWords(old, 1); return w == "none", w end)

-- ---------------------------------------------------------------------------
-- CARD: the object card's own file
-- ---------------------------------------------------------------------------
ISPanel = class()
function ISPanel:new(x, y, w, h) return { x = x, y = y, width = w, height = h } end
function ISPanel:getWidth() return self.width end
function ISPanel:getHeight() return self.height end
function ISPanel:getAbsoluteX() return self.x end
function ISPanel:getAbsoluteY() return self.y end
function ISPanel:getIsVisible() return true end
ISBaseTimedAction = class()
local QUEUE = { queue = {} }
ISTimedActionQueue = { getTimedActionQueue = function() return QUEUE end, add = function(a) QUEUE.queue[#QUEUE.queue + 1] = a end,
    clear = function() QUEUE.queue = {} end }
local function scrollBar(x, y, w, h)
    local s = { x = x, y = y, width = w, height = h, visible = true, scrollPos = 0, pressed = 0 }
    function s:hitY(mx, my) if self.visible and mx >= self.x and mx < self.x + self.width and my >= self.y and my < self.y + self.height then return my - self.y end end
    function s:handleMouseDown() self.pressed = self.pressed + 1 end
    s.handleMouseUp, s.handleMouseMove, s.setBarSize, s.draw = noop, noop, noop, noop
    function s:setScrollPos(p) self.scrollPos = p end
    return s
end
local TAPS   -- the presses the game told of (one may be over before a frame is drawn)
local WIN = { on = true }
function WIN:pointerOn() return self.on end
local function cards(old)
    zed({ Input = { Detector = { leftDown = function(o, k)
        local new = o[k] ~= TAPS; o[k] = TAPS
        return DOWN or new
    end } } })
    TAPS, WIN.on, DOWN, MX, MY = 0, true, false, -1, -1
    ZeD_WorldWindow = { getWindow = function() return WIN end }
    ZeD_ScrollbarState = { new = function() return scrollBar(0, 0, 0, 0) end }
    chunk(src("ObjectCards.lua", old), "ObjectCards.lua")
    local c = ZeD_ObjectCard:new(0, 0, 400, 600, 0)
    c.playerNum, c.entry = 0, {}
    c.scroll = scrollBar(388, 100, 12, 300)
    c._zones = { { fid = "a", x = 10, y = 10, w = 60, h = 20 }, { fid = "foot", x = 360, y = 560, w = 40, h = 20 } }
    c.zoneAt = function(_, x, y) for _, z in ipairs(c._zones) do if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z end end end
    c.ran = 0
    for _, z in ipairs(c._zones) do z.run = function() c.ran = c.ran + 1 end end
    c._tapSeen = TAPS
    c:_pointer()
    return c, ZeD.ObjectCards
end
-- a click: down on one frame, held for one, up on the next
local function click(c, x, y)
    MX, MY = x, y; c:_pointer()
    DOWN, TAPS = true, TAPS + 1; c:_pointer(); c:_pointer()
    DOWN = false; c:_pointer(); c:_pointer()
end
same("CARD a click on a button runs it once", function(old) local c = cards(old); click(c, 20, 15); return c.ran == 1, c.ran end)
fault("CARD a click on a window over the card is not the card's", function(old)
    local c = cards(old); WIN.on = false; click(c, 20, 15); return c.ran == 0, c.ran
end)
fault("CARD the foot's last button beside the bar's strip", function(old) local c = cards(old); click(c, 392, 570); return c.ran == 1 and c.scroll.pressed == 0, c.ran end)
same("CARD a press on the bar scrolls", function(old) local c = cards(old); click(c, 392, 200); return c.scroll.pressed == 1 and c.ran == 0 end)
fault("CARD a tap shorter than one drawn frame counts", function(old)
    local c = cards(old)
    MX, MY = 20, 15; c:_pointer()
    TAPS = TAPS + 1                    -- (down and up between two frames)
    c:_pointer(); c:_pointer()
    return c.ran == 1, c.ran
end)
do
    local c = cards(false)
    MX, MY, WIN.on = 20, 15, false; c:_pointer()
    TAPS = TAPS + 1; WIN.on = true    -- (the tap closed the menu that lay here)
    c:_pointer(); c:_pointer(); c:_pointer()
    check("CARD a tap that closed a menu over it is not the card's", c.ran == 0, c.ran)
end
local function counts(old, right)
    local c, OC = cards(old)
    local count
    ZeD.Molecules.drawSectionHeader = function(_, _, _, _, _, n) count = n; return 20 end
    -- (the game's own tonumber: "Conan" is not-a-number, a word ending in "inf" endless)
    local real = tonumber
    tonumber = function(v)
        if type(v) == "string" and v:lower():find("inf$") then return math.huge end
        return real(v)
    end
    local ok, e = pcall(OC.ui.section, c, 0, 0, 100, "Bait", right)
    tonumber = real
    if not ok then error(e) end
    return count
end
fault("CARD an item's name is not a count", function(old) return counts(old, "Skinf") == nil end)
same("CARD a count is one", function(old) return counts(old, "12") == 12 and counts(old, 3) == 3 end)

-- the arrows: the pump's pour (t.queued) on one of two, stepped off and back after a second's look
local function steps(old, keep)
    local _, OC = cards(old)
    local objs = { { id = 1 }, { id = 2 } }
    local def = { id = "pump", keepShown = keep, valid = function() return true end, refresh = function(t) t.d = {} end }
    def.nearby = function() return { { key = "k1", obj = objs[1] }, { key = "k2", obj = objs[2] } } end
    local e = { def = def, t = { key = "k1", obj = objs[1], d = {}, queued = "pour" } }
    local function secs(n) for _ = 1, n * 10 do NOW = NOW + 100; OC.tick(e, P0) end end
    secs(2); OC.browse(e, 1)
    local other = e.t.key
    secs(2); OC.browse(e, -1); secs(2)
    if not (e.t.key == "k1" and other == "k2") then error("the arrows did not step there and back") end
    return e.t.queued
end
fault("CARD the pour is still there when the arrows come back", function(old) return steps(old, true) == "pour" end)
same("CARD a kind that keeps none steps there and back", function(old) steps(old, nil); return true end)
check("CARD the pump and the hook ask for it", src("ObjectCardPower.lua"):find("def.keepShown = true", 1, true) ~= nil
    and src("ObjectCardHook.lua"):find("def.keepShown = true", 1, true) ~= nil)

-- ---------------------------------------------------------------------------
-- FIRE
-- ---------------------------------------------------------------------------
local function thing(f)
    local it = { _is = "InventoryItem" }
    it.getName, it.getDisplayName = function() return f.name end, function() return f.name end
    it.getType, it.getFullType = function() return f.type end, function() return "Base." .. f.type end
    local function no() return false end
    it.isFavorite, it.IsMap, it.isCustomName, it.getSkillTrained, it.hasTag, it.getTex = no, no, no, noop, no, noop
    it.getDisplayCategory = function() return f.cat end
    it.IsLiterature = function() return true end
    it.getLearnedRecipes = function() return f.recipes and jlist(f.recipes) or nil end   -- (42.23's name)
    return it
end
local function kept(old, it)
    zed()
    local s = src("ObjectCardFire.lua", old)
    local function call(o, m, ...) if o and o[m] then return o[m](o, ...) end end
    return chunk("local call = ...\n" .. "local keptTinder\n" .. cut(s, "keptTinder = function(item)") .. "\nreturn keptTinder", "fire", call)(it) == true
end
fault("FIRE a recipe clipping is kept from the fire", function(old)
    return kept(old, thing({ name = "Recipe Clipping", type = "RecipeClipping", cat = "RecipeResource", recipes = { "Make Stew" } }))
end)
same("FIRE a plain sheet of paper is not", function(old) return not kept(old, thing({ name = "Paper", type = "SheetPaper2", cat = "Literature" })) end)

-- ---------------------------------------------------------------------------
-- ROWS: the trough, the lock, the placement card
-- ---------------------------------------------------------------------------
-- presses: the kinds pressed, in order; put: the first carrot is in the trough already, the rows a moment old
local function trough(old, presses, put)
    zed()
    QUEUE.queue = {}
    -- (the game's: without the third argument the queue is emptied first)
    luautils = { walkAdj = function(_, _, keep) if not keep then ISTimedActionQueue.clear() end; return true end }
    ISInventoryTransferAction = { new = function(_, _, it, from, to)
        return { Type = "ISInventoryTransferAction", item = it, srcContainer = from, destContainer = to, queueList = { { items = { it } } } }
    end }
    local s = src("ObjectCardTrough.lua", old)
    local one = chunk((s:find("local function underway(", 1, true) and cut(s, "local function underway(") or "")
        .. cut(s, "local function moveItems(") .. cut(s, "local function moveOne(", "\n\n") .. "\nreturn moveOne", "trough")
    local bag, cont = {}, {}
    local kinds = { carrot = {}, cabbage = {} }
    for _, items in pairs(kinds) do for i = 1, 5 do items[i] = { getContainer = function(it) return it.at end, at = bag } end end
    if put then kinds.carrot[1].at = cont end
    local p = { getInventory = function() return bag end }
    local t = { obj = { getSquare = noop, getContainer = function() return cont end } }
    for _, k in ipairs(presses) do one(p, t, kinds[k], true) end
    local seen, n = {}, 0
    for _, a in ipairs(QUEUE.queue) do if a.srcContainer ~= a.destContainer and not seen[a.item] then seen[a.item] = true; n = n + 1 end end
    return n, #QUEUE.queue
end
local function times(n) local t = {}; for i = 1, n do t[i] = "carrot" end; return t end
fault("ROWS three quick presses on Add put in three", function(old) local n, q = trough(old, times(3)); return n == 3 and q == 3, n end)
fault("ROWS Add on one kind, then on another, puts in both", function(old) local n = trough(old, { "carrot", "cabbage" }); return n == 2, n end)
fault("ROWS a press before the rows know the first is in takes the next", function(old) local n = trough(old, times(1), true); return n == 1, n end)
same("ROWS one press puts in one", function(old) return (trough(old, times(1))) == 1 end)
do
    local n, q = trough(false, times(9))
    check("ROWS more presses than carrots queue each once", n == 5 and q == 5, n .. "/" .. q)
end

fault("ROWS the lock the second player opened shows in his window", function(old)
    local s = src("ObjectCardLock.lua", old)
    local got
    ZeD_WorldWindow = { selectContainer = function(_, _, pn) got = pn or 0 end }
    local a = assert(s:find("        if c and ZeD_WorldWindow and ZeD_WorldWindow.selectContainer then", 1, true))
    local line = s:sub(a, (s:find("\n    end\n", a, true)))
    chunk("local c, player = ...\n" .. line, "lock", {}, P1)
    return got == 1, got
end)
local function slide(old, section, at)
    local s = src("ObjectCardPlacement.lua", old)
    local a = assert(s:find("        drag = function(c, mx, my)", 1, true))
    local body = s:sub(a, (select(2, s:find("\n        end,\n", a, true))))
    local got
    local d = chunk("local isMove, setAxis = ...\nlocal sx0, sw, lo, hi = 0, 200, -1, 1\nlocal t, section, ax\nlocal o = {\n" .. body .. "}\nreturn o.drag",
        "slider", section == "move", function(_, _, _, v) got = section == "move" and v or v - math.floor(v / 360) * 360 end)
    d(nil, at, 0)
    return got
end
fault("ROWS the turn slider's right end stays at the right", function(old) local v = slide(old, "turn", 200); return v > 350, v end)
same("ROWS its middle is half a turn, the move slider's end its own", function(old) return slide(old, "turn", 100) == 180 and slide(old, "move", 200) == 1 end)

-- ---------------------------------------------------------------------------
-- STATION
-- ---------------------------------------------------------------------------
local function stations(old)
    zed()
    chunk(src("Stations.lua", old), "Stations.lua")
    return ZeD.Stations
end
-- the three views' own onClick, on zones a draw would have left: one row in the list, one scrolled up under the band
local function pressed(old, file, tag, y)
    local ST = stations(old)
    local did
    local fn = cut(src(file, old), "function " .. tag .. ".onClick("):gsub("^function " .. tag, "function X")
    local X = chunk("local ST, activate = ...\nlocal X, act = {}, activate\nlocal function devicesSimple() return true end\n"
        .. "local function hit(z, x, y) return x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h end\n"
        .. fn .. "\nreturn X", file, ST, function(_, _, z) did = z.fid end)
    local kind = tag == "SA" and "plate" or "gTake"
    local st = { _viewY = 65, _viewH = 300, zones = { { type = "stationDropdown", x = 0, y = 5, w = 100, h = 24 },
        { type = kind, fid = "under", x = 200, y = 40, w = 50, h = 20 }, { type = kind, fid = "seen", x = 200, y = 100, w = 50, h = 20 } } }
    X.onClick({ _playerObj = P0 }, st, {}, 210, y)
    return did
end
for _, v in ipairs({ { "StationGeneral.lua", "SG" }, { "StationMachine.lua", "SM" }, { "StationAppliance.lua", "SA" } }) do
    fault("STATION " .. v[2] .. " a press on the band presses nothing under it", function(old) local d = pressed(old, v[1], v[2], 50); return d == nil, d end)
    same("STATION " .. v[2] .. " a row in sight takes its press", function(old) return pressed(old, v[1], v[2], 110) == "seen" end)
    check("STATION " .. v[2] .. " its draw keeps the list's place", src(v[1]):find("state._viewY, state._viewH = ", 1, true) ~= nil)
end

-- the wheel over a knob, scrolled up under the band or in sight
local function wheeled(old, y)
    local ST = stations(old)
    local did
    local fn = cut(src("StationAppliance.lua", old), "function SA.onMouseWheel(")
    local SA = chunk("local ST, act = ...\nlocal SA = {}\nlocal function hit(z, x, y) return x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h end\n"
        .. fn .. "\nreturn SA", "wheel", ST, function(_, _, z) did = z.fid end)
    SA.onMouseWheel({ _playerObj = P0 }, { _viewY = 65, _viewH = 300, zones = { { type = "plate", kind = "turn", fid = "under", x = 200, y = 40, w = 50, h = 20 },
        { type = "plate", kind = "turn", fid = "seen", x = 200, y = 100, w = 50, h = 20 } } }, {}, 1, 210, y)
    return did
end
fault("STATION the wheel on the band turns no knob under it", function(old) local d = wheeled(old, 50); return d == nil, d end)
same("STATION the wheel on a knob in sight turns it", function(old) return wheeled(old, 110) == "seen" end)

-- the pad in a list of the hand, a head and n stations: Down over and over
local function padDown(old, n)
    local ST = stations(old)
    local rows = { { kind = "hand" }, { kind = "hdr" } }
    for i = 1, n do rows[#rows + 1] = { kind = "station", st = { key = "s" .. i } } end
    local state = { stDropdownOpen = true, stDropdownScroll = 0, _stRows = rows }
    local function stops()
        state._stLayout = ST.dropdownLayout({ x = 0, y = 0, w = 100 }, rows, state.stDropdownScroll)
        return ST.dropdownFocusables(state, P0, "craft")
    end
    local at, reached = 1, {}
    for _ = 1, 20 do
        local list = stops()
        local el = list[at]
        reached[el.id] = true
        if el.onDpadDir and el.onDpadDir({}, el, "down") then
            for i, e in ipairs(stops()) do if e.id == el.id then at = i end end
        elseif list[at + 1] then at = at + 1 end
    end
    return reached["craft:st:s" .. n] == true, state
end
fault("STATION the pad reaches the ninth station", function(old) return (padDown(old, 9)) end)
same("STATION the pad walks a short list", function(old) local r, st = padDown(old, 3); return r and st.stDropdownScroll == 0 end)

-- the oven's own window on a 1080 screen, with so many things in it
local BARS   -- the frames that drew a bar
local function popout(old, items)
    local ST = stations(old)
    BARS = 0
    ZeD.SpatialNav = { cost = noop }   -- (nothing lies that way)
    ZeD_Window = class()
    function ZeD_Window.new(self, x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h }, self) end
    ZeD_Window.prerender, ZeD_Window.render, ZeD_Window.update, ZeD_Window.createChildren = noop, noop, noop, noop
    function ZeD_Window:titleBarHeight() return 22 end
    function ZeD_Window:footerHeight() return 20 end
    function ZeD_Window:setWidth(v) self.width = v end
    function ZeD_Window:setHeight(v) self.height = v end
    function ZeD_Window:setX(v) self.x = v end
    function ZeD_Window:setY(v) self.y = v end
    function ZeD_Window:getIsVisible() return true end
    function ZeD_Window:getMouseX() return MX end
    function ZeD_Window:getMouseY() return MY end
    ZeD_Window.closeRect, ZeD_Window.setWantKeyEvents = noop, noop
    getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
    ZeD.StationAppliance = { popped = {}, plateFor = function() return { w = 400, h = 300 } end, act = noop,
        render = function(_, _, _, y, _, h, state, _, opts)
            local total = 350 + 30 * items
            state._viewY, state._viewH = y, h
            state.scroll.visible = total > h and not opts.fits
            BARS = BARS + (state.scroll.visible and 1 or 0)
            state.scroll.x, state.scroll.y, state.scroll.width, state.scroll.height = 400, y, 12, h
            return total
        end }
    ZeD_ScrollbarState = { new = function()
        local s = scrollBar(0, 0, 0, 0)
        function s:handleMouseWheel(d) self.scrollPos = self.scrollPos + d * 0.05 end
        function s:lineStep() return 0.05 end
        return s
    end }
    local cur = { obj = {}, kind = "oven", name = "Oven" }
    ST.current = function() return cur end
    chunk(src("StationPopout.lua", old), "StationPopout.lua")
    local w = ZeD_StationPopout:new(0)
    w.st = cur
    for _ = 1, 3 do w:prerender() end
    return w
end
fault("STATION the oven's own window stays on the screen with 25 things in it", function(old)
    local w = popout(old, 25)
    if w.y < 0 or w.y + w.height > 1080 then return false, w.y end
    MX, MY = 50, 500
    w:onMouseWheel(1)
    if w.state.scroll.scrollPos <= 0 then return false, "no scroll" end
    w:onMouseDown(405, 500)
    return w.state.scroll.pressed == 1, "the bar takes no press"
end)
fault("STATION the D-pad gets to the end of that list", function(old)
    local w = popout(old, 25)
    w.state.zones = { { type = "plate", fid = "knob", x = 50, y = 40, w = 20, h = 20 } }
    w:moveDir("down")
    return w.state.scroll.scrollPos > 0, w.state.scroll.scrollPos
end)
do
    popout(false, 8)
    check("STATION no bar for a frame while the window grows", BARS == 0, BARS)
    popout(false, 25)
    check("STATION past the screen the bar is there", BARS > 0, BARS)
    check("STATION the view asks whether its window fits", src("StationAppliance.lua"):find("totalH > viewH and not (opts and opts.fits)", 1, true) ~= nil)
end
same("STATION with three it is as tall as they need", function(old) local w = popout(old, 3); return w.height == 440 + 42 and w.y == 299, w.height end)

-- a mod's own open function
local function opens(old, custom)
    ISEntityWindow, ISEntityTabWindow, ISBaseEntityWindow = {}, {}, {}
    ISEntityUI = { OpenWindow = function() end, GetWindowClass = function() return ISEntityWindow end }
    ISEntityUI.GetCustomOpenWindowFunc = function() if custom == "own" then return ISEntityUI.OpenWindow end return custom end
    return chunk(cut(src("Overrides/Stations.lua", old), "local function modsOwnWindow(") .. "\nreturn modsOwnWindow", "modsOwn")({})
end
if src("Overrides/Stations.lua"):find("local function modsOwnWindow(", 1, true) then   -- (1.2's: the stable line has no such test yet)
    fault("STATION a mod's own open function keeps its window", function(old) return opens(old, function() return 1 end) end)
    same("STATION a plain bench opens ZeD's view", function(old) return opens(old, nil) == false and opens(old, "own") == false end)
end

if not haveOld then out("(no old copy: the old files' checks skipped)") end
out("faults_animals_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
