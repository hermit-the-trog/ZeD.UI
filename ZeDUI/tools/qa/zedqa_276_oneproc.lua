-- ZeDUI/tools/qa/zedqa_276_oneproc.lua  (Dec 1 2026, QA; tag q276p): IN GAME, the first stop of the one-process check of
-- the save picture (punch list 276). Since Build 4fb906081 the picture is the game's own square thumb.png, written at
-- every save. zedqa_276_oneproc.ps1 runs this on a throwaway copy of the QA save with its thumb.png taken away
-- (Saves/Sandbox/ZeD-Shots-Thumb), so the main menu already looked for a picture and found none. Here: still none, and
-- Escape opens the pause screen at once (no capture any more). The script then saves and exits, checks the menu,
-- plays on at night (zedqa_276_oneproc_night.lua), saves and exits again and checks the menu again
-- (zedqa_276_oneproc_menu.lua), comparing what ZeD shows with each thumb.png by picture. grep "ZEDQA q276p".
local TAG = "q276p"
local SA = ZeD and ZeD.SaveAccess
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function pauseUp() return MainScreen and MainScreen.instance and MainScreen.instance:isVisible() == true end
local function step(frames, fn, cond, limit) S.steps[#S.steps + 1] = { n = frames, fn = fn, cond = cond, limit = limit } end

step(30, function()
    S.key = SA and SA.currentKey()
    say("the save's key " .. tostring(S.key))
    check(S.key ~= nil and S.key:find("ZeD-Shots-Thumb", 1, true) ~= nil, "the game is the throwaway copy", S.key)
    check(SA ~= nil and SA.capture == nil, "ZeD's own capture at Escape is gone")
    local p = SA and SA.picPath and SA.picPath(S.key)
    local ex = nil
    pcall(function() ex = fileExists(p) end)
    check(type(p) == "string" and p:find("thumb.png", 1, true) ~= nil and ex == false, "the save has no thumb.png yet", tostring(ex))
    local t = nil
    pcall(function() t = SA.ownPicture(S.key) end)
    check(t == nil, "so ZeD shows no picture of it")
    S.f0 = getTimestampMs and getTimestampMs() or 0
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
step(1, function()
    check(pauseUp(), "Escape opens the pause screen")
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end, function() return pauseUp() end, 120)
step(60, function()
    check(not pauseUp(), "Escape closes it again")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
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
    local ready = frames >= st.n
    if st.cond then
        local okC, c = pcall(st.cond)
        ready = (okC and c) or frames >= (st.limit or st.n)
    end
    if ready then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
