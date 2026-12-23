-- ZeDUI/tools/qa/fx_start.lua  (Dec 23 2026, QA; tag fx_start): punch 342 and 344. A controller's Start over the pause screen of a
-- running game, with changes not applied. The stand-in controller of fx_pad.lua presses it; every answer is picked with it too.
--   Sandbox options   Start asks, Start again keeps editing, Discard goes on to the game with the old value
--   Options           Start asks, Apply goes on to the game with the new value, Discard with the old one; nothing changed: at once
--   the display       vertical sync changed, Apply at that question: "Keep these display settings?" comes; Keep goes on with the new one,
--                     Cancel and Start with the old one, and left alone for 20 seconds the old one comes back and the pause screen stays
--   from a window     Start with the Character window holding the controller: the pause screen comes, and it has the controller back after
-- On 1.1.8 and 1.2.4 the pause screen shut at the first Start and the changes were gone. zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first.
-- Pictures: zqa_fx_start_1_sandbox.png, _2_options.png, _3_display.png.
if not (RT and QAPAD) then error("fx_start: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_start")
Q.maxMs = 240000
local MM, P, F = ZeD.MainMenu, QAPAD, RT.focus()
local S = { ok = true }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function opts() return MainScreen.instance.mainOptions end
local function win() return MM.pauseView == "options" and MM.pauseOpts or MM.pauseView == "sandbox" and MM.pauseSandbox or nil end
local function vsync() return getCore():getOptionVSync() == true end
local function storm() return getCore():getOptionDisableLightningDuringStorms() == true end
local function words()
    local w = win()
    local f = P.jd and P.jd.focus
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", on " .. tostring(w and w.focusId)
        .. ", the controller is with " .. tostring(f and (f == MainScreen.instance and "the pause screen" or f.Type)) .. ", vertical sync " .. tostring(vsync()) .. ", storms " .. tostring(storm())
end
local function shot(n) getCore():TakeFullScreenshot("zqa_fx_start_" .. n .. ".png") end
local function tap(b) P.tap(step, b) end
local function setOption(name, v)
    for _, g in ipairs(opts().gameOptions.options) do
        if g.name == name then g.control:setSelected(1, v); opts().gameOptions.changed = true; return true end
    end
    return false
end
-- Start from the game, the pause screen up and holding the controller; then Options over it
local function pause(what)
    tap("Start")
    waitFor(1, 200, up, function(ok) need(ok and P.jd.focus == MainScreen.instance, what .. ": Start brings the pause screen, and it has the controller", words()) end)
    step(20, function() end)
end
local function options(what)
    pause(what)
    step(1, function() MM.openOptions() end)
    waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, what .. ": Options is up", words()) end)
    step(20, function() end)
end
local function asks(what)
    tap("Start")
    step(5, function() need(up() and win() == MM.pauseOpts and MM.pauseOpts.confirm == "back" and MM.pauseOpts.focusId == "confirm:apply", what .. ": Start asks first, the controller on Apply", words()) end)
