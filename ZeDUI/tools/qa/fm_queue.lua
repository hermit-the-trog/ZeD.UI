-- ZeDUI/tools/qa/fm_queue.lua  (Dec 23 2026, QA; tag fm_queue): MAIN MENU ONLY. What is left to press at the main menu of
-- punches 347 and 349. Both lines, once and unattended; no character, no kit. Start it with fm_queue.txt, which says how.
--
-- PUNCH 349, a picture each of Join and Mail: Join on its Saved and its Public tab, Mail on its Inbox and its Sent tab, whole
-- screens. Look at the right edge of each tab: the dark line one dot wide between a tab and what is behind it is gone. The
-- script prints each tab's place on the screen, for the enlargement. (The Mods screen's pictures: fm_cover.txt.)
-- PUNCH 347 point 2, a long mod list: 48 sets of mod options (the mod ZeDQA_ManyOptions, folder fm_queue_mods) in Options. Every
-- page is there in the mods' order, with its titles and settings in the order the mod made them. Then Nearby loot key on ZeD
-- setup: the row asks for a key, takes it, Apply saves it, and it is there when Options opens again. The pause screen's half is
-- fm_queue_pause.txt.
-- HOW IT IS PRESSED: tabs and rows by the answer their own click runs, the key by the window's key catcher.
-- PUTS BACK: the key (none), Join's and Mail's tabs, the game's note about mods, the lightning, the main window. The mailbox is
-- made up and lives in memory only: while Mail is up its store reads and writes nothing.
-- SIX PICTURES, with the screen's size at the end: zqa_fm_queue_1_join_saved, _2_join_public, _3_mail_inbox, _4_mail_sent,
-- _5_options_mod (one of the 48 pages), _6_options_key (Nearby loot key set).
local TAG = "fm_queue"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.act and MM.openMail and MM.openOptions and ZeD.MailStore and MainScreen and MainScreen.instance) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local MS = ZeD.MailStore
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local S = { pass = 0, fail = 0, stages = {}, si = 1, maxMs = 150000, start = getTimestampMs(), pics = 0 }
local X = {}          -- the part that runs: X.over says it is left out from here on
local K = {}          -- the key's part

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
-- after(ms, fn): fn once that time has passed and three frames were drawn; waitFor(cond, most, fn): fn(met) as soon as
-- the condition holds, or when its time is up; C: a stage that is left out when the part's set-up failed
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end
local function part() after(300, function() X = { over = S.dead } end) end
local function find(list, id) for _, h in ipairs(list or {}) do if h.id == id then return h end end return nil end
local function press(list, id)
    local h = find(list, id)
    if not (h and h.fn) or h.disabled then return false end
    h.fn()
    return true
end
local function shoot(name)
    S.pics = S.pics + 1
    getCore():TakeFullScreenshot("zqa_fm_queue_" .. name .. "_" .. SIZE .. ".png")
end
local function calm() local z = MM._life and MM._life.zap; if z then z.t0, z.nextAt = nil, 1e15 end end

local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
local function toMain()
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
waitFor(deskUp, 30000, function() end)
after(1500, function() end)             -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    if not (met and MM.root.joinWin and MM.root.mailWin and MM.root.optsWin) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    toMain()
    S.nag = not getCore():isModsPopupDone()
    if S.nag then getCore():setModsPopupDone(true) end
    calm()
end)

