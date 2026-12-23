-- ZeDUI/tools/qa/collections/look_map.lua  (Dec 22 2026, Build; tag lok): what the first opening of the Maps tab and of the
-- Vehicle tab is made of, and what is left of it when the map was made ahead.
--   MAKE <step> <ms>       the parts of making a map
--   DRAW <n> <ms>          the engine's first draws of it, called by hand off the screen
--   OPEN <what> <ms>       the longest frame of the second after it opened, and the frames of 12 ms and over
--   PICS <n> pictures <ms> what the Vehicle tab's pictures take to load
--   py -3 whole_run.py 0 --look look_map --nodebug                     (--arg cold: the map is not made ahead)
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now, flr = getTimestampMs, math.floor
local p = getPlayer()
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local cold = tostring(ZEDQA_LOOK_ARG or "") == "cold"
local last, cur = nil, nil
local function frame()
    local t = now()
    if last and cur then
        local d = t - last
        if d > cur.worst then cur.worst = d end
        if d >= 12 then cur.list[#cur.list + 1] = tostring(d) end
    end
    last = t
end
local function open(what, fn, shut)
    step(500, function() cur = { worst = 0, list = {} }; fn() end)
    step(1000, function()
        say("OPEN " .. what .. " " .. cur.worst .. " ms (" .. table.concat(cur.list, " ") .. ")")
        cur = nil
        if shut then shut() end
    end)
end
-- the parts of making it, wrapped
local spent, depth = {}, 0
local function wrap(t, k, name)
    local f = t and t[k]
    if type(f) ~= "function" then say("no " .. name); return end
    t[k] = function(...)
        local t0 = now()
        depth = depth + 1
        local a, b, c = f(...)
        depth = depth - 1
        spent[#spent + 1] = string.rep("  ", depth) .. name .. " " .. (now() - t0)
        return a, b, c
    end
end
local mp = nil
if not cold then
    step(200, function()
        for k, f in pairs(MapUtils) do if type(f) == "function" then wrap(MapUtils, k, "MapUtils." .. k) end end
        wrap(ZeD.MapNotes, "bind", "MapNotes.bind"); wrap(ZeD.MapNotes, "migrate", "MapNotes.migrate")
        if ZeD.MapsSurvey then wrap(ZeD.MapsSurvey, "restyle", "MapsSurvey.restyle") end
        wrap(ZeD_WorldMap, "applyStyle", "applyStyle"); wrap(ZeD_WorldMap, "createChildren", "createChildren")
    end)
    step(500, function()
        local t0 = now()
        mp = ZeD_WorldMap:new(0, 0, 600, 700, p)
        mp:initialise()
        local t1 = now()
        mp:instantiate()
        say("MAKE all " .. (now() - t0) .. " ms, instantiate " .. (now() - t1))
        for _, s in ipairs(spent) do say("MAKE " .. s) end
        spent = {}
    end)
    step(500, function()
        mp.javaObject:setX(getCore():getScreenWidth() + 20)
        local n = 0
        local function draw()
            n = n + 1
            local t0 = now()
            local ok, e = pcall(function() mp.javaObject:render() end)
            say("DRAW " .. n .. " " .. (now() - t0) .. " ms" .. (ok and "" or " failed: " .. tostring(e)))
            if n >= 4 then Events.OnPreUIDraw.Remove(draw) end
        end
        Events.OnPreUIDraw.Add(draw)
    end)
    step(800, function() ZeD.MapsTab._drawerMap[0] = mp end)
end
step(300, function() RT.pairOpen() end)
step(1500, function() end)
open("the Maps tab", function() RT.worldTab("maps") end, function() RT.worldTab("loot") end)
open("the Maps tab again", function() RT.worldTab("maps") end, function() RT.worldTab("loot") end)
open("the map key", function() ISWorldMap.ToggleWorldMap(0) end, function() ISWorldMap.ToggleWorldMap(0) end)
open("the map key again", function() ISWorldMap.ToggleWorldMap(0) end, function() ISWorldMap.ToggleWorldMap(0) end)
local car, pics, picMs, picTop, get = nil, 0, 0, 0, nil
step(300, function()
    local sq = getCell():getGridSquare(flr(p:getX()) + 3, flr(p:getY()) + 1, 0)
    if sq then car = addVehicleDebug("Base.CarNormal", IsoDirections.S, nil, sq); car:repair() end
    get = Texture.getSharedTexture
    Texture.getSharedTexture = function(...)
        local t0 = getTimestampMs()
        local a = get(...)
        local d = getTimestampMs() - t0
        pics, picMs, picTop = pics + 1, picMs + d, math.max(picTop, d)
        return a
    end
end)
step(1500, function() RT.pairOpen() end)
open("the Vehicle tab", function() RT.worldTab("vehicle") end, function()
    say("PICS " .. pics .. " pictures " .. picMs .. " ms, the longest " .. picTop)
    RT.worldTab("loot")
end)
open("the Vehicle tab again", function() RT.worldTab("vehicle") end, function() RT.worldTab("loot"); Texture.getSharedTexture = get end)
pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
pcall(function() UIManager.getDebugConsole():setVisible(false) end)
pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(1) end)
local i, at, tick = 1, now() + 4000, nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        pcall(function() if car then car:permanentlyRemove() end end)
        say("VERDICT PASS")
        say("DONE")
        return
    end
    local t = now()
    if t - at < s[1] then return end
    i, at = i + 1, t
    local ok, e = pcall(s[2])
    if not ok then say("step " .. (i - 1) .. " failed: " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
