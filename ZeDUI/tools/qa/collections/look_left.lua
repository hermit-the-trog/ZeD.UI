-- ZeDUI/tools/qa/collections/look_left.lua  (Dec 23 2026, Build; tag lok): punch 345. What of Options is still there once
-- the game is on again: the quick actions' hold and the button map's live test end; "Restart the game to apply" is answered
-- by Escape and by Start and leaves the controller in the game; Start from a window of ZeD's brings its controller to the
-- question and stands on an answer; Discard goes back to what Apply set. A stand-in controller, as in look_start.lua.
-- With The Shortcut on (--mods): its bar above the belt, and above the moodles at the bottom.
--   py -3 whole_run.py 0 --look look_left --nodebug --wait 20 --gamecam [--mods TheShortcut,NeatUI_Framework]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local MM, S, Qc = ZeD.MainMenu, {}, ZeD.QuickChords
local pad = setmetatable({ id = 0, joypad = { focus = nil, inMainMenu = false, player = 0 } }, { __index = JoypadControllerData })
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function opts() return MainScreen.instance.mainOptions end
local function words()
    local w = MM.pauseView == "options" and MM.pauseOpts or MM.pauseSandbox
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", held " .. tostring(Qc.held())
        .. ", pad in the menu " .. tostring(pad.joypad.inMainMenu)
end
local function check(ok, what) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. words()) end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function start()
    if up() and pad.joypad.inMainMenu then pad.joypad.focus = MainScreen.instance; pad:onPressButton(Joypad.Start) else pad:onPauseButtonPressed() end
end
local function press(w, id)
    for _, b in ipairs(w._specs or {}) do if b.id == id and b.fn and not b.disabled then b.fn(); return true end end
    check(false, id .. " is there to press")
    return false
