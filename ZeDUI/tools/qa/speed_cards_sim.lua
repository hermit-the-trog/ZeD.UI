-- ZeDUI/tools/qa/speed_cards_sim.lua  (Dec 22 2026): the speed work on the item cards, the character's tabs, the
-- one list and the World window's container read (QA's hunt c06 to c43), with no game running. Each part checks three
-- things: the answer is the one the old code gave, nothing is worked out again while nothing changed, and each thing
-- the answer hangs on drops it. With the old tree given, the old code runs beside the new and the two are compared.
--   TIPS     mods' tooltip rows kept for three things a player (c10-S1)
--   PUTBACK  only what is on its way into the main inventory is remembered; old carried moves go (c38-S1, S2)
--   WORLD    the reach check's quarter second (c43-S2); the main list's place compared by its parts (c43-S4); the
--            strip's sort (the read itself, c43-S1, and the radios' own frame: world_refresh_sim.lua)
--   NEARBY   the rings' dots (c14-S2), the places' order and its compares, N.on and the sizes' sum (c14-S5)
--   METER    the bars' and tags' answers, each on a clock of its own
--   CARD     the side words and the care verbs' kind (c10-S2), what the item makes, the care verbs' ability
--   SKILLS   the name widths' key (c19-S4), the book catalog and the recipe index built behind the game's first frames
--   IDENTITY the narrow license's heights and the label width (c08-S4)
--   HOOKS    the cooking poll (c09-S4)
--   PINS     two players' pins (c37-S1)
--   EQUIP    the add-on sections' names (c06-S3), the belt rows' words (c06-S2)
--   HEALTH   the info block and its room (c08-S3)
-- What it can't show: the time any of it takes in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_cards_sim.lua [the old tree's root, with a last slash]
--   (no argument: ../base/ is read when it is there; the comparisons with the old code are left out when it is not)
-- It prints FAIL lines and a last line "speed_cards_sim: N checks, M failed"; exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_cards_sim%.lua$", "")
local DIR = "42/media/lua/client/ZeD/"
local OLDROOT = arg and arg[1] or (ROOT .. "../base/")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r", ""))
end
local function src(name) return assert(readFile(ROOT .. DIR .. name), name) end
local OLD = readFile(OLDROOT .. DIR .. "ItemMeter.lua") ~= nil
local function oldSrc(name)
    if not OLD then return nil end
    local s = readFile(OLDROOT .. DIR .. name)
    if s == src(name) then return nil end   -- (the same file: nothing to compare)
    return s
