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
reveal()
say("buildings within " .. R .. " squares marked explored: " .. count)
local t, last = 0, count
local function keep()
    t = t + 1
    if t % 30 ~= 0 then return end
    reveal()
    if count > last then say("buildings marked explored: " .. count .. " (" .. (count - last) .. " new)"); last = count end
end
Events.OnTick.Add(keep)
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
    say(string.format("Angel to %s (%d,%d facing %s)", tostring(label), x, y, tostring(dir)))
end
local k = 0
local function later() k = k + 1; if k < 2 then return end; Events.OnTick.Remove(later); say("DONE") end
Events.OnTick.Add(later)
