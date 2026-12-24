-- ZeDUI/tools/qa/fx_queue_pad.lua  (Dec 23 2026, QA; tag fx_queue_pad): punch 348's points 2, 3 and 4 by a controller's own buttons, in
-- Sandbox options on the pause screen (the list: ZeDUI/qa/next_pair_20261223/to_press.md; its point 1 is fx_left.txt again).
--   348.2  a number: A, typed with the keys of ZeD's keyboard, RT let go: the mark is on that row. The same with Find
--   348.3  a change applied, History, A on it: the Changed page opens with the mark on Apply
--   348.4  that change put back by hand on the Changed page: its row stays under the mark until the page is turned
-- look_edges.lua (Build's) has the question's mark, Up, B, X, A and the keyboard's own accept by call: not again here. The buttons are the
-- stand-in controller's (fx_pad.lua): the game presses them itself. fx_pad.lua leaves RT out, so this script answers for RT.
-- One harmless switch of the save is changed by Apply and changed back by Apply; the entries it adds to History are taken out.
-- zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first.
if not (RT and QAPAD) then error("fx_queue_pad: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_queue_pad")
Q.maxMs = 300000
local MM, P = ZeD.MainMenu, QAPAD
local core = getCore()
local S = { ok = true, rt = false }
local function check(ok, what, detail) return Q.check(ok, what, detail) end
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, "set-up: " .. what, detail) end
    return ok and true or false
end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function W() return MM.pauseSandbox end
local function page() local w = W(); local g = w:pages()[w.pageIdx]; return g and g.raw end
local function keyboard() return ZeD.Keyboard.isVisible() end
local function words()
    local w, f = W(), P.jd and P.jd.focus
    return "view " .. tostring(MM.pauseView) .. ", page " .. tostring(page()) .. ", question " .. tostring(w.confirm) .. ", the mark on " .. tostring(w.focusId)
        .. ", changed " .. tostring(w:anyChanged()) .. ", keyboard " .. tostring(keyboard())
        .. ", the controller is with " .. tostring(f and (f == MainScreen.instance and "the pause screen" or f.Type))
end
local function live(name) return tostring(getSandboxOptions():getOptionByName(name):getValueAsString()) end
local function specOf(row) for _, b in ipairs(W()._specs or {}) do if b.rowRef == row then return b end end return nil end
local function shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_queue_pad_" .. name .. ".png") end)
    step(45, function() end)
end
-- the right trigger, down and let go
local function trigger()
    step(4, function() S.rt = true end)
    step(8, function() S.rt = false end)
    step(20, function() end)
end
-- one key of ZeD's keyboard: gone to, and pressed with A
local function typeKey(ch)
    step(4, function()
        local k = ZeD.Keyboard.instance
        for r, row in ipairs(k and k._rows or {}) do for c, key in ipairs(row) do if key.lo == ch() then k._focus = { r, c } end end end
        local f = k and k._rows[k._focus[1]][k._focus[2]]
        need(f and f.lo == ch(), "the keyboard has the key", tostring(ch()))
    end)
    P.tap(step, "A")
end
local function history()
    local md = ModData.getOrCreate("ZeD_SandboxHistory")
    md.entries = md.entries or {}
    return md.entries
end

Q.step(5, function()
    ZEDQA_HOME("fx_queue_pad")
    S.was = RT.isOpen()
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    S.hist = #history()
end)
Q.step(40, function()
    if not (W() and not up() and P.on()) then S.ok = false; check(false, "set-up: Sandbox options is there, and the stand-in controller is on"); return end
    S.rtWas = isJoypadRTPressed
    isJoypadRTPressed = function(id) if id == 0 then return S.rt end return S.rtWas(id) end
    P.jd.focus = nil
end)
P.tap(step, "Start")
waitFor(5, 300, up, function(ok) need(ok, "Start brings the pause screen") end)
step(40, function() need(P.jd.focus == MainScreen.instance, "the pause screen has the controller", words()); MM.openSandboxIG() end)
waitFor(10, 300, function() return MM.pauseView == "sandbox" and W():isVisible() and MM.gamepad() end, function(ok) need(ok, "Sandbox options is up, on a controller", words()) end)
step(30, function() end)
-- (older than the pair: the window opens, and a page turned by LB or RB comes up, with no control marked)
step(1, function() check(W().focusId ~= nil, "Sandbox options, opened with the controller: one of its controls has the mark", "the mark on " .. tostring(W().focusId)) end)
shot("0_opened")
step(45, function() end)

