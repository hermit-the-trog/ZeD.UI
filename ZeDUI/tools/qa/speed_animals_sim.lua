-- ZeDUI/tools/qa/speed_animals_sim.lua  (Dec 22 2026, the speed hunt's animals, stations and object cards group): what
-- was worked out on every frame, or whole in one, is kept or spread now; each kept answer is the one a fresh look
-- gives, nothing is asked again while nothing changed, and each thing it hangs on drops it.
--   VERBS    AnimalsQuick: the selection's Shear, Milk, Feed; the checks' table lets old animals go
--   RANCH    AnimalsTab: a zone's species line, the butcher list, the overview's rows in view only
--   COUNT    AnimalsAlertPoller: the minute's count over many ticks lands on what the whole one gives
--   CARD     ObjectCards: a button that fails is pressed once; a refresh that fails waits its beat; the browse scan
--   ART      the dishwasher's wall and the laundry's room: the same pixels as the old drawing, kept by size
--   FARM     the seeds' count and the garden's short names
--   READS    the fuel in reach, the preview's item, the trough's two lists
--   STATION  the stove's rows, a workstation's snapshot, the scan over frames
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_animals_sim.lua
-- With a folder of older source as the first argument (.../client/ZeD) the count, the art and the scan are run from
-- its files too and compared. It prints FAIL lines and a last line "speed_animals_sim: N checks, M failed".

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_animals_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local OLD = arg and arg[1] and (arg[1] .. "/") or nil

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function read(p)
    local f = assert(io.open(p, "rb"))
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, a, b)
    local i = assert(src:find(a, 1, true), "start not found: " .. a)
    local j = assert(src:find(b, i + 1, true), "end not found: " .. b)
    return src:sub(i, j - 1)
end
-- a whole top-level function, from its first line to its end
local function fn(src, head)
    local i = assert(src:find(head, 1, true), "not found: " .. head)
    local _, j = assert(src:find("\nend\n", i, true))
    return src:sub(i, j)
