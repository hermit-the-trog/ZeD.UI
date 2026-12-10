-- ZeDUI/tools/qa/gallery_v2_world.lua  (Nov 29 2026, QA; tag wld): makes the 1.0 gallery's NEW world look played in.
-- The old ZeD-QA save had been walked through for months; the new world (Saves/Sandbox/ZeD-Shots-Gallery, July 9
-- 1993, gallery_v2_newsave.lua) has not, and its first shoot showed two things no player sees after a few days:
--   1. every room Angel has never walked into draws solid black where the camera cuts a roof away (the street, the
--      laundromat, the house next door), so each building within 45 squares of him is marked explored and visited
--      (BuildingDef:setAllExplored, setHasBeenVisited; IsoBuilding:setAllExplored), again every half second, so a
--      script that moves him somewhere new gets the same;
--   2. the morning's weather was thick fog at the drag strip: fog, rain and cloud are held at 0 for the run (the
--      climate's admin values, as gallery_story_stage.lua's ST.climSet does for the store).
-- Runs right after zedqa_prelude.lua (and gallery_v2_tidy.lua) in every manifest of the new-world shoot (galw_body.ps1).
-- The run's world goes back to its fresh copy after. Prints "ZEDQA wld" lines and DONE.
local function say(s) print("ZEDQA wld " .. tostring(s)) end

-- weather: fog, precipitation and cloud held at 0
local held = 0
pcall(function()
    local cm = getClimateManager()
    for i = 0, cm:getFloatMax() - 1 do
        local v = cm:getClimateFloat(i)
        local l = tostring(v:getName()):lower()
        if l:find("fog", 1, true) or l:find("precip", 1, true) or l:find("cloud", 1, true) then
            v:setEnableAdmin(true)
            v:setAdminValue(0)
            held = held + 1
        end
    end
end)
pcall(function() getClimateManager():stopWeatherAndThunder() end)
say("weather: " .. held .. " climate values (fog, rain, cloud) held at 0")

-- zoom: one step closer than the game's own list (the director, Nov 29: "on 4K you can zoom in more if you add another
-- zoom level"). The game's 2x list stops at 25%; the steps below keep the quarter spacing the gallery scripts count in
-- (their zoomTo steps (now - target) / 0.25) and add 12.5% under it.
pcall(function() setZoomLevels(2.5, 2.25, 2.0, 1.75, 1.5, 1.25, 1.0, 0.75, 0.5, 0.25, 0.125) end)
pcall(function() say(string.format("zoom levels: down to %.3f (now %.2f)", getCore():getMinZoom(), getCore():getZoom(0))) end)

