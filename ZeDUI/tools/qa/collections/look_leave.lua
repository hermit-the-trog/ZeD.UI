-- ZeDUI/tools/qa/collections/look_leave.lua  (Dec 23 2026, Build; tag lok): punch 342. Sandbox options over the pause
-- screen of a running game, a value changed and not applied: Escape asks, Escape again keeps editing, Discard changes goes
-- on to the game with the old value. With nothing changed Escape goes at once. (Options itself: QA's fx_next.lua)
--   py -3 whole_run.py 0 --look look_leave --nodebug --wait 20 --gamecam   (the monitor asleep: the outside camera's picture is black)
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local MM, S = ZeD.MainMenu, {}
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function words()
    local w = MM.pauseSandbox
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", changed " .. tostring(w and w.nDiff)
end
local function check(ok, what) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. words()) end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function press(w, id)
    for _, b in ipairs(w._specs or {}) do if b.id == id and b.fn and not b.disabled then b.fn(); return true end end
    return false
end
local function change()
    local w = MM.pauseSandbox
    for _, r in ipairs(w:allRows()) do
        if r.kind == "tick" and not w:rowDisabled(r) then
            S.name, S.was = r.name, w:rowValue(r)
            w:setRowValue(r, S.was == "true" and "false" or "true")
            w:refreshDiff(true)
            return
        end
    end
end
local function live() return tostring(getSandboxOptions():getOptionByName(S.name):getValueAsString()) end
local steps = {
    { 3000, function() check(MM.pause ~= nil and MM.pauseSandbox ~= nil and not up(), "the window is there and not up"); esc() end },
    { 1500, function() check(up(), "Escape brings the pause screen"); MM.openSandboxIG() end },
    { 1500, function() change(); check(MM.pauseView == "sandbox" and S.name ~= nil and MM.pauseSandbox:anyChanged(), "Sandbox options up, " .. tostring(S.name) .. " changed") end },
    { 500, esc },
    { 700, function() check(up() and MM.pauseView == "sandbox" and MM.pauseSandbox.confirm == "close", "Escape asks first") end },
    { 100, function() getCore():TakeFullScreenshot("look_leave_asks.png") end },
    { 2500, esc },
    { 700, function() check(up() and not MM.pauseSandbox.confirm and MM.pauseSandbox:anyChanged(), "Escape at the question keeps editing") end },
    { 100, esc },
    { 700, function() if not press(MM.pauseSandbox, "confirm:discard") then check(false, "Discard changes is there to press") end end },
    { 1000, function() check(not up() and live() == S.was, "Discard changes goes on to the game with the old value") end },
    { 500, esc },
    { 1500, function() MM.openSandboxIG() end },
    { 1500, function() check(up() and MM.pauseView == "sandbox" and not MM.pauseSandbox:anyChanged(), "up once more, nothing changed"); esc() end },
    { 1000, function() check(not up(), "Escape goes back to the game at once") end },
    { 300, function()
        if up() then esc() end
        say("errors at the end: " .. tostring(getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or "?"))
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
    end },
}
local since, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - since < s[1] then return end
    i = i + 1; since = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnTickEvenPaused.Add(tick)
say("start")