-- ===================================================================== 348.2: a number, typed, RT
for _ = 1, 30 do
    step(1, function() if not S.num then P.down("RB") end end)
    step(3, function() P.up() end)
    step(8, function()
        if S.num then return end
        for _, b in ipairs(W()._specs or {}) do
            local r = b.rowRef
            if not S.num and r and r.kind == "entry" and r.name and not W():rowDisabled(r) then
                local o = getSandboxOptions():getOptionByName(r.name)
                for _, d in ipairs({ "2", "3", "1" }) do
                    if not S.num and o and o:isValidString(d) and (tonumber(W():rowValue(r)) or -1) ~= tonumber(d) then S.num, S.id, S.digit = r, b.id, d end
                end
            end
        end
    end)
end
step(5, function()
    if not need(S.num ~= nil, "a page with a number that can be 1, 2 or 3") then return end
    S.old = W():rowValue(S.num)
    W().focusId = S.id
end)
P.tap(step, "A")
waitFor(5, 200, keyboard, function(ok) need(ok and P.jd.focus == ZeD.Keyboard.instance, "A on the number opens ZeD's keyboard, with the controller", words()) end)
step(20, function() end)
typeKey(function() return S.digit end)
shot("1_number_typed")
step(1, function() need(keyboard(), "the keyboard is still up", words()) end)
trigger()
step(10, function()
    local w = W()
    check(not keyboard() and P.jd.focus == MainScreen.instance and w.focusId == S.id and specOf(S.num) ~= nil, "punch 348 point 2: a number typed, RT: the keyboard goes and the mark is still on that row",
        S.num.name .. ", " .. words())
    Q.say("NOTE the row went from " .. tostring(S.old) .. " to " .. tostring(w:rowValue(S.num)) .. ", typed " .. S.digit .. " (typing takes the old number's place)")
end)
shot("2_number_after_rt")
step(1, function() S.at = W().focusId end)
P.tapDir(step, "down")
step(5, function()
    check(W().focusId ~= nil and (W().focusId ~= S.at), "punch 348 point 2: ... and the D-pad goes on from there", "from " .. tostring(S.at) .. " to " .. tostring(W().focusId))
    W():undoAll()
end)

-- the same with Find
step(20, function() W().focusId = "field:find" end)
P.tap(step, "A")
waitFor(5, 200, keyboard, function(ok) need(ok, "A on Find opens ZeD's keyboard", words()) end)
step(20, function() end)
typeKey(function() return "z" end)
typeKey(function() return "o" end)
step(1, function() need(keyboard(), "the keyboard is still up", words()) end)
trigger()
step(10, function()
    local t = tostring(W().find:getInternalText())
    check(not keyboard() and P.jd.focus == MainScreen.instance and W().focusId == "field:find", "punch 348 point 2: Find, typed, RT: the keyboard goes and the mark is still on Find", words())
    check(t == "zo", "punch 348 point 2: ... with the letters typed", t)
end)
shot("3_find_after_rt")
step(1, function() W().find:setText("") end)
step(20, function() end)

-- ===================================================================== 348.3: applied, History, A on it
step(1, function()
    local N = ZeD.SandboxNotes
    for _, r in ipairs(W():allRows()) do
        local n = r.name
        if not S.tick and r.kind == "tick" and not W():rowDisabled(r) and N.risk(n) == "" and N.when(n) == "now" and n ~= "ZombieMigrate"
            and string.find(n, "Map.", 1, true) ~= 1 and string.find(n, "MultiplierConfig.", 1, true) ~= 1 then S.tick, S.from = r, W():rowValue(r) end
    end
    if not need(S.tick ~= nil, "a switch that can be changed in a running game") then return end
    S.liveWas = live(S.tick.name)
    Q.say("NOTE the switch is " .. S.tick.name .. ", " .. S.liveWas)
    W():setRowValue(S.tick, S.from == "true" and "false" or "true")
    W():refreshDiff(true)
end)
-- Y, then A at its question
local function apply(what)
    P.tap(step, "Y")
    step(20, function() need(W().confirm == "apply" and W().focusId == "confirm:yes", what .. ": Y asks, the mark on Apply", words()) end)
    P.tap(step, "A")
    waitFor(20, 600, function() return not W().confirm and not W():anyChanged() end, function(ok) need(ok, what .. ": A applies it", words()) end)
    step(20, function() end)
