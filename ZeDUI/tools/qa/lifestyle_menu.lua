-- ZeDUI/tools/qa/lifestyle_menu.lua  (Dec 3 2026, QA; tag lsm): AT THE MAIN MENU, Lifestyle: Hobbies (3403870858) for
-- the director's side by side: the mod alone (ZeDQAShim's bridge, ZeD off) or with ZeD. The mod hooks the game's
-- MainScreen (instantiate, update, setBottomPanelVisible, onKeyRelease): its bubbles (music, disco, home, art) beside
-- the bug-report button, a disco bubble that falls with gravity, a screenshot frame on hover, its disco logo and its
-- menu music. This says which of them are made and seen, and takes the picture. Run by zedqa_menu_mods_run.ps1
-- (-NoZeD for the mod alone). Pictures lsm<v|z>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA lsm".
local TAG = "lsm"
local Z = (ZeD ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("lsm%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
local function seen(e)
    local ok, d = false, "none"
    pcall(function()
        local x, y = e:getAbsoluteX(), e:getAbsoluteY()
        d = string.format("%d,%d %dx%d visible %s reallyVisible %s", x, y, e:getWidth(), e:getHeight(), tostring(e:isVisible()), tostring(e:isReallyVisible()))
        ok = e:isReallyVisible() and x >= 0 and y >= 0 and x < sw and y < sh
    end)
    return ok, d
end

local t0 = getTimestampMs()
local phase = 0
local function tick()
    local t = getTimestampMs() - t0
    if phase == 0 and t > 6000 then
        phase = 1
        local ms = MainScreen and MainScreen.instance
        check(ms ~= nil, "the game's main screen is there", tostring(ms ~= nil))
        local made, shown = {}, {}
        if ms then
            for _, k in ipairs({ "music", "disco", "home", "art" }) do
                local b = ms["bubble_" .. k]
                if b then
                    made[#made + 1] = k
                    local ok, d = seen(b)
                    say("bubble " .. k .. ": " .. d)
                    if ok then shown[#shown + 1] = k end
                end
            end
            say("the main screen: visible " .. tostring(ms:isVisible()) .. ", reallyVisible " .. tostring(ms:isReallyVisible()))
        end
        check(#made > 0, "the mod made its main menu bubbles", #made > 0 and table.concat(made, ", ") or "none")
        say("the mod's bubbles seen on the screen: " .. (#shown > 0 and table.concat(shown, ", ") or "none"))
        if Z then say("ZeD's main menu is in front: " .. tostring(ZeD_MainMenu ~= nil)) end
        shot("main_menu")
    elseif phase == 1 and t > 9000 then
        phase = 2
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        say("DONE")
        Events.OnFETick.Remove(tick)
    end
end
Events.OnFETick.Add(tick)