end
local function load(src, ...) return assert(loadstring(src))(...) end
-- the game's ArrayList
local function L(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, isEmpty = function() return #t == 0 end,
        iterator = function()
            local k = 0
            return { hasNext = function() return k < #t end, next = function() k = k + 1; return t[k] end }
        end }
end

local NOW, STEP = 1000000, 0
function getTimestampMs() NOW = NOW + STEP; return NOW end
function getText(k) return k end
function getTextOrNull() return nil end
function getTexture(n) return n end
function instanceof(o, c) return type(o) == "table" and o._class == c end
local realRequire = require
require = function() end
local TICKS = {}
local function ev(list) return { Add = function(f) list[#list + 1] = f end, Remove = function(f)
    for i = #list, 1, -1 do if list[i] == f then table.remove(list, i) end end end } end
local MINUTE, START = {}, {}
Events = { OnTick = ev(TICKS), EveryOneMinute = ev(MINUTE), OnGameStart = ev(START) }
local function newZeD()
    local logged = {}
    ZeD = { tr = function(k, a, b) return k .. (a ~= nil and ("/" .. tostring(a)) or "") .. (b ~= nil and ("/" .. tostring(b)) or "") end,
        logOnce = function(k) logged[#logged + 1] = k end, _logged = logged, _nowMs = nil }
    ZeD.textCase = function(s) return s end
    return ZeD
end
newZeD()

-- ===========================================================================
section("VERBS")
-- ===========================================================================
do
    local src = read(Z .. "AnimalsQuick.lua")
    local CALLS = { wool = 0, milk = 0, can = 0, feed = 0 }
    local AQ = { CHECK_MS = 500 }
    AQ.hasWool = function(a) CALLS.wool = CALLS.wool + 1; return a.wool == true end
    AQ.hasMilk = function(a) CALLS.milk = CALLS.milk + 1; return a.milk == true end
    AQ.feedChoices = function(p, list)
        CALLS.feed = CALLS.feed + 1
        local n = 0
        for _, a in ipairs(list) do if a.hungry then n = n + 1 end end
        return p.food and { { name = "Hay" } } or {}, "no food", n
    end
    AQ.can = function(v, p, a)
        CALLS.can = CALLS.can + 1
        if not a.sq then return false, "far" end
        if v == "shear" then if p.shears then return true end return false, "no shears" end
        if p.buckets[a.kind] then return true end
        return false, "no bucket"
    end
    local head = "local AQ, now = ...\nlocal function ocall(o, m, ...) if o and o[m] then return o[m](o, ...) end end\n"
    load(head .. cut(src, "-- AQ.feedChoices kept for", "-- ============================================================================\n-- CAN IT BE DONE")
        .. "\nAQ._stands = keptStands\n"
        .. cut(src, "local _checks = {}", "-- ============================================================================\n-- THE ACTS")
        .. "\n" .. cut(src, "local SEL_VERBS = {", "-- ==========="), AQ, getTimestampMs)
    local function mk(o)
        o.getSquare = function() return o.sq end
        o.getData = function() return { getBreed = function() return { getMilkType = function() return o.kind end } end } end
        if o.sq == nil then o.sq = {} end
        return o
    end
    local function player(pn, o) o.getPlayerNum = function() return pn end; o.buckets = o.buckets or {}; return o end
    -- the old way, straight through
    local function plain(p, sel)
        local out = {}
        local foods, fwhy, n = AQ.feedChoices(p, sel)
        if n > 0 then out[#out + 1] = { id = "feed", n = n, ok = #foods > 0, why = (#foods == 0) and fwhy or nil } end
        for _, v in ipairs({ { "shear", "wool" }, { "milk", "milk" } }) do
            local cnt, ok, why = 0, false, nil
            for _, a in ipairs(sel) do
                if a[v[2]] then
                    cnt = cnt + 1
                    if not ok then
                        local o, w = AQ.can(v[1], p, a)
                        if o then ok, why = true, nil elseif why == nil then why = w end
                    end
                end
            end
            if cnt > 0 then out[#out + 1] = { id = v[1], n = cnt, ok = ok, why = (not ok) and why or nil } end
        end
        return out
    end
    local function say(l)
        local s = {}
        for _, v in ipairs(l) do s[#s + 1] = v.id .. ":" .. v.n .. ":" .. tostring(v.ok) .. ":" .. tostring(v.why) end
        return table.concat(s, " ")
    end
    -- the same answer for every mix of herd and pockets
    local bad = nil
    for seed = 1, 400 do
        local r = seed
        local function rnd(n) r = (r * 75 + 74) % 65537; return r % n end
        local sel = {}
        for i = 1, rnd(7) do
            local a = mk({ wool = rnd(2) == 0, milk = rnd(2) == 0, hungry = rnd(3) == 0, kind = rnd(2) == 0 and "cow" or "ewe" })
            if rnd(4) == 0 then a.sq = false end
            sel[i] = a
        end
        local p = player(0, { shears = rnd(2) == 0, food = rnd(2) == 0, buckets = { cow = rnd(3) == 0, ewe = rnd(3) == 0 } })
        AQ.forgetChecks()
        local a, b = say(AQ.selectionVerbs(p, sel)), say(plain(p, sel))
        if a ~= b then bad = bad or (a .. " | " .. b) end
    end
    check("VERBS the same words, counts and reasons as asking every animal (400 herds)", bad == nil, bad)
    -- kept: 60 frames, 100 cows, no bucket
    local herd = {}
    for i = 1, 100 do herd[i] = mk({ milk = true, wool = true, kind = "cow" }) end
    local p0, p1 = player(0, {}), player(1, { shears = true })
    AQ.forgetChecks()
    for k in pairs(CALLS) do CALLS[k] = 0 end
    local v0 = AQ.selectionVerbs(p0, herd)
    local once = CALLS.wool + CALLS.milk + CALLS.can + CALLS.feed
    for _ = 1, 59 do NOW = NOW + 8; AQ.selectionVerbs(p0, herd) end
    check("VERBS 60 frames ask once", CALLS.wool + CALLS.milk + CALLS.can + CALLS.feed == once and CALLS.wool == 100, CALLS.wool)
    check("VERBS with no tool only the first of a kind looks through the bags", CALLS.can == 2, CALLS.can)
    check("VERBS the kept answer is the same table", AQ.selectionVerbs(p0, herd) == v0)
    local v1 = AQ.selectionVerbs(p1, herd)
    check("VERBS a second player has his own answer, and the first keeps his", v1 ~= v0 and AQ.selectionVerbs(p0, herd) == v0
        and v1[1].ok == true and v0[1].ok == false)
    local fewer = {}
    for i = 1, 99 do fewer[i] = herd[i] end
    check("VERBS another selection: asked again", AQ.selectionVerbs(p0, fewer)[1].n == 99)
    fewer[99] = herd[100]
    local before = CALLS.wool
    AQ.selectionVerbs(p0, fewer)
    check("VERBS one animal swapped for another: asked again", CALLS.wool > before)
    v0 = AQ.selectionVerbs(p0, herd)
    check("VERBS another character with the same number: asked again", AQ.selectionVerbs(player(0, { shears = true }), herd)[1].ok == true)
    v0 = AQ.selectionVerbs(p0, herd)
    p0.shears = true
    AQ.forgetChecks()
    check("VERBS after an act (forgetChecks): asked again", AQ.selectionVerbs(p0, herd)[1].ok == true)
    v0 = AQ.selectionVerbs(p0, herd)
    NOW = NOW + 501
    check("VERBS half a second on: asked again", AQ.selectionVerbs(p0, herd) ~= v0)
    -- the checks' table lets go
    AQ.forgetChecks()
    local gone = mk({ milk = true, kind = "cow" })
    AQ.check("milk", p0, gone)
    local c0 = CALLS.can
    AQ.check("milk", p0, gone)
    check("CHECKS kept inside half a second", CALLS.can == c0)
    NOW = NOW + 6000
    AQ.check("milk", p0, herd[1])
    AQ.check("milk", p0, gone)
    check("CHECKS a check still answers after the table was started over", CALLS.can == c0 + 2)
    check("CHECKS the table is started over every few seconds", src:find("_checks, _checksAt = {}, t", 1, true) ~= nil)
end

-- ===========================================================================
section("RANCH")
-- ===========================================================================
do
    local src = read(Z .. "AnimalsTab.lua")
    local asks = { type = 0, elig = 0, yield = 0 }
    ZeD._trGen = 1
    local AT = {}
    local ADs = { getAnimalType = function(a) asks.type = asks.type + 1; return a.t end }
    load("local AT, AD0, isButcherEligible, getYieldInfo = ...\nlocal function AD() return AD0 end\nlocal SORT_CACHE_MS = 500\n"
        .. fn(src, "function AT.speciesLine(summary)") .. fn(src, "function AT.butcherList(bs, allAnimals)"),
        AT, ADs, function(a) asks.elig = asks.elig + 1; return a.ok end, function(a) asks.yield = asks.yield + 1; return { weight = a.w } end)
    local sum = { animals = { { t = "cow" }, { t = "cow" }, { t = "cow" } } }
    check("SPECIES the words", AT.speciesLine(sum) == "UI_ZeD_Animals_CountSpecies/3/IGUI_AnimalType_cow", AT.speciesLine(sum))
    for _ = 1, 50 do AT.speciesLine(sum) end
    check("SPECIES each animal is asked once", asks.type == 3, asks.type)
    ZeD._trGen = 2
    AT.speciesLine(sum)
    check("SPECIES new words: made again", asks.type == 6)
    sum.animals = { { t = "hen" } }
    check("SPECIES another count: made again", AT.speciesLine(sum) == "UI_ZeD_Animals_CountSpecies/1/IGUI_AnimalType_hen")
    check("SPECIES an empty zone has no line, and is not asked twice", AT.speciesLine({ animals = {} }) == nil)

    local all = {}
    for i = 1, 40 do all[i] = { ok = i % 4 ~= 0, w = (i * 37) % 23, i = i } end
    local bs = {}
    local list = AT.butcherList(bs, all)
    local good = #list == 30
    for i = 2, #list do
        local a, b = list[i - 1], list[i]
        if a.yield.weight < b.yield.weight or (a.yield.weight == b.yield.weight and a.animal.i > b.animal.i) then good = false end
    end
    check("BUTCHER the fit ones, heaviest first, equal ones in the ranch's order", good, #list)
    local e0 = asks.elig
    for _ = 1, 50 do NOW = NOW + 8; AT.butcherList(bs, all) end
    check("BUTCHER 50 frames weigh them once", asks.elig == e0 and AT.butcherList(bs, all) == list)
    check("BUTCHER the poller's new list: at once", AT.butcherList(bs, { all[1] }) ~= list and asks.elig == e0 + 1)
    list = AT.butcherList(bs, all)
    local other = {}
    for i = 1, 40 do other[i] = { ok = true, w = i, i = i } end
    check("BUTCHER a new list as long as the old one: at once", #AT.butcherList(bs, other) == 40)
    list = AT.butcherList(bs, all)
    NOW = NOW + 501
    check("BUTCHER half a second on: weighed again", AT.butcherList(bs, all) ~= list)

    -- the overview's rows: cut from the alerts to the totals, with the row draws counted
    local body = cut(src, "    local bot = y + h\n    local fe = liveEl(win)", "    -- \226\148\128\226\148\128 TOTALS SECTION")
    AT.stopId = load("local AT = {}\n" .. cut(src, "AT._stopIds = {", "local function drawZoneSummary") .. "\nreturn AT.stopId")
    local function overview(off, focus)
        local drawn, zones = { alert = {}, near = {}, zone = {} }, {}
        for i = 1, 40 do zones[i] = { name = "Z" .. i, key = "Z" .. i, animals = {} } end
        local alerts, near = {}, {}
        for i = 1, 60 do alerts[i] = { animal = i, alertType = "hungry" } end
        for i = 1, 12 do near[i] = { animal = i } end
        local win = { _animalsZoneCardZones = {}, _animalsSectionZones = {}, _animalsAlertZones = {}, _animalsNearZones = {} }
        local rows = {}
        load([[local AT, win, rows, top, y, h, x, w, pad, panel, zones, near, ovState, drawn, focus = ...
local curY = top
local T = { px = function(v) return v end }
local M = { drawEmptyLine = function() return 10 end }
local ALERT_ROW_H, ZCARD_PAD = 36, 6
local function liveEl() return focus and { id = focus } or nil end
local function WPN() return 0 end
local function QK() return { alertVerb = function() return "feed" end } end
local function AP() return { getAlerts = function() return ALERTS end, getSummaryOf = function(z) return z end } end
local function catRow() return 15 end
local function getSpecificPlayer() return {} end
local function drawAlertRow(_, _, yy, _, _, _, i) drawn.alert[#drawn.alert + 1] = i; return 36, { verb = "feed", x = 0 } end
local function drawNearRow(_, _, yy, _, _, _, _, i) drawn.near[#drawn.near + 1] = i; return 36 end
local function measureZoneCardH() return 80 end
local function drawZoneSummary(_, xx, yy, ww, s) drawn.zone[#drawn.zone + 1] = s.name
    table.insert(win._animalsZoneCardZones, { x = xx, y = yy, w = ww, h = 80, zoneName = s.name, sx = xx + 6, sy = yy + 6 }); return 80 end
]] .. body, AT, win, rows, 100 - off, 100, 600, 0, 300, 8,
            { setStencilRect = function() end, getMouseY = function() return 0 end, getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end },
            zones, near, { alertsExpanded = true, nearExpanded = true }, drawn, focus)
        return drawn, win, rows
    end
    ALERTS = {}
    for i = 1, 60 do ALERTS[i] = { animal = i, alertType = "hungry" } end
    local d, win, rows = overview(0)
    check("ROWS at the top 17 alert rows are drawn, no zone card", #d.alert == 17 and #d.near == 0 and #d.zone == 0, #d.alert .. " " .. #d.zone)
    -- (the Nearby rows are 1.2's: the stable line has none)
    check("ROWS every row keeps its stop", #win._animalsAlertZones == 60 and #win._animalsZoneCardZones == 40
        and (not body:find("drawNearRow", 1, true) or #win._animalsNearZones == 12))
    check("ROWS a row out of view still knows its verb and its place", win._animalsAlertZones[60].verb == "feed" and win._animalsAlertZones[60].btn == nil
        and rows["animals:alert:60"].cy == 15 + 59 * 36 and win._animalsZoneCardZones[40].zoneName == "Z40" and win._animalsZoneCardZones[40].sx == 14)
    local d2, win2, rows2 = overview(2600)
    check("ROWS scrolled down: only the zone cards in view", #d2.alert == 0 and #d2.zone >= 7 and #d2.zone <= 9, #d2.zone)
    local same = true
    for id, r in pairs(rows) do if rows2[id].cy ~= r.cy or rows2[id].h ~= r.h then same = false end end
    check("ROWS each row's place in the page is the same at any scroll", same)
    local d3 = overview(0, "animals:alert:50")
    check("ROWS the controller's own row is drawn wherever it is", #d3.alert == 18 and d3.alert[18] == 50, #d3.alert)
    ALERTS = nil
    check("NAMES the zone's free name stops at 1000", src:find("while num < 1000 and DesignationZoneAnimal", 1, true) ~= nil
        and src:find("or num >= 1000 then break end", 1, true) ~= nil)
end

-- ===========================================================================
section("COUNT")
-- ===========================================================================
do
    local function animal(i, r)
        local a = { i = i, t = ({ "cow", "ewe", "hen" })[r(3) + 1], x = 100 + r(60) - 30, y = 100 + r(60) - 30, milk = r(3) == 0, urgent = r(2) == 0,
            wool = r(4) == 0, thirst = r(100), hunger = r(100), stress = r(100), mom = r(9) == 0, wild = r(12) == 0, fem = r(2) == 0, baby = r(6) == 0,
            fights = r(3) == 0, eggs = r(3), max = r(2) * 10 }
        a.getX = function() return a.x end; a.getY = function() return a.y end; a.getZ = function() return 0 end
        a.getDZone = function() return a.zone end
        return a
    end
    local ADs = { isWild = function(a) return a.wild end, isUdderUrgent = function(a) return a.urgent end, hasMilk = function(a) return a.milk end,
        hasWool = function(a) return a.wool end, getThirst = function(a) return a.thirst end, getHunger = function(a) return a.hunger end,
        getStress = function(a) return a.stress end, needsMother = function(a) return a.mom end, attacksOtherMales = function(a) return a.fights end,
        isFemale = function(a) return a.fem end, isBaby = function(a) return a.baby end, getAnimalType = function(a) return a.t end,
        getEggsPerDay = function(a) return a.eggs end, getMaxMilk = function(a) return a.max end }
    local function zone(name, x, y, w, h, list)
        local z = { name = name }
        z.isStillStreamed = function() return true end
        z.getAnimalsConnected = function() return L(list) end
        z.getX = function() return x end; z.getY = function() return y end; z.getW = function() return w end; z.getH = function() return h end
        z.getZ = function() return 0 end; z.getName = function() return z.name end
        z.getRoofAreas = function() return L({ 1, 2, 3 }) end
        z.getTroughsConnected = function() return L({}) end; z.getHutchsConnected = function() return L({}) end
        return z
    end
    local CELL, ZONES = {}, {}
    local r = 7
    local function rnd(n) r = (r * 75 + 74) % 65537; return r % n end
    for i = 1, 120 do CELL[i] = animal(i, rnd) end
    local left, right = {}, {}
    for i = 1, 40 do left[i] = CELL[i]; CELL[i].x = 75 end
    for i = 30, 70 do right[#right + 1] = CELL[i] end
    ZONES = { zone("Ranch", 70, 70, 30, 60, left), zone("Pasture", 100, 70, 40, 60, right), zone("Ranch", 200, 200, 5, 5, {}) }
    for i = 60, 65 do CELL[i].zone = ZONES[2] end
    getCell = function() return { getAnimals = function() return L(CELL) end } end
    DesignationZoneAnimal = { getAllZones = function() return L(ZONES) end }
    local P = { getCurrentSquare = function() return { getX = function() return 100 end, getY = function() return 100 end, getZ = function() return 0 end } end }
    local HERE = { [0] = P }
    getSpecificPlayer = function(n) return HERE[n] end
    local function fresh(dir)
        for i = #TICKS, 1, -1 do TICKS[i] = nil end
        for i = #MINUTE, 1, -1 do MINUTE[i] = nil end
        for i = #START, 1, -1 do START[i] = nil end
        ZeD.AnimalsAlertPoller, ZeD.AnimalsData = nil, ADs
        dofile(dir .. "AnimalsAlertPoller.lua")
        return ZeD.AnimalsAlertPoller
    end
    local function picture(AP, pn, sorted)
        local s = {}
        local function add(...) for _, v in ipairs({ ... }) do s[#s + 1] = tostring(v) end end
        for _, a in ipairs(AP.getAllAnimals(pn)) do add("a" .. a.i) end
        local al = {}
        for _, a in ipairs(AP.getAlerts(pn)) do al[#al + 1] = a.severity .. ":" .. a.animal.i .. ":" .. a.alertType end
        if sorted then table.sort(al) end
        add(table.concat(al, " "))
        local t = AP.getTotals(pn)
        add(t.totalAnimals, t.milkPerDay, t.eggsPerDay, t.speciesCounts.cow, t.speciesCounts.ewe, t.speciesCounts.hen)
        for _, z in ipairs(AP.getZoneList(pn)) do
            local m = AP.getSummaryOf(z, pn)
            add(m.name, m.count, m.roof, m.food)
            local w = {}
            for _, k in ipairs(m.maleWarnings) do w[#w + 1] = k end
            table.sort(w)
            add(table.concat(w, "+"))
            for _, a in ipairs(m.animals) do add(a.i) end
        end
        for _, a in ipairs(CELL) do add(AP.getZoneNameOf(a, pn)) end
        add(AP.getZoneSummary("Ranch", pn).count, AP.getZoneSummary("Pasture", pn).count)
        return table.concat(s, " ")
    end
    local AP = fresh(Z)
    START[1]()
    local whole = picture(AP, 0)
    if OLD then
        local AO = fresh(OLD)
        START[1]()
        check("COUNT the whole count is the old one's (alerts as a set)", picture(AO, 0, true) == (function() local A2 = fresh(Z); START[1](); return picture(A2, 0, true) end)())
        AP = fresh(Z)
        START[1]()
    end
    -- danger, warn, info; the ranch's own order in each
    local ord, okO, lastI = { danger = 1, warn = 2, info = 3 }, true, {}
    local lastS, seenAt = 0, {}
    for i, a in ipairs(AP.getAllAnimals()) do seenAt[a] = i end
    for _, a in ipairs(AP.getAlerts()) do
        local s = ord[a.severity]
        if s < lastS or (lastI[s] and seenAt[a.animal] < lastI[s]) then okO = false end
        lastS, lastI[s] = s, seenAt[a.animal]
    end
    check("COUNT danger first, then warn, then info, each in the animals' order", okO)
    -- the minute: spread, the old lists up until it is whole
    local l0 = AP.getAlerts()
    for i = 1, 120 do CELL[i].hunger = 100 - CELL[i].hunger; CELL[i].x = CELL[i].x end
    STEP = 0.02   -- (each look at the clock: a fiftieth of a ms; a step is one animal or one zone)
    MINUTE[1]()
    check("COUNT the minute itself does no work", AP.getAlerts() == l0)
    local n = 0
    while AP.getAlerts() == l0 and n < 200 do n = n + 1; TICKS[1]() end
    STEP = 0
    check("COUNT it takes several ticks", n > 3 and n < 60, n)
    local spread = picture(AP, 0)
    AP.refreshCache()
    check("COUNT spread over ticks it lands on what the whole count gives", spread == picture(AP, 0) and spread ~= whole)
    l0 = AP.getAlerts()
    for _ = 1, 20 do TICKS[1]() end
    check("COUNT with no minute due a tick does nothing", AP.getAlerts() == l0)
    -- a zone named while a count is under way: the newer one stands
    MINUTE[1](); TICKS[1]()
    ZONES[2].name = "North"
    AP.refreshCache()
    l0 = AP.getAlerts()
    for _ = 1, 60 do TICKS[1]() end
    check("COUNT a refresh drops the count under way", AP.getAlerts() == l0 and AP.getZoneSummary("North") ~= nil)
    -- minutes faster than the count: it still ends
    STEP = 0.2
    n = 0
    while AP.getAlerts() == l0 and n < 400 do n = n + 1; MINUTE[1](); TICKS[1]() end
    STEP = 0
    check("COUNT minutes that come every tick do not start it over", AP.getAlerts() ~= l0, n)
    ZONES[2].name = "Pasture"
    -- a second player, and one who left
    HERE[1] = P
    AP.refreshCache(1)
    MINUTE[1]()
    local a1 = AP.getAlerts(1)
    for _ = 1, 60 do TICKS[1]() end
    check("COUNT each player's own", AP.getAlerts(1) ~= a1 and picture(AP, 1) == picture(AP, 0))
    a1 = AP.getAlerts(1)
    STEP = 0.02
    n = 0
    while AP.getAlerts(1) == a1 and n < 400 do n = n + 1; MINUTE[1](); TICKS[1]() end
    STEP = 0
    check("COUNT minutes that come every tick leave the second player his turn", AP.getAlerts(1) ~= a1, n)
    for _ = 1, 60 do TICKS[1]() end
    MINUTE[1]()
    HERE[1] = nil
    for _ = 1, 60 do TICKS[1]() end
    MINUTE[1]()
    check("COUNT a player who left takes his lists", AP.isReady(1) == false)
    -- one that fails: said once, the old lists stay, the next minute counts
    l0 = AP.getAlerts()
    local real = ADs.getThirst
    ADs.getThirst = function() error("java") end
    MINUTE[1]()
    for _ = 1, 60 do TICKS[1]() end
    check("COUNT one that fails leaves the old lists and says so", AP.getAlerts() == l0 and ZeD._logged[1] == "AnimalsAlertPoller")
    ADs.getThirst = real
    MINUTE[1]()
    for _ = 1, 60 do TICKS[1]() end
    check("COUNT and the next minute counts again", AP.getAlerts() ~= l0)
    AP.stop()
    check("COUNT stop takes its hooks away", #TICKS == 0 and #MINUTE == 0)
end

-- ===========================================================================
section("CARD")
-- ===========================================================================
local OCSRC = read(Z .. "ObjectCards.lua")
do
    newZeD()
    local ran, DOWN = 0, false
    isMouseButtonDown = function() return DOWN end
    getMouseX = function() return 5 end
    getMouseY = function() return 5 end
    local OC = { ownRun = function(e, p, f, a, b) return f(a, b) end }
    local Card = {}
    Card.__index = Card
    load("local OC, ZeD_ObjectCard = ...\nlocal function worldWin() return nil end\n" .. fn(OCSRC, "function ZeD_ObjectCard:_pointer()") .. fn(OCSRC, "function ZeD_ObjectCard:runZone(z)"), OC, Card)
    local zone = { fid = "go", run = function() ran = ran + 1; error("broken") end }
    local card = setmetatable({ entry = {}, scroll = { hitY = function() return nil end }, _zones = { zone }, getIsVisible = function() return true end,
        getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end, getWidth = function() return 100 end,
        getHeight = function() return 100 end, zoneAt = function() return zone end, player = function() return {} end }, Card)
    local okAll = pcall(function()
        card:_pointer()
        DOWN = true; card:_pointer(); card:_pointer()
        DOWN = false
        for _ = 1, 30 do card:_pointer() end
    end)
    check("BUTTON one that fails runs once and stops nothing", okAll and ran == 1, ran)
    check("BUTTON it is in the log", ZeD._logged[1] == "ObjectCards button go")
    zone.run = function(c, p) ran = ran + 1 end
    DOWN = true; card:_pointer(); DOWN = false; card:_pointer(); card:_pointer()
    check("BUTTON the next press works, once", ran == 2, ran)
    DOWN = true; card:_pointer()
    getMouseX = function() return 500 end
    DOWN = false; card:_pointer()
    getMouseX = function() return 5 end
    card:_pointer()
    check("BUTTON let go off the card: nothing runs", ran == 2)
    getMouseX = function() return 500 end
    DOWN = true; card:_pointer()
    getMouseX = function() return 5 end
    DOWN = false; card:_pointer()
    check("BUTTON pressed off the card and let go on it: nothing runs", ran == 2, ran)
    check("BUTTON the controller's A takes the same road", OCSRC:find("onActivate = function(w, el) card:runZone(zz) end", 1, true) ~= nil)
    -- (what stands under the body is 1.2's: other mods' windows)
    check("CARD what stands under the body and the kind's own focus are guarded", (OCSRC:find("CW.draw", 1, true) == nil or OCSRC:find("pcall(CW.draw, self", 1, true) ~= nil)
        and OCSRC:find("pcall(def.openFocus, t)", 1, true) ~= nil)
end

-- the upkeep, with the real browse
local BIG = {}
do
    newZeD()
    local SQ = {}
    for y = 90, 110 do for x = 90, 110 do
        SQ[x .. "," .. y] = { getX = function() return x end, getY = function() return y end, getZ = function() return 0 end, n = (x * 7 + y * 3) % 11 == 0 and 1 or 0 }
    end end
    local grid = 0
    getCell = function() return { getGridSquare = function(_, x, y) grid = grid + 1; return SQ[x .. "," .. y] end } end
    local player = { getCurrentSquare = function() return SQ["100,100"] end, getZ = function() return 0 end, getVehicle = function() return nil end,
        isDead = function() return false end }
    local OC = { REFRESH = 15, BROWSE_EVERY = 60, LEASH = 6, squareDist = function() return 1 end }
    load("local OC = ...\n" .. cut(OCSRC, "local function sixtieths(", "local function browsePhase(e)") .. fn(OCSRC, "local function browsePhase(e)")
        .. cut(OCSRC, "-- Every loaded square within r tiles", "-- Where an item sits, for list rows") .. fn(OCSRC, "function OC.tick(e, player)"), OC)
    local function def(o)
        local d = o or {}
        d.id = "test"
        d.valid = d.valid or function() return true end
        d.refresh = d.refresh or function(t) t.d = {} end
        d.nearby = function(p)
            local out = {}
            -- (each stands two squares up from where it was found, as the main tile of a big thing does: the sort matters)
            OC.eachSquare(p, OC.LEASH, function(sq) if sq.n == 1 then
                local main = SQ[sq.getX() .. "," .. (sq.getY() - (sq.getX() % 3))]
                out[#out + 1] = { sq = main, key = sq.getX() .. "," .. sq.getY() }
            end end)
            return OC.sortTargets(out)
        end
        return d
    end
    local function keys(l) local s = {}; for i, o in ipairs(l) do s[i] = o.key end; return table.concat(s, " ") end
    local dW, dL = def({}), def({ browseLater = true })
    local target = dW.nearby(player)[3]
    local eW, eL = { def = dW, t = { sq = SQ["100,100"], key = target.key } }, { def = dL, t = { sq = SQ["100,100"], key = target.key } }
    OC.tick(eW, player)
    grid = 0
    OC.tick(eL, player)
    check("BROWSE the card's first look is whole", grid == 169 and keys(eL.list) == keys(eW.list) and eL.idx == 3 and eW.idx == 3, grid)
    SQ["100,101"].n = SQ["100,101"].n == 1 and 0 or 1
    local l0, most, frames, tookNew = eL.list, 0, 0, nil
    STEP = 0.1
    for f = 1, 400 do
        NOW = NOW + 7
        grid = 0
        OC.tick(eL, player)
        if grid > most then most = grid end
        if grid > 0 then frames = frames + 1 end
        if eL.list ~= l0 then tookNew = f; break end
    end
    STEP = 0
    check("BROWSE the next ones a few squares a frame", tookNew ~= nil and most < 60 and frames > 2, most .. " a frame, " .. frames .. " frames")
    check("BROWSE and land on the whole look's list, the card's own place in it", keys(eL.list) == keys(dW.nearby(player)) and eL.list[eL.idx].key == target.key)
    check("BROWSE nothing is left noted down", OC._later == nil and eL._browse == nil)
    local tries = 0
    local dBad = def({ refresh = function() tries = tries + 1; error("gone") end })
    local eB = { def = dBad, t = { sq = SQ["100,100"], key = "k" } }
    for _ = 1, 125 do NOW = NOW + 8; OC.tick(eB, player) end   -- one second
    check("REFRESH one that fails waits for its beat: 4 or 5 a second, not 125", tries >= 4 and tries <= 6, tries)
    -- every kind that says browseLater: one list from one walk
    for _, k in ipairs({ "Dishwasher", "Farm", "Fire", "Hook", "Hutch", "Laundry", "Power", "Trough" }) do
        local s = read(Z .. "ObjectCard" .. k .. ".lua")
        local b = fn(s, "function def.nearby(player)")
        local _, walks = b:gsub("OC%.eachSquare", "")
        check("BROWSE " .. k .. " fills one list from one walk and only sorts it", s:find("def.browseLater = true", 1, true) ~= nil and walks == 1
            and b:find("\n    end%)\n    return OC%.sortTargets%(%a+%)\nend\n$") ~= nil)
    end
end

-- ===========================================================================
section("ART")
-- ===========================================================================
do
    newZeD()
    ZeD.PAPER_TONE = 0.8
    ZeD.paperTone = function(c) return { r = c.r * 0.8, g = c.g * 0.8, b = c.b * 0.8 } end
    local P, cc = {}, {}
    P.canvas = function(el, ox, oy, k) return { el = el, ox = ox, oy = oy, k = k } end
    P.baseId = function(i) return i end
    P.color = function(h)
        if type(h) == "table" then return h end
        if not cc[h] then cc[h] = { r = tonumber(h:sub(2, 3), 16) / 255, g = tonumber(h:sub(4, 5), 16) / 255, b = tonumber(h:sub(6, 7), 16) / 255 } end
        return cc[h]
    end
    P.rect = function(cv, x, y, w, h, c, a)
        if w <= 0 or h <= 0 then return end
        local k = cv.k
        cv.el:drawRect(cv.ox + x * k, cv.oy + y * k, w * k, h * k, a or 1, c.r, c.g, c.b)
    end
    local OC = {}
    load("local OC = ...\n" .. cut(OCSRC, "local ART_KEPT = ", "\n-- ------"), OC)
    local function dish(s) return load("local P, OC = ...\n" .. cut(s, "local CAB = {", "-- the face (whole zoom, centred)") .. "\nreturn drawCabinets", P, OC) end
    local function room(s) return load("local P, OC = ...\n" .. cut(s, "local WALL_PRINTED", "local ROOM_CLIP") .. "\nreturn drawWall, drawFloor", P, OC) end
    local dsrc, lsrc = read(Z .. "ObjectCardDishwasher.lua"), read(Z .. "ObjectCardLaundry.lua")
    local new = {}
    new.dish = dish(dsrc)
    new.wall, new.floor = room(lsrc)
    local function raster(f, ...)
        local px, n = {}, 0
        f({ drawRect = function(_, x, y, w, h, a, r, g, b)
            n = n + 1
            for yy = y, y + h - 1 do for xx = x, x + w - 1 do
                local k = yy * 100000 + xx + 50000
                local o = px[k] or { 0, 0, 0 }
                px[k] = { o[1] * (1 - a) + r * a, o[2] * (1 - a) + g * a, o[3] * (1 - a) + b * a }
            end end
        end }, ...)
        return px, n
    end
    local function same(a, b)
        for k, c in pairs(a) do
            local e = b[k]
            if not e or math.abs(e[1] - c[1]) + math.abs(e[2] - c[2]) + math.abs(e[3] - c[3]) > 1e-9 then return false end
        end
        for k in pairs(b) do if not a[k] then return false end end
        return true
    end
    -- the tile as it was drawn before: five rects and its specks each, the grout under all
    local TC = {}
    for k, v in pairs({ face = "#edefea", hi = "#f7f9f5", lo = "#d1d4cf", grout = "#9ea3a0", speck = "#e0e3de" }) do TC[k] = ZeD.paperTone(P.color(v)) end
    local function oldSide(cv, x0, aw, H, edge, seed)
        if aw <= 0 then return end
        local s7 = (seed % 65521) + 1
        local function r(n) s7 = (s7 * 75 + 74) % 65537; return s7 % n end
        local x1, s = x0 + aw, 28
        local function clip(x, y, w, h, c)
            local a, b = math.max(x, x0), math.min(x + w, x1)
            local e, d = math.max(y, 0), math.min(y + h, H)
            if b > a and d > e then P.rect(cv, a, e, b - a, d - e, c) end
        end
        clip(x0, 0, aw, H, TC.grout)
        for row = 0, math.floor(H / s) + 2 do
            local ty = H - (row + 1) * s
            for col = math.floor((x0 - edge) / s) - 1, math.floor((x1 - edge) / s) + 1 do
                local tx = edge + col * s
                clip(tx + 1, ty + 1, s - 1, s - 1, TC.face)
                clip(tx + 1, ty + 1, s - 1, 1, TC.hi); clip(tx + 1, ty + 1, 1, s - 1, TC.hi)
                clip(tx + 1, ty + s - 1, s - 1, 1, TC.lo); clip(tx + s - 1, ty + 1, 1, s - 1, TC.lo)
                for _ = 1, r(3) do clip(tx + 3 + r(s - 6), ty + 3 + r(s - 6), 1, 1, TC.speck) end
            end
        end
    end
    for _, w in ipairs({ 300, 341, 480 }) do
        for _, k in ipairs({ 1, 2 }) do
            local des = { w = 130, h = 233 }
            local px0 = 10 + math.floor((w - 130 * k) / 2)
            local la, ra = math.floor((px0 - 10) / k), math.floor((10 + w - px0 - 130 * k) / k)
            local b, nb = raster(new.dish, 10, 5, w, px0, des, k, "dw_industrial")
            local a, na = raster(function(el)
                oldSide(P.canvas(el, px0, 5, k), -la, la + 130 + ra, 233, 0, 7)
                local lg, rx = px0 - 10, px0 + 130 * k
                if lg - la * k > 0 then el:drawRect(10, 5, lg - la * k, 233 * k, 1, TC.face.r, TC.face.g, TC.face.b) end
                local rg = 10 + w - rx - ra * k
                if rg > 0 then el:drawRect(rx + ra * k, 5, rg, 233 * k, 1, TC.face.r, TC.face.g, TC.face.b) end
            end)
            check("ART the tiled wall " .. w .. " wide at " .. k .. "x: the same pixels, a third of the draws or fewer", same(a, b) and nb * 3 <= na + 3, na .. " -> " .. nb)
            if OLD then
                local od = dish(read(OLD .. "ObjectCardDishwasher.lua"))
                local ow, of = room(read(OLD .. "ObjectCardLaundry.lua"))
                check("ART the cabinets as before " .. w .. " " .. k, same(raster(od, 10, 5, w, px0, des, k, "dw"), (raster(new.dish, 10, 5, w, px0, des, k, "dw"))))
                check("ART the laundry's wall as before " .. w .. " " .. k, same(raster(ow, 10, 5, w, px0, des, k), (raster(new.wall, 10, 5, w, px0, des, k))))
                check("ART the laundry's floor as before " .. w .. " " .. k, same(raster(of, 10, 5, w, px0, des, k), (raster(new.floor, 10, 5, w, px0, des, k))))
            end
        end
    end
    -- kept by its numbers
    local keep, paints = {}, 0
    local function paint(cv, a, b) paints = paints + 1; P.rect(cv, a, 0, b, 1, TC.face) end
    local l1 = OC.keptArt(keep, paint, 1, 2)
    for _ = 1, 20 do OC.keptArt(keep, paint, 1, 2) end
    check("ART worked out once a size", paints == 1 and OC.keptArt(keep, paint, 1, 2) == l1)
    check("ART another size is another picture, and the first is still kept", OC.keptArt(keep, paint, 1, 3) ~= l1 and OC.keptArt(keep, paint, 1, 2) == l1 and paints == 2)
    for i = 1, 30 do OC.keptArt(keep, paint, i, 9) end
    check("ART no more than eight are kept", #keep == 8, #keep)
end

-- ===========================================================================
section("FARM")
-- ===========================================================================
do
    newZeD()
    local src = read(Z .. "ObjectCardFarm.lua")
    local counts, n, month = 0, 5, 3
    local inv = { getItems = function() return { size = function() return n end } end }
    local p = { getInventory = function() return inv end }
    getGameTime = function() return { getMonth = function() return month end, getMinutes = function() return MINUTE_NOW or 0 end } end
    local kept = load("local seedRows = ...\nlocal SEEDS_MS = 1000\n" .. fn(src, "local function keptSeeds(t, player, skill)") .. "\nreturn keptSeeds",
        function() counts = counts + 1; return { counts } end)
    local t = {}
    local r1 = kept(t, p, 2)
    for _ = 1, 3 do NOW = NOW + 250; kept(t, p, 2) end
    check("SEEDS four refreshes count once", counts == 1 and kept(t, p, 2) == r1)
    NOW = NOW + 251
    kept(t, p, 2)
    check("SEEDS a second on: counted again", counts == 2)
    n = 6; kept(t, p, 2)
    check("SEEDS a thing in or out of the bags: at once", counts == 3)
    kept(t, p, 3)
    check("SEEDS a level gained: at once", counts == 4)
    month = 4; kept(t, p, 3)
    check("SEEDS a new month: at once", counts == 5)
    kept(t, { getInventory = p.getInventory }, 3)
    check("SEEDS another player: at once", counts == 6)
    check("SEEDS Sow drops them", src:find("run = function(c, p)\n                        t._seeds = nil", 1, true) ~= nil)
    -- the short names against every name with every other
    local names = { "Broccoli", "Broadleaf Plantain", "Comfrey", "Common Mallow", "Rosemary", "Roses", "Carrots", "Corn", "Chou", "Chou de Bruxelles",
        "Chou rouge", "Bean", "Beans", "Beans", "Ail", "Pe", "Wild Garlic", "Wild-Rice", "Wildflower", "Potato", "Sweet Potato", "Tomato" }
    farming_vegetableconf = { props = {} }
    for i, _ in ipairs(names) do farming_vegetableconf.props["k" .. i] = {} end
    local label = load("local txt = ...\n" .. cut(src, "local labelCache = ", "local function gardenLabel") .. fn(src, "local function gardenLabel(typeOfSeed, lang)") .. "\nreturn gardenLabel",
        function(k) return names[tonumber(k:match("k(%d+)$"))] end)
    local wrong = nil
    for i, nm in ipairs(names) do
        local len = 3
        while len < #nm do
            local pre, clash = nm:sub(1, len), false
            for j, n2 in ipairs(names) do if j ~= i and n2 ~= nm and n2:sub(1, len) == pre then clash = true end end
            local last = pre:sub(len, len)
            if not clash and last ~= " " and last ~= "-" then break end
            len = len + 1
        end
        if label("k" .. i, "EN") ~= nm:sub(1, len) then wrong = nm .. ": " .. label("k" .. i, "EN") end
    end
    check("NAMES each crop's short name is the old one's", wrong == nil, wrong)
    names[1] = "Zucchini"
    check("NAMES another language: worked out again", label("k1", "EN") == "Broc" and label("k1", "FR") == "Zuc", label("k1", "FR"))
end

-- ===========================================================================
section("READS")
-- ===========================================================================
do
    newZeD()
    -- the fuel in reach
    local src, walks = read(Z .. "ObjectCardFire.lua"), 0
    local ids = 0
    local function thing() ids = ids + 1; local id = ids * 7919; return { getID = function() return id end } end
    local bags = { { thing(), thing(), thing() }, { thing() } }
    ISInventoryPaneContextMenu = { getContainers = function()
        local t = {}
        for i, b in ipairs(bags) do t[i] = { getItems = function() return L(b) end } end
        return L(t)
    end }
    ISCampingMenu = { getNearbyFuelInfo = function() walks = walks + 1; return { walks } end }
    local info = load(cut(src, "local FUEL_MS, FUEL_MAX_MS", "-- Vanilla's getNearbyFuelInfo walks") .. fn(src, "local function fuelInfo(t, player, fuel)") .. "\nreturn fuelInfo")
    local sq = {}
    local p, t = { getCurrentSquare = function() return sq end }, {}
    local i1 = info(t, p)
    for _ = 1, 5 do NOW = NOW + 1000; info(t, p) end
    check("FUEL five seconds of the same crates: one walk", walks == 1 and info(t, p) == i1, walks)
    NOW = NOW + 3000; info(t, p)
    check("FUEL after six at most: walked again", walks == 2)
    bags[2][2] = thing()
    NOW = NOW + 1501; info(t, p)
    check("FUEL a thing in: at the old beat", walks == 3)
    bags[2][3] = table.remove(bags[1])
    NOW = NOW + 1501; info(t, p)
    check("FUEL a thing from one crate to another: at the old beat", walks == 4)
    sq = {}; info(t, p)
    check("FUEL another square: at once", walks == 5)
    t._fuelAt = nil; info(t, p)
    check("FUEL after a press on the card: at once", walks == 6)
    table.remove(bags[2], 1); bags[2][3] = thing()
    NOW = NOW + 1501; info(t, p)
    check("FUEL one thing swapped for another in the same crate: at the old beat", walks == 7, walks)
    info(t, p, 100); NOW = NOW + 1501; info(t, p, 95)
    check("FUEL the fire burns down: not walked again", walks == 7, walks)
    info(t, p, 140); NOW = NOW + 1501; info(t, p, 139)
    check("FUEL the fire was fed (one use of a thing that stays): at the old beat", walks == 8, walks)
    NOW = NOW + 1501; info(t, p, 138)
    check("FUEL and once", walks == 8, walks)

    -- the recipe preview's own item
    src = read(Z .. "ObjectCardPreview.lua")
    local made = 0
    instanceItem = function(ft) made = made + 1; if ft == "bad" then error("no such") end return { getTex = function() return "tex " .. ft end, getActualWeight = function() return 2 end } end
    ZeD.itemFacts = function(it) return { { label = "a", value = it.getTex() } }, {}, "Food" end
    local prev = load("local call, factsOf = ...\nlocal MADE_MS = " .. src:match("local MADE_MS = (%d+)") .. "\nreturn function(t, types, e)\nlocal d = {}\n"
        .. cut(src, "    local now = getTimestampMs()\n    local m = t._made", "    -- the item of yours the recipe would change") .. "\nreturn d, item end",
        function(o, m) return o[m] and o[m](o) end, ZeD.itemFacts)
    t = {}
    local d1, it1 = prev(t, { "Base.Axe" }, {})
    for _ = 1, 15 do NOW = NOW + 250; prev(t, { "Base.Axe" }, {}) end
    local d2, it2 = prev(t, { "Base.Axe" }, {})
    check("PREVIEW sixteen refreshes make one item", made == 1 and it1 == it2 and d2.facts == d1.facts and d2.tex == "tex Base.Axe" and d2.weight == 2, made)
    check("PREVIEW another output: at once", prev(t, { "Base.Saw" }, {}).tex == "tex Base.Saw" and made == 2)
    NOW = NOW + 5001; prev(t, { "Base.Saw" }, {})
    check("PREVIEW five seconds on: made again", made == 3)
    local d3, it3 = prev(t, { "bad" }, { iconTex = "row" })
    check("PREVIEW one that cannot be made: the row's own icon, no facts", it3 == nil and d3.tex == "row" and d3.facts == nil)

    -- the trough's two lists
    src = read(Z .. "ObjectCardTrough.lua")
    local bagWalks = 0
    local items = {}
    for i = 1, 24 do
        items[i] = { i = i, isEquipped = function() return i % 5 == 0 end, getFluidContainer = function()
            if i % 3 == 0 then return { isEmpty = function() return i % 2 == 0 end, i = i } end end }
    end
    local inv = { getAllEvalRecurse = function(_, f)
        bagWalks = bagWalks + 1
        local l = {}
        for _, it in ipairs(items) do if f(it) then l[#l + 1] = it end end
        return L(l)
    end }
    FluidContainer = { CanTransfer = function(a) if a.i == 21 then error("java") end return a.i ~= 9 end }
    local two = load("return function(player, o, cont, fc, d)\n" .. cut(src, "    local feed, pour = {}, {}", "    d.feedRows = group(feed)") .. "\nreturn feed, pour end")
    local o = { isItemAllowedInContainer = function(_, _, it) if it.i == 7 then error("java") end return it.i % 2 == 1 end }
    local function ids(l) local s = {}; for i, it in ipairs(l) do s[i] = it.i end; return table.concat(s, " ") end
    local f1, w1 = two({ getInventory = function() return inv end }, o, {}, {}, { hasFood = false })
    check("TROUGH one walk finds both, in the bags' order", bagWalks == 1 and ids(f1) == "1 3 9 11 13 17 19 21 23" and ids(w1) == "3 15", ids(f1) .. " | " .. ids(w1))
    f1, w1 = two({ getInventory = function() return inv end }, o, {}, {}, { hasFood = true })
    check("TROUGH with feed in it no water is offered", #f1 == 9 and #w1 == 0)
    bagWalks = 0
    two({ getInventory = function() return inv end }, o, nil, nil, {})
    check("TROUGH with neither the bags are not walked", bagWalks == 0)
end

-- ===========================================================================
section("STATION")
-- ===========================================================================
do
    newZeD()
    dofile(Z .. "ZeD_Refresh.lua")
    local call = function(o, m, ...) if o == nil or not o[m] then return nil end local ok, r = pcall(o[m], o, ...); if ok then return r end end
    local src = read(Z .. "StationAppliance.lua")
    local reads, items = 0, { 1, 2 }
    MINUTE_NOW = 10
    local kept = load("local call, contents = ...\nlocal ROWS_MS = 250\n" .. fn(src, "local function keptContents(st, r)") .. "\nreturn keptContents",
        call, function() reads = reads + 1; return { reads } end)
    local st = { obj = { getContainer = function() return { getItems = function() return L(items) end } end } }
    local r = { active = false, powered = true }
    local l1 = kept(st, r)
    for _ = 1, 10 do NOW = NOW + 8; kept(st, r) end
    check("STOVE ten frames read the food once", reads == 1 and kept(st, r) == l1, reads)
    MINUTE_NOW = 11; kept(st, r)
    check("STOVE the game minute turns: at once (CookClock samples)", reads == 2)
    r = { active = true, powered = true }; kept(st, r)
    check("STOVE switched on: at once", reads == 3)
    r = { active = true, powered = false }; kept(st, r)
    check("STOVE the power goes: at once", reads == 4)
    items[3] = 3; kept(st, r)
    check("STOVE a thing goes in: at once", reads == 5)
    st._rows = nil; kept(st, r)
    check("STOVE after a press: at once", reads == 6)
    NOW = NOW + 260; kept(st, r)
    check("STOVE a quarter of a second on: read again", reads == 7)
    for _, f in ipairs({ "press", "turn", "toggle" }) do
        check("STOVE SA." .. f .. " drops the rows", src:find("function SA%." .. f .. "%([^\n]*%)\n    st%._rows = nil\n") ~= nil)
    end

    for _, w in ipairs({ { "StationGeneral.lua", "_gdDirty" }, { "StationMachine.lua", "_mdDirty" } }) do
        local s, g = read(Z .. w[1]), 0
        local data, dirty = load("local gather = ...\nlocal REFRESH_MS = 330\n" .. fn(s, "local function data(st, player)") .. s:match("(local function dirty%(st%)[^\n]*\n)") .. "\nreturn data, dirty",
            function() g = g + 1; return { g } end)
        local st2 = {}
        for _ = 1, 144 do NOW = NOW + 1000 / 144; data(st2, {}) end
        check("BENCH " .. w[1] .. ": 3 or 4 looks a second at 144 FPS", g >= 3 and g <= 5, g)
        local g0 = g
        dirty(st2); data(st2, {})
        check("BENCH " .. w[1] .. ": an action shows on the next frame", g == g0 + 1)
        data(st2, {})
        check("BENCH " .. w[1] .. ": once", g == g0 + 1)
    end

    -- the scan
    local SQ, grid = {}, 0
    local seed = 11
    local function rnd(n) seed = (seed * 75 + 74) % 65537; return seed % n end
    local function world()
        for y = 80, 120 do for x = 80, 120 do
            local objs = {}
            for i = 1, 4 do
                local o = { getSprite = function() return { getName = function() return "s" .. i end } end, hasComponents = function() return false end,
                    getComponent = function() return nil end }
                objs[i] = o
            end
            local sq = { getX = function() return x end, getY = function() return y end, getZ = function() return 0 end, getObjects = function() return L(objs) end }
            if rnd(9) == 0 then
                local b = { hasComponents = function() return true end, getComponent = function(_, t) return t == "CraftBench" and {} or nil end,
                    getEntityDisplayName = function() return "Bench " .. rnd(5) end, getSprite = function() return { getName = function() return "b" end } end,
                    getSquare = function() return sq end }
                objs[#objs + 1] = b
            elseif rnd(12) == 0 then
                objs[#objs + 1] = { _class = "IsoStove", isMicrowave = function() return x % 2 == 0 end, getSquare = function() return sq end,
                    getSprite = function() return { getName = function() return "o" end } end }
            end
            SQ[x .. "," .. y] = sq
        end end
    end
    world()
    getCell = function() return { getGridSquare = function(_, x, y) grid = grid + 1; return SQ[x .. "," .. y] end } end
    ComponentType = { CraftBench = "CraftBench", DryingCraftLogic = "Dry", CraftLogic = "Craft" }
    ISEntityUI = nil
    local at = "100,100"
    local p = { getPlayerNum = function() return 0 end, getCurrentSquare = function() return SQ[at] end,
        getX = function() return tonumber(at:match("^%d+")) + 0.5 end, getY = function() return tonumber(at:match("%d+$")) + 0.5 end }
    local function station(dir) ZeD.Stations = nil; dofile(dir .. "Stations.lua"); return ZeD.Stations end
    local function say(l) local s = {}; for i, e in ipairs(l) do s[i] = e.key .. "=" .. e.kind .. "/" .. #e.squares .. string.format("/%.3f", e.dist) end; table.sort(s); return table.concat(s, " ") end
    local ST = station(Z)
    grid = 0
    local first = ST.nearby(p)
    check("SCAN the first is whole", grid == 81 and #first > 3 and say(first) == say(ST.scan(p)), grid .. " " .. #first)
    first[1].recipeSet = { marked = true }
    first[1].icon = "icon"
    local frame = 0
    local function draw(asks)   -- one frame: the clock's stamp, then every row that asks
        frame = frame + 1
        NOW = NOW + 8
        ZeD._nowMs = NOW
        grid = 0
        local l
        STEP = 0.3   -- (a column's nine squares: a third of a ms)
        for _ = 1, asks or 5 do l = ST.nearby(p) end
        STEP = 0
        return l, grid
    end
    local most, spreadN, l = 0, 0, first
    for _ = 1, 125 do draw() end
    for i = 1, 200 do
        local g
        l, g = draw()
        if g > most then most = g end
        if g > 0 then spreadN = spreadN + 1 end
        if l ~= first and i > 130 then break end
    end
    check("SCAN the later ones a few columns a frame, however many rows ask", most <= 45 and most > 0, most)
    check("SCAN they land on the whole scan's stations", say(l) == say(ST.scan(p)))
    local carried = false
    for _, e in ipairs(l) do if e.key == first[1].key then carried = e.recipeSet == first[1].recipeSet and e.icon == "icon" end end
    check("SCAN a station's recipes and icon go over", carried)
    at = "104,103"
    for _ = 1, 60 do l = draw() end
    check("SCAN a new square: the new surroundings, inside half a second", say(l) == say(ST.scan(p)))
    grid = 0
    check("SCAN forced: whole and at once", say(ST.nearby(p, true)) == say(ST.scan(p)) and grid == 162)
    NOW = NOW + 9000; ZeD._nowMs = NOW
    at = "96,97"
    grid = 0
    STEP = 0.3
    l = ST.nearby(p)
    STEP = 0
    check("SCAN asked again after a while (the window was shut): whole, no old list", grid == 81 and say(l) == say(ST.scan(p)))
    if OLD then
        local mine = say(ST.scan(p))
        check("SCAN the old scan finds the same", say(station(OLD).scan(p)) == mine)
    end
end

require = realRequire
print("speed_animals_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
