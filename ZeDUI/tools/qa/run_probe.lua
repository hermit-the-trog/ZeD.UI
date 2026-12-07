-- ZeDUI/tools/qa/run_probe.lua  (Dec 7 2026, QA; tag rpr): which call makes the game's own walk (ISWalkToTimedAction)
-- run? hell_move.lua's run went at walking pace with setRunning and setPathfindRunning set once. Each try walks about
-- 10 tiles along the drag strip and back and prints its speed in tiles a second (a walk is about 1.9). Prints only;
-- no checks. grep "ZEDQA rpr".
local TAG = "rpr"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local p = getPlayer()
local hx, hy = math.floor(p:getX()), math.floor(p:getY())
say("methods: setForceRun " .. type(p.setForceRun) .. ", setPathfindRunning " .. type(p.setPathfindRunning)
    .. ", setRunning " .. type(p.setRunning) .. ", setSprinting " .. type(p.setSprinting) .. ", setForceSprint " .. type(p.setForceSprint))
-- each try: before() once when the walk is queued, every() each frame while it walks
local TRIES = {
    { name = "walk", before = function() end, every = function() end },
    { name = "pathfindRunning once", before = function() p:setPathfindRunning(true) end, every = function() end },
    { name = "pathfindRunning every frame", before = function() end, every = function() p:setPathfindRunning(true) end },
    { name = "setRunning every frame", before = function() end, every = function() p:setRunning(true) end },
    { name = "setSprinting every frame", before = function() end, every = function() p:setSprinting(true) end },
    { name = "pathfindRunning + setRunning every frame", before = function() end,
      every = function() p:setPathfindRunning(true); p:setRunning(true) end },
    { name = "variable IsRunning every frame", before = function() end, every = function() p:setVariable("IsRunning", true) end },
}
local ti, st = 0, nil
local function clear()
    pcall(function() p:setPathfindRunning(false) end)
    pcall(function() p:setRunning(false) end)
    pcall(function() p:setSprinting(false) end)
    pcall(function() p:clearVariable("IsRunning") end)
end
local function tick()
    if not st then
        ti = ti + 1
        local t = TRIES[ti]
        if not t then
            Events.OnRenderTick.Remove(tick); clear()
            say("DONE")
            return
        end
        -- out to the east and back, alternating, from wherever the last try ended
        local tx = (math.fmod(ti, 2) == 1) and (hx + 10) or hx
        st = { t = t, tx = tx, ty = hy, t0 = getTimestampMs(), x0 = p:getX(), y0 = p:getY(), run = 0, n = 0, wait = 20 }
        pcall(t.before)
        pcall(function() ISTimedActionQueue.add(ISWalkToTimedAction:new(p, getCell():getGridSquare(tx, hy, 0))) end)
        return
    end
    pcall(st.t.every)
    st.n = st.n + 1
    local r = false
    pcall(function() r = p:isRunning() or p:isSprinting() end)
    if r then st.run = st.run + 1 end
    local dx, dy = p:getX() - (st.tx + 0.5), p:getY() - (st.ty + 0.5)
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= 1.6 or getTimestampMs() - st.t0 > 20000 then
        if st.done == nil then
            st.done = getTimestampMs()
            local secs = (st.done - st.t0) / 1000
            local went = math.sqrt((p:getX() - st.x0) ^ 2 + (p:getY() - st.y0) ^ 2)
            say(string.format("%s: %.1f tiles in %.1f s = %.2f tiles a second; running or sprinting in %d of %d frames",
                st.t.name, went, secs, went / math.max(0.1, secs), st.run, st.n))
            pcall(function() ISTimedActionQueue.clear(p) end)
            clear()
        end
        st.wait = st.wait - 1
        if st.wait <= 0 then st = nil end
    end
end
pcall(function() p:setGodMod(true); p:setZombiesDontAttack(true) end)
say("start at " .. hx .. "," .. hy)
Events.OnRenderTick.Add(tick)
