-- ZeDUI/tools/qa/collections/look_see.lua  (Dec 22 2026, Build; tag lok; punch 325): See-through in every theme. Both
-- windows open, a whole screenshot of Light, High contrast and Dark at 100, 80 and 60 by day, then at 80 and 60 by
-- night; the surfaces' alpha checked on each, and each theme's own pick still there after going round the themes.
--   py -3 whole_run.py 0 --look look_see --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local St = ZeD.Settings
local THEMES = { "light", "hicon", "dark" }
local was, base0, solid0 = {}, ZeD.currentBase, St.solidInUse
for _, b in ipairs(THEMES) do was[b] = St.seeThroughIndex(b) end
local hour0 = getGameTime():getTimeOfDay()
local function set(b, k) ZeD.applyTheme(b); St.syncToModOptions(); St.setSeeThrough(k, b) end
local steps = {
    { 500, function()
        St.solidInUse = function() return false end   -- (the pointer resting on a window must not turn it solid)
        RT.pairOpen()
        for _, b in ipairs(THEMES) do say(b .. " starts at " .. tostring(St.seeThroughKeys[was[b]])) end
    end },
}
local function shoot(b, k, night)
    steps[#steps + 1] = { 1500, function() set(b, k) end }
    steps[#steps + 1] = { 1800, function()
        local pct, a = St.seeThroughKeys[k], ZeD.T.surf1.a
        check(ZeD.currentBase == b and math.abs(a - pct / 100) < 0.001, b .. " at " .. pct, "alpha " .. tostring(a))
        getCore():TakeFullScreenshot("look_see_" .. b .. "_" .. pct .. (night and "_night" or "") .. ".png")
    end }
end
for _, b in ipairs(THEMES) do for _, k in ipairs({ 1, 3, 5 }) do shoot(b, k) end end
steps[#steps + 1] = { 1500, function() getGameTime():setTimeOfDay(1) end }
steps[#steps + 1] = { 4000, function() end }
for _, b in ipairs(THEMES) do for _, k in ipairs({ 3, 5 }) do shoot(b, k, true) end end
steps[#steps + 1] = { 1500, function() set("light", 3); set("hicon", 2); set("dark", 4) end }
steps[#steps + 1] = { 500, function()
    ZeD.applyTheme("light"); local l = ZeD.T.surf1.a
    ZeD.applyTheme("hicon"); local h = ZeD.T.surf1.a
    ZeD.applyTheme("dark"); local d = ZeD.T.surf1.a
    check(math.abs(l - 0.8) < 0.001 and math.abs(h - 0.9) < 0.001 and math.abs(d - 0.7) < 0.001, "each theme keeps its own pick", l .. " " .. h .. " " .. d)
end }
steps[#steps + 1] = { 500, function()
    for _, b in ipairs(THEMES) do St.setSeeThrough(was[b], b) end
    ZeD.applyTheme(base0); St.syncToModOptions(); St.solidInUse = solid0
    getGameTime():setTimeOfDay(hour0)
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end }
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
