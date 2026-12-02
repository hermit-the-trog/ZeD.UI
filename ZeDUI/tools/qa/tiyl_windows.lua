-- ZeDUI/tools/qa/tiyl_windows.lua  (Dec 1 2026, QA; tag tiylw): IN GAME WITH ZeD and This Is Your Life, on the throwaway
-- save Saves/Sandbox/ZeD-Shots-TiylZed (tiyl_book_run.ps1 -Script tiyl_windows.lua -Tag tiylw). Build 953dac7a6:
--   THE RIVERSIDE SURVEY as ZeD's form card (TIYL_Survey.lua): the card opens on TIYL.RiversideSurvey.open(); the
--     category radios; typing into the three fields; the pad walk (Up / Down, A on a radio, A on Capture point); Capture
--     adds a line to the mod's TIYL_RiversideSurvey.tsv; Escape shuts the card with no pause menu; in safe mode the mod's
--     own window opens instead.
--   THE MILESTONE NOTICE as ZeD's notice (TIYL_Milestone.lua): three milestones queued at once come one after another,
--     each its own balloon (the place: off the screen's middle), each for about 4.75 s; each leaves a line in Messages; a
--     click on the balloon opens the journal on Milestones; in safe mode the mod's own note comes.
-- Pictures tiylw_<size>_NN_<what>.png. grep "ZEDQA tiylw".
local TAG = "tiylw"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
local SZ = (SW >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylw_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local SV = ZeD and ZeD.TIYLSurvey
local MN = ZeD and ZeD.TIYLMilestone
local MS = ZeD and ZeD.Messages
local function safeSet(v) local o = ZeD.Settings and ZeD.Settings.safeModeOption; pcall(function() o:setValue(v) end); pcall(function() ZeD.Safe.reread() end) end
local function card() return SV and SV.card end
local function rowById(c, id) for _, r in ipairs((c and c._rows) or {}) do if r.id == id then return r end end end
-- the survey file's lines (the mod writes it with getFileWriter: read back the same way)
local function tsvLines()
    local out = {}
    pcall(function()
        local rd = getFileReader("TIYL_RiversideSurvey.tsv", false)
        if not rd then return end
        local l = rd:readLine()
        while l do out[#out + 1] = l; l = rd:readLine() end
        rd:close()
    end)
    return out
end
local function pauseUp() local up = false; pcall(function() up = MainScreen.instance and MainScreen.instance:isVisible() end); return up end
-- the balloons' element for player one, and its click boxes
local function balloonEl()
    local el = nil
    pcall(function()
        local list = UIManager.getUI()
        for i = 0, list:size() - 1 do
            local t = list:get(i):getTable()
            if t and t.Type == "ZeD_MessagesToasts" and (t.playerNum or 0) == 0 then el = t end
        end
    end)
    return el
end
local function milestoneToasts()
    local out = {}
    for _, t in ipairs((MS and MS.toasts) or {}) do
        if tostring(t.head) == getText("UI_TIYL_Milestone_Reached") then out[#out + 1] = t end
    end
    return out
end
local function defs()
    local Ms = TIYL and TIYL.Milestones
    return (Ms and Ms.definitions) or {}
end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is the throwaway copy with the mod and ZeD", tostring(w))
    check(SV ~= nil and SV.toggle ~= nil and TIYL and TIYL.RiversideSurvey and TIYL.RiversideSurvey._zedOrigOpen ~= nil, "ZeD's survey card is hooked on the mod's open")
    check(TIYL and TIYL.MilestoneNotice and TIYL.MilestoneNotice._zedOrigNew ~= nil, "ZeD's milestone notice is hooked on the mod's note")
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableSurvivorJournal", "EnableMilestonePopups" }) do SandboxVars.ThisIsYourLife[k] = true end
    pcall(function() S.safeWas = ZeD.Settings.safeModeOption:getValue() end)
    S.tsv0 = #tsvLines()
    say("survey file lines before: " .. S.tsv0)
end)

-- THE SURVEY -----------------------------------------------------------------
step(10, function() pcall(function() TIYL.RiversideSurvey.open() end) end)
step(40, function()
    local c = card()
    check(c ~= nil and c:isReallyVisible(), "the mod's open brings up ZeD's survey card")
    check(not (TIYL.RiversideSurvey.instance and TIYL.RiversideSurvey.instance:isVisible()), "and not the mod's own window")
    if c then
        local x, y, w, h = c:getAbsoluteX(), c:getAbsoluteY(), c:getWidth(), c:getHeight()
        check(x >= 0 and y >= 0 and x + w <= SW and y + h <= SH, "the card is inside the screen", string.format("%d,%d %dx%d", x, y, w, h))
    end
    shot("survey")
end)
step(10, function()
    local c = card()
    local r = rowById(c, "cat3")
    if c and r then c:pressRow(r) end
end)
step(20, function()
    local c = card()
    check(c and c.tiylCat == 3, "a category radio picks its category", tostring(c and c.tiylCat) .. " (" .. tostring(SV.CATEGORIES[3]) .. ")")
    for id, v in pairs({ subtype = "QA porch", id = "QA-" .. SZ .. "-1", notes = "QA check, Dec 1" }) do
        local r = rowById(c, id)
        if r then pcall(function() c:field(r):setText(v) end) end
    end
end)
step(20, function()
    local c = card()
    local got = c and (c:text("subtype") .. " / " .. c:text("id") .. " / " .. c:text("notes"))
    check(got == "QA porch / QA-" .. SZ .. "-1 / QA check, Dec 1", "typing: the three fields hold their words", tostring(got))
    shot("survey_typed")
end)
-- the pad: the card's own controller entry points, with a stand-in controller (no keyboard is opened)
step(10, function()
    local c = card()
    if not c then return end
    S.jd = { player = 0, id = 0 }
    -- (the card's update() sets joyfocus from the player's controller every frame; FormCard.qaJoy is its test hook)
    ZeD.FormCard.qaJoy = S.jd
    c.joyfocus = S.jd
    c._focus = 1
    S.f0 = c:focused()
    c:onJoypadDirDown(); c:onJoypadDirDown()
end)
step(20, function()
    local c = card()
    local f = c and c:focused()
    local id = f and (f.row and f.row.id or (f.btn and f.btn.id))
    check(id == "cat3", "pad: Down, Down from the first radio is the third", tostring(id))
    c:onJoypadDirDown()
end)
step(10, function()
    local c = card()
    c:onJoypadDown(Joypad.AButton, S.jd)
end)
step(20, function()
    local c = card()
    check(c and c.tiylCat == 4, "pad: A on a radio picks it", tostring(c and c.tiylCat))
    shot("survey_pad_radio")
    -- down to the band's last stop, Capture point
    for _ = 1, 30 do c:onJoypadDirDown() end
end)
step(20, function()
    local c = card()
    local f = c and c:focused()
    check(f and f.btn and f.btn.id == "capture", "pad: the walk ends on Capture point", tostring(f and f.btn and f.btn.id))
    c:onJoypadDirLeft()
end)
step(10, function()
    local c = card()
    local f = c and c:focused()
    check(f and f.btn and f.btn.id == "close", "pad: Left along the band to Close", tostring(f and f.btn and f.btn.id))
    c:onJoypadDirRight()
end)
step(10, function()
    local c = card()
    shot("survey_pad_capture")
    c:onJoypadDown(Joypad.AButton, S.jd)
end)
step(40, function()
    local c = card()
    -- (on 42.23 the mod's file is in Zomboid/mod_storage/thisisyourlife, out of this script's reach: the mod's own
    -- status words are checked here, and tiyl_book_run.ps1 reads the file's last line and removes the file after)
    local st = tostring(c and c.tiylStatus)
    say("status: " .. st)
    check(st:find("QA-" .. SZ .. "-1", 1, true) ~= nil, "Capture point saves the card's point (the mod's status words)", st)
    shot("survey_captured")
    ZeD.FormCard.qaJoy = nil
    c.joyfocus = nil
end)
-- Escape: the card shuts, no pause menu
step(10, function() pcall(function() triggerEvent("OnKeyPressed", Keyboard.KEY_ESCAPE) end) end)
step(40, function()
    local p = pauseUp()
    check(card() == nil and not p, "Escape shuts the card with no pause menu", "card " .. tostring(card() ~= nil) .. ", pause " .. tostring(p))
    if p then pcall(function() ToggleEscapeMenu(getCore():getKey("Main Menu")) end) end
    shot("survey_escape")
end)
-- safe mode: the mod's own window
step(10, function() safeSet(2) end)
step(20, function() pcall(function() TIYL.RiversideSurvey.open() end) end)
step(40, function()
    local w = TIYL.RiversideSurvey.instance
    check(card() == nil and w ~= nil and w:isVisible(), "safe mode: the mod's own survey window", tostring(w))
    shot("survey_safe_mode")
    if w then pcall(function() w:close() end); TIYL.RiversideSurvey.instance = nil end
    safeSet(S.safeWas or 1)
end)

-- THE MILESTONE NOTICE ----------------------------------------------------------
step(30, function()
    local d = defs()
    check(#d >= 4, "the mod's milestones are there", #d)
    pcall(function() for _, t in ipairs(milestoneToasts()) do MS.dropToast(t) end end)
    S.seen, S.times = {}, {}
    S.lines0 = 0
    -- (Dec 2 2026: guarded, not pcall'd: under -debug the game logs a caught index error as a Java exception)
    local src0 = MS and MS.sources and MS.sources[getText("UI_TIYL_Milestone_Reached")]
    S.lines0 = (src0 and src0.items) and #src0.items or 0
    for k = 1, 3 do if d[k] then TIYL.Milestones.queueNotice(d[k]) end end
    S.t0 = getTimestampMs()
    say("three milestones queued: " .. tostring(d[1] and d[1].id) .. ", " .. tostring(d[2] and d[2].id) .. ", " .. tostring(d[3] and d[3].id))
end)
-- watch for about 17 s: each balloon's first and last moment
waitFor(1600, function()
    local now = getTimestampMs()
    local ts = milestoneToasts()
    for _, t in ipairs(ts) do
        local key = tostring(t.text)
        if not S.times[key] then
            S.times[key] = { from = now }
            S.seen[#S.seen + 1] = key
            if #S.seen == 1 then
                local el = balloonEl()
                if el then
                    S.place = { x = el:getAbsoluteX(), y = el:getAbsoluteY(), w = el:getWidth(), h = el:getHeight() }
                end
            end
            shot("milestone_" .. #S.seen)
        end
        S.times[key].to = now
    end
    S.maxAtOnce = math.max(S.maxAtOnce or 0, #ts)
    return #S.seen >= 3 and #ts == 0 or now - S.t0 > 19000
end, function()
    check(#S.seen == 3, "three milestones queued: three balloons, one after another", table.concat(S.seen, " ; "))
    check((S.maxAtOnce or 0) == 1, "one balloon at a time", "most at once " .. tostring(S.maxAtOnce))
    for i, key in ipairs(S.seen) do
        local t = S.times[key]
        local ms = t.to - t.from
        check(ms >= 4000 and ms <= 6500, "balloon " .. i .. " stays about as long as the mod's note (4750 ms)", ms .. " ms")
    end
    local p = S.place
    if p then
        local covers = p.x < SW / 2 and p.x + p.w > SW / 2 and p.y < SH / 2 and p.y + p.h > SH / 2
        check(not covers, "the balloon is off the screen's middle", string.format("%d,%d %dx%d", p.x, p.y, p.w, p.h))
    else
        check(false, "the balloon's element was found")
    end
    local n = 0
    local src1 = MS and MS.sources and MS.sources[getText("UI_TIYL_Milestone_Reached")]
    if src1 and src1.items then n = #src1.items end
    check(n >= S.lines0 + 3 or n >= 3, "each milestone leaves a line in Messages", S.lines0 .. " -> " .. n)
end)
-- the click: one more, clicked through the balloon's own mouse handler
step(10, function()
    local d = defs()
    if d[4] then TIYL.Milestones.queueNotice(d[4]) end
end)
waitFor(400, function() return #milestoneToasts() > 0 end, function(to)
    check(not to, "a fourth milestone's balloon")
end)
step(20, function()
    local el = balloonEl()
    local b = el and el._boxes and el._boxes[1]
    if b then el:onMouseDown(b.x + 4, b.y + 4) end
    say("clicked the balloon at " .. tostring(b and (b.x .. "," .. b.y)))
end)
step(40, function()
    local J = ZeD.TIYLJournal
    local bk = J and J.books and J.books[0]
    local up = bk and bk:isReallyVisible()
    check(up and bk.page == 2, "a click on the balloon opens the journal on Milestones", "book " .. tostring(up) .. ", page " .. tostring(bk and bk.page))
    check(#milestoneToasts() == 0, "the clicked balloon goes")
    shot("milestone_click_journal")
    pcall(function() J.closeBook(0) end)
end)
-- safe mode: the mod's own note
step(20, function()
    safeSet(2)
    pcall(function() TIYL.Milestones.notice = nil end)
    local d = defs()
    if d[5] then TIYL.Milestones.queueNotice(d[5]) end
end)
waitFor(300, function() local n = TIYL.Milestones.notice; return n ~= nil end, function(to)
    local n = TIYL.Milestones.notice
    check(not to and n ~= nil and not (MN and MN.isProxy and MN.isProxy(n)), "safe mode: the mod's own milestone note", tostring(n and (n.Type or "proxy")))
end)
step(30, function()
    shot("milestone_safe_mode")
    safeSet(S.safeWas or 1)
    say("safe mode back to " .. tostring(S.safeWas or 1))
end)

local frames, fin, waited = 0, 0, 0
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
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            local to = not (okc and done)
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn, to)
            if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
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
Events.OnRenderTick.Add(tick)
