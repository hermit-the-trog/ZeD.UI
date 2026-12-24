-- ZeDUI/tools/qa/collections/look_edges.lua  (Dec 23 2026, Build; tag lok): punch 348 and 349 in the running game. Pictures of the
-- tabs inside a window (Ranch and Butcher, the Furniture tab's modes, the Journal's pages, two radios), solid and at 60%, where a
-- dot nothing painted shows the game; then Sandbox options with a change, on a controller: Apply's question has its mark, Cancel
-- gives it back to Apply, Undo changes leaves it on Close; Up stays on a question's answers, a change put back from History waits
-- on Apply, and a number typed on ZeD's keyboard keeps the mark on its row. The same run on an older commit (--ref) shows the lines.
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
step(100, function() S.w:joyDir("up") end)
step(300, function() check(S.w.focusId == "confirm:yes", "Up under the question stays on its answer", tostring(S.w.focusId)) end)
shot("sandbox_question")
step(300, function() S.w:joyB() end)
step(500, function() check(not S.w.confirm and S.w.focusId == "apply" and S.w:anyChanged(), "B: Cancel, the mark on Apply, the change still there", tostring(S.w.focusId)) end)
step(300, function() S.w:joyX() end)
step(500, function() check(S.w.confirm == "undo" and S.w.focusId == "confirm:yes", "X asks about Undo changes, marked", tostring(S.w.confirm) .. ", on " .. tostring(S.w.focusId)); S.w:joyA() end)
step(700, function() check(not S.w.confirm and not S.w:anyChanged() and S.w.focusId == "back", "A: undone, the mark waits on Close", tostring(S.w.focusId)) end)
shot("sandbox_undone")
step(300, function() S.w.focusId = "x"; S.w:putBack(S.row.name, S.old == "true" and "false" or "true") end)
step(500, function() check(S.w.focusId == "apply" and S.w:anyChanged(), "put back from History: the mark waits on Apply", tostring(S.w.focusId)) end)
-- the same setting ticked back by hand on the Changed page: its row stays under the mark
step(300, function() for _, b in ipairs(S.w._specs or {}) do if b.rowRef == S.row then S.cid = b.id end end; S.w.focusId = S.cid; S.w:joyA() end)
step(700, function()
    local on = false
    for _, b in ipairs(S.w._specs or {}) do on = on or (b.rowRef == S.row and b.id == S.w.focusId) end
    check(S.cid ~= nil and on and not S.w:anyChanged(), "changed back on the Changed page: its row is still there, marked", tostring(S.w.focusId) .. " of " .. tostring(S.cid))
end)
shot("sandbox_kept")
step(300, function() S.w:undoAll() end)
-- a number, typed on ZeD's keyboard. No controller is plugged in: a stand-in for its record, handed about by the game's own code
step(300, function()
    S.jp, S.jd = MM.joypad, { focus = MainScreen.instance, lastfocus = MainScreen.instance }
    MM.joypad = function() return S.jd end
    S.w:joyBumper(1)
end)
for _ = 1, 8 do
    step(500, function()
        if S.num then return end
        for _, b in ipairs(S.w._specs or {}) do if not S.num and b.rowRef and b.rowRef.kind == "entry" and not S.w:rowDisabled(b.rowRef) then S.num, S.id = b.rowRef, b.id end end
        if not S.num then S.w:joyBumper(1) end
    end)
end
step(500, function() check(S.id ~= nil, "a number among the settings", tostring(S.id)); S.w.focusId = S.id; S.w:joyA() end)
step(700, function() local k = ZeD.Keyboard.instance; check(ZeD.Keyboard.isVisible() and S.jd.focus == k, "A on a number: the keyboard is up and has the controller", S.num and S.num.name) end)
shot("sandbox_keyboard")
step(300, function() if ZeD.Keyboard.isVisible() then ZeD.Keyboard.instance:accept() end end)
step(500, function() check(not ZeD.Keyboard.isVisible() and S.jd.focus == MainScreen.instance and S.id ~= nil and S.w.focusId == S.id, "done: the controller is back and the mark still on the number", tostring(S.w.focusId) .. " of " .. tostring(S.id)) end)
shot("sandbox_number")
step(300, function() MM.joypad = S.jp; S.w:undoAll() end)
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
