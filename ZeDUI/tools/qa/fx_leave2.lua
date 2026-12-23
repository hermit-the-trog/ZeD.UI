-- ZeDUI/tools/qa/fx_leave2.lua  (Dec 23 2026, QA; tag fx_leave2): the rest of what reading 1.1.9 and 1.2.5 turned up about leaving Options in a
-- running game with Escape, pressed in the game (fx_leave.lua is the first half).
--   leave-1b  Options left with Escape and Discard, one more pause without Options, then a quick action set on the wheel: it is kept
--   leave-6   a value the game shows while it is dragged (view cone, volumes) that was applied stays, whatever is discarded after it
--   leave-7   the button map page's controller test ends with the pause screen: a controller works in play again
-- zedqa_prelude.lua and rt_kit.lua first. Puts back what it changes.
if not RT then error("fx_leave2: rt_kit.lua first") end
local Q = RT.make("fx_leave2")
Q.maxMs = 150000
local MM, Qc = ZeD.MainMenu, ZeD.QuickChords
local S = { ok = true }
local C = "RB+R3"
local function part() Q.step(5, function() S.ok = S.dead ~= true end) end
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
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function storm() return getCore():getOptionDisableLightningDuringStorms() == true end
local function cone() return getPerformance():getViewConeOpacity() end
local function words()
    local w = MM.pauseOpts
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", chords held " .. tostring(Qc.held())
        .. ", view cone " .. tostring(cone()) .. ", storms " .. tostring(storm()) .. ", controller test " .. tostring(JoypadState.controllerTest)
end
local function find(name)
    for _, g in ipairs(opts().gameOptions.options) do if g.name == name then return g end end
    return nil
end
local function tick(v) find("disableLightningDuringStorms").control:setSelected(1, v); opts().gameOptions.changed = true end
local function drag(v) local g = find("viewConeOpacity"); g.control:setCurrentValue(v); g:onChange(v); opts().gameOptions.changed = true end
local function pause(what)
    step(5, esc)
    waitFor(1, 200, up, function(ok) need(ok, what .. ": the pause screen is up", words()) end)
    step(20, function() end)
end
local function options(what)
    pause(what)
    step(1, function() MM.openOptions() end)
    waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, what .. ": Options is up", words()) end)
    step(30, function() end)
end
local function away(what)
    waitFor(5, 150, function() return not up() end, function(ok) need(ok, what .. ": back in the game", words()) end)
    step(30, function() end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_leave2")
    S.was, S.st, S.cone = RT.isOpen(), storm(), cone()
    S.path, S.words = Qc.get(C)
    S.def = Qc.isDefault(C)
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(30, function()
    if not (MM.pauseOpts and not up() and not Qc.held() and find("viewConeOpacity")) then S.dead, S.ok = true, false; Q.check(false, "set-up: the pause windows, no hold and the option", words()) end
end)

part()
options("Discard and a pause")
step(1, function() tick(not storm()) end)
step(5, esc)
step(10, function() if need(MM.pauseOpts.confirm == "back", "Discard and a pause: Escape asks", words()) then MM.pauseOpts:discard() end end)
away("Discard and a pause")
pause("the next pause")
step(5, esc)
away("the next pause")
step(5, function() Qc.set(C, "character:3", { "Character", "Eat" }); S.held = Qc.held() end)
pause("the pause after")
step(5, esc)
away("the pause after")
step(1, function()
    local now = Qc.get(C)
    Q.check(now == "character:3" and not S.held, "leave-1b Discard, a pause without Options, then a quick action set on the wheel: it is kept", "after the next pause it is " .. tostring(now) .. ", held when it was set: " .. tostring(S.held))
    Qc.release()
    if S.def then Qc.reset(C) else Qc.set(C, S.path, S.words) end
end)

local function applied(what, after)
    part()
    options(what)
    step(1, function() S.to = cone() == 2 and 4 or 2; drag(S.to); MM.pauseOpts:apply(false) end)
    step(30, function() need(cone() == S.to and up() and not MM.pauseOpts:anyChanged(), what .. ": the view cone is applied", words()) end)
    after()
    away(what)
    step(1, function()
        Q.check(cone() == S.to, "leave-6 " .. what .. ": the applied view cone stays", "applied " .. tostring(S.to) .. ", now " .. words())
        getPerformance():setViewConeOpacity(S.cone)
        opts():toUI()
        opts().gameOptions.changed = false
        Qc.release()
    end)
end
applied("applied, another setting changed, Escape and Discard", function()
    step(1, function() tick(not storm()) end)
    step(5, esc)
    step(10, function() if need(MM.pauseOpts.confirm == "back", "Escape asks", words()) then MM.pauseOpts:discard() end end)
end)
applied("applied, a box ticked and unticked, Escape", function()
    step(1, function() local v = storm(); tick(not v); tick(v) end)
    step(10, esc)
end)
applied("(guard) applied, then Escape at once", function() step(10, esc) end)

part()
options("the button map page")
step(1, function() MM.pauseOpts:openSub("pad") end)
step(30, function() need(MM.pauseOpts.sub == "pad", "the button map page: it is up", tostring(MM.pauseOpts.sub)); JoypadState.controllerTest = true end)
step(10, esc)
away("the button map page")
step(1, function()
    Q.check(not JoypadState.controllerTest, "leave-7 Escape on the button map page while a controller is tested: it works in play", words())
    JoypadState.controllerTest = nil
    Qc.release()
end)

Q.mark()
Q.step(5, function()
    if up() then
        if MM.pauseOpts.confirm then MM.pauseOpts:setConfirm(false) end
        opts():toUI()
        opts().gameOptions.changed = false
        MM.pauseOpts:snapshot()
        esc()
    end
end)
Q.step(20, function()
    JoypadState.controllerTest = nil
    getPerformance():setViewConeOpacity(S.cone)
    getCore():setOptionDisableLightningDuringStorms(S.st)
    getCore():saveOptions()
    opts():toUI()
    opts().gameOptions.changed = false
    Qc.release()
    if S.def then Qc.reset(C) else Qc.set(C, S.path, S.words) end
    Q.check(not up() and storm() == S.st and cone() == S.cone and Qc.get(C) == S.path, "put back: no pause, the settings and the quick action", words())
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
