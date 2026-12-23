-- ZeDUI/tools/qa/collections/look_drops.lua  (Dec 22 2026, Build; tag lok): the drop hunt's scenes. Hermit: "I don't want to
-- see drops like I see now, 120 -> 27-56 -> 120. Catch drops over 30 frames."
-- Real play the release test has none of: a town run and driven through with the windows shut and open, shops, a crate
-- looted and filled again, a list of 400 things scrolled, a floor of 100 things, 30 dead in reach, 100 zombies round the
-- character, 20 of them falling, the map, time fast forward, and six pictures (what a test that takes pictures does to
-- the readout). Works with ZeD-GUI on or off (--game). Capped at the player's own 120 a second unless told "free".
--   py -3 whole_run.py 0 --look look_drops --watch --nodebug               all the scenes, the causes named by the catcher
--   py -3 whole_run.py 0 --look look_drops --watch --nodebug --game        the same with the game's own windows
--   py -3 whole_run.py 0 --look look_drops --watch --nodebug --arg town    one part: town, piles, hover, crowd, map, time, pics, still
--   ... --arg town,free                                                    with no cap on the frames
-- For each scene a line:
--   SCENE <name> | <fps> | lowest second | seconds of 90 frames or fewer | the slowest frame | frames of 17 and 34 ms and over |
--         every second's frames in order
-- and with the catcher on (frame_watch.lua) its DROP and LONG lines say what each was: drops.py <the run's folder> --scenes
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now, flr = getTimestampMs, math.floor
local p = getPlayer()
local zed = ZeD_CharacterWindow ~= nil and RT ~= nil
local ARG = "," .. (ZEDQA_LOOK_ARG or "all") .. ","
local FREE = ARG:find(",free,", 1, true) ~= nil
if ARG == ",free," then ARG = ",all," end
local function want(n) return ARG:find(",all,", 1, true) ~= nil or ARG:find("," .. n .. ",", 1, true) ~= nil end

-- ------------------------------------------------------------------ the frame, the second, the scene
local S, last, glide = nil, nil, nil
-- a pointer of the script's own (the real one is Hermit's): what the windows read as the pointer, at a place on the screen
local point, sweep, realX, realY, realOver = nil, nil, getMouseX, getMouseY, ISUIElement.isMouseOver
local function pointer(x, y)
    sweep = nil
    if not x then
        if point then getMouseX, getMouseY, ISUIElement.isMouseOver = realX, realY, realOver; point = nil end
        return
    end
    if not point then
        getMouseX = function() return point[1] end
        getMouseY = function() return point[2] end
        ISUIElement.isMouseOver = function(self) return self.javaObject ~= nil and self:isPointOver(point[1], point[2]) == true end
    end
    point = { flr(x), flr(y) }
end
local totals = {}
local function label(s) say("AT " .. (S and S.name or "between") .. " / " .. s) end
local function scene(name)
    S = { name = name, n = 0, sum = 0, worst = 0, f17 = 0, f34 = 0, secs = 0, under = 0, low = 9999, list = {}, sn = 0, s0 = now(), t0 = now() }
    last = nil
    if ZEDQA_FW and ZEDQA_FW.uiReset then ZEDQA_FW.uiReset() end
    if ZEDQA_FW and ZEDQA_FW.scene then ZEDQA_FW.scene(name) end
    label("start")