-- ----------------------------------------------------------------------------
-- Punch 349: the tabs of Join and Mail
-- ----------------------------------------------------------------------------
-- each tab's place on the screen, for the enlargement
local function places(w, pre, ids, title)
    local t = {}
    for _, id in ipairs(ids) do
        local h = find(w._hits, pre .. id)
        t[#t + 1] = id .. " " .. (h and (h.x .. "," .. h.y .. " " .. h.w .. " by " .. h.h) or "not there")
    end
    note(title .. "'s tabs on the screen (x,y, width by height): " .. table.concat(t, "; "))
end
local function tabs(view, win, pre, open, first, second, at, title)
    part()
    after(60, C(open))
    waitFor(over(function() return MM.view == view and win():isVisible() and find(win()._hits, pre .. second) ~= nil end), 10000, C(function(met)
        need(met, "set-up: " .. title .. " is up with its tabs", "view " .. tostring(MM.view))
    end))
    for i, id in ipairs({ first, second }) do
        after(250, C(function() need(press(win()._hits, pre .. id), "set-up: the tab " .. id .. " takes a press") end))
        after(1200, C(function()
            calm()
            local w = win()
            check(at(w) == id and MM.view == view, "punch 349 " .. title .. ": the tab " .. id .. " is shown, for its picture", "on " .. tostring(at(w)))
            if i == 1 then places(w, pre, { first, second }, title) end
        end))
        after(500, C(function() shoot((view == "join" and i or i + 2) .. "_" .. view .. "_" .. id) end))
        after(2000, function() end)
    end
end
tabs("join", function() return MM.root.joinWin end, "join:tab:", function() S.joinTab = MM.root.joinWin.tab; MM.act.join() end,
    "saved", "public", function(w) return w.tab end, "Join")
after(100, function() if not S.dead then if S.joinTab then MM.root.joinWin:setTab(S.joinTab) end; toMain() end end)

-- a mailbox of a made-up server, kept in memory: the store's own reader and writer stand aside
after(300, function()
    X = { over = S.dead }
    if X.over then return end
    S.io = { r = MS.io.reader, w = MS.io.writer }
    MS.io.reader = function() return nil end
    MS.io.writer = function() return { write = function() end, close = function() end } end
    MS.reset()
    local b = MS.box("127.0.0.1:16261", "QA", "QA server")
    local now = getTimestamp()
    MS.receive(b, { id = 1, from = "Postmaster", to = "QA", t = now - 86400, day = 3, subj = "Welcome", text = "Your mailbox is open.\nLetters come in when you join." })
    MS.receive(b, { id = 2, from = "Neighbor", to = "QA", t = now - 3600, day = 9, subj = "The well by the farm", text = "The water is clean again. Bring a bucket." })
    local m = MS.queue(b, "Neighbor", "Re: The well by the farm", "On my way tomorrow.")
    if m then MS.sent(b, m.cid) end
    MS.dialed(b)
    S.mailTab = MM.root.mailWin.folder
end)
tabs("mail", function() return MM.root.mailWin end, "mail:tab:", function() MM.root.mailWin.boxKey = nil; MM.openMail() end,
    "inbox", "sent", function(w) return w.folder end, "Mail")
local function mailAway()
    if not S.io then return end
    local w = MM.root.mailWin
    if S.mailTab then w:pickFolder(S.mailTab) end
    w.boxKey, w.sel = nil, nil
    MS.io.reader, MS.io.writer = S.io.r, S.io.w
    S.io = nil
    MS.reset()
end
after(100, function() if not S.dead then toMain() end end)
after(300, function() mailAway() end)

-- ----------------------------------------------------------------------------
-- Punch 347 point 2: Options with a long list of mods
-- ----------------------------------------------------------------------------
local function opts() return MM.root.optsWin end
local function optsUp() return MM.view == "options" and opts():isVisible() and find(opts()._specs, "apply") ~= nil end
local function openOpts(what)
    after(60, C(function()
        local t = getTimestampMs()
        MM.openOptions()
        note(what .. ": " .. (getTimestampMs() - t) .. " ms in ZeD's own call to open it")
    end))
    waitFor(over(optsUp), 15000, C(function(met) need(met, "set-up: Options is up", "view " .. tostring(MM.view) .. ", question " .. tostring(opts().confirm)) end))
end
-- ZeD setup's page and the row of Nearby loot key on it
function K.row()
    local w, o = opts(), ZeD.Settings.nearbyLootKeyOption
    for i, p in ipairs(w:pages()) do
        if p.setup then
            for _, r in ipairs(w:rowsFor(p)) do if r.kind == "key" and r.entry and r.entry == (o and o.element) then return r, i end end
        end
    end
    return nil
end
function K.show()
    local w = opts()
    for _, s in ipairs(w._specs or {}) do if s.rowRef and s.rowRef == K.r then w.scroll = math.max(0, (s.ry or 0) - 200) end end
end
part()
openOpts("Options with 48 more mods")
after(400, C(function()
    if not need(ZEDQA_MANY ~= nil, "set-up: the mod ZeDQA_ManyOptions is on (start it with -ModFolders fm_queue_mods.txt)") then return end
    local r = ZEDQA_MANY.check(opts())
    check(ZEDQA_MANY.good(r), "punch 347 point 2, main menu: each mod's page has its settings in the order the mod made them", ZEDQA_MANY.words(r))
    for i, p in ipairs(opts():pages()) do
        if p.mod and p.mod.id == "ZeDQA_Many24" then press(opts()._hits, "options:page:" .. i); opts().pageIdx, opts().scroll = i, 0 end
    end
end))
after(700, C(function() calm(); shoot("5_options_mod") end))
after(2000, function() end)
after(60, C(function()
    local r, at = K.row()
    if not need(r and at, "set-up: Nearby loot key has a row on ZeD setup") then return end
    K.key, K.name = ZEDQA_MANY.freeKey()
    if not need(K.key, "set-up: a key that nothing uses") then return end
    K.r, K.was = r, ZeD.Settings.nearbyLootKeyOption:getValue()
    opts().pageIdx, opts().scroll = at, 0
end))
after(300, C(K.show))
after(300, C(function() opts():activateRow(K.r) end))
after(400, C(function()
    if not need(opts().confirm == "key" and opts().catcher ~= nil, "punch 347 point 2, main menu: a press on Nearby loot key asks for a key", "question " .. tostring(opts().confirm)) then return end
    opts().catcher:onKeyRelease(K.key)
end))
after(400, C(function()
    need(not opts().confirm and press(opts()._specs, "apply"), "punch 347 point 2, main menu: the key is taken and Apply can be pressed",
        "question " .. tostring(opts().confirm) .. ", " .. tostring(K.name) .. ", the row's key " .. tostring(K.r.entry.keyCode))
    K.applied = true
end))
after(700, C(function()
    if opts().confirm == "restart" then note("the restart note came up with Apply: answered"); opts():answerRestart() end
    calm()
    shoot("6_options_key")
end))
after(2000, function() end)
after(100, C(function() toMain() end))
waitFor(over(function() return MM.view == "main" end), 4000, C(function() end))
openOpts("Options again")
after(300, C(function()
    local r, o = K.row(), ZeD.Settings.nearbyLootKeyOption
    -- (what the game would read at its next start: the option emptied, and read back from the file)
    local held = o:getValue()
    o.key = -1
    PZAPI.ModOptions:load()
    local filed = o:getValue()
    if filed == -1 then o.key = held end
    check(held == K.key and filed == K.key and r ~= nil and r.entry.keyCode == K.key,
        "punch 347 point 2, main menu: Nearby loot key is set, saved, and shown when Options opens again",
        tostring(K.name) .. " is " .. tostring(K.key) .. ", the setting " .. tostring(held) .. ", in the file " .. tostring(filed) .. ", on the row " .. tostring(r and r.entry.keyCode) .. ", before " .. tostring(K.was))
    if r then K.r = r; opts():activateRow(r) end
end))
after(400, C(function() press(opts()._specs, "confirm:clear") end))
after(300, C(function() press(opts()._specs, "apply") end))
after(500, C(function()
    if opts().confirm == "restart" then opts():answerRestart() end
    check(ZeD.Settings.nearbyLootKeyOption:getValue() == 0, "punch 347 point 2, main menu: No key and Apply take the key away again", "the setting " .. tostring(ZeD.Settings.nearbyLootKeyOption:getValue()))
end))

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(100, function()
    X = {}
    if S.dead then return end
    mailAway()
    local w, o = opts(), ZeD.Settings.nearbyLootKeyOption
    if w.confirm then w:setConfirm(false) end
    if K.applied and o and o:getValue() ~= (K.was or 0) then o:setValue(K.was or 0); PZAPI.ModOptions:save() end
    MainScreen.instance.mainOptions.gameOptions.changed = false
    toMain()
    local z = MM._life and MM._life.zap
    if z then z.nextAt = 0 end
    if S.nag then getCore():setModsPopupDone(false) end
end)
waitFor(function() return S.dead or deskUp() end, 5000, function() end)
after(500, function()
    if not S.dead then
        check(MM.view == "main" and deskUp(), "put back: the main window", "view " .. tostring(MM.view))
        note(S.pics .. " pictures of 6, " .. SIZE)
    end
    if S.errs then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list") end
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s")
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", "view " .. tostring(MM.view))
        S.si, S.t0 = S.tail, nil
        return
    end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages, " .. SIZE .. ")")
