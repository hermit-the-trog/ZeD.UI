-- ZeDUI/tools/qa/collections/look_beat.lua  (Dec 21 2026, Build; tag lok): the stall on a beat. The hitch hunt found a
-- stop of about 170 ms every 77 seconds in every run, the game alone too. This stands still with the windows shut
-- and writes each stop's time by the clock, so Java's flight recorder (--jfr) and Windows' counters (--perf) can say
-- what the game and the PC were doing then. Three parts: the game running, the game paused, running again: a beat
-- that keeps time through the pause follows the clock, not the game's world.
--   py -3 whole_run.py 0 --game --look look_beat --jfr --perf --gclog --wait
--   py -3 hitch_beat.py <the run's folder>
-- What the first watch found (Dec 21 2026, 2026-12-21_hitch_hunt.md): the stop is one hand-over of a finished picture
-- to the screen (glfwSwapBuffers) that takes 170 ms, in the second Windows' "System" process is busy and its network
-- adapter provider (NetAdapterCim) starts for the Delivery Optimization service. --arg poke: one part of 620 s, with
-- beat_poke.ps1 asking Windows about the network adapters at set moments, to see which asking brings the stop.
-- A stop's line:  BEAT <part> | <ms> | T+<ms since T0> | gaps (as look_hitch.lua)
-- grep "ZEDQA lok". Ends "ZEDQA lok DONE".
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now = getTimestampMs
local p = getPlayer()
local T0 = now()
local LONG = 60
local part, last, n, frames = nil, nil, 0, 0
local marks, mn = {}, 0
local hooks = {}
for _, e in ipairs({ "OnTickEvenPaused", "OnTick", "OnPlayerUpdate", "OnPreUIDraw", "OnPostUIDraw", "OnPostRender" }) do
    if Events[e] then
        local f = function() if mn < 60 then marks[mn + 1], marks[mn + 2] = e, now(); mn = mn + 2 end end
        Events[e].Add(f); hooks[#hooks + 1] = { e, f }
    end
end
local function frame()
    local t = now()
    if last and part then
        local d = t - last
        frames = frames + 1
        if d >= LONG then
            local g, prev = {}, last
            for i = 1, mn, 2 do
                local gap = marks[i + 1] - prev
                if gap >= 3 then g[#g + 1] = ">" .. marks[i] .. " " .. gap end
                prev = marks[i + 1]
            end
            if t - prev >= 3 then g[#g + 1] = ">end " .. (t - prev) end
            n = n + 1
            say(string.format("BEAT %s | %d ms | T+%d | gaps: %s", part, d, t - T0, table.concat(g, ", ")))
        end
    end
    mn, last = 0, t
end
local function speed(s) pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(s) end) end
local function windows(open)
    if ZeD_CharacterWindow and RT then
        if open then RT.pairOpen() else RT.pairShut() end
        return
    end
    for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do w:setVisible(open) end
end
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
step(0, function()
    say(string.format("T0 %d%06d", math.floor(T0 / 1000000), T0 % 1000000))
    say("mods on: " .. getActivatedMods():size() .. ", ZeD-GUI " .. ((ZeD_CharacterWindow ~= nil) and "on" or "off"))
    pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
    getCore():setFramerate(1)
    pcall(function() UIManager.getDebugConsole():setVisible(false) end)
    windows(false)
    speed(1)
end)
local function run(name, ms, before)
    step(1500, function() if before then before() end; part, last, frames = name, nil, 0; say("PART " .. name .. " starts T+" .. (now() - T0)) end)
    step(ms, function() say("PART " .. name .. " ends T+" .. (now() - T0) .. ", " .. frames .. " frames"); part = nil end)
end
if ZEDQA_LOOK_ARG == "poke" then
    -- one long part, for beat_poke.ps1 to ask Windows about the network adapters at set moments beside it
    run("running", 620000)
else
    run("running", 185000)
    run("paused", 170000, function() speed(0) end)
    run("running again", 100000, function() speed(1) end)
end
step(500, function() say("stops of " .. LONG .. " ms and over: " .. n) end)

local at, i, tick = now(), 1, nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        for _, h in ipairs(hooks) do pcall(function() Events[h[1]].Remove(h[2]) end) end
        say("DONE")
        return
    end
    if now() - at < s[1] then return end
    i, at = i + 1, now()
    local ok, e = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
