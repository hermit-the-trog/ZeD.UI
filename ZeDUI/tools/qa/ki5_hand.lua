-- ZeDUI/tools/qa/ki5_hand.lua  (Dec 2 2026, QA; tag ki5h): IN GAME WITH ZeD and KI5's vehicles, on the throwaway save
-- Saves/Sandbox/ZeD-Shots-KiFive only (ki5_run.ps1 -Hand, with zedqa_run -KeepOpen). Sets the stage for QA's own right-
-- clicks at the desktop controls (the game picks a vehicle from the real pointer, so a script can't): the M911 truck, the
-- M127 stake semi-trailer, the livestock trailer and the small cargo trailer on the drag strip, then a plain car with the
-- large utility trailer spawned right behind its hitch, for Attach Trailer by hand. Daylight, god mode, game running.
-- Each vehicle's screen middle is printed ("ZEDQA ki5h AT ..."). The game is left open; QA closes it.
-- grep "ZEDQA ki5h".
local TAG = "ki5h"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { i = 1, steps = {}, v = {} }
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local p = getPlayer()
local pn = 0

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-KiFive")
    say("world " .. tostring(w) .. (S.ok and "" or " NOT THE THROWAWAY: nothing staged"))
    pcall(function() p:setGodMod(true) end)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
end)

local LIST = {
    { key = "truck", script = "Base.82oshkoshM911" },
    { key = "stake", script = "Base.TrailerM127stake" },
    { key = "stock", script = "Base.TrailerKI5livestock" },
    { key = "cargo", script = "Base.TrailerKI5cargoSmall" },
    { key = "car",   script = "Base.CarNormal" },
}
for _, d in ipairs(LIST) do
    local st = {}
    step(5, function()
        if not S.ok or not ZEDQA_CAR_WAIT then return end
        ZEDQA_CAR_WAIT(d.script, TAG, function(car) S.v[d.key] = car; st.done = true end, function(why) st.why = why or "no vehicle"; st.done = true end, 6000)
    end)
    waitFor(3600, function() return st.done or not S.ok end, function()
        local v = S.v[d.key]
        if v then
            ZEDQA_CAR_KEEP = ZEDQA_CAR_KEEP or {}
            ZEDQA_CAR_KEEP[v] = true
            say(d.key .. " " .. d.script .. " at " .. math.floor(v:getX()) .. "," .. math.floor(v:getY()))
        else
            say(d.key .. " " .. d.script .. " NOT spawned: " .. tostring(st.why))
        end
    end)
end
-- the utility trailer behind the car's hitch: the car's "trailer" point, pushed back by the trailer's own front point
step(30, function()
    local car = S.v.car
    if not car then return end
    local ok, err = pcall(function()
        local hp = car:getAttachmentWorldPos("trailer", Vector3f.new())
        local fwd = car:getForwardVector(Vector3f.new())
        local sc = getScriptManager():getVehicle("Base.TrailerKI5utilityLarge")
        local fz = 0
        pcall(function() fz = math.abs(sc:getAttachmentById("trailerfront"):getOffset():z()) end)
        -- (forward vector x,z map to world x,y; the trailer's middle sits fz behind the hitch)
        local tx, ty = hp:x() - fwd:x() * (fz + 0.3), hp:y() - fwd:z() * (fz + 0.3)
        say("car hitch " .. math.floor(hp:x() * 10) / 10 .. "," .. math.floor(hp:y() * 10) / 10 .. "; trailer front " .. fz .. "; trailer at " .. math.floor(tx) .. "," .. math.floor(ty))
        local sq = getCell():getGridSquare(math.floor(tx), math.floor(ty), 0)
        local dir = car:getDir() or IsoDirections.N
        S.v.util = addVehicleDebug("Base.TrailerKI5utilityLarge", dir, nil, sq)
    end)
    if not ok then say("utility trailer: ERROR " .. tostring(err)) end
end)
step(120, function()
    for k, v in pairs(S.v) do
        local sx, sy = -1, -1
        pcall(function()
            sx = math.floor(isoToScreenX(pn, v:getX(), v:getY(), v:getZ()))
            sy = math.floor(isoToScreenY(pn, v:getX(), v:getY(), v:getZ()))
        end)
        say("AT " .. k .. " " .. tostring(v:getScript():getFullName()) .. " world " .. math.floor(v:getX()) .. "," .. math.floor(v:getY()) .. " screen " .. sx .. "," .. sy)
    end
    pcall(function()
        local near = ISVehicleTrailerUtils.getTowableVehicleNear(S.v.car:getSquare(), S.v.car, "trailer", "trailerfront")
        say("the game finds a trailer to hitch to the car: " .. tostring(near and near:getScript():getFullName()))
    end)
    say("STAGED: QA's right-clicks now; pause the game (speed 0) for 3 seconds to finish")
    S.t0, S.beat, S.pausedAt = getTimestampMs(), getTimestampMs(), nil
end)
-- QA at the controls: up to 25 minutes; a pause held 3 seconds ends it. A line every 5 seconds for the watchdog.
waitFor(10000000, function()
    local now = getTimestampMs()
    if now - S.beat > 5000 then
        S.beat = now
        local m = nil
        pcall(function() local c = getPlayerContextMenu(pn); m = c and c._zedMenu end)
        say("waiting " .. math.floor((now - S.t0) / 1000) .. " s; player " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()) .. "; menu " .. tostring(m and m.Type))
    end
    if getGameSpeed() == 0 then
        S.pausedAt = S.pausedAt or now
        if now - S.pausedAt > 3000 then return true end
    else
        S.pausedAt = nil
    end
    return now - S.t0 > 1500000
end, function()
    say("finished by " .. ((getGameSpeed() == 0) and "the pause" or "the 25 minutes"))
    pcall(function() setGameSpeed(1) end)
    for k, v in pairs(S.v) do
        pcall(function() if v:getVehicleTowing() then v:breakConstraint(true, false) end end)
    end
    for k, v in pairs(S.v) do
        pcall(function() ZEDQA_CAR_KEEP[v] = nil; v:permanentlyRemove() end)
    end
    say("vehicles taken away")
    say("DONE")
end)

local frames, waited = 0, 0
local function tick()
    local st = S.steps[S.i]
    if not st then Events.OnRenderTick.Remove(tick); return end
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn)
            if not ok then say("ERR step " .. (S.i - 1) .. " " .. tostring(err)) end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then say("ERR step " .. (S.i - 1) .. " " .. tostring(err)) end
    end
end
Events.OnRenderTick.Add(tick)
say("start (" .. #S.steps .. " steps)")
