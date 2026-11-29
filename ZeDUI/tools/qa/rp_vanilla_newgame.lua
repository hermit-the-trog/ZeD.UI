-- ZeDUI/tools/qa/rp_vanilla_newgame.lua  (Nov 28 2026, QA; tag rpvn): MAIN MENU ONLY, with ZeD OFF (default.txt holds
-- ZeDQAShim in place of ZeD_UI; its bridge runs this). A reference picture for the director: the game's own New game
-- occupation screen (CharacterCreationProfession) with its own green and red buttons (Back and Delete take
-- enableCancelColor, Next and Save take enableAcceptColor: the Accessibility options' good and bad highlights).
--   pwsh ZeDUI/tools/qa/zedqa_menu_mods_run.ps1 -ModList ZeDUI/tools/qa/gallery_v1_b_van_mods.txt -NoZeD `
--        -Script ZeDUI/tools/qa/rp_vanilla_newgame.lua -Tag rpvn -TimeoutSec 180
--   rp_vanilla_newgame.png   at 3840 wide; rp_vanilla_newgame_deck.png at 1280 wide (windowed)
-- Opened the way the game's Load path does when a save has no player (MainScreen.lua: the bottom panel hidden, the
-- spawn region set to the default, then charCreationProfession:setVisible(true)); nothing is pressed. Put back: the
-- screen hidden, the bottom panel shown again (the runner then quits the game). Calls nothing of ZeD's. grep "ZEDQA rpvn".
local tag = "rpvn"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
if ZeD and ZeD_CharacterWindow then
    say("ERR ZeD-UI is loaded: this picture is for the ZeD-off run")
    say("VERDICT FAIL 1")
    say("DONE")
    return
end
local S = { t = 0, fails = 0, passes = 0 }
local function check(ok, what, detail)
    if ok then S.passes = S.passes + 1; say("PASS " .. what .. (detail and (" | " .. tostring(detail)) or ""))
    else S.fails = S.fails + 1; say("FAIL " .. what .. (detail and (" | " .. tostring(detail)) or "")) end
    return ok
end
local function col(b) local c = b and b.borderColor; return c and string.format("%.2f,%.2f,%.2f", c.r, c.g, c.b) or "nil" end
local function prof() return MainScreen and MainScreen.instance and MainScreen.instance.charCreationProfession end
local function finish()
    pcall(function() prof():setVisible(false) end)
    pcall(function() MainScreen.instance.bottomPanel:setVisible(true) end)
    pcall(function() if S.dbgHidden then DebugScenarios.instance:setVisible(true) end end)
    check(not (prof() and prof():isVisible()), "put back: the occupation screen is hidden, the main menu back")
    say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
    say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
    say("DONE")
end
local function onFE()
    S.t = S.t + 1
    if S.t == 60 then
        local ok, err = pcall(function()
            MainScreen.instance.bottomPanel:setVisible(false)
            -- (the -debug launch's DebugScenarios box: the game's own path takes it away before a game starts,
            -- MainScreen.lua; hidden here for the picture, shown again in the put back)
            if DebugScenarios and DebugScenarios.instance and DebugScenarios.instance:isVisible() then
                DebugScenarios.instance:setVisible(false); S.dbgHidden = true
            end
            pcall(function() MapSpawnSelect.instance:useDefaultSpawnRegion() end)
            local p = prof()
            p.previousScreen = "MainScreen"
            p:setVisible(true)
        end)
        local p = prof()
        if not check(ok and p ~= nil and p:isVisible(), "the game's own occupation screen opens", tostring(err)) then
            Events.OnFETick.Remove(onFE); finish(); return
        end
        local n = 0
        pcall(function() n = #p.listboxProf.items end)
        check(n > 0, "it lists the occupations", n .. " occupations")
        check(p.backButton ~= nil and p.playButton ~= nil, "it has its own Back and Next buttons",
            "Back border " .. col(p.backButton) .. ", Next border " .. col(p.playButton) .. ", Save border " .. col(p.saveBuildButton)
                .. ", Delete border " .. col(p.deleteBuildButton))
    elseif S.t == 150 then
        local sw = getCore():getScreenWidth()
        S.file = (sw >= 3000) and "rp_vanilla_newgame.png" or "rp_vanilla_newgame_deck.png"
        pcall(function() Mouse.setCursorVisible(false) end)
        local ok, err = pcall(function() getCore():TakeFullScreenshot(S.file) end)
        if check(ok, "picture " .. S.file .. " taken", tostring(err)) then say("PICTURE Zomboid/Screenshots/" .. S.file) end
    elseif S.t == 210 then
        Events.OnFETick.Remove(onFE)
        pcall(function() Mouse.setCursorVisible(true) end)
        finish()
    end
end
say("start")
Events.OnFETick.Add(onFE)