-- (Nov 30 2026, Build: the route map showed "a blank grid with no West Point streets or roads") the world map draws only
-- what the player has seen or knows; the new Jon has seen nearly nothing. Six days in, he knows his town: West Point
-- marked visited, the country round it known (WorldMapVisited, as the game's own map items do).
pcall(function()
    local wmv = WorldMapVisited.getInstance()
    wmv:setKnownInSquares(10200, 5600, 13800, 8600)
    wmv:setVisitedInSquares(11000, 6300, 12700, 7600)
    say("map: West Point visited (11000-12700 x 6300-7600), the country round it known")
end)

-- buildings: every one within R squares marked explored
local R, STEP = 45, 3
local done, count = {}, 0
local function reveal()
    local p = getPlayer()
    if not p then return end
    local cell = getCell()
    local px, py = math.floor(p:getX()), math.floor(p:getY())
    for x = px - R, px + R, STEP do
        for y = py - R, py + R, STEP do
            local sq = cell:getGridSquare(x, y, 0)
            local b = sq and sq:getBuilding()
            if b then
                local def = b:getDef()
                local key = def and (def:getX() .. "," .. def:getY()) or tostring(b)
                if not done[key] then
                    done[key] = true
                    count = count + 1
                    pcall(function() def:setAllExplored(true) end)
                    pcall(function() def:setHasBeenVisited(true) end)
                    pcall(function() b:setAllExplored(true) end)
                end
            end
        end
    end
end
-- (Nov 29 2026, set B's first pass on the new world: the grocery block and the Fossoil drew large black patches) the game
-- draws a square black until the player has seen it; a played world has seen most of a town, a new one only what is in
-- sight. Every square within 40 of Jon (ground, first and second floor) is marked seen, again whenever he has moved
-- more than 3 squares since the last pass.
local SEEN_R = 40
local seenAt = nil
local function markSeen()
    local p = getPlayer()
    if not p then return end
    local px, py = math.floor(p:getX()), math.floor(p:getY())
    if seenAt and math.abs(seenAt.x - px) <= 3 and math.abs(seenAt.y - py) <= 3 then return end
    seenAt = { x = px, y = py }
    local cell, n = getCell(), 0
    for z = 0, 2 do
        for x = px - SEEN_R, px + SEEN_R do
            for y = py - SEEN_R, py + SEEN_R do
                local sq = cell:getGridSquare(x, y, z)
                if sq then sq:setIsSeen(0, true); n = n + 1 end
            end
        end
    end
    print(string.format("ZEDQA wld seen: %d squares round %d,%d", n, px, py))
end
pcall(markSeen)
reveal()
say("buildings within " .. R .. " squares marked explored: " .. count)
local t, last = 0, count
local function keep()
    t = t + 1
    if t % 30 ~= 0 then return end
    pcall(markSeen)
    reveal()
    if count > last then say("buildings marked explored: " .. count .. " (" .. (count - last) .. " new)"); last = count end
end
Events.OnTick.Add(keep)
-- ---------------------------------------------------------------------------------------------------------------------
-- (Nov 29 2026, the director via Build: "turn on invisibility, God mode, and zombies don't attack", the text kept out of
-- every frame) all three on for the shoot; invisibility and zombies don't attack are held on (a script may turn God mode
-- off for a moment to let moodles come on, as zedqa_moodles.lua and the moodle pictures do, so God mode is only set here).
pcall(function()
    local p = getPlayer()
    p:setInvisible(true); p:setGodMod(true); p:setZombiesDontAttack(true)
end)
say("invisible, God mode and zombies don't attack: on")

-- (the director, Nov 29: "do a full 360, turn the character all the way around before they take a shot" ... "Make that a
-- 720. Spin around twice.") Two parts:
--   * whenever a script moves Angel to a new place (a jump of more than 4 squares), he turns all the way round twice,
--     a facing every 4 frames, and ends facing the way the script set; a script that sets a facing of its own during the
--     spin ends it there. Turning also lets his sight take in the whole place round him, as a player looking about.
--   * GAL_CHECK(name), called by every gallery shot helper just before its picture: the two turns at once (each facing,
--     twice), then a look round the scene: zombies within 25 squares (any that has not moved for 10 s is named FROZEN),
--     loose things on the ground within 10, broken furniture within 12, station wagons within 25, and any debug panel or
--     build line on the screen. One "ZEDQA wld check" line per picture; QA reads them with the picture.
local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local V = nil   -- the rooftop look in progress (GAL_VANTAGE, below)
local W = { spin = nil, last = nil, zpos = {}, t = 0, areas = {} }
local function startSpin(p)
    local final = p:getDir()
    W.spin = { i = 0, final = final, set = nil }
end
local function spinTick(p)
    local sp = W.spin
    if not sp then return end
    if sp.set and p:getDir() ~= sp.set then W.spin = nil; return end   -- the script set a facing of its own
    if W.t % 8 ~= 0 then return end
    sp.i = sp.i + 1
    if sp.i > #DIRS * 2 then
        pcall(function() p:setDir(sp.final) end)
        W.spin = nil
        return
    end
    local d = IsoDirections[DIRS[((sp.i - 1) % #DIRS) + 1]]
    pcall(function() p:setDir(d) end)
    sp.set = d
end
local function watchZombies(p)
    if W.t % 60 ~= 0 then return end
    local now = getTimestampMs()
    pcall(function()
        local l = getCell():getZombieList()
        local seen = {}
        for i = 0, l:size() - 1 do
            local z = l:get(i)
            local id = tostring(z:getOnlineID()) .. ":" .. tostring(z)
            seen[id] = true
            local e = W.zpos[id]
            local x, y = z:getX(), z:getY()
            if not e or math.abs(e.x - x) + math.abs(e.y - y) > 0.3 then W.zpos[id] = { x = x, y = y, since = now } end
        end
        for id in pairs(W.zpos) do if not seen[id] then W.zpos[id] = nil end end
    end)
end
function GAL_CHECK(name)
    local p = getPlayer()
    if not p then return end
    -- a picture asked for while Jon is up on a lookout: the look ends at once and he is put back where he stood first
    if V and V.abort then
        V.abort()
        print("ZEDQA wld check " .. tostring(name) .. ": the rooftop look was cut short for this picture (Jon put back first)")
    end
    local final = p:getDir()
    W.spin = nil
    for k = 1, #DIRS * 2 do pcall(function() p:setDir(IsoDirections[DIRS[((k - 1) % #DIRS) + 1]]) end) end
    pcall(function() p:setDir(final) end)
    pcall(function() p:setInvisible(true); p:setZombiesDontAttack(true) end)
    local px, py = p:getX(), p:getY()
    local notes = {}
    -- zombies
    local nz, frozen, dead = 0, {}, 0
    pcall(function()
        local l = getCell():getZombieList()
        local now = getTimestampMs()
        for i = 0, l:size() - 1 do
            local z = l:get(i)
            local d = math.sqrt((z:getX() - px) ^ 2 + (z:getY() - py) ^ 2)
            if d < 25 then
                if z:isDead() then dead = dead + 1 else
                    nz = nz + 1
                    local e = W.zpos[tostring(z:getOnlineID()) .. ":" .. tostring(z)]
                    if e and now - e.since > 10000 then frozen[#frozen + 1] = string.format("%.0f sq", d) end
                end
            end
        end
    end)
    notes[#notes + 1] = string.format("zombies within 25: %d (dead %d)%s", nz, dead, #frozen > 0 and (" | FROZEN " .. table.concat(frozen, ", ")) or "")
    -- loose things on the ground
    local items = {}
    pcall(function()
        for x = math.floor(px) - 10, math.floor(px) + 10 do
            for y = math.floor(py) - 10, math.floor(py) + 10 do
                local sq = getCell():getGridSquare(x, y, math.floor(p:getZ()))
                local wl = sq and sq:getWorldObjects()
                if wl then for i = 0, wl:size() - 1 do local it = wl:get(i):getItem(); if it then items[#items + 1] = it:getType() end end end
            end
        end
    end)
    if #items > 0 then
        local shown = {}
        for i = 1, math.min(#items, 8) do shown[#shown + 1] = items[i] end
        notes[#notes + 1] = "on the ground within 10: " .. #items .. " (" .. table.concat(shown, ", ") .. (#items > 8 and ", ..." or "") .. ")"
    end
    -- station wagons
    local wag = 0
    pcall(function()
        local seenV = {}
        for x = math.floor(px) - 24, math.floor(px) + 24, 2 do
            for y = math.floor(py) - 24, math.floor(py) + 24, 2 do
                local sq = getCell():getGridSquare(x, y, 0)
                local v = sq and sq:getVehicleContainer()
                if v and not seenV[v] then
                    seenV[v] = true
                    if string.find(tostring(v:getScriptName()), "StationWagon", 1, true) then wag = wag + 1 end
                end
            end
        end
    end)
    if wag > 0 then notes[#notes + 1] = "STATION WAGON within 25: " .. wag end
    -- broken furniture (counted, not taken away: GAL_TIDY takes it away at each staged place)
    if GAL_TIDY_COUNT then local nb = GAL_TIDY_COUNT(math.floor(px), math.floor(py), math.floor(p:getZ()), 12); if nb > 0 then notes[#notes + 1] = "BROKEN FURNITURE within 12: " .. nb end end
    -- debug panels and the build line on the screen
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e:isVisible() then
                local cls = e:getClass():getSimpleName()
                local t = e:getTable()
                local typ = t and t.Type
                if cls == "UIDebugConsole" or typ == "WaterMarkUI" or (typ and string.find(tostring(typ), "Debug", 1, true)) then
                    notes[#notes + 1] = "ON SCREEN: " .. tostring(typ or cls)
                end
            end
        end
    end)
    print(string.format("ZEDQA wld check %s: 720 turned, facing %s | %s", tostring(name), tostring(final), table.concat(notes, " | ")))
end
local function placeWatch()
    local p = getPlayer()
    if not p then return end
    W.t = W.t + 1
    local x, y = p:getX(), p:getY()
    if W.last and (math.abs(W.last.x - x) > 4 or math.abs(W.last.y - y) > 4) and not p:getVehicle() then
        -- a new part of town (30+ squares from every lookout so far): the rooftop look, once; a shorter move: the spin
        local far = true
        for _, a in ipairs(W.areas) do if math.abs(a.x - x) < 30 and math.abs(a.y - y) < 30 then far = false end end   -- (30: the West Point house, 45 from the Fossoil, gets its own look)
        if far and not V and W.t > 30 and not GAL_NO_LOOK then
            -- three seconds for the place to load before the look (the first try ran at once and found nothing loaded)
            W.areas[#W.areas + 1] = { x = x, y = y }
            W.pending = { x = x, y = y, at = W.t + 180 }
        elseif not V then startSpin(p) end
    end
    if W.pending and W.t >= W.pending.at then
        local pd = W.pending
        W.pending = nil
        if not V and math.abs(x - pd.x) < 12 and math.abs(y - pd.y) < 12 then GAL_VANTAGE(nil) end
    end
    W.last = { x = x, y = y }
    spinTick(p)
    watchZombies(p)
    if W.t % 30 == 0 then
        pcall(function() p:setInvisible(true); p:setZombiesDontAttack(true) end)
        -- the game's build line (WaterMarkUI) out of every frame (GAL_CHECK found it on screen in the first scout)
        pcall(function()
            local ui = UIManager.getUI()
            for i = 0, ui:size() - 1 do
                local e = ui:get(i)
                local t = e:getTable()
                if t and t.Type == "WaterMarkUI" and e:isVisible() then e:setVisible(false) end
            end
        end)
    end
    -- (Nov 29 2026, set C2 on the new world: three or four zombies drifted in on the car's and radios' noise and stood
    -- round Jon, harmless with zombies don't attack but reading as a crowd at his elbow) every second, any zombie within
    -- 7 squares that a scene did not stage (the story's customer line and its placed zombies, STORY.A; the mall lot's,
    -- marked galStaged by gallery_v3_stage.lua) is taken away
    if W.t % 60 == 0 then
        pcall(function()
            local keep = {}
            local A = STORY and STORY.A
            for _, list in ipairs({ A and A.queue or {}, A and A.zombies or {} }) do for _, z in ipairs(list) do keep[z] = true end end
            local l = getCell():getZombieList()
            local gone = {}
            for i = 0, l:size() - 1 do
                local z = l:get(i)
                local staged = false
                pcall(function() staged = z:getModData().galStaged == true end)
                if not keep[z] and not staged and not z:isDead() and math.abs(z:getX() - x) < 7 and math.abs(z:getY() - y) < 7 then gone[#gone + 1] = z end
            end
            for _, z in ipairs(gone) do pcall(function() z:removeFromWorld() end); pcall(function() z:removeFromSquare() end) end
            if #gone > 0 then print("ZEDQA wld zombies at Jon's elbow taken away: " .. #gone) end
        end)
    end
    -- (Nov 29 2026, the director: "What are the zombies nearby doing?" ... frozen zombies read as a test) every 8 s each
    -- zombie 9 to 35 squares from Jon that has stood still for 8 s walks to a spot a few squares off, as zombies shuffle
    -- about; the ones close by (a story's customer line, a staged scene) are left as their script set them
    if W.t % 480 == 0 then
        pcall(function()
            local l = getCell():getZombieList()
            local now = getTimestampMs()
            local k = 0
            for i = 0, l:size() - 1 do
                local z = l:get(i)
                local d = math.sqrt((z:getX() - x) ^ 2 + (z:getY() - y) ^ 2)
                local e = W.zpos[tostring(z:getOnlineID()) .. ":" .. tostring(z)]
                if not z:isDead() and d > 9 and d < 35 and e and now - e.since > 8000 then
                    k = k + 1
                    local a = (W.t / 480 + k * 2.4)
                    local tx, ty = math.floor(z:getX() + 4 * math.cos(a)), math.floor(z:getY() + 4 * math.sin(a))
                    pcall(function() z:setUseless(false) end)
                    pcall(function() z:pathToLocation(tx, ty, 0) end)
                end
            end
        end)
    end
end
Events.OnTick.Add(placeWatch)

-- GAL_VANTAGE(onDone): the director, Nov 29: "If you go up onto a rooftop, or the highest vantage point, is the easiest
-- way to clear the cloud vision." A new world draws every roof and upper floor Jon has not seen as black cloud. This
-- takes him up to the highest floor within 20 squares (a roof or a top storey, up to the 5th level), turns him all the way round
-- twice there over two seconds, waits three more, and brings him back where he stood, facing as he was; then onDone().
-- Logged "ZEDQA wld vantage". Scripts call it only where they wait for a place to settle (see gallery_v2_home_*.lua).
-- the highest free floor in each quarter round (px, py) within r: up to four lookouts, highest first
local function lookouts(px, py, r)
    local out = {}
    for _, q in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
        local best = nil
        for z = 5, 1, -1 do
            if best then break end
            for x = px, px + q[1] * r, q[1] do
                for y = py, py + q[2] * r, q[2] do
                    local sq = getCell():getGridSquare(x, y, z)
                    if sq and (sq:isSolidFloor() or sq:getFloor() ~= nil) and sq:isFree(false) then
                        local d = math.abs(x - px) + math.abs(y - py)
                        if not best or (best.z == z and d < best.d) then best = { x = x, y = y, z = z, d = d } end
                    end
                end
            end
        end
        if best then out[#out + 1] = best end
    end
    table.sort(out, function(a, b) return a.z > b.z end)
    return out
end
-- (Nov 29 2026, the director: "You have to go into each interior. So the character knows what they look like and then
-- they appear." ... "Do a full 720. Spin around twice. So there is no black tiles.") Every room of every building within
-- 28 squares: Jon steps into it and turns round twice, so the game has seen it; View cone opacity does not clear the
-- black (QA's test: at 0 the never-seen squares stay black).
local function roomsNear(px, py, r, cap)
    local out, seenB, seenR = {}, {}, {}
    local cell = getCell()
    for x = px - r, px + r, 3 do
        for y = py - r, py + r, 3 do
            local sq = cell:getGridSquare(x, y, 0)
            local b = sq and sq:getBuilding()
            local def = b and b:getDef()
            if def and not seenB[def] then
                seenB[def] = true
                local rooms = def:getRooms()
                for i = 0, rooms:size() - 1 do
                    local rd = rooms:get(i)
                    if not seenR[rd] and #out < cap then
                        seenR[rd] = true
                        local z = rd:getZ()
                        local cx, cy = math.floor((rd:getX() + rd:getX2()) / 2), math.floor((rd:getY() + rd:getY2()) / 2)
                        if math.abs(cx - px) <= r + 4 and math.abs(cy - py) <= r + 4 then
                            local spot = nil
                            for dx = 0, math.max(1, rd:getW()) do
                                if spot then break end
                                for dy = 0, math.max(1, rd:getH()) do
                                    local q = cell:getGridSquare(rd:getX() + ((dx + math.floor(rd:getW() / 2)) % math.max(1, rd:getW())),
                                        rd:getY() + ((dy + math.floor(rd:getH() / 2)) % math.max(1, rd:getH())), z)
                                    if q and q:getRoom() and q:isFree(false) then spot = { x = q:getX(), y = q:getY(), z = z, per = 116, room = true }; break end
                                end
                            end
                            if spot then out[#out + 1] = spot end
                        end
                    end
                end
            end
        end
    end
    return out
end
function GAL_VANTAGE(onDone)
    local p = getPlayer()
    if not p or V then if onDone then onDone() end; return end
    local px, py = math.floor(p:getX()), math.floor(p:getY())
    local spots = {}
    for _, s in ipairs(lookouts(px, py, 30)) do s.per = 116; spots[#spots + 1] = s end
    local nRoof = #spots
    local rooms = {}
    pcall(function() rooms = roomsNear(px, py, 30, 110) end)   -- (every floor; a main street block has more than 60 rooms)
    for _, s in ipairs(rooms) do spots[#spots + 1] = s end
    do
        -- a ring of ground spots round him too, 10 and 18 squares out (Dec 10 2026: always, not only where there is no roof)
        for _, r in ipairs({ 10, 18 }) do
            for k = 0, 7 do
                local a = k * math.pi / 4
                local x, y = math.floor(px + r * math.cos(a) + 0.5), math.floor(py + r * math.sin(a) + 0.5)
                local sq = getCell():getGridSquare(x, y, 0)
                if sq and sq:isFree(false) then spots[#spots + 1] = { x = x, y = y, z = 0, per = 116 } end
            end
        end
    end
    -- and last, a full 720 on his own spot
    spots[#spots + 1] = { x = px, y = py, z = math.floor(p:getZ()), per = 260, home = true }
    V = { back = { x = p:getX(), y = p:getY(), z = p:getZ(), dir = p:getDir() }, done = onDone, spots = spots, k = 0, st = 0, at = nil }
    say(string.format("look round from %d,%d: %d lookouts up high, %d rooms, %d spots in all", px, py, nRoof, #rooms, #spots))
    local vt
    local function finish(putBack)
        Events.OnTick.Remove(vt)
        local pl = getPlayer()
        local b = V.back
        if putBack then
            pl:setX(b.x); pl:setY(b.y); pl:setZ(b.z); pl:setLastX(b.x); pl:setLastY(b.y); pl:setLastZ(b.z)
            pcall(function() pl:setDir(b.dir) end)
            W.last = { x = b.x, y = b.y }
        end
        local cb = V.done; V = nil
        if cb then cb() end
    end
    V.abort = function() finish(V.at ~= nil) end
    local function goTo(s)
        local pl = getPlayer()
        pl:setX(s.x + 0.5); pl:setY(s.y + 0.5); pl:setZ(s.z)
        pl:setLastX(s.x + 0.5); pl:setLastY(s.y + 0.5); pl:setLastZ(s.z)
        V.at = s
        W.last = { x = s.x + 0.5, y = s.y + 0.5 }
    end
    vt = function()
        local pl = getPlayer()
        -- a script moved him meanwhile: stop and leave him where the script put him
        if V.at and (math.abs(pl:getX() - (V.at.x + 0.5)) > 1.5 or math.abs(pl:getY() - (V.at.y + 0.5)) > 1.5) then
            say("look round: a script moved Jon, it stops there")
            finish(false)
            return
        end
        if not V.at or V.st >= V.at.per then
            V.k = V.k + 1
            local s = V.spots[V.k]
            if not s then say("look round: done, back on his spot"); finish(true); return end
            V.st = 0
            goTo(s)
            return
        end
        V.st = V.st + 1
        -- two full turns
        -- (Dec 10 2026, the director: "you are only doing like maybe a quarter turn") a facing changed every 2 to 4 frames
        -- is faster than his body turns, so his sight never went all the way round: 7 frames a facing, 16 on his own spot
        local step = V.at.home and 16 or 7
        if V.st % step == 0 and V.st <= step * 16 then
            pcall(function() pl:setDir(IsoDirections[DIRS[((V.st / step - 1) % #DIRS) + 1]]) end)
        end
    end
    Events.OnTick.Add(vt)
end
function GAL_VANTAGE_BUSY() return V ~= nil end

-- GAL_GO(x, y, dir, label): a real place for the older capture sets. zedqa_prelude.lua starts every run on the Irvington
-- drag strip, an empty test ground (the director, Nov 29: "real places", "Make the shots interesting"); a one-line place
-- file after this one in a manifest (gallery_v2_home_*.lua) moves Angel to a place in West Point, and ZEDQA_HOME (called
-- by scripts that want "the QA home") takes him back there rather than to the strip.
function GAL_GO(x, y, dir, label)
    local p = getPlayer()
    if not p then return end
    pcall(function() local v = p:getVehicle(); if v then v:exit(p); triggerEvent("OnExitVehicle", p) end end)
    p:setX(x + 0.5); p:setY(y + 0.5); p:setZ(0)
    p:setLastX(x + 0.5); p:setLastY(y + 0.5); p:setLastZ(0)
    pcall(function() p:setDir(IsoDirections[dir or "S"]) end)
    GAL_HOME_AT = { x = x, y = y, dir = dir, label = label }
    ZEDQA_HOME = function(tag)
        local pl = getPlayer()
        if not pl then return false end
        if math.abs(pl:getX() - (x + 0.5)) <= 3 and math.abs(pl:getY() - (y + 0.5)) <= 3 then return false end
        print("ZEDQA wld home " .. tostring(tag) .. ": back to " .. tostring(label))
        GAL_GO(x, y, dir, label)
        return true
    end
    say(string.format("Jon to %s (%d,%d facing %s)", tostring(label), x, y, tostring(dir)))
end
-- the run's first place gets the rooftop look before the scripts after this one start (DONE comes after it)
local k = 0
local function later()
    k = k + 1
    if k < 30 then return end
    Events.OnTick.Remove(later)
    local p = getPlayer()
    if p then W.areas[#W.areas + 1] = { x = p:getX(), y = p:getY() } end
    if GAL_NO_LOOK then say("the rooftop look is off for this run (GAL_NO_LOOK)"); say("DONE"); return end
    GAL_VANTAGE(function() say("DONE") end)
end
Events.OnTick.Add(later)