end
local function option(name) for _, g in ipairs(opts().gameOptions.options) do if g.name == name then return g end end end
local function compress() local g = option("texcompress"); g.control:setSelected(1, not getCore():getOptionTextureCompression()); opts().gameOptions.changed = true end
local function cone() return getPerformance():getViewConeOpacity() end
local function setCone(v) option("viewConeOpacity").control:setCurrentValue(v); opts().gameOptions.changed = true end
local CH, PICK = "LB+A", "world:2"
local bar = false   -- (The Shortcut on: its bar is made with the player)
local steps = {
    { 3000, function()
        S.chord, S.words = Qc.get(CH); S.cone, S.tex = cone(), getCore():getOptionTextureCompression()
        check(MM.pauseOpts ~= nil and not up() and not Qc.held(), "the windows are there, nothing is held")
        esc()
    end },
    { 1500, function() MM.openOptions() end },
    { 1500, function() check(up() and MM.pauseOpts:isReallyVisible() and Qc.held(), "Options up: the quick actions wait for Apply"); JoypadState.controllerTest = true; esc() end },
    { 1000, function()
        check(not up() and not Qc.held() and not JoypadState.controllerTest, "Escape, back in the game: no hold, no live test")
        Qc.set(CH, PICK, { "World", "Map" })
    end },
    { 500, esc },
    { 1500, function() MM.openOptions() end },
    { 1500, function() check(Qc.get(CH) == PICK and Qc.pendingCount() == 0, "a quick action picked in play is there at the next pause: " .. tostring(Qc.get(CH))); esc() end },
    { 1000, function() Qc.reload(); check(not up() and Qc.get(CH) == PICK, "... and in its file: " .. tostring(Qc.get(CH))); Qc.set(CH, S.chord, S.words) end },
    -- the restart note, by Escape
    { 500, esc },
    { 1500, function() MM.openOptions() end },
    { 1500, function() compress(); esc() end },
    { 700, function() check(up() and MM.pauseOpts.confirm == "back", "Escape asks"); press(MM.pauseOpts, "confirm:apply") end },
    { 1000, function() check(up() and MM.pauseOpts.confirm == "restart", "Apply: restart the game to apply") end },
    { 100, function() getCore():TakeFullScreenshot("look_left_restart.png") end },
    { 2500, esc },
    { 1000, function() check(not up() and not MM.pauseOpts.confirm, "Escape is its OK, and goes on to the game")
        getCore():setOptionTextureCompression(S.tex); opts():toUI()   -- (as the game started with it: the next change asks for a restart too)
    end },
    -- the same by Start: the controller is the game's after
    { 500, start },
    { 600, function() if not up() then start() end end },
    { 1500, function() MM.openOptions() end },
    { 1500, function() compress(); start() end },
    { 700, function() check(up() and MM.pauseOpts.confirm == "back", "Start asks"); press(MM.pauseOpts, "confirm:apply") end },
    { 1000, function() check(up() and MM.pauseOpts.confirm == "restart", "Apply: restart the game to apply, again"); start() end },
    { 1000, function()
        check(not up() and pad.joypad.inMainMenu == false, "Start is its OK, and the controller is the game's")
        getCore():setOptionTextureCompression(S.tex); getCore():saveOptions(); opts():toUI()
    end },
    -- Escape opened the pause screen, the controller is in a window of ZeD's
    { 500, function() S.win = ZeD.WorldWindow and ZeD.WorldWindow.get and ZeD.WorldWindow.get(0) or getPlayerLoot(0); pad.joypad.focus, pad.joypad.lastfocus = nil, nil; esc() end },
    { 1500, function() MM.openSandboxIG() end },
    { 1500, function()
        local w = MM.pauseSandbox
        for _, r in ipairs(w:allRows()) do
            if r.kind == "tick" and not w:rowDisabled(r) then S.name, S.was = r.name, w:rowValue(r); w:setRowValue(r, S.was == "true" and "false" or "true"); w:refreshDiff(true); break end
        end
        w.focusId = nil
        start()
    end },
    { 700, function()
        local w = MM.pauseSandbox
        check(up() and w.confirm == "close" and pad.joypad.inMainMenu == true and pad.joypad.focus == MainScreen.instance, "Start from the game: its controller comes to the question")
        check(w.focusId ~= nil and string.sub(w.focusId, 1, 8) == "confirm:", "... and stands on an answer: " .. tostring(w.focusId))
    end },
    { 100, function() getCore():TakeFullScreenshot("look_left_question.png") end },
    { 2500, function() press(MM.pauseSandbox, "confirm:discard") end },
    { 1000, function() check(not up() and pad.joypad.inMainMenu == false, "Discard changes goes on to the game"); pad.joypad.focus = nil; updateJoypadFocus(pad.joypad) end },
    -- Apply, then Discard: back to what was applied
    { 500, esc },
    { 1500, function() MM.openOptions() end },
    { 1500, function() S.a, S.b = (S.cone + 1) % 6, (S.cone + 2) % 6; setCone(S.a); MM.pauseOpts:apply(false) end },
    { 700, function() check(up() and cone() == S.a, "applied: " .. tostring(cone())); setCone(S.b); esc() end },
    { 700, function() check(MM.pauseOpts.confirm == "back", "Escape asks"); press(MM.pauseOpts, "confirm:yes") end },
    { 1000, function()
        check(not up() and cone() == S.a, "Discard goes back to what was applied: " .. tostring(cone()) .. ", before both " .. tostring(S.cone))
        getPerformance():setViewConeOpacity(S.cone); getCore():saveOptions(); opts():toUI()
    end },
    { 500, function()
        bar = Shortcut ~= nil and Shortcut.panel ~= nil
        if not bar then say("The Shortcut is not on: its bar is not looked at"); return end
        S.place = ZeD.Settings.moodlePlaceOption:getValue()
        ZeD.Settings.moodlePlaceOption:setValue(1)   -- (QA's settings have them at the bottom)
    end },
    { 1000, function()
        if not bar then return end
        local p, hud = Shortcut.panel, ZeD.Belt.getHUD(0)
        check(p:getY() + p:getHeight() <= hud:getY(), "The Shortcut's bar is above the belt: " .. p:getY() .. " to " .. (p:getY() + p:getHeight()) .. ", the belt from " .. hud:getY())
        S.y = p:getY()
        ZeD.Settings.moodlePlaceOption:setValue(3)
    end },
    { 1500, function()
        if not bar then return end
        local p, hud = Shortcut.panel, ZeD.Belt.getHUD(0)
        check(p:getY() + p:getHeight() <= hud:getY() - ZeD.Moodles.size() and p:getY() < S.y, "the moodles put at the bottom: it goes above them: " .. p:getY() .. ", was " .. S.y)
        getCore():TakeFullScreenshot("look_left_bar.png")
    end },
    { 2500, function()
        if not bar then return end
        ZeD.Settings.moodlePlaceOption:setValue(1)
    end },
    { 1000, function()
        if not bar then return end
        check(Shortcut.panel:getY() == S.y, "and back down after: " .. Shortcut.panel:getY())
        ZeD.Settings.moodlePlaceOption:setValue(S.place)
    end },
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
