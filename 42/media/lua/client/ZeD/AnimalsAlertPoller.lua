-- ZeD-UI/42/media/lua/client/ZeD/AnimalsAlertPoller.lua
-- ============================================================================
-- ALERT POLLER — client. An EveryOneMinute event hook that pre-computes:
--   1. Alert list (urgent conditions across all player animals)
--   2. Zone summaries (per-zone stats for overview)
--   3. Totals (species counts, production estimates)
--
-- Never poll during render. Render reads from CACHE only.
-- Force-refresh via refreshCache() on tab open.
--
-- The minute's count is a job in small steps (one zone, one animal), about a millisecond a tick, and the new
-- lists take the old ones' place all at once when it is whole: 100 animals are 2,500 to 3,000 guarded calls, and
-- a game minute is two and a half seconds, so in one go it was a slow frame that often, with the tab closed too.
-- refreshCache() runs the same steps to the end (Dec 22 2026).
-- ============================================================================

require "ZeD/AnimalsData"

ZeD = ZeD or {}
ZeD.AnimalsAlertPoller = ZeD.AnimalsAlertPoller or {}

local AP = ZeD.AnimalsAlertPoller
local AD = ZeD.AnimalsData

-- ============================================================================
-- CACHE
-- ============================================================================

local CACHE = {
    alerts        = {},     -- { { animal=, alertType=, severity= }, ... }
    zoneSummaries = {},     -- { [zone] = { name=, animals=, count=, food=, water=, roof=, maleWarnings= }, ... }
    zoneList      = {},     -- ordered list of zone refs for stable iteration
    totals        = {},     -- { speciesCounts={}, milkPerDay=, eggsPerDay=, totalAnimals= }
    allAnimals    = {},     -- flat list of all player animals (for roster)
    lastTick      = 0,
    ready         = false,
}

AP.CACHE = CACHE

-- One cache per local player (split view: each reads the animals around their own character). Player 1's is
-- CACHE above, made at load as before; players 2-4 get one the first time their tab asks.
local CACHES = { [0] = CACHE }
local function cacheOf(pn)
    pn = pn or 0
    local c = CACHES[pn]
    if not c then
        c = { alerts = {}, zoneSummaries = {}, zoneList = {}, totals = {}, allAnimals = {}, lastTick = 0, ready = false }
        CACHES[pn] = c
    end
    return c
end

-- ============================================================================
-- ZONE DISCOVERY — the cell's animals in reach, grouped by the zones the game
-- connects them to (getAnimalsConnected), getDZone() as the fallback
-- ============================================================================

