-- ZeDUI/tools/qa/ow_warm_look.lua  (Dec 23 2026, QA; tag ow_warm): IN GAME, single player, after zedqa_prelude.lua, rt_kit.lua and
-- gallery_scene_kit.lua (ow_warm_look.txt). A look at the place for the warming-up clip Hermit asked for on Dec 11 (row S92):
--   the lake cabin at 8609,14449 in January at dusk, snow laid, its wood stove burning; he stands out in the yard, wet and lightly
--   dressed, until the game itself has him cold (God Mode off, the clock run fast), then at the door, then by the stove.
-- Four pictures with both windows open on Temperature, and his core and skin at each. The numbers say how long each part takes on
-- the game's clock, which the clip has to fit. Only on the test's throwaway save. It puts back the weather, the month and God Mode.
if not (RT and SC) then error("ow_warm_look: rt_kit.lua and gallery_scene_kit.lua first") end
local Q = RT.make("ow_warm")
Q.maxMs = 520000
local p, S = RT.p, {}
local X, Y = 8609, 14449
local cm, gt = getClimateManager(), getGameTime()
local function th() return p:getBodyDamage():getThermoregulator() end
local function r1(v) return string.format("%.1f", v or 0) end
local function hands() local n = th():getNodeForType(BodyPartType.Hand_L); return n and n:getSkinCelcius() or 0 end
local function state(what)
    Q.say("NOTE " .. what .. ": core " .. r1(th():getCoreTemperature()) .. " C, hand " .. r1(hands()) .. " C, air " .. r1(cm:getAirTemperatureForCharacter(p)) ..
        " C, cold moodle " .. tostring(p:getMoodles():getMoodleLevel(MoodleType.HYPOTHERMIA)) .. ", clock " .. r1(gt:getTimeOfDay()) .. ", room " .. tostring(p:getSquare() and p:getSquare():getRoom() ~= nil))
end
local function fast(on) pcall(function() gt:setMultiplier(on and 20 or 1) end) end
local function shot(n) getCore():TakeFullScreenshot("zqa_ow_warm_" .. n .. ".png") end
local function hold()
    if S.snow then getCell():setSnowTarget(S.snow) end
    if S.at then SC.stand(S.at[1], S.at[2], 0, S.at[3]) end
end

