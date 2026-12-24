-- ZeDUI/tools/qa/fx_corner.lua  (Dec 23 2026, QA; tag fx_corner): the corners of punch 345 that Build's second read added.
--   Start at "restart the game to apply" and at "Keep these display settings?" goes on to the game when Apply was the answer to leaving, and
--     the controller is back where it was; when Apply was pressed by itself it answers them and the window stays. Each with the pause
--     screen opened by the controller, and by the keyboard with a window of ZeD's holding the controller
--   Sandbox options up by the keyboard, a window holding the controller: Start asks, and the controller stands on an answer
--   no Main menu key set: Escape asks, and Discard and Apply both go on to the game
-- zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first. Puts back what it changes.
if not (RT and QAPAD) then error("fx_corner: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_corner")
Q.maxMs = 300000
local MM, P, F, Qc = ZeD.MainMenu, QAPAD, RT.focus(), ZeD.QuickChords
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
local function mainKey() return getCore():getKey(KeybindId.MAIN_MENU) end
local function setMainKey(k) getCore():addKeyBinding(KeybindId.MAIN_MENU, k, 0, false, false, false) end
local function esc() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end
local function storm() return getCore():getOptionDisableLightningDuringStorms() == true end
local function vsync() return getCore():getOptionVSync() == true end
local function tex() return getCore():getOptionMaxVehicleTextureSize() end
local function win() return MM.pauseView == "sandbox" and MM.pauseSandbox or MM.pauseOpts end
local function words()
    local w, f = win(), P.jd and P.jd.focus
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", on " .. tostring(w and w.focusId)
        .. ", the controller is with " .. tostring(f and (f == MainScreen.instance and "the pause screen" or f.Type)) .. ", in the menu " .. tostring(P.jd and P.jd.inMainMenu)
end
local function setOption(name, v)
    for _, g in ipairs(opts().gameOptions.options) do
        if g.name == name then
            if type(v) == "number" then g.control.selected = v else g.control:setSelected(1, v) end
            opts().gameOptions.changed = true
            return true
        end
    end
    return false
end
local function tidy()
    local w = MM.pauseOpts
    if up() then
        if w and w.confirm then w:setConfirm(false) end
        if MM.pauseSandbox and MM.pauseSandbox.confirm then MM.pauseSandbox:setConfirm(false) end
        opts():toUI()
        opts().gameOptions.changed = false
        if w then w:snapshot() end
        ZeD.openPauseScreen()
    end
end
local function part(what) Q.step(5, function() if not S.dead then tidy(); S.ok = true end end); Q.step(30, function() end) end
-- the pause screen: by the controller's Start, or by Escape with the Character window holding the controller
local function pause(what, pad)
    if pad then
        step(1, function() RT.pairShut() end)
        step(30, function() P.jd.focus = nil; S.from = nil end)
        P.tap(step, "Start")
    else
        step(1, function() RT.pairOpen() end)
        step(60, function() ZeD.Input.Detector.setLockedMode("gamepad"); F.claimFocus(RT.cw()); P.jd.focus = RT.cw() end)
        step(10, function() S.from = P.jd.focus; need(S.from == RT.cw(), what .. ": the Character window has the controller", words()) end)
        step(1, esc)
    end
    waitFor(1, 200, up, function(ok) need(ok, what .. ": the pause screen is up", words()) end)
    step(20, function() end)
end
local function options(what, pad)
    pause(what, pad)
    step(1, function() MM.openOptions() end)
    waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, what .. ": Options is up", words()) end)
    step(30, function() end)