end
if not OLD then print("NOTE no old tree at " .. OLDROOT .. ": the comparisons with the old code are left out") end
-- the text from `from` up to (not with) `to`
local function between(s, from, to)
    local a = string.find(s, from, 1, true)
    assert(a, "not found: " .. from)
    local b = string.find(s, to, a + #from, true)
    assert(b, "no end: " .. to)
    return string.sub(s, a, b - 1)
end
-- a function from its first line to its own "end"
local function fn(s, from)
    local a = string.find(s, from, 1, true)
    assert(a, "not found: " .. from)
    local _, b = string.find(s, "\nend\n", a, true)
    return string.sub(s, a, b)
end
local function load(name, text, env)
    local f, err = loadstring(text, "=" .. name)
    assert(f, tostring(err))
    setmetatable(env, { __index = _G })
    setfenv(f, env)
    return f
end
local function arr(l) return { size = function() return #l end, get = function(_, i) return l[i + 1] end } end
local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end

local NOW = 1766400000000
local function clock() return NOW end
local MODORDER = (function()
    local s = readFile(ROOT .. DIR .. "ZeD_ModOrder.lua")
    local env = { O = {} }
    load("sort", between(s, "local function lessThan(a, b)", "\n-- ------"), env)()
    return { sort = env.O.sort }
end)()

-- ---------------------------------------------------------------------------
-- TIPS
-- ---------------------------------------------------------------------------
if readFile(ROOT .. DIR .. "ItemTipRows.lua") then   -- (1.2's file)
    local function build(s)
        local env = { getTimestampMs = clock, ZeD = {}, instanceof = function() return false end }
        local R = { took = 0, routes = function() return true end, _rowsOf = function(rec) return { rec } end, reads = 0 }
        R._read = function(item, player)
            R.reads = R.reads + 1
            NOW = NOW + R.took
            return true, item.name .. "/" .. (player and player:getPlayerNum() or 0) .. "/" .. item.v
        end
        env.R = R
        load("tips", "local BEAT_MS, BEAT_MAX, BEAT_MUL, TRIES, TRIES_ALL = 1000, 10000, 200, 2, 6\n"
            .. between(s, "local kept = {}", "-- The one text the game itself puts") .. "\n"
            .. fn(s, "local function readRows(item, player)") .. "\nROWS = readRows\n", env)()
        return R, env.ROWS
    end
    local function item(n) local i = { name = n, v = 1 }; function i:getFullType() return self.name end; return i end
    local function pl(n) return { getPlayerNum = function() return n end } end
    local R, rows = build(src("ItemTipRows.lua"))
    local a, b, c, d, p0, p1 = item("a"), item("b"), item("c"), item("d"), pl(0), pl(1)
    -- two cards, four models a second each, for ten seconds
    for _ = 1, 40 do rows(a, p0); rows(b, p0); NOW = NOW + 250 end
    check("TIPS two open cards read once a second each", R.reads >= 18 and R.reads <= 22, R.reads)
    local OS = oldSrc("ItemTipRows.lua")
    if OS then
        local Ro, ro = build(OS)
        for _ = 1, 40 do ro(a, p0); ro(b, p0); NOW = NOW + 250 end
        check("TIPS (the old way: on every model)", Ro.reads == 80, Ro.reads)
    end
    check("TIPS each thing's own rows", rows(a, p0)[1] == "a/0/1" and rows(b, p0)[1] == "b/0/1")
    R.reads = 0
    rows(a, p1)
    check("TIPS another player: his own reading", R.reads == 1 and rows(a, p1)[1] == "a/1/1" and rows(a, p0)[1] == "a/0/1", R.reads)
    NOW = NOW + 5000
    R.reads = 0
    rows(a, p0); rows(b, p0); rows(c, p0); rows(a, p0); rows(b, p0)
    check("TIPS three things stand", R.reads == 3, R.reads)
    rows(d, p0); rows(b, p0); rows(c, p0)
    check("TIPS a fourth takes the oldest's place, the others stand", R.reads == 4, R.reads)
    rows(a, p0)
    check("TIPS and the oldest is read again", R.reads == 5, R.reads)
    a.v = 2
    NOW = NOW + 1001
    check("TIPS a change shows after the beat", rows(a, p0)[1] == "a/0/2")
    R.took = 20
    NOW = NOW + 5000
    rows(a, p0); rows(b, p0)
    R.reads = 0
    for _ = 1, 12 do rows(a, p0); rows(b, p0); NOW = NOW + 250 end
    check("TIPS a slow tooltip keeps its longer wait beside another card", R.reads == 0, R.reads)
end

-- ---------------------------------------------------------------------------
-- PUTBACK
-- ---------------------------------------------------------------------------
do
    local tickFns = {}
    local PB = {}
    local env = { getTimestampMs = clock, Events = { OnTick = { Add = function(f) tickFns[#tickFns + 1] = f end } }, PB = PB,
                  on = function() return true end, instanceof = function() return true end }
    local s = src("ZeD_PutBack.lua")
    load("putback", between(s, "local LEAD = {", "-- the run's action finished"), env)()
    local function tick() for _, f in ipairs(tickFns) do f() end end
    local function inv(kind)
        local l = {}
        local c = { l = l }
        function c:getItems() return arr(l) end
        function c:getType() return kind end
        return c
    end
    local main, crate = inv("none"), inv("crate")
    local chr = { getInventory = function() return main end, isLocalPlayer = function() return true end,
                  getPrimaryHandItem = function() end, getSecondaryHandItem = function() end }
    local function thing(n) return { n = n, getFullType = function() return n end } end
    for i = 1, 50 do
        PB.noted({ Type = "ISInventoryTransferAction", _zedApart = true, item = thing("t" .. i), character = chr, srcContainer = main, destContainer = crate })
    end
    check("PUTBACK fifty things into a crate: none remembered", count(PB.incoming) == 0, count(PB.incoming))
    local x = thing("x")
    PB.noted({ Type = "ISInventoryTransferAction", _zedApart = true, item = x, character = chr, srcContainer = crate, destContainer = main })
    check("PUTBACK one into the main inventory: remembered", PB.incoming[x] == true)
    PB.noted({ Type = "ISInventoryTransferAction", _zedApart = true, item = thing("y"), srcContainer = crate, destContainer = main })
    check("PUTBACK a move with no character says nothing", count(PB.incoming) == 1)
    main.l[1] = x
    tick()
    PB.noted({ Type = "ISSomething", character = chr })
    check("PUTBACK arrived: let go at the next run", PB.incoming[x] == nil)
    -- a grab (moves alone): carried for CARRY_MS, then gone
    tick()
    local g = thing("g")
    PB.noted({ Type = "ISInventoryTransferAction", item = g, character = chr, srcContainer = crate, destContainer = main })
    tick(); NOW = NOW + 1000
    PB.noted({ Type = "ISOther", character = chr })
    check("PUTBACK a grab is carried for the action after it", PB.carried[g] ~= nil)
    tick(); NOW = NOW + PB.CARRY_MS - 2000
    PB.noted({ Type = "ISOther", character = chr })
    check("PUTBACK still, inside its time", PB.carried[g] ~= nil)
    tick(); NOW = NOW + 2000
    PB.noted({ Type = "ISOther", character = chr })
    check("PUTBACK and not after it", PB.carried[g] == nil)
end

-- ---------------------------------------------------------------------------
-- WORLD
-- ---------------------------------------------------------------------------
do
    local s, os = src("ZeD_WorldWindow.lua"), oldSrc("ZeD_WorldWindow.lua")
    local builds, list = 0, {}
    local wins = {}
    local env = { getTimestampMs = clock, ZeD_WorldWindow = {}, _worldWins = wins,
                  buildWorldContainers = function() builds = builds + 1; return list end }
    load("reach", between(s, "ZeD_WorldWindow.REACH_MS = 250", "\n--- Take one ground item"), env)()
    local W = env.ZeD_WorldWindow
    local me = { sq = "s1", car = nil }
    function me:getCurrentSquare() return self.sq end
    function me:getVehicle() return self.car end
    local me2 = { getCurrentSquare = function() return "s9" end, getVehicle = function() end }
    wins[0], wins[1] = { _playerObj = me }, { _playerObj = me2 }
    list = { { inventory = "a" }, { inventory = "b", locked = true } }
    for _ = 1, 30 do check("WORLD reach: in reach", W.inReach("a", 0) == true); NOW = NOW + 8 end
    check("WORLD reach: a drag held over a rolled window reads once a quarter second", builds == 1, builds)
    check("WORLD reach: another container is asked at once", W.inReach("b", 0) == false and builds == 2, builds)
    check("WORLD reach: not there", W.inReach("c", 0) == false)
    builds = 0
    W.inReach("a", 0); me.sq = "s2"; W.inReach("a", 0)
    check("WORLD reach: a step asks again", builds == 2, builds)
    me.car = {}; W.inReach("a", 0)
    check("WORLD reach: getting in a car asks again", builds == 3, builds)
    list = {}
    NOW = NOW + 250
    check("WORLD reach: gone shows in a quarter second", W.inReach("a", 0) == false and builds == 4, builds)
    W.inReach("a", 1); W.inReach("a", 0); W.inReach("a", 1)
    check("WORLD reach: two players keep an answer each", builds == 5, builds)
    NOW = NOW - 100000
    W.inReach("a", 0)
    check("WORLD reach: a clock set back asks again", builds == 6, builds)
    check("WORLD reach: no window, no container", W.inReach("a", 3) == false and W.inReach(nil, 0) == false)
    -- a container changed (OnContainerUpdate): asked again at once, not a quarter second later
    local changedFns = {}
    env.Events = { OnContainerUpdate = { Add = function(f) changedFns[#changedFns + 1] = f end } }
    load("changed", fn(s, "if Events.OnContainerUpdate then"), env)()
    list = { { inventory = "a" } }
    for _, f in ipairs(changedFns) do f() end
    check("WORLD reach: a container changed: asked at once", #changedFns == 1 and W.inReach("a", 0) == true)
    builds = 0
    W.inReach("a", 0)
    check("WORLD reach: and kept again", builds == 0, builds)

    -- the main list's place
    local genv = { ZeD_WorldWindow = {}, ZeD = { InventoryRenderer = { filterGen = function(c) return c.fg end, mainSpan = function(c) return c.sx end } } }
    load("geo", fn(s, "function ZeD_WorldWindow._rowGeoChanged(win, c)"), genv)()
    local changed = genv.ZeD_WorldWindow._rowGeoChanged
    local function oldKey(self)
        return tostring(self._scroll and self._scroll.scrollPos) .. ":" .. tostring(self._gridCell) .. ":" .. tostring(self._gridLayoutGen)
            .. ":" .. tostring(self._renderW or self:getWidth()) .. ":" .. #(self._viewToggleRects or {}) .. ":" .. self.fg
            .. ":" .. tostring(self._rowView and self._rowView.bottom) .. ":" .. self.sx
    end
    math.randomseed(43)
    local c = { fg = 0, w = 300, sx = 0, getWidth = function(self) return self.w end }
    local win, last, same = {}, nil, 0
    for _ = 1, 3000 do
        local r = math.random(1, 16)
        if r == 1 then if math.random() < 0.3 then c._scroll = nil else c._scroll = { scrollPos = math.random(0, 3) / 4 } end
        elseif r == 2 then if math.random() < 0.5 then c._gridCell = 40 else c._gridCell = nil end
        elseif r == 3 then c._gridLayoutGen = math.random(1, 3)
        elseif r == 4 then if math.random() < 0.5 then c._renderW = 280 else c._renderW = nil end
        elseif r == 5 then c.w = math.random(300, 302)
        elseif r == 6 then if math.random() < 0.3 then c._viewToggleRects = nil else c._viewToggleRects = { 1, 2 } end
        elseif r == 7 then c.fg = math.random(0, 3)
        elseif r == 8 then if math.random() < 0.3 then c._rowView = nil else c._rowView = { bottom = math.random(1, 3) } end
        elseif r == 9 then c.sx = math.random(0, 2) * 150 end   -- (another list beside it)
        local k = oldKey(c)
        if changed(win, c) == (k ~= last) then same = same + 1 end
        last = k
    end
    check("WORLD the main list's place: changed when and only when the old key did", same == 3000, same)

    -- the strip's order
    local function order(text)
        local compares = 0
        local e = { ZeD = { NearbyLoot = { on = function() return false end }, ModOrder = { sort = function(t, lt)
            return MODORDER.sort(t, function(a, b) compares = compares + 1; return lt(a, b) end) end } } }
        load("strip", fn(text, "local function _worldStripListOrder(win, force)") .. "\nORDER = _worldStripListOrder", e)()
        return e.ORDER, function() local n = compares; compares = 0; return n end
    end
    local newO, n = order(s)
    local oldO = os and order(os) or nil
    for _ = 1, 40 do
        local cs = {}
        for i = 1, math.random(1, 30) do
            local wt = i * 7 % 31 + i / 100
            cs[i] = { name = "c" .. string.format("%03d", i * 13 % 101) .. i, inventory = { getCapacityWeight = function() return wt end } }
        end
        cs[#cs + 1] = { name = "Floor", isFloor = true }
        for _, m in ipairs({ "dist", "wt", "type" }) do
            local a = newO({ _containers = cs, _containerSortMode = m }, true)
            local ok = #a == #cs - 1
            for i = 2, #a do
                local x, y = cs[a[i - 1]], cs[a[i]]
                if m == "wt" then ok = ok and x.inventory.getCapacityWeight() >= y.inventory.getCapacityWeight()
                elseif m == "type" then ok = ok and x.name <= y.name
                else ok = ok and a[i - 1] < a[i] end
            end
            check("WORLD the strip in order (" .. m .. ")", ok)
            if oldO then
                check("WORLD the strip as before (" .. m .. ")", table.concat(a, ",") == table.concat(oldO({ _containers = cs, _containerSortMode = m }, true), ","))
            end
        end
    end
    n()
    local many = {}
    for i = 1, 200 do many[i] = { name = "Crate", inventory = { getCapacityWeight = function() return 0 end } } end
    local a = newO({ _containers = many, _containerSortMode = "type" }, true)
    local ok = true
    for i = 1, 200 do ok = ok and a[i] == i end
    check("WORLD two hundred crates of one name stay nearest first", ok)
    local k = n()
    check("WORLD and take under 2,000 compares", k > 0 and k < 2000, k)   -- (0: the game's own sort did it)
end

-- ---------------------------------------------------------------------------
-- NEARBY
-- ---------------------------------------------------------------------------
do
    local function build(s)
        local compares = 0
        local opt = { v = 2 }
        function opt:getValue() return self.v end
        local env = { getTimestampMs = clock, require = function() end, ISBaseTimedAction = { derive = function() return {} end },
            ZeD = { Settings = { nearbyLootOption = opt }, tr = function(k, a) return k .. tostring(a or "") end, TabPx = { k = function() return 1 end },
                    ModOrder = { sort = function(t, lt) return MODORDER.sort(t, function(a, b) compares = compares + 1; return lt(a, b) end) end },
                    T = { px = function(v) return v end } } }
        load("nearby", s, env)()
        return env.ZeD.NearbyLoot, opt, env, function() local n = compares; compares = 0; return n end
    end
    local N, opt, env, cmp = build(src("NearbyLoot.lua"))
    local os = oldSrc("NearbyLoot.lua")
    local No, _, envo
    if os then No, _, envo = build(os) end
    check("NEARBY on", N.on() == true)
    opt.v = 1; check("NEARBY off", N.on() == false)
    opt.getValue = function() error("gone") end
    check("NEARBY a failing option reads off", N.on() == false)
    env.ZeD.Settings.lite = function() return true end
    check("NEARBY off in Lite", N.on() == false)
    -- the rings, dot for dot
    local function rings(M, e, x, y, w, h, k)
        e.ZeD.TabPx.k = function() return k end
        local out = {}
        M.drawRings({ drawRect = function(_, a, b, c, d) out[#out + 1] = a .. "," .. b .. "," .. c .. "," .. d end }, x, y, w, h, { r = 1, g = 1, b = 1 })
        return table.concat(out, " ")
    end
    for _, k in ipairs({ 1, 2, 3 }) do
        for _, sz in ipairs({ { 36, 36 }, { 35, 36 }, { 54, 63 }, { 72, 64 }, { 14, 14 } }) do
            local a = rings(N, env, 0, 0, sz[1], sz[2], k)
            check("NEARBY the rings kept are the rings drawn first", a == rings(N, env, 0, 0, sz[1], sz[2], k) and #a > 0)
            if No then
                for _, at in ipairs({ { 0, 0 }, { 7, 113 }, { 1801, 40 } }) do
                    check("NEARBY the rings as before (" .. sz[1] .. "x" .. sz[2] .. " k" .. k .. ")",
                        rings(N, env, at[1], at[2], sz[1], sz[2], k) == rings(No, envo, at[1], at[2], sz[1], sz[2], k))
                end
            end
        end
    end
    -- the places
    local function place(l)
        return { l = l, getItems = function() return arr(l) end, getCapacityWeight = function() return #l end, getEffectiveCapacity = function() return 50 end }
    end
    local po = { getX = function() return 10 end, getY = function() return 10 end }
    local function world(n)
        local cs = {}
        for i = 1, n do
            local sx, sy = 9 + (i % 3), 9 + math.floor(i / 3) % 3
            cs[i] = { inventory = place({ {}, {} }), name = "p" .. i, sq = { getX = function() return sx end, getY = function() return sy end } }
        end
        cs[n + 1] = { inventory = place({}), isFloor = true, name = "Floor" }
        return { _playerObj = po, _containers = cs }
    end
    local w = world(200)
    N.refresh(w)
    local srcs = w._zedNearby._srcs
    local k = cmp()
    check("NEARBY 200 places take under 2,000 compares", k > 0 and k < 2000, k)
    check("NEARBY the Floor first", srcs[1] == w._containers[201].inventory and #srcs == 201)
    if No then
        No.refresh(w)
        local same = #srcs == #w._zedNearby._srcs
        for i = 1, #srcs do same = same and srcs[i] == w._zedNearby._srcs[i] end
        check("NEARBY the places in the order they were", same)
    end
    -- a thing in or out refills, nothing else does
    w = world(5)
    N.entry(w)
    local p = w._zedNearby
    local l0 = p._view.l
    for _ = 1, 50 do N.tick(w); NOW = NOW + 16 end
    check("NEARBY nothing changed: the same list", p._view.l == l0 and #l0 == 10)
    table.insert(w._containers[2].inventory.l, {})
    N.tick(w)
    check("NEARBY a thing put in shows at once", p._view.l ~= l0 and #p._view.l == 11)
    w._containers[3].locked = true
    N.tick(w)
    check("NEARBY a place locked leaves at once", #p._srcs == 5 and #p._view.l == 9, #p._view.l)
end

-- ---------------------------------------------------------------------------
-- METER
-- ---------------------------------------------------------------------------
do
    local reads = 0
    local function wear()
        local i = { cond = 10 }
        i.getConditionMax = function() return 10 end
        i.getCondition = function(self) reads = reads + 1; return self.cond end
        return i
    end
    local isClothing = function(_, c) return c == "Clothing" end
    local env = { getTimestampMs = clock, ZeD = {}, instanceof = isClothing }
    load("meter", src("ItemMeter.lua"), env)()
    local IM = env.ZeD.ItemMeter
    local rows = {}
    for i = 1, 80 do rows[i] = wear() end
    local function frame() reads = 0; for _, r in ipairs(rows) do IM.ofStack(r, nil) end; return reads end
    check("METER the first frame reads every row", frame() == 80)
    local peak, total = 0, 0
    for _ = 1, 240 do   -- two seconds at 120 fps
        NOW = NOW + 25 / 3
        local n = frame()
        peak, total = math.max(peak, n), total + n
    end
    check("METER then a few rows a frame, never all of them", peak <= 12, peak)
    check("METER about as many reads in all (four a second a row)", total >= 80 * 7 and total <= 80 * 9.5, total)
    -- a hitch longer than a quarter second makes every row due in one frame: they part again after it
    NOW = NOW + 300
    check("METER the frame after a hitch reads every row", frame() == 80)
    for _ = 1, 120 do NOW = NOW + 25 / 3; frame() end
    peak = 0
    for _ = 1, 240 do NOW = NOW + 25 / 3; peak = math.max(peak, frame()) end
    check("METER a second later a few rows a frame again", peak <= 12, peak)
    -- a change is never later than a quarter second, whichever row
    local worst = 0
    for i = 1, 80 do
        rows[i].cond = 5
        local at = NOW
        local _, v = IM.ofStack(rows[i], nil)
        while v ~= 0.5 do
            NOW = NOW + 5
            _, v = IM.ofStack(rows[i], nil)
            if NOW - at > 2000 then break end
        end
        worst = math.max(worst, NOW - at)
    end
    check("METER a change shows within a quarter second", worst <= 255, worst)
    -- a stack: another list of its things is read at once, the lowest of them
    local st = { wear(), wear(), wear() }
    st[3].cond = 2
    local _, v = IM.ofStack(st[1], st)
    check("METER a stack shows its lowest", v == 0.2, v)
    local _, v2 = IM.ofStack(st[1], { st[1], st[2] })
    check("METER a new list for the stack is read at once", v2 == 1, v2)
    env.ZeD.Refresh = { ms = function(b) return b * 4 end }
    NOW = NOW + 1100; IM.ofStack(rows[1], nil); reads = 0
    for _ = 1, 9 do NOW = NOW + 100; IM.ofStack(rows[1], nil) end
    check("METER performance mode waits longer", reads == 0, reads)
    NOW = NOW + 200; IM.ofStack(rows[1], nil); reads = 0
    env.ZeD.Refresh = nil
    IM.ofStack(rows[1], nil)
    check("METER and off again it does not", reads == 1, reads)
    NOW = NOW - 1000000
    IM.ofStack(rows[2], nil); reads = 0; IM.ofStack(rows[2], nil)
    check("METER a clock set back does not stop it", reads == 0, reads)
    rows[2].cond = 1; NOW = NOW + 251
    local _, v3 = IM.ofStack(rows[2], nil)
    check("METER and a change shows after it", v3 == 0.1, v3)
    -- things gone are let go
    local e2 = { getTimestampMs = clock, ZeD = {}, instanceof = isClothing }
    load("meter2", (src("ItemMeter.lua"):gsub("return IM%s*$",
        "function IM._held() local n = 0; for _ in pairs(_kept) do n = n + 1 end; for k in pairs(_old) do if not _kept[k] then n = n + 1 end end; return n end")), e2)()
    local I2 = e2.ZeD.ItemMeter
    for _ = 1, 300 do I2.ofStack(wear(), nil) end
    local stay = wear()
    for _ = 1, 100 do NOW = NOW + 100; I2.ofStack(stay, nil) end
    check("METER things not asked for any more are let go", I2._held() == 1, I2._held())

    -- the tags
    if readFile(ROOT .. DIR .. "ItemMore.lua") then   -- (1.2's file)
    local gets = 0
    local env3 = { getTimestampMs = clock, ZeD = { T = { px = function(q) return q end, warning = "w" }, tr = function(q) return q end },
                   getText = function(q) return q end, instanceof = isClothing }
    env3.ZeD.ItemMore = {}
    load("more", src("ItemMore.lua"), env3)()
    local M = env3.ZeD.ItemMore
    local g = {}
    for i = 1, 80 do g[i] = { h = 1, getHolesNumber = function(self) gets = gets + 1; return self.h end } end
    for _, x in ipairs(g) do M.holes(x) end
    peak = 0
    for _ = 1, 240 do
        NOW = NOW + 25 / 3
        gets = 0
        for _, x in ipairs(g) do M.holes(x); M.rowTag(x) end
        peak = math.max(peak, gets)
    end
    check("METER the tags too: a few rows a frame", peak <= 12 and peak > 0, peak)
    NOW = NOW + 300
    peak = 0
    for f = 1, 360 do
        gets = 0
        for _, x in ipairs(g) do M.holes(x) end
        if f > 120 then peak = math.max(peak, gets) end
        NOW = NOW + 25 / 3
    end
    check("METER and they part again after a hitch", peak <= 12 and peak > 0, peak)
    worst = 0
    for i = 1, 80 do
        g[i].h = 3
        local at = NOW
        while M.holes(g[i]) ~= 3 do NOW = NOW + 5; if NOW - at > 2000 then break end end
        worst = math.max(worst, NOW - at)
    end
    check("METER a new hole shows within a quarter second", worst <= 255, worst)
    check("METER the tag's words", M.rowTag(g[1]).text == "Tooltip_clothing_holes 3", M.rowTag(g[1]).text)
    end
end

-- ---------------------------------------------------------------------------
-- CARD
-- ---------------------------------------------------------------------------
do
    local s, os = src("ItemCardOrganism.lua"), oldSrc("ItemCardOrganism.lua")
    -- the side words
    local measures, ep, lang = 0, 1, "Left"
    local env = { ZeD = { ItemCard = {}, tr = function(k) return lang .. k end, Text = { wordsEpoch = function() return ep end },
        TM = { MeasureStringX = function(_, f, t) measures = measures + 1; return #t * f end } } }
    load("side", between(s, "local _sideW = {", "\n-- ------"), env)()
    local side = env.ZeD.ItemCard.sideW
    local a = side(10)
    check("CARD the widest side word", a == #("LeftUI_ZeD_Card_ZoneRight") * 10, a)
    for _ = 1, 20 do side(10) end
    check("CARD measured once for ten zone rows", measures == 4, measures)
    check("CARD each font its own", side(12) > side(10) and measures == 8, measures)
    lang, ep = "Links und", 2
    check("CARD another language is measured again", side(10) > a)
    ep = nil; measures = 0; side(10); side(10)
    check("CARD while measures are not kept, neither is this", measures == 8, measures)

    -- the care verbs by the kind handed in
    local cats = 0
    local venv = { ZeD = { ItemCard = { verbText = function(i) return i end } }, categoryOf = function(i) cats = cats + 1; return i.cat end,
        safeGet = function(i, m) return i[m] end }
    load("verbs", fn(s, "local function maintenanceVerbsForItem(item, cat)") .. "\nVERBS = maintenanceVerbsForItem", venv)()
    local oenv = os and { ZeD = venv.ZeD, categoryOf = venv.categoryOf, safeGet = venv.safeGet } or nil
    if oenv then load("verbsOld", fn(os, "local function maintenanceVerbsForItem(item)") .. "\nVERBS = maintenanceVerbsForItem", oenv)() end
    local function keys(l) local t = {}; for _, v in ipairs(l) do t[#t + 1] = v.key .. v.label end; return table.concat(t, ",") end
    for _, it in ipairs({ { cat = "Clothing", getDirtiness = 1 }, { cat = "Clothing" }, { cat = "Weapon", hasSharpness = true, getSharpness = 0.5 },
                          { cat = "Weapon" }, { cat = "Firearm" }, { cat = "Food" } }) do
        cats = 0
        local withCat = keys(venv.VERBS(it, it.cat))
        check("CARD the kind is not read again when it is handed in", cats == 0, cats)
        check("CARD the same verbs either way (" .. it.cat .. ")", withCat == keys(venv.VERBS(it)))
        if oenv then check("CARD the same verbs as before (" .. it.cat .. ")", withCat == keys(oenv.VERBS(it))) end
    end

    check("CARD the card hands its model's kind on", s:find("careVerbs(self, item, model.cat)", 1, true) ~= nil
        and s:find("maintVerbs, hiddenVerbs, model.cat)", 1, true) ~= nil)

    -- what the item makes
    local asked, gen, known = 0, "1:0:false", false
    local p1 = {}
    local menv = { getTimestampMs = clock, getSpecificPlayer = function() return p1 end, safeGet = function(i, m) return i[m] end }
    local drawn
    menv.ZeD = { T = { px = function(v) return v end, fontF4H = 10 }, tr = function(k) return k end, Atoms = { mouseIn = function() return false end },
        ItemCard = { rowInView = function() return true end },
        Molecules = { drawFactsTitle = function() return 10 end, drawFactsRuleThick = function() return 1 end,
            drawFactsRow = function(_, _, _, _, label, value) drawn[#drawn + 1] = label .. "=" .. value; return 12 end },
        RecipeIndex = { _recs = {}, gen = function() return gen end, forCard = function()
            asked = asked + 1
            return { { rec = { displayName = "Chair" }, known = known } }, 0
        end } }
    load("makes", "local MAKES_MAX, MAKES_MS = 6, 1000\n" .. fn(s, "local function drawMakes(") .. "\nMAKES = drawMakes", menv)()
    local card = { getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end }
    local plank, nails = { getFullType = "Base.Plank", getScriptItem = {} }, { getFullType = "Base.Nails", getScriptItem = {} }
    local function draw(it) drawn = {}; menv.MAKES(card, it or plank, 0, 0, 200, false, 0, 100); return table.concat(drawn, ";") end
    local first = draw()
    for _ = 1, 100 do NOW = NOW + 100; draw() end
    check("CARD what it makes: worked out once while nothing changed", asked == 1 and draw() == first, asked)
    known, gen = true, "2:0:false"
    NOW = NOW + 1001
    check("CARD a recipe learned shows within the second", draw() ~= first and asked == 2, asked)
    menv.ZeD.RecipeIndex._recs = {}
    NOW = NOW + 1001; draw()
    check("CARD the game's recipes read again: asked again", asked == 3, asked)
    draw(nails)
    check("CARD another thing is asked at once", asked == 4, asked)
    p1 = {}
    NOW = NOW + 1001; draw(nails)
    check("CARD another character is asked again", asked == 5, asked)
    menv.ZeD.RecipeIndex.forCard = function() asked = asked + 1; error("no") end
    NOW = NOW + 1001; draw(); NOW = NOW + 1001; draw()
    check("CARD a failed ask is tried again", asked == 7, asked)

    -- the care verbs' ability
    local C = src("ItemCard.lua")
    local work, frameWork = {}, 0
    local aenv = { getTimestampMs = clock, ABILITY_MS = 1000, ZeD = {}, ZeD_ItemCard = {},
        workOutAbility = function(c, key)
            work[key] = (work[key] or 0) + 1
            frameWork = frameWork + 1
            NOW = NOW + 1
            return { canDo = c.can == true, sensible = true }
        end }
    load("ability", fn(C, "function ZeD_ItemCard:verbAbility(key)"), aenv)()
    local cd = { item = {}, verbAbility = aenv.ZeD_ItemCard.verbAbility }
    local KEYS = { "wash", "repair_all", "pad_all" }
    local peak = 0
    for f = 1, 1200 do
        frameWork = 0
        for _, k in ipairs(KEYS) do cd:verbAbility(k) end
        if f > 1 then peak = math.max(peak, frameWork) end
        NOW = NOW + 8
    end
    check("CARD one care verb worked out a frame, never all three", peak == 1, peak)
    for _, k in ipairs(KEYS) do check("CARD once a second each (" .. k .. ")", work[k] >= 9 and work[k] <= 12, work[k]) end
    cd.can = true
    local at, worst = NOW, 0
    for _, k in ipairs(KEYS) do
        while cd:verbAbility(k).canDo ~= true do NOW = NOW + 5; if NOW - at > 5000 then break end end
        worst = math.max(worst, NOW - at)
    end
    check("CARD a whetstone or water found shows within its second", worst <= 1015, worst)
    frameWork = 0; cd.item = {}
    for _, k in ipairs(KEYS) do cd:verbAbility(k) end
    check("CARD another thing: all worked out at once", frameWork == 3, frameWork)
    for _ = 1, 5 do cd:verbAbility("wash") end
    check("CARD and kept", frameWork == 3, frameWork)
    NOW = NOW - 100000; cd:verbAbility("wash")
    check("CARD a clock set back works it out again", frameWork == 4, frameWork)
end

-- ---------------------------------------------------------------------------
-- SKILLS and the recipe index
-- ---------------------------------------------------------------------------
do
    local s = src("SkillsTab.lua")
    local n = 0
    local env = { ZeD = { T = { scale = 1 }, TM = { MeasureStringX = function(_, f, t) n = n + 1; return #t * f end } } }
    load("names", between(s, "local _skNameW, _skNameSig = {}, nil", "\n-- One column when two") .. "\nW = skillNameW", env)()
    for _ = 1, 10 do env.W("Cooking", 2); env.W("Fishing", 2) end
    check("SKILLS a name is measured once", n == 2, n)
    env.ZeD.T = { scale = 1.75 }
    env.W("Cooking", 2)
    check("SKILLS and again at another scale", n == 3, n)
    check("SKILLS no name reads empty", env.W(nil, 2) == 0)

    -- the books' read keeps off the skills' frame, and still comes where every frame reads the skills
    local sk, books, both = 0, 0, 0
    local renv = { getTimestampMs = clock, ZeD = {} }
    load("refresh", src("ZeD_Refresh.lua"), renv)()
    renv.dueMs = renv.ZeD.Refresh.due
    renv.ZeD.SkillsTab = { gatherData = function() sk = sk + 1; return {} end, gatherTrainingData = function() books = books + 1; return {} end }
    load("reads", "function FRAME(win)\nlocal trainingStartY, scrollY, scrollH, trainingH, training = 0, 0, 100, 50, nil\n"
        .. between(s, "    win._skillsReadWas = ", "    local data = win._skillsCache") .. between(s, "    if trainingStartY < scrollY + scrollH and", "    local tmZones, tmActualH")
        .. "end\n", renv)()
    local tab = {}
    renv.FRAME(tab); renv.FRAME(tab); NOW = NOW + 60000
    sk, books = 0, 0
    for _ = 1, 1200 do
        local a, b = sk, books
        renv.FRAME(tab)
        if sk > a and books > b then both = both + 1 end
        NOW = NOW + 25 / 3
    end
    check("SKILLS the skills and the books never in one frame", both == 0 and math.abs(sk - 40) <= 1 and math.abs(books - 20) <= 1, sk .. " / " .. books)
    books = 0
    for _ = 1, 20 do renv.FRAME(tab); NOW = NOW + 300 end
    check("SKILLS frames as long as the beat: the books still come", books >= 9, books)

    -- the two lists of the game's scripts are read on ticks of their own after the start
    local function warmer(text, e)
        local starts, ticks = {}, {}
        e.Events = { OnGameStart = { Add = function(f) starts[#starts + 1] = f end },
            OnTick = { Add = function(f) ticks[#ticks + 1] = f end,
                Remove = function(f) for i, g in ipairs(ticks) do if g == f then table.remove(ticks, i); return end end end } }
        load("warm", text, e)()
        return function() for _, f in ipairs(starts) do f() end end,
               function() local l = {}; for i, f in ipairs(ticks) do l[i] = f end; for _, f in ipairs(l) do f() end end, ticks
    end
    local WARM = "if Events and Events.OnGameStart and Events.OnTick then\n    local ticks = 0"
    local builtAt, t = nil, 0
    local start, tick, left = warmer(between(s, WARM, "\n-- a skill id from the skill-book"), { buildTMCatalog = function() builtAt = builtAt or t end })
    check("SKILLS nothing read before the game starts", #left == 0)
    start(); for i = 1, 10 do t = i; tick() end
    check("SKILLS the book catalog on the third tick, then no tick work", builtAt == 3 and #left == 0, builtAt)
    local e = {}
    e.buildTMCatalog = function() e._tmCatalog = {}; error("a bad item script") end
    start, tick, left = warmer(between(s, WARM, "\n-- a skill id from the skill-book"), e)
    start(); for _ = 1, 5 do tick() end
    check("SKILLS a catalog that failed half way is not kept", rawget(e, "_tmCatalog") == nil and #left == 0)
    local always, at = true, nil
    start, tick, left = warmer(between(src("ZeD_HiddenFacts.lua"), WARM, "\n-- \"Find <magazine>\""),
        { F = { always = function() return always end, recipeIndex = function() at = at or t end } })
    start(); for i = 1, 10 do t = i; tick() end
    check("SKILLS the recipe index on the second tick with Always", at == 2 and #left == 0, at)
    always, at = false, nil
    start(); for i = 1, 10 do t = i; tick() end
    check("SKILLS not at all without it", at == nil and #left == 0)
end

-- ---------------------------------------------------------------------------
-- IDENTITY
-- ---------------------------------------------------------------------------
do
    local s, os = src("IdentityTab.lua"), oldSrc("IdentityTab.lua")
    local function build(text)
        local st = { n = 0, ep = 1, lang = "" }
        local T
        function st.setScale(k)
            T = { scale = k, root = 1, fontF1 = "F1", px = function(v) return math.floor(v * k + 0.5) end,
                  line = function(v) return math.max(1, math.floor(v * k / 2)) end }
            st.env.ZeD.T = T
        end
        st.env = { getText = function(k) return k .. st.lang end,
            ZeD = { tr = function(k) return k .. st.lang end, Font = { sdf = { sec = "sec", head = "head" } },
                TM = { getFontHeight = function() return math.floor(12 * T.scale) end,
                       MeasureStringX = function(_, _, t) st.n = st.n + 1; return math.floor(#t * 3 * T.scale) end },
                Text = { zoomPx = function(p) return p / 32 end, wordsEpoch = function() return st.ep end, measureEpoch = function() return st.ep end,
                    width = function(_, t, z) st.n = st.n + 1; return #t * 15 * z end, height = function(_, z) return 40 * z end } } }
        st.setScale(1)
        local consts = {}
        for name, v in text:gmatch("\nlocal ([A-Z][A-Z0-9_]*)%s*=%s*(%-?[%d%.]+)") do consts[#consts + 1] = name .. " = " .. v end
        for l in text:gmatch("\nlocal ([A-Z][A-Z0-9_, ]*,[A-Z0-9_, ]*=[^\n{]+)") do consts[#consts + 1] = l end
        load("identity", table.concat(consts, "\n") .. "\n" .. fn(text, "local function donorScale()")
            .. fn(text, "local function freeZoom(px)") .. between(text, "local _fc = {", "local function fitRaw(")
            .. between(text, "local TALL_LABELS = {", "-- the narrow card at content width")
            .. between(text, "local TALL_SMALL = {", "-- Every height of the narrow card")
            .. (text:find("local _tm = {}\n", 1, true) and "local _tm = {}\n" or "")
            .. fn(text, "local function tallMetrics(data, w)") .. "\nTALL, NEED = tallMetrics, labelNeed", st.env)()
        return st
    end
    local new, old = build(s), os and build(os) or nil
    local function same(a, b) for k, v in pairs(b) do if a[k] ~= v then return false, k end end return true end
    for _, k in ipairs({ 0.75, 1, 1.75 }) do
        new.setScale(k); if old then old.setScale(k) end
        new.ep = new.ep + 1; if old then old.ep = old.ep + 1 end
        for _, w in ipairs({ 220, 280, 372 }) do
            for _, permit in ipairs({ "none", "valid", "revoked" }) do
                local function data() return { permit = permit ~= "none" and permit or nil, issStr = "07/09/1993", survLines = { "3 days", "2 hours", "x" } } end
                local d = data()
                local m = new.env.TALL(d, w)
                local n0 = new.n
                check("IDENTITY the heights are kept with the data", new.env.TALL(d, w) == m and new.n == n0)
                check("IDENTITY another width is worked out", new.env.TALL(d, w + 60) ~= m)
                if old then
                    local ok, key = same(new.env.TALL(d, w), old.env.TALL(data(), w))
                    check("IDENTITY every height as before (" .. k .. ", " .. w .. ", " .. permit .. ")", ok, key)
                end
            end
        end
    end
    local d = { permit = "valid", issStr = "07/09/1993", survLines = { "a", "b" } }
    local m = new.env.TALL(d, 280)
    new.lang = " in a longer language"; new.ep = new.ep + 1
    local m2 = new.env.TALL(d, 280)
    check("IDENTITY another language is measured again", m2 ~= m and m2.c1 > m.c1)
    new.setScale(2); new.ep = new.ep + 1
    check("IDENTITY another scale too", new.env.TALL(d, 280).lblH > m2.lblH)
    -- the widest label
    local n0 = new.n
    local a = new.env.NEED()
    local n1 = new.n
    new.env.NEED(); new.env.NEED()
    check("IDENTITY the widest label once", new.n == n1 and n1 > n0)
    new.setScale(1)
    check("IDENTITY and again at another scale", new.env.NEED() < a)
    local short = new.env.NEED()
    new.lang = " in a far longer language still"; new.env.ZeD._trGen = 7
    check("IDENTITY and in another language", new.env.NEED() > short)
    if old then old.setScale(1); old.lang = new.lang; check("IDENTITY the label's width as before", new.env.NEED() == old.env.NEED()) end
end

-- ---------------------------------------------------------------------------
-- HOOKS
-- ---------------------------------------------------------------------------
do
    local function build(text)
        local log, cw = {}, {}
        local env = { instanceof = function() return true end, ZeD = { tr = function(k, a) return k .. (a or "") end, hm = tostring, upper = function(t) return t end },
            _safeNotify = function(it, what, d) log[#log + 1] = it.n .. " " .. what .. " " .. (d and (d.mode .. d.percent .. d.timeStr) or "") end,
            ZeD_CharacterWindow = { getWindow = function(pn) return cw[pn] end }, ZeD_WorldWindow = { getWindow = function(pn) return cw[pn + 4] end } }
        load("hooks", between(text, "local _cookTracked = {}", "-- The queue poll above is already") .. "\nPOLL, TRACKED = _pollCooking, _cookTracked", env)()
        return env, log, cw
    end
    local function food(n)
        local f = { n = n, hot = false, ct = 0, burnt = false }
        f.isCookable = function() return true end
        f.isFrozen = function() return false end
        f.getHeat = function() return f.hot and 2 or 1 end
        f.isBurnt = function() return f.burnt end
        f.isCooked = function() return false end
        f.getCookingTime = function() return f.ct end
        f.getMinutesToCook = function() return 10 end
        f.getMinutesToBurn = function() return 20 end
        return f
    end
    local new, nlog, ncw = build(src("ItemActionHooks.lua"))
    local os = oldSrc("ItemActionHooks.lua")
    local old, olog, ocw
    if os then old, olog, ocw = build(os) end
    local function put(pn, v) ncw[pn] = v; if ocw then ocw[pn] = v end end
    local fs = { food("a"), food("b"), food("c") }
    math.randomseed(9)
    for _ = 1, 4000 do
        local r = math.random(1, 9)
        local f = fs[math.random(1, 3)]
        if r == 1 then f.hot = not f.hot elseif r == 2 then f.ct = math.random(0, 22) elseif r == 3 then f.burnt = math.random() < 0.2
        elseif r <= 6 then
            local pn = math.random(0, 7)
            if math.random() < 0.3 then put(pn, nil) else put(pn, { _drawerItem = (math.random() < 0.6) and f or nil }) end
        elseif r == 7 and math.random() < 0.3 then for pn = 0, 7 do put(pn, nil) end end
        new.POLL(); if old then old.POLL() end
    end
    check("HOOKS the cooking poll said something", #nlog > 100, #nlog)
    if old then
        -- (what is closed out in one poll has no order of its own: compared as counts)
        local function tally(l) local t = {}; for _, x in ipairs(l) do t[x] = (t[x] or 0) + 1 end; return t end
        local a, b, ok = tally(nlog), tally(olog), #nlog == #olog
        for k, v in pairs(a) do if b[k] ~= v then ok = false end end
        check("HOOKS every start, tick, danger and complete as before", ok, #nlog .. " / " .. #olog)
    end
    for pn = 0, 7 do put(pn, nil) end
    new.POLL()
    check("HOOKS the cards shut: nothing followed any more", count(new.TRACKED) == 0)
    fs[1].hot, fs[1].burnt, fs[1].ct = true, false, 3
    ncw[2] = { _drawerItem = fs[1] }
    local n = #nlog
    new.POLL()
    check("HOOKS a card opened again is followed again", #nlog == n + 1 and nlog[#nlog]:find("start", 1, true) ~= nil, nlog[#nlog])
end

-- ---------------------------------------------------------------------------
-- PINS
-- ---------------------------------------------------------------------------
do
    local words = 0
    local env = { ZeD = { T = { positive = "p", accent = "a", warning = "w", info = "i", danger = "d" }, _trGen = 1,
        tr = function(k, ...) words = words + 1; return k .. table.concat({ ... }, ",") end,
        SkillsTab = { perkIdOf = function(k) return k end, perksReady = function() return true end,
            getPinData = function(p, id) return { name = id, level = p.lv, xpInLevel = 1, xpForLevel = 5 } end } } }
    load("pins", between(src("ZeD_Pins.lua"), "ZeD = ZeD or {}", "\n-- the right-click menu of an item the player carries"), env)()
    local P = env.ZeD.Pins
    local function pl(n, lv)
        local md = { ZeD_Pins = { { k = "skill", id = "Woodwork" } } }
        return { lv = lv, getModData = function() return md end, getPlayerNum = function() return n end }
    end
    local a, b = pl(0, 3), pl(1, 7)
    local ea, eb = P.stats(a)[1], P.stats(b)[1]
    check("PINS each player's own numbers", ea.text ~= eb.text and ea.text:find("3", 1, true) and eb.text:find("7", 1, true))
    words = 0
    for _ = 1, 20 do P.stats(a); P.stats(b) end
    check("PINS two players with one skill pinned: no words made again", words == 0 and P.stats(a)[1] == ea and P.stats(b)[1] == eb, words)
    a.lv = 4
    check("PINS a level gained shows", P.stats(a)[1] ~= ea and P.stats(b)[1] == eb)
    env.ZeD._trGen = 2; words = 0; P.stats(b)
    check("PINS another language makes them again", words > 0)
end

-- ---------------------------------------------------------------------------
-- EQUIP
-- ---------------------------------------------------------------------------
do
    local s = src("EquipmentTab.lua")
    local env = {}
    load("lbl", fn(s, "local function lbl(def, what)") .. "\nLBL = lbl", env)()
    local def = { id = "burden" }
    check("EQUIP a section's name for the log", env.LBL(def, "draw") == "equip section burden draw" and env.LBL(def, "h") == "equip section burden h")
    local l = def._zedLbl
    env.LBL(def, "draw")
    check("EQUIP made once", def._zedLbl == l)
    def.id = "other"
    check("EQUIP another id, another name", env.LBL(def, "draw") == "equip section other draw")
    local _, left = s:gsub('"equip section " %.%. def%.id', "")
    check("EQUIP no section call joins its name each frame", left == 0, left)
    -- the belt's words
    local prov = { getDisplayName = function() return "Duffel bag" end }
    local slots = { { i = 1, slot = { slotType = "Back" } }, { i = 3, slot = { slotType = "Belt" } } }
    local reads = 0
    local benv = { safeGet = function(o, m) return o[m](o) end,
        ZeD = { tr = function(k, a) return k .. (a or "") end, textCase = function(t) return "<" .. t .. ">" end,
            Belt = { slots = function() reads = reads + 1; return slots end, slotName = function(q) return q.slotType end,
                provider = function(_, t) return t == "Back" and prov or nil end } } }
    load("belt", fn(s, "local function _beltSlots(win, expanded)") .. "\nBELT = _beltSlots", benv)()
    local win = { _equipCache = {}, _playerObj = {} }
    local b = benv.BELT(win)
    for _ = 1, 10 do benv.BELT(win) end
    check("EQUIP the belt is read with the worn things, not each frame", reads == 1, reads)
    check("EQUIP a slot's id and second line, as the row joined them", b[1].fid == "belt:1" and b[2].fid == "belt:3"
        and b[1].sub == "<Back> | UI_ZeD_Equip_BeltFromDuffel bag" and b[2].sub == "<Belt> | UI_ZeD_Equip_BeltAlways", b[1].sub)
    win._equipCache = {}
    benv.BELT(win)
    check("EQUIP and again with the next read", reads == 2, reads)
end

-- ---------------------------------------------------------------------------
-- HEALTH
-- ---------------------------------------------------------------------------
do
    local function build(text)
        local st = { lays = 0, avail = true, warn = {}, desc = "d" }
        local T = { px = function(v) return v end, sp = { afterGroove = 4, scrollbarW = 8 }, fontF1 = 1, fontF2 = 2, scale = 1 }
        st.T = T
        st.env = { EXERCISES = { "squats", "curls" }, FitnessExercises = { exercisesType = { squats = {}, curls = {} } },
            injuryLayout = function() return { h = 5 } end, drawExerciseInfo = function(_, _, _, _, lay) st.drawn = lay end,
            layoutExerciseInfo = function(info, w) st.lays = st.lays + 1; return { h = #info.id * 3 + #info.warn * 10 + math.floor(w / 10) * T.scale } end,
            exerciseState = function() return st.ex end }
        st.env.ZeD = { T = T, TM = { getFontHeight = function(_, f) return f * 10 * T.scale end },
            Atoms = { drawDividerH = function() end }, Molecules = { layoutZoneA = function(_, _, w) return { rightW = w / 2 } end },
            HealthTab = { injuryList = function() return {} end, selectedExercise = function() return st.sel or "squats" end,
                exerciseInfo = function(_, id) return { id = id, name = id, stiff = {}, warn = st.warn } end } }
        load("health", fn(text, "function ZeD.HealthTab._renderExerciseInfo(panel, win, rx, ry, rw)")
            .. fn(text, "function ZeD.HealthTab._measureExerciseInfo(win, w, data)"), st.env)()
        st.H = st.env.ZeD.HealthTab
        st.newState = function(block) st.ex = { blockKey = block, avail = { squats = st.avail, curls = true } } end
        st.newState(nil)
        return st
    end
    local s, os = src("HealthTab.lua"), oldSrc("HealthTab.lua")
    local new, old = build(s), os and build(os) or nil
    local wn, wo = { _playerObj = {} }, { _playerObj = {} }
    local function both(f) f(new); if old then f(old) end end
    math.randomseed(8)
    local w, ok, okLays = 300, true, true
    for _ = 1, 2000 do
        local r = math.random(1, 14)
        if r == 1 then w = 300 + math.random(0, 3) * 20
        elseif r == 2 then local v = math.random() < 0.5; both(function(q) q.avail = v; q.newState(v and "tired" or nil) end)
        elseif r == 3 then local k = math.random(1, 3); both(function(q) q.T.scale = k end)
        elseif r == 4 then local v = (math.random() < 0.5) and { "too tired" } or {}; both(function(q) q.warn = v; q.newState("b" .. #v) end)
        elseif r == 5 then local v = math.random() < 0.5 and "curls" or "squats"; both(function(q) q.sel = v end)
        elseif r == 6 then both(function(q) q.newState("x") end) end
        local a = new.H._measureExerciseInfo(wn, w) .. "/" .. new.H._renderExerciseInfo({}, wn, 0, 0, w / 2) .. "/" .. new.drawn.h .. "/" .. wn._healthInfoW
        if old then
            local b = old.H._measureExerciseInfo(wo, w) .. "/" .. old.H._renderExerciseInfo({}, wo, 0, 0, w / 2) .. "/" .. old.drawn.h .. "/" .. wo._healthInfoW
            if a ~= b then ok = false end
            if new.lays ~= old.lays then okLays = false end
        end
    end
    if old then
        check("HEALTH the info block and its room, as before in 2,000 random frames", ok)
        check("HEALTH laid out no more and no less than before", okLays, new.lays .. " / " .. old.lays)
    end
    local joins = 0
    new.env.table = setmetatable({ concat = function(...) joins = joins + 1; return table.concat(...) end }, { __index = table })
    new.H._measureExerciseInfo(wn, w); new.H._renderExerciseInfo({}, wn, 0, 0, w / 2)
    joins = 0
    for _ = 1, 50 do new.H._measureExerciseInfo(wn, w); new.H._renderExerciseInfo({}, wn, 0, 0, w / 2) end
    check("HEALTH no key is joined while nothing changed", joins == 0, joins)
    new.newState("y")
    new.H._measureExerciseInfo(wn, w)
    check("HEALTH a new reading is compared again", joins > 0, joins)
    local lays = new.lays
    new.newState("y"); new.H._measureExerciseInfo(wn, w)
    check("HEALTH the same words are not laid out again", new.lays == lays, new.lays - lays)
    new.env.ZeD._trGen = 2; new.newState("y"); new.H._measureExerciseInfo(wn, w)
    check("HEALTH another language is", new.lays > lays, new.lays - lays)

    -- the tab's three reads: one a frame, each still on its own beat, on the real clock (ZeD_Refresh.lua)
    local at, frame = { body = {}, fill = {}, ex = {} }, 0
    local function read(k) return function() at[k][#at[k] + 1] = { f = frame, ms = NOW }; return {} end end
    local renv = { getTimestampMs = clock, ZeD = {}, EXERCISES = {}, canExercise = function() return true end, exerciseBlockKey = function() return nil end }
    load("refresh", src("ZeD_Refresh.lua"), renv)()
    renv.dueMs = renv.ZeD.Refresh.due
    renv.ZeD.HealthTab = { gatherData = read("body"), gatherFill = read("fill"), footerMode = function() end, closeMenu = function() end }
    renv.canExercise = read("ex")
    load("reads", fn(s, "local function exerciseState(win)") .. "\nfunction FRAME(win)\n"
        .. between(s, "    win._healthReadRun = ", s:find("    -- at rest, last frame's draw played back", 1, true) and "    -- at rest, last frame's draw played back"
            or "    ZeD.TabFill.begin(win, \"health\")") .. "\n    return exerciseState(win)\nend\n", renv)()
    local tab = { _playerObj = {} }
    renv.FRAME(tab)
    check("HEALTH the tab's first frame has all three", #at.body == 1 and #at.fill == 1 and #at.ex == 1)
    NOW = NOW + 60000   -- (the tab away a minute, then drawn for ten seconds at 120 fps)
    at.body, at.fill, at.ex = {}, {}, {}
    for f = 1, 1200 do frame = f; renv.FRAME(tab); NOW = NOW + 25 / 3 end
    local seen, two = {}, 0
    for _, k in ipairs({ "body", "fill", "ex" }) do
        for _, r in ipairs(at[k]) do if seen[r.f] then two = two + 1 end; seen[r.f] = true end
    end
    check("HEALTH never two reads in one frame", two == 0, two)
    check("HEALTH opened again: all three within three frames", at.body[1].f == 1 and at.fill[1].f == 2 and at.ex[1].f == 3)
    for k, n in pairs({ body = 40, fill = 20, ex = 40 }) do
        check("HEALTH each as often as before (" .. k .. ")", math.abs(#at[k] - n) <= 1, #at[k])
        local gap = 0
        for i = 2, #at[k] do gap = math.max(gap, at[k][i].ms - at[k][i - 1].ms) end
        check("HEALTH and no later than two frames (" .. k .. ")", gap <= 10000 / n + 17, gap)
    end
    -- (a frame as long as the beat: every read still gets its turn)
    at.body, at.fill, at.ex = {}, {}, {}
    for f = 1, 40 do frame = f; renv.FRAME(tab); NOW = NOW + 260 end
    check("HEALTH at a very low frame rate the fill and the exercises still come", #at.fill > 0 and #at.ex > 0, #at.fill .. " / " .. #at.ex)
end

print("speed_cards_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
