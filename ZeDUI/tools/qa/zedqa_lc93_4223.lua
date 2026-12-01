-- ZeDUI/tools/qa/zedqa_lc93_4223.lua  (Dec 1 2026, QA; tag lc93c): MAIN MENU ONLY, the plain game with -debug, Lua
-- Console 93 on, ZeD-GUI off (ZeDQAShim's bridge runs this). Hermit asked whether Lua Console 93 needs an update for
-- 42.23. It opens, runs a line from the scratchpad, saves a snippet and exports the log; the wrapper
-- (zedqa_lc93_4223_run.ps1) then looks where the files went (42.23 sends a mod's writes to Zomboid/mod_storage/<id>)
-- and puts the snippets, history and log files back. Pictures lc93c_open, lc93c_scratch. grep "ZEDQA lc93c".
local TAG = "lc93c"
local S0 = { pass = 0, fail = 0, i = 1, steps = {} }
local notes = {}
-- (the console shows every print: notes are printed at the end, so they don't fill the log being checked)
local function say(s) notes[#notes + 1] = "ZEDQA " .. TAG .. " " .. tostring(s) end
local function check(ok, what, detail)
    if ok then S0.pass = S0.pass + 1 else S0.fail = S0.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function step(frames, fn) S0.steps[#S0.steps + 1] = { n = frames, fn = fn } end
local DC = LC93 and LC93.DebugConsole
local L = LC93 and LC93.ConsoleLog
local S = LC93 and LC93.ConsoleScratch

step(60, function()
    check(DC ~= nil and L ~= nil and S ~= nil, "Lua Console 93 is loaded (its console, log and scratchpad)")
    check(type(getLuaDebuggerErrorCount) == "function" and type(getLuaDebuggerErrors) == "function",
        "the game's error list is still there for its error rows (getLuaDebuggerErrors)")
    local okE, exists = pcall(function() return DC and DC.exists() end)
    say("DC.exists at the main menu: " .. tostring(okE) .. " " .. tostring(exists))
    local okO, win = pcall(function() return DC and DC.open() end)
    check(okO and win ~= nil and DC.isOpen(), "the console window opens", okO and "" or win)
end)
step(60, function()
    pcall(function() getCore():TakeFullScreenshot("lc93c_open.png") end)
    print("ZEDQA lc93c a print for the log")
    local okR, err = pcall(function() return S.run("print('ZEDQA lc93c ran from the scratchpad')") end)
    check(okR, "a line runs from the scratchpad", okR and "" or err)
end)
step(60, function()
    local before = 0
    pcall(function() S.load(true); before = #(S.snippets or {}) end)
    local okS, err = pcall(function() return S.saveSnippet("zedqa_4223", "print('zedqa 4223 snippet')") end)
    local after = 0
    pcall(function() S.load(true); after = #(S.snippets or {}) end)
    check(okS and after == before + 1, "a snippet saves and reads back (" .. before .. " to " .. after .. ")", okS and "" or err)
    local okX, name, shown = pcall(function() return L.export() end)
    say("export: " .. tostring(okX) .. " " .. tostring(name) .. " (" .. tostring(shown) .. " lines)")
    check(okX and name ~= nil, "the log exports to a file", tostring(name))
    pcall(function() getCore():TakeFullScreenshot("lc93c_scratch.png") end)
end)
step(30, function()
    pcall(function() DC.close() end)
    check(not DC.isOpen(), "the console closes")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); for _, n in ipairs(notes) do print(n) end; print("ZEDQA " .. TAG .. " DONE") end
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
Events.OnFETick.Add(tick)