end
apply("the switch")
step(1, function() need(live(S.tick.name) ~= S.liveWas and #history() == S.hist + 1, "the switch is changed in the save, and History has it", live(S.tick.name)) end)
P.tap(step, "RB")
step(10, function() need(page() == "~history", "RB from the Changed page: History", words()) end)
-- (a page turned by RB has no mark. The first press starts from its first row and goes on from there, unseen: Down passes the newest
-- change, and with one change in History it lands on Close. From Close, Up goes to the list or to Find, and Right from Find to the list)
local function onChange() local r = W():focusedRow(); return r ~= nil and r.histOf == S.tick end
step(1, function() S.path = {} end)
for _ = 1, 14 do
    step(1, function()
        if onChange() then return end
        local at = W().focusId
        S.path[#S.path + 1] = tostring(at)
        P.dir((at == nil and "down") or (at == "field:find" and "right") or "up")
    end)
    step(4, function() P.up() end)
    step(6, function() end)
end
step(5, function()
    local way = "the mark from " .. table.concat(S.path, " to ")
    if need(onChange(), "the D-pad goes to the change in History", words() .. ", " .. way) then Q.say("NOTE History after RB, Down first: " .. way .. " to " .. tostring(W().focusId) .. ", the change") end
end)
shot("4_history")
P.tap(step, "A")
step(15, function()
    check(page() == "~changed" and W().focusId == "apply" and W():anyChanged() and W():rowValue(S.tick) == S.from, "punch 348 point 3: A on a change in History: the Changed page, the mark on Apply",
        words() .. ", the switch " .. tostring(W():rowValue(S.tick)))
    check(live(S.tick.name) ~= S.liveWas, "punch 348 point 3: ... and nothing is applied yet", live(S.tick.name))
end)
shot("5_changed_apply")

-- ===================================================================== 348.4: put back by hand on the Changed page
for _ = 1, 6 do
    step(1, function() if W():focusedRow() ~= S.tick then P.dir("up") end end)
    step(4, function() P.up() end)
    step(6, function() end)
end
step(5, function() if need(W():focusedRow() == S.tick, "Up goes to the switch's row", words()) then S.id = W().focusId end end)
P.tap(step, "A")
step(40, function()
    check(not W():anyChanged() and specOf(S.tick) ~= nil and W():focusedRow() == S.tick and page() == "~changed", "punch 348 point 4: put back to what the save has: its row stays, with the mark on it", words())
end)
shot("6_put_back")
P.tap(step, "RB")
P.tap(step, "LB")
step(15, function() check(page() == "~changed" and specOf(S.tick) == nil, "punch 348 point 4: ... until the page is turned: then it is gone", words()) end)

-- the save as it was: the switch back, by Apply
step(5, function() W():setRowValue(S.tick, S.from); W():refreshDiff(true); need(W():anyChanged(), "the switch can go back", words()) end)
apply("the switch back")
step(5, function() check(live(S.tick.name) == S.liveWas, "the switch is as it was", live(S.tick.name)) end)

Q.mark()
Q.step(5, function()
    P.up()
    S.rt = false
    if keyboard() then ZeD.Keyboard.instance:accept() end
    local w = W()
    if w then
        if w.confirm then w:setConfirm(false) end
        w.find:setText("")
        if w:isVisible() and w:anyChanged() then w:undoAll() end
    end
    if S.tick and live(S.tick.name) ~= S.liveWas then
        getSandboxOptions():getOptionByName(S.tick.name):parse(S.liveWas)
        getSandboxOptions():toLua()
        Q.say("NOTE the switch was put back by hand")
    end
    local h = history()
    while S.hist and #h > S.hist do table.remove(h) end
    if up() then ZeD.openPauseScreen() end
end)
Q.waitFor(10, 300, function() return not up() end, function() end)
Q.step(20, function()
    P.off()
    if S.rtWas then isJoypadRTPressed = S.rtWas end
    if ZeD.QuickChords and ZeD.QuickChords.release then ZeD.QuickChords.release() end
    ZeD.Input.Detector.setLockedMode(nil)
    check(not up() and not keyboard() and #history() == S.hist and JoypadState.players[1] == nil and (not S.tick or live(S.tick.name) == S.liveWas),
        "put back: the game goes on, no controller, the setting and History as they were", tostring(S.tick and live(S.tick.name)))
    if S.was then RT.pairOpen() end
end)
Q.start()
