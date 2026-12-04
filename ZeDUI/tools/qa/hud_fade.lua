-- ZeDUI/tools/qa/hud_fade.lua  (Dec 4 2026, QA; tag hf): IN GAME, ZeD on, ONLY ON A THROWAWAY SAVE (the Lifestyle
-- round's: lifestyle_side_run.ps1 -Man lifestyle_hobbies_zed.txt -Mouse makes and deletes it), with QA's real
-- pointer (release_check_mouse.ps1, started by the runner's -Mouse; without it the pointer checks are skipped).
-- Punch 285, the HUD fading when left alone (Build 2b861287d, ZeD_HudFade.lua), Build's checks by number:
--   1. Hands off for 10 s: the watch, belt, moodles, hints and the action bar fade out over about a second (the
--      driver's dash in 9). Pictures before, half way and after.
--   2. Wakes: a moodle coming on (Thirst; and not one going away); a right-click menu with the mouse (6's real right-click)
--      and with the pad (the input locked to the pad, the game's world menu); the pointer resting half a second where
--      the belt sits, and not a steady sweep across it (quick and slow); the pad's belt and the D-pad wheels; the
--      dash's radio knob (9).
--   3. Holds while the Character window (ZeD's inventory) or the World window is open, the count starting when it
--      closes; a rolled-up window does not hold.
--   4. Pause (speed 0, and the pause menu): the count waits, no fade while paused, the rest of the time after.
--   5. A new message while faded: its balloon shows, the rest stays faded, nothing wakes.
--   6. Faded, a real right-click where the belt sits reaches the world (the world's menu opens); shown, the belt takes
--      it; the belt takes clicks again from about half back, and lets go at half on the way out.
--   7. Off, 30 seconds and 1 minute picked on ZeD setup's row in the pause menu's Options and Applied: each holds
--      after Apply (Off never fades; 30 s and 1 min by their times); 10 seconds put back the same way. First a pick
--      left without Apply (Back, then Discard) changes nothing.
--   8. (hud_fade_lang.lua: the setting's name and help line in German, at the main menu)
--   9. The car: the driver's dash fades with the rest; faded, a wheel turn on its radio knob does nothing (the world's);
--      shown, a turn of the knob starts the count over, so it does not fade at the 10 s mark, and fades 10 s after.
-- Pictures hf_NN_<what> in Zomboid/Screenshots. Every check line starts with its number.
-- Puts back: the wraps it made (HF.wake, HF.run), the stats it raised, windows, menus, speed, the input lock, its
-- message, the car, and the setting at 10 seconds (Applied).

local TAG = "hf"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, ok = true, wakes = {}, runTypes = {}, worldMenuAt = nil }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function skip(what, why) say("SKIP " .. what .. " | " .. tostring(why)) end
local function note(s) say("NOTE " .. tostring(s)) end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("hf_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function now() return getTimestampMs() end
-- the queue: after(ms, fn) runs fn ms after the step before it ended; fn returning "wait" runs it again next frame
local function after(ms, fn) S.steps[#S.steps + 1] = { ms = ms, fn = fn } end

local p = getPlayer()
local HF = ZeD and ZeD.HudFade or nil
local MM = ZeD and ZeD.MainMenu or nil
local H = {}   -- (helpers in a table: Kahlua's 200 locals)

function H.f2(x) if type(x) ~= "number" then return tostring(x) end; return string.format("%.2f", x) end
function H.ms(t) if type(t) ~= "number" then return "never" end; return tostring(math.floor(t)) .. " ms" end
function H.a() local a = -1; pcall(function() a = HF.alpha(0) end); return a end
function H.live() local v = nil; pcall(function() v = HF.live(0) end); return v end
function H.why() local w = nil; pcall(function() w = HF.why(0) end); return w end
function H.st() return HF and HF._st and HF._st[0] or nil end
function H.belt() local B = ZeD.Belt; return B and B._huds and B._huds[0] or nil end
function H.dash() local d = nil; pcall(function() d = ZeD.Dashboard.getInstance(0) end); return d end
function H.vis(el) local v = false; pcall(function() v = el:getIsVisible() end); return v and true or false end
function H.real(el) local j = el and rawget(el, "javaObject"); pcall(function() j = HF.realOf(j) end); return j end
function H.consumes(el) local v = nil; pcall(function() v = H.real(el):isConsumeMouseEvents() end); return v end
function H.idle(ms) pcall(HF.debugIdle, 0, ms) end
function H.wake(w) pcall(HF.wake, 0, w or "qa") end
function H.seconds() local v = nil; pcall(function() v = ZeD.Settings.hudFadeSeconds() end); return v end
function H.stored() local v = nil; pcall(function() v = ZeD.Settings.hudFadeOption:getValue() end); return v end
-- the wakes HF.wake heard since t (w: only those of that kind)
function H.woke(t, w)
    for _, x in ipairs(S.wakes) do if x.t >= t and (w == nil or x.why == w) then return x end end
    return nil
end
function H.wokeList(t)
    local out = {}
    for _, x in ipairs(S.wakes) do if x.t >= t then out[#out + 1] = x.why end end
    if #out == 0 then return "none" end
    return table.concat(out, ",")
end
function H.errTotal()
    local n = 0
    pcall(function()
        for _, c in pairs(ZeD.ErrorBox.errorsBySource()) do n = n + (tonumber(c) or (type(c) == "table" and #c) or 0) end
    end)
    return n
end
function H.closeMenus()
    pcall(function() local v = getPlayerContextMenu(0); local m = v and v._zedMenu; if m then m:close() end end)
    pcall(function() local v = getPlayerContextMenu(0); if v and v:getIsVisible() then v:closeAll() end end)
end
function H.menuUp()
    local up = false
    pcall(function() local v = getPlayerContextMenu(0); up = (v ~= nil and v:isAnyVisible()) or (v ~= nil and v._zedMenu ~= nil and v._zedMenu.open == true) end)
    return up and true or false
end
function H.pauseUp()
    local up = false
    pcall(function() local ms = MainScreen and MainScreen.instance; up = ms ~= nil and ms.inGame == true and ms:isVisible() end)
    return up and true or false
end
function H.escape() pcall(ToggleEscapeMenu, Keyboard.KEY_ESCAPE) end
function H.paused() local v = false; pcall(function() v = isGamePaused() end); return v and true or false end
function H.speed(n)
    if ZEDQA_SPEED then pcall(ZEDQA_SPEED, n) else pcall(setGameSpeed, n) end
end
function H.charWin() local w = nil; pcall(function() w = ZeD_CharacterWindow.getWindow(0) end); return w end
function H.worldWin() local w = nil; pcall(function() w = ZeD_WorldWindow.getWindow(0) end); return w end
function H.up(w) return w ~= nil and H.vis(w) end
function H.stat(k, v)
    local st = p:getStats()
    if v == nil then local r = nil; pcall(function() r = st:get(k) end); return r end
    pcall(function() st:set(k, v) end)
end
-- the first slot of the belt, its middle in screen pixels; the belt's left, right and middle row
function H.slotXY()
    local b = H.belt()
    if not b then return nil end
    local ax, ay = b:getAbsoluteX(), b:getAbsoluteY()
    for _, bx in ipairs(b._boxes or {}) do
        if bx.kind == "slot" and bx.w and bx.w > 0 then return math.floor(ax + bx.x + bx.w / 2), math.floor(ay + bx.y + bx.h / 2) end
    end
    return nil
end
function H.beltRow()
    local b = H.belt()
    if not b then return nil end
    local x1, x2, ym = nil, nil, nil
    local ax, ay = b:getAbsoluteX(), b:getAbsoluteY()
    for _, bx in ipairs(b._boxes or {}) do
        if bx.w and bx.w > 0 then
            if not x1 or ax + bx.x < x1 then x1 = ax + bx.x end
            if not x2 or ax + bx.x + bx.w > x2 then x2 = ax + bx.x + bx.w end
            if bx.kind == "slot" and not ym then ym = ay + bx.y + bx.h / 2 end
        end
    end
    if not (x1 and x2 and ym) then return nil end
    return math.floor(x1), math.floor(x2), math.floor(ym)
end
-- a spot on the world well clear of the HUD (above the character's head)
function H.neutral() return math.floor(getCore():getScreenWidth() * 0.5), math.floor(getCore():getScreenHeight() * 0.3) end

-- ---- the real pointer (release_check_mouse.ps1)
local MOUSE = true
function H.mouseReq(line)
    pcall(function() local fw = getFileWriter("zedqa_click_done.txt", true, false); fw:write(""); fw:close() end)
    pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write(line); f:close() end)
end
function H.mouseDone()
    local r = getFileReader("zedqa_click_done.txt", false)
    local l = r and r:readLine()
    if r then r:close() end
    return l ~= nil and l:find("done", 1, true) ~= nil
end
-- a pointer request and its wait, two steps; line() gives the request ("move x y", "right x y", "sweep x1 y1 x2 y2 ms",
-- "wheel x y n") or nil; S.mDone is the clock when the helper said done
local function cursor(ms, line, capMs)
    after(ms, function()
        S.mT, S.mDone = nil, nil
        if not (MOUSE and S.ok) then return end
        local l = line()
        if not l then note("the pointer: nowhere to go"); return end
        S.mT = now()
        H.mouseReq(l)
    end)
    after(0, function()
        if not (MOUSE and S.mT) then return end
        if H.mouseDone() then S.mDone = now(); return end
        if now() - S.mT < (capMs or 9000) then return "wait" end
        MOUSE = false
        note("the real pointer never answered (no release_check_mouse.ps1): its checks are skipped")
    end)
end
local function waitFor(pred, ms, name)
    return function()
        S.w0 = S.w0 or now()
        local ok, r = pcall(pred)
        if ok and r then S.w0 = nil; S[name] = true; return end
        if now() - S.w0 < ms then return "wait" end
        S.w0 = nil
        S[name] = false
    end
end
-- the frame watcher (OnPreUIDraw, after the fade's own tick): S.samp(t) when set
local function onPre()
    if S.samp then
        local ok, e = pcall(S.samp, now())
        if not ok then S.samp = nil; note("the frame watcher threw: " .. tostring(e)) end
    end
end
-- min and max alpha from now on (S.mm)
function H.watchMinMax()
    S.mm = { lo = 2, hi = -1, n = 0, whys = {} }
    S.samp = function()
        local a = H.a()
        local m = S.mm
        m.n = m.n + 1
        if a < m.lo then m.lo = a end
        if a > m.hi then m.hi = a end
        local w = H.why()
        if w then m.whys[w] = true end
    end
end
function H.whys(m)
    local t = {}
    for k in pairs(m and m.whys or {}) do t[#t + 1] = k end
    table.sort(t)
    return table.concat(t, ",")
end
-- the fade out from now: when the alpha first dropped below 1, when it reached 0, the frame it crossed half, and the
-- belt's pass flag on the way (S.fo)
-- (Dec 4 2026, after the first 4K run: a picture stops the game for a second or more at 4K, inside the frame that
-- takes it, so times are read from the frames themselves: the lowest alpha before 9.7 s (lo97), and the fade's length
-- from its slope between its first frame under 1 and its first under 0.6, both before the half-way picture)
function H.watchFadeOut()
    S.fo = { t0 = now(), down = nil, zero = nil, half = nil, letGoA = nil, letGoPrev = nil, prevA = nil, holdLo = 2,
        lo97 = 2, n97 = 0, aDown = nil, t6 = nil, a6 = nil }
    S.samp = function(t)
        local f = S.fo
        local a = H.a()
        if t - f.t0 < 9700 then
            f.n97 = f.n97 + 1
            if a < f.lo97 then f.lo97 = a end
        end
        if not f.down and a < 0.999 then f.down = t; f.aDown = a end
        if not f.t6 and a < 0.6 then f.t6 = t; f.a6 = a end
        if not f.zero and a <= 0.0001 then f.zero = t end
        if not f.half and a < 0.5 then f.half = t; if not S.halfShot then S.halfShot = true; shot("half_way") end end
        local c = H.consumes(H.belt())
        if c == false and f.letGoA == nil then f.letGoA, f.letGoPrev = a, f.prevA end
        f.prevA = a
    end
end
-- the fade's whole length in ms from its slope (nil when the frames do not give two points)
function H.fadeLen(f)
    if not (f and f.down and f.t6 and f.aDown and f.a6) or f.t6 <= f.down then return nil end
    local slope = (f.aDown - f.a6) / (f.t6 - f.down)
    if slope <= 0 then return nil end
    return 1 / slope
end

-- ---- the timed action that keeps the action bar up (no animation, no end of its own: cleared before the car)
local QAWait = nil
pcall(function()
    QAWait = ISBaseTimedAction:derive("ZedQAFadeWait")
    function QAWait:isValid() return true end
    function QAWait:waitToStart() return false end
    function QAWait:update() end
    function QAWait:start() end
    function QAWait:stop() ISBaseTimedAction.stop(self) end
    function QAWait:perform() ISBaseTimedAction.perform(self) end
    function QAWait:new(chr, t)
        local o = ISBaseTimedAction.new(self, chr)
        o.maxTime = t
        o.stopOnWalk = false
        o.stopOnRun = false
        o.stopOnAim = false
        return o
    end
end)

-- ---- the options window (the pause menu's)
function H.optsUp() local w = MM and MM.pauseOpts; return w ~= nil and w:isVisible() and MM.pauseView == "options" end
function H.fadeRow(w)
    for _, pg in ipairs(w:pages()) do
        if pg.setup then
            for _, r in ipairs(w:rowsFor(pg) or {}) do
                local n = r.opt and r.opt.name and tostring(r.opt.name) or ""
                if n == "ZeD_UI.hudFade" or r.labelKey == "UI_ZeD_Settings_HudFade" then return r, pg end
            end
        end
    end
    return nil, nil
end
function H.spec(w, id)
    for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end
    return nil
end
-- open the pause menu, then Options on ZeD setup (steps); S.ow is the window
local function openOptions(label)
    after(300, function()
        S.ow = nil
        H.closeMenus()
        if not H.pauseUp() then H.escape() end
    end)
    after(0, waitFor(function() return H.pauseUp() and MM ~= nil and MM.pauseOpts ~= nil end, 4000, "pauseMenu"))
    after(100, function()
        if not S.pauseMenu then check(false, "7. " .. label .. ": the pause menu opens"); return end
        pcall(MM.openOptions)
    end)
    after(0, waitFor(function() return H.optsUp() end, 4000, "optsOpen"))
    after(200, function()
        if not check(S.optsOpen == true, "7. " .. label .. ": Options opens from the pause menu") then return end
        local w = MM.pauseOpts
        for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
        w.scroll = 0
        w.focusId = nil
        S.ow = w
    end)
end
-- pick item i on the row as a click on it does, Apply, and leave Options and the pause menu (steps)
local function pickApply(label, i, secs)
    after(100, function()
        local w = S.ow
        if not w then return end
        local r = H.fadeRow(w)
        if not check(r ~= nil and r.control ~= nil, "7. " .. label .. ": ZeD setup has the Fade when left alone row") then S.ow = nil; return end
        S.storedWas = H.stored()
        local c = r.control
        c.selected = i
        if c.onChange then pcall(c.onChange, c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
        S.preview = H.seconds()
        S.storedBefore = H.stored()
        pcall(function() w.find:setText(ZeD.tr("UI_ZeD_Settings_HudFade")) end)
    end)
    after(400, function()
        if not S.ow then return end
        shot("options_" .. label:gsub("[^%w]+", "_"))
        note("7. " .. label .. ": picked, before Apply the setting reads " .. tostring(S.preview) .. " s (the row's pick shows at once) and the stored item is still " .. tostring(S.storedBefore))
        local s = H.spec(S.ow, "apply")
        if not check(s ~= nil and s.fn ~= nil and not s.disabled, "7. " .. label .. ": Apply is there and on") then return end
        local ok, e = pcall(s.fn)
        if not ok then check(false, "7. " .. label .. ": Apply ran", e) end
    end)
    after(600, function()
        local w = S.ow
        if not w then return end
        if w.confirm then
            note("7. " .. label .. ": after Apply the window asks: " .. tostring(w.confirm))
            if w.confirm == "monitor" then pcall(function() w:answerMonitor(true) end) else pcall(function() w:setConfirm(false) end) end
        end
        check(H.stored() == i and H.seconds() == secs, "7. " .. label .. ": after Apply the setting is stored and reads " .. tostring(secs) .. " s",
            "stored item " .. tostring(H.stored()) .. " (was " .. tostring(S.storedWas) .. "), reads " .. tostring(H.seconds()) .. " s")
        pcall(function() w.find:setText("") end)
        pcall(function() w:back() end)
    end)
    after(300, function()
        if H.optsUp() then pcall(function() S.ow:back() end) end
    end)
    after(300, function()
        if H.optsUp() then note("7. " .. label .. ": Options still up after Back: " .. tostring(S.ow and S.ow.confirm)); pcall(function() S.ow:discard() end) end
        if H.pauseUp() then H.escape() end
    end)
    after(0, waitFor(function() return not H.pauseUp() and not H.optsUp() end, 4000, "optsShut"))
    after(100, function()
        check(S.optsShut == true, "7. " .. label .. ": Options and the pause menu close, the game goes on", "paused " .. tostring(H.paused()))
        S.ow = nil
    end)
end

-- ============================================================================
-- 0. the scene
-- ============================================================================
after(500, function()
    if not (p and HF and type(HF.alpha) == "function" and type(HF.debugIdle) == "function") then
        S.ok = false
        check(false, "0. ZeD's HUD fade is loaded (ZeD.HudFade with its QA hooks)", "HF " .. tostring(HF))
        return
    end
    S.err0 = H.errTotal()
    H.closeMenus()
    if H.pauseUp() then H.escape() end
    pcall(function() local w = H.charWin(); if H.up(w) then ZeD_CharacterWindow.toggle(0) end end)
    pcall(function() local w = H.worldWin(); if H.up(w) then ZeD_WorldWindow.toggle(0) end end)
    H.speed(1)
    -- (Dec 4 2026: rt_kit.lua holds the HUD up for the release test's scripts; this test lets that hold go for its run
    -- and puts it back at the end)
    S.kitHold = HF._holds and HF._holds["qa_rt"] == true
    pcall(HF.hold, "qa_rt", false)
    -- (the wakes and the faded draws, heard through the module's own table)
    S.realWake, S.realRun = HF.wake, HF.run
    HF.wake = function(q, w)
        S.wakes[#S.wakes + 1] = { t = now(), why = tostring(w), pn = q }
        return S.realWake(q, w)
    end
    HF.run = function(el, q, fn, ...)
        if S.collect and type(el) == "table" then
            local a = 1
            pcall(function() a = HF.alpha(q) end)
            if a < 0.999 then
                local ty = "?"
                pcall(function() ty = tostring(el.Type) end)
                S.runTypes[ty] = true
            end
        end
        return S.realRun(el, q, fn, ...)
    end
    S.onFill = function() S.worldMenuAt = now() end
    Events.OnFillWorldObjectContextMenu.Add(S.onFill)
    Events.OnPreUIDraw.Add(onPre)
    local wraps = {}
    for _, k in ipairs({ "ZeD_BeltHUD.prerender", "ZeD_Watch.prerender", "ZeD_Dashboard.prerender", "ZeD_MoodleLayer.prerender", "ZeD_HintStripHUD.prerender" }) do
        if HF._wrapped and HF._wrapped[k] ~= nil then wraps[#wraps + 1] = k end
    end
    check(H.seconds() == 10 and H.stored() == 2, "0. the setting is at its default, 10 seconds", "reads " .. tostring(H.seconds()) .. ", item " .. tostring(H.stored()))
    check(#wraps == 5, "0. the belt, watch, dash, moodles and hints draw through the fade", table.concat(wraps, " "))
    local b = H.belt()
    note("0. the scene: belt shown " .. tostring(H.vis(b)) .. " drawn " .. tostring(b and (rawget(b, "_drawn") or rawget(b, "_keysDrawn"))) .. "; watch shown " .. tostring(H.vis(ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()))
        .. "; moodles layer " .. tostring(ZeD.Moodles and ZeD.Moodles._layers and ZeD.Moodles._layers[0] ~= nil) .. "; hint strip " .. tostring(ZeD.HintStrip ~= nil)
        .. "; slot at " .. tostring(H.slotXY()) .. "; screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight())
    -- the action bar: a long wait of the test's own (no animation), so the bar shows over the head
    if QAWait then
        pcall(function() ISTimedActionQueue.clear(p) end)
        pcall(function() ISTimedActionQueue.add(QAWait:new(p, 100000)) end)
    else
        note("0. no timed action could be made: the action bar is not shown")
    end
end)
-- the pointer out of the way first (a pointer resting on the belt would wake it)
cursor(200, function() local x, y = H.neutral(); return "move " .. x .. " " .. y end)

-- ============================================================================
-- 1. hands off for 10 s
-- ============================================================================
after(1500, function()
    if not S.ok then return end
    S.collect = true
    S.halfShot = false
    H.wake("qa start")
    S.t1 = now()
    H.watchFadeOut()
end)
after(5000, function() if S.ok then shot("shown") end end)
-- (the checks read the frames the watcher saw, so the pictures' pauses do not move them)
after(0, function()
    if not S.ok then return end
    if now() - S.t1 < 12500 then return "wait" end
end)
after(0, function()
    if not S.ok then return end
    local f = S.fo
    S.samp = nil
    check(f.n97 > 0 and f.lo97 >= 0.999, "1. hands off, the HUD stays up until 9.7 s", "lowest alpha " .. H.f2(f.lo97) .. " over " .. tostring(f.n97) .. " frames")
    local startIn = f.down and (f.down - S.t1) or nil
    local over = H.fadeLen(f)
    check(startIn ~= nil and startIn >= 9800 and startIn <= 10500, "1. it starts to fade 10 s after the last use", "after " .. H.ms(startIn) .. "; wakes since: " .. H.wokeList(S.t1 + 1))
    check(over ~= nil and over >= 800 and over <= 1300, "1. it fades out over about a second", "from its slope: " .. H.ms(over) .. " (alpha " .. H.f2(f.aDown) .. " then " .. H.f2(f.a6)
        .. " " .. H.ms(f.t6 and f.down and (f.t6 - f.down)) .. " later); first frame under 1 to the first at 0: " .. H.ms(f.zero and f.down and (f.zero - f.down)) .. ", the half-way picture's pause inside")
    check(H.a() <= 0.0001 and H.live() == false, "1. 12 s hands off: gone, and it takes no clicks", "alpha " .. H.f2(H.a()) .. ", live " .. tostring(H.live()))
    local b = H.belt()
    check(H.consumes(b) == false and rawget(b, "_hfPass") == false, "6. faded, the belt lets the pointer through (the game's flag off)", "consumes " .. tostring(H.consumes(b)))
    check(f.letGoA ~= nil and f.letGoA < 0.5 and (f.letGoPrev == nil or f.letGoPrev >= 0.5), "6. on the way out it lets go at half",
        "let go at alpha " .. H.f2(f.letGoA) .. ", the frame before " .. H.f2(f.letGoPrev))
    local seen = {}
    for k in pairs(S.runTypes) do seen[#seen + 1] = k end
    table.sort(seen)
    local has = function(k) return S.runTypes[k] == true end
    check(has("ZeD_BeltHUD") and has("ZeD_MoodleLayer"), "1. the belt and the moodles were drawn faded", table.concat(seen, " "))
    if ZeD.Watch and ZeD.Watch.getInstance and H.vis(ZeD.Watch.getInstance()) then
        check(has("ZeD_Watch"), "1. the watch was drawn faded", table.concat(seen, " "))
    else
        skip("1. the watch drawn faded", "no watch shows on this character")
    end
    if has("ZeD_HintStripHUD") then check(true, "1. the hint strip was drawn faded") else note("1. the hint strip drew nothing faded (none showing): " .. table.concat(seen, " ")) end
    shot("faded")
end)

-- ============================================================================
-- 5. a new message while faded
-- ============================================================================
after(500, function()
    if not S.ok then return end
    H.idle(12000)
    S.t5 = now()
    local M = ZeD.Messages
    S.n5 = #(M and M.toasts or {})
    local ok, it, t = pcall(M.notice, "ZeD QA", "The HUD fade's check: a new note while the HUD is faded", { force = true, ms = 8000 })
    S.toast5 = ok and t or nil
    if not ok then note("5. the note threw: " .. tostring(it)) end
    H.watchMinMax()
end)
after(700, function()
    if not S.ok then return end
    shot("message_balloon")
end)
after(1800, function()
    if not S.ok then return end
    local M = ZeD.Messages
    local n = #(M and M.toasts or {})
    check(S.toast5 ~= nil and n > S.n5, "5. a new message while faded: its balloon shows", tostring(S.n5) .. " -> " .. n .. " balloons")
    check(S.mm.hi <= 0.0001 and H.woke(S.t5) == nil, "5. the rest stays faded and nothing wakes", "highest alpha " .. H.f2(S.mm.hi) .. ", wakes " .. H.wokeList(S.t5))
    S.samp = nil
    pcall(function() if S.toast5 then M.dropToast(S.toast5) end end)
    pcall(function() M.clear("ZeD QA") end)
end)

-- ============================================================================
-- 6. faded, a real right-click where the belt sits; shown, the belt takes it; the half-way flip
-- ============================================================================
after(300, function() if S.ok then H.idle(12000); S.worldMenuAt = nil; S.t6 = now() end end)
cursor(100, function() local x, y = H.slotXY(); if not x then return nil end; return "right " .. x .. " " .. y end)
after(0, waitFor(function() return MOUSE == false or (S.worldMenuAt ~= nil and S.worldMenuAt >= S.t6 and H.woke(S.t6, "menu") ~= nil) end, 2500, "menu6"))
after(300, function()
    if not S.ok then return end
    if not MOUSE then skip("6. faded, a right-click where the belt sits reaches the world", "no real pointer"); return end
    check(S.worldMenuAt ~= nil and S.worldMenuAt >= S.t6, "6. faded, a real right-click where the belt sits reaches the world: the world's menu opens", "menu up " .. tostring(H.menuUp()))
    check(H.woke(S.t6, "menu") ~= nil, "2. a right-click menu (the mouse) brings the HUD back", "wakes " .. H.wokeList(S.t6))
    shot("rightclick_world_menu")
end)
after(400, function() H.closeMenus() end)
after(1500, function()
    if not S.ok then return end
    -- shown again: the belt takes a right-click (no world menu)
    check(H.a() >= 0.999 and H.consumes(H.belt()) == true, "6. back up, the belt takes the pointer again", "alpha " .. H.f2(H.a()) .. ", consumes " .. tostring(H.consumes(H.belt())))
    H.wake("qa")
    S.worldMenuAt = nil
    S.t6b = now()
end)
cursor(0, function() local x, y = H.slotXY(); if not x then return nil end; return "right " .. x .. " " .. y end)
after(1200, function()
    if not S.ok then return end
    if MOUSE then
        check(S.worldMenuAt == nil, "6. shown, the belt takes a right-click on its slot: no world menu", "world menu at " .. tostring(S.worldMenuAt and (S.worldMenuAt - S.t6b)))
    end
    H.closeMenus()
end)
cursor(200, function() local x, y = H.neutral(); return "move " .. x .. " " .. y end)
-- the half-way flip on the way back
after(300, function() if S.ok then H.idle(12000) end end)
after(200, function()
    if not S.ok then return end
    S.flip = { pre = nil, a = nil, t = nil }
    S.tw = now()
    H.wake("qa half")
    S.samp = function(t)
        local f = S.flip
        if f.a then return end
        local a = H.a()
        if H.consumes(H.belt()) == true then f.a, f.t = a, t - S.tw else f.pre = a end
    end
end)
after(1500, function()
    if not S.ok then return end
    local f = S.flip
    S.samp = nil
    check(f.a ~= nil and f.a >= 0.5 and f.a < 0.62 and (f.pre == nil or f.pre < 0.5), "6. on the way back the belt takes clicks from about half",
        "took them at alpha " .. H.f2(f.a) .. " after " .. H.ms(f.t) .. ", the frame before " .. H.f2(f.pre))
end)

-- ============================================================================
-- 2. the pointer: a sweep across the belt does not wake it, a rest on it does
-- ============================================================================
after(300, function() if S.ok then H.idle(12000); S.t2 = now() end end)
cursor(0, function() local x1, x2, y = H.beltRow(); if not x1 then return nil end; return "sweep " .. math.max(2, x1 - 80) .. " " .. y .. " " .. (x2 + 80) .. " " .. y .. " 1500" end)
after(1200, function()
    if not (S.ok and MOUSE) then return end
    check(H.woke(S.t2, "rest") == nil and H.a() <= 0.0001, "2. the pointer swept across the belt (1.5 s) does not wake it", "wakes " .. H.wokeList(S.t2) .. ", alpha " .. H.f2(H.a()))
    S.t2b = now()
end)
cursor(0, function() local x1, x2, y = H.beltRow(); if not x1 then return nil end; return "sweep " .. (x2 + 80) .. " " .. y .. " " .. math.max(2, x1 - 80) .. " " .. y .. " 6000" end, 15000)
after(1200, function()
    if not (S.ok and MOUSE) then return end
    check(H.woke(S.t2b, "rest") == nil and H.a() <= 0.0001, "2. swept back slowly (6 s, a few pixels a frame), still no wake", "wakes " .. H.wokeList(S.t2b) .. ", alpha " .. H.f2(H.a()))
    S.t2c = now()
end)
cursor(0, function() local x, y = H.slotXY(); if not x then return nil end; return "move " .. x .. " " .. y end)
after(0, waitFor(function() return not MOUSE or H.woke(S.t2c, "rest") ~= nil end, 2500, "rest2"))
after(200, function()
    if not (S.ok and MOUSE) then
        if not MOUSE then skip("2. the pointer resting where the belt sits", "no real pointer") end
        return
    end
    local w = H.woke(S.t2c, "rest")
    check(w ~= nil, "2. the pointer resting where the belt sits brings the HUD back", w and ("after " .. H.ms(w.t - (S.mDone or S.t2c)) .. " from the helper's done (it rests ~250 ms before)") or ("wakes " .. H.wokeList(S.t2c)))
end)
after(900, function() if S.ok and MOUSE then shot("rest_wakes") end end)
cursor(100, function() local x, y = H.neutral(); return "move " .. x .. " " .. y end)

-- ============================================================================
-- 2. the pad: its menu, its belt, the D-pad wheels
-- ============================================================================
after(1700, function()
    if not S.ok then return end
    local D = ZeD.Input and ZeD.Input.Detector
    if not (D and D.setLockedMode) then skip("2. the pad's menu", "no input lock to set"); return end
    D.setLockedMode("gamepad")
    S.locked = true
    H.idle(12000)
    S.t2p = now()
    local sq = p:getCurrentSquare()
    local objs = {}
    pcall(function() local fl = sq:getFloor(); if fl then objs[1] = fl end end)
    local x, y = H.neutral()
    local ok, e = pcall(ISWorldObjectContextMenu.createMenu, 0, objs, x, y, false)
    if not ok then note("2. the world menu builder threw: " .. tostring(e)) end
end)
after(0, waitFor(function() return H.woke(S.t2p, "menu") ~= nil end, 2000, "padMenu"))
after(300, function()
    if not S.ok then return end
    local D = ZeD.Input.Detector
    check(S.padMenu == true, "2. a menu opened on the pad (the input on the pad) brings the HUD back", "mode " .. tostring(D.getMode(0)) .. ", ms since a click " .. tostring(D.msSinceMouseClick and D.msSinceMouseClick()) .. ", wakes " .. H.wokeList(S.t2p))
    H.closeMenus()
    D.setLockedMode(nil)
    S.locked = false
end)
-- the pad's belt
after(400, function()
    if not S.ok then return end
    H.idle(12000)
    S.t2q = now()
    local ok, e = pcall(ZeD.Belt.focus, 0)
    S.beltPad = ok and e
    if not ok then note("2. B.focus threw: " .. tostring(e)) end
    H.watchMinMax()
end)
after(1500, function()
    if not S.ok then return end
    local b = H.belt()
    check(rawget(b, "_gp") ~= nil and H.a() >= 0.999 and H.why() == "belt", "2. the pad on the belt brings the HUD back and holds it", "pad on it " .. tostring(rawget(b, "_gp") ~= nil) .. ", alpha " .. H.f2(H.a()) .. ", why " .. tostring(H.why()))
end)
after(2500, function()
    if not S.ok then return end
    local b = H.belt()
    check(S.mm.lo >= 0.0 and H.a() >= 0.999 and H.why() == "belt", "2. still held while the pad stays on the belt", "alpha " .. H.f2(H.a()))
    shot("pad_belt_holds")
    pcall(function() b:_leavePad() end)
    if rawget(b, "_gp") ~= nil then b._gp = nil end
    pcall(function() setJoypadFocus(0, nil) end)
    S.samp = nil
    S.t2r = now()
end)
after(1200, function()
    if not S.ok then return end
    local st = H.st()
    check(st ~= nil and now() - st.last >= 1000, "2. the pad off the belt, the count starts", "last use " .. H.ms(st and (now() - st.last)) .. " ago")
end)
-- the D-pad wheels
after(300, function()
    if not S.ok then return end
    H.idle(12000)
    local DW = ZeD.DpadWheels
    local ok, e = pcall(DW.open, "up", { player = 0, id = -1 }, nil, false)
    if not ok then note("2. the wheel threw: " .. tostring(e)) end
    S.wheelOn = DW.state and DW.state[0] ~= nil
end)
after(1500, function()
    if not S.ok then return end
    check(S.wheelOn == true and H.a() >= 0.999 and H.why() == "wheel", "2. a D-pad wheel open brings the HUD back and holds it", "wheel " .. tostring(S.wheelOn) .. ", alpha " .. H.f2(H.a()) .. ", why " .. tostring(H.why()))
    shot("pad_wheel_holds")
    pcall(ZeD.DpadWheels.close, 0)
    pcall(function() local rm = getPlayerRadialMenu(0); if rm and rm:isReallyVisible() then rm:undisplay() end end)
end)
after(300, function()
    if not S.ok then return end
    local DW = ZeD.DpadWheels
    check(DW.state[0] == nil, "2. the wheel closes again", "state " .. tostring(DW.state[0]))
end)

-- ============================================================================
-- 3. the windows hold it up
-- ============================================================================
after(500, function()
    if not S.ok then return end
    H.wake("qa")
    pcall(ZeD_CharacterWindow.toggle, 0)
    S.t3 = now()
end)
after(500, function()
    if not S.ok then return end
    check(H.up(H.charWin()), "3. the Character window (the inventory) opens")
    H.watchMinMax()
end)
after(10500, function() if S.ok then shot("character_window_holds") end end)
after(2000, function()
    if not S.ok then return end
    check(S.mm.lo >= 0.999 and H.why() == "inventory", "3. the Character window open 13 s holds the HUD up", "lowest alpha " .. H.f2(S.mm.lo) .. ", why " .. H.whys(S.mm))
    pcall(ZeD_CharacterWindow.toggle, 0)
    S.t3c = now()
    H.watchFadeOut()
end)
after(9000, function()
    if not S.ok then return end
    check(not H.up(H.charWin()) and H.a() >= 0.999, "3. closed, the HUD stays its full time first", "9 s after the close, alpha " .. H.f2(H.a()))
end)
after(2500, function()
    if not S.ok then return end
    local f = S.fo
    S.samp = nil
    local d = f.down and (f.down - S.t3c) or nil
    check(d ~= nil and d >= 9800 and d <= 10500 and H.a() <= 0.0001, "3. the count starts when it closes: the fade 10 s after", "after " .. H.ms(d))
    -- the World window, from faded
    pcall(ZeD_WorldWindow.toggle, 0)
    S.t3w = now()
end)
after(1400, function()
    if not S.ok then return end
    check(H.up(H.worldWin()) and H.a() >= 0.999 and H.why() == "inventory", "3. the World window open brings the HUD back", "open " .. tostring(H.up(H.worldWin())) .. ", alpha " .. H.f2(H.a()) .. ", why " .. tostring(H.why()))
    H.watchMinMax()
end)
after(4000, function()
    if not S.ok then return end
    local st = H.st()
    check(S.mm.lo >= 0.999 and st and now() - st.last < 200, "3. and holds it while open", "lowest " .. H.f2(S.mm.lo) .. ", last use " .. H.ms(st and (now() - st.last)) .. " ago")
    shot("world_window_holds")
    S.samp = nil
    pcall(ZeD_WorldWindow.toggle, 0)
end)
-- rolled up, a window counts as closed
after(500, function()
    if not S.ok then return end
    pcall(ZeD_CharacterWindow.toggle, 0)
end)
after(600, function()
    if not S.ok then return end
    local w = H.charWin()
    if not (H.up(w) and w.setWindowShaded) then skip("3. a rolled-up window does not hold", "no window or no roll-up"); S.noShade = true; return end
    pcall(function() w:setWindowShaded(true) end)
end)
after(300, function()
    if not S.ok or S.noShade then return end
    H.idle(12000)
    S.t3r = now()
    H.watchMinMax()
end)
after(1500, function()
    if not S.ok or S.noShade then return end
    local w = H.charWin()
    check(w and w.windowShaded == true and S.mm.hi <= 0.0001, "3. a rolled-up window does not hold the HUD", "rolled " .. tostring(w and w.windowShaded) .. ", highest alpha " .. H.f2(S.mm.hi) .. ", why " .. H.whys(S.mm))
    shot("rolled_up_no_hold")
    S.samp = nil
    pcall(function() w:setWindowShaded(false) end)
    pcall(ZeD_CharacterWindow.toggle, 0)
end)

-- ============================================================================
-- 4. pause: the count waits
-- ============================================================================
after(600, function()
    if not S.ok then return end
    if H.up(H.charWin()) then pcall(ZeD_CharacterWindow.toggle, 0) end
    H.wake("qa")
    S.t4 = now()
end)
after(5000, function()
    if not S.ok then return end
    H.speed(0)
    S.t4p = now()
    H.watchMinMax()
end)
after(500, function()
    if not S.ok then return end
    check(H.paused(), "4. speed 0 pauses the game", "isGamePaused " .. tostring(H.paused()))
end)
after(10500, function() if S.ok then shot("paused_speed0_holds") end end)
after(1000, function()
    if not S.ok then return end
    check(S.mm.lo >= 0.999, "4. paused (speed 0) 12 s, 5 s after the last use: it does not fade", "lowest alpha " .. H.f2(S.mm.lo))
    H.speed(1)
    S.t4r = now()
    H.watchFadeOut()
end)
after(4000, function()
    if not S.ok then return end
    check(H.a() >= 0.999, "4. played again, still up 4 s on", "alpha " .. H.f2(H.a()))
end)
after(3000, function()
    if not S.ok then return end
    local f = S.fo
    S.samp = nil
    local d = f.down and (f.down - S.t4r) or nil
    check(d ~= nil and d >= 4400 and d <= 5900, "4. the rest of the time after the pause: it fades about 5 s after playing again", "after " .. H.ms(d))
end)
-- the pause menu
after(300, function()
    if not S.ok then return end
    H.wake("qa")
    S.t4m = now()
end)
after(3000, function()
    if not S.ok then return end
    H.escape()
end)
after(0, waitFor(function() return H.pauseUp() end, 3000, "pause4"))
after(200, function()
    if not S.ok then return end
    check(S.pause4 == true and H.paused(), "4. Escape opens the pause menu and pauses", "menu " .. tostring(H.pauseUp()) .. ", paused " .. tostring(H.paused()))
    H.watchMinMax()
end)
after(10000, function() if S.ok then shot("pause_menu_holds") end end)
after(2000, function()
    if not S.ok then return end
    check(S.mm.lo >= 0.999, "4. the pause menu up 12 s, 3 s after the last use: it does not fade", "lowest alpha " .. H.f2(S.mm.lo))
    H.escape()
end)
after(0, waitFor(function() return not H.pauseUp() end, 3000, "unpause4"))
after(0, function()
    if not S.ok then return end
    S.t4u = now()
    H.watchFadeOut()
end)
after(9000, function()
    if not S.ok then return end
    local f = S.fo
    S.samp = nil
    local d = f.down and (f.down - S.t4u) or nil
    check(d ~= nil and d >= 6300 and d <= 7900, "4. the rest of the time after the pause menu: it fades about 7 s after", "after " .. H.ms(d) .. ", menu shut " .. tostring(S.unpause4))
end)

-- ============================================================================
-- 2. a moodle coming on wakes it; one going away does not
-- ============================================================================
-- (Dec 4 2026: Thirst, not Panic. And God Mode off for these few seconds: the QA character plays in God Mode (the
-- prelude), and the game puts a god's needs back to none on every update (BodyDamage's update), so in both first runs
-- Panic and then Thirst read 0 again at once and no moodle came on. Back on after.)
function H.thirstLevel()
    local v = nil
    pcall(function() v = p:getMoodles():getMoodleLevel(MoodleType.THIRST) end)
    return v
end
function H.god(v)
    if v == nil then local r = nil; pcall(function() r = p:isGodMod() end); return r end
    pcall(function() p:setGodMod(v) end)
end
after(300, function()
    if not S.ok then return end
    S.god0 = H.god()
    S.thirst0 = H.stat(CharacterStat.THIRST)
    S.thirstLv0 = H.thirstLevel()
    H.idle(12000)
    H.god(false)
    S.t2m = now()
    H.stat(CharacterStat.THIRST, 0.3)
end)
after(0, waitFor(function() return H.woke(S.t2m, "moodle") ~= nil end, 6000, "moodle2"))
after(500, function()
    if not S.ok then return end
    check(S.moodle2 == true, "2. a moodle coming on (Thirst) brings the HUD back", "wakes " .. H.wokeList(S.t2m) .. ", thirst " .. H.f2(S.thirst0) .. " -> " .. H.f2(H.stat(CharacterStat.THIRST))
        .. ", its moodle level " .. tostring(S.thirstLv0) .. " -> " .. tostring(H.thirstLevel()) .. ", God Mode " .. tostring(S.god0) .. " -> " .. tostring(H.god()))
    shot("moodle_wakes")
end)
after(1500, function()
    if not S.ok then return end
    H.idle(12000)
    S.t2n = now()
    H.stat(CharacterStat.THIRST, 0)
    if S.god0 ~= nil then H.god(S.god0) end
end)
after(4000, function()
    if not S.ok then return end
    check(H.woke(S.t2n, "moodle") == nil and H.a() <= 0.0001, "2. a moodle going away does not wake it", "wakes " .. H.wokeList(S.t2n) .. ", alpha " .. H.f2(H.a()) .. ", thirst's moodle level " .. tostring(H.thirstLevel()))
end)

-- ============================================================================
-- 7. Off, 30 seconds, 1 minute through ZeD setup and Apply; then 10 seconds again
-- ============================================================================
-- (Dec 4 2026: first, a pick left without Apply: Back, then Discard when asked, and the setting stays as it was)
local function pickDiscard(label, i)
    after(100, function()
        local w = S.ow
        if not w then return end
        local r = H.fadeRow(w)
        if not check(r ~= nil and r.control ~= nil, "7. " .. label .. ": ZeD setup has the Fade when left alone row") then S.ow = nil; return end
        S.storedWas, S.secsWas = H.stored(), H.seconds()
        local c = r.control
        c.selected = i
        if c.onChange then pcall(c.onChange, c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
        S.preview = H.seconds()
    end)
    after(300, function() if S.ow then pcall(function() S.ow:back() end) end end)
    after(300, function()
        if not S.ow then return end
        S.asked = H.optsUp() and tostring(S.ow.confirm) or "nothing (Options shut)"
        if H.optsUp() then pcall(function() S.ow:discard() end) end
    end)
    after(300, function()
        if H.optsUp() then pcall(function() S.ow:back() end) end
        if H.pauseUp() then H.escape() end
    end)
    after(0, waitFor(function() return not H.pauseUp() and not H.optsUp() end, 4000, "optsShut"))
    after(100, function()
        check(S.optsShut == true and H.stored() == S.storedWas and H.seconds() == S.secsWas, "7. " .. label .. ": a pick left without Apply (Back, then Discard) changes nothing",
            "stored item " .. tostring(H.stored()) .. " (was " .. tostring(S.storedWas) .. "), reads " .. tostring(H.seconds()) .. " s (" .. tostring(S.preview)
            .. " s while picked); Back asked: " .. tostring(S.asked))
        S.ow = nil
    end)
end
openOptions("not applied")
pickDiscard("not applied", 1)
openOptions("Off")
after(300, function()
    if not (S.ok and S.ow) then return end
    local r = H.fadeRow(S.ow)
    local c = r and r.control
    local n = 0
    pcall(function() n = #(c.options or {}) end)
    check(r ~= nil and n == 4, "7. the row has its four choices (Off, 10 seconds, 30 seconds, 1 minute)", "items " .. tostring(n) .. ", label " .. tostring(r and r.labelKey))
end)
pickApply("Off", 1, 0)
after(500, function()
    if not S.ok then return end
    H.wake("qa")
    H.watchMinMax()
end)
after(12500, function()
    if not S.ok then return end
    check(S.mm.lo >= 0.999 and H.live() == true and H.consumes(H.belt()) == true, "7. Off: 12.5 s hands off and the HUD stays, taking clicks", "lowest alpha " .. H.f2(S.mm.lo))
    S.samp = nil
    shot("off_stays")
end)
openOptions("30 seconds")
pickApply("30 seconds", 3, 30)
after(500, function()
    if not S.ok then return end
    H.wake("qa")
    H.watchMinMax()
end)
after(12500, function()
    if not S.ok then return end
    check(S.mm.lo >= 0.999, "7. 30 seconds: still up after 12.5 s hands off", "lowest alpha " .. H.f2(S.mm.lo))
    S.samp = nil
    H.idle(29500)
end)
after(100, function()
    if not S.ok then return end
    S.a29 = H.a()
    H.idle(31500)
end)
after(100, function()
    if not S.ok then return end
    check(S.a29 >= 0.999 and H.a() <= 0.0001, "7. 30 seconds: up at 29.5 s left alone, gone at 31.5 s", "alpha " .. H.f2(S.a29) .. " then " .. H.f2(H.a()))
end)
openOptions("1 minute")
pickApply("1 minute", 4, 60)
after(500, function()
    if not S.ok then return end
    H.idle(59500)
end)
after(100, function()
    if not S.ok then return end
    S.a59 = H.a()
    H.idle(61500)
end)
after(100, function()
    if not S.ok then return end
    check(S.a59 >= 0.999 and H.a() <= 0.0001, "7. 1 minute: up at 59.5 s left alone, gone at 61.5 s", "alpha " .. H.f2(S.a59) .. " then " .. H.f2(H.a()))
    H.wake("qa")
end)
openOptions("10 seconds")
pickApply("10 seconds", 2, 10)

-- ============================================================================
-- 9. the car: the dash fades with the rest; the radio knob
-- ============================================================================
after(500, function()
    if not S.ok then return end
    pcall(function() ISTimedActionQueue.clear(p) end)
    if not (ZEDQA_CAR_WAIT and ZEDQA_CAR_PREP and ZEDQA_CAR_ENTER) then S.carFail = "no car helpers (the prelude)"; return end
    ZEDQA_CAR_WAIT("Base.CarNormal", "hf", function(v)
        S.v = v
        S.key = ZEDQA_CAR_PREP(v)
        local ok, why = ZEDQA_CAR_ENTER(v, 0)
        S.inCar = ok and true or false
        if not ok then S.carFail = why end
    end, function(why) S.carFail = why or "no car" end, 6000)
end)
after(0, waitFor(function() return S.carFail ~= nil or S.inCar ~= nil end, 30000, "car9"))
after(0, waitFor(function() local d = H.dash(); return S.carFail ~= nil or (H.vis(d) and d._driver == true) end, 6000, "dash9"))
after(500, function()
    if not S.ok then return end
    if S.carFail or not S.inCar then skip("9. the car", tostring(S.carFail)); S.noCar = true; return end
    local d = H.dash()
    check(H.vis(d) and d._driver == true, "9. in the driver's seat, ZeD's dash shows")
    -- the radio on
    S.radio = nil
    pcall(function() S.radio = S.v:getPartById("Radio") end)
    local on = false
    pcall(function() on = S.radio:getDeviceData():getIsTurnedOn() end)
    if S.radio and not on then pcall(ZeD.RadioOps.power, p, S.radio) end
end)
after(1200, function()
    if not S.ok or S.noCar then return end
    local d = H.dash()
    S.vol = nil
    local ids = {}
    for _, hr in ipairs(d._hit or {}) do
        ids[#ids + 1] = tostring(hr.id) .. (hr.enabled and "" or "(off)")
        if hr.id == "vol" and hr.enabled and not S.vol then S.vol = hr end
    end
    note("9. the dash's controls: " .. table.concat(ids, " "))
    H.wake("qa")
    S.t9 = now()
end)
cursor(100, function() local x, y = H.neutral(); return "move " .. x .. " " .. y end)
after(500, function() if S.ok and not S.noCar then shot("dash_shown"); S.collect = true; S.runTypes = {}; H.watchFadeOut() end end)
after(11500, function()
    if not S.ok or S.noCar then return end
    S.samp = nil
    check(H.a() <= 0.0001 and S.runTypes["ZeD_Dashboard"] == true, "9. hands off, the driver's dash fades with the rest", "alpha " .. H.f2(H.a()) .. ", drawn faded: dash " .. tostring(S.runTypes["ZeD_Dashboard"]))
    shot("dash_faded")
end)
-- faded: a wheel turn on the volume knob is the world's
function H.knobXY()
    local d, hr = H.dash(), S.vol
    if not (d and hr) then return nil end
    return math.floor(d:getAbsoluteX() + hr.x + hr.w / 2), math.floor(d:getAbsoluteY() + hr.y + hr.h / 2)
end
function H.volume()
    local v = nil
    pcall(function() v = S.radio:getDeviceData():getDeviceVolume() end)
    return v
end
after(300, function()
    if not S.ok or S.noCar then return end
    if not S.vol then skip("9. the radio knob", "no volume knob on this dash"); S.noKnob = true; return end
    S.vol0 = H.volume()
    S.t9k = now()
end)
cursor(0, function() if S.noCar or S.noKnob then return nil end; local x, y = H.knobXY(); return "wheel " .. x .. " " .. y .. " 1" end)
after(100, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE then return end
    check(H.woke(S.t9k, "knob") == nil and H.volume() == S.vol0, "9. faded, a wheel turn on the radio knob does nothing to it", "wakes " .. H.wokeList(S.t9k) .. ", volume " .. tostring(S.vol0) .. " -> " .. tostring(H.volume()))
end)
after(0, waitFor(function() return S.noCar or S.noKnob or not MOUSE or H.woke(S.t9k, "rest") ~= nil end, 2500, "dashRest"))
after(100, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE then return end
    local w = H.woke(S.t9k, "rest")
    check(w ~= nil, "2. the pointer resting on the driver's dash brings the HUD back", "wakes " .. H.wokeList(S.t9k))
    S.t9w = w and w.t or now()
end)
-- shown: a turn of the knob about 6 s after the rest's wake starts the count over (the pointer stays where it is, so
-- it is no new rest). (Dec 4 2026: the first 4K run's turn, asked for at 8.5 s, came after the 10 s mark: the helper
-- brings the game forward and waits before it turns. 6 s leaves room; the turn's time is said.)
after(5500, function() if S.ok and not S.noCar and not S.noKnob and MOUSE then S.vol1 = H.volume(); S.t9t = now() end end)
cursor(0, function() if S.noCar or S.noKnob then return nil end; local x, y = H.knobXY(); return "wheel " .. x .. " " .. y .. " 1" end)
after(100, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE then return end
    local w = H.woke(S.t9t, "knob")
    S.t9kw = w and w.t or nil
    local at = S.t9kw and (S.t9kw - S.t9w) or nil
    check(w ~= nil, "2. turning the dash's radio knob while driving is a use: the count starts over", "wakes " .. H.wokeList(S.t9t) .. ", turned " .. H.ms(at)
        .. " after the rest's wake, volume " .. tostring(S.vol1) .. " -> " .. tostring(H.volume()))
    if at and at >= 9500 then note("9. the turn came " .. H.ms(at) .. " after the rest's wake: too near the 10 s mark to tell what follows") end
    H.watchMinMax()
end)
after(0, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE then return "" end
    if now() - S.t9w < 11500 then return "wait" end
end)
after(0, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE then return end
    check(S.mm.lo >= 0.999, "9. so the dash does not fade at the 10 s mark", "lowest alpha " .. H.f2(S.mm.lo) .. " from the turn to " .. H.ms(now() - S.t9w) .. " after the rest's wake")
    S.samp = nil
    shot("knob_keeps_it_up")
    if S.t9kw then H.watchFadeOut() end
end)
-- and it fades 10 s after the turn
after(0, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE or not S.t9kw then return end
    if now() - S.t9kw < 11500 then return "wait" end
end)
after(0, function()
    if not S.ok or S.noCar or S.noKnob or not MOUSE or not S.t9kw then return end
    local f = S.fo
    S.samp = nil
    local d = f and f.down and (f.down - S.t9kw) or nil
    check(d ~= nil and d >= 9800 and d <= 10500, "9. then it fades 10 s after the turn", "after " .. H.ms(d))
end)
cursor(100, function() local x, y = H.neutral(); return "move " .. x .. " " .. y end)
after(300, function()
    if S.v then pcall(ZEDQA_CAR_AWAY, S.v, S.key) end
end)

-- ============================================================================
-- the end: everything back
-- ============================================================================
after(1500, function()
    S.samp = nil
    S.collect = false
    pcall(function() Events.OnPreUIDraw.Remove(onPre) end)
    pcall(function() if S.onFill then Events.OnFillWorldObjectContextMenu.Remove(S.onFill) end end)
    if HF and S.realWake then HF.wake = S.realWake end
    if HF and S.realRun then HF.run = S.realRun end
    if HF and S.kitHold then pcall(HF.hold, "qa_rt", true) end
    pcall(function() if S.locked then ZeD.Input.Detector.setLockedMode(nil) end end)
    if S.thirst0 then H.stat(CharacterStat.THIRST, S.thirst0) end
    if S.god0 ~= nil then H.god(S.god0) end
    pcall(function() ISTimedActionQueue.clear(p) end)
    H.closeMenus()
    if H.up(H.charWin()) then pcall(ZeD_CharacterWindow.toggle, 0) end
    if H.up(H.worldWin()) then pcall(ZeD_WorldWindow.toggle, 0) end
    if H.pauseUp() then H.escape() end
    H.speed(1)
    pcall(function() ZeD.Messages.clear("ZeD QA") end)
    if HF then H.wake("qa end") end
    if HF then check(H.stored() == 2 and H.seconds() == 10, "7. the setting is back at 10 seconds", "item " .. tostring(H.stored())) end
    if not S.err0 then return end
    local e = H.errTotal()
    check(e == S.err0, "no new errors", tostring(S.err0) .. " -> " .. e)
end)

local fin = 0
local tStep = nil
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st0 = S.steps[S.i]
    if not st0 then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    local t = now()
    if tStep == nil then tStep = t end
    if t - tStep >= st0.ms then
        local ok, r = pcall(st0.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        tStep = now()
        S.i = S.i + 1
    end
end
say("start: the HUD fade (punch 285), Build's checks 1 to 7 and 9; the real pointer through release_check_mouse.ps1")
Events.OnRenderTick.Add(tick)
