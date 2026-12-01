-- ZeDUI/tools/qa/zedqa_nov30m.lua  (Nov 30 2026, QA; tag q30m): MAIN MENU ONLY, after zedqa_nov30n's in-game run (it
-- took ZeD's own picture of the QA save, punch list 276). With latestSave on ZeD-QA: the Continue card carries the
-- picture (MM.continueInfo().thumb), and the Load window's preview of ZeD-QA has it. Pictures q30m_continue,
-- q30m_load. grep "ZEDQA q30m".
local TAG = "q30m"
local MM = ZeD and ZeD.MainMenu
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end

step(60, function()
    if MM.view ~= "main" then pcall(MM.showView, "main") end
    pcall(MM.refresh)
end)
step(60, function()
    local c = MM.continueInfo and MM.continueInfo()
    local w = nil
    pcall(function() if c and c.thumb and c.thumb:isReady() then w = c.thumb:getWidth() end end)
    check(c ~= nil and c.title ~= nil and tostring(c.title):find("ZeD-QA", 1, true) ~= nil, "the Continue card is the QA save", c and c.title)
    check(c ~= nil and c.thumb ~= nil, "276: the Continue card carries ZeD's own picture of the save", "ready width " .. tostring(w))
    pcall(function() getCore():TakeFullScreenshot("q30m_continue.png") end)
    pcall(MM.showView, "load")
end)
step(90, function()
    local lw = MM.root and MM.root.loadWin
    if lw then
        for _, s in ipairs(lw.saves or {}) do if s.saveName == "ZeD-QA" then lw.sel = s.key; lw.focusId = "save:" .. s.key end end
    end
end)
step(60, function()
    local SA = ZeD.SaveAccess
    local lw = MM.root and MM.root.loadWin
    local key = lw and lw.sel
    local t = nil
    pcall(function() t = SA.thumb(key) end)
    check(key ~= nil and t ~= nil, "276: the Load preview of ZeD-QA has the picture (SaveAccess.thumb)", tostring(key))
    pcall(function() getCore():TakeFullScreenshot("q30m_load.png") end)
    pcall(MM.showView, "main")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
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
