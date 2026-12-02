-- ZeDUI/tools/qa/zedqa_lc93_game.lua  (Dec 1 2026, QA; tag lc93i): IN GAME, Lua Console 93 1.0.1 on 42.23
-- (CHECK_luaconsole93.md Runs 1 and 2, through lc93_game_run.ps1 on a throwaway save). Which console is here:
--   alone (ZeD-GUI off): Lua Console 93's. Its files folder reads Zomboid/mod_storage/luaconsole93 (the help's Files
--     rows, the Export and snippet messages); it opens, runs a line, saves a snippet and exports; the game's own
--     console never shows; no new error in the game's error list.
--   with ZeD-GUI (either load order): ZeD-GUI's console is the one (LC93 nil), its folder Zomboid/mod_storage/zed_ui;
--     it opens, saves a snippet and exports.
-- The wrapper looks where the files landed and removes the run's own. Pictures lc93i_<mode>_*. grep "ZEDQA lc93i".
local TAG = "lc93i"
local notes = {}
local function say(s) notes[#notes + 1] = "ZEDQA " .. TAG .. " " .. tostring(s) end
local S0 = { pass = 0, fail = 0, i = 1, steps = {} }
local function check(ok, what, detail)
    if ok then S0.pass = S0.pass + 1 else S0.fail = S0.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function step(frames, fn) S0.steps[#S0.steps + 1] = { n = frames, fn = fn } end
local alone = (ZeD == nil)
local MODE = alone and "alone" or "zed"
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function shot(what) pcall(function() getCore():TakeFullScreenshot(string.format("lc93i_%s_%s_%s.png", MODE, SZ, what)) end); say("shot " .. what) end
local NS = alone and LC93 or (ZeD and { DebugConsole = ZeD.DebugConsole, ConsoleLog = ZeD.ConsoleLog, ConsoleScratch = ZeD.ConsoleScratch })
local DC = NS and NS.DebugConsole
local L = NS and NS.ConsoleLog
local S = NS and NS.ConsoleScratch
local WANT = alone and "Zomboid/mod_storage/luaconsole93" or "Zomboid/mod_storage/zed_ui"
local errs0 = 0

step(60, function()
    say("mode " .. MODE .. ": LC93 " .. tostring(LC93 ~= nil) .. ", ZeD " .. tostring(ZeD ~= nil))
    if alone then
        check(LC93 ~= nil and DC ~= nil, "alone: Lua Console 93 is loaded")
    else
        check(LC93 == nil, "with ZeD-GUI: Lua Console 93 stepped aside (LC93 nil), ZeD-GUI's console is the one", tostring(LC93))
        check(DC ~= nil and L ~= nil and S ~= nil, "ZeD-GUI's console is loaded")
    end
    pcall(function() errs0 = getLuaDebuggerErrorCount() end)
    local f = nil
    pcall(function() f = S.folder and S.folder() end)
    say("its files folder: " .. tostring(f))
    if S.folder then check(f == WANT, "its files folder reads " .. WANT, tostring(f)) end
    local w = nil
    pcall(function() w = S.where and S.where("Saved 12 lines to Zomboid/Lua/x.log") end)
    if S.where then check(tostring(w):find(WANT, 1, true) ~= nil, "a message naming Zomboid/Lua is rewritten to the folder", tostring(w)) end
    local okO, e = pcall(function() return DC.open() end)
    check(okO and DC.isOpen(), "the console opens", okO and "" or e)
end)
step(60, function()
    local win = DC.win
    say("window " .. tostring(win and win:getWidth()) .. "x" .. tostring(win and win:getHeight()) .. ", title '" .. tostring(win and (win.title or "")) .. "'")
    shot("open")
    pcall(function() DC.run('print("lc93 check: hello")') end)
end)
step(40, function()
    local before, after = 0, 0
    pcall(function() S.load(true); before = #(S.snippets or {}) end)
    local okS, e = pcall(function() return S.saveSnippet("qa_lc93_" .. SZ, "print('qa snippet')") end)
    pcall(function() S.load(true); after = #(S.snippets or {}) end)
    check(okS and after == before + 1, "a snippet saves and reads back (" .. before .. " to " .. after .. ")", okS and "" or e)
    local okX, name, shown = pcall(function() return L.export() end)
    say("export: " .. tostring(okX) .. " " .. tostring(name) .. " (" .. tostring(shown) .. " lines)")
    check(okX and name ~= nil, "the log exports", tostring(name))
    -- the band's message as the window writes it
    pcall(function() say("band says: " .. tostring(DC.win and (DC.win.status or DC.win.note or DC.win.msg) or "")) end)
end)
step(40, function()
    shot("exported")
    -- the help page's Files rows
    pcall(function() DC.win:setPage("help") end)
end)
step(40, function()
    shot("help")
    pcall(function() DC.win:setPage("log") end)
    local okC = pcall(function() DC.close() end)
    check(okC and not DC.isOpen(), "the console closes")
    local errs1 = errs0
    pcall(function() errs1 = getLuaDebuggerErrorCount() end)
    check(errs1 == errs0, "no new error in the game's error list (F11)", errs0 .. " -> " .. errs1)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); for _, n in ipairs(notes) do print(n) end; print("ZEDQA " .. TAG .. " DONE") end
        return
    end
    local st = S0.steps[S0.i]
    if not st then
        say("end: " .. S0.pass .. " pass, " .. S0.fail .. " fail")
        say((S0.fail == 0) and ("VERDICT PASS " .. S0.pass) or ("VERDICT FAIL " .. S0.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S0.i = S0.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S0.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
