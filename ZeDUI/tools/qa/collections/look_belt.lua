-- ZeDUI/tools/qa/collections/look_belt.lua  (Dec 14 2026, Build; tag lok): what DrawTape.lua plays back on the belt is what
-- the belt draws for real (each frame drawn twice on a Java object that writes every call down: the tapes off, then on),
-- with the hands full and empty and the pointer on a box; then the belt's time a frame, off against on.
--   py -3 whole_run.py 0 --mods SkillRecoveryJournal --look look_belt --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local DT = ZeD.DrawTape
local mode, frames, whole = nil, 0, 0
local calls, diffs, shown, played = 0, 0, 0, 0
local play0 = DT.play
DT.play = function(...) played = played + 1; return play0(...) end

local LOG, real = nil, nil
local JO = setmetatable({}, { __index = function(_, name)
    return function(_, ...)
        local n = select("#", ...)
        local s = name
        for i = 1, n do s = s .. " " .. tostring((select(i, ...))) end
        if string.sub(name, 1, 4) == "Draw" or string.find(name, "tencil", 1, true) then LOG[#LOG + 1] = s end
        return real[name](real, ...)
    end
end })
local function drawOn(panel, f, off)
    DT.off = off
    LOG, real = {}, panel.javaObject
    local win = ZeD.Surface.windowOf and ZeD.Surface.windowOf(panel) or nil
    local c0 = win and win._srfCur and win._srfCur.n or 0
    panel.javaObject = JO
    local ok, e = pcall(f, panel)
    if panel.javaObject ~= JO then say("FAIL the Java object was not put back: " .. tostring(panel.javaObject)); fails = fails + 1 end
    panel.javaObject = real
    if not ok then fails = fails + 1; say("FAIL draw (" .. tostring(off) .. "): " .. tostring(e)) end
    local out = LOG
    for _, z in ipairs(panel._hitZones or {}) do
        out[#out + 1] = "zone " .. tostring(z.id) .. " " .. tostring(z.x) .. " " .. tostring(z.y) .. " " .. tostring(z.w) .. " " .. tostring(z.h)
    end
    local c = win and win._srfCur
    if c then
        for i = c0 * 4 + 1, c.n * 4 do out[#out + 1] = "claim " .. tostring(c[i]) end
        c.n = c0
    end
    return out
end
local function compare(panel, f)
    local a = drawOn(panel, f, true)
    local b = drawOn(panel, f, false)
    calls = calls + #a
    if #a ~= #b then diffs = diffs + 1; if shown < 12 then shown = shown + 1; say("DIFF count " .. #a .. " / " .. #b) end end
    for i = 1, math.min(#a, #b) do
        if a[i] ~= b[i] then
            diffs = diffs + 1
            if shown < 12 then shown = shown + 1; say("DIFF " .. i .. " real " .. a[i] .. " | tape " .. b[i]) end
            break
        end
    end
    f(panel)
end
local hud, f0 = nil, nil
local function wrap()
    hud = ZeD.Belt._huds[0]
    f0 = ZeD_BeltHUD.prerender
    hud.prerender = function(self)
        if mode == "same" then frames = frames + 1; return compare(self, f0) end
        local t = getTimestampMs()
        f0(self)
        if mode then whole = whole + getTimestampMs() - t; frames = frames + 1 end
    end
end
local function go(m, off) mode, frames, whole, DT.off = m, 0, 0, off end
local function time(what) say(what .. "|the belt " .. string.format("%.3f", whole / math.max(1, frames)) .. " ms a frame, " .. frames .. " frames") end
local function waitN(n) return function() return frames >= n end end
local function scene(what, f)
    return { 300, function()
        check(diffs == 0, "as drawn for real: " .. what, calls .. " calls, " .. diffs .. " frames unlike, " .. played .. " boxes played")
        calls, diffs, shown, played = 0, 0, 0, 0
        if f then f() end
        go("same", false)
    end, waitN(240) }
end
local p = getPlayer()
local added = {}
local function give(t) local it = p:getInventory():AddItem(t); if it then added[#added + 1] = it end; return it end
local steps = {
    { 500, function()
        pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
        pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
        if RT.isOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, 0) end
        wrap(); go("same", false)
    end, waitN(10) },
    scene("as it was", function()
        p:setPrimaryHandItem(give("Base.Axe")); p:setSecondaryHandItem(give("Base.Torch"))
    end),
    scene("hands full", function()
        local b = hud._boxes[math.min(3, #hud._boxes)]
        say("boxes " .. #hud._boxes .. ", the pointer on a " .. tostring(b and b.kind))
        if b then pcall(function() Mouse.setXY(hud:getAbsoluteX() + b.x + 4, hud:getAbsoluteY() + b.y + 4) end) end
    end),
    scene("the pointer on a box", function()
        pcall(function() Mouse.setXY(100, 100) end)
        getCore():TakeFullScreenshot("look_belt.png")
        local t = p:getPrimaryHandItem(); p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil)
    end),
    { 300, function() check(diffs == 0, "as drawn for real: hands empty again", calls .. " calls, " .. diffs .. " unlike, " .. played .. " played"); p:setPrimaryHandItem(added[1]); go("time", true) end, waitN(240) },
    { 300, function() time("off"); go("time", false) end, waitN(6000) },
    { 300, function() time("on"); go("time", true) end, waitN(6000) },
    { 300, function() time("off again"); go("time", false) end, waitN(6000) },
    { 300, function() time("on again"); mode = nil end, waitN(6000) },
    { 500, function()
        DT.off, DT.play = false, play0
        hud.prerender = nil
        p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil)
        for _, it in ipairs(added) do p:getInventory():Remove(it) end
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
    end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] or (s[3] and not s[3]() and getTimestampMs() - at < 110000) then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
