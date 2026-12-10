-- ZeDUI/tools/qa/mu_ws_hotfix.lua  (Dec 9 2026, QA; tag mws): MAIN MENU ONLY, with Steam on, pushed through the QA
-- bridge by zedqa_ws_hotfix_run.ps1. Hotfix 1.0.25.1 (546dfe141): on 42.23 RC3 ZeD's Workshop window listed no folders
-- (the game refuses its staged-items read to mods); the game now runs its uploader page's list (ZeD_GameCall.lua).
--   1. Workshop: ZeD's window lists the folders in Zomboid/Workshop
--   2. a folder picked: its title fills and its contents check runs (Upload is never pressed)
--   3. Continue on ZeD's desk (the throwaway save the runner set): the load is read from the console
-- grep "ZEDQA mws".
local TAG = "mws"
local MM = ZeD and ZeD.MainMenu
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(n) pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say("shot " .. n) end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitUntil(fn, max, after) S.steps[#S.steps + 1] = { n = 1, wait = fn, max = max or 600, after = after } end
local function win() return MM and MM.root and MM.root.workshopWin end

step(30, function()
    say("game " .. tostring(getCore():getVersion()) .. ", steam " .. tostring(getSteamModeActive and getSteamModeActive()) .. ", view " .. tostring(MM and MM.view))
    check(MM ~= nil and MM.root ~= nil, "ZeD's main menu is up on this game")
    local m = MainScreen and MainScreen.instance
    check(m ~= nil and m.workshopSubmit ~= nil, "Steam mode: the game made its Workshop page")
    S.went = MM and MM.act and MM.act.workshop and true or false
    if check(S.went, "ZeD's menu has Workshop") then MM.act.workshop() end
end)
waitUntil(function()
    local w = win()
    return not S.went or (MM.view == "workshop" and w ~= nil and w:isVisible() and #(w.items or {}) > 0)
end, 900, function(ok)
    if not S.went then return end
    local w = win()
    local names = {}
    for _, it in ipairs((w and w.items) or {}) do names[#names + 1] = tostring(it:getFolderName()) end
    say("NOTE folders: " .. table.concat(names, ", "))
    check(ok, "workshop: ZeD's window lists the folders in Zomboid/Workshop", #names .. " folders, view " .. tostring(MM.view))
    S.names = names
end)
step(90, function()
    local w = win()
    if not (w and S.names and #S.names > 0) then return end
    shot("mws_4k_list")
    local want = nil
    for i, n in ipairs(S.names) do if n == "ZeD-QuickLoot" then want = i end end
    if not want then want = (w.sel == 1 and #S.names > 1) and 2 or 1 end
    S.want = want
    w:pick(want)
    say("NOTE picked " .. tostring(S.names[want]) .. " (row " .. want .. ")")
end)
step(90, function()
    local w = win()
    if not (w and S.want) then return end
    local it = w:item()
    check(it ~= nil and tostring(it:getFolderName()) == S.names[S.want], "workshop: the picked folder is the window's folder", it and tostring(it:getFolderName()))
    local title = w.titleE and w.titleE:getText() or ""
    check(title ~= "", "workshop: the picked folder's title fills", title)
    check(w.contents ~= nil, "workshop: its contents check ran", "contents " .. tostring(w.contents) .. " (false = nothing wrong)")
    local c = tostring(w.contents)
    check(not c:find("not available to mods", 1, true), "workshop: the contents check is not refused by the game", c)
    shot("mws_4k_picked")
end)
step(30, function()
    pcall(MM.showView, "main")
end)
step(60, function()
    local c = MM.continueInfo and MM.continueInfo()
    say("NOTE the Continue card reads " .. tostring(c and c.title))
    S.cont = MM.act and MM.act.continue and true or false
    if not check(S.cont, "ZeD's desk has Continue") then return end
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
    say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
    say("continue: pressed (the load is read from the console)")
    say("DONE")
    S.started = true
    MM.act.continue()
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); if not S.started then say("DONE") end end
        return
    end
    local st = S.steps[S.i]
    if not st then
        if not S.started then
            say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
            say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        end
        fin = 1
        return
    end
    if st.wait then
        st.count = (st.count or 0) + 1
        local ok, yes = pcall(st.wait)
        if not ok then say("NOTE a wait threw: " .. tostring(yes)) end
        yes = ok and yes and true or false
        if yes or st.count >= st.max then
            S.i = S.i + 1
            if st.after then local okA, errA = pcall(st.after, yes); if not okA then check(false, "step " .. (S.i - 1) .. " ran without an error", errA) end end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnFETick.Add(tick)
say("armed")
