-- ZeDUI/tools/qa/zedqa_276_oneproc.lua  (Dec 1 2026, QA; tag q276p): IN GAME, the first half of the one-game check of
-- ZeD's save picture (punch list 276, Build 4c9330e84). The game was started with no picture of ZeD-QA on disk, so the
-- main menu's Continue card already looked for one. Here: still none before the shot, Escape takes it, and it loads
-- back in this same game. zedqa_276_oneproc.ps1 then saves and exits to the menu (the game's own Exit, same process)
-- and runs zedqa_nov30m.lua there: the Continue card and the Load preview must carry it. grep "ZEDQA q276p".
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
local function width(t) local w = nil; pcall(function() if t and t:isReady() then w = t:getWidth() end end); return w end
-- a step waits `frames`, or until `cond` holds (checked every frame) up to `limit` frames
local function step(frames, fn, cond, limit) S.steps[#S.steps + 1] = { n = frames, fn = fn, cond = cond, limit = limit } end

step(30, function()
    S.key = SA and SA.currentKey()
    say("the save's key " .. tostring(S.key) .. ", picture file " .. tostring(SA and SA.picName and SA.picName(S.key)))
    local t = nil
    pcall(function() t = SA.ownPicture(S.key, false) end)
    check(S.key ~= nil and t == nil, "before the shot there is no picture of this save (the menu looked for one already)")
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
step(1, function()
    check(pauseUp(), "Escape took the picture, then opened the pause screen")
    pcall(function() getCore():TakeFullScreenshot("q276p_pause.png") end)
end, function() return pauseUp() end, 600)
-- the picture is left alone for 3 s after the shot (Build), then loads: up to 15 s
step(1, function()
    local t = nil
    pcall(function() t = SA.ownPicture(S.key, false) end)
    check(width(t) ~= nil and width(t) > 0, "in this same game the picture loads back (ownPicture, a texture with a size)", "width " .. tostring(width(t)))
    pcall(function() if pauseUp() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end end)
end, function()
    local t = nil
    pcall(function() t = SA.ownPicture(S.key, false) end)
    return width(t) ~= nil and width(t) > 0
end, 900)
step(60, function()
    check(not pauseUp(), "Escape closes the pause screen again")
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
