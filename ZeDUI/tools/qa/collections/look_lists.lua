-- ZeDUI/tools/qa/collections/look_lists.lua  (Dec 14 2026, Build; tag lok): where the two item lists' drawing time goes,
-- section by section. look_lists.patch.json puts the marks (ZEDPM) into the run's own copy of InventoryRenderer.lua; the
-- repo's is never touched. The clock is in whole ms: 4000 drawn frames a scene even it out.
--   py -3 whole_run.py 0 --mods SkillRecoveryJournal --look look_lists --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local P = { on = false, last = 0, acc = {}, n = {} }
function ZEDPM(name)
    if not P.on then return end
    local now = getTimestampMs()
    if name then P.acc[name] = (P.acc[name] or 0) + now - P.last; P.n[name] = (P.n[name] or 0) + 1 end
    P.last = now
end
local w0, whole, frames = nil, 0, 0
local IR = ZeD.InventoryRenderer
local FRAMES = 4000
-- the panel's whole prerender, timed outside the marks
local function wrap(panel)
    if not panel or panel._lokP then return end
    local f = panel._onPrerender
    if not f then return end
    panel._lokP = f
    panel._onPrerender = function(self)
        local t = getTimestampMs()
        f(self)
        if P.timing then whole = whole + getTimestampMs() - t; frames = frames + 1 end
    end
end
local function panels() return RT.cw()._contentPanel, RT.ww()._contentPanel end
local function start(marks) P.on, P.timing, P.acc, P.n, whole, frames = marks, true, {}, {}, 0, 0 end
local function report(scene)
    P.on, P.timing = false, false
    say(scene .. "|both lists " .. string.format("%.3f", whole / math.max(1, frames / 2)) .. " ms a drawn frame, " .. math.floor(frames / 2) .. " frames")
    local ks = {}
    for k in pairs(P.acc) do ks[#ks + 1] = k end
    table.sort(ks)
    for _, k in ipairs(ks) do say(scene .. "|" .. string.format("%.3f ms|%.1f a frame|%s", P.acc[k] / (frames / 2), P.n[k] / (frames / 2), k)) end
end
local function waitFrames() return frames >= FRAMES * 2 end
local steps = {
    { 500, function() RT.pairOpen() end },
    { 3000, function()
        local a, b = panels()
        say("panels " .. tostring(a) .. " " .. tostring(b) .. " rows " .. tostring(a and a._flatItems and #a._flatItems) .. " " .. tostring(b and b._flatItems and #b._flatItems))
        wrap(a); wrap(b); start(false)
    end },
    { 500, function() report("plain"); start(true) end, waitFrames },
    { 500, function() report("marks"); getCore():TakeFullScreenshot("look_lists.png") end, waitFrames },
    { 1000, function()
        local a, b = panels()
        for _, p in ipairs({ a, b }) do if p and p._lokP then p._onPrerender = p._lokP; p._lokP = nil end end
        say("VERDICT PASS")
    end },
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