-- (zones that touch or overlap are one to the game: its window shows the same animals for each, so each lists them)
local function put(job, zone, obj)
    local list, had = job.zoneMap[zone], job.inZone[zone]
    if not list then
        list, had = {}, {}
        job.zoneMap[zone], job.inZone[zone] = list, had
        table.insert(job.zoneList, zone)
    end
    if obj and not had[obj] then
        had[obj] = true
        job.placed[obj] = true
        table.insert(list, obj)
        -- (connected to the zone but past the scan's reach: the totals count it too, as the zone row does)
        if not job.seen[obj] then job.seen[obj] = true; table.insert(job.animals, obj) end
    end
end

-- The start of a count: the cell's animals in reach and the game's zones, both copied out of the game's lists in
-- one go (a list of the game's cannot be walked over several frames)
local function discoverStart(player)
    -- seen, placed: [animal] = true: in the list (no animal counts twice); given a zone. inZone: [zone] = { [animal] = true }
    -- live: [zone] = true for every zone the game still lists (nil: no list to check against) (QA B7-5)
    local job = { animals = {}, zoneMap = {}, zoneList = {}, seen = {}, placed = {}, inZone = {}, live = nil, zones = {}, firstOf = {} }

    local cell = getCell()
    if not cell then return job end

    -- The cell's own list of animals, not a walk over squares: the 151 x 151 walk took 25 to 30 ms on every
    -- in-game minute, animals or none, and was every slow frame at 4K.
    -- The same reach as that walk: the player's floor, within SCAN_RADIUS squares.
    local sq = player:getCurrentSquare()
    if not sq then return job end

    local SCAN_RADIUS = 75  -- covers most ranch setups
    local cx, cy, cz = sq:getX(), sq:getY(), sq:getZ()
    local ok, list = pcall(cell.getAnimals, cell)
    -- (the list is a LinkedList, slow by index: walked once with its iterator)
    local it = ok and list and list:iterator()
    while it and it:hasNext() do
        local obj = it:next()
        if obj and math.floor(obj:getZ()) == cz and math.abs(obj:getX() - cx) <= SCAN_RADIUS
                and math.abs(obj:getY() - cy) <= SCAN_RADIUS and not AD.isWild(obj) then
            table.insert(job.animals, obj)
            job.seen[obj] = true
        end
    end

    local allZonesJava = DesignationZoneAnimal and DesignationZoneAnimal.getAllZones and DesignationZoneAnimal.getAllZones()
    if allZonesJava then
        job.live = {}
        for i = 0, allZonesJava:size() - 1 do
            local zone = allZonesJava:get(i)
            if zone then
                job.live[zone] = true; job.zones[#job.zones + 1] = zone
                local okN, name = pcall(function() return zone:getName() end)
                if okN and name and not job.firstOf[name] then job.firstOf[name] = zone end   -- (summaryStep's keys)
            end
        end
    end
    return job
end

-- A bird inside a hutch is out of the world, so neither the cell's list nor the zone's has it, and the coop read 0 all
-- night. The game's zone window adds what is inside; the perches and the nest boxes are asked by number, as the hutch
-- card does (a bird sitting on her eggs is in the box and on no perch). (QA's hunt c01-B1, Dec 22 2026)
local function discoverHutches(job, zone)
    local list = zone:getHutchsConnected()
    for j = 0, list:size() - 1 do
        local h = list:get(j)
        for i = 0, h:getMaxAnimals() - 1 do
            local a = h:getAnimal(i)
            if a and not a:isDead() then put(job, zone, a) end   -- (a dead one lies there until it is taken out)
        end
        for i = 0, h:getMaxNestBox() do
            local a = h:getAnimalInNestBox(i)
            if a and not a:isDead() then put(job, zone, a) end
        end
    end
end

-- Every streamed zone, empty ones too, with the animals the game counts in it: the game's own zone window
-- counts zone:getAnimalsConnected(). An animal's getDZone() can stay empty long after it is placed (a
-- spawned hen still had none 200 ticks on), so it is only the fallback below.
local function discoverZone(job, zone)
    if not (zone.isStillStreamed and zone:isStillStreamed()) then return end
    put(job, zone, nil)
    local okC, conn = false, nil
    if zone.getAnimalsConnected then okC, conn = pcall(zone.getAnimalsConnected, zone) end
    if okC and conn then
        for j = 0, conn:size() - 1 do
            local obj = conn:get(j)
            if obj then put(job, zone, obj) end
        end
    end
    if zone.getHutchsConnected then pcall(discoverHutches, job, zone) end
end

-- the fallback: an animal in reach that no zone listed, by its own zone
local function discoverOwn(job, obj)
    if job.placed[obj] then return end
    local zone = obj.getDZone and obj:getDZone()
    -- (a removed zone can still be an animal's own until its next zone check: only a listed zone counts) (QA B7-5)
    if zone and (job.live == nil or job.live[zone]) then put(job, zone, obj) end
end

local function zoneBox(zone)
    return zone:getX(), zone:getY(), zone:getW(), zone:getH(), zone:getZ()
end

-- the last fallback: an animal no zone listed and with no zone of its own yet (a hen just placed in a pen)
-- goes to the streamed zone whose bounds hold its square, so the zone row counts what the totals count
local function discoverBox(job, obj)
    if job.placed[obj] then return end
    local ax, ay, az = math.floor(obj:getX()), math.floor(obj:getY()), math.floor(obj:getZ())
    for _, zone in ipairs(job.zoneList) do
        local okB, zx, zy, zw, zh, zz = pcall(zoneBox, zone)
        if okB and zx and zw and zh and (zz == nil or zz == az)
                and ax >= zx and ax < zx + zw and ay >= zy and ay < zy + zh then
            put(job, zone, obj)
            break
        end
    end
end

-- ============================================================================
-- ALERT COMPUTATION
-- ============================================================================

-- One animal's alerts, each in its severity's list: the page shows danger first, then warn, then info, and within
-- one the animals' own order. (Three lists, not table.sort: with only three keys its quicksort is at its slowest on
-- a hundred equal alerts, and it shuffled them, so rows could change places from one minute to the next.)
local function addAlert(by, animal, alertType, severity)
    local l = by[severity]
    l[#l + 1] = { animal = animal, alertType = alertType, severity = severity }
end

local function addAlerts(by, animal)
    -- The milk and wool alerts use the game's own menu tests (AD.hasMilk, AD.hasWool): an animal that
    -- can be milked or sheared in principle but has nothing to give is no alert. All milkable and the
    -- roster tags ask the same two functions, so the counts agree.
    if AD.hasMilk(animal) then
        if AD.isUdderUrgent(animal) then addAlert(by, animal, "udder_urgent", "danger")
        else addAlert(by, animal, "ready_milk", "info") end   -- Ready to milk (non-urgent)
    end
    -- Ready to shear
    if AD.hasWool(animal) then addAlert(by, animal, "ready_shear", "info") end
    -- Thirsty (> 80)
    if AD.getThirst(animal) > 80 then addAlert(by, animal, "thirsty", "warn") end
    -- Hungry (> 80)
    if AD.getHunger(animal) > 80 then addAlert(by, animal, "hungry", "warn") end
    -- Stressed (>= 80)
    if AD.getStress(animal) >= 80 then addAlert(by, animal, "stressed", "warn") end
    -- Lost mother (orphan)
    if AD.needsMother(animal) then addAlert(by, animal, "lost_mother", "danger") end
end

local function alertsOf(by)
    local out = {}
    for _, sev in ipairs({ "danger", "warn", "info" }) do
        for _, a in ipairs(by[sev]) do out[#out + 1] = a end
    end
    return out
end

-- ============================================================================
-- ZONE SUMMARY COMPUTATION
-- ============================================================================

local function computeZoneSummary(zone, animals)
    local summary = {
        zone     = zone,
        name     = "",
        count    = #animals,
        animals  = animals,
        food     = 0,       -- 0–100: feed in the zone's troughs against what they hold full
        water    = 0,       -- 0–100: water in the zone's troughs against their capacity
        roof     = 0,       -- 0–100 percentage of roofed squares
        maleWarnings = {},  -- list of species with male-on-male risk
        troughs  = {},      -- IsoFeedingTrough (the zone's, as vanilla's zone window sums them)
        hutches  = {},      -- IsoHutch
        feed     = 0,       -- feed amount summed
        waterL   = 0,       -- litres summed
        waterMax = 0,
    }

    -- Zone name
    if zone.getName then
        local ok, val = pcall(zone.getName, zone)
        summary.name = (ok and val) or "Unnamed Zone"
    end

    -- Troughs and hutches (DesignationZoneAnimal getTroughsConnected / getHutchsConnected)
    local function list(m)
        local out = {}
        if not zone[m] then return out end
        local ok, arr = pcall(zone[m], zone)
        if ok and arr then for i = 0, arr:size() - 1 do out[#out + 1] = arr:get(i) end end
        return out
    end
    summary.troughs = list("getTroughsConnected")
    summary.hutches = list("getHutchsConnected")
    local feed, feedMax = 0, 0
    for _, tr in ipairs(summary.troughs) do
        local ok1, f = pcall(tr.getCurrentFeedAmount, tr)
        local ok2, fm = pcall(tr.getMaxFeed, tr)
        local ok3, wl = pcall(tr.getWater, tr)
        local ok4, wm = pcall(tr.getMaxWater, tr)
        if ok1 and f then feed = feed + f end
        if ok2 and fm then feedMax = feedMax + fm end
        if ok3 and wl then summary.waterL = summary.waterL + wl end
        if ok4 and wm then summary.waterMax = summary.waterMax + wm end
    end
    summary.feed = feed
    if feedMax > 0 then summary.food = math.min(100, math.floor(feed / feedMax * 100)) end
    if summary.waterMax > 0 then summary.water = math.min(100, math.floor(summary.waterL / summary.waterMax * 100)) end

    -- Roof percentage: the game keeps the zone's roofed squares in a list, rebuilt every few seconds (the count
    -- its own zone window shows), so this is one size() a minute and no walk over the zone's squares. A new roof
    -- is added to that list on top of what it holds until the next rebuild, so it can pass the area for a moment.
    if zone.getRoofAreas and zone.getW and zone.getH then
        local ok, roofed, area = pcall(function() return zone:getRoofAreas():size(), zone:getW() * zone:getH() end)
        if ok and area > 0 then summary.roof = math.min(100, math.floor((roofed / area) * 100)) end
    end

    -- Male-on-male warnings: count adult males per species
    local maleCounts = {}  -- type → count of adult males that attack
    for _, animal in ipairs(animals) do
        if AD.attacksOtherMales(animal) and not AD.isFemale(animal) and not AD.isBaby(animal) then
            local atype = AD.getAnimalType(animal)
            maleCounts[atype] = (maleCounts[atype] or 0) + 1
        end
    end
    for atype, count in pairs(maleCounts) do
        if count >= 2 then
            table.insert(summary.maleWarnings, atype)
        end
    end

    return summary
end

-- ============================================================================
-- TOTALS COMPUTATION
-- ============================================================================

local function newTotals()
    return {
        totalAnimals  = 0,
        speciesCounts = {},  -- type → count
        milkPerDay    = 0,   -- rough estimate
        eggsPerDay    = 0,   -- rough estimate
    }
end

local function addTotals(totals, animal)
    totals.totalAnimals = totals.totalAnimals + 1
    local atype = AD.getAnimalType(animal)
    totals.speciesCounts[atype] = (totals.speciesCounts[atype] or 0) + 1

    -- Eggs estimate
    local eggs = AD.getEggsPerDay(animal)
    if eggs > 0 then
        totals.eggsPerDay = totals.eggsPerDay + eggs
    end

    -- Milk rough estimate: maxMilk is roughly the daily capacity
    local maxMilk = AD.getMaxMilk(animal)
    if maxMilk > 0 and AD.isFemale(animal) and not AD.isBaby(animal) then
        totals.milkPerDay = totals.milkPerDay + maxMilk
    end
end

-- ============================================================================
-- REFRESH — the whole cache rebuilt, in one go (refreshCache) or a little a tick (the minute's)
-- ============================================================================

-- Zone summaries: by name (stable across cache refreshes), and by the zone itself for the overview's rows. The
-- game names every ranch on the map "Ranch": a name two zones share is the first one's in the game's own list (near or
-- not, so walking off changes no key), and the next one's key is its name and its number (summary.key, never shown),
-- so its row opens its own page. (QA's hunt c01-B2, Dec 22 2026)
local function summaryStep(job, zone)
    local list = job.zoneMap[zone] or {}
    local summary = computeZoneSummary(zone, list)
    local key = summary.name or "?"
    job.summaryOf[zone] = summary
    local first = job.firstOf[key]
    if job.zoneSummaries[key] or (first and first ~= zone) then
        local ok, id = pcall(function() return zone:getId() end)
        key = key .. " #" .. tostring(ok and id or "")
        while job.zoneSummaries[key] do key = key .. "+" end
    end
    summary.key = key
    job.zoneSummaries[key] = summary
    for _, a in ipairs(list) do
        -- (in several zones: its own, else the first)
        if not job.zoneOf[a] or (a.getDZone and a:getDZone() == zone) then job.zoneOf[a] = key end
    end
end

local function countStep(job, animal)
    addAlerts(job.by, animal)
    addTotals(job.totals, animal)
end

-- the steps in order, and the list each goes through (a list may still grow while the ones before it run)
local STAGES = {
    { list = "zones",    run = discoverZone },
    { list = "animals",  run = discoverOwn },
    { list = "animals",  run = discoverBox },
    { list = "animals",  run = countStep },
    { list = "zoneList", run = summaryStep },
}

local function newJob(pn, player)
    local job = discoverStart(player)
    job.pn, job.stage, job.i = pn, 1, 0
    job.by, job.totals = { danger = {}, warn = {}, info = {} }, newTotals()
    job.zoneSummaries, job.summaryOf, job.zoneOf = {}, {}, {}
    return job
end

-- Runs the count until it is whole (true) or the clock passes `till` (nil: to the end)
local function runJob(job, till)
    while true do
        local st = STAGES[job.stage]
        if not st then return true end
        local list = job[st.list]
        if job.i >= #list then
            job.stage, job.i = job.stage + 1, 0
        else
            job.i = job.i + 1
            st.run(job, list[job.i])
            if till and getTimestampMs() >= till then return false end
        end
    end
end

-- The count is whole: its lists take the old ones' place together
local function finishJob(job)
    local CACHE = cacheOf(job.pn)
    CACHE.allAnimals = job.animals
    CACHE.zoneList   = job.zoneList
    CACHE.alerts     = alertsOf(job.by)
    CACHE.totals     = job.totals
    CACHE.zoneSummaries = job.zoneSummaries
    CACHE.summaryOf = job.summaryOf
    CACHE.zoneOf = job.zoneOf
    CACHE.lastTick = getTimestampMs() or 0
    CACHE.ready    = true
end

local JOB_MS = 1           -- how long the minute's count may take of one tick
local _jobs, _jobN = {}, 0  -- [pn] = the count under way or waiting for its turn (true: asked, not begun)

local _turn = 0             -- the first player looked at: the one after him whose count ended last

local function dropJob(pn)
    if _jobs[pn] then _jobs[pn] = nil; _jobN = _jobN - 1 end
end

--- Rebuild the whole cache now. The tab calls it on its first frame and after a zone is made, named or removed.
-- pn: whose (nil: the first player's). A count under way for that player is dropped: this one is newer.
function AP.refreshCache(pn)
    pn = pn or 0
    local player = getSpecificPlayer(pn)
    if not player then return end
    dropJob(pn)
    local job = newJob(pn, player)
    runJob(job, nil)
    finishJob(job)
end

-- One tick's share of one player's count; true when it is over
local function tickJob(pn, job)
    local player = getSpecificPlayer(pn)
    if not player then return true end
    if job == true then
        _jobs[pn] = newJob(pn, player)   -- (its own tick: the cell's list is walked whole)
        return false
    end
    if not runJob(job, getTimestampMs() + JOB_MS) then return false end
    finishJob(job)
    return true
end

local function onTick()
    if _jobN == 0 then return end
    -- (in turn: at fast forward the first player's next minute comes before the second's count has begun)
    for k = 0, 3 do
        local pn = _turn + k
        if pn > 3 then pn = pn - 4 end
        local job = _jobs[pn]
        if job then
            local ok, over = pcall(tickJob, pn, job)
            -- (one that failed is dropped too: the old lists stay, and the next minute counts again)
            if over or not ok then
                dropJob(pn)
                _turn = pn < 3 and pn + 1 or 0
            end
            if not ok and ZeD.logOnce then ZeD.logOnce("AnimalsAlertPoller", over) end
            return
        end
    end
end

-- ============================================================================
-- PUBLIC ACCESSORS
-- ============================================================================

-- pn on each: whose cache (nil: the first player's).
function AP.getAlerts(pn)       return cacheOf(pn).alerts end
function AP.getZoneList(pn)     return cacheOf(pn).zoneList end
function AP.getTotals(pn)       return cacheOf(pn).totals end
function AP.getAllAnimals(pn)    return cacheOf(pn).allAnimals end
function AP.isReady(pn)         return cacheOf(pn).ready end

--- Get zone summary by its key: the zone's name, or summary.key where two zones share one.
function AP.getZoneSummary(zoneName, pn)
    return cacheOf(pn).zoneSummaries[zoneName]
end

--- The summary of one zone the last refresh listed (getZoneList), whatever its name.
function AP.getSummaryOf(zone, pn)
    local c = cacheOf(pn)
    return c.summaryOf and c.summaryOf[zone] or nil
end

--- The key (getZoneSummary's) of the zone the last refresh put this animal in (the zone rows' own count), or nil.
function AP.getZoneNameOf(animal, pn)
    local c = cacheOf(pn)
    return c.zoneOf and c.zoneOf[animal] or nil
end

--- Get animals for a specific zone by name (from cache)
function AP.getAnimalsInZone(zoneName, pn)
    local summary = cacheOf(pn).zoneSummaries[zoneName]
    return summary and summary.animals or {}
end

-- ============================================================================
-- EVENT HOOK — EveryOneMinute
-- ============================================================================

-- (a count still under way goes on: at fast forward the minutes come faster than a big herd is counted)
local function askJob(pn)
    if not _jobs[pn] then _jobs[pn] = true; _jobN = _jobN + 1 end
end

local function onEveryOneMinute()
    if getSpecificPlayer(0) then askJob(0) end
    -- (split view: players 2-4 whose tab has asked; a player who left takes their cache with them)
    for pn = 1, 3 do
        if CACHES[pn] then
            if getSpecificPlayer(pn) then askJob(pn) else CACHES[pn] = nil; dropJob(pn) end
        end
    end
end

-- ============================================================================
-- LIFECYCLE
-- ============================================================================

local registered = false

function AP.start()
    if registered then return end
    Events.EveryOneMinute.Add(onEveryOneMinute)
    Events.OnTick.Add(onTick)
    registered = true
    -- Initial populate
    AP.refreshCache()
end

function AP.stop()
    if not registered then return end
    Events.EveryOneMinute.Remove(onEveryOneMinute)
    Events.OnTick.Remove(onTick)
    for pn = 0, 3 do dropJob(pn) end
    registered = false
end

-- Auto-start on game load
local function onGameStart()
    AP.start()
end

Events.OnGameStart.Add(onGameStart)
