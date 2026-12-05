-- ZeDUI/tools/qa/desk_stripes_286.lua  (Dec 4 2026, QA; tag d286): MAIN MENU ONLY, pushed through the QA bridge.
-- Punch 286 (Build 9af3b79c8). The director: "remove the stripes behind the window on the desktop screens. It should
-- only be in the toolbar." The stripes were the monitor glass's scanlines: MM.drawGlass drew a dark line (alpha 0.11,
-- black, the tube's width) every 3 units over the whole tube, so over the desktop and every window; the kicked or
-- disconnected desk (ZeD_LeftScreen.lua) drew the same lines behind its window. Both are gone; the tube's dark edges
-- stay (the glass's 32 soft bands a frame, alpha 0.025) and the only stripes left are the window title bars' own.
-- Build's checks, on the main menu desk:
--   1  a window open (the main window, and Options): no lines across the window body or the desktop around it; the
--      title bar keeps its stripes; Dark, Light and High contrast (on the painting)
--   2  the painting desktop and one pattern desktop (Classic); Pinstripe, the player's own striped pick, as always
--   3  the switch-on and the power-off still play
--   4  the kicked screen (ZeD.LeftScreen.show at the main menu: no engine line in its dark slot there, the engine
--      draws the reason only in its own disconnect state), one picture
-- How it reads the scanlines: the glass's drawRect (and the kicked desk's) is wrapped for the run and every rect is
-- counted: scanlines (alpha 0.11, black), the tube's edge bands (alpha 0.025) and the power glow (0.86, 0.94, 1.0).
-- The pictures (Zomboid/Screenshots/d286_<screen width>_NN_<name>.png) say what they show and where the tube, the
-- window and its title bar sit, for QA's measure of lines in the picture itself (ZeDUI/tools/qa/stripes_measure.py).
-- NEVER pressed or called: Continue, Load, New game, Join, Host, Quit / Exit, the kicked screen's Quit and Exit, any
-- Apply. Only the base theme (in memory, never saved) and the desktop pick change, and both are put back.
-- What it puts back: every ZeD option as found (the theme applied again), the desktop as found (its file: the runner
-- puts mod_storage\zed_ui back as found), the stand-ins (the glass's drawRect, the pointer), the console, the
-- lightning, the pad's focus after the kicked screen, the main window up.
--
-- Run (never while the game runs; the runner checks Lua/zedqa.lock itself), with $env:ZEDQA_NOSTEAM = "1" first:
--   pwsh ZeDUI/tools/qa/zedqa_menu_mods_run.ps1 -ModList ZeDUI/tools/qa/zed_only_mods.txt `
--        -Script ZeDUI/tools/qa/desk_stripes_286.lua -Tag d286 -TimeoutSec 400 [-Width 1280 -Height 800]
-- Lines: "ZEDQA d286 PASS ..." / "FAIL ..." / "SKIP ..." / "NOTE ..." / "PICTURE ..." / "ERR ...", then "end: ...",
-- "VERDICT PASS n" or "VERDICT FAIL n", then DONE from a later frame.
local TAG = "d286"
local MM = ZeD and ZeD.MainMenu
local St = ZeD and ZeD.Settings
local LS = ZeD and ZeD.LeftScreen
local S = { pass = 0, fail = 0, skips = 0, stages = {}, si = 1, maxMs = 300000, start = getTimestampMs() }
local keep = { stubs = {}, shots = {}, cons = {}, frames = 0, still = 0, n = 0 }
local K = {}
local X = {}
local LABEL = { dark = "Dark", light = "Light", hicon = "High contrast" }

local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function skip(what, why) S.skips = S.skips + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
local function note(s) say("NOTE " .. tostring(s)) end

-- ---- the stages, on the clock (as the mu_ scripts): after(ms, fn) runs fn ms after the stage before it (three frames
-- at least); waitFor(cond, maxMs, fn) runs fn(true) as soon as cond is true, fn(false) after maxMs; mark() is where
-- the put-back starts (out of time: the queue jumps there)
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, maxMs, fn) S.stages[#S.stages + 1] = { ms = maxMs, cond = cond, fn = fn } end
local function mark() S.markAt = #S.stages + 1 end

-- ---- small things
function K.ms() return MainScreen and MainScreen.instance end
function K.errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
function K.errCheck(label)
    local n = K.errs()
    if n == nil or keep.errs == nil then keep.errs = n; return end
    local d = n - keep.errs
    keep.errs = n
    check(d == 0, label .. ": no new Lua error", (d ~= 0) and (d .. " new, see console.txt") or nil)
end
function K.count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
function K.short(list)
    local out = {}
    for i, s in ipairs(list or {}) do if i <= 6 then out[#out + 1] = tostring(s) end end
    if #(list or {}) > 6 then out[#out + 1] = "(+" .. (#list - 6) .. " more)" end
    return table.concat(out, "; ")
end
function K.sw() return getCore():getScreenWidth() end
function K.screen() return getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() end
function K.now() return getTimestampMs() end

-- ---- ZeD's options (as the mu_ scripts)
function K.opts()
    if St and St.opts then return St.opts end
    local zo = nil
    pcall(function() zo = PZAPI.ModOptions:getOptions("ZeD_UI") end)
    return zo
end
function K.opt(id) local o = K.opts(); return o and o.dict and o.dict[id] end
function K.val(id)
    local o, v = K.opt(id), nil
    if o then pcall(function() v = o:getValue() end) end
    return v
end
function K.snapAll()
    local t = {}
    for _, o in ipairs((K.opts() and K.opts().data) or {}) do
        if o.id and o.getValue and o.type ~= "multipletickbox" and o.type ~= "button" then
            local ok, v = pcall(o.getValue, o)
            if ok and v ~= nil and type(v) ~= "table" then t[o.id] = v end
        end
    end
    return t
end
function K.diff(a, b)
    local bad, seen = {}, {}
    for id, v in pairs(a or {}) do seen[id] = true; if (b or {})[id] ~= v then bad[#bad + 1] = id .. "=" .. tostring((b or {})[id]) .. " (was " .. tostring(v) .. ")" end end
    for id, v in pairs(b or {}) do if not seen[id] then bad[#bad + 1] = id .. "=" .. tostring(v) .. " (was nil)" end end
    table.sort(bad)
    return bad
end
function K.setAll(t)
    for id, v in pairs(t or {}) do
        local o = K.opt(id)
        if o and o.setValue and K.val(id) ~= v then pcall(function() o:setValue(v) end) end
    end
end
-- the base theme, as ZeD setup's row picks it (in memory only: the option's value, then the theme applied from the
-- options; nothing saved)
function K.theme(key)
    local keys = (St and St.baseKeys) or { "dark", "light", "hicon" }
    local idx = nil
    for i, k in ipairs(keys) do if k == key then idx = i end end
    local o = K.opt("baseTheme")
    if not (o and idx) then return false end
    pcall(function() o:setValue(idx) end)
    pcall(function() St.applyThemeNow() end)
    return ZeD.currentBase == key
end

-- ---- stand-ins: a table's field replaced for a while, every one put back (in reverse) at the end (mu_ljh's)
function K.stub(t, k, fn)
    if type(t) ~= "table" then return false end
    local had = rawget(t, k)
    if t == _G and had == nil then return false end
    keep.stubs[#keep.stubs + 1] = { t = t, k = k, had = had }
    local ok = pcall(rawset, t, k, fn)
    if not ok then t[k] = fn end
    return rawget(t, k) == fn
end
function K.unstub(t, k)
    for i = #keep.stubs, 1, -1 do
        local s = keep.stubs[i]
        if s.t == t and s.k == k then
            local ok = pcall(rawset, t, k, s.had)
            if not ok then t[k] = s.had end
            table.remove(keep.stubs, i)
            return true
        end
    end
    return false
end
function K.unstubFrom(n)
    for i = #keep.stubs, (n or 0) + 1, -1 do
        local s = keep.stubs[i]
        local ok = pcall(rawset, s.t, s.k, s.had)
        if not ok then pcall(function() s.t[s.k] = s.had end) end
        table.remove(keep.stubs, i)
    end
end

-- ---- the lightning held off for the pictures, let go at the end (as the mu_ scripts)
function K.holdZap()
    local z = MM._life and MM._life.zap
    if not z then return end
    if keep.zapAt == nil then keep.zapAt = z.nextAt or 0 end
    z.t0 = nil; z.nextAt = 1e15
end
function K.freeZap()
    local z = MM._life and MM._life.zap
    if z and keep.zapAt ~= nil then z.nextAt = keep.zapAt end
end

-- ---- the pointer parked off the windows (no hover in a picture), the cursor hidden; the debug console hidden
function K.park(on)
    if on then
        if keep.parked then return end
        keep.parked = true
        K.stub(_G, "getMouseX", function() return -9000 end)
        K.stub(_G, "getMouseY", function() return -9000 end)
        pcall(function() Mouse.setCursorVisible(false) end)
        return
    end
    if not keep.parked then return end
    keep.parked = nil
    K.unstub(_G, "getMouseY")
    K.unstub(_G, "getMouseX")
    pcall(function() Mouse.setCursorVisible(true) end)
end
function K.hideConsole()
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e and e:isVisible() and e:getClass():getSimpleName() == "UIDebugConsole" then
                keep.cons[#keep.cons + 1] = e
                e:setVisible(false)
            end
        end
    end)
end

-- ---- windows
function K.win(view)
    local r = MM.root
    if not r then return nil end
    if view == "main" then return r.win end
    if view == "options" then return r.optsWin end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
function K.up(view)
    local w = K.win(view)
    return MM.view == view and w ~= nil and w:isVisible() and true or false
end
function K.rect(w)
    if not w then return "none" end
    local r = "?"
    pcall(function() r = math.floor(w:getAbsoluteX()) .. "," .. math.floor(w:getAbsoluteY()) .. "," .. math.floor(w:getWidth()) .. "," .. math.floor(w:getHeight()) end)
    return r
end
-- back to the main window whatever is up (nothing changed in a window, so nothing to keep)
function K.rescue()
    MM.ctx.open = nil
    pcall(MM.showView, "main")
    if MM.view ~= "main" then pcall(MM.leaveRun, function() MM.showView("main") end) end
end
-- where things sit, for the measure in the picture: the tube, the window in view (or w), the title bar's height, and
-- the old scanlines' step and line (in screen pixels)
function K.where(w)
    local L, T = MM.layout(), ZeD.T
    local step, line = math.max(2, T.px(3)), math.max(1, T.px(1))
    return "tube " .. math.floor(L.tx) .. "," .. math.floor(L.ty) .. "," .. math.floor(L.tw) .. "," .. math.floor(L.th)
        .. "; win " .. K.rect(w or K.win(MM.view)) .. "; titleBar " .. tostring(T.titleBarH) .. "; step " .. step .. "; line " .. line
end

-- ---- the glass's rects counted (its drawRect wrapped for the run; the stand-in is put back at the end)
local function near(a, b, e) return a ~= nil and b ~= nil and math.abs(a - b) < (e or 0.0005) end
function K.isScan(a, r, g, b) return near(a, 0.11) and r == 0 and g == 0 and b == 0 end
function K.counter(panel, key)
    if not panel then return false end
    local orig = panel.drawRect
    keep[key] = { scan = 0, edge = 0, glow = 0, all = 0, f0 = keep.frames }
    return K.stub(panel, "drawRect", function(self, x, y, w, h, a, r, g, b)
        local c = keep[key]
        if c then
            c.all = c.all + 1
            if K.isScan(a, r, g, b) then c.scan = c.scan + 1 end
            if near(a, 0.025) then c.edge = c.edge + 1 end
            if near(r, 0.86, 0.001) and near(g, 0.94, 0.001) and near(b, 1.0, 0.001) then c.glow = c.glow + 1 end
        end
        return orig(self, x, y, w, h, a, r, g, b)
    end)
end
function K.reset(key) local c = keep[key]; if c then c.scan, c.edge, c.glow, c.all, c.f0 = 0, 0, 0, 0, keep.frames end end
function K.read(key)
    local c = keep[key] or { scan = 0, edge = 0, glow = 0, all = 0, f0 = keep.frames }
    return c, math.max(1, keep.frames - (c.f0 or keep.frames))
end
function K.glassLine(c, f)
    return "in " .. f .. " frames: " .. c.edge .. " edge bands (" .. math.floor(c.edge / f + 0.5) .. " a frame), "
        .. c.scan .. " scanlines, " .. c.all .. " rects in all"
end

-- ---- pictures: Zomboid/Screenshots/d286_<width>_NN_<name>.png (the frame drawn before the call is the one saved)
function K.snap(name, what, w)
    K.hideConsole()
    keep.n = keep.n + 1
    local file = "d286_" .. tostring(math.floor(K.sw())) .. "_" .. ((keep.n < 10) and "0" or "") .. tostring(keep.n) .. "_" .. name .. ".png"
    local ok, e = pcall(function() getCore():TakeFullScreenshot(file) end)
    if ok then
        keep.shots[#keep.shots + 1] = file
        say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what .. " | " .. K.where(w))
    else
        check(false, "picture " .. file .. " taken", tostring(e))
    end
end
-- a still picture: want() holds and the view, its window, the theme and the desktop stand still 20 frames (no dip)
function X.shot(name, what, want)
    waitFor(function()
        local ok = false
        pcall(function() ok = want() and true or false end)
        ok = ok and MM._dip == nil and not MM.powerOff and not (MM.poweringOn and MM.poweringOn())
        local sig = tostring(MM.view) .. " " .. K.rect(K.win(MM.view)) .. " " .. tostring(ZeD.currentBase) .. " " .. tostring(MM.desktop())
        if ok and sig == keep.sig then keep.still = keep.still + 1 else keep.still = 0 end
        keep.sig = sig
        return keep.still >= 20
    end, 8000, function(met)
        keep.still, keep.sig = 0, nil
        if not check(met, "picture " .. name .. ": " .. what .. " (on screen, still for 20 frames)") then return end
        K.snap(name, what)
    end)
    after(1800, function() end)   -- (a 4K picture stalls the frames about 1.5 s)
end

-- =========================================================================================================
-- 0: as found
function X.start()
    after(100, function()
        keep.errs = K.errs()
        keep.errs0 = keep.errs
        keep.opt0 = K.snapAll()
        keep.look0 = { ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize }
        keep.wall0 = MM.desktop()
        say("as found: " .. K.count(keep.opt0) .. " options, theme " .. tostring(ZeD.currentBase) .. ", accent " .. tostring(ZeD.currentAccent)
            .. ", desktop " .. tostring(keep.wall0) .. ", view " .. tostring(MM.view) .. ", screen " .. K.screen() .. ", UI scale step "
            .. tostring(ZeD.Scale and ZeD.Scale.userScale))
        check(MM.layout and MM.setDesktop and MM.openOptions and MM.showView and St and St.applyThemeNow and MM.root and MM.root.glass
            and LS and LS.show and LS.giveBack and true or false, "SETUP: the main menu's parts are loaded (the desk, its glass, Options, the desktops, the kicked screen)")
    end)
    waitFor(function()
        local m = K.ms()
        return m ~= nil and not MM.waking and not (MM.poweringOn and MM.poweringOn()) and (m.delay or 0) <= 0 and MM.root:isVisible()
    end, 30000, function(met)
        check(met, "SETUP: the desk is awake (powered on, the fade-in over)", "waking " .. tostring(MM.waking) .. ", delay " .. tostring(K.ms() and K.ms().delay))
    end)
    after(2500, function()
        if MM.view ~= "main" then note("SETUP: the desk had the " .. tostring(MM.view) .. " view up at the start: back to the main window, nothing answered"); K.rescue() end
        K.park(true)
        K.hideConsole()
        keep.glass = MM.root.glass
        keep.glassRaw0 = rawget(keep.glass, "drawRect")
        check(K.counter(keep.glass, "gc"), "SETUP: the glass's rects are counted (its drawRect wrapped for the run)",
            "its own drawRect field before: " .. tostring(keep.glassRaw0))
        if MM.desktop() ~= "painting" then MM.setDesktop("painting") end
    end)
    after(600, function()
        check(MM.view == "main" and K.up("main") and MM.desktop() == "painting", "SETUP: the main window is up, on the painting", "view " .. tostring(MM.view) .. ", desktop " .. tostring(MM.desktop()))
        K.errCheck("SETUP: the desk at rest")
    end)
end

-- =========================================================================================================
-- 1: each theme, the main window and Options on the painting
local function glassCheck(label)
    local c, f = K.read("gc")
    check(c.scan == 0 and c.edge > 0, label .. ": the glass draws no scanline over the tube, only its edges", K.glassLine(c, f))
end
function X.themes()
    for _, key in ipairs({ "dark", "light", "hicon" }) do
        local lab = LABEL[key]
        after(200, function()
            K.rescue()
            check(K.theme(key), "1. " .. lab .. " on screen", "theme " .. tostring(ZeD.currentBase))
        end)
        waitFor(function() return K.up("main") and MM._dip == nil end, 4000, function(met)
            check(met, "1. " .. lab .. ": the main window is up", "view " .. tostring(MM.view))
            K.reset("gc")
        end)
        after(600, function() glassCheck("1. " .. lab .. ", the main window") end)
        X.shot("main_" .. key, "the main window on the painting, " .. lab, function() return K.up("main") and ZeD.currentBase == key end)
        after(200, function() MM.openOptions() end)
        waitFor(function() return K.up("options") and MM._dip == nil end, 5000, function(met)
            check(met, "1. " .. lab .. ": Options opens (ZeD setup)", "view " .. tostring(MM.view))
            K.reset("gc")
        end)
        after(600, function() glassCheck("1. " .. lab .. ", Options") end)
        X.shot("options_" .. key, "Options (ZeD setup) on the painting, " .. lab, function() return K.up("options") and ZeD.currentBase == key end)
        after(200, function() K.rescue() end)
        waitFor(function() return K.up("main") end, 4000, function(met)
            check(met, "1. " .. lab .. ": back to the main window (nothing changed in Options)", "view " .. tostring(MM.view))
            K.errCheck("1. " .. lab)
        end)
    end
end

-- =========================================================================================================
-- 2: the desktops, in the theme as found: Classic (a pattern) and Pinstripe (the player's own striped pick)
function X.desktops()
    after(200, function()
        K.rescue()
        local base = keep.look0 and keep.look0[1] or "light"
        check(K.theme(base), "2. the theme as found (" .. tostring(LABEL[base] or base) .. ") for the desktops", "theme " .. tostring(ZeD.currentBase))
        MM.setDesktop("classic")
    end)
    for _, id in ipairs({ "classic", "pinstripe" }) do
        if id == "pinstripe" then after(200, function() MM.setDesktop("pinstripe") end) end
        waitFor(function() return MM.desktop() == id and K.up("main") end, 3000, function(met)
            check(met, "2. the " .. id .. " desktop picked, the main window up", "desktop " .. tostring(MM.desktop()))
            K.reset("gc")
        end)
        after(600, function() glassCheck("2. the " .. id .. " desktop") end)
        X.shot(id, "the main window on the " .. id .. " desktop, " .. tostring(LABEL[ZeD.currentBase] or ZeD.currentBase), function() return K.up("main") and MM.desktop() == id end)
    end
    after(200, function()
        MM.setDesktop("painting")
        K.errCheck("2. the desktops")
    end)
end

-- =========================================================================================================
-- 3: the switch-on (as DK2 starts it: MM.powerOn) and the power-off (as DK3: MM.switchOff with something waiting)
function X.power()
    waitFor(function() return MM.desktop() == "painting" and K.up("main") end, 3000, function(met)
        K.reset("gc")
        keep.on0 = K.now()
        MM.powerOn = { t0 = keep.on0 }
    end)
    waitFor(function() return K.now() - keep.on0 >= 300 end, 3000, function()
        K.snap("switch_on", "the switch-on, about 0.3 s in: the line opening into the picture (" .. (K.now() - keep.on0) .. " ms at the call)")
    end)
    waitFor(function() return MM.powerOn == nil end, 5000, function(met)
        local c, f = K.read("gc")
        check(met and c.glow > 0 and c.scan == 0, "3. the switch-on plays to its end (about 0.95 s): its glow drawn, no scanline",
            "ended " .. tostring(met) .. " after " .. (K.now() - keep.on0) .. " ms; " .. c.glow .. " glow rects; " .. K.glassLine(c, f))
    end)
    after(1000, function()
        check(not MM.poweringOn() and K.up("main"), "3. after the switch-on the desk answers again, the main window up")
        K.reset("gc")
        keep.offRuns, keep.offAt = 0, nil
        keep.off0 = K.now()
        MM.switchOff({ run = function() keep.offRuns = keep.offRuns + 1; keep.offAt = K.now() end })
    end)
    waitFor(function() return K.now() - keep.off0 >= 220 end, 3000, function()
        K.snap("power_off", "the power-off, about 0.22 s in: the picture squeezed to a bright line (" .. (K.now() - keep.off0) .. " ms at the call)")
    end)
    waitFor(function() return MM.powerOff == nil end, 8000, function(met)
        local c, f = K.read("gc")
        local took = keep.offAt and (keep.offAt - keep.off0) or -1
        check(met and keep.offRuns == 1 and took >= 590 and c.glow > 0 and c.scan == 0,
            "3. the power-off plays (about 0.6 s), what waits on it runs once after it, the monitor comes back 2 s later; no scanline",
            "back " .. tostring(met) .. "; ran " .. keep.offRuns .. " time(s), " .. took .. " ms after the switch-off; " .. c.glow .. " phosphor rects; " .. K.glassLine(c, f))
    end)
    after(600, function()
        check(K.up("main") and MM.powerOff == nil and not MM.poweringOn(), "3. after the power-off the desk is back, the main window up", "view " .. tostring(MM.view))
        K.errCheck("3. the switch-on and the power-off")
    end)
    X.shot("after_power", "the desk back after the power-off, the main window up", function() return K.up("main") end)
end

-- =========================================================================================================
-- 4: the kicked screen, opened at the main menu (its window and the desk behind it; the engine's line is drawn only
-- in the game's own disconnect state, so its dark slot stays empty here), then given back
function X.left()
    after(300, function()
        local jd = JoypadState and JoypadState.players and JoypadState.players[1]
        keep.jd = jd
        keep.jf0 = jd and jd.focus or nil
        local ok = false
        pcall(function() ok = LS.show({ reason = "QA: punch 286 picture (kicked)", kind = "kick" }) end)
        keep.leftUp = ok and LS.desk ~= nil
        if not check(keep.leftUp, "4. the kicked screen opens over the main menu (its desk and window)", "show " .. tostring(ok)) then return end
        K.counter(LS.desk, "lc")
    end)
    after(800, function()
        if not keep.leftUp then return end
        local c, f = K.read("lc")
        check(c.scan == 0 and c.all > 0, "4. the kicked screen's desk draws no scanline behind its window",
            "in " .. f .. " frames: " .. c.scan .. " scanlines, " .. c.all .. " rects in all (the room and the desktop)")
    end)
    after(200, function()
        if not keep.leftUp then return end
        K.snap("left_kick", "the kicked screen at the main menu (" .. tostring(LABEL[ZeD.currentBase] or ZeD.currentBase) .. ", the painting)", LS.win)
    end)
    after(1800, function() end)
    after(200, function()
        if not keep.leftUp then return end
        local d = LS.desk
        if d then K.unstub(d, "drawRect") end
        pcall(LS.giveBack)
        if keep.jd and keep.jf0 then pcall(setJoypadFocus, 0, keep.jf0) end
    end)
    after(400, function()
        if not keep.leftUp then return end
        check(LS.desk == nil and LS.win == nil and K.up("main"), "4. the kicked screen given back: the main menu as before", "view " .. tostring(MM.view))
        K.errCheck("4. the kicked screen")
    end)
end

-- =========================================================================================================
-- put back
function X.putBack()
    after(300, function()
        K.rescue()
        if keep.opt0 then pcall(K.setAll, keep.opt0); pcall(function() St.applyThemeNow() end) end
        pcall(function() if keep.wall0 and MM.desktop() ~= keep.wall0 then MM.setDesktop(keep.wall0) end end)
        K.unstubFrom(0)
        keep.gcAfter = keep.gc and keep.gc.all   -- (from here on the count must stand still: the wrapper is gone)
        keep.parked = nil
        pcall(function() Mouse.setCursorVisible(true) end)
        for _, e in ipairs(keep.cons) do pcall(function() e:setVisible(true) end) end
        keep.cons = {}
        keep.zapFree = true
        K.freeZap()
    end)
    after(600, function()
        local d = K.diff(keep.opt0, K.snapAll())
        check(keep.opt0 ~= nil and #d == 0, "put back: every ZeD option as found (" .. K.count(keep.opt0) .. " options)", K.short(d))
        local L = keep.look0 or {}
        check(ZeD.currentBase == L[1] and ZeD.currentAccent == L[2] and ZeD.currentSize == L[3], "put back: the theme, accent and text size on screen as found",
            tostring(ZeD.currentBase) .. " " .. tostring(ZeD.currentAccent) .. " " .. tostring(ZeD.currentSize))
        check(MM.desktop() == keep.wall0, "put back: the desktop as found", tostring(MM.desktop()))
        -- (Dec 4, the first 4K run: this read rawget(glass, "drawRect") == nil and failed with 0 stand-ins left; it now
        -- compares with the field as found and asks that the glass's rects are no longer counted)
        local raw = keep.glass and rawget(keep.glass, "drawRect")
        local still = keep.gc and keep.gcAfter ~= nil and keep.gc.all == keep.gcAfter
        check(#keep.stubs == 0 and not keep.parked and raw == keep.glassRaw0 and still,
            "put back: every stand-in put back (the glass's drawRect as found, no longer counting; the pointer)",
            #keep.stubs .. " left; the glass's own drawRect field " .. tostring(raw) .. " (was " .. tostring(keep.glassRaw0) .. "); counted after the put-back: "
            .. tostring(keep.gc and keep.gcAfter and (keep.gc.all - keep.gcAfter)))
        local z = MM._life and MM._life.zap
        if z then check(z.nextAt < 1e14, "put back: the lightning is let go") end
        check(MM.view == "main" and K.up("main") and MM.ctx.open == nil and LS.desk == nil, "put back: the main window is up, no menu open, no kicked screen", "view " .. tostring(MM.view))
        local n = K.errs()
        if n ~= nil and keep.errs0 ~= nil then say("Lua errors counted during the run: " .. (n - keep.errs0)) end
        say("pictures: " .. #keep.shots .. " in Zomboid/Screenshots: " .. table.concat(keep.shots, " "))
    end)
end

-- =========================================================================================================
if not (MM and MM.root and St and MM.showView and LS) then
    after(100, function() S.fail = S.fail + 1; say("ERR ZeD's main menu is not up (no desk): nothing was done") end)
else
    X.start()
    X.themes()
    X.desktops()
    X.power()
    X.left()
    mark()
    X.putBack()
end
after(300, function()
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail, " .. S.skips .. " skipped; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s; view=" .. tostring(MM and MM.view))
    say(S.fail > 0 and ("VERDICT FAIL " .. S.fail) or ("VERDICT PASS " .. S.pass))
end)
after(100, function() say("DONE") end)

local function tickFn()
    keep.frames = keep.frames + 1
    if MM and not keep.zapFree then pcall(K.holdZap) end
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tickFn); return end
    local now = getTimestampMs()
    if S.markAt and S.si < S.markAt and now - S.start > S.maxMs then
        S.fail = S.fail + 1
        say("ERR out of time at stage " .. S.si .. " of " .. #S.stages .. ": on to the put-back")
        S.si = S.markAt; S.t0 = nil
        return
    end
    if not S.t0 then S.t0 = now; S.n = 0 end
    S.n = S.n + 1
    local el = now - S.t0
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            met = ok and r and true or false
            if not ok and not s.said then s.said = true; say("ERR stage " .. S.si .. " (its wait): " .. tostring(r)); S.fail = S.fail + 1 end
        end
        go = met or el >= s.ms
    else
        go = el >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si = S.si + 1
    S.t0 = nil
    local ok, e = pcall(s.fn, met)
    if not ok then S.fail = S.fail + 1; say("ERR stage " .. (S.si - 1) .. ": " .. tostring(e)) end
end
Events.OnFETick.Add(tickFn)
say("start (" .. #S.stages .. " stages)")
