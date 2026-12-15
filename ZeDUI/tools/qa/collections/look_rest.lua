-- ZeDUI/tools/qa/collections/look_rest.lua  (Dec 14 2026, Build; tag lok): what DrawTape.lua plays back on the Health
-- tab, the two title bars and the two help lines is what they draw for real (each drawn twice a frame on a Java object
-- that writes every call down: the tapes off, then on), at rest, with the pointer on them, hurt, scrolled and folded;
-- then their time a frame, off against on.
--   py -3 whole_run.py 0 --mods SkillRecoveryJournal --look look_rest --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local DT = ZeD.DrawTape
local CWm, WWm = ZeD_CharacterWindow, ZeD_WorldWindow
local mode, frames = nil, 0
local calls, diffs, shown = 0, 0, 0
local played = { health = 0, bar = 0, help = 0, bar1 = 0, bar2 = 0 }
local cost = { health = 0, bar = 0, help = 0 }
local what = nil   -- (the part drawing now: its plays are counted)
local play0 = DT.play
local barOf = nil   -- (which window's bar is drawing: 1 the Character's, 2 the World's)
DT.play = function(...)
    if what then played[what] = played[what] + 1 end
    if what == "bar" and barOf then played["bar" .. barOf] = played["bar" .. barOf] + 1 end
    return play0(...)
end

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
    local c = win and win._srfCur
    if c then
        for i = c0 * 4 + 1, c.n * 4 do out[#out + 1] = "claim " .. tostring(c[i]) end
        c.n = c0
    end
    return out
end
local function compare(key, panel, f, keep)
    -- (both passes on one clock: a 250 ms read that falls due between them would make them unlike)
    local clock = getTimestampMs
    local t0 = clock()
    getTimestampMs = function() return t0 end
    local saved = keep and keep()
    local a = drawOn(panel, f, true)
    if saved then saved() end
    what = key
    local b = drawOn(panel, f, false)
    what = nil
    getTimestampMs = clock
    calls = calls + #a
    if #a ~= #b then
        diffs = diffs + 1
        if shown < 12 then shown = shown + 1; say("DIFF " .. key .. " count " .. #a .. " / " .. #b) end
    end
    for i = 1, math.min(#a, #b) do
        if a[i] ~= b[i] then
            diffs = diffs + 1
            if shown < 12 then shown = shown + 1; say("DIFF " .. key .. " " .. i .. " real " .. a[i] .. " | tape " .. b[i]) end
            break
        end
    end
    f(panel)
end
local function timed(key, f, ...)
    local t = getTimestampMs()
    f(...)
    cost[key] = cost[key] + getTimestampMs() - t
end
local wins = {}
local health0 = nil
local function wrap()
    local R = CWm._tabRenderers
    health0 = R.health
    R.health = function(panel, win, x, y, w, h)
        if mode == "same" then
            -- (what the tab carries from frame to frame, as the real pass found it: put back for the tape pass)
            return compare("health", panel, function(p) health0(p, win, x, y, w, h) end, function()
                local dh = win._healthDrawnH
                return function() win._healthDrawnH = dh end
            end)
        end
        if mode == "time" then return timed("health", health0, panel, win, x, y, w, h) end
        return health0(panel, win, x, y, w, h)
    end
    for wi, win in ipairs(wins) do
        win._titleBarTaped = function(self, w, tbH)
            barOf = wi
            -- (the stats as they come each frame: a new table or new words make a new tape)
            local st = self.titleStats
            local sig = tostring(st) .. "|" .. tostring(st and #st)
            for k = 1, (st and #st or 0) do sig = sig .. "|" .. tostring(st[k].text) .. "|" .. tostring(st[k].color) .. "|" .. tostring(st[k].alts) end
            if self._lookSig ~= sig then self._lookSig = sig; self._lookSigN = (self._lookSigN or 0) + 1 end
            if mode == "same" then frames = frames + 0.5; return compare("bar", self, function(p) ZeD_Window._titleBarTaped(p, w, tbH) end) end
            if mode == "time" then frames = frames + 0.5; return timed("bar", ZeD_Window._titleBarTaped, self, w, tbH) end
            return ZeD_Window._titleBarTaped(self, w, tbH)
        end
        win._drawHelpLine = function(self, p, w, h, lit)
            local t = self._helpText
            if mode == "same" then return compare("help", p, function(pp) self._helpText = t; ZeD_Window._drawHelpLine(self, pp, w, h, lit) end) end
            if mode == "time" then return timed("help", ZeD_Window._drawHelpLine, self, p, w, h, lit) end
            return ZeD_Window._drawHelpLine(self, p, w, h, lit)
        end
    end
end
local function unwrap()
    CWm._tabRenderers.health = health0
    for _, win in ipairs(wins) do win._titleBarTaped = nil; win._drawHelpLine = nil end
end
local function go(m, off) mode, frames, DT.off = m, 0, off; cost.health, cost.bar, cost.help = 0, 0, 0 end
local function waitN(n) return function() return frames >= n end end
local function goTab(win, strip, tab)
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab then strip:onMouseDown(z.x + 2, z.y + 2); strip:onMouseUp(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
local pointed = {}
local function pointOn(panel, x, y)
    panel.getMouseX = function() return x end
    panel.getMouseY = function() return y end
    pointed[#pointed + 1] = panel
end
local function away()
    for _, q in ipairs(pointed) do q.getMouseX, q.getMouseY = nil, nil end
    pointed = {}
    pcall(function() Mouse.setXY(40, 40) end)
end
local function scene(name, f)
    return { 400, function()
        check(diffs == 0, "as drawn for real: " .. name, calls .. " calls, " .. diffs .. " frames unlike, played: health "
            .. played.health .. ", bars " .. played.bar1 .. " and " .. played.bar2 .. ", help lines " .. played.help
            .. "; stats changed " .. tostring(wins[1] and wins[1]._lookSigN) .. " and " .. tostring(wins[2] and wins[2]._lookSigN)
            .. ", mark " .. tostring(wins[1] and wins[1]._titleMark) .. " blink " .. tostring(wins[1] and wins[1]._titleMarkBlink))
        for _, w in ipairs(wins) do w._lookSigN = 0 end
        calls, diffs, shown = 0, 0, 0
        played.health, played.bar, played.help, played.bar1, played.bar2 = 0, 0, 0, 0, 0
        if f then f() end
        go("same", false)
    end, waitN(240) }
end
local function time(label)
    local n = math.max(1, frames)
    say(string.format("%s|Health tab %.3f ms|title bars %.3f ms|help lines %.3f ms|a frame, %d frames", label,
        cost.health / n, cost.bar / n, cost.help / n, n))
end
local p = getPlayer()
local cw = nil
local steps = {
    { 500, function()
        pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
        pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
        if not (CWm.isOpen() and WWm.isOpen()) then CWm.toggleBothPaired(0) end
        away()
    end },
    { 800, function()
        cw = CWm.getWindow()
        local ww = WWm.getWindow()
        say("tab Health " .. tostring(goTab(cw, cw._tabStripPanel, "health")) .. ", Loot " .. tostring(goTab(ww, ww._actionTabStrip, "loot")))
        wins = { cw, ww }
        wrap(); go("same", false)
    end, waitN(10) },
    scene("first frames", nil),
    scene("at rest", function()
        getCore():TakeFullScreenshot("look_rest_health.png")
        pointOn(cw, math.floor(cw:getWidth() / 2), 4)
    end),
    scene("the pointer on the title bar", function()
        away()
        local c = cw._healthContentPanel
        if c then pointOn(c, 80, 120) end
    end),
    scene("the pointer on the Health tab", function()
        away()
        cw._healthFigureExpanded = not cw._healthFigureExpanded
    end),
    scene("the figure folded", function()
        cw._healthFigureExpanded = not cw._healthFigureExpanded
        -- (god mode heals at once: off while hurt)
        pcall(function() p:setGodMod(false) end)
        local bd = p:getBodyDamage()
        pcall(function() bd:getBodyPart(BodyPartType.Hand_L):setScratched(true, true) end)
        pcall(function() bd:getBodyPart(BodyPartType.ForeArm_R):setCut(true) end)
        pcall(function() bd:getBodyPart(BodyPartType.Hand_L):setBleedingTime(0) end)
    end),
    scene("hurt", function()
        getCore():TakeFullScreenshot("look_rest_hurt.png")
        local sc = cw._healthScroll
        if sc and sc.visible then sc:setScrollPos(0.5) end
    end),
    scene("scrolled", function()
        local sc = cw._healthScroll
        if sc then sc:setScrollPos(0) end
        say("injuries shown " .. tostring(cw._healthCache and cw._healthCache.injuredCount))
        pcall(function() p:getBodyDamage():RestoreToFullHealth(); p:setGodMod(true) end)
    end),
    { 400, function()
        check(diffs == 0, "as drawn for real: healed again", calls .. " calls, " .. diffs .. " frames unlike, played: health "
            .. played.health .. ", bars " .. played.bar .. ", help lines " .. played.help)
        away(); go("time", true)
    end, waitN(240) },
    { 300, function() go("time", true) end, waitN(3000) },
    { 300, function() time("off"); go("time", false) end, waitN(3000) },
    { 300, function() time("on"); go("time", true) end, waitN(3000) },
    { 300, function() time("off again"); go("time", false) end, waitN(3000) },
    { 300, function() time("on again"); mode = nil end, waitN(3000) },
    { 500, function()
        DT.off, DT.play = false, play0
        away()
        unwrap()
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
