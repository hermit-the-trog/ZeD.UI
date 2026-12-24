-- ZeDUI/tools/qa/world_refresh_sim.lua  (Nov 8 2026, Build): the performance review's World window items, with no game
-- running (ZeDUI/qa/REVIEW_PERF_20261107.md, 5, 12 and 14) and two code flags in the same files.
--   CLOCK    the World window's container list, radios and vehicles by the clock (ZeD_WorldWindow.lua, the strip's
--            refresh) against the 30-frame rule it replaced: the same list, selection, columns, view and radio index
--            after a refresh (random lists); a refresh at once (WREF.soonMs) on a new square or OnContainerUpdate,
--            _containerTimer = 30 still a refresh on the next frame and 0 on the frame of one; calls in 10 s at 60,
--            144 and 240 fps, standing and walking, with the Radio or Vehicle tab open or not; how late a radio's tab
--            can show after a step next to it
--   TURN     (QA's F19, Dec 24 2026) he turns on the spot from one crate to another, at every moment of the read's clock and
--            for turns of every length, with the window's own pick (_pickShown): the crate he faces shows once the turn is
--            over; his own pick in the middle of it stays; a move's own turn and open columns leave the list as it is.
--            Short moves (17 to 150 ms) out of the second container on a square and into one not on show, and work over
--            within one tick (a nail, a door, a stove), through the action bar's real hook
--   CHAR     the Character window's container timer by the clock: the same counts at 60 fps, fewer above, 30 still
--            a refresh on the next frame
--   STOPS    the tab's stops (content._tabStopsRefresh in both windows): the moved block is the old one word for word
--            (given the old file); with the mouse in use they wait, and a controller press, a landing (focusByIdSoon)
--            or a named target (card jump, breadcrumb, vehicle target) sees the same stops and the same focus as
--            rebuilding them every frame did; builder calls counted
--   GONE     (code flag 1) the World window's two item-gone checks keep their own counts: the mouse's check closes
--            the card within 10 frames, the controller's still does with the pad
--   (RADIO, code flag 2, the drawn chassis' click rects, went with the chassis, Nov 13 2026)
--   LOCK     (bug flag) the strip's hold-A on a locked container opens its lock card, not the container
-- What it can't show: the game's own timing (OnContainerUpdate's rate, the frame pacing), or how it feels in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/world_refresh_sim.lua [old ZeD_WorldWindow.lua] [old ZeD_CharacterWindow.lua]
--   (with the old files, e.g. from git show 7f17686e:..., the 30-frame blocks are cut from them, not the copies below)
-- It prints FAIL lines, the numbers, and a last line "world_refresh_sim: N checks, M failed"; exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]world_refresh_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
-- the text from `from` up to (not with) `to`; nil when either is missing
local function cutTo(src, from, to)
    local a = src and string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a + #from, true)
    if not b then return nil end
    return string.sub(src, a, b - 1)
end
local function compile(name, prelude, body)
    local chunk, err = loadstring(prelude .. "\n" .. (body or "") .. "\nend")
    check(name .. " compiles", chunk ~= nil, err)
    return chunk
end

local WW = readFile(Z .. "ZeD_WorldWindow.lua")
local CW = readFile(Z .. "ZeD_CharacterWindow.lua")
local FM = readFile(Z .. "Input/FocusManager.lua")
local OLD_WW = arg and arg[1] and readFile(arg[1]) or nil
local OLD_CW = arg and arg[2] and readFile(arg[2]) or nil

-- The 30-frame rules as they were on main at 7f17686e (used when the old files are not given)
local OLD_WORLD_BLOCK = [[
    -- Periodic container refresh (~every 30 frames)
    win._containerTimer = (win._containerTimer or 0) + 1
    if win._containerTimer >= 30 then
        win._containerTimer = 0
        local oldContainers = win._containers
        win._containers = buildWorldContainers(win._playerObj)
]]   -- (the rest of the block is the same text as today's, from the active container's remap on: appended below)
local OLD_CHAR_HEAD = [[
    win._containerTimer = (win._containerTimer or 0) + 1
    if win._containerTimer >= 30 then
        win._containerTimer = 0
]]

-- ---------------------------------------------------------------------------
-- The world: squares, containers, radios, vehicles; the clock
-- ---------------------------------------------------------------------------
local clock = { ms = 1700000000000 }
local function getTimestampMs() return clock.ms end
local calls = { build = 0, radios = 0, vehicles = 0 }
local INV = {}
local function inv(name) INV[name] = INV[name] or { name = name }; return INV[name] end
local world = { lists = {}, radios = {}, bump = 0 }
local function sqObj(x, y) return { key = x .. "," .. y } end
local SQ = {}
local function square(x, y) local k = x .. "," .. y; SQ[k] = SQ[k] or sqObj(x, y); return SQ[k] end
local player = { sq = square(0, 0) }
function player:getCurrentSquare() return self.sq end
-- (KISS #13: the refresh reads his direction for the faced-container rule and whether he is busy; the stub picks
-- what the old rule did, the Floor when the selection is gone and nothing on a turn, so old and new compare as before)
function player:getDir() return "N" end
function player:shouldBeTurning() return false end
ZeD_WorldWindow = { _pickShown = function(win, p, faceOnly) if faceOnly then return nil end return #win._containers end }
local function truth()
    local key = player.sq.key
    local base = world.lists[key] or { "crate", "shelf" }
    local out = {}
    for _, n in ipairs(base) do out[#out + 1] = { inventory = inv(n), isFloor = false, name = n } end
    if world.bump % 2 == 1 then out[#out + 1] = { inventory = inv("bag" .. world.bump), isFloor = false } end
    out[#out + 1] = { inventory = inv("floor"), isFloor = true }
    return out
end
local function buildWorldContainers(p)
    calls.build = calls.build + 1
    return truth()
end
local ZeD = {
    NearbyLoot = { on = function() return false end },   -- (Dec 8 2026: Nearby loot off, Columns)
    RadioTab = { buildWorldRadios = function(p)
        calls.radios = calls.radios + 1
        local out = {}
        for _, r in ipairs(world.radios[p.sq.key] or {}) do out[#out + 1] = { cacheKey = r } end
        return out
    end },
    MechanicsTab = { refresh = function(win)
        calls.vehicles = calls.vehicles + 1
        win._mech = { vehicles = {} }
    end },
}
local WREF = { ms = 500, soonMs = 200, sideMs = 1000, phaseMs = 250 }
do
    local w = WW and string.match(WW, "local WREF = (%b{})")
    check("CLOCK: WREF found in the World window", w ~= nil)
    if w then
        local f = loadstring("return " .. w)
        if f then WREF = f() end
    end
end

-- ---------------------------------------------------------------------------
section("CLOCK: the World window's container list")
-- ---------------------------------------------------------------------------
-- (Dec 22 2026: the block is a function of its own, _refreshContainers, and the radios and vehicles are another,
-- _refreshSides, run the frame after the list's read; at once when the read was asked for)
local NEW_W = WW and cutTo(WW, "    local nowMs = getTimestampMs()\n", "\nend\n\nlocal function drawWorldContainerStrip(")
local SIDES = WW and cutTo(WW, "function ZeD_WorldWindow._refreshSides(", "\n-- The World window's container read, asked by the strip")
check("CLOCK: today's block found", NEW_W ~= nil and SIDES ~= nil)
local tail = NEW_W and (cutTo(NEW_W, "        -- Remap _activeContainer by inventory identity", "        -- (the radios, the vehicles and the strip's stops")
    or cutTo(NEW_W, "        -- Remap _activeContainer by inventory identity", "        -- S115: refresh world radios"))
check("CLOCK: the remap is in today's block", tail ~= nil)
local OLD_W
if OLD_WW then
    OLD_W = cutTo(OLD_WW, "    -- Periodic container refresh (~every 30 frames)", "\n    local containers = win._containers")
    check("CLOCK: the old block found in the old file", OLD_W ~= nil)
    check("CLOCK: the remap is the old text word for word", OLD_W ~= nil and tail ~= nil and string.find(OLD_W, tail, 1, true) ~= nil)
else
    OLD_W = OLD_WORLD_BLOCK .. "\n" .. (tail or "") .. [[
        win._radios = ZeD.RadioTab.buildWorldRadios(win._playerObj)
        if ZeD.MechanicsTab and ZeD.MechanicsTab.refresh then pcall(ZeD.MechanicsTab.refresh, win) end
        if #win._radios == 0 then
            win._radioIdx = 1
        elseif win._radioIdx > #win._radios then
            win._radioIdx = #win._radios
        end
        if win._radioWaveCache then
            local stillPresent = {}
            for _, entry in ipairs(win._radios) do
                if entry.cacheKey then stillPresent[entry.cacheKey] = true end
            end
            for k in pairs(win._radioWaveCache) do
                if not stillPresent[k] then win._radioWaveCache[k] = nil end
            end
        end
    end
]]
end
local PRE = "local buildWorldContainers, ZeD, WREF, getTimestampMs = ...\n" .. (SIDES or "") .. "\nreturn function(win, content)"
local newF = compile("CLOCK: today's block", PRE, NEW_W)
local oldF = compile("CLOCK: the old block", PRE, OLD_W)
newF = newF and newF(buildWorldContainers, ZeD, WREF, getTimestampMs)
oldF = oldF and oldF(buildWorldContainers, ZeD, WREF, getTimestampMs)

local function newWin()
    local list = truth()
    return { _playerObj = player, _containers = list, _activeContainer = #list, _containerTimer = 0,
             _radios = {}, _radioIdx = 1, _mcSelected = {},
             _containerAtMs = clock.ms, _containerDueMs = clock.ms + WREF.ms + WREF.phaseMs, _containerSq = player.sq,
             _sideScanAtMs = clock.ms, _sideScanSq = player.sq, _radioSq = player.sq }
end
local function snapshot(win, content)
    local t = { win._activeContainer, tostring(win._viewedContainer), tostring(win._mainVisible), win._radioIdx,
                content._inventory and content._inventory.name or "-", content._lastClickedItem and "c" or "-" }
    for _, i in ipairs(win._mcSelected or {}) do t[#t + 1] = "m" .. i end
    for _, c in ipairs(win._containers or {}) do t[#t + 1] = c.inventory.name end
    return table.concat(t, "|")
end

-- 1. the same result from a refresh: random lists before and after, random selection, columns and view
if newF and oldF then
    math.randomseed(8)
    local names = { "crate", "shelf", "fridge", "oven", "bag1", "bag3", "corpse", "trunk" }
    local same, n = 0, 400
    for trial = 1, n do
        local function randList()
            local l = {}
            for _, nm in ipairs(names) do if math.random() < 0.5 then l[#l + 1] = nm end end
            return l
        end
        local before, after = randList(), randList()
        world.lists[player.sq.key] = before
        world.bump = 0
        local function setup()
            local w = newWin()
            w._activeContainer = math.random(1, #w._containers)
            local mc = {}
            for i = 1, #w._containers - 1 do if math.random() < 0.3 then mc[#mc + 1] = i end end
            w._mcSelected = mc
            if math.random() < 0.3 then w._viewedContainer = math.random(1, #w._containers) end
            w._radioIdx = math.random(1, 3)
            local c = { _selectedItems = { x = true }, _lastClickedItem = "x" }
            return w, c
        end
        local seed = math.random(1, 1e6)
        math.randomseed(seed); local wo, co = setup()
        math.randomseed(seed); local wn, cn = setup()
        world.lists[player.sq.key] = after
        world.radios[player.sq.key] = (trial % 3 == 0) and { "a" } or nil
        wo._containerTimer = 29          -- the old rule: this frame is the 30th
        wn._containerTimer = 30          -- today's: a refresh asked for (the same body runs)
        oldF(wo, co); newF(wn, cn)
        if snapshot(wo, co) == snapshot(wn, cn) then same = same + 1 else
            if same == trial - 1 then print("  first difference: " .. snapshot(wo, co) .. "  vs  " .. snapshot(wn, cn)) end
        end
        check("CLOCK: the frame of a refresh is marked 0", wn._containerTimer == 0 and wo._containerTimer == 0)
    end
    check("CLOCK: the same list, selection, columns, view and radios after a refresh, " .. n .. " random lists", same == n, same .. "/" .. n)
    world.lists[player.sq.key] = nil
    world.radios[player.sq.key] = nil
end

-- 1b. a container that is locked to him now is left, as the game's page leaves it (312, QA Dec 10 2026)
if newF then
    world.lists[player.sq.key], world.bump = nil, 0
    local keep = truth
    local function lockedRead(p)
        local l = keep()
        l[1].locked = true
        return l
    end
    local lockF = compile("LOCK: today's block", PRE, NEW_W)(lockedRead, ZeD, WREF, getTimestampMs)
    local function go(set)
        local w = newWin()
        w._activeContainer, w._containerTimer = 1, 30
        set(w)
        local c = { _inventory = inv("crate"), _selectedItems = { x = true }, _lastClickedItem = "x" }
        lockF(w, c)
        return w, c
    end
    local w, c = go(function() end)
    check("LOCK: the list leaves the container he just locked", w._activeContainer ~= 1 and c._inventory ~= inv("crate"), c._inventory.name)
    check("LOCK: nothing stays picked in it", next(c._selectedItems) == nil and c._lastClickedItem == nil)
    w = go(function(x) x._mcSelected = { 1, 2 } end)
    check("LOCK: its column shuts, the other stays", #w._mcSelected == 1 and w._mcSelected[1] == 2, #w._mcSelected)
    w = go(function(x) x._viewedContainer = 1 end)
    check("LOCK: a list viewed from another tab leaves it", w._viewedContainer == nil)
    w = go(function(x) x._activeContainer = 2 end)
    check("LOCK: another container's list stays", w._activeContainer == 2)
end

-- 2. calls in 10 s, and how stale the list can get
local function run(fn, fps, opts)
    calls.build, calls.radios, calls.vehicles = 0, 0, 0
    world.bump = 0
    player.sq = square(0, 0)
    clock.ms = 1700000000000
    local win = newWin()
    win._activeTab = opts.tab
    local content = {}
    local frameMs = 1000 / fps
    local t, lastChange, maxLag, pendingSince = 0, 0, 0, nil
    local radioSeen, radioAt = nil, nil
    local refreshFrames, zeroFrames = 0, 0
    while t < 10000 do
        clock.ms = 1700000000000 + math.floor(t)
        -- the world moves: a step every opts.stepMs, a container change every 1.3 s (OnContainerUpdate)
        if opts.stepMs and math.floor(t / opts.stepMs) ~= math.floor((t - frameMs) / opts.stepMs) and t > 0 then
            local k = math.floor(t / opts.stepMs)
            player.sq = square(k, 0)
            if opts.radioAt and k == opts.radioAt then world.radios[player.sq.key] = { "r" .. k }; radioAt = t end
            pendingSince = pendingSince or t
        end
        if math.floor(t / 1300) ~= math.floor((t - frameMs) / 1300) and t > 0 then
            world.bump = world.bump + 1
            win._containersDirty = true            -- (the OnContainerUpdate handler)
            pendingSince = pendingSince or t
        end
        if opts.force and math.floor(t / 2700) ~= math.floor((t - frameMs) / 2700) and t > 0 then
            win._containerTimer = 30
            pendingSince = pendingSince or t
        end
        local before = calls.build
        fn(win, content)
        if calls.build > before then
            refreshFrames = refreshFrames + 1
            if pendingSince then maxLag = math.max(maxLag, t - pendingSince); pendingSince = nil end
        end
        if win._containerTimer == 0 then zeroFrames = zeroFrames + 1 end
        if radioAt and not radioSeen and win._radios and #win._radios > 0 then radioSeen = t - radioAt end
        t = t + frameMs
    end
    for k in pairs(world.radios) do world.radios[k] = nil end
    return { build = calls.build, radios = calls.radios, vehicles = calls.vehicles, lag = maxLag,
             radioLag = radioSeen, refresh = refreshFrames, zero = zeroFrames }
end

if newF and oldF then
    local rows = {}
    local cases = {
        { "standing, tabs shut", {} },
        { "walking (a step each 300 ms)", { stepMs = 300 } },
        { "walking, Radio tab open", { stepMs = 300, tab = "radio" } },
        { "standing, Vehicle tab open", { tab = "vehicle" } },
        { "standing, refresh asked for (30)", { force = true } },
    }
    for _, fps in ipairs({ 60, 144, 240 }) do
        for _, c in ipairs(cases) do
            local o = run(oldF, fps, c[2])
            local n = run(newF, fps, c[2])
            rows[#rows + 1] = string.format("  %3d fps  %-34s old list %3d radios %3d vehicles %3d | new list %3d radios %3d vehicles %3d | lag old %4d ms new %4d ms",
                fps, c[1], o.build, o.radios, o.vehicles, n.build, n.radios, n.vehicles, o.lag, n.lag)
            check("CLOCK: a refresh frame is marked 0, " .. fps .. " fps, " .. c[1], n.zero == n.refresh, n.zero .. " vs " .. n.refresh)
            check("CLOCK: never staler than the old rule at 60 fps (" .. fps .. " fps, " .. c[1] .. ")", n.lag <= 500 + 1000 / fps, n.lag)
            if not c[2].stepMs then
                check("CLOCK: no more list reads than the old rule at 60 fps standing (" .. fps .. " fps, " .. c[1] .. ")",
                    n.build <= 22 + (c[2].force and 4 or 0) + 8, n.build)
            end
            if c[2].tab == "radio" then check("CLOCK: radios with each list read while the Radio tab is open", n.radios == n.build or n.radios == n.build - 1) end
            if c[2].tab == "vehicle" then check("CLOCK: vehicles with each list read while the Vehicle tab is open", n.vehicles == n.build or n.vehicles == n.build - 1) end
            if not c[2].tab then
                check("CLOCK: vehicles no more than once a second standing, twice walking (" .. fps .. ", " .. c[1] .. ")",
                    n.vehicles <= (c[2].stepMs and 21 or 11) + (c[2].force and 4 or 0), n.vehicles)
                check("CLOCK: radios with the vehicles standing, with each new square walking (" .. fps .. ", " .. c[1] .. ")",
                    (c[2].stepMs and n.radios <= n.build) or (not c[2].stepMs and n.radios == n.vehicles), n.radios)
            end
            if fps > 60 and not c[2].stepMs and not c[2].tab then
                check("CLOCK: fewer list reads than before at " .. fps .. " fps (" .. c[1] .. ")", n.build < o.build, n.build .. " vs " .. o.build)
            end
        end
    end
    for _, r in ipairs(rows) do print(r) end
    -- a radio next to the new square: its tab shows (the list has it) no later than the old rule at 60 fps
    for _, fps in ipairs({ 60, 144 }) do
        local o = run(oldF, fps, { stepMs = 700, radioAt = 5 })
        local n = run(newF, fps, { stepMs = 700, radioAt = 5 })
        print(string.format("  %3d fps  a radio's tab shows after the step: old %s ms, new %s ms", fps, tostring(o.radioLag), tostring(n.radioLag)))
        check("CLOCK: the radio is found (" .. fps .. " fps)", n.radioLag ~= nil)
        check("CLOCK: the Radio tab shows no later than 500 ms after the step (" .. fps .. " fps)", (n.radioLag or 1e9) <= 500 + 1000 / fps, n.radioLag)
    end
end

-- 3. 30 still means the next frame; between refreshes the timer is never 30 by itself
if newF then
    clock.ms = 1700000000000
    player.sq = square(0, 0)
    local win = newWin()
    local content = {}
    calls.build = 0
    for _ = 1, 3 do newF(win, content) end
    check("CLOCK: no read in the first frames after opening (the phase)", calls.build == 0, calls.build)
    win._containerTimer = 30
    newF(win, content)
    check("CLOCK: _containerTimer = 30 reads the list on the next frame", calls.build == 1 and win._containerTimer == 0)
    for _ = 1, 100 do newF(win, content) end
    check("CLOCK: the timer never reaches 30 on its own", win._containerTimer == 1)
    -- a read by the clock leaves the radios and vehicles to the next frame
    clock.ms = clock.ms + 3000
    calls.build, calls.radios, calls.vehicles = 0, 0, 0
    newF(win, content)
    check("CLOCK: a read by the clock does the list alone", calls.build == 1 and calls.radios == 0 and calls.vehicles == 0)
    newF(win, content)
    check("CLOCK: the radios and vehicles the frame after", calls.build == 1 and calls.radios == 1 and calls.vehicles == 1)
    newF(win, content)
    check("CLOCK: and once", calls.build == 1 and calls.radios == 1 and calls.vehicles == 1)
    win._containerTimer = 30
    newF(win, content)
    check("CLOCK: a read asked for does all of it at once", calls.build == 2 and calls.radios == 2 and calls.vehicles == 2)
    -- (the frame after a read is a long one as often as not: the second between two vehicle reads is counted from the
    -- list's read, so a shorter frame next time never leaves them to the read after)
    math.randomseed(5)
    local at, gap = clock.ms, 0
    for _ = 1, 9000 do
        local b, v = calls.build, calls.vehicles
        newF(win, content)
        if calls.vehicles > v then gap = math.max(gap, clock.ms - at); at = clock.ms end
        clock.ms = clock.ms + ((calls.build > b) and 8 + math.random(0, 8) or 8 + math.random(0, 1))
    end
    check("CLOCK: the vehicles a second apart whatever the frames", gap <= 1050, gap)
    -- (frames longer than the read's own wait: the radios and vehicles are not put off for good)
    calls.build, calls.radios, calls.vehicles = 0, 0, 0
    for _ = 1, 6 do clock.ms = clock.ms + 1500; newF(win, content) end
    check("CLOCK: where every frame reads the list the radios and vehicles still come", calls.build == 6 and calls.radios >= 3 and calls.vehicles >= 3,
        calls.build .. " / " .. calls.radios .. " / " .. calls.vehicles)
end

-- ---------------------------------------------------------------------------
section("TURN: he turns on the spot from one crate to another")
-- ---------------------------------------------------------------------------
local PICK = WW and cutTo(WW, "function ZeD_WorldWindow._pickShown(", "\nend\n")
check("TURN: the window's own pick found", PICK ~= nil)
if newF and PICK then
    local stubPick = ZeD_WorldWindow._pickShown
    IsoDirections = { N = "N", NE = "NE", E = "E", SE = "SE", S = "S", SW = "SW", W = "W", NW = "NW" }
    getCell = function() return { getGridSquare = function(_, x, y) return square(x, y) end } end
    local P = "local ZeD = ...\n" .. PICK .. "\nend"
    assert(loadstring(P))(ZeD)
    -- as the game: his direction is the new one at once, his body follows (IsoPlayer:shouldBeTurning until it has)
    local he = { dir = "N", turnTo = 0, act = false, sq = square(0, 0) }
    function he:getCurrentSquare() return square(0, 0) end
    function he:getDir() return self.dir end
    function he:shouldBeTurning() return clock.ms < self.turnTo end
    function he:getVehicle() return nil end
    function he:getX() return 0.5 end
    he.getY, he.getZ = he.getX, function() return 0 end
    ISTimedActionQueue = { isPlayerDoingAction = function(p) return p.act end }
    local fridge = false     -- (true: a fridge with its freezer on the square to the east, in place of the crate)
    local function read()
        if fridge then
            return { { inventory = inv("north"), sq = square(0, -1) }, { inventory = inv("fridge"), sq = square(1, 0) },
                { inventory = inv("freezer"), sq = square(1, 0) }, { inventory = inv("south"), sq = square(0, 1) },
                { inventory = inv("floor"), isFloor = true } }
        end
        return { { inventory = inv("north"), sq = square(0, -1) }, { inventory = inv("east"), sq = square(1, 0) },
            { inventory = inv("south"), sq = square(0, 1) }, { inventory = inv("floor"), isFloor = true } }
    end
    local reads = 0
    local turnF = assert(loadstring(PRE .. "\n" .. NEW_W .. "\nend"))(function() reads = reads + 1; return read() end, ZeD, WREF, getTimestampMs)
    local away = nil         -- ({ from, to }: the window rolled up, so not drawn, for that span)
    -- at: when he turns, ms after a read; long: how long the turn takes; mid(w, c, t): what else happens, each frame
    local function go(at, long, set, mid, upTo)
        clock.ms = 1700000000000
        he.dir, he.turnTo, he.act = "N", 0, false
        local w = newWin()
        w._playerObj, w._containers, w._activeContainer, w._mainVisible = he, read(), 1, true
        w._containerSq, w._lookDir, w._containerDueMs = square(0, 0), "N", clock.ms + WREF.ms
        w._autoInv = inv("north")
        local c = { _selectedItems = {} }
        if set then set(w, c) end
        local t0, turned, shownAt = clock.ms, false, nil
        while clock.ms < t0 + (upTo or 3000) do
            local t = clock.ms - t0
            if not turned and t >= at then turned, he.dir, he.turnTo = true, "E", clock.ms + long end
            if mid then mid(w, c, t) end
            if not (away and t >= away[1] and t < away[2]) then turnF(w, c) end
            if turned and not shownAt and w._containers[w._activeContainer].inventory == inv("east") then shownAt = t end
            clock.ms = clock.ms + 7
        end
        return w._containers[w._activeContainer].inventory.name, shownAt, w, c
    end
    local n, stay, late, first = 0, 0, 0, nil
    for at = 0, 500, 10 do
        for _, long in ipairs({ 0, 60, 150, 300, 450, 700, 1100 }) do
            n = n + 1
            local on, when = go(at, long)
            if on ~= "east" then stay = stay + 1; first = first or ("turned " .. at .. " ms after a read, for " .. long .. " ms")
            elseif when > at + long + WREF.soonMs + 14 then late = late + 1 end
        end
    end
    check("TURN: whenever he turns, the crate he faces shows", stay == 0, stay .. " of " .. n .. ", first: " .. tostring(first))
    check("TURN: within a fifth of a second of the turn's end", late == 0, late)
    -- two turns, the second before the first is over: the last one counts
    local on = go(50, 400, nil, function(_, _, t) if t >= 300 and he.dir == "E" then he.dir, he.turnTo = "S", clock.ms + 400 end end)
    check("TURN: he turns on before the first turn is over: the last crate he faces shows", on == "south", on)
    -- and back again: it never left
    on = go(50, 400, nil, function(_, _, t) if t >= 300 and he.dir == "E" then he.dir, he.turnTo = "N", clock.ms + 400 end end)
    check("TURN: he turns back before it is over: the list never left", on == "north", on)
    -- his own pick in the middle of the turn, as the strip's press sets it (_autoInv = nil)
    -- (the first read of the turn comes up to 200 ms after it began, so the press comes before it and after it)
    for _, wait in ipairs({ 30, 60, 100, 150, 450 }) do
        local undone, m = 0, 0
        for at = 0, 500, 20 do for _, long in ipairs({ 300, 500, 700 }) do
            local pressed = nil
            local got = go(at, long, nil, function(w, _, t)
                if not pressed and t >= at + wait then pressed = true; w._activeContainer, w._autoInv, w._mainVisible = 3, nil, true end
            end)
            m = m + 1
            if got ~= "south" then undone = undone + 1 end
        end end
        check("TURN: a crate he presses " .. wait .. " ms after the turn began stays", undone == 0, undone .. " of " .. m)
    end
    -- he had picked the crate himself before: a turn moves on from it as from the window's pick
    on = go(50, 400, function(w) w._autoInv = nil end)
    check("TURN: from a crate he had picked himself too", on == "east", on)
    -- a move's own turn: the queue has the move, then it is over; the list stays under it
    local moved = 0
    for at = 0, 500, 20 do
        local got = go(at, 300, nil, function(_, _, t) he.act = t >= at and t < at + 900 end)
        if got ~= "north" then moved = moved + 1 end
    end
    check("TURN: a move's own turn leaves the list where it is", moved == 0, moved)
    -- a short move is over before the turn it made (a thing of 0.1 kg takes a tenth of a second, ISInventoryTransferAction:new).
    -- Out of the freezer, the second container on the square it turns him to; and into the east crate, not the one on show
    for _, act in ipairs({ 17, 50, 100, 150 }) do
        local m, left, jumped = 0, 0, 0
        for at = 0, 500, 10 do for _, long in ipairs({ 200, 300, 500, 700 }) do
            local function work(_, _, t) he.act = t >= at and t < at + act end
            m = m + 1
            fridge = true
            if go(at, long, function(x) x._activeContainer, x._autoInv = 3, nil end, work) ~= "freezer" then left = left + 1 end
            fridge = false
            if go(at, long, nil, work) ~= "north" then jumped = jumped + 1 end
        end end
        check("TURN: a move of " .. act .. " ms out of the freezer: the list stays on it, not the fridge", left == 0, left .. " of " .. m)
        check("TURN: a move of " .. act .. " ms into a crate not on show: the list stays where it is", jumped == 0, jumped .. " of " .. m)
    end
    -- work over within one tick (maxTime 0: ISInventoryTransferAction:new with a nail, ISOpenCloseDoor, a stove's switch):
    -- the game turns him, runs the action's perform and has the queue empty again before the window is drawn. The action
    -- bar's hook on that perform and the World window's side of it, both the real text
    local HOOK = cutTo(readFile(Z .. "ZeD_ActionBar.lua"), "if not AB._hooked then", "\nend\n")
    local DONE = cutTo(WW, "function ZeD_WorldWindow._workDone(", "\nend\n")
    check("TURN: the action bar's hook on the game's actions found", HOOK ~= nil)
    check("TURN: and the World window's side of it", DONE ~= nil)
    local base, getWin, winNow = ISBaseTimedAction, ZeD_WorldWindow.getWindow, {}
    ISBaseTimedAction = { create = function() end, perform = function(a) a.character.act = false end, stop = function() end }
    ZeD_WorldWindow.getWindow = function(pn) return winNow[pn] end
    if DONE then assert(loadstring("local WREF, getTimestampMs = ...\n" .. DONE .. "\nend"))(WREF, getTimestampMs) end
    assert(loadstring("local AB, ZeD, SELF_HIDDEN, NO_BUBBLE = ...\n" .. HOOK .. "\nend"))({ onEnded = function() end }, ZeD, {}, {})
    -- one tick's work at ms t0, turning him to dir (nil: work on his own things, no turn), his turn then long ms
    local function tick(t0, dir, long)
        local did = false
        return function(w, _, t)
            winNow[0] = w
            if did or t < t0 then return end
            did = true
            if dir and he.dir ~= dir then he.dir, he.turnTo = dir, clock.ms + (long or 300) end
            ISBaseTimedAction.perform({ character = he })
        end
    end
    local function both(a, b) return function(...) a(...); b(...) end end
    local function turnTo(t0, dir, long)
        local did = false
        return function(_, _, t) if not did and t >= t0 then did = true; he.dir, he.turnTo = dir, clock.ms + long end end
    end
    local function press(t0, i)
        local did = false
        return function(w, _, t) if not did and t >= t0 then did = true; w._activeContainer, w._autoInv, w._mainVisible = i, nil, true end end
    end
    local never = 99999
    local r = { nail = 0, door = 0, after = 0, on = 0, back = 0, own = 0, up = 0, n = 0 }
    local function count(k, bad) if bad then r[k] = r[k] + 1 end end
    for at = 0, 500, 10 do for _, long in ipairs({ 200, 300, 500, 700 }) do
        r.n = r.n + 1
        local function freezer(x) x._activeContainer, x._autoInv = 3, nil end
        fridge = true
        count("nail", go(never, 0, freezer, tick(at, "E", long)) ~= "freezer")
        count("after", go(never, 0, freezer, both(tick(at, "E", 200), turnTo(at + 300, "S", long))) ~= "south")
        -- (he turns to the fridge himself and takes the nail before that turn is over)
        count("own", go(at, math.max(long, 300), freezer, tick(at + 150, "E")) ~= "freezer")
        -- (a turn of his own is a new one after a pick in the middle of the last)
        count("on", go(never, 0, nil, both(turnTo(at, "S", 400), both(press(at + 100, 3), turnTo(at + 250, "E", long)))) ~= "fridge")
        fridge = false
        count("door", go(never, 0, nil, tick(at, "E", long)) ~= "north")
        -- (and after one there and back)
        count("on", go(at, 400, nil, both(press(at + 100, 1), both(turnTo(at + 200, "N", 100), turnTo(at + 300, "S", long)))) ~= "south")
        count("back", go(at, 100, nil, both(turnTo(at + 60, "N", 100), both(press(at + 100, 3), turnTo(at + 200, "E", long)))) ~= "east")
        -- rolled up while he turns and works, and down again: the crate he faces
        away = { at, at + 2000 }
        count("up", go(at + 500, long, nil, tick(at + 1500, nil), 4000) ~= "east")
        away = nil
    end end
    check("TURN: a nail out of the freezer: the list stays on it, not the fridge", r.nail == 0, r.nail .. " of " .. r.n)
    check("TURN: a nail taken in the middle of his own turn to the freezer: the list stays on it", r.own == 0, r.own .. " of " .. r.n)
    check("TURN: a door or a stove, done in one tick: the list stays where it is", r.door == 0, r.door .. " of " .. r.n)
    check("TURN: his own turn a moment after the nail: the crate he faces shows", r.after == 0, r.after .. " of " .. r.n)
    check("TURN: a turn after a pick made in the last one is a new one", r.on == 0, r.on .. " of " .. 2 * r.n)
    check("TURN: and one after there and back between two reads", r.back == 0, r.back .. " of " .. r.n)
    check("TURN: rolled up while he turned and worked: the crate he faces shows when it is down again", r.up == 0, r.up .. " of " .. r.n)
    -- two players on one screen: the other one's nail is not his
    local other, swapped = { dir = "S", getDir = function(p) return p.dir end }, 0
    for at = 0, 500, 20 do
        local did = false
        local w2 = { _playerObj = other, _containerDueMs = 1700000009000, _lookDir = "N", _frameDir = "N" }
        local got = go(at, 400, nil, function(w, _, t)
            winNow[0], winNow[1] = w, w2
            if not did and t >= at then did = true; ISBaseTimedAction.perform({ character = other }) end
        end)
        if got ~= "east" or w2._lookDir ~= "S" then swapped = swapped + 1 end
    end
    check("TURN: another player's work on the same screen takes nothing from his turn", swapped == 0, swapped)
    ISBaseTimedAction, ZeD_WorldWindow.getWindow, ZeD_WorldWindow._workDone = base, getWin, nil
    -- columns open: his own layout
    local _, _, w = go(50, 400, function(x) x._mcSelected = { 1, 3 } end)
    check("TURN: open columns stay", w._activeContainer == 1 and #w._mcSelected == 2 and w._lookDir == "E")
    -- One list on: the round box stays
    ZeD.NearbyLoot = { on = function() return true end, entry = function() return { inventory = inv("round"), isNearby = true } end }
    on, _, w = go(50, 400, function(x) x._containers[0] = ZeD.NearbyLoot.entry(); x._activeContainer = 0; x._autoInv = inv("round") end)
    check("TURN: One list on: everything in reach stays", w._activeContainer == 0, on)
    ZeD.NearbyLoot = { on = function() return false end }
    -- at rest again after it: as many reads as before he turned
    reads = 0
    go(50, 400, nil, function(_, _, t) if t < 1000 then reads = 0 end end, 11000)
    check("TURN: two reads a second again once it is over", reads <= 21, reads)
    ZeD_WorldWindow._pickShown, ISTimedActionQueue, IsoDirections, getCell = stubPick, nil, nil, nil
end

-- ---------------------------------------------------------------------------
section("CHAR: the Character window's container timer")
-- ---------------------------------------------------------------------------
-- (Dec 22 2026: a function of its own too, ZeD_CharacterWindow._refreshBags, so the strip can play its last draw back)
local NEW_C = CW and cutTo(CW, "    local nowMs = getTimestampMs()\n    if (win._containerTimer or 0) < 30", "\nend\n\n-- fresh: the caller read the bags already")
NEW_C = NEW_C and (NEW_C .. "\n")
check("CHAR: today's block found", NEW_C ~= nil)
local cTail = NEW_C and cutTo(NEW_C, "        remapCharContainers(", "\n    end\n") or ""
local OLD_C
if OLD_CW then
    OLD_C = cutTo(OLD_CW, "    win._containerTimer = (win._containerTimer or 0) + 1\n    if win._containerTimer >= 30 then", "\n    -- Build display order")
    check("CHAR: the old block found in the old file", OLD_C ~= nil)
    check("CHAR: what a refresh does is the old text word for word", OLD_C ~= nil and string.find(OLD_C, cTail, 1, true) ~= nil)
else
    OLD_C = OLD_CHAR_HEAD .. cTail .. "\n    end\n"
end
local remaps = 0
local CPRE = "local remapCharContainers, buildContainers, ZeD, getTimestampMs = ...\nreturn function(win, content)"
local function remap(win, content, o, n) remaps = remaps + 1; win._containers = n end
local function buildC() return {} end
local ZC = { RadioTab = { buildEquippedRadios = function() return {} end } }
local cNew = compile("CHAR: today's block", CPRE, NEW_C)
local cOld = compile("CHAR: the old block", CPRE, OLD_C)
cNew = cNew and cNew(remap, buildC, ZC, getTimestampMs)
cOld = cOld and cOld(remap, buildC, ZC, getTimestampMs)
if cNew and cOld then
    for _, fps in ipairs({ 60, 144, 240 }) do
        local counts = {}
        for which, f in pairs({ old = cOld, new = cNew }) do
            remaps = 0
            clock.ms = 1700000000000
            local win = { _containerTimer = 0, _containerDueMs = clock.ms + 500, _radios = {}, _radioIdx = 1 }
            local t, zero = 0, 0
            while t < 10000 do
                clock.ms = 1700000000000 + math.floor(t)
                local before = remaps
                f(win, {})
                if win._containerTimer == 0 then zero = zero + 1 end
                check("CHAR: 0 marks the frames of a refresh (" .. which .. ", " .. fps .. ")", (win._containerTimer == 0) == (remaps > before))
                t = t + 1000 / fps
            end
            counts[which] = remaps
        end
        print(string.format("  %3d fps  container reads in 10 s: old %3d, new %3d", fps, counts.old, counts.new))
        check("CHAR: about as many reads as the old rule at 60 fps, never more (" .. fps .. ")", counts.new <= 20 and counts.new >= 19, counts.new)
    end
    clock.ms = 1700000000000
    local win = { _containerTimer = 0, _containerDueMs = clock.ms + 500, _radios = {}, _radioIdx = 1 }
    remaps = 0
    cNew(win, {})
    win._containerTimer = 30
    cNew(win, {})
    check("CHAR: 30 reads the bags on the next frame", remaps == 1 and win._containerTimer == 0)
end

-- ---------------------------------------------------------------------------
section("STOPS: the tab's stops wait for the controller")
-- ---------------------------------------------------------------------------
-- FocusManager's own zone setters, its stopsMayWait / soonPending and _fresh, cut from its source
local Focus = {}
local FS = { cues = false, mode = "gamepad", soon = {} }
local fmParts = {}
for _, m in ipairs({ "local function _resolveZoneIdx(", "local function _clampIdx(", "function Focus.setRingZoneElements(",
                     "function Focus.setZoneFocusable(", "function Focus.soonPending(", "function Focus.stopsMayWait(",
                     "local function _fresh(" }) do
    local part = FM and cutTo(FM, m, "\nend\n")
    check("STOPS: FocusManager's " .. m .. " found", part ~= nil)
    fmParts[#fmParts + 1] = (part or "") .. "\nend\n"
end
local fmEnv = [[
local Focus, ZeD, FS = ...
local _focusSoon = FS.soon
local _cuesOn
local _st0 = { cues = false }
local function _pnOf() return 0 end
local function _zonePanel() return nil end
local function _fireCb(n, fn, w, a) local ok, e = pcall(fn, w, a); if not ok then print("cb " .. tostring(e)) end end
]]
local DET = { getMode = function() return FS.mode end }
local ZF = { Input = { Detector = DET, Focus = Focus } }
do
    -- the marks are FocusManager's local (_cuesOn before split-screen, player 1's record _st0 since): the sim
    -- keeps both in step with FS.cues through a setter, so the harness runs on either FocusManager
    local body = fmEnv .. table.concat(fmParts, "\n") .. "\nreturn _fresh, function(v) _cuesOn = v; _st0.cues = v end"
    local chunk, err = loadstring(body)
    check("STOPS: FocusManager's pieces compile", chunk ~= nil, err)
    if chunk then FS.fresh, FS.setCues = chunk(Focus, ZF, FS) end
end
local function setCues(v) FS.cues = v; if FS.setCues then FS.setCues(v) end end

-- the windows' tab stops, their refresh gate and their _focusFresh, cut from today's sources
local function windowParts(src, label)
    local trs = src and cutTo(src, "    content._tabStopsRefresh = function(self, Focus)\n", "\n    -- What the controller reads between frames")
    local fresh = src and cutTo(src, "    win._focusFresh = function(w)\n", "\n    -- The ")
    local gate = src and (cutTo(src, "        if Focus and win._focusRing then\n            if not (Focus.stopsMayWait", "\n        -- Per-frame refresh for ")
        or cutTo(src, "        if Focus and win._focusRing then\n            if not (Focus.stopsMayWait", "\n        -- S99 per-frame refresh for "))
    -- (the Character window asks once a frame, for the lists' stops as well: Dec 22 2026, speed_lists_sim.lua)
    local once = src and not gate and cutTo(src, "        if Focus and win._focusRing then\n            if not waits then", "\n        -- Per-frame refresh for ")
    if once then gate = "        local waits = Focus and Focus.stopsMayWait and Focus.stopsMayWait(win) or false\n" .. once end
    check("STOPS: " .. label .. " pieces found", trs ~= nil and fresh ~= nil and gate ~= nil)
    return trs, fresh, gate
end

local builds = 0
local function scenario(label, src, oldSrc, zoneName, builderName, tabs)
    local trs, fresh, gate = windowParts(src, label)
    if not (trs and fresh and gate) then return end
    if oldSrc then
        local body = string.match(trs, "^    content._tabStopsRefresh = function%(self, Focus%)\n(.*)\n    end\n?$")
        check("STOPS: " .. label .. ": the block is the old per-frame block word for word", body ~= nil and string.find(oldSrc, body, 1, true) ~= nil)
    end
    -- the builder: stops from the tab's state, the y with its scroll
    local S = { n = 12, scroll = 0, tab = tabs[1] }
    local function builder(win, content, tab)
        builds = builds + 1
        local els = {}
        for i = 1, S.n do
            els[i] = { id = tab .. ":" .. i, x = 0, y = i * 20 - S.scroll, w = 100, h = 18,
                       isBreadcrumb = (i == 1), craftKind = (i == S.n and "actBuild" or nil) }
        end
        return els
    end
    local PREP = "local win, content, ZeD, " .. builderName .. ", ZeD_WorldWindow, ZeD_CharacterWindow = ...\n"
    local mk = function()
        local w = { _activeTab = S.tab, _focusRing = { { zone = "inv", elements = { { id = "row" } }, focusable = true },
                                                       { zone = zoneName, elements = {}, focusable = false } },
                    _focusIdx = 2, _craftState = { scroll = { scrollPos = 0 } }, _buildState = {}, _journalSubTab = 1 }
        local c = {}
        local ZW = { _extTabs = {} }
        -- (the World window's snapshot test, Nov 12 2026: the real one, cut from the file)
        local sa = string.find(src, "function ZeD_WorldWindow._tabSnapAnimals(", 1, true)
        local sd = sa and string.find(src, "function ZeD_WorldWindow._tabSnapDirty(", sa, true)
        local _, se = nil, nil
        if sd then _, se = string.find(src, "\nend\n", sd, true) end
        if se then
            local cf = assert(loadstring("local ZeD_WorldWindow = ...\n" .. string.sub(src, sa, se)))
            cf(ZW)
        end
        local ZCW = { _extTabs = {}, extScrollKey = function() return nil end }
        local ZZ = { Input = { Focus = Focus, Detector = DET }, MechanicsTab = { focusTargetIndex = function(win, els)
            win._mechFocusTarget = nil; return 2 end }, IdentityTab = {} }
        local f1 = loadstring(PREP .. trs .. "\n    return content._tabStopsRefresh")
        local f2 = loadstring(PREP .. "local w0 = win\n" .. fresh .. "\n return win._focusFresh")
        local f3 = loadstring(PREP .. "return function(self, Focus)\n" .. gate .. "\nend")
        check("STOPS: " .. label .. " pieces compile", f1 and f2 and f3)
        if not (f1 and f2 and f3) then return nil end
        local tsr = f1(w, c, ZZ, builder, ZW, ZCW)
        c._tabStopsRefresh = tsr
        f2(w, c, ZZ, builder, ZW, ZCW)
        local gateF = f3(w, c, ZZ, builder, ZW, ZCW)
        return w, c, tsr, gateF
    end
    local wo, co, tsrO = mk()       -- the old way: the block every frame
    local wn, cn, _, gateN = mk()   -- today's: the gate
    if not wo then return end
    local function zone(w) return w._focusRing[2] end
    local function sig(w)
        local z = zone(w)
        local t = { tostring(z.focusable), tostring(z.focusedElementIdx), tostring(w._focusIdx) }
        for _, e in ipairs(z.elements or {}) do t[#t + 1] = e.id .. "@" .. e.y end
        return table.concat(t, " ")
    end
    local oldBuilds, newBuilds = 0, 0
    local function frame()
        wo._activeTab, wn._activeTab = S.tab, S.tab
        wo._craftState.scroll.scrollPos, wn._craftState.scroll.scrollPos = S.scroll, S.scroll
        setCues(FS.cues)
        local b = builds
        tsrO(co, Focus)
        oldBuilds = oldBuilds + (builds - b)
        b = builds
        gateN(cn, Focus)
        newBuilds = newBuilds + (builds - b)
    end
    local function press()           -- a controller press: FocusManager brings the stops up to date first
        FS.fresh(wn)
        -- (the old window's were rebuilt on the last frame)
        local zo, zn = zone(wo), zone(wn)
        zo.focusedElementIdx = math.min((zo.focusedElementIdx or 1) + 1, #zo.elements)
        zn.focusedElementIdx = math.min((zn.focusedElementIdx or 1) + 1, #zn.elements)
    end
    -- the pad in use: the same every frame
    FS.mode = "gamepad"; setCues(true)
    for i = 1, 20 do frame(); if i == 5 then press() end end
    check("STOPS: " .. label .. ": with the pad, the same stops every frame", sig(wo) == sig(wn), sig(wo) .. " / " .. sig(wn))
    -- the mouse takes over: the stops wait while the tab scrolls, grows and switches
    FS.mode = "kbm"; setCues(false)
    local before = newBuilds
    for i = 1, 300 do
        if i % 7 == 0 then S.scroll = S.scroll + 3 end
        if i == 120 then S.n = 30 end
        if i == 200 then S.tab = tabs[2] end
        frame()
    end
    check("STOPS: " .. label .. ": no rebuilds while the mouse is in use", newBuilds == before, newBuilds - before)
    -- the first press of the pad, before any frame: the same stops and the same move
    press()
    check("STOPS: " .. label .. ": the first press sees the same stops and lands on the same one", sig(wo) == sig(wn), sig(wo) .. " / " .. sig(wn))
    FS.mode = "gamepad"; setCues(true)
    for _ = 1, 10 do S.scroll = S.scroll + 1; frame() end
    check("STOPS: " .. label .. ": then every frame the same", sig(wo) == sig(wn))
    -- mouse again; a landing waits (focusByIdSoon): rebuilt that frame as before
    FS.mode = "kbm"; setCues(false)
    for _ = 1, 30 do S.scroll = S.scroll + 2; frame() end
    FS.soon[1] = { w = wn }
    frame()
    check("STOPS: " .. label .. ": a waiting landing rebuilds the stops that frame", sig(wo) == sig(wn))
    FS.soon[1] = nil
    -- a target named for the next rebuild (World: card jump, breadcrumb, vehicle) is honored that frame
    if zoneName == "worldTabContent" then
        for _, t in ipairs({ { "_craftState", "craft" }, { "_animalsNavFocusTarget", "animals" }, { "_mechFocusTarget", "vehicle" } }) do
            for _ = 1, 20 do S.scroll = S.scroll + 1; frame() end
            S.tab = t[2]
            if t[1] == "_craftState" then
                wo._craftState._gpPendingCardJump, wn._craftState._gpPendingCardJump = true, true
            elseif t[1] == "_animalsNavFocusTarget" then
                wo._animalsNavFocusTarget, wn._animalsNavFocusTarget = "breadcrumb", "breadcrumb"
            else
                wo._mechFocusTarget, wn._mechFocusTarget = "card", "card"
            end
            frame()
            check("STOPS: " .. label .. ": " .. t[1] .. " lands on the same frame", sig(wo) == sig(wn), sig(wo) .. " / " .. sig(wn))
            local function left(w) if t[1] == "_craftState" then return tostring(w._craftState._gpPendingCardJump) end return tostring(w[t[1]]) end
            check("STOPS: " .. label .. ": " .. t[1] .. " is used up the same", left(wo) == left(wn), left(wo) .. " / " .. left(wn))
        end
    end
    -- the detector not sure yet ("unknown"): rebuilt every frame, as before
    FS.mode = "unknown"
    local b0 = newBuilds
    for _ = 1, 10 do frame() end
    check("STOPS: " .. label .. ": with no mode yet the stops rebuild every frame", newBuilds - b0 == 10)
    print(string.format("  %s: builder calls, old %d, new %d (330 mouse frames of 400)", label, oldBuilds, newBuilds))
end
scenario("World window", WW, OLD_WW, "worldTabContent", "_buildWorldPanelFocusables", { "craft", "build" })
scenario("Character window", CW, OLD_CW, "charTabContent", "_buildPanelFocusables", { "skills", "health" })

-- ---------------------------------------------------------------------------
section("GONE: the item card closes when its item is gone (code flag 1)")
-- ---------------------------------------------------------------------------
do
    local a = WW and cutTo(WW, "local function closeCardIfItemGone(win, content)", "\nend\n")
    local b = WW and cutTo(WW, "local function _closeCardIfItemGone(win)", "\nend\n")
    check("GONE: both checks found", a ~= nil and b ~= nil)
    if a and b then
        local chunk, err = loadstring("local ZeD = ...\n" .. a .. "\nend\n" .. b .. "\nend\nreturn closeCardIfItemGone, _closeCardIfItemGone")
        check("GONE: the checks compile", chunk ~= nil, err)
        local mode = "kbm"
        local Zg = { Input = { Detector = { getMode = function() return mode end } } }
        local mouseF, padF = chunk(Zg)
        for _, m in ipairs({ "kbm", "gamepad" }) do
            mode = m
            local closed = 0
            local gone = { getContainer = function() return nil end }
            local win = { _containers = {}, _drawerItem = gone }
            win._updateDrawer = function() closed = closed + 1; win._drawerItem = nil end
            local content = { _selectedItems = {}, _colStates = {} }
            win._mainContent = content
            for _ = 1, 10 do
                mouseF(win, content)        -- the content's prerender
                padF(win)                   -- then _focusRefresh, the same frame
            end
            check("GONE: with " .. m .. ", the card closes within 10 frames", closed == 1, closed)
            -- an item still there keeps its card
            closed = 0
            local crate = { getType = function() return "crate" end }
            local here = { getContainer = function() return crate end }
            win._drawerItem = here
            win._containers = { { inventory = crate } }
            for _ = 1, 30 do mouseF(win, content); padF(win) end
            check("GONE: with " .. m .. ", an item in a crate keeps its card", closed == 0, closed)
        end
    end
end

-- ---------------------------------------------------------------------------
section("LOCK: hold-A on a locked container in the strip (bug flag, Nov 8)")
-- ---------------------------------------------------------------------------
do
    local found, at = {}, 1
    local key = "            onHoldActivate = function(w, el)\n                local c = w._mainContent"
    while WW do
        local a = string.find(WW, key, at, true)
        if not a then break end
        local b = string.find(WW, "\n            end,\n", a, true)
        if not b then break end
        found[#found + 1] = string.sub(WW, a + 29, b + 16)   -- "function(w, el) ... end,"
        at = b + 1
    end
    check("LOCK: the strip's two hold-A handlers found", #found == 2, #found)
    for hi, body in ipairs(found) do
        body = string.gsub(body, ",%s*$", "")
        local toggles, cards = 0, 0
        local ZL = { ObjectCardLock = { openFor = function() cards = cards + 1 end } }
        local function mcToggle() toggles = toggles + 1 end
        local chunk, err = loadstring("local ZeD, mcToggleWorldContainer = ...\nreturn " .. body)
        check("LOCK: handler " .. hi .. " compiles", chunk ~= nil, err)
        if chunk then
            local h = chunk(ZL, mcToggle)
            for _, tab in ipairs({ "loot", "craft" }) do
                local w = { _mainContent = {}, _activeTab = tab, _activeContainer = 3, _playerObj = {},
                            _containers = { { locked = true, isoObject = {} }, { locked = false }, { isFloor = true } } }
                toggles, cards = 0, 0
                h(w, { containerIdx = 1 })
                check("LOCK: handler " .. hi .. ", " .. tab .. ": a locked container is not opened", toggles == 0 and w._activeContainer == 3)
                check("LOCK: handler " .. hi .. ", " .. tab .. ": its lock card opens instead", cards == 1)
                h(w, { containerIdx = 2 })
                check("LOCK: handler " .. hi .. ", " .. tab .. ": an unlocked one still opens",
                    (tab == "loot" and toggles == 1) or (tab ~= "loot" and w._activeContainer == 2))
            end
        end
    end
end

print(string.format("world_refresh_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