end
local function back(what, good)
    waitFor(5, 150, function() return not up() end, function(ok)
        Q.check(ok and good() and P.jd.inMainMenu == false, what, words())
        if not ok then S.ok = false end
    end)
    step(20, function() end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_start")
    S.was, S.vs, S.st = RT.isOpen(), vsync(), storm()
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
step(30, function()
    if not need(MM.pauseSandbox ~= nil and MM.pauseOpts ~= nil and not up() and JoypadControllerData._zedPauseHooked == true, "set-up: the pause windows are there and not up, and ZeD listens to Start", words()) then return end
    need(P.on(), "set-up: the stand-in controller took the place of controller 0", "connected " .. tostring(JoypadState.controllers[0].connected))
end)
step(20, function() end)

-- ===================================================================== Sandbox options
pause("Sandbox options")
step(1, function() MM.openSandboxIG() end)
waitFor(5, 200, function() return MM.pauseView == "sandbox" and MM.pauseSandbox:isVisible() end, function(ok) need(ok, "Sandbox options: the window is up", words()) end)
step(20, function()
    local w = MM.pauseSandbox
    for _, r in ipairs(w:allRows()) do
        if r.kind == "tick" and not w:rowDisabled(r) then
            S.name, S.old = r.name, w:rowValue(r)
            w:setRowValue(r, S.old == "true" and "false" or "true")
            w:refreshDiff(true)
            break
        end
    end
    need(S.name ~= nil and w:anyChanged(), "Sandbox options: a setting is changed", tostring(S.name) .. " was " .. tostring(S.old))
end)
tap("Start")
step(5, function()
    S.ok = Q.check(up() and MM.pauseView == "sandbox" and MM.pauseSandbox.confirm == "close" and MM.pauseSandbox:anyChanged(), "punch 344 Sandbox options: Start with a change not applied asks first", words())
    if S.ok then shot("1_sandbox") end
end)
step(40, function() end)
tap("Start")
step(5, function() Q.check(up() and MM.pauseView == "sandbox" and not MM.pauseSandbox.confirm and MM.pauseSandbox:anyChanged(), "punch 344 Sandbox options: Start at the question keeps editing, the change still there", words()) end)
tap("Start")
P.tapDir(step, "left")
step(2, function() need(MM.pauseSandbox.confirm == "close" and MM.pauseSandbox.focusId == "confirm:discard", "Sandbox options: asked again, and the D-pad goes to Discard changes", words()) end)
tap("A")
back("punch 344 Sandbox options: Discard changes goes on to the game, with the old value", function() return tostring(getSandboxOptions():getOptionByName(S.name):getValueAsString()) == S.old end)

-- ===================================================================== Options
options("Options")
step(1, function() need(setOption("disableLightningDuringStorms", not S.st), "Options: the setting is there") end)
asks("punch 344 Options")
step(2, function() shot("2_options") end)
step(40, function() end)
tap("A")
back("punch 344 Options: Apply goes on to the game, with the new value", function() return storm() ~= S.st end)
options("Options again")
step(1, function() setOption("disableLightningDuringStorms", S.st) end)
asks("punch 344 Options again")
tap("Start")
step(5, function() Q.check(up() and MM.pauseView == "options" and not MM.pauseOpts.confirm and MM.pauseOpts:changedCount() == 1, "punch 344 Options: Start at the question keeps editing, the change still there", words()) end)
asks("punch 344 Options once more")
P.tapDir(step, "left")
step(2, function() need(MM.pauseOpts.focusId == "confirm:yes", "Options: the D-pad goes to Discard changes", words()) end)
tap("A")
back("punch 344 Options: Discard changes goes on to the game, with the value as it was", function() return storm() ~= S.st end)
options("Options, nothing changed")
tap("Start")
back("punch 344 Options: with nothing changed Start goes back to the game at once", function() return true end)

-- ===================================================================== the display changed too
local function display(what)
    options(what)
    step(1, function() S.now = vsync(); need(setOption("vsync", not S.now), what .. ": vertical sync is there") end)
    asks(what)
    tap("A")
    waitFor(2, 150, function() return MM.pauseOpts.confirm == "monitor" end, function(ok)
        need(ok and up() and vsync() ~= S.now and MM.pauseOpts.focusId == "confirm:no", what .. ": Apply asks to keep the display settings, the controller on Cancel", words())
    end)
end
display("the display, Cancel")
step(5, function() shot("3_display") end)
step(40, function() end)
tap("A")
back("punch 344 the display: Cancel goes on to the game, with the old setting", function() return vsync() == S.now end)
display("the display, Keep")
P.tapDir(step, "right")
step(2, function() need(MM.pauseOpts.focusId == "confirm:yes", "the display: the D-pad goes to Keep", words()) end)
tap("A")
back("punch 344 the display: Keep goes on to the game, with the new setting", function() return vsync() ~= S.now end)
display("the display, Start")
tap("Start")
back("punch 344 the display: Start at that question goes on to the game, with the old setting", function() return vsync() == S.now end)
display("the display, left alone")
Q.waitMs(17000)
step(1, function() Q.check(up() and MM.pauseOpts.confirm == "monitor" and vsync() ~= S.now, "punch 344 (guard) the display: after 17 seconds it still asks", words()) end)
Q.waitMs(6000)
step(1, function()
    Q.check(up() and not MM.pauseOpts.confirm and vsync() == S.now, "punch 344 the display: left alone for 20 seconds the old setting comes back, and the pause screen stays", words())
end)
tap("Start")
back("punch 344 the display: Start then goes back to the game at once", function() return vsync() == S.now end)

-- ===================================================================== from a window
step(5, function() RT.pairOpen() end)
step(60, function()
    ZeD.Input.Detector.setLockedMode("gamepad")
    F.claimFocus(RT.cw())
    P.jd.focus = RT.cw()
end)
step(10, function() S.from = P.jd.focus; need(S.from ~= nil, "from a window: the Character window has the controller", words()) end)
options("from a window")
step(1, function() setOption("disableLightningDuringStorms", S.st) end)
asks("punch 344 from a window")
tap("A")
back("punch 344 from a window: Apply goes on to the game, and the window has the controller again", function() return storm() == S.st and P.jd.focus == S.from end)

Q.mark()
Q.step(5, function()
    P.up()
    local w = win()
    if w and w.confirm then w:setConfirm(false) end
    local o = opts()
    if up() then
        o.gameOptions.changed = false
        o:toUI()
        if MM.pauseOpts then pcall(function() MM.pauseOpts:snapshot() end) end
        ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU))
    end
end)
Q.step(20, function()
    P.off()
    ZeD.Input.Detector.setLockedMode(nil)
    getCore():setOptionVSync(S.vs)
    getCore():setOptionDisableLightningDuringStorms(S.st)
    getCore():saveOptions()
    opts():toUI()
    opts().gameOptions.changed = false
    Q.check(not up() and vsync() == S.vs and storm() == S.st and JoypadState.players[1] == nil and getGameSpeed() > 0, "put back: no pause, the two settings and no controller", words())
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
