-- ZeDUI/tools/qa/rp_vanilla_buttons.lua  (Nov 28 2026, QA; tag rpvb): in game with ZeD OFF (the save's mod list holds
-- ZeDQAShim in place of ZeD_UI: rp_vanilla_buttons.txt). A reference picture for the director: the game's own green
-- and red buttons, ISButton:enableAcceptColor / enableCancelColor (the Accessibility options' good and bad highlight
-- colors: a 25 percent fill and a full-strength border), as the game's own yes/no question draws them
-- (ISModalDialog with yesno: Yes takes the accept color, No the cancel color). Calls nothing of ZeD's.
--   rp_vanilla_buttons.png        at 3840 wide (fullscreen 4K)
--   rp_vanilla_buttons_deck.png   at 1280 wide (windowed 1280 x 800)
-- The question is opened in the middle of the screen, held 60 frames, pictured, then closed with neither button
-- pressed (its own close). Puts back: the question closed. grep "ZEDQA rpvb".
local tag = "rpvb"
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
local function finish()
    if S.dlg then pcall(function() S.dlg:setVisible(false); S.dlg:removeFromUIManager() end); S.dlg = nil end
    check(S.dlg == nil, "put back: the question is closed")
    say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
    say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
    say("DONE")
end
local function onTick()
    S.t = S.t + 1
    if S.t == 30 then
        local core = getCore()
        local sw, sh = core:getScreenWidth(), core:getScreenHeight()
        S.file = (sw >= 3000) and "rp_vanilla_buttons.png" or "rp_vanilla_buttons_deck.png"
        local text = "The game's own buttons, with ZeD off: Yes in the good highlight color, No in the bad."
        local ok, err = pcall(function()
            local d = ISModalDialog:new(0, 0, 350, 150, text, true, nil, nil, 0)
            d:initialise()
            d:addToUIManager()
            d:setX(math.floor((sw - d:getWidth()) / 2))
            d:setY(math.floor((sh - d:getHeight()) / 2))
            S.dlg = d
        end)
        if not check(ok and S.dlg ~= nil, "the game's own yes/no question opens", tostring(err)) then
            Events.OnTick.Remove(onTick); finish(); return
        end
        -- the buttons as the game set them: Yes with the accept color, No with the cancel color
        local y, n = S.dlg.yes, S.dlg.no
        local function col(b) local c = b and b.borderColor; return c and string.format("%.2f,%.2f,%.2f,%.2f", c.r, c.g, c.b, c.a) or "nil" end
        check(y ~= nil and n ~= nil, "it has Yes and No", "Yes border " .. col(y) .. ", No border " .. col(n))
    elseif S.t == 90 then
        local ok, err = pcall(function() getCore():TakeFullScreenshot(S.file) end)
        if check(ok, "picture " .. tostring(S.file) .. " taken", tostring(err)) then say("PICTURE Zomboid/Screenshots/" .. S.file) end
    elseif S.t == 150 then
        Events.OnTick.Remove(onTick)
        finish()
    end
end
say("start")
Events.OnTick.Add(onTick)
