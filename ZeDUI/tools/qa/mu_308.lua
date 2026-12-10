-- ZeDUI/tools/qa/mu_308.lua  (Dec 9 2026, QA; tag mu308): MAIN MENU ONLY, pushed through the QA bridge by
-- zedqa_308_more_run.ps1. Punch 308 on 42.23 RC3: the game runs its own save calls (ZeD_GameCall.lua). The mode is
-- read from the flag file zedqa_308mode.txt:
--   new    a save's Choose mods, accepted as it is (ZeDQA_tmp_a; the save's list is written by the game's
--          manipulateSavefile, run by the game), back on Load; then New game: Sandbox, and Next on every screen that
--          comes (world, sandbox, spawn named ZeDQA_tmp_new, traits), Play on Looks: a world starts
--   safe   safe mode on (the option set in memory; ModOptions.ini is put back by the runner), the game's own menu,
--          its Continue (the game's menu item, run by the game)
--   old    Continue on ZeD's desk with the latest save an older world (ZeDQA_tmp_old, world version 249): the game's
--          question to convert it, answered Yes by ZeD's question (run by the game); the bridge answers the second
--          one after the mods reload (autoload flag "2")
-- DONE goes out when the last press is made; the run script reads the rest from the console (the world loaded,
-- no "is not available to mods"). grep "ZEDQA mu308".
local TAG = "mu308"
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
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"

local function readFlag(name)
    local r = getFileReader(name, false)
    if not r then return nil end
    local l = r:readLine(); r:close()
    return l and l:gsub("%s", "") or nil
end
local MODE = readFlag("zedqa_308mode.txt") or "?"
function S.win(view)
    local r = MM and MM.root
    if not r then return nil end
    if view == "main" then return r.win end
    if view == "newgame" then return r.newWin end
    if view == "mods" then return r.modsWin end
    if view == "load" then return r.loadWin end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
function S.up(view) local w = S.win(view); return MM.view == view and w ~= nil and w:isVisible() end

step(30, function()
    say("mode " .. MODE .. ", game " .. tostring(getCore():getVersion()) .. ", view " .. tostring(MM and MM.view))
    check(MM ~= nil and MM.root ~= nil, "ZeD's main menu is up on this game")
end)

-- ================================================================== new: a save's mods, then a new world
if MODE == "new" then
    step(10, function() pcall(MM.showView, "load") end)
    waitUntil(function() local w = S.win("load"); return w and w:isVisible() and #(w.saves or {}) > 0 end, 600, function(ok)
        check(ok, "mods: ZeD's Load window lists the saves")
    end)
    step(10, function()
        local w = S.win("load")
        local a = nil
        for _, s in ipairs((w and w.saves) or {}) do if s.saveName == "ZeDQA_tmp_a" then a = s end end
        if not check(a ~= nil, "mods: ZeDQA_tmp_a is in the list") then return end
        w.sel = a.key
        w:chooseMods()
    end)
    waitUntil(function() return S.up("mods") end, 300, function(ok) check(ok, "mods: the save's Choose mods opens ZeD's mod window", "view " .. tostring(MM.view)) end)
    step(30, function()
        shot("mu308_" .. SIZE .. "_mods")
        local w = S.win("mods")
        if S.up("mods") then S.accepted = true; w:accept() else say("NOTE mods: the mod window is not up: Accept not pressed") end
    end)
    waitUntil(function() return not S.accepted or MM.view ~= "mods" end, 600, function(ok)
        if not S.accepted then return end
        check(ok, "mods: Accept with the list as it is goes back from the mod window", "view " .. tostring(MM.view))
        say("NOTE mods: back on view " .. tostring(MM.view) .. " (the save's mods.txt is checked by the run script)")
    end)
    step(30, function() pcall(MM.showView, "newgame") end)
    waitUntil(function() return S.up("newgame") end, 300, function(ok) check(ok, "new: ZeD's New game window is up") end)
    step(10, function()
        local w = S.win("newgame")
        local items = w and w:items() or {}
        local pick = nil
        for i, d in ipairs(items) do if tostring(d.mode) == "Sandbox" then pick = i end end
        say("NOTE new: playstyles " .. #items .. ", Sandbox at " .. tostring(pick))
        if not check(pick ~= nil, "new: Sandbox is a playstyle") then return end
        w.sel = pick
        S.seen = {}
        S.started = false
        w:next()
    end)
    -- Next on each screen as it comes (each one is run by the game, a moment later); Play on Looks
    S.lastView, S.lastAt, S.presses = nil, 0, 0
    waitUntil(function()
        if S.started then return true end
        local v = MM.view
        local w = v and S.win(v)
        if not (w and w:isVisible()) then return false end
        if v == S.lastView and getTimestampMs() - S.lastAt < 1500 then return false end
        if v ~= S.lastView then S.seen[#S.seen + 1] = v; shot("mu308_" .. SIZE .. "_new_" .. v) end
        S.lastView, S.lastAt = v, getTimestampMs()
        S.presses = S.presses + 1
        if S.presses > 12 then return true end
        if v == "sandbox" and not S.sandChecked then
            -- (Dec 9 2026, Build's 9af691fcc: the changed-from-preset marks need SandboxOptions.new, refused on RC3
            -- before. One choice row is moved a step and back: its mark and the count follow it.)
            S.sandChecked = true
            local ok, err = pcall(function()
                local row = nil
                for _, pg in ipairs(w:pages() or {}) do
                    for _, r in ipairs(w:rowsFor(pg) or {}) do
                        if not row and r.kind == "combo" and not w:rowDisabled(r) then row = r end
                    end
                    if row then break end
                end
                if not check(row ~= nil, "sandbox: a choice row to change") then return end
                w:refreshDiff(true)
                local before = w.nDiff
                w:nudge(row, 1)
                if not w:isChanged(row) then w:nudge(row, -1); w:nudge(row, -1) end
                w:refreshDiff(true)
                check(w:isChanged(row) and w.nDiff > before, "sandbox: a changed row (" .. tostring(row.label) .. ") is marked changed from the preset", "changed " .. tostring(w.nDiff) .. ", before " .. tostring(before))
                S.sandRow, S.sandBefore = row, before
            end)
            if not ok then check(false, "sandbox: the change check ran", err) end
            return false
        elseif v == "sandbox" and S.sandRow and not S.sandBack then
            S.sandBack = true
            local row = S.sandRow
            shot("mu308_" .. SIZE .. "_new_sandbox_changed")   -- (1.5 s after the change: the screen has drawn it)
            pcall(function()
                w:nudge(row, -1)
                if w:isChanged(row) then w:nudge(row, 2) end
                w:refreshDiff(true)
            end)
            check(not w:isChanged(row) and w.nDiff == S.sandBefore, "sandbox: put back, the row is no longer marked", "changed " .. tostring(w.nDiff))
            return false
        elseif v == "spawn" then
            pcall(function() w.nameEntry:setText("ZeDQA_tmp_new") end)
            local why = w:nameProblem()
            if why then say("NOTE new: the save name is refused: " .. tostring(why)) end
            w:next()
        elseif v == "looks" then
            say("NOTE new: screens " .. table.concat(S.seen, ", "))
            check(true, "new: Next went through to Looks (" .. table.concat(S.seen, ", ") .. ")")
            S.started = true
            say("new: Play pressed on Looks (the world's start is read from the console)")
            say("DONE")
            w:play()
        elseif w.next then
            w:next()
        end
        return false
    end, 3600, function(ok)
        if not S.started then check(false, "new: Next went through to Looks", "screens " .. table.concat(S.seen or {}, ", ") .. ", now " .. tostring(MM.view)) end
    end)
end

-- ================================================================== safe: safe mode's own menu, Continue
if MODE == "safe" then
    step(10, function()
        local o = ZeD.Settings and ZeD.Settings.safeModeOption
        if not check(o ~= nil, "safe: ZeD's safe mode option is there") then return end
        o:setValue(2)
    end)
    waitUntil(function() return ZeD.Safe and ZeD.Safe.on() end, 300, function(ok) check(ok, "safe: safe mode is on") end)
    step(90, function()
        shot("mu308_" .. SIZE .. "_safe_menu")
        local m = MainScreen and MainScreen.instance
        local item = m and m.latestSaveOption
        if not check(item ~= nil and item.internal == "LATESTSAVE", "safe: the game's own menu has Continue") then return end
        S.started = true
        say("safe: Continue pressed on the game's own menu (the load is read from the console)")
        say("DONE")
        MainScreen.onMenuItemMouseDownMainMenu(item, 0, 0)
    end)
end

-- ================================================================== old: Continue on an older world, its question
if MODE == "old" then
    step(10, function()
        local c = MM.continueInfo and MM.continueInfo()
        say("NOTE old: the Continue card reads " .. tostring(c and c.title))
        local w = getFileWriter("zedqa.autoload", true, false)   -- (the bridge answers the second question)
        if w then w:write("2"); w:close() end
        S.went = MM.act and MM.act.continue and true or false
        if not check(S.went, "old: ZeD's desk has Continue") then return end
        MM.act.continue()
    end)
    waitUntil(function()
        local m = MainScreen and MainScreen.instance
        local q = m and m.checkSavefileModal
        return not S.went or (q ~= nil and q:isVisible())
    end, 900, function(ok)
        if not S.went then return end
        check(ok, "old: Continue on the older world asks to convert it (the game's check, run by the game)")
        if not ok then say("DONE"); return end
        S.asked = true
    end)
    -- (the picture a moment after the question is up: a 4K capture shows the frame before)
    step(45, function() if S.asked then shot("mu308_" .. SIZE .. "_old_question") end end)
    step(45, function()
        if not S.asked then return end
        local q = MainScreen.instance.checkSavefileModal
        say("old: Yes pressed on the question (the load is read from the console)")
        S.yesAt = getTimestampMs()
        if q.pressPrimary then q:pressPrimary() elseif q.yes and q.onClick then q:onClick(q.yes) end
    end)
    -- (Dec 9 2026: DONE at once let the runner's quit land before the load began. DONE now waits for the main
    -- menu to go (the load under way) or 20 s; the runner then waits for the load's end in the console.)
    waitUntil(function()
        if not S.yesAt then return true end
        local m = MainScreen and MainScreen.instance
        return (m == nil) or (not m:isVisible()) or (getTimestampMs() - S.yesAt > 20000)
    end, 3600, function()
        if not S.yesAt then return end
        local m = MainScreen and MainScreen.instance
        local gone = (m == nil) or (not m:isVisible())
        say("NOTE old: the main menu " .. (gone and "went (the load under way)" or "is still up 20 s after Yes") .. ", " .. (getTimestampMs() - S.yesAt) .. " ms")
        S.started = true
        say("DONE")
    end)
end

-- the runner of the steps
local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); if not S.started then say("DONE") end end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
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
