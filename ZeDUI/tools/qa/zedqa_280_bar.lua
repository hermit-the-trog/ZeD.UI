-- ZeDUI/tools/qa/zedqa_280_bar.lua  (Dec 1 2026, QA; tag q280): MAIN MENU ONLY, punch list 280 (the director: "remove
-- the word ZED after the big Z. I think the big Z is enough as a menu icon"; Build 9d0eb2d64). The menu bar's first
-- title is the Z alone: its width leaves no room for the word, and its click box covers the Z. Then a real click:
-- the script prints "ZEDQA q280 CLICK x y" (screen pixels, the Z's middle) and waits up to 30 s for the ZeD menu to
-- open; zedqa_280_bar_run.ps1 gives that click with the game in front. Then the pad's mark on the title (the bar
-- focused as a controller would have it). Pictures q280_bar, q280_open, q280_pad. grep "ZEDQA q280".
local TAG = "q280"
local MM = ZeD and ZeD.MainMenu
local T = ZeD and ZeD.T
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(n) pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say("shot " .. n) end
local function step(frames, fn, cond, limit) S.steps[#S.steps + 1] = { n = frames, fn = fn, cond = cond, limit = limit } end
local function bar() return MM and MM.root and MM.root.bar end

step(60, function()
    if MM.view ~= "main" then pcall(MM.showView, "main") end
    MM.ctx.open = nil
end)
step(30, function()
    local b = bar()
    local m1 = MM.menus()[1]
    check(m1 and m1.key == "zed" and m1.logo, "280: the bar's first title is the ZeD menu's (the logo)")
    local pz, pf = b and b.pos and b.pos.zed, b and b.pos and b.pos.file
    local word = getTextManager():MeasureStringX(T.fontF1, "ZeD")
    local mark = T.px(12)
    check(pz ~= nil and pz.w < mark + T.px(6) + word, "280: the title is the Z alone (no room for the word)", pz and ("width " .. pz.w .. ", the mark " .. mark .. ", the word was " .. word) or "no title")
    check(pf ~= nil and pz ~= nil and pf.x == pz.x + pz.w, "280: File follows straight after it", pf and ("File at " .. pf.x) or "")
    local hit = nil
    for _, h in ipairs((b and b._hits) or {}) do if h.id == "menu:zed" then hit = h end end
    check(hit ~= nil and hit.w >= mark, "280: its click box covers the Z", hit and (hit.x .. "," .. hit.y .. " " .. hit.w .. "x" .. hit.h) or "none")
    S.hit = hit
    shot("q280_bar")
    if hit then
        local line = string.format("CLICK %d %d", math.floor(hit.x + hit.w / 2), math.floor(hit.y + hit.h / 2))
        say(line)
        -- (the console reaches the disk late while the game runs: the run script reads this file instead; on 42.23 it
        -- lands in Zomboid/mod_storage/zed_ui, before that in Zomboid/Lua)
        pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write(line); f:close() end)
    end
end)
-- a real mouse click from the run script: the menu opens
step(1, function()
    check(MM.ctx.open == "zed", "280: a mouse click on the Z opens the ZeD menu", tostring(MM.ctx.open))
end, function() return MM.ctx.open == "zed" end, 5400)
step(20, function()
    -- (a third of a second later: the menu has drawn)
    check(MM.ctx.open == "zed", "280: the ZeD menu stays open after the click", tostring(MM.ctx.open))
    shot("q280_open")
end)
step(40, function()
    MM.ctx.open = nil
    -- the pad's mark on the title, as with a controller on the bar
    S.gpWas = MM.gamepad
    MM.gamepad = function() return true end
    S.deskWas, S.focusWas = MM.deskAt, MM.ctx.barFocus
    MM.deskAt, MM.ctx.barFocus = "bar", 1
end)
step(30, function()
    shot("q280_pad")
    MM.gamepad = S.gpWas
    MM.deskAt, MM.ctx.barFocus = S.deskWas, S.focusWas
    say("the pad's mark: see q280_pad (the mark round the Z alone)")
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
Events.OnFETick.Add(tick)