Q.step(2, function()
    S.month, S.day, S.hour, S.god = gt:getMonth(), gt:getDay(), gt:getTimeOfDay(), p:isGodMod()
    SC.go(X, Y, 0, "S")
end)
Q.waitFor(30, 6000, function() return not SC.busy end, function(ok) Q.check(ok and getCell():getGridSquare(X, Y, 0) ~= nil, "set-up: he is at the lake cabin", "busy " .. tostring(SC.busy)) end)
Q.step(5, function()
    -- winter, dusk, snow; the stove burning
    gt:setMonth(0); gt:setDay(14); gt:setTimeOfDay(17.4)
    local f = cm:getClimateFloat(4); f:setEnableAdmin(true); f:setAdminValue(-9)
    f = cm:getClimateFloat(3); f:setEnableAdmin(true); f:setAdminValue(0.25)
    f = cm:getClimateBool(0); f:setEnableAdmin(true); f:setAdminValue(true)
    S.snow = 85
    Events.OnTick.Add(hold)
    -- the stove, and the doors between the house and the yard
    for x = X - 10, X + 14 do for y = Y - 10, Y + 14 do
        local sq = getCell():getGridSquare(x, y, 0)
        if sq then
            local l = sq:getObjects()
            for i = 0, l:size() - 1 do
                local o = l:get(i)
                if instanceof(o, "IsoFireplace") then
                    S.stove = { x, y }
                    o:setFuelAmount(600); o:setLit(true)
                    Q.say("NOTE " .. "stove at " .. x .. "," .. y .. ", lit " .. tostring(o:isLit()))
                elseif instanceof(o, "IsoDoor") or (instanceof(o, "IsoThumpable") and o:isDoor()) then
                    local n = o:getNorth()
                    local other = getCell():getGridSquare(n and x or x - 1, n and y - 1 or y, 0)
                    local inA, inB = sq:getRoom() ~= nil, other ~= nil and other:getRoom() ~= nil
                    Q.say("NOTE " .. "door at " .. x .. "," .. y .. " north " .. tostring(n) .. ", inside " .. tostring(inA) .. " and " .. tostring(inB))
                    if inA ~= inB then
                        local dx, dy = n and 0 or 1, n and 1 or 0
                        if inA then dx, dy = -dx, -dy end
                        -- (a door that opens toward the camera shows best)
                        if not S.door or dx + dy > 0 then S.door = { x = inA and (x + dx) or x, y = inA and (y + dy) or y, dx = dx, dy = dy, o = o } end
                    end
                end
            end
        end
    end end
    local d = S.door
    Q.check(S.stove ~= nil and d ~= nil, "set-up: the cabin has its stove and a door to the yard", d and ("out at " .. d.x .. "," .. d.y .. " toward " .. d.dx .. "," .. d.dy) or "no door")
    if not d then return end
    for k = 6, 2, -1 do
        local sq = getCell():getGridSquare(d.x + d.dx * k, d.y + d.dy * k, 0)
        if sq and sq:isFree(false) and not sq:getTree() then S.out = { d.x + d.dx * k + 0.5, d.y + d.dy * k + 0.5 }; break end
    end
    S.out = S.out or { d.x + 0.5, d.y + 0.5 }
    S.face = (d.dy > 0 and "N") or (d.dy < 0 and "S") or (d.dx > 0 and "W") or "E"
end)
Q.step(20, function()
    -- a shirt, jeans and boots, soaked; a pack on his back
    p:clearWornItems()
    SC.wear({ "Base.Shirt_Lumberjack", "Base.Trousers_JeanBaggy", "Base.Socks_Ankle", "Base.Shoes_ArmyBoots", "Base.Belt2", "Base.Bag_NormalHikingBag" })
    local w = p:getWornItems()
    for i = 0, w:size() - 1 do local it = w:get(i):getItem(); if instanceof(it, "Clothing") then it:setWetness(80) end end
    S.at = { S.out[1], S.out[2], S.face }
    p:setGodMod(false)
    RT.pairOpen()
    RT.charTab("thermal")
end)
Q.step(200, function() state("out in the yard, just come"); shot("0_yard") end)
Q.step(30, function() S.t0 = gt:getWorldAgeHours(); fast(true) end)
Q.waitFor(30, 9000, function() fast(true); return th():getCoreTemperature() < 35.2 or p:getMoodles():getMoodleLevel(MoodleType.HYPOTHERMIA) >= 2 end, function(ok)
    fast(false)
    Q.check(ok, "he gets cold for real out in the yard", r1(gt:getWorldAgeHours() - S.t0) .. " hours on the game's clock")
    gt:setTimeOfDay(17.6)
end)
Q.step(200, function() state("cold in the yard"); shot("1_cold_yard") end)
Q.step(30, function()
    pcall(function() if not S.door.o:IsOpen() then S.door.o:ToggleDoorSilent() end end)
    S.at = { S.door.x + 0.5, S.door.y + 0.5, S.face }
end)
Q.step(120, function() state("at the open door"); shot("2_door") end)
Q.step(30, function()
    pcall(function() if S.door.o:IsOpen() then S.door.o:ToggleDoorSilent() end end)
    S.at = { S.stove[1] + 1.5, S.stove[2] + 0.4, "W" }
    S.t0 = gt:getWorldAgeHours()
end)
Q.step(120, function() state("by the fire, just come"); shot("3_fire_cold"); end)
Q.step(30, function() fast(true) end)
Q.waitFor(30, 6000, function() fast(true); return th():getCoreTemperature() > 36.2 end, function(ok)
    fast(false)
    Q.check(ok, "he warms up by the fire", r1((gt:getWorldAgeHours() - S.t0) * 60) .. " minutes on the game's clock to a core of 36.2 C")
end)
Q.step(60, function() state("by the fire, warming"); shot("4_fire_half") end)
Q.step(30, function() fast(true) end)
Q.waitFor(30, 6000, function() fast(true); return th():getCoreTemperature() > 36.9 and hands() > 31 end, function(ok)
    fast(false)
    Q.check(ok, "he is warm again", r1((gt:getWorldAgeHours() - S.t0) * 60) .. " minutes on the game's clock")
end)
Q.step(60, function() state("warm"); shot("5_fire_warm") end)
Q.mark()
Q.step(60, function()
    Events.OnTick.Remove(hold)
    getCell():setSnowTarget(0)
    for _, i in ipairs({ 3, 4 }) do cm:getClimateFloat(i):setEnableAdmin(false) end
    cm:getClimateBool(0):setEnableAdmin(false)
    gt:setMonth(S.month); gt:setDay(S.day); gt:setTimeOfDay(S.hour)
    p:setGodMod(S.god)
end)
Q.start()