end
local function back(what, good)
    waitFor(5, 150, function() return not up() end, function() end)
    step(10, function()
        local w = MM.pauseOpts
        Q.check(not up() and P.jd.inMainMenu == false and P.jd.focus == S.from and not w.confirm and (not good or good()), what, words())
    end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_corner")
    S.was, S.st, S.vs, S.tex, S.key = RT.isOpen(), storm(), vsync(), tex(), mainKey()
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(30, function()
    if not (MM.pauseOpts and MM.pauseSandbox and not up() and P.on()) then S.dead, S.ok = true, false; Q.check(false, "set-up: the pause windows and the stand-in controller", words()) end
end)

-- which option asks for a restart as Apply runs (S.why), for a note nobody expected
local function watch()
    S.why = ""
    local o = opts()
    for _, g in ipairs(o.gameOptions.options) do
        if not g._qaApply then
            g._qaApply = g.apply
            g.apply = function(self, ...)
                local had = o.restartRequired
                local r = self._qaApply(self, ...)
                if o.restartRequired and not had then S.why = S.why .. " " .. tostring(self.name) end
                return r
            end
        end
    end
end
-- ===================================================================== the two notes, Start
-- brought by Apply as the answer to leaving: Start goes on to the game. Brought by Apply alone: Start answers it, the window stays
local NOTES = {
    restart = { "the restart note", function() setOption("maxVehicleTextureSize", tex() == 1 and 2 or 1) end, function() return true end },
    monitor = { "the display question", function() S.now = vsync(); setOption("vsync", not S.now) end, function() return vsync() == S.now end },
}
local function note(kind, pad)
    local n = NOTES[kind]
    local how = pad and "the pause screen opened with the controller" or "the pause screen opened by Escape, a window holding the controller"
    local what = n[1] .. ", " .. how
    part()
    options(what, pad)
    step(1, n[2])
    P.tap(step, "Start")
    step(10, function() need(up() and MM.pauseOpts.confirm == "back" and MM.pauseOpts.focusId == "confirm:apply", what .. ": Start asks first", words()) end)
    P.tap(step, "A")
    waitFor(2, 150, function() return MM.pauseOpts.confirm == kind end, function(ok) need(ok, what .. ": Apply brings it", words()) end)
    step(30, function() end)
    P.tap(step, "Start")
    back("punch 345 Start at " .. what .. ": on to the game, the controller where it was", n[3])
    P.tap(step, "Start")
    step(10, function() need(up() and P.jd.focus == MainScreen.instance, what .. ": Start brings the pause screen again", words()) end)
    P.tap(step, "Start")
    back("punch 345 (guard) Start twice after that: the pause screen came and went")
    part()
    options(what .. " by Apply alone", pad)
    step(1, function() n[2](); MM.pauseOpts:apply(false) end)
    waitFor(2, 150, function() return MM.pauseOpts.confirm == kind end, function(ok) need(ok, what .. " by Apply alone: it comes", words()) end)
    step(30, function() end)
    P.tap(step, "Start")
    step(10, function()
        Q.check(up() and MM.pauseView == "options" and not MM.pauseOpts.confirm and MM.pauseOpts:changedCount() == 0 and P.jd.focus == MainScreen.instance and P.jd.inMainMenu and n[3](),
            "punch 345 Start at " .. what .. ", by Apply alone: answered, the window stays and the controller is on it", words() .. ", counted as changed " .. MM.pauseOpts:changedCount())
    end)
    P.tap(step, "Start")
    back("punch 345 (guard) Start once more goes on to the game")
end
note("restart", true)
note("restart", false)
note("monitor", true)
note("monitor", false)

-- ===================================================================== Sandbox options, a window holding the controller
part()
pause("Sandbox options", false)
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
    need(S.name ~= nil and w:anyChanged(), "Sandbox options: a setting is changed", tostring(S.name))
end)
P.tap(step, "Start")
step(10, function()
    Q.check(up() and MM.pauseSandbox.confirm == "close" and P.jd.focus == MainScreen.instance and string.sub(tostring(MM.pauseSandbox.focusId), 1, 8) == "confirm:",
        "punch 345 Sandbox options opened by Escape: Start asks, and the controller stands on an answer", words())
end)
step(1, function() getCore():TakeFullScreenshot("zqa_fx_corner_1_sandbox.png") end)
step(40, function() end)
P.tapDir(step, "left")
step(2, function() need(MM.pauseSandbox.focusId == "confirm:discard", "Sandbox options: the D-pad goes to Discard changes", words()) end)
P.tap(step, "A")
back("punch 345 Sandbox options opened by Escape: Discard changes with the controller, on to the game, the old value", function()
    return tostring(getSandboxOptions():getOptionByName(S.name):getValueAsString()) == S.old
end)

-- ===================================================================== no Main menu key
part()
-- (the game brings the restart note at every Apply while a setting differs from what it was at startup: the texture size goes back first)
step(1, function() getCore():setOptionMaxVehicleTextureSize(S.tex) end)
step(1, function() RT.pairShut(); setMainKey(0) end)
step(5, function() need(mainKey() == 0, "no Main menu key: it is off", tostring(mainKey())); S.from = nil; P.jd.focus = nil end)
step(5, esc)
waitFor(1, 200, up, function(ok) need(ok, "no Main menu key: Escape brings the pause screen", words()) end)
step(20, function() MM.openOptions() end)
waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, "no Main menu key: Options is up", words()) end)
step(30, function() S.now = storm(); setOption("disableLightningDuringStorms", not S.now) end)
step(5, esc)
step(5, function() need(up() and MM.pauseOpts.confirm == "back", "no Main menu key: Escape asks", words()); if S.ok then MM.pauseOpts:discard() end end)
back("punch 345 no Main menu key: Discard changes goes on to the game", function() return storm() == S.now end)   -- (the key file is read afresh: the key is back)
part()
step(1, function() setMainKey(0) end)
step(5, esc)
waitFor(1, 200, up, function(ok) need(ok, "no Main menu key again: the pause screen is up", words()) end)
step(20, function() MM.openOptions() end)
waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, "no Main menu key again: Options is up", words()) end)
step(30, function() S.now = storm(); setOption("disableLightningDuringStorms", not S.now) end)
step(5, esc)
step(5, function() need(up() and MM.pauseOpts.confirm == "back", "no Main menu key again: Escape asks", words()); if S.ok then watch(); MM.pauseOpts:apply(true) end end)
step(5, function() Q.say("a restart asked for by:" .. tostring(S.why) .. " | " .. words()) end)
back("punch 345 no Main menu key: Apply goes on to the game, with whatever key it leaves", function() S.after = mainKey(); return storm() ~= S.now end)
step(1, function() Q.say("the Main menu key after Apply: " .. tostring(S.after) .. ", it was " .. tostring(S.key)) end)

Q.mark()
Q.step(5, function() P.up(); tidy() end)
Q.step(20, function()
    P.off()
    ZeD.Input.Detector.setLockedMode(nil)
    setMainKey(S.key)
    getCore():setOptionMaxVehicleTextureSize(S.tex)
    getCore():setOptionVSync(S.vs)
    getCore():setOptionDisableLightningDuringStorms(S.st)
    getCore():saveOptions()
    for _, g in ipairs(opts().gameOptions.options) do if g._qaApply then g.apply, g._qaApply = g._qaApply, nil end end
    opts():toUI()
    opts().gameOptions.changed = false
    Qc.release()
    Q.check(not up() and mainKey() == S.key and tex() == S.tex and vsync() == S.vs and storm() == S.st and JoypadState.players[1] == nil, "put back: no pause, the key, the three settings and no controller", words())
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
