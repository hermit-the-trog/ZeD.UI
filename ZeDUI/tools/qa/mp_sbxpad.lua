-- ZeDUI/tools/qa/mp_sbxpad.lua  (Dec 23 2026, QA; tag mp_sbxpad): punch 344 on a server. The Sandbox window opened from the Admin tab, a
-- setting changed and not applied, then the controller's Start (fx_pad.lua's stand-in, pressed through the game's own polling) and Escape.
--   Start asks first; Start at the question keeps editing; Discard changes goes back to the game, and the server was sent nothing;
--   Escape does the same; with nothing changed Start goes back at once. rt_kit.lua and fx_pad.lua first. Picture: zqa_mp_sbxpad.png.
if not (RT and QAPAD) then error("mp_sbxpad: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("mp_sbxpad")
Q.maxMs = 150000
local MM, P = ZeD.MainMenu, QAPAD
local S = { ok = true, sent = 0 }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function live() return tostring(getSandboxOptions():getOptionByName(S.name):getValueAsString()) end
local function words()
    local w = MM.pauseSandbox
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", for the server " .. tostring(w and w.server) .. ", question " .. tostring(w and w.confirm)
        .. ", on " .. tostring(w and w.focusId) .. ", sent " .. S.sent
end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function open(what)
    step(5, function()
        ZeD_WorldWindow.openTab(RT.pn, "admin")
        need(RT.ww()._activeTab == "admin", what .. ": the Admin tab is up", tostring(RT.ww()._activeTab))
    end)
    step(30, function() ZeD.SandboxIG.openServer() end)
    waitFor(5, 600, function() return up() and MM.pauseView == "sandbox" and MM.pauseSandbox:isVisible() and MM.pauseSandbox.server == true end, function(ok)
        need(ok, what .. ": More tools > Sandbox options is up, for the server", words())
        -- (the pause screen came without a press of the controller's: it is given the screen, as the press of A does)
        P.jd.focus, P.jd.inMainMenu = MainScreen.instance, true
    end)
    step(20, function() end)
end
local function change(what)
    step(1, function()
        local w = MM.pauseSandbox
        S.name = nil
        for _, r in ipairs(w:allRows()) do
            if not S.name and r.kind == "tick" and not w:rowDisabled(r) then
                S.name, S.old = r.name, w:rowValue(r)
                w:setRowValue(r, S.old == "true" and "false" or "true")
                w:refreshDiff(true)
            end
        end
        need(S.name ~= nil and w:anyChanged(), what .. ": a setting is changed", tostring(S.name))
    end)
end
-- (with nothing changed the window is only left standing, as Options is: it opens fresh at the next pause)
local function back(what, stands)
    waitFor(5, 200, function() return not up() end, function(ok)
        S.ok = Q.check(ok and live() == S.old and S.sent == 0 and (stands or MM.pauseSandbox.server ~= true), what, words() .. "; " .. S.name .. " is " .. live())
        P.jd.focus, P.jd.inMainMenu = nil, false
    end)
    step(20, function() end)
end

Q.step(1, function()
    S.was = RT.isOpen()
    RT.pairOpen()
    if not need(isClient() and JoypadControllerData._zedPauseHooked == true, "set-up: on a server, and ZeD listens to Start") then return end
end)
step(60, function()
    MM.pauseSandbox.serverSent = function() S.sent = S.sent + 1 end
    need(P.on(), "set-up: the stand-in controller took the place of controller 0")
end)

open("Start")
change("Start")
P.tap(step, "Start")
step(5, function()
    S.ok = Q.check(up() and MM.pauseSandbox.confirm == "close" and MM.pauseSandbox:anyChanged(), "punch 344 on a server: Start with a change not applied asks first", words())
    getCore():TakeFullScreenshot("zqa_mp_sbxpad.png")
end)
step(40, function() end)
P.tap(step, "Start")
step(5, function() Q.check(up() and not MM.pauseSandbox.confirm and MM.pauseSandbox:anyChanged(), "punch 344 on a server: Start at the question keeps editing", words()) end)
P.tap(step, "Start")
P.tapDir(step, "left")
step(2, function() need(MM.pauseSandbox.focusId == "confirm:discard", "Start: the D-pad goes to Discard changes", words()) end)
P.tap(step, "A")
back("punch 344 on a server: Discard changes goes back to the game, the server's value as it was")

open("Escape")
change("Escape")
step(5, esc)
step(15, function() S.ok = Q.check(up() and MM.pauseSandbox.confirm == "close", "punch 342 on a server: Escape with a change not applied asks first", words()) end)
P.tapDir(step, "left")
P.tap(step, "A")
back("punch 342 on a server: Discard changes goes back to the game, the server's value as it was")

open("nothing changed")
P.tap(step, "Start")
back("punch 344 on a server: with nothing changed Start goes back to the game at once", true)

Q.mark()
Q.step(5, function()
    P.up()
    local w = MM.pauseSandbox
    if up() then
        if w and w.confirm then w:setConfirm(false) end
        if w and w:anyChanged() then w:undoAll() end
        esc()
    end
end)
Q.step(30, function()
    P.off()
    MM.pauseSandbox.serverSent = nil
    Q.check(not up() and JoypadState.players[1] == nil, "put back: no pause and no controller", words())
    RT.worldTab("loot")
    if not S.was then RT.pairShut() end
end)
Q.start()
