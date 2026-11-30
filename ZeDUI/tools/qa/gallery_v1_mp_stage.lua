-- ZeDUI/tools/qa/gallery_v1_mp_stage.lua  (Nov 17 2026, QA; ZeD-GUI 1.0 gallery, picture 75 "Playing on a Server"): on
-- the ADMIN client (gallery_v1_mp.txt), before the other players come. The old server pictures (mps_01 ... mps_11, Nov 5)
-- were taken seconds after a /teleportto: the map around the new spot had not streamed in yet, so half the screen was
-- black with only the squares by the character drawn. This stage:
--   1. daytime: the server's own clock to 11:00 (the shim's ZeDQA.time; the clients follow the server's clock, a
--      client-side setTimeOfDay is overwritten) and fed and rested (the shim's ZeDQA.fresh) so no moodle shows
--   2. the admin to a lit street in Muldraugh (the Sunstar motel strip on the main road, open ground, mp_open.lua's
--      first spot), the next spot if that square is inside a building or blocked
--   3. waits until the map is loaded around it: every square on rings 10, 25 and 40 squares out exists on the client,
--      three checks in a row, then ten seconds more for the lighting
-- grep "ZEDQA g1mst".
G1ST = {}
local G = G1ST
G.p = getPlayer()
G.SPOTS = { { 10600, 9800 }, { 10605, 10000 }, { 10610, 10400 } }
G.RINGS = { 10, 25, 40 }
function G.say(s) print("ZEDQA g1mst " .. tostring(s)) end
local Q = {}
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
-- poll: fn every n frames until it returns true, at most max times
local function poll(n, max, fn) Q[#Q + 1] = { n = n, fn = fn, poll = true, max = max, tries = 0 } end

function G.near(x, y) return math.abs(G.p:getX() - x) < 3 and math.abs(G.p:getY() - y) < 3 end
function G.loaded()
    local cell = getCell()
    local px, py = math.floor(G.p:getX()), math.floor(G.p:getY())
    local miss = 0
    for _, r in ipairs(G.RINGS) do
        for k = 0, 15 do
            local a = k * math.pi / 8
            local sq = nil
            pcall(function() sq = cell:getGridSquare(px + math.floor(r * math.cos(a)), py + math.floor(r * math.sin(a)), 0) end)
            if not sq then miss = miss + 1 end
        end
    end
    return miss
end

step(10, function()
    -- (Nov 30 2026: the 1.0 gallery's character; the server shows characters' names over heads)
    pcall(function() local d = G.p:getDescriptor(); d:setForename("Jon"); d:setSurname("Zomboid") end)
    if sendPlayerStatsChange then pcall(function() sendPlayerStatsChange(G.p) end) end
    G.say("name: " .. tostring(G.p:getDescriptor():getForename()) .. " " .. tostring(G.p:getDescriptor():getSurname()))
    pcall(function() sendClientCommand(G.p, "ZeDQA", "time", { h = 11.0 }) end)
    pcall(function() sendClientCommand(G.p, "ZeDQA", "fresh", {}) end)
    G.say(string.format("asked the server for 11:00 (client reads %.2f) and a fresh character", getGameTime():getTimeOfDay()))
end)
G.si = 1
G.placed = false
-- (each spot's steps made by a function with i as its argument, not inside the loop body)
local function addSpot(i)
    step(10, function()
        if G.placed then return end
        local s = G.SPOTS[i]
        G.si = i
        pcall(function() SendCommandToServer("/teleportto " .. s[1] .. "," .. s[2] .. ",0") end)
        G.say("teleport to " .. s[1] .. "," .. s[2])
    end)
    -- arrived (up to 15 s), then the square is checked
    poll(30, 30, function()
        if G.placed then return true end
        local s = G.SPOTS[i]
        return G.near(s[1], s[2])
    end)
    step(60, function()
        if G.placed then return end
        local sq = G.p:getCurrentSquare()
        local open = false
        pcall(function() open = sq ~= nil and sq:getBuilding() == nil and sq:isFree(false) end)
        if open then G.placed = true end
        G.say(string.format("at %d,%d: open ground %s", math.floor(G.p:getX()), math.floor(G.p:getY()), tostring(open)))
    end)
end
for i = 1, #G.SPOTS do addSpot(i) end
step(5, function() if not G.placed then G.say("FAIL no open spot; staying at the last one") end end)
-- the map around the spot: three clean checks in a row, up to 2 minutes
G.clean = 0
poll(60, 120, function()
    local miss = G.loaded()
    if miss == 0 then G.clean = G.clean + 1 else G.clean = 0 end
    if miss > 0 then G.say("squares not loaded yet on the rings: " .. miss) end
    return G.clean >= 3
end)
-- (Nov 30 2026, Build: the first spot put Jon on the planter's corner, bushes over his legs, and the street to the west was
-- never seen, black over half the picture) a square of open street near the spot: it and the squares the guest takes (up
-- to 6 to the right, 2 up and 3 down on screen) all street floor with nothing on them and no building; Jon moved there,
-- then a 720 (two full turns, a step every 12 ticks) so the street around is seen
function G.street(sq)
    if not sq then return false end
    local ok = false
    pcall(function()
        local fl = sq:getFloor()
        local nm = fl and fl:getSprite() and string.lower(tostring(fl:getSprite():getName())) or ""
        ok = sq:getBuilding() == nil and sq:isFree(false) and sq:getObjects():size() == 1 and nm:find("street", 1, true) ~= nil
    end)
    return ok
end
function G.openSpot(cx, cy, r)
    local cell = getCell()
    for d = 0, r do
        for dx = -d, d do
            for dy = -d, d do
                if math.max(math.abs(dx), math.abs(dy)) == d then
                    local x, y = cx + dx, cy + dy
                    local good = true
                    for ox = -1, 6 do
                        for oy = -2, 3 do
                            if good and not G.street(cell:getGridSquare(x + ox, y + oy, 0)) then good = false end
                        end
                    end
                    if good then return x, y end
                end
            end
        end
    end
    return nil
end
step(10, function()
    local x, y = G.openSpot(math.floor(G.p:getX()), math.floor(G.p:getY()), 20)
    if x then
        G.street_at = { x = x, y = y }
        pcall(function() SendCommandToServer("/teleportto " .. x .. "," .. y .. ",0") end)
        G.say("open street at " .. x .. "," .. y .. ": moved there")
    else
        G.say("FAIL no open street square within 20; staying")
    end
end)
poll(30, 30, function() return (not G.street_at) or G.near(G.street_at.x, G.street_at.y) end)
-- (Nov 30 2026: a building across the road stayed black: never visited) every building within 40 marked explored and its
-- squares seen, as gallery_v2_world.lua does in single player
step(30, function()
    local cell, n, done = getCell(), 0, {}
    local px, py = math.floor(G.p:getX()), math.floor(G.p:getY())
    for x = px - 40, px + 40, 2 do
        for y = py - 40, py + 40, 2 do
            local sq = cell:getGridSquare(x, y, 0)
            local b = sq and sq:getBuilding()
            local def = b and b:getDef()
            if def and not done[def] then
                done[def] = true; n = n + 1
                pcall(function() def:setAllExplored(true) end)
                pcall(function() def:setHasBeenVisited(true) end)
            end
        end
    end
    for z = 0, 1 do
        for x = px - 40, px + 40 do
            for y = py - 40, py + 40 do
                local sq = cell:getGridSquare(x, y, z)
                if sq then pcall(function() sq:setIsSeen(0, true) end) end
            end
        end
    end
    G.say("buildings within 40 marked explored: " .. n)
end)
G.spin = 0
poll(12, 40, function()
    G.spin = G.spin + 1
    local dirs = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
    pcall(function() G.p:setDir(IsoDirections[dirs[(G.spin - 1) % 8 + 1]]) end)
    return G.spin >= 17
end)
-- (Nov 30 2026: a patch 13 west and 10 north stayed black after the turn on the spot: out of sight from the road) a look
-- round: four points 14 squares out (the nearest open square to each), a 720 at each, then back on the spot
G.home = nil
G.ring = { { -14, -10 }, { 10, -14 }, { 14, 10 }, { -10, 14 } }
G.rk = 0
local function ringPoint(k)
    step(5, function()
        if not G.home then G.home = { x = math.floor(G.p:getX()), y = math.floor(G.p:getY()) } end
        local cell = getCell()
        local tx, ty = G.home.x + G.ring[k][1], G.home.y + G.ring[k][2]
        local fx, fy = nil, nil
        for d = 0, 5 do
            for dx = -d, d do for dy = -d, d do
                if not fx then
                    local sq = cell:getGridSquare(tx + dx, ty + dy, 0)
                    local ok = false
                    pcall(function() ok = sq ~= nil and sq:getBuilding() == nil and sq:isFree(false) end)
                    if ok then fx, fy = tx + dx, ty + dy end
                end
            end end
        end
        G.rk = k
        G.rt = fx and { x = fx, y = fy } or nil
        if fx then pcall(function() SendCommandToServer("/teleportto " .. fx .. "," .. fy .. ",0") end) end
        G.say("look round " .. k .. ": " .. tostring(fx) .. "," .. tostring(fy))
    end)
    poll(30, 20, function() return (not G.rt) or G.near(G.rt.x, G.rt.y) end)
    G["sp" .. k] = 0
    poll(10, 40, function()
        G["sp" .. k] = G["sp" .. k] + 1
        local dirs = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
        pcall(function() G.p:setDir(IsoDirections[dirs[(G["sp" .. k] - 1) % 8 + 1]]) end)
        return G["sp" .. k] >= 17
    end)
end
for k = 1, #G.ring do ringPoint(k) end
step(5, function()
    if G.home then pcall(function() SendCommandToServer("/teleportto " .. G.home.x .. "," .. G.home.y .. ",0") end) end
    G.say("look round done; back to " .. tostring(G.home and (G.home.x .. "," .. G.home.y)))
end)
poll(30, 20, function() return (not G.home) or G.near(G.home.x, G.home.y) end)
step(5, function() pcall(function() G.p:setDir(IsoDirections.S) end); G.say("720 turned at " .. math.floor(G.p:getX()) .. "," .. math.floor(G.p:getY())) end)
step(600, function()
    local miss = G.loaded()
    G.say((miss == 0 and "PASS" or "FAIL") .. string.format(" map loaded around %d,%d (%d of 48 ring squares missing) | time %.2f",
        math.floor(G.p:getX()), math.floor(G.p:getY()), miss, getGameTime():getTimeOfDay()))
    G1_SPOT = { x = math.floor(G.p:getX()), y = math.floor(G.p:getY()) }
    G.say("DONE")
end)

local qi, wait = 1, nil
local function tick()
    local s = Q[qi]
    if not s then Events.OnTick.Remove(tick); return end
    wait = (wait or s.n) - 1
    if wait > 0 then return end
    wait = nil
    local ok, r = pcall(s.fn)
    if not ok then G.say("ERR step " .. qi .. ": " .. tostring(r)) end
    if s.poll and ok and not r then
        s.tries = s.tries + 1
        if s.tries < s.max then return end
        G.say("poll at step " .. qi .. " gave up after " .. s.tries .. " tries")
    end
    qi = qi + 1
end
Events.OnTick.Add(tick)
G.say("start as " .. tostring(G.p:getUsername()))
