-- ZeDUI/tools/qa/compat_top_menu.lua  (Nov 28 2026, QA; tag ctm): MAIN MENU ONLY, with More Traits (1299328280:
-- 1299328280/ToadTraits) and ZeD on. The top-1,000 audit's question: does More Traits load on Build 42, and do its traits
-- list in ZeD's trait screen? ZeD's screen (ZeD_MMTraits:columns) is built from the game's own lists
-- (charCreationProfession.listboxTrait and listboxBadTrait), so the check compares the two counts and the game's
-- count against plain Build 42 (48 positive in the vanilla picture rp_vanilla_newgame, Nov 28 2026).
--   pwsh ZeDUI/tools/qa/zedqa_menu_mods_run.ps1 -ModList ZeDUI/tools/qa/compat_top_menu_mods.txt `
--        -Script ZeDUI/tools/qa/compat_top_menu.lua -Tag ctm -TimeoutSec 240
-- Opened the way the game's Load path does (the bottom panel hidden, then charCreationProfession:setVisible(true),
-- which ZeD routes to its trait screen); nothing is taken or pressed. Put back: the screen hidden, the bottom panel
-- shown. Picture: zqa_ctm_traits.png. grep "ZEDQA ctm".
local tag = "ctm"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local S = { t = 0, pass = 0, fail = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail and (" | " .. tostring(detail)) or ""))
    return ok
end
local function active(id) local on = false; pcall(function() on = getActivatedMods():contains(id) end); return on end
local function prof() return MainScreen and MainScreen.instance and MainScreen.instance.charCreationProfession end
local function win() local MM = ZeD and ZeD.MainMenu; return MM and MM.root and MM.root.traitsWin end
local function finish()
    pcall(function() prof():setVisible(false) end)
    pcall(function() local w = win(); if w then w:setVisible(false) end end)
    pcall(function() MainScreen.instance.bottomPanel:setVisible(true) end)
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
    say(S.fail == 0 and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
    say("DONE")
end
local function onFE()
    S.t = S.t + 1
    if S.t == 60 then
        local on = active("1299328280/ToadTraits") or active("ToadTraits")
        check(on, "More Traits is loaded with ZeD at the main menu")
        local ok, err = pcall(function()
            MainScreen.instance.bottomPanel:setVisible(false)
            pcall(function() MapSpawnSelect.instance:useDefaultSpawnRegion() end)
            prof().previousScreen = "MainScreen"
            prof():setVisible(true)
        end)
        check(ok, "the trait screen is asked for", tostring(err))
    elseif S.t == 120 then
        local p, w = prof(), win()
        local good, bad = 0, 0
        pcall(function() good = #p.listboxTrait.items; bad = #p.listboxBadTrait.items end)
        local rows = 0
        if w and w.columns then
            for _, col in ipairs(w:columns() or {}) do
                for _, r in ipairs(col) do if r.kind == "trait" then rows = rows + 1 end end
            end
        end
        say("the game's lists: " .. good .. " positive, " .. bad .. " negative; ZeD's trait screen: " .. rows .. " trait rows")
        check(w ~= nil and w:isVisible(), "ZeD's trait screen is up")
        -- (Nov 28 2026: plain 42.22.2 with ZeD lists 49 positive, measured at the main menu tonight without More Traits)
        check(good > 49, "the game's positive traits are more than plain Build 42's 49 (More Traits added some)", good .. " positive")
        check(rows == good + bad, "ZeD's trait screen lists every trait the game lists, More Traits' among them", rows .. " rows for " .. (good + bad))
    elseif S.t == 180 then
        pcall(function() Mouse.setCursorVisible(false) end)
        pcall(function() getCore():TakeFullScreenshot("zqa_ctm_traits.png") end)
        say("PICTURE Zomboid/Screenshots/zqa_ctm_traits.png")
    elseif S.t == 240 then
        Events.OnFETick.Remove(onFE)
        pcall(function() Mouse.setCursorVisible(true) end)
        finish()
    end
end
say("start")
Events.OnFETick.Add(onFE)
