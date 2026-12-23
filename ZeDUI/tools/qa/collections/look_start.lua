-- ZeDUI/tools/qa/collections/look_start.lua  (Dec 23 2026, Build; tag lok): punch 342 and 344. Start on a controller over
-- the pause screen of a running game, with changes not applied in Sandbox options and in Options. A stand-in controller
-- (no pad on this PC) presses the game's own JoypadControllerData:onPressButton, as a real one's Start does.
-- And from punch 343: First Aid 10 opens the infection odds, and the right-click words that moved.
--   py -3 whole_run.py 0 --look look_start --nodebug --wait 20
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local MM, S = ZeD.MainMenu, {}
local pad = setmetatable({ id = 0, joypad = { focus = MainScreen.instance, inMainMenu = false, player = 0 } }, { __index = JoypadControllerData })
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function opts() return MainScreen.instance.mainOptions end
local function words()
    local w = MM.pauseView == "options" and MM.pauseOpts or MM.pauseSandbox
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", pad in the menu " .. tostring(pad.joypad.inMainMenu)
end
local function check(ok, what) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. words()) end
local function start()
    if up() then pad.joypad.focus = MainScreen.instance; pad:onPressButton(Joypad.Start) else pad:onPauseButtonPressed() end
end
local function press(w, id)
    for _, b in ipairs(w._specs or {}) do if b.id == id and b.fn and not b.disabled then b.fn(); return true end end
    check(false, id .. " is there to press")
    return false
end
local function changeSandbox()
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
-- a setting whose Apply asks the main menu for a Lua reload (in a running game nothing is reloaded)
local function storm() return getCore():getOptionDisableLightningDuringStorms() == true end
local function changeStorm()
    for _, g in ipairs(opts().gameOptions.options) do
        if g.name == "disableLightningDuringStorms" then
            S.storm = S.storm == nil and storm() or S.storm
            g.control:setSelected(1, not storm())
            opts().gameOptions.changed = true
            return
        end
    end
end
local steps = {
    { 3000, function() check(MM.pauseSandbox ~= nil and MM.pauseOpts ~= nil and not up() and JoypadControllerData._zedPauseHooked == true, "the windows are there, the pause screen is not up"); start() end },
    { 1500, function() check(up() and pad.joypad.inMainMenu == true, "Start brings the pause screen"); MM.openSandboxIG() end },
    { 1500, function() changeSandbox(); check(MM.pauseView == "sandbox" and S.name ~= nil and MM.pauseSandbox:anyChanged(), "Sandbox options up, " .. tostring(S.name) .. " changed") end },
    { 500, start },
    { 700, function() check(up() and MM.pauseSandbox.confirm == "close", "Start asks first in Sandbox options") end },
    { 100, start },
    { 700, function() check(up() and not MM.pauseSandbox.confirm and MM.pauseSandbox:anyChanged(), "Start at the question keeps editing") end },
    { 100, start },
    { 700, function() press(MM.pauseSandbox, "confirm:discard") end },
    { 1000, function() check(not up() and live() == S.was and pad.joypad.inMainMenu == false, "Discard changes goes on to the game with the old value") end },
    { 500, start },
    { 1500, function() MM.openOptions() end },
    { 1500, function() changeStorm(); check(MM.pauseView == "options" and MM.pauseOpts:changedCount() == 1, "Options up, one setting changed") end },
    { 500, start },
    { 700, function() check(up() and MM.pauseOpts.confirm == "back", "Start asks first in Options") end },
    { 100, function() getCore():TakeFullScreenshot("look_start_asks.png") end },
    { 2500, function() press(MM.pauseOpts, "confirm:apply") end },
    { 1500, function() check(not up() and storm() ~= S.storm, "Apply goes on to the game, with the setting that asks for a reload") end },
    { 500, start },
    { 1500, function() MM.openOptions() end },
    { 1500, function() changeStorm(); start() end },
    { 700, function() check(up() and MM.pauseOpts.confirm == "back", "asked again"); press(MM.pauseOpts, "confirm:yes") end },
    { 1500, function() check(not up() and storm() ~= S.storm, "Discard changes after such an Apply goes on to the game too") end },
    { 500, start },
    { 1500, function() MM.openOptions() end },
    { 1500, function() start() end },
    { 1000, function() check(not up(), "nothing changed: Start goes back to the game at once")
        getCore():setOptionDisableLightningDuringStorms(S.storm); getCore():saveOptions(); opts():toUI()
        check(storm() == S.storm, "the setting is put back") end },
    { 300, function()
        local p, R = getSpecificPlayer(0), ZeD.ContextMenu.Registry
        local lv = p:getPerkLevel(Perks.Doctor)
        S.before = ZeD.Finds.has("medical", p)
        for _ = lv + 1, 10 do p:LevelPerk(Perks.Doctor) end
        check(p:getPerkLevel(Perks.Doctor) == 10 and ZeD.Finds.has("medical", p) == true, "First Aid 10 opens the infection odds (at " .. lv .. " it was " .. tostring(S.before) .. ")")
        local bad = {}
        for k, g in pairs({ ["Treat Problem"] = "ACTION", ["Turn Headlights on"] = "ACTION", ["Turn AC/Heater on"] = "ACTION", ["Eat"] = "USE", ["Drink"] = "USE", ["Reread"] = "USE", ["Read"] = "USE" }) do
            local got = R.categorize(k); if got ~= g then bad[#bad + 1] = k .. " " .. tostring(got) end
        end
        check(#bad == 0, "the right-click words stand where they should " .. table.concat(bad, ", "))
    end },
    { 300, function()
        if up() then start() end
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
