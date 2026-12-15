-- ZeDUI/tools/qa/collections/look_chrome.lua  (Dec 14 2026, Build; tag lok): where the interface's time goes with ZeD's
-- windows shut and open: the whole interface (the game's too, OnPreUIDraw to OnPostUIDraw), then ZeD's parts, each timed
-- round its own call (a part inside another counts in both). Whole ms clock: 4000 frames a scene even it out.
--   py -3 whole_run.py 0 --mods SkillRecoveryJournal --look look_chrome --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local FRAMES = 4000
local on, acc, cnt, frames, ui0, uiSum = false, {}, {}, 0, nil, 0
local function timed(tbl, name, label)
    local f = tbl and tbl[name]
    if type(f) ~= "function" then say("no " .. label); return end
    tbl[name] = function(...)
        if not on then return f(...) end
        local t = getTimestampMs()
        local a, b, c = f(...)
        acc[label] = (acc[label] or 0) + getTimestampMs() - t
        cnt[label] = (cnt[label] or 0) + 1
        return a, b, c
    end
end
timed(ZeD_Window, "prerender", "window frame (prerender)")
timed(ZeD_Window, "_drawTitleBar", "window title bar")
timed(ZeD_Window, "_drawHelpLine", "window help line")
timed(ZeD_Window, "_drawTop", "window top")
timed(ZeD_WindowOverlay, "render", "window overlay (render)")
timed(ZeD_Panel, "prerender", "panels (prerender)")
timed(ZeD_Panel, "render", "panels (render)")
timed(ZeD_BeltHUD, "prerender", "belt")
timed(ZeD.TabPx, "drawTab", "tabs (each drawn)")
timed(ZeD.Balloon, "draw", "balloons")
Events.OnPreUIDraw.Add(function() if on then ui0 = getTimestampMs() end end)
Events.OnPostUIDraw.Add(function()
    if on and ui0 then uiSum = uiSum + getTimestampMs() - ui0; frames = frames + 1 end
end)
local function start() on, acc, cnt, frames, uiSum = true, {}, {}, 0, 0 end
local function report(scene)
    on = false
    local n = math.max(1, frames)
    say(scene .. string.format("|%.3f ms|the whole interface, %d frames, %d fps", uiSum / n, frames, math.floor(getAverageFPS() or 0)))
    local ks = {}
    for k in pairs(acc) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return acc[a] > acc[b] end)
    for _, k in ipairs(ks) do say(scene .. string.format("|%.3f ms|%.1f a frame|%s", acc[k] / n, cnt[k] / n, k)) end
end
local function waitFrames() return frames >= FRAMES end
local steps = {
    { 500, function()
        pcall(function() getPlayer():setGodMod(true); getPlayer():setInvisible(true); getPlayer():setGhostMode(true) end)
        if RT.isOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, 0) end
    end },
    { 3000, start },
    { 300, function() report("shut"); RT.pairOpen() end, waitFrames },
    { 3000, start },
    { 300, function() report("open"); RT.charTab("health") end, waitFrames },
    { 3000, start },
    { 300, function() report("Health and Ground"); RT.charTab("loot") end, waitFrames },
    { 300, function() say("VERDICT PASS") end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] or (s[3] and not s[3]() and getTimestampMs() - at < 110000) then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
