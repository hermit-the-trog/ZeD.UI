-- ZeDUI/tools/qa/collections/look_edges.lua  (Dec 23 2026, Build; tag lok): punch 348 and 349 in the running game. Pictures of the
-- tabs inside a window (Ranch and Butcher, the Furniture tab's modes, the Journal's pages, two radios), solid and at 60%, where a
-- dot nothing painted shows the game; then Sandbox options with a change, on a controller: Apply's question has its mark, Cancel
-- gives it back to Apply, Undo changes leaves it on Close. The same run on an older commit (--ref) shows the lines.
--   py -3 whole_run.py 0 --look look_edges --nodebug --wait 15 --gamecam [--ref punch-nov30]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails, S = 0, {}
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local p, MM = getPlayer(), ZeD.MainMenu
local steps = {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function shot(name) step(100, function() getCore():TakeFullScreenshot("look_edges_" .. name .. ".png") end); step(2500, function() end) end
local function see(v)
    ZeD.surfacePicks[ZeD.currentBase] = v
    local ok, e = pcall(ZeD.applyTheme, ZeD.currentBase, ZeD.currentAccent)
    if not ok then say("see-through not set: " .. tostring(e)) end
end

step(500, function() RT.pairOpen() end)
step(3000, function() ZeD_Window.resetLayout() end)
step(1500, function()
    say("scale " .. ZeD.T.scale .. ", " .. ZeD.currentBase)
    S.was = ZeD.surfacePicks[ZeD.currentBase]
    S.radios = {}
    for i, t in ipairs({ "Base.RadioBlack", "Base.WalkieTalkie4" }) do
        local r = p:getInventory():AddItem(t)
        S.radios[i] = r
        local dd = r and r:getDeviceData()
        if dd then dd:setHasBattery(true); dd:setPower(1); dd:setIsTurnedOn(true) end
    end
    p:setPrimaryHandItem(S.radios[1]); p:setSecondaryHandItem(S.radios[2])
end)
for _, v in ipairs({ { "solid", 1 }, { "see60", 0.6 } }) do
    step(300, function() see(v[2]) end)
    step(500, function() say("journal " .. tostring(RT.charTab("journal")) .. ", animals " .. tostring(RT.worldTab("animals"))) end)
    step(2500, function() end)
    shot("journal_animals_" .. v[1])
    step(300, function() say("radio " .. tostring(RT.charTab("radio")) .. ", furniture " .. tostring(RT.worldTab("furniture"))) end)
    step(2500, function() end)
    shot("radio_furniture_" .. v[1])
end
step(300, function() see(S.was); RT.charTab("loot"); RT.worldTab("loot"); p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil); for _, r in ipairs(S.radios) do p:getInventory():Remove(r) end end)
step(800, function() RT.pairShut() end)
-- Sandbox options, the pause screen's, drawn as for a controller
step(800, function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
step(1500, function() MM.forceGamepad = true; MM.openSandboxIG() end)
step(2000, function()
    local w = MM.pauseSandbox
    S.w = w
    for _, r in ipairs(w:allRows()) do
        if not S.row and r.kind == "tick" and not w:rowDisabled(r) then
            S.row, S.old = r, w:rowValue(r)
            w:setRowValue(r, S.old == "true" and "false" or "true"); w:refreshDiff(true)
        end
    end
    check(MM.pauseView == "sandbox" and w:isVisible() and w:anyChanged(), "Sandbox options: a change, not applied", S.row and S.row.name)
    w.focusId = "back"
end)
step(500, function() S.w:joyY() end)
step(700, function() check(S.w.confirm == "apply" and S.w.focusId == "confirm:yes", "Y asks, and the question's mark is on Apply", tostring(S.w.confirm) .. ", on " .. tostring(S.w.focusId)) end)
shot("sandbox_question")
step(300, function() S.w:joyB() end)
step(500, function() check(not S.w.confirm and S.w.focusId == "apply" and S.w:anyChanged(), "B: Cancel, the mark on Apply, the change still there", tostring(S.w.focusId)) end)
step(300, function() S.w:joyX() end)
step(500, function() check(S.w.confirm == "undo" and S.w.focusId == "confirm:yes", "X asks about Undo changes, marked", tostring(S.w.confirm) .. ", on " .. tostring(S.w.focusId)); S.w:joyA() end)
step(700, function() check(not S.w.confirm and not S.w:anyChanged() and S.w.focusId == "back", "A: undone, the mark waits on Close", tostring(S.w.focusId)) end)
shot("sandbox_undone")
step(300, function() S.w:joyA() end)
step(800, function() check(MM.pauseView == "pause", "A on Close: back to the pause screen", MM.pauseView); MM.forceGamepad = nil; ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
step(1000, function()
    say("errors at the end: " .. tostring(getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or "?"))
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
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
say("start")
