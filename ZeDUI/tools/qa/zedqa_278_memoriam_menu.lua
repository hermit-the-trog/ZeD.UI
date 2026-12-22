-- ZeDUI/tools/qa/zedqa_278_memoriam_menu.lua  (Dec 1 2026, QA; tag q278m): AT THE MAIN MENU, the same game after the
-- death (zedqa_278_memoriam.ps1 sends it until it runs). The desk's In Memoriam app (punch list 278): its icon on the
-- desk, the list with the character, Find filtering, the keyboard and the pad moving the pick, Open showing the
-- report, Delete asking first and then removing it. Pictures q278m_desk, q278m_list, q278m_open, q278m_delete_ask,
-- q278m_dark / _light / _hc. grep "ZEDQA q278m".
if getPlayer and getPlayer() ~= nil then return end   -- (sent until it runs: in game it waits for the menu)
if ZEDQA_Q278M then return end
ZEDQA_Q278M = true
local TAG = "q278m"
local MM, IM = ZeD.MainMenu, ZeD.InMemoriam
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(n) pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say("shot " .. n) end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function opt(id) return ZeD.Settings.opts and ZeD.Settings.opts.dict and ZeD.Settings.opts.dict[id] end
local function setTheme(i) local o = opt("baseTheme"); if o then pcall(function() o:setValue(i) end); pcall(ZeD.Settings.applyThemeNow) end end
local function W() return MM.root and MM.root.memoriamWin end

step(60, function()
    if MM.view ~= "main" then pcall(MM.showView, "main") end
    pcall(function() IM.reset() end)
    local list = IM.list()
    S.n0 = #list
    S.rep = list[1]
    check(S.n0 >= 1 and S.rep ~= nil, "the death's report is kept (ZeD_InMemoriam.txt)", S.n0 .. " report(s), newest " .. tostring(S.rep and S.rep.name))
    local icon = false
    for _, a in ipairs(MM.leftApps or {}) do if a.id == "memoriam" then icon = true end end
    check(icon, "the desk has the In Memoriam app (its icon among the left apps)")
    pcall(function() S.themeWas = opt("baseTheme"):getValue() end)
    shot("q278m_desk")
end)
step(30, function() pcall(MM.openMemoriam) end)
step(60, function()
    local w = W()
    check(w ~= nil and MM.view == "memoriam" and w:isVisible(), "the app opens (view memoriam)", tostring(MM.view))
    if not (w and S.rep) then return end
    local rows = w:rows()
    local has = false
    for _, r in ipairs(rows) do if r.id == S.rep.id then has = true end end
    check(has, "the list has the character", tostring(S.rep.name) .. ", " .. #rows .. " row(s)")
    shot("q278m_list")
    -- Find: a part of the name keeps the row, nonsense leaves none
    local part = string.sub(tostring(S.rep.name), 1, 4)
    pcall(function() w.find:setText(part) end)
    local n1 = #w:rows()
    pcall(function() w.find:setText("zzqqxx") end)
    local n2 = #w:rows()
    pcall(function() w.find:setText("") end)
    check(n1 >= 1 and n2 == 0, "Find filters the list", "\"" .. part .. "\": " .. n1 .. ", \"zzqqxx\": " .. n2)
    -- the keyboard picks a row; Return opens it
    w.sel = nil
    w:keyOther(Keyboard.KEY_DOWN)
    check(w.sel ~= nil, "the keyboard's Down picks a row", tostring(w.sel))
    w:keyOther(Keyboard.KEY_RETURN)
    check(w.open == w.sel and w.open ~= nil, "Return opens the picked report", tostring(w.open))
end)
step(40, function()
    local w = W()
    if not w then return end
    shot("q278m_open")
    setTheme(1)
end)
step(30, function() shot("q278m_dark"); setTheme(2) end)
step(30, function() shot("q278m_light"); setTheme(3) end)
step(30, function()
    shot("q278m_hc")
    setTheme(S.themeWas or 1)
    local w = W()
    if not w then return end
    w:keyOther(Keyboard.KEY_RETURN)   -- (open: Return goes back to the list)
end)
step(20, function()
    local w = W()
    if not w then return end
    check(w.open == nil, "Return in the report goes back to the list")
    -- the pad: Down picks, A (openSel) opens, back
    -- (the desk windows' controller walks their stops: the Find box first, then the rows)
    w.sel = nil
    w.focusId = nil
    local presses = 0
    for _ = 1, 4 do
        if w.sel then break end
        pcall(function() w:joyDir("down") end)
        presses = presses + 1
    end
    check(w.sel ~= nil, "the pad's Down reaches a row and picks it", tostring(w.sel) .. " after " .. presses .. " press(es), focus " .. tostring(w.focusId))
    pcall(function() w:openSel() end)
    check(w.open ~= nil, "the pad's A (Open) opens it")
    pcall(function() w:backToList() end)
    -- Delete asks first
    w.sel = S.rep.id
    w:keyOther(Keyboard.KEY_DELETE)
    check(w.confirm == "delete", "Delete asks first", tostring(w.confirm))
    check(IM.get(S.rep.id) ~= nil, "asking removes nothing yet")
end)
step(20, function()
    local w = W()
    if not w then return end
    shot("q278m_delete_ask")
    w:keyOther(Keyboard.KEY_RETURN)   -- (Dec 22 2026: Return answers nothing under the Delete question)
    check(w.confirm == "delete" and IM.get(S.rep.id) ~= nil, "Return leaves the report and the question as they are")
    w:delete()
end)
step(20, function()
    local w = W()
    pcall(function() IM.reset() end)
    check(IM.get(S.rep.id) == nil and #IM.list() == S.n0 - 1, "yes removes the report (from the list and the file)", #IM.list() .. " left")
    local has = false
    for _, r in ipairs((w and w:rows()) or {}) do if r.id == S.rep.id then has = true end end
    check(not has, "and the list no longer shows it")
    pcall(function() w:close() end)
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