end
local function sceneEnd()
    if not S then return end
    if ZEDQA_FW and ZEDQA_FW.scene then ZEDQA_FW.scene(nil) end
    local w1 = now()        -- (its start and end by the clock, for jfr_scenes.py: a run with --jfr)
    say(string.format("CLOCK %d%06d %d%06d | %s", flr(S.t0 / 1000000), S.t0 % 1000000, flr(w1 / 1000000), w1 % 1000000, S.name))
    if S.n > 0 then
        local fps = flr(S.n * 1000 / math.max(1, S.sum) + 0.5)
        local W = ZEDQA_FW
        local ui = W and W.uiN and W.uiN > 0 and string.format("interface %.2f ms a redraw, %d at most", W.uiSum / W.uiN, W.uiMax) or "interface ?"
        say(string.format("SCENE %s | %d fps | lowest second %d | seconds of 90 or fewer %d of %d | slowest %d ms | frames of 17 ms and over %d, 34 and over %d | %s | %s",
            S.name, fps, S.low == 9999 and fps or S.low, S.under, S.secs, S.worst, S.f17, S.f34, ui, table.concat(S.list, " ")))
        totals[#totals + 1] = string.format("%s | %d fps, lowest %d, %d of %d seconds under, slowest %d ms", S.name, fps, S.low == 9999 and fps or S.low, S.under, S.secs, S.worst)
    end
    S = nil
    say("AT between")
end
local function frame()
    local t = now()
    if glide and last then          -- the character moved by the clock, a real run's or a car's speed (no Lua call makes a walk-to run)
        local v = (t - last) / 1000
        if v > 0.2 then v = 0.2 end
        local x, y = p:getX() + glide[1] * v, p:getY() + glide[2] * v
        pcall(function() p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0) end)
    end
    if sweep and point then         -- the pointer drawn from one height to another and back
        local f = ((t - sweep.t0) % sweep.ms) / sweep.ms
        f = f < 0.5 and f * 2 or 2 - f * 2
        point[2] = flr(sweep.y0 + (sweep.y1 - sweep.y0) * f)
    end
    if last and S then
        local d = t - last
        S.n, S.sum, S.sn = S.n + 1, S.sum + d, S.sn + 1
        if d > S.worst then S.worst = d end
        if d >= 17 then S.f17 = S.f17 + 1 end
        if d >= 34 then S.f34 = S.f34 + 1 end
        if t - S.s0 >= 1000 then
            local fps = flr(S.sn * 1000 / (t - S.s0) + 0.5)
            S.secs = S.secs + 1
            if fps <= 90 then S.under = S.under + 1 end
            if fps < S.low then S.low = fps end
            S.list[#S.list + 1] = tostring(fps)
            S.sn, S.s0 = 0, t
        end
    end
    last = t
end

-- ------------------------------------------------------------------ what the scenes are made of
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function waitFor(most, cond) steps[#steps + 1] = { most, function() end, cond } end
local function windows(open)
    if zed then
        if open then RT.pairOpen() else RT.pairShut() end
        return
    end
    for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do
        w:setVisible(open)
        if open then w.isCollapsed = false; w.pin = true; w:clearMaxDrawHeight() end
    end
end
-- (Dec 23 2026: with the game alone there is no kit, and the game's own call moves only the speed's index: time went on at
-- its normal pace, and the game looked faster than it is. The multiplier is set too, as the game's buttons do)
local MULT = { [0] = 1, [1] = 1, [2] = 5, [3] = 20, [4] = 40 }
local function speed(n)
    if ZEDQA_SPEED then return ZEDQA_SPEED(n) end
    pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(n) end)
    pcall(function() getGameTime():setMultiplier(MULT[n] or 1) end)
    local tm = "?"
    pcall(function() tm = tostring(getGameTime():getTrueMultiplier()) end)
    print("ZEDQA lok speed " .. n .. ", the game's true multiplier " .. tm)
end
local function put(x, y) pcall(function() p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0) end) end
local function square(x, y) return getCell():getGridSquare(flr(x), flr(y), 0) end
local THINGS = { "Base.Nails", "Base.Plank", "Base.TinnedBeans", "Base.Bandage", "Base.Screwdriver", "Base.Hammer", "Base.Book", "Base.Battery",
    "Base.Pen", "Base.Socks_Ankle", "Base.Apple", "Base.Lighter", "Base.RippedSheets", "Base.Wire", "Base.DuctTape", "Base.Axe", "Base.Pistol",
    "Base.Saucepan", "Base.Tshirt_DefaultTEXTURE", "Base.Bullets9mm", "Base.WaterBottle", "Base.Needle", "Base.Crowbar", "Base.Magazine",
    "Base.Notebook", "Base.Pop", "Base.Crisps", "Base.Belt2", "Base.Shoes_Black", "Base.Hat_BaseballCap", "Base.Garbagebag", "Base.Matches",
    "Base.Candle", "Base.Soap2", "Base.Towel", "Base.KitchenKnife", "Base.Spoon", "Base.Pan", "Base.Rope", "Base.Doll" }
local function thing(i) return THINGS[(i - 1) % #THINGS + 1] end
local made = { objs = {}, floor = {}, zeds = {}, bodies = {}, bag = {} }
local function crate(x, y, n)
    local sq, o = square(x, y), nil
    if not sq then return nil end
    pcall(function()
        o = IsoObject.new(getCell(), sq, "carpentry_01_16")
        o:createContainersFromSpriteProperties()
        sq:AddTileObject(o)
        o:getContainer():setExplored(true)
    end)
    if not (o and o:getContainer()) then return nil end
    made.objs[#made.objs + 1] = o
    for i = 1, n do pcall(function() o:getContainer():AddItem(thing(i)) end) end
    return o:getContainer()
end
local function onFloor(n, r)
    for i = 1, n do
        local sq = square(p:getX() + (i % (2 * r + 1)) - r, p:getY() + (flr(i / (2 * r + 1)) % (2 * r + 1)) - r)
        if sq then pcall(function() made.floor[#made.floor + 1] = sq:AddWorldInventoryItem(thing(i), (i * 7 % 90) / 100, (i * 13 % 90) / 100, 0) end) end
    end
end
local function body(x, y)
    local sq = square(x, y)
    if not sq then return end
    pcall(function()
        local z = createZombie(sq:getX() + 0.5, sq:getY() + 0.5, 0, nil, 0, IsoDirections.S)
        pcall(function() z:dressInRandomOutfit() end)
        pcall(function() z:DoZombieInventory() end)
        local b = IsoDeadBody.new(z, false)
        pcall(function() z:removeFromWorld() end)
        pcall(function() z:removeFromSquare() end)
        if b then made.bodies[#made.bodies + 1] = b end
    end)
end
local function zombies(n, r)
    local got = 0
    for i = 1, 40 do
        if got >= n then break end
        local a = i * 0.9
        local x, y = p:getX() + math.cos(a) * (r + i % 7), p:getY() + math.sin(a) * (r + i % 7)
        if square(x, y) then
            pcall(function()
                local l = addZombiesInOutfit(flr(x), flr(y), 0, math.min(10, n - got), nil, 50)
                for k = 0, l:size() - 1 do made.zeds[#made.zeds + 1] = l:get(k); got = got + 1 end
            end)
        end
    end
    return got
end
local function clear()
    for _, it in ipairs(made.bag) do pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end) end
    for _, z in ipairs(made.zeds) do pcall(function() z:removeFromWorld(); z:removeFromSquare() end) end
    for _, b in ipairs(made.bodies) do pcall(function() b:getSquare():removeCorpse(b, false) end) end
    for _, o in ipairs(made.objs) do pcall(function() o:getSquare():transmitRemoveItemFromSquare(o) end) end
    for _, it in ipairs(made.floor) do pcall(function() local w = it:getWorldItem(); w:getSquare():transmitRemoveItemFromSquare(w); w:getSquare():removeWorldObject(w) end) end
    made = { objs = {}, floor = {}, zeds = {}, bodies = {}, bag = {} }
end
local function list()        -- the World window's list, or the game's own
    if zed then return RT.ww() and RT.ww()._mainContent end
    return getPlayerLoot(0).inventoryPane
end
local function pick(inv)
    if zed then pcall(ZeD_WorldWindow.selectContainer, inv, 200, 0); return end
    pcall(function()
        local w = getPlayerLoot(0)
        w:refreshBackpacks()
        for _, b in ipairs(w.backpacks) do if b.inventory == inv then w:selectContainer(b) end end
    end)
end
local function press(content, id)       -- ZeD's own button in a list's band, pressed as a click presses it
    local cc = content and content._cc
    for i, h in ipairs(cc and cc.hits or {}) do
        if h.spec and h.spec.id == id then
            if not h.spec.enabled then return tostring(h.spec.label) .. " is off" end
            ZeD.ContainerControls.press(content, i)
            return tostring(h.spec.label) .. " pressed"
        end
    end
    return "no button " .. id
end
local function busy()
    local q = nil
    pcall(function() q = ISTimedActionQueue.getTimedActionQueue(p) end)
    return q ~= nil and q.queue ~= nil and #q.queue > 0
end
local function allOf(inv) local o = {}; pcall(function() local l = inv:getItems(); for i = 0, l:size() - 1 do o[#o + 1] = l:get(i) end end); return o end

-- ------------------------------------------------------------------ the scenes
local HOME = { p:getX(), p:getY() }
if want("still") then
    step(500, function() windows(false) end)
    step(2500, function() scene("standing, windows shut") end)
    step(10000, function() sceneEnd(); windows(true) end)
    step(1500, function() scene("standing, windows open") end)
    step(10000, function() sceneEnd() end)
    step(300, function() scene("the windows opened and shut, six times") end)
    for _ = 1, 6 do
        step(700, function() windows(false) end)
        step(700, function() windows(true) end)
    end
    step(700, function() sceneEnd(); windows(false) end)
end
if want("pics") then
    step(2500, function() scene("standing, a 4K picture taken every four seconds") end)
    for i = 1, 6 do
        step(4000, function() label("picture " .. i); pcall(function() getCore():TakeFullScreenshot("zlok_drops_" .. i .. ".png") end) end)
    end
    step(4000, function() sceneEnd() end)
end
if want("piles") then
    local big, small
    step(1000, function() windows(true) end)
    step(1000, function() big = crate(HOME[1] + 1, HOME[2], 400); small = crate(HOME[1] - 1, HOME[2], 40) end)
    step(1500, function() scene("a crate of 400 things opened"); pick(big) end)
    step(3000, function() sceneEnd(); scene("400 things scrolled from top to bottom and back") end)
    for i = 1, 60 do step(80, function() local c = list(); pcall(function() c:onMouseWheel(i <= 30 and 3 or -3) end) end) end
    step(500, function() sceneEnd(); scene("400 things, just looking") end)
    step(6000, function() sceneEnd(); pick(small) end)
    step(1500, function()
        scene("a crate of 40 emptied into the bag")
        for _, it in ipairs(allOf(small)) do made.bag[#made.bag + 1] = it end
        if zed then label(press(list(), "take")) else pcall(function() list():lootAll() end) end
    end)
    waitFor(40000, function() return not busy() end)
    step(300, function()
        local n = 0
        for _, it in ipairs(made.bag) do if it:getContainer() == p:getInventory() then n = n + 1 end end
        sceneEnd(); say("in the bag now: " .. n .. " of " .. #made.bag)
    end)
    step(1000, function()
        scene("those 40 put back, one after another")
        for _, it in ipairs(made.bag) do
            if it:getContainer() == p:getInventory() then pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(p, it, p:getInventory(), small)) end) end
        end
    end)
    waitFor(40000, function() return not busy() end)
    step(300, function() sceneEnd() end)
    step(300, function() onFloor(108, 1) end)
    step(2000, function() scene("108 things on the floor in reach, windows open") end)
    step(8000, function() sceneEnd() end)
    step(300, function() for i = 1, 30 do body(HOME[1] - 2 + i % 5, HOME[2] - 2 + flr(i / 5) % 5) end end)
    step(2500, function() scene("30 dead in reach too, windows open") end)
    step(8000, function() sceneEnd(); scene("stepping about among them, windows open") end)
    for i = 1, 16 do step(500, function() put(HOME[1] + (i % 4 < 2 and 1 or 0), HOME[2] + (i % 2)) end) end
    step(500, function() sceneEnd(); put(HOME[1], HOME[2]); clear() end)
    step(1500, function() windows(false) end)
end
if want("hover") then
    -- what a player does most with a window open: the pointer resting on a thing (its card or hint comes up) and drawn down the list
    local big
    step(1000, function() windows(true) end)
    step(1000, function() big = crate(HOME[1] + 1, HOME[2], 120); pick(big) end)
    step(2500, function()
        local c = list()
        scene("the pointer resting on a thing in a list of 120")
        if c then pointer(c:getAbsoluteX() + c:getWidth() * 0.4, c:getAbsoluteY() + c:getHeight() * 0.5) end
    end)
    step(6000, function()
        sceneEnd()
        scene("the pointer drawn down and up that list")
        local c = list()
        if c and point then sweep = { t0 = now(), ms = 6000, y0 = c:getAbsoluteY() + c:getHeight() * 0.2, y1 = c:getAbsoluteY() + c:getHeight() * 0.9 } end
    end)
    step(12000, function() sceneEnd(); pointer(nil); clear() end)
    step(1500, function() windows(false) end)
end
if want("crowd") then
    step(500, function() local n = zombies(100, 9); say("zombies put round the character: " .. n) end)
    step(4000, function() scene("100 zombies round the character, windows shut") end)
    step(10000, function() sceneEnd(); windows(true) end)
    step(1500, function() scene("100 zombies round the character, windows open") end)
    step(10000, function() sceneEnd(); windows(false) end)
    step(1500, function() scene("20 of them fall, one every third of a second") end)
    for i = 1, 20 do step(330, function() local z = made.zeds[i * 3]; if z then pcall(function() z:setHealth(0); z:Kill(p) end) end end) end
    step(2500, function() sceneEnd(); clear() end)
end
if want("map") then
    for i = 1, 2 do
        step(2000, function() scene("the map opened and closed, time " .. i); pcall(function() ISWorldMap.ToggleWorldMap(0) end) end)
        step(3500, function() label("closing"); pcall(function() ISWorldMap.ToggleWorldMap(0) end) end)
        step(2000, function() sceneEnd() end)
    end
end
if want("time") then
    for _, s in ipairs({ 3, 4 }) do
        step(1000, function() windows(false) end)
        step(1000, function() scene("time at speed " .. s .. ", windows shut"); speed(s) end)
        step(8000, function() sceneEnd(); windows(true) end)
        step(1000, function() scene("time at speed " .. s .. ", windows open") end)
        step(8000, function() sceneEnd(); speed(1); windows(false) end)
    end
end
if want("town") then
    -- Louisville's straight road at x 12599, y 966 to 2388
    step(1000, function() windows(false); put(12599.5, 1000.5) end)
    step(20000, function() say("in town: " .. flr(p:getX()) .. "," .. flr(p:getY()) .. ", square " .. tostring(square(p:getX(), p:getY()) ~= nil)) end)
    for _, r in ipairs({ { "running", 6, 15000 }, { "driving speed", 17, 15000 } }) do
        for _, open in ipairs({ false, true }) do
            step(500, function() windows(open) end)
            step(1500, function() scene(r[1] .. " through town, windows " .. (open and "open" or "shut")); glide = { 0, r[2] } end)
            step(r[3], function() glide = nil; sceneEnd() end)
        end
    end
    step(500, function() windows(true); put(12617.5, 1500.5) end)
    step(12000, function() scene("walking through the shops, windows open"); glide = { 0, 3 } end)
    step(20000, function() glide = nil; sceneEnd(); windows(false); say("ends at " .. flr(p:getX()) .. "," .. flr(p:getY())); put(HOME[1], HOME[2]) end)
    step(6000, function() end)
end
step(500, function()
    clear(); speed(1); glide = nil; pointer(nil)
    for _, t in ipairs(totals) do say("TOTAL " .. t) end
    say("errors at the end: " .. tostring(getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or "?"))
end)

-- ------------------------------------------------------------------ the run
local a = getActivatedMods()
say("mods on: " .. a:size() .. ", ZeD-GUI " .. (zed and "on" or "off") .. ", parts " .. ARG .. ", frames " .. (FREE and "free" or "capped at the player's own"))
pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
if FREE then getCore():setFramerate(1) end
pcall(function() UIManager.getDebugConsole():setVisible(false) end)
speed(1)
local i, at, tick = 1, now(), nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        say("DONE")
        return
    end
    local t = now()
    if s[3] then
        local ok, done = pcall(s[3])
        if not (ok and done) and t - at < s[1] then return end
    elseif t - at < s[1] then return end
    i, at = i + 1, t
    local ok, e = pcall(s[2])
    if not ok then say("step " .. (i - 1) .. " failed: " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
