-- ZeDUI/tools/qa/hud_fade_sim.lua  (Dec 4 2026, Build; punch 285: the HUD fades when left alone)
-- ZeD_HudFade.lua on stubs, with no game running.
--   * TIMER: the alpha against the clock (clocks from 1000000 and from 1793913240000), the four choices of
--     Settings.lua's real hudFade block, Off, and a change of the setting that wakes instead of jumping.
--   * FRAMES: the same alpha at the same clock with 16 ms frames, 100 ms frames and one 5000 ms hitch.
--   * WAKES: a wake mid-fade eases up; the inventory holds (ZeD's windows, a rolled-up one, the game's pages); the
--     right-press window and a counted menu's hold; the pad's menu; the wheel, belt, drag, dash, watch and radial
--     holds; HF.hold and HF.debugIdle; the pause, which holds the count (the director, Dec 4 2026).
--   * POINTER: a 500 ms rest where the belt sits; a pointer moving across it never rests, a tremble of a few pixels
--     does; not while aiming or with a button down, but a drag counts; a parked pointer wakes once; faded, only the
--     belt's place counts; presses; the pointer flag on the pieces; right after a wake from faded the pieces take no
--     click until they are back to half.
--   * LEFT ALONE: keys, walking and a left click on empty world change nothing.
--   * PROXY: the stand-in on a Java element that writes its Draw calls down; HF.run, HF.cover, HF.realOf, wrapAll
--     (the hint strip's prerender and render among the wraps).
--   * The piece files themselves, on stubs whose panels draw through their Java element as the game's do:
--     BELT (the real ZeD_Belt.lua on belt_mods_sim's stubs): nothing drawn faded, the same draws at half alpha at half,
--       still laid out (_drawn, B.noticeScreen), no hover hint, a press, a release, a right press and a drop return
--       false; another mod's fade (B.addAlpha) multiplies with the HUD's; Auto-Hide Hotbar's split through HF's
--       stand-in, the hands at home faded with the slots (drawPart's cover).
--     MOODLES (the real ZeD_Moodles.lua on hud_perf_sim's stubs): a moodle coming on or changing level wakes, the first
--       read and a moodle going away do not; while the alpha is below 1 the game's one column is parked and ZeD's copy
--       draws (faded: nothing); no hover faded.
--     DASH (the real ZeD_Dashboard.lua on dash_odo_sim's stubs): faded for 100 s at 100 km/h it still counts 1.726
--       miles and draws nothing; a press, a right press and the wheel return false; shown, a turn of the radio knob
--       is a use.
--     WATCH (the real ZeD_Watch.lua on alt_tab_gaps_sim's stubs): faded, the speed controls stay parked at -4000; a
--       press returns false.
--     ACTION BAR (the real ZeD_ActionBar.lua): the bar's own alpha (_drawA) scaled, at 0 no bar and the speech kept.
--     HINT STRIP (the real ZeD_HintStrip.lua): faded, nothing drawn and its prerender still sizes and places it.
--   * SEE-THROUGH (punch 326): the HUD held at 100 to 40; the fade starts from there and goes to nothing in the same
--     second; a HUD at 40 takes clicks while it is all there; every draw scaled; a missing or wrong setting is solid.
--   * WIRED: the setting, its row, its words, the gates in the piece files not run here, and ZeD_HudFade.lua's Kahlua
--     rules.
--   * PROOF: with HF.alpha forced to 1 the faded checks fail, so the sim can see a change.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hud_fade_sim.lua
-- It prints FAIL lines and a last line "hud_fade_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]hud_fade_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function near(a, b, eps) return type(a) == "number" and math.abs(a - b) <= (eps or 1e-9) end
local function has(s, sub) return s ~= nil and string.find(s, sub, 1, true) ~= nil end

local function readFile(path)
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end

local function newEvents()
    return setmetatable({}, { __index = function(t, k)
        local e = { fns = {} }
        e.Add = function(fn) e.fns[#e.fns + 1] = fn end
        e.Remove = noop
        rawset(t, k, e)
        return e
    end })
end

local SRC = readFile(Z .. "ZeD_HudFade.lua")
local SETTINGS = readFile(Z .. "Settings.lua") or ""
check("LOAD: ZeD_HudFade.lua is there", SRC ~= nil)
SRC = SRC or ""

-- ---------------------------------------------------------------------------
-- The world the module runs in: a clock, a mouse, players and the HUD's pieces
-- ---------------------------------------------------------------------------
local W, ENV, HF

-- a Java element: Draw calls are written down; the pointer flag too
local function fakeReal()
    local r = { calls = {}, consume = true, consumeSets = 0, _x = 0, _y = 0 }
    function r:getX() return self._x end
    function r:setConsumeMouseEvents(v) self.consume = v; self.consumeSets = self.consumeSets + 1 end
    return setmetatable(r, { __index = function(t, k)
        if type(k) ~= "string" or k:sub(1, 4) ~= "Draw" then return nil end
        return function(self, ...) self.calls[#self.calls + 1] = { k, n = select("#", ...), ... } end
    end })
end
-- a HUD piece: shown, the pointer over it or not
local function piece(name)
    local el = { name = name, visible = true, overFlag = false, javaObject = fakeReal() }
    function el:getIsVisible() return self.visible end
    function el:isMouseOver() return self.overFlag end
    return el
end
local function player()
    local p = { dead = false }
    function p:isDead() return self.dead end
    function p:isAiming() return W.aiming == true end
    return p
end
local function opened(v) local w = { visible = v ~= false }; function w:getIsVisible() return self.visible end; return w end

local OPTS   -- the combos Settings.lua's block made (id -> combo)
local function newCombo(id)
    local c = { id = id, items = {} }
    function c:addItem(label, def) self.items[#self.items + 1] = { label = label, def = def } end
    function c:getValue() if id == "hudSee" then return W.see end return W.opt end
    return c
end

-- the real block of Settings.lua that makes the setting, run on stubs (liveIdx and opts as its file has them)
local function settingsBlock()
    local a = string.find(SETTINGS, "-- ----- THE HUD FADES WHEN LEFT ALONE", 1, true)
    if not a then return nil end
    local b = string.find(SETTINGS, "\n-- ----- ", a + 10, true)
    return string.sub(SETTINGS, a, b or #SETTINGS)
end

local function boot(t0, setup)
    W = {
        now = t0, mx = 300, my = 300, btn = {}, paused = false, aiming = false, opt = 2,
        players = { [0] = player() }, listeners = {}, printed = {},
        charWin = {}, worldWin = {}, inv = {}, loot = {}, ctx = {}, radial = {}, focus = {}, mode = {},
        zedWins = { [0] = true }, safe = {}, dash = {},
    }
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.Events = newEvents()
    env.require = noop
    env.print = function(...)
        local t = {}
        for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end
        W.printed[#W.printed + 1] = table.concat(t, " ")
    end
    env.getTimestampMs = function() return W.now end
    env.getMouseX = function() return W.mx end
    env.getMouseY = function() return W.my end
    env.isMouseButtonDown = function(b) return W.btn[b] == true end
    env.getSpecificPlayer = function(pn) return W.players[pn] end
    env.isGamePaused = function() return W.paused end
    env.getPlayerContextMenu = function(pn) return W.ctx[pn] end
    env.getPlayerRadialMenu = function(pn) return W.radial[pn] end
    env.getPlayerInventory = function(pn) return W.inv[pn] end
    env.getPlayerLoot = function(pn) return W.loot[pn] end
    env.getText = function(k) return k end
    env.ISMouseDrag = { dragging = nil }
    env.ZeD_CharacterWindow = { getWindow = function(pn) return W.charWin[pn] end }
    env.ZeD_WorldWindow = { getWindow = function(pn) return W.worldWin[pn] end }
    local ZeD = {}
    env.ZeD = ZeD
    ZeD.tr = function(k) return k end
    ZeD.MouseTick = { listen = function(fn) W.listeners[#W.listeners + 1] = fn end }
    ZeD.windowsFor = function(pn) return W.zedWins[pn] == true end
    ZeD.Safe = { on = function(n) return W.safe[n] == true end }
    ZeD.Belt = { _huds = {} }
    ZeD.Dashboard = { getInstance = function(pn) return W.dash[pn] end }
    ZeD.Input = {
        Focus = { getFocusedWindow = function(pn) return W.focus[pn] end },
        Detector = { getMode = function(pn) return W.mode[pn] or ((pn or 0) > 0 and "gamepad" or "kbm") end },
    }
    ZeD.Watch = { getInstance = function() return W.watch end }
    ZeD.DpadWheels = { state = {} }
    ZeD.Moodles = { _layers = {} }
    ZeD.ErrorBox, ZeD.MessagesWindow, ZeD.SplitSpeed = {}, {}, {}
    -- the setting, from Settings.lua itself
    ZeD.Settings = {}
    OPTS = {}
    env.opts = { addComboBox = function(_, id, name, tip) local c = newCombo(id); c.name, c.tip = name, tip; OPTS[id] = c; return c end }
    env.liveIdx = function(o) local el = o.element; return (el and el.selected) or o:getValue() end
    env.each = function(list, fn) for i, v in ipairs(list) do fn(i, v) end end
    local blk = settingsBlock()
    if blk then
        local f, err = loadstring(blk, "@Settings.lua(hudFade)")
        if f then setfenv(f, env); local ok, e2 = pcall(f); if not ok then print("settings block: " .. tostring(e2)) end
        else print("settings block: " .. tostring(err)) end
    end
    if setup then setup(env) end
    local fn, err = loadstring(SRC, "@ZeD_HudFade.lua")
    if not fn then print("load: " .. tostring(err)); return nil end
    setfenv(fn, env)
    local ok, e = pcall(fn)
    if not ok then print("run: " .. tostring(e)); return nil end
    ENV, HF = env, ZeD.HudFade
    return HF
end

local function fire(name, ...)
    local e = rawget(ENV.Events, name)
    if e then for _, fn in ipairs(e.fns) do fn(...) end end
end
local function tick() fire("OnPreUIDraw") end
-- the clock on by ms, a frame every step ms
local function advance(ms, step)
    step = step or 100
    local done = 0
    while done < ms do
        local s = math.min(step, ms - done)
        W.now = W.now + s
        done = done + s
        tick()
    end
end
local function press(b) for _, fn in ipairs(W.listeners) do fn(b, W.mx, W.my) end end
local function tickErrors()
    for _, l in ipairs(W.printed) do if has(l, "HudFade") then return l end end
    return nil
end

-- ===========================================================================
section("TIMER")
-- ===========================================================================
for _, t0 in ipairs({ 1000000, 1793913240000 }) do
    local tag = "TIMER@" .. t0 .. ": "
    boot(t0)
    check(tag .. "loads", HF ~= nil)
    if HF then
        tick()
        check(tag .. "shown at the start", HF.alpha(0) == 1)
        advance(9900)
        check(tag .. "shown at 9.9 s", HF.alpha(0) == 1, HF.alpha(0))
        check(tag .. "live at 9.9 s", HF.live(0) == true)
        advance(600)
        check(tag .. "half at 10.5 s", near(HF.alpha(0), 0.5, 0.02), HF.alpha(0))
        check(tag .. "live at half (taking clicks while at least half shown)", HF.live(0) == true)
        advance(500)
        check(tag .. "gone at 11 s", HF.alpha(0) == 0, HF.alpha(0))
        check(tag .. "not live at 11 s", HF.live(0) == false)
        check(tag .. "no errors", tickErrors() == nil, tickErrors())
    end
end

boot(1000000)
local S = ENV.ZeD.Settings
local secs = {}
for i = 1, 4 do W.opt = i; secs[i] = type(S.hudFadeSeconds) == "function" and S.hudFadeSeconds() or nil end
check("TIMER: the four choices read 0, 10, 30, 60 seconds", secs[1] == 0 and secs[2] == 10 and secs[3] == 30 and secs[4] == 60,
    tostring(secs[1]) .. "," .. tostring(secs[2]) .. "," .. tostring(secs[3]) .. "," .. tostring(secs[4]))
for _, c in ipairs({ { 3, 30 }, { 4, 60 } }) do
    boot(1000000); W.opt = c[1]; tick()
    advance(c[2] * 1000 - 100)
    local up = HF.alpha(0)
    advance(1100)
    check("TIMER: " .. c[2] .. " seconds: shown just before, gone a second after", up == 1 and HF.alpha(0) == 0, up .. " " .. HF.alpha(0))
end
boot(1000000); W.opt = 1; tick()
advance(100000, 1000)
check("TIMER: Off: shown after 100 s", HF.alpha(0) == 1 and HF.live(0) == true)
HF.debugIdle(0, 99999)
check("TIMER: Off: shown even left alone (debugIdle)", HF.alpha(0) == 1 and HF.live(0) == true)

-- a setting change wakes: from 10 seconds, faded, to 30: still gone this frame, then eases up
boot(1000000); tick()
advance(12000)
W.opt = 3; tick()
check("TIMER: a change of the setting does not jump (still gone)", HF.alpha(0) == 0, HF.alpha(0))
check("TIMER: ... it wakes the HUD", (HF.why(0)) == "setting")
advance(500)
check("TIMER: ... half up after half a second", near(HF.alpha(0), 0.5, 0.02), HF.alpha(0))
advance(500)
check("TIMER: ... up after a second", HF.alpha(0) == 1)
advance(28500)
check("TIMER: ... and then 30 seconds left alone", HF.alpha(0) == 1)
advance(2000)
check("TIMER: ... gone at 31 s", HF.alpha(0) == 0, HF.alpha(0))
-- from 30 seconds, 15 s left alone (shown), to 10: shown, not gone at once
boot(1000000); W.opt = 3; tick()
advance(15000)
W.opt = 2; tick()
check("TIMER: 30 to 10 seconds after 15 s left alone: still shown", HF.alpha(0) == 1, HF.alpha(0))
advance(9800)
check("TIMER: ... shown 10 seconds on from the change", HF.alpha(0) == 1)
advance(1300)
check("TIMER: ... then gone", HF.alpha(0) == 0)

-- ===========================================================================
section("FRAMES")
-- ===========================================================================
local POINTS = { 5000, 10200, 10500, 10750, 11000, 21200, 21500, 22000 }
local function runFrames(step, hitchAt)
    boot(1793913240000); tick()
    local start = W.now
    local out = {}
    local pi = 1
    local woke = false
    while pi <= #POINTS do
        local target = start + POINTS[pi]
        local wakeAt = start + 10500
        local s = step
        if hitchAt and W.now == start + hitchAt then s = 5000 end
        local nextStop = (not woke and wakeAt < target) and wakeAt or target
        if W.now + s > nextStop then s = nextStop - W.now end
        if s > 0 then W.now = W.now + s; tick() end
        if not woke and W.now == wakeAt then HF.wake(0, "test"); woke = true end
        if W.now == target then out[pi] = HF.alpha(0); pi = pi + 1 end
    end
    return out
end
local f16, f100, fHitch = runFrames(16), runFrames(100), runFrames(100, 5000)
local same = true
local detail = ""
for i = 1, #POINTS do
    if not (near(f16[i], f100[i]) and near(f16[i], fHitch[i])) then
        same = false
        detail = detail .. POINTS[i] .. ": " .. tostring(f16[i]) .. "/" .. tostring(f100[i]) .. "/" .. tostring(fHitch[i]) .. " "
    end
end
check("FRAMES: the same alpha at the same clock at 16 ms, 100 ms and with a 5 s hitch", same, detail)
check("FRAMES: and the values are the timer's", f100[1] == 1 and near(f100[3], 0.5, 0.02) and near(f100[4], 0.75, 0.02)
    and f100[5] == 1 and f100[8] == 0, table.concat(f100, ","))

-- ===========================================================================
section("WAKES")
-- ===========================================================================
-- a wake mid-fade eases up from where it is
boot(1000000); tick()
advance(10500)
local before = HF.alpha(0)
HF.wake(0, "test")
check("WAKES: mid-fade, no jump", near(HF.alpha(0), before), HF.alpha(0))
local prev, smooth = HF.alpha(0), true
for _ = 1, 40 do
    advance(16, 16)
    local a = HF.alpha(0)
    if a < prev - 1e-9 or a - prev > 16 / 1000 + 1e-9 then smooth = false end
    prev = a
end
check("WAKES: ... it eases up, never more than a frame's share", smooth)
check("WAKES: ... up by half a second", HF.alpha(0) == 1)
check("WAKES: HF.why names it", (HF.why(0)) == "test")

-- the inventory holds (the director, Dec 4 2026): ZeD's Character window
local function holdTest(name, open, close)
    boot(1000000); tick()
    open()
    advance(30000)
    local held = HF.alpha(0) == 1 and (HF.why(0)) == "inventory"
    close()
    advance(9900)
    local still = HF.alpha(0) == 1
    advance(1100)
    check("WAKES: " .. name .. " holds the HUD up while open, the time starts when it closes", held and still and HF.alpha(0) == 0,
        tostring(held) .. " " .. tostring(still) .. " " .. HF.alpha(0))
end
holdTest("the Character window", function() W.charWin[0] = opened() end, function() W.charWin[0].visible = false end)
holdTest("the World window", function() W.worldWin[0] = opened() end, function() W.worldWin[0] = nil end)
holdTest("a rolled-up window counts as closed", function() W.charWin[0] = opened() end, function() W.charWin[0].windowShaded = true end)
holdTest("the game's inventory page (no ZeD windows)", function() W.zedWins[0] = false; W.inv[0] = opened() end,
    function() W.inv[0].visible = false end)
holdTest("the game's loot page (safe mode gave the windows back)", function() W.safe.windows = true; W.loot[0] = opened() end,
    function() W.loot[0].isCollapsed = true end)
boot(1000000); tick()
W.zedWins[0] = false; W.charWin[0] = opened()
advance(11000)
check("WAKES: no ZeD windows: ZeD's window is not read", HF.alpha(0) == 0)
W.charWin[0] = nil; W.safe = {}; W.zedWins[0] = true
-- a rolled-up window coming back down wakes it (it is open again)
boot(1000000); tick()
W.charWin[0] = opened(); W.charWin[0].windowShaded = true
advance(12000)
local rolledOut = HF.alpha(0) == 0
W.charWin[0].windowShaded = false
advance(1100)   -- (seen on the next frame, then a second up)
check("WAKES: a rolled window coming down brings it back", rolledOut and HF.alpha(0) == 1, tostring(rolledOut) .. " " .. HF.alpha(0) .. " " .. tostring(HF.why(0)))
-- player 2's own pages
boot(1000000); W.players[1] = player(); tick()
W.inv[1] = opened()
advance(15000)
check("WAKES: player 2's game inventory page holds player 2 only", HF.alpha(1) == 1 and HF.alpha(0) == 0, HF.alpha(1) .. " " .. HF.alpha(0))

-- the right-press window
boot(1000000); tick()
press(1)
advance(1400)
check("WAKES: a menu 1.4 s after the right press counts", HF.menuOpened(0, false) == true and (HF.why(0)) == "menu")
boot(1000000); tick()
press(1)
advance(1600)
check("WAKES: at 1.6 s it does not", HF.menuOpened(0, false) == false and HF.why(0) == nil)
boot(1000000); tick()
advance(5000)
check("WAKES: with no press at all (a held hotbar key's list) it does not", HF.menuOpened(0, false) == false)
-- a counted menu holds until it closes
boot(1000000); tick()
W.ctxOn = true
W.ctx[0] = { isAnyVisible = function() return W.ctxOn end }
advance(2000)
press(1)
HF.menuOpened(0, false)
advance(20000)
local menuHeld = HF.alpha(0) == 1
W.ctxOn = false
advance(9900)
local menuStill = HF.alpha(0) == 1
advance(1100)
check("WAKES: a counted menu holds the HUD until it closes", menuHeld and menuStill and HF.alpha(0) == 0)
check("WAKES: ... and lets go of it", HF._st[0].menu == false)
-- the pad's menu (X)
boot(1000000); W.players[1] = player(); tick()
advance(12000)
check("WAKES: the pad's menu wakes player 2", HF.menuOpened(1, true) == true and (HF.why(1)) == "menu" and HF.alpha(0) == 0)
HF.PAD_MENU = false
check("WAKES: ... not with PAD_MENU off", HF.menuOpened(1, true) == false)
HF.PAD_MENU = true
check("WAKES: player 2's mouse menu is never counted", HF.menuOpened(1, false) == false)

-- the holds: each wakes every frame while it lasts, then the 10 seconds start
local function holdCase(name, why, on, off, pn)
    pn = pn or 0
    boot(1000000); W.players[1] = player(); tick()
    on()
    advance(20000)
    local held = HF.alpha(pn) == 1 and (HF.why(pn)) == why
    off()
    advance(11000)
    check("WAKES: " .. name, held and HF.alpha(pn) == 0, tostring(held) .. " why " .. tostring(HF.why(pn)) .. " a " .. HF.alpha(pn))
end
holdCase("a ZeD wheel open (D.state) holds", "wheel", function() ENV.ZeD.DpadWheels.state[0] = { dir = "left" } end,
    function() ENV.ZeD.DpadWheels.state[0] = nil end)
holdCase("the belt in pad mode (_gp) holds", "belt", function() ENV.ZeD.Belt._huds[0] = piece("belt"); ENV.ZeD.Belt._huds[0]._gp = { idx = 2 } end,
    function() ENV.ZeD.Belt._huds[0]._gp = nil end)
holdCase("an item dragged off the belt holds", "drag", function() ENV.ZeD.Belt._huds[0] = piece("belt"); ENV.ZeD.Belt._huds[0]._out = { active = true } end,
    function() ENV.ZeD.Belt._huds[0]._out = nil end)
holdCase("the dash holding the pad holds", "dash", function() W.dash[0] = piece("dash"); W.focus[0] = W.dash[0] end,
    function() W.focus[0] = nil end)
holdCase("the watch's pad holds", "watch", function() W.watch = piece("watch"); W.watch.padOn = function() return W.watchPad end; W.watchPad = true end,
    function() W.watchPad = false end)
holdCase("the game's radial holds player 2", "radial", function() W.radial[1] = { isReallyVisible = function() return W.radialOn end }; W.radialOn = true end,
    function() W.radialOn = false end, 1)
holdCase("the game's radial holds the first player on a pad", "radial",
    function() W.mode[0] = "gamepad"; W.radial[0] = { isReallyVisible = function() return W.radialOn end }; W.radialOn = true end,
    function() W.radialOn = false end, 0)
boot(1000000); tick()
W.radial[0] = { isReallyVisible = function() return true end }
advance(11000)
check("WAKES: the radial does not hold the first player on the mouse (ZeD's own wheels do)", HF.alpha(0) == 0)
holdCase("HF.hold holds every player", "hold", function() HF.hold("qa", true) end, function() HF.hold("qa", false) end, 1)
boot(1000000); tick()
HF.debugIdle(0, 11500)
check("WAKES: debugIdle(11.5 s) is gone", HF.alpha(0) == 0)
HF.debugIdle(0, 10500)
check("WAKES: debugIdle(10.5 s) is half", near(HF.alpha(0), 0.5, 1e-6), HF.alpha(0))
fire("OnCreatePlayer", 0, W.players[0])
check("WAKES: a player made is woken", (HF.why(0)) == "player")

-- the pause holds the count (the director, Dec 4 2026)
boot(1000000); tick()
advance(5000)
W.paused = true
advance(30000)
local pausedUp = HF.alpha(0) == 1
W.paused = false
advance(4900)
local unpausedUp = HF.alpha(0) == 1
advance(1100)
check("WAKES: a 30 s pause at 5 s: shown, then gone at 10 s of play", pausedUp and unpausedUp and HF.alpha(0) == 0,
    tostring(pausedUp) .. " " .. tostring(unpausedUp) .. " " .. HF.alpha(0))
boot(1000000); tick()
advance(12000)
W.paused = true
advance(20000)
local pf = HF.alpha(0)
W.paused = false
advance(100)
check("WAKES: a pause while faded keeps it faded", pf == 0 and HF.alpha(0) == 0)
boot(1000000); tick()
advance(10500)
local mid = HF.alpha(0)
W.paused = true
advance(20000)
local midPaused = HF.alpha(0)
W.paused = false
advance(600)
check("WAKES: a pause mid-fade keeps that alpha", near(midPaused, mid, 1e-9) and HF.alpha(0) == 0, mid .. " " .. midPaused)
boot(1000000); tick()
advance(12000)
W.paused = true
advance(1000)
HF.wake(0, "test")
advance(1000)
local pw = HF.alpha(0)
advance(30000)
local pw2 = HF.alpha(0)
W.paused = false
advance(9900)
local pw3 = HF.alpha(0)
advance(1100)
check("WAKES: a wake while paused still fades in, then the count waits for play", pw == 1 and pw2 == 1 and pw3 == 1 and HF.alpha(0) == 0,
    pw .. " " .. pw2 .. " " .. pw3 .. " " .. HF.alpha(0))
check("WAKES: no errors", tickErrors() == nil, tickErrors())

-- ===========================================================================
section("POINTER")
-- ===========================================================================
local belt, dash, watch
local function pointerWorld()
    boot(1000000)
    belt = piece("belt"); belt._drawn = true
    ENV.ZeD.Belt._huds[0] = belt
    watch = piece("watch"); W.watch = watch
    tick()
    advance(12000)   -- faded
end
local function moveOnto(el) W.mx = W.mx + 7; if el then el.overFlag = true end end

pointerWorld()
moveOnto(belt); tick()
advance(450, 50)
check("POINTER: 450 ms on the belt's place does not wake", HF.alpha(0) == 0 and HF.why(0) == nil)
advance(50, 50)
check("POINTER: 500 ms does", (HF.why(0)) == "rest")
advance(1000)
check("POINTER: ... and the HUD is back", HF.alpha(0) == 1)
-- parked: it fades again and stays faded until the pointer moves
advance(20000, 250)
local parkedFaded = HF.alpha(0) == 0
W.mx = W.mx + 10; tick()
advance(100)
local notAtOnce = HF.alpha(0) == 0 and (HF.why(0)) == "rest"
local _, at1 = HF.why(0)
advance(450, 50)
local _, at2 = HF.why(0)
check("POINTER: a parked pointer wakes it once; after a move, again after another rest", parkedFaded and notAtOnce and at2 ~= at1,
    tostring(parkedFaded) .. " " .. tostring(notAtOnce))
-- a pointer passing over never counts
pointerWorld()
moveOnto(belt); tick()
advance(300, 50)
belt.overFlag = false; W.mx = W.mx + 50
advance(2000, 50)
check("POINTER: passing over does not wake", HF.why(0) == nil)
-- moving across the belt's place, never stopping, never wakes it, however long it is there (a rest is the pointer
-- still); once it stops, half a second later it does
pointerWorld()
moveOnto(belt); tick()
for _ = 1, 125 do W.mx = W.mx + 15; advance(16, 16) end   -- 2 s, 15 px a frame
local movingQuiet = HF.why(0) == nil and HF.alpha(0) == 0
advance(450, 50)
local stoppedEarly = HF.why(0) == nil
advance(50, 50)
check("POINTER: moving across the belt's place for 2 s does not wake; stopped, 500 ms later it does (not at 450)",
    movingQuiet and stoppedEarly and (HF.why(0)) == "rest", tostring(movingQuiet) .. " " .. tostring(stoppedEarly) .. " " .. tostring(HF.why(0)))
pointerWorld()
moveOnto(belt); tick()
for _ = 1, 20 do W.mx = W.mx + 6; advance(100, 100) end   -- slowly: 6 px every 100 ms for 2 s
check("POINTER: moving slowly across it (6 px every 100 ms for 2 s) does not wake", HF.why(0) == nil, tostring(HF.why(0)))
pointerWorld()
moveOnto(belt); tick()
local bx, by, flip = W.mx, W.my, false
for _ = 1, 12 do   -- a hand's tremble: 2 px back and forth every 50 ms
    flip = not flip
    W.mx, W.my = bx + (flip and 2 or 0), by + (flip and 0 or 2)
    advance(50, 50)
end
check("POINTER: a tremble of a few pixels is still a rest (600 ms: it wakes)", (HF.why(0)) == "rest", tostring(HF.why(0)))
-- aiming, the right button, a left button without a drag: no; a drag: yes
pointerWorld(); W.aiming = true
moveOnto(belt); advance(1500, 50)
check("POINTER: resting while aiming does not wake", HF.why(0) == nil)
pointerWorld(); W.btn[1] = true
moveOnto(belt); advance(1500, 50)
check("POINTER: resting with the right button down does not wake", HF.why(0) == nil)
pointerWorld(); W.btn[0] = true
moveOnto(belt); advance(1500, 50)
check("POINTER: resting with the left button down (no drag) does not wake", HF.why(0) == nil)
pointerWorld(); W.btn[0] = true; ENV.ISMouseDrag.dragging = { "item" }
moveOnto(belt); advance(600, 50)
check("POINTER: dragging an item onto the belt's place wakes", (HF.why(0)) == "rest")
-- faded, only the belt's place counts; shown, a rest on any piece counts
pointerWorld()
moveOnto(watch); advance(2000, 50)
check("POINTER: faded, a rest on the watch's place does not wake", HF.why(0) == nil)
HF.wake(0, "test"); advance(3000)
W.mx = W.mx + 10; advance(600, 50)
check("POINTER: shown, a rest on the watch counts", (HF.why(0)) == "rest")
pointerWorld()
dash = piece("dash"); W.dash[0] = dash
moveOnto(dash); advance(600, 50)
check("POINTER: the driver's dash counts as the belt's place", (HF.why(0)) == "rest")
pointerWorld()
belt._drawn = false
moveOnto(belt); advance(1000, 50)
check("POINTER: a belt not drawn is no place to rest", HF.why(0) == nil)
-- a rest wake works while the belt takes no clicks; the belt takes them once it is half up
pointerWorld()
moveOnto(belt); tick()
advance(500, 50)
local restWoke = (HF.why(0)) == "rest"
local restDead = HF.live(0) == false and belt.javaObject.consume == false
advance(500, 50)
check("POINTER: a rest wakes the faded belt; it lets clicks through to the world until half up, then takes them",
    restWoke and restDead and HF.live(0) == true and belt.javaObject.consume == true,
    tostring(restWoke) .. " " .. tostring(restDead) .. " " .. tostring(belt.javaObject.consume))
-- presses
pointerWorld()
belt.overFlag = true
press(0)
check("POINTER: faded, a press where the belt sits does not wake (it reaches the world)", HF.why(0) == nil)
HF.wake(0, "test"); advance(100)
belt.overFlag = false; watch.overFlag = true
press(0)
check("POINTER: 100 ms after a wake from faded (still all but invisible), a press on a piece is not a use", (HF.why(0)) == "test")
advance(500)
press(0)
check("POINTER: shown, a press on a piece is a use", (HF.why(0)) == "click")
-- the pointer flag
pointerWorld()
local j = belt.javaObject
local wj = watch.javaObject
check("POINTER: faded, the belt and the watch let the pointer through", j.consume == false and wj.consume == false)
local sets = j.consumeSets
advance(2000)
check("POINTER: ... set only when it changes", j.consumeSets == sets, j.consumeSets .. " vs " .. sets)
HF.wake(0, "moodle"); W.now = W.now + 16; tick()
check("POINTER: 16 ms after a wake from faded: not live, and the belt and the watch still let the pointer through",
    HF.live(0) == false and j.consume == false and wj.consume == false, tostring(HF.alpha(0)) .. " " .. tostring(j.consume))
advance(470, 10)
check("POINTER: ... still at 486 ms (the alpha under half)", HF.live(0) == false and j.consume == false, HF.alpha(0))
advance(20, 10)
check("POINTER: woken and back to half, they take it again", HF.live(0) == true and j.consume == true and wj.consume == true, HF.alpha(0))
ENV.ZeD.ErrorBox._note = piece("note"); ENV.ZeD.MessagesWindow.dashNote = piece("dnote"); ENV.ZeD.SplitSpeed._instance = piece("ss")
ENV.ZeD.ErrorBox._marker = piece("marker"); ENV.ZeD.Moodles._layers[0] = piece("moodles")
advance(12000)
check("POINTER: the notice, the marker, the dash's note, the time strip and the moodles let it through too",
    ENV.ZeD.ErrorBox._note.javaObject.consume == false and ENV.ZeD.ErrorBox._marker.javaObject.consume == false
    and ENV.ZeD.MessagesWindow.dashNote.javaObject.consume == false and ENV.ZeD.SplitSpeed._instance.javaObject.consume == false
    and ENV.ZeD.Moodles._layers[0].javaObject.consume == false)
W.opt = 1; tick()
check("POINTER: Off, every piece takes the pointer", j.consume == true and ENV.ZeD.Moodles._layers[0].javaObject.consume == true)
check("POINTER: no errors", tickErrors() == nil, tickErrors())

-- ===========================================================================
section("LEFT ALONE")
-- ===========================================================================
boot(1000000)
belt = piece("belt"); belt._drawn = true
ENV.ZeD.Belt._huds[0] = belt
tick()
local keyHandlers = rawget(ENV.Events, "OnKeyPressed")
check("LEFT ALONE: the module listens to no key", keyHandlers == nil or #keyHandlers.fns == 0)
W.players[0].moving = true
for _ = 1, 50 do
    W.mx = W.mx + 13   -- (the pointer moves over the world, never over a piece)
    advance(100)
end
press(0)
fire("OnKeyPressed", 30)
advance(6000)
check("LEFT ALONE: walking, the pointer over the world, a left click on empty world: gone at 11 s", HF.alpha(0) == 0 and HF.why(0) == nil,
    tostring(HF.why(0)) .. " " .. HF.alpha(0))

-- ===========================================================================
section("PROXY")
-- ===========================================================================
local function drawAll(el)
    local jo = el.javaObject
    jo:DrawTexture("t", 1, 2, 1)                                  -- 4
    jo:DrawTextureScaled("t", 1, 2, 3, 4, 0.8)                    -- 6
    jo:DrawTextureColor("t", 1, 2, 1, 1, 1, 0.6)                  -- 7
    jo:DrawTextUntrimmed("f", "s", 1, 2, 1, 1, 1, 1)              -- 8
    jo:DrawText("f", "s", 1, 2, 1, 1, 1, 1, 0.4)                  -- 9
    jo:DrawLine(nil, 1, 2, 3, 4, 1, 1, 1, 1, 1)                   -- 10
    jo:DrawTextureScaledColor(nil, 1, 2, 3, 4, 5, 6, 7, 8, 9, 1, 0.9)        -- 12
    jo:DrawSubTextureRGBA("t", 1, 2, 3, 4, 5, 6, 7, 8, 1, 1, 1, 0.7)       -- 13
    jo:DrawPolygon("t", 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 1, 1, 1, 0.5)       -- 15 (the table branch)
    jo:DrawItemIcon("item", 1, 2, 1, 4, 4)
    jo:DrawTextureAngle("t", 1, 2, 90)
    return jo:getX()
end
local WANT = { 0.5, 0.4, 0.3, 0.5, 0.2, 0.5, 0.45, 0.35, 0.25 }
local function scaledRight(calls, a)
    if #calls ~= 11 then return false, "calls " .. #calls end
    for i = 1, 9 do
        local c = calls[i]
        if not near(c[c.n + 1], WANT[i] * a * 2, 1e-9) then return false, c[1] .. " " .. tostring(c[c.n + 1]) end
    end
    local icon, ang = calls[10], calls[11]
    if not (near(icon[5], a) and icon[7] == 4) then return false, "icon " .. tostring(icon[5]) end
    if ang[5] ~= 90 then return false, "angle " .. tostring(ang[5]) end
    return true
end
boot(1000000); tick()
local real = fakeReal()
local el = { javaObject = real, playerNum = 0 }
HF.debugIdle(0, 10500)
local gotX
local r1, r2 = HF.run(el, 0, function() gotX = drawAll(el); return "drew", 2 end)
local okS, why = scaledRight(real.calls, 0.5)
check("PROXY: at half, each argument count has its last (the alpha) halved; the icon's fourth; the angle as it is", okS, why)
check("PROXY: other calls pass through", gotX == 0)
check("PROXY: run hands back what the draw returned", r1 == "drew" and r2 == 2)
check("PROXY: the element is back after the draw", el.javaObject == real and rawget(el, "_hfOn") == nil)
local allOne = true
for _, px in ipairs(el._hfPxs or {}) do if px._a ~= 1 then allOne = false end end
check("PROXY: every stand-in is back at 1", allOne and #(el._hfPxs or {}) == 1)
real.calls = {}
HF.debugIdle(0, 12000)
HF.run(el, 0, function() drawAll(el) end)
check("PROXY: at 0 nothing is drawn (the angle neither)", #real.calls == 0, #real.calls)
-- a draw that throws
HF.debugIdle(0, 10500)
local okT, errT = pcall(HF.run, el, 0, function() el.javaObject:DrawTexture("t", 0, 0, 1); error("boom") end)
check("PROXY: a draw that throws: the error comes back up", okT == false and has(tostring(errT), "boom"), tostring(errT))
check("PROXY: ... as it was, with no place of HudFade's put in front (Lua 5.1: level 0)",
    type(errT) == "string" and not has(errT, "ZeD_HudFade.lua") and has(errT, "hud_fade_sim.lua:"), tostring(errT))
allOne = true
for _, px in ipairs(el._hfPxs or {}) do if px._a ~= 1 then allOne = false end end
check("PROXY: ... the element is back and the stand-in at 1", el.javaObject == real and allOne and rawget(el, "_hfOn") == nil)
-- Kahlua's way: pcall hands back the message and then the stack trace, and error's second argument is a trace. The
-- module's pcall and error stood in for so: the trace of the draw that failed must reach error, so the console shows
-- the line that failed and not HudFade's.
do
    local seenTrace = "none"
    local realPcall, realError = pcall, error
    ENV.pcall = function(f, ...)
        local r = { realPcall(f, ...) }
        if r[1] == false then return false, r[2], "TRACE-OF-THE-DRAW", "exception" end
        return unpack(r, 1, table.maxn(r))
    end
    ENV.error = function(m, lvl) seenTrace = lvl; realError(m, 0) end
    HF.debugIdle(0, 10500)
    local okK, errK = realPcall(HF.run, el, 0, function() error("boom") end)
    local r1K, r2K, r3K = HF.run(el, 0, function() return 1, nil, 3 end)
    ENV.pcall, ENV.error = nil, nil
    check("PROXY: Kahlua's way: a draw that throws passes its own stack trace on to error", okK == false and has(tostring(errK), "boom")
        and seenTrace == "TRACE-OF-THE-DRAW", tostring(seenTrace))
    check("PROXY: ... and a draw that returns hands back all it returned (a nil in the middle too)", r1K == 1 and r2K == nil and r3K == 3)
    check("PROXY: ... the element is back after the error", el.javaObject == real and rawget(el, "_hfOn") == nil)
end
-- full alpha: as it is
HF.wake(0, "test"); advance(1500)
local seenJ
HF.run(el, 0, function() seenJ = el.javaObject end)
check("PROXY: shown, the draw runs on the element's own object", seenJ == real)
-- twice over: once
HF.debugIdle(0, 10500)
real.calls = {}
HF.run(el, 0, function() HF.run(el, 0, function() el.javaObject:DrawTexture("t", 0, 0, 1) end) end)
check("PROXY: a run inside a run fades once", #real.calls == 1 and near(real.calls[1][5], 0.5), real.calls[1] and real.calls[1][5])
-- a stand-in left on the element: the real one goes back
el.javaObject = el._hfPxs[1]
HF.run(el, 0, noop)
check("PROXY: a stand-in left over is replaced by the real object", el.javaObject == real)
-- the belt's own fade state that kept our stand-in
HF.run(el, 0, function() el._fade = { on = true, real = el.javaObject } end)
check("PROXY: the belt's B.fadeTo state does not keep our stand-in past the frame", el._fade.on == false)
-- cover and realOf
local real2 = fakeReal()
local coverPx
HF.run(el, 0, function()
    el.javaObject = real2
    HF.cover(el)
    coverPx = el.javaObject
    el.javaObject:DrawTexture("t", 0, 0, 1)
end)
check("PROXY: cover stands in for an object put in place mid-draw", #real2.calls == 1 and near(real2.calls[1][5], 0.5))
check("PROXY: ... and the element ends with its own object", el.javaObject == real)
check("PROXY: realOf sees through a stand-in", HF.realOf(coverPx) == real2 and HF.realOf(real) == real and HF.realOf(nil) == nil)
HF.cover(el)
check("PROXY: cover outside a draw does nothing", el.javaObject == real)
-- no Java object: as it is
local bare = {}
local ranBare = false
HF.run(bare, 0, function() ranBare = true end)
check("PROXY: a panel with no Java object draws as it is", ranBare and bare._hfPxs == nil)

-- wrapAll: the classes as the game has them, made before the module loads; wrapped once however often it runs
local function drawClass(log)
    return function(self) log[#log + 1] = self; self.javaObject:DrawTexture("t", 0, 0, 1) end
end
local wlog = {}
boot(1000000, function(env)
    env.ZeD_BeltHUD = { prerender = drawClass(wlog) }
    env.ZeD_Watch = { prerender = drawClass(wlog) }
    env.ZeD_Dashboard = { prerender = drawClass(wlog), render = drawClass(wlog) }
    env.ZeD_MoodleLayer = { prerender = drawClass(wlog),
        _drawNotesOnce = function(self, on) on.javaObject:DrawTexture("n", 0, 0, 1); return true end }
    env.ZeD_ErrorNotice = { prerender = drawClass(wlog) }
    env.ZeD_ErrorMarker = { prerender = drawClass(wlog) }
    env.ZeD_DashNote = { prerender = drawClass(wlog) }
    env.ZeD_SplitSpeed = { prerender = drawClass(wlog) }
    env.ZeD_HintStripHUD = { prerender = drawClass(wlog), render = drawClass(wlog) }
end)
W.players[1] = player()
tick()
local origBelt = HF._origs["ZeD_BeltHUD.prerender"]
local n2 = HF.wrapAll()
fire("OnGameStart")
check("PROXY: wrapAll wrapped all twelve at load", n2 == 12, n2)
check("PROXY: ... and again changes nothing", HF._origs["ZeD_BeltHUD.prerender"] == origBelt
    and rawget(ENV.ZeD_BeltHUD, "prerender") == HF._wrapped["ZeD_BeltHUD.prerender"])
check("PROXY: the hint strip's prerender and render are among them",
    rawget(ENV.ZeD_HintStripHUD, "prerender") == HF._wrapped["ZeD_HintStripHUD.prerender"]
    and rawget(ENV.ZeD_HintStripHUD, "render") == HF._wrapped["ZeD_HintStripHUD.render"])
local function inst(cls, pn) return setmetatable({ javaObject = fakeReal(), playerNum = pn }, { __index = cls }) end
HF.debugIdle(0, 10500)
local b0 = inst(ENV.ZeD_BeltHUD, 0)
b0:prerender()
check("PROXY: a wrapped belt draws once, faded", #wlog == 1 and #b0.javaObject.calls == 1 and near(b0.javaObject.calls[1][5], 0.5))
local hs1 = inst(ENV.ZeD_HintStripHUD, 1)
hs1:prerender(); hs1:render()
check("PROXY: the hint strip follows its own player (player 2 shown)", hs1.javaObject.calls[1][5] == 1 and hs1.javaObject.calls[2][5] == 1)
HF.debugIdle(1, 12000)
hs1.javaObject.calls = {}
hs1:prerender(); hs1:render()
check("PROXY: ... and fades with it (player 2 gone: nothing drawn)", #hs1.javaObject.calls == 0)
check("PROXY: ... the strip's prerender still ran (it sizes itself at 0)", wlog[#wlog] == hs1)
local w3 = inst(ENV.ZeD_Watch, 3)
w3:prerender()
check("PROXY: the watch is the first player's whatever its playerNum", near(w3.javaObject.calls[1][5], 0.5))
local ml = inst(ENV.ZeD_MoodleLayer, 0)
local on = { javaObject = fakeReal() }
local drew = ml:_drawNotesOnce(on)
check("PROXY: the moodle notes fade on their note layer and still answer", drew == true and near(on.javaObject.calls[1][5], 0.5)
    and #ml.javaObject.calls == 0)

-- ===========================================================================
-- The piece files on stubs. Their panels draw through their Java element as the game's ISUIElement does, so HF's
-- stand-in sees every draw; the element writes each Draw call down with its arguments (the alpha last).
-- ===========================================================================
local stub
stub = setmetatable({}, { __index = function() return stub end, __call = function() return stub end })

-- a Java element that moves too (the belt's split reads and sets x and y); each call also notes the part drawing
local function realEl(tag)
    local r = { calls = {}, consume = true, consumeSets = 0, _x = 0, _y = 0, tag = tag }
    function r:getX() return self._x end
    function r:getY() return self._y end
    function r:setX(v) self._x = v end
    function r:setY(v) self._y = v end
    function r:setConsumeMouseEvents(v) self.consume = v; self.consumeSets = self.consumeSets + 1 end
    return setmetatable(r, { __index = function(t, k)
        if type(k) ~= "string" or k:sub(1, 4) ~= "Draw" then return nil end
        return function(self, ...) self.calls[#self.calls + 1] = { k, n = select("#", ...), part = W.part, ... } end
    end })
end
-- the last argument (the alpha) of each call, in order
local function alphas(calls, part)
    local out = {}
    for _, c in ipairs(calls) do
        if part == nil or c.part == part then out[#out + 1] = c[c.n + 1] end
    end
    return out
end
-- every b is a times its a (nil where an alpha is not a number)
local function scaledBy(as, bs, k)
    if #as ~= #bs or #as == 0 then return false, #as .. " vs " .. #bs end
    for i = 1, #as do
        if type(as[i]) == "number" and not near(bs[i], as[i] * k, 1e-9) then return false, i .. ": " .. tostring(as[i]) .. " -> " .. tostring(bs[i]) end
    end
    return true
end

-- ZeD_Panel as the game's ISUIElement: x, y, width and height; draws through self.javaObject (drawRect's alpha is its
-- fifth argument and goes last, as ISUIElement passes it on; any draw not named here writes DrawTexture(name, 0, 0, 1))
local function joPanel()
    local P = {}
    P.__index = P
    setmetatable(P, { __index = function(_, k)
        if type(k) == "string" and k:sub(1, 4) == "draw" then
            return function(self) local j = self.javaObject; if j then j:DrawTexture(k, 0, 0, 1) end end
        end
        return nil
    end })
    function P:derive() local c = {}; c.__index = c; return setmetatable(c, { __index = self }) end
    function P:new(x, y, w, h)
        return setmetatable({ x = x or 0, y = y or 0, width = w or 0, height = h or 0, _vis = true, javaObject = realEl("real") }, P)
    end
    function P:getX() return self.x end
    function P:getY() return self.y end
    function P:setX(v) self.x = v end
    function P:setY(v) self.y = v end
    function P:getWidth() return self.width end
    function P:getHeight() return self.height end
    function P:setWidth(v) self.width = v end
    function P:setHeight(v) self.height = v end
    function P:getAbsoluteX() return self.x end
    function P:getAbsoluteY() return self.y end
    function P:getMouseX() return W.mx - self.x end
    function P:getMouseY() return W.my - self.y end
    function P:isMouseOver() return self.overFlag == true end
    function P:getIsVisible() return self._vis ~= false end
    function P:isVisible() return self._vis ~= false end
    function P:isReallyVisible() return self._vis ~= false end
    function P:setVisible(v) self._vis = v end
    function P:initialise() end
    function P:instantiate() end
    function P:addToUIManager() end
    function P:removeFromUIManager() end
    function P:bringToTop() end
    function P:backMost() end
    function P:setAlwaysOnTop() end
    function P:setCapture() end
    function P:drawRect(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
    function P:drawRectBorder(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
    function P:drawText(s, x, y, r, g, b, a, f) self.javaObject:DrawText(f, s, x, y, r, g, b, a) end
    function P:drawTexture(t, x, y, a, r, g, b) self.javaObject:DrawTextureColor(t, x, y, r, g, b, a) end
    function P:drawTextureScaled(t, x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(t, x, y, w, h, r, g, b, a) end
    function P:drawTextureScaledAspect(t, x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledAspect(t, x, y, w, h, r, g, b, a) end
    return P
end

-- a library table: the functions given, any other name a function that does nothing
local function quiet(fixed)
    return setmetatable(fixed or {}, { __index = function(t, k)
        local f = function() end
        rawset(t, k, f)
        return f
    end })
end
-- a palette: the fields given, every other a color of its own
local function palette(fixed)
    local id = 0
    return setmetatable(fixed, { __index = function(t, k)
        id = id + 1
        local c = { r = id / 1000, g = 0.5, b = 0.25, a = 1, name = k }
        rawset(t, k, c)
        return c
    end })
end
local function javaList(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end,
             getItemByIndex = function(_, i) return t[i + 1] end }
end
-- a piece file run in the sim's world (ENV), as the game loads it
local function loadPiece(path, name)
    local src = readFile(path)
    if not src then return false, "missing " .. path end
    local fn, err = loadstring(src, "@" .. name)
    if not fn then return false, err end
    setfenv(fn, ENV)
    return pcall(fn)
end

-- ===========================================================================
section("BELT")
-- ===========================================================================
-- The real ZeD_Belt.lua on belt_mods_sim's stubs (its boot, cut down to what a frame asks), its prerender wrapped by
-- the real wrapAll.
local Item = {}
Item.__index = Item
local function item(t) t.name = t.name or "item"; return setmetatable(t, Item) end
function Item:getTex() return { name = "tex:" .. self.name } end
function Item:getConditionMax() return self.condMax or 0 end
function Item:getCondition() return self.cond or 0 end
function Item:canBeActivated() return false end
function Item:isActivated() return false end
function Item:getDisplayName() return self.name end
function Item:getFluidContainer() return nil end
function Item:getID() return self.id or 1 end
function Item:getUsedDelta() return 0 end
function Item:getFullType() return "Base." .. self.name end
function Item:getAttachmentType() return nil end

local function beltSetup(env, mods)
    W.mods, W.hints, W.errors, W.part = mods or {}, {}, {}, nil
    local Z0 = env.ZeD
    local p = W.players[0]
    p.worn = {}
    function p:getPrimaryHandItem() return self.pri end
    function p:getSecondaryHandItem() return self.sec end
    function p:getVehicle() return nil end
    function p:getWornItems() return javaList(self.worn) end
    function p:isEquipped(it) return it == self.pri or it == self.sec end
    function p:isHandItem(it) return it == self.pri or it == self.sec end
    function p:getDescriptor() error("no descriptor in the sim") end
    function p:getInventory() return { getItems = function() return javaList({}) end } end
    function p:setJoypadIgnoreAimUntilCentered() end
    p.pri = item({ name = "Axe", class = "HandWeapon", cond = 2, condMax = 10 })
    W.hotbar = { chr = p, attachedItems = { [1] = item({ name = "Knife", class = "HandWeapon", cond = 6, condMax = 10 }) },
        availableSlot = { { slotType = "SmallBeltLeft", name = "Belt L", def = { attachments = {} } },
                          { slotType = "SmallBeltRight", name = "Belt R", def = { attachments = {} } },
                          { slotType = "Back", name = "Back", def = { attachments = {} } } } }
    env.ZeD_Panel = joPanel()
    env.getTextOrNull = function() return nil end
    env.getCore = function()
        return { getKey = function(_, name) local n = tonumber(string.match(name, "(%d+)$")); return n and (n + 1) or 0 end,
                 getGameMode = function() return "Sandbox" end }
    end
    env.Keyboard = { getKeyName = function(code) return tostring(code - 1) end }
    env.getPlayerScreenLeft, env.getPlayerScreenTop = function() return 0 end, function() return 0 end
    env.getPlayerScreenWidth, env.getPlayerScreenHeight = function() return 1920 end, function() return 1080 end
    env.Texture = { getSharedTexture = function() return nil end }
    env.getTexture = function() return nil end
    env.instanceof = function(o, cls) return type(o) == "table" and o.class == cls end
    env.getActivatedMods = function()
        local ids = {}
        for id in pairs(W.mods) do ids[#ids + 1] = id end
        table.sort(ids)
        return javaList(ids)
    end
    env.getPlayerHotbar = function() return W.hotbar end
    env.isClient = function() return false end
    env.getSoundManager = function() return { playUISound = function() end } end
    env.setJoypadFocus = noop
    env.Joypad = { AButton = 1, BButton = 2, XButton = 3, YButton = 4 }
    env.UIManager = { getSpeedControls = function() return { getCurrentGameSpeed = function() return 1 end } end }
    env.ISToolTipInv = { new = function() return quiet({}) end }
    env.AutoHideHotbar = { attach = noop, detach = noop, keepShown = noop, opt = function() return false end,
                           getVisibility = function() return 1 end }
    Z0._trGen = 0
    Z0.trDefaults = noop
    Z0.textCase = function(s) return s end
    Z0.logOnce = function(k, m) W.errors[#W.errors + 1] = tostring(k) .. ": " .. tostring(m) end
    Z0.Safe = { on = function(n) return W.safe[n] == true end, guard = function(self, fn) return fn(self) end, register = noop }
    Z0.Settings.lite = function() return false end
    Z0.Settings.beltStyleOption = { getValue = function() return 1 end }
    Z0.Settings.ammoBoxOn = function() return false end
    Z0.Watch.beltWatch = function() return nil end
    Z0.WatchMini = { size = function() return 44, 46 end }
    Z0.Messages = { count = function() return 0 end, unread = function() return 0 end, open = noop }
    Z0.ErrorBox.rowWanted = function() return true end   -- (the Messages notice's place on the row)
    Z0.T = palette({ scale = 1, art = 1, borderW = 1, hair = 1, fontF1 = "F1", fontF2 = "F2", fontF5 = "F5", fillBarH = 8,
                     px = function(n) return n end, line = function(n) return n end })
    Z0.TM = { getFontHeight = function() return 10 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end }
    Z0.Atoms = quiet({
        fillBarCompactH = function() return 8 end,
        STATUS_SEGS = 5, FILL_SEGS = 10,
        statusSegsLit = function(f) if (f or 0) <= 0 then return 0 end; if f >= 1 then return 5 end; return math.max(1, math.ceil(f * 5 - 1e-6)) end,
        fillSegsLit = function(f, n) n = n or 10; if (f or 0) <= 0 then return 0 end; if f >= 1 then return n end; return math.floor(f * n + 1e-6) end,
        statusColor = function() return Z0.T.positive end,
        requestHint = function(_, key) W.hints[#W.hints + 1] = key end,
    })
    Z0.Molecules = quiet()
    Z0.Focus = { mark = function() return false end, isShowing = function() return false end, style = function() return "wash" end,
                 drawOverlay = noop }
end

local BELT_SRC = Z .. "ZeD_Belt.lua"
local function beltWorld(mods)
    boot(1000000, function(env) beltSetup(env, mods) end)
    if not HF then return nil end
    local ok, err = loadPiece(BELT_SRC, "ZeD_Belt.lua")
    check("BELT: ZeD_Belt.lua loads on the stubs", ok, err)
    if not ok then return nil end
    for id in pairs(mods or {}) do
        local ok2, err2 = loadPiece(Z .. "ModSupport/" .. id .. ".lua", id .. ".lua")
        check("BELT: ModSupport/" .. id .. ".lua loads", ok2, err2)
    end
    fire("OnGameStart")   -- (HF.reset first, which wraps; then the belt installs)
    return ENV.ZeD.Belt.getHUD(0)
end
local function beltFrame(hud)
    W.hints = {}
    hud.javaObject.calls = {}
    hud:prerender()
    return hud.javaObject.calls
end
local function slotBox(hud)
    for _, b in ipairs(hud._boxes or {}) do if b.kind == "slot" and b.i == 1 then return b end end
    return nil
end

local hudB = beltWorld()
if hudB then
    local BB = ENV.ZeD.Belt
    check("BELT: its prerender is HF's wrap", rawget(ENV.ZeD_BeltHUD, "prerender") == HF._wrapped["ZeD_BeltHUD.prerender"])
    W.mx, W.my = -500, -500
    tick()
    local full = alphas(beltFrame(hudB))
    local nScreen = { BB.noticeScreen(0) }
    check("BELT: shown, the belt draws on its element", #full > 10 and hudB._drawn == true, #full)
    check("BELT: ... with the Messages notice's place on the row", nScreen[1] ~= nil)
    HF.debugIdle(0, 10500)
    local half = alphas(beltFrame(hudB))
    local okH, whyH = scaledBy(full, half, 0.5)
    check("BELT: at half, the same draws at half their alpha", okH, whyH)
    HF.debugIdle(0, 11500)
    local gone = beltFrame(hudB)
    check("BELT: faded, nothing drawn", #gone == 0, #gone)
    check("BELT: ... and still laid out: _drawn stays true", hudB._drawn == true)
    local fScreen = { BB.noticeScreen(0) }
    check("BELT: ... B.noticeScreen(0) unchanged (the notice keeps its place on the row)",
        fScreen[1] == nScreen[1] and fScreen[2] == nScreen[2] and fScreen[3] == nScreen[3])
    check("BELT: ... the element is its own again after the frame", hudB.javaObject ~= nil and rawget(hudB.javaObject, "_hfReal") == nil)
    -- the pointer on slot 1
    local sb = slotBox(hudB)
    check("BELT: slot 1 is on the row", sb ~= nil)
    if sb then
        local lx, ly = sb.x + 3, sb.y + 3
        W.mx, W.my = hudB.x + lx, hudB.y + ly
        beltFrame(hudB)
        check("BELT: faded, no hover hint over a slot", #W.hints == 0, table.concat(W.hints, ","))
        check("BELT: faded, a press on a slot returns false (it reaches the world)", hudB:onMouseDown(lx, ly) == false)
        check("BELT: ... no press armed", hudB._press == nil and hudB._out == nil)
        check("BELT: ... the right button too", hudB:onRightMouseDown(lx, ly) == false and hudB:onRightMouseUp(lx, ly) == false)
        hudB._press = { b = sb, x = 0, y = 0 }
        check("BELT: ... a release returns false and drops a press left armed", hudB:onMouseUp(lx, ly) == false and hudB._press == nil)
        check("BELT: ... B.takeDrop takes nothing", BB.takeDrop(0, { item({ name = "Pipe" }) }) == false)
        HF.debugIdle(0, 0)
        beltFrame(hudB)
        check("BELT: shown, the hover hint over a slot (the check can fail)", #W.hints > 0)
        local took = hudB:onMouseDown(lx, ly)
        check("BELT: shown, a press on a slot is the belt's", took == true and hudB._press ~= nil)
        hudB._press, hudB._out = nil, nil
        -- a wake from faded (a moodle in a fight): the belt is still all but invisible, so a click there is the world's
        HF.debugIdle(0, 11500)
        HF.wake(0, "moodle")
        W.now = W.now + 16
        local early = hudB:onMouseDown(lx, ly)
        local earlyArmed = hudB._press ~= nil or hudB._out ~= nil
        hudB._press, hudB._out = nil, nil
        check("BELT: 16 ms after a wake from faded, a press on a slot returns false (it reaches the world)", early == false and not earlyArmed)
        W.now = W.now + 520
        local later = hudB:onMouseDown(lx, ly)
        check("BELT: ... and is the belt's once it is back to half", later == true and hudB._press ~= nil)
        hudB._press, hudB._out = nil, nil
        W.mx, W.my = -500, -500
    end
    -- another mod's fade (Minimal Sidebar's B.addAlpha) multiplies with the HUD's: the strap at 0.5 under a HUD at 0.5
    local origStrap = ENV.ZeD_BeltHUD._drawStrap
    ENV.ZeD_BeltHUD._drawStrap = function(self, ...) W.part = "strap"; origStrap(self, ...); W.part = nil end
    HF.debugIdle(0, 0)
    local strapFull = alphas(beltFrame(hudB), "strap")
    BB.addAlpha("hud_fade_sim", { alpha = function(_, kind) if kind == "strap" then return 0.5 end return nil end })
    local strapMod = alphas(beltFrame(hudB), "strap")
    HF.debugIdle(0, 10500)
    local strapBoth = alphas(beltFrame(hudB), "strap")
    local okM1, whyM1 = scaledBy(strapFull, strapMod, 0.5)
    local okM2, whyM2 = scaledBy(strapFull, strapBoth, 0.25)
    check("BELT: a mod's fade alone: the strap at half", okM1, whyM1)
    check("BELT: a mod's fade under a HUD at half: the strap at a quarter (they multiply)", okM2, whyM2)
    check("BELT: ... the element is its own after the frame (neither stand-in left)", rawget(hudB.javaObject, "_hfReal") == nil
        and rawget(hudB.javaObject, "_fadeReal") == nil)
    BB._alphas = {}
    ENV.ZeD_BeltHUD._drawStrap = origStrap
    -- the proof: with HF.alpha forced to 1 the faded frame draws
    HF.debugIdle(0, 11500)
    local alphaWas = HF.alpha
    HF.alpha = function() return 1 end
    check("BELT: with HF.alpha forced to 1 the faded frame draws (the check can fail)", #beltFrame(hudB) > 0)
    HF.alpha = alphaWas
    check("BELT: no errors", #W.errors == 0 and tickErrors() == nil, W.errors[1] or tickErrors())
end

-- Auto-Hide Hotbar: the mod's stand-in on the belt for its frame; the slots through it, the hands on the real element
-- at home (S.split looks through HF's stand-in to the mod's)
hudB = beltWorld({ AutoHideHotbar = true })
if hudB then
    W.mx, W.my = -500, -500
    tick()
    local real = hudB.javaObject
    beltFrame(hudB)
    local ahb = realEl("ahb")
    ahb._ahbReal = real
    local function ahbFrame()
        real.calls, ahb.calls = {}, {}
        hudB.javaObject, hudB._ahbBusy = ahb, true
        hudB:prerender()
        local back = hudB.javaObject
        hudB.javaObject, hudB._ahbBusy = real, nil
        return alphas(ahb.calls), alphas(real.calls), back
    end
    HF.debugIdle(0, 0)
    local slidFull, homeFull = ahbFrame()
    check("AHB: shown, the slots through the mod's stand-in and the rest on the real element", #slidFull > 0 and #homeFull > 0,
        #slidFull .. "/" .. #homeFull)
    HF.debugIdle(0, 10500)
    local slidHalf, homeHalf, back = ahbFrame()
    local okS, whyS = scaledBy(slidFull, slidHalf, 0.5)
    local okR, whyR = scaledBy(homeFull, homeHalf, 0.5)
    check("AHB: at half, the slots through the mod's stand-in at half", okS, whyS)
    check("AHB: at half, the hands at home on the real element, at half too (drawPart's cover)", okR, whyR)
    check("AHB: ... the mod's stand-in is on the belt again after the frame, for the mod to put back", back == ahb)
    HF.debugIdle(0, 11500)
    local slid0, home0 = ahbFrame()
    check("AHB: faded, nothing drawn on either", #slid0 == 0 and #home0 == 0, #slid0 .. "/" .. #home0)
    local S = ENV.ZeD.ModSupport and ENV.ZeD.ModSupport.AutoHideHotbar
    local hfOver = { _hfReal = ahb, _a = 0.5 }
    hudB._ahbBusy = true
    hudB.javaObject = hfOver
    check("AHB: S.split looks through HF's stand-in to the real element", S and S.split(hudB) == real)
    hudB.javaObject, hudB._ahbBusy = real, nil
end

-- ===========================================================================
section("MOODLES")
-- ===========================================================================
-- The real ZeD_Moodles.lua on hud_perf_sim's stubs: the game's column on the right, one column of moodles.
local MNAMES = { "ENDURANCE", "TIRED", "HUNGRY", "PANIC", "SICK", "BORED", "UNHAPPY", "BLEEDING", "WET", "HAS_A_COLD",
    "ANGRY", "STRESS", "THIRST", "INJURED", "PAIN", "HEAVY_LOAD", "DRUNK", "DEAD", "ZOMBIE", "HYPERTHERMIA",
    "HYPOTHERMIA", "WINDCHILL", "CANT_SPRINT", "UNCOMFORTABLE", "NOXIOUS_SMELL", "FOOD_EATEN" }
local function moodleSetup(env)
    W.LV, W.errors = {}, {}
    local MT = {}
    for i, n in ipairs(MNAMES) do MT[n] = { __name = n, hashCode = function() return i * 7919 end } end
    env.MoodleType = MT
    local function colour(c) return { getR = function() return c end, getG = function() return c end, getB = function() return c end } end
    local core = { getOptionMoodleSize = function() return 2 end, getOptionFontSizeReal = function() return 1 end,
        getGoodHighlitedColor = function() return colour(0.8) end, getBadHighlitedColor = function() return colour(0.2) end }
    env.getCore = function() return core end
    local md = {
        getMoodleLevel = function(_, t) return W.LV[t.__name] or 0 end,
        getGoodBadNeutral = function(_, t) return 2 end,
        getMoodleDisplayString = function(_, t) return t.__name .. " name" end,
        getMoodleDescriptionString = function(_, t) return t.__name .. " is described here" end,
    }
    local p = W.players[0]
    function p:getMoodles() return md end
    function p:getPlayerNum() return 0 end
    W.mui = { x = 1900, y = 120, w = 48, h = 400, vis = true }
    local m = W.mui
    function m:getX() return self.x end
    function m:getY() return self.y end
    function m:setX(v) self.x = v end
    function m:setY(v) self.y = v end
    function m:getWidth() return self.w end
    function m:getHeight() return self.h end
    function m:isVisible() return self.vis end
    env.UIManager = { getMoodleUI = function() return W.mui end, getMillisSinceLastRender = function() return 16 end }
    env.getPlayerScreenTop, env.getPlayerScreenLeft = function() return 0 end, function() return 0 end
    env.getPlayerScreenWidth, env.getPlayerScreenHeight = function() return 1920 end, function() return 1080 end
    env.ISUIHandler = { allUIVisible = true }
    env.getTexture = function(path) return { __name = path, getWidth = function() return 32 end } end
    env.ZeD_Panel = joPanel()
    local Z0 = env.ZeD
    Z0.Safe = { on = function() return false end, register = noop }
    Z0.logOnce = function(k, e) W.errors[#W.errors + 1] = tostring(k) .. ": " .. tostring(e) end
    Z0.Settings.moodlePlaceOption = { getValue = function() return 1 end }   -- (right)
    Z0.Settings.moodleNoticesOn = function() return true end
    Z0.Belt.getHUD = function() return nil end
    W.watch = { _belt = false, getIsVisible = function() return false end, getHeight = function() return 100 end, getY = function() return 10 end }
    Z0.Bubbles = { TRAIL_LEN = 3, cloudBody = noop, cloudShadow = noop, drawTrail = noop, syncColours = noop }
    Z0.Px = { k = function() return 1 end, canvas = function(o, x, y, k) return { x = o.x + x, y = o.y + y, k = k } end }
    Z0.Atoms = { wrapText = function(s) return { s } end, drawStatusDot = noop }
    Z0.TM = { getFontHeight = function(_, f) return 10 end }
    Z0.Scale = { root = function() return 1 end }
    Z0.T = palette({ px = function(v) return v end, fontF1 = 1, fontF2 = 2, fontF4 = 4, fontF5 = 5, buttonH = 20, scale = 1 })
end
boot(1000000, moodleSetup)
local okMd, errMd = loadPiece(Z .. "ZeD_Moodles.lua", "ZeD_Moodles.lua")
check("MOODLES: ZeD_Moodles.lua loads on the stubs", okMd, errMd)
if okMd then
    W.LV.HUNGRY = 1
    fire("OnGameStart")
    local M = ENV.ZeD.Moodles
    local L = M.getLayer(0)
    check("MOODLES: the layer is made and its prerender is HF's wrap", L ~= nil
        and rawget(ENV.ZeD_MoodleLayer, "prerender") == HF._wrapped["ZeD_MoodleLayer.prerender"])
    local function mFrame(ms)
        W.now = W.now + (ms or 0)
        L.javaObject.calls = {}
        tick()                       -- (HF.tick, then the layer's placement: both on OnPreUIDraw)
        L:prerender()
        if L._note then L._note:render() end
        return L.javaObject.calls
    end
    mFrame(0)
    mFrame(100)
    check("MOODLES: the first read is quiet (the moodles already on do not wake)", HF.why(0) == nil, HF.why(0))
    check("MOODLES: shown, the game's own column draws them (no copy)", L._fadeCopy == false and W.mui.y > -5000 and L._cols == 1)
    for _ = 1, 120 do mFrame(100) end
    check("MOODLES: left alone, faded", HF.alpha(0) == 0)
    local calls0 = mFrame(100)
    check("MOODLES: faded, the game's column is parked and ZeD's copy stands in", L._fadeCopy == true and W.mui.y == -10000)
    check("MOODLES: ... and the copy draws nothing at 0", #calls0 == 0, #calls0)
    W.LV.THIRST = 1
    mFrame(100)
    check("MOODLES: a moodle coming on wakes the HUD", (HF.why(0)) == "moodle")
    local _, at1 = HF.why(0)
    local up = {}
    for _ = 1, 4 do up[#up + 1] = #mFrame(100) end
    check("MOODLES: ... fading in, ZeD's copy draws", L._fadeCopy == true and up[2] > 0 and W.mui.y == -10000, table.concat(up, ","))
    for _ = 1, 10 do mFrame(100) end
    check("MOODLES: ... up again: the game's column is back where the stack goes", L._fadeCopy == false and HF.alpha(0) == 1
        and W.mui.y > -5000 and W.mui.x < 1920)
    W.LV.HUNGRY = 2
    mFrame(100)
    local _, at2 = HF.why(0)
    check("MOODLES: a level change wakes it again", (HF.why(0)) == "moodle" and at2 ~= at1)
    for _ = 1, 120 do mFrame(100) end
    local _, at3 = HF.why(0)
    W.LV.THIRST = 0
    mFrame(100)
    local _, at4 = HF.why(0)
    check("MOODLES: a moodle going away does not wake", at4 == at3 and HF.alpha(0) == 0)
    -- half: the copy at half its alpha
    HF.debugIdle(0, 10500)
    local halfCalls = mFrame(0)
    local allHalf = #halfCalls > 0
    for _, c in ipairs(halfCalls) do
        local a = c[c.n + 1]
        if type(a) == "number" and a > 0.5 + 1e-9 then allHalf = false end
    end
    check("MOODLES: at half, the copy draws, no alpha above half", allHalf and L._fadeCopy == true, #halfCalls)
    -- the pointer on a moodle: faded, no hover and the move is not taken
    HF.debugIdle(0, 11500)
    mFrame(0)
    L.overFlag = true
    W.mx, W.my = L.x + 5, L.y + 5
    check("MOODLES: faded, no moodle under the pointer and the move is not taken", L:_hoverIndex() == nil and L:onMouseMove(1, 1) == false)
    HF.debugIdle(0, 0)
    mFrame(0)
    check("MOODLES: shown, the moodle under the pointer (the check can fail)", L:_hoverIndex() ~= nil and L:onMouseMove(1, 1) == true)
    L.overFlag = false
    check("MOODLES: no errors", #W.errors == 0 and tickErrors() == nil, W.errors[1] or tickErrors())
end

-- ===========================================================================
section("DASH")
-- ===========================================================================
-- The real ZeD_Dashboard.lua and its art files on dash_odo_sim's stubs: faded, the odometer still counts.
local SHARED = ROOT .. "42/media/lua/shared/"
local CLIENT_DIR = ROOT .. "42/media/lua/client/"
local Car = {}
Car.__index = Car
function Car:isEngineRunning() return self.running or false end
function Car:isEngineStarted() return self.running or false end
function Car:getEngineState() return self.running and "Running" or "Idle" end
function Car:isKeysInIgnition() return self.keysIn or false end
function Car:isHotwired() return false end
function Car:getCurrentSpeedKmHour() return self.kmh or 0 end
function Car:getEngineSpeed() return self.running and 2000 or 0 end
function Car:getTransmissionNumberLetter() return "3" end
function Car:getBatteryCharge() return 0.8 end
function Car:getHeadlightsOn() return false end
function Car:getHeadlightCanEmmitLight() return false end
function Car:isRegulator() return false end
function Car:getRegulatorSpeed() return 0 end
function Car:hasLightbar() return false end
function Car:getId() return 7 end
function Car:getScriptName() return "Base.PickUpTruck" end
function Car:getScript() return { getCarModelName = function() return "Base.PickUpTruck" end, getName = function() return "Base.PickUpTruck" end } end
function Car:getMaxPassengers() return 2 end
function Car:isDriver() return true end
function Car:getModData() return self.md end
function Car:transmitModData() end
function Car:getPartById(id)
    if id == "GasTank" then return { getCondition = function() return 100 end, getItemType = function() return nil end,
        isContainer = function() return true end, getContainerContentAmount = function() return 60 end,
        getContainerCapacity = function() return 100 end } end
    if id == "Engine" or id == "Battery" then return { getCondition = function() return 90 end, getItemType = function() return nil end,
        getModData = function() return {} end, isContainer = function() return false end } end
    return nil
end
local dashCar
local function dashSetup(env)
    W.errors = {}
    local Z0 = env.ZeD
    env.getText = function(k) return k end
    env.getTextOrNull = function() return nil end
    env.getGameSpeed = function() return 1 end
    env.getGameTime = function() return { getHour = function() return 10 end, getMinutes = function() return 8 end } end
    env.getPlayerScreenLeft, env.getPlayerScreenTop = function() return 0 end, function() return 0 end
    env.getPlayerScreenWidth, env.getPlayerScreenHeight = function() return 1920 end, function() return 1080 end
    env.getCell = function() return nil end
    env.getCore = function() return { getOptionTemperatureDisplayCelsius = function() return true end,
        getOptionClock24Hour = function() return true end, getOptionMeasurementFormat = function() return "Imperial" end } end
    env.isClient = function() return false end
    env.instanceof = function() return true end
    env.SandboxVars = {}
    env.UIFont = {}
    env.Texture = { getSharedTexture = function(path) return { path = path, isReady = function() return true end } end }
    env.ZeD_Panel = joPanel()
    -- (the game's strings are wide; a wide char is one "?" here, as in dash_odo_sim)
    env.string = setmetatable({ char = function(...)
        local out = {}
        for i = 1, select("#", ...) do local c = select(i, ...); out[i] = c > 255 and "?" or string.char(c) end
        return table.concat(out)
    end }, { __index = string })
    local p = W.players[0]
    function p:getVehicle() return dashCar end
    function p:getPlayerNum() return 0 end
    function p:isLocalPlayer() return true end
    function p:getInventory() return { haveThisKeyId = function() return true end } end
    local defaults = {}
    Z0._trGen = 0
    Z0.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
    Z0.tr = function(key) return defaults[key] or key end
    Z0.upper, Z0.textCase = string.upper, function(s) return s end
    Z0.logOnce = function(k, e) W.errors[#W.errors + 1] = tostring(k) .. ": " .. tostring(e) end
    Z0.Safe = { on = function() return false end, register = noop }
    Z0.Settings.dashSimple = function() return false end
    Z0.Settings.dashLampsOn = function() return false end
    Z0.RadioOps = { read = function() return nil end }
    Z0.Input.Detector.getMode = function() return "mouse" end
    Z0.T = palette({ scale = 1, fontF1 = "F1", fontF2 = "F2", fontF4 = "F4", fillBarH = 8, buttonH = 20, px = function(n) return n end })
    Z0.TM = { getFontHeight = function() return 10 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end }
    Z0.Atoms = quiet({ mouseIn = function() return false end })
    Z0.Molecules = quiet({ buttonW = function(s) return #tostring(s) * 6 + 20 end })
    Z0.Surface = quiet()
    Z0.Focus = { mark = function() return false end }
    Z0.PadGlyphs = { stripH = function() return 0 end, drawStrip = noop, set = function() return nil end }
    Z0.ServerPart = { send = function() return true end, on = noop }
    local loaded = {}
    local REAL = { ["ZeD/DashPx"] = CLIENT_DIR, ["ZeD/ZeD_PixelParts"] = CLIENT_DIR, ["ZeD/PixelFonts"] = CLIENT_DIR,
                   ["ZeD/ZeD_Plate"] = CLIENT_DIR, ["ZeD/ZeD_DashProto"] = SHARED }
    env.require = function(name)
        local dir = REAL[name]
        if dir and not loaded[name] then
            loaded[name] = true
            ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
            local fn = assert(loadfile(dir .. name .. ".lua"))
            setfenv(fn, env)
            fn()
        end
    end
end
boot(1000000, dashSetup)
local okDs, errDs = loadPiece(Z .. "ZeD_Dashboard.lua", "ZeD_Dashboard.lua")
check("DASH: ZeD_Dashboard.lua and its art files load on the stubs", okDs, errDs)
if okDs then
    HF.wrapAll()
    local D = ENV.ZeD.Dashboard
    check("DASH: its prerender and render are HF's wraps", rawget(ENV.ZeD_Dashboard, "prerender") == HF._wrapped["ZeD_Dashboard.prerender"]
        and rawget(ENV.ZeD_Dashboard, "render") == HF._wrapped["ZeD_Dashboard.render"])
    dashCar = setmetatable({ keysIn = true, running = true, kmh = 0, md = {} }, Car)
    local inst = ENV.ZeD_Dashboard:new(0)
    D._instance, D._instances = inst, { [0] = inst }
    local function dFrame(ms)
        W.now = W.now + (ms or 100)
        if inst:isVisible() then inst:prerender() end
    end
    dFrame(0)
    local seeded = dashCar.md.ZeD_odo
    check("DASH: the car's mileage is read", type(seeded) == "number")
    HF.debugIdle(0, 20000)
    inst.javaObject.calls = {}
    dashCar.kmh = 100
    for _ = 1, 400 do dFrame(250) end                  -- 100 s at 100 km/h
    local want = 100 * 0.6214 * 100 / 3600
    local odo = inst._st and inst._st.odo
    check("DASH: faded for 100 s at 100 km/h, it still counts 1.726 miles", type(odo) == "number" and type(seeded) == "number"
        and near(odo - seeded, want, 0.01), tostring(odo) .. " - " .. tostring(seeded))
    check("DASH: ... and drew nothing", HF.alpha(0) == 0 and #inst.javaObject.calls == 0, #inst.javaObject.calls)
    HF.debugIdle(0, 0)
    dFrame(100)
    check("DASH: shown, it draws (the check can fail)", #inst.javaObject.calls > 0)
    -- the pointer: a knob and a key under it
    inst._hit = { { enabled = true, id = "vol", x = 0, y = 0, w = 20, h = 20 } }
    W.mx, W.my = inst.x + 5, inst.y + 5
    HF.debugIdle(0, 11500)
    check("DASH: faded, a press, a right press and the wheel return false (they reach the world)",
        inst:onMouseDown(5, 5) == false and inst:onRightMouseDown(5, 5) == false and inst:onMouseWheel(1) == false)
    check("DASH: ... and the faded wheel wakes nothing", HF.why(0) ~= "knob" and HF.alpha(0) == 0, tostring(HF.why(0)))
    HF.debugIdle(0, 0)
    check("DASH: shown, the wheel on the knob is the dash's (the check can fail)", inst:onMouseWheel(1) == true)
    -- a turn of the knob is a use (a rest on the dash, then the wheel with the pointer still): its time starts over
    HF._st[0].why = nil
    W.mx, W.my = inst.x + 200, inst.y + 200
    HF.debugIdle(0, 9500)
    local offKnob = inst:onMouseWheel(1)
    check("DASH: the wheel off the knobs is not the dash's and wakes nothing", offKnob == false and HF.why(0) == nil, tostring(HF.why(0)))
    W.mx, W.my = inst.x + 5, inst.y + 5
    HF.debugIdle(0, 9500)
    local turned = inst:onMouseWheel(1)
    local whyK = HF.why(0)
    W.now = W.now + 1500   -- 11 s since the last use before the turn: gone without the wake
    check("DASH: a turn of the radio knob is a use: it wakes (why knob) and the dash is still up and live 1.5 s on",
        turned == true and whyK == "knob" and HF.alpha(0) == 1 and HF.live(0) == true, tostring(whyK) .. " " .. HF.alpha(0))
    W.now = W.now + 9500
    check("DASH: ... and left alone after the turn it fades (gone 11 s on)", HF.alpha(0) == 0, HF.alpha(0))
    W.mx, W.my = 300, 300
    check("DASH: no errors", #W.errors == 0, W.errors[1])
end

-- ===========================================================================
section("WATCH")
-- ===========================================================================
-- The real ZeD_Watch.lua on alt_tab_gaps_sim's stubs: faded, it still parks the game's speed controls.
local wsc
local function watchSetup(env)
    env.ZeD_Panel = { derive = function() return {} end }
    env.ZeD.HudFade = {}   -- (made before the stub library below, or the module's own table would be a stub)
    setmetatable(env.ZeD, { __index = function() return stub end })
    env.ZeD.Safe.register = noop
    env.isClient = function() return false end
    wsc = { vis = true, y = 20 }
    function wsc:isVisible() return self.vis end
    function wsc:setVisible(v) self.vis = v end
    function wsc:getY() return self.y end
    function wsc:setY(v) self.y = v end
    function wsc:getCurrentGameSpeed() return 1 end
    env.UIManager = { getClock = function() return nil end, getSpeedControls = function() return wsc end }
end
boot(1000000, watchSetup)
local okW, errW = loadPiece(Z .. "ZeD_Watch.lua", "ZeD_Watch.lua")
check("WATCH: ZeD_Watch.lua loads on the stubs", okW, errW)
if okW then
    HF.wrapAll()
    check("WATCH: its prerender is HF's wrap", rawget(ENV.ZeD_Watch, "prerender") == HF._wrapped["ZeD_Watch.prerender"])
    local wReal = realEl("watch")
    local wInst = setmetatable({ playerNum = 0, javaObject = wReal }, { __index = function() return stub end })
    HF.debugIdle(0, 11500)
    pcall(ENV.ZeD_Watch.prerender, wInst)   -- (it errors later, past the parking, on the stubs: that is fine)
    check("WATCH: faded, the speed controls are still parked at -4000", wsc.y == -4000, wsc.y)
    check("WATCH: ... the watch's element is its own after the frame (even one that threw)", rawget(wInst, "javaObject") == wReal
        and rawget(wInst, "_hfOn") == nil)
    wInst._hit = { { x = 0, y = 0, w = 10, h = 10, id = "speed" } }
    check("WATCH: faded, a press on a control returns false (it reaches the world)", ENV.ZeD_Watch.onMouseDown(wInst, 5, 5) == false)
    HF.debugIdle(0, 0)
    check("WATCH: shown, a press on a control is the watch's (the check can fail)", ENV.ZeD_Watch.onMouseDown(wInst, 5, 5) == true)
end

-- ===========================================================================
section("ACTION BAR")
-- ===========================================================================
-- The real ZeD_ActionBar.lua: the bar takes the HUD's alpha by its own (_drawA); the speech and the notes stay.
local abSay, abBar
local function abSetup(env)
    env.ISBaseTimedAction = { create = noop, perform = noop, stop = noop }
    env.ZeD_Panel = joPanel()
    env.ISUIElement = { drawRect = noop }
    env.getPlayerScreenLeft, env.getPlayerScreenWidth = function() return 0 end, function() return 1920 end
    local p = W.players[0]
    function p:isAsleep() return false end
    local Z0 = env.ZeD
    Z0.trDefault, Z0.trDefaults = noop, noop
    Z0.Safe = { on = function() return false end, register = noop }
    Z0.Px = { k = function() return 1 end, canvas = function() return {} end }
    Z0.colorSync = noop
    Z0.T = palette({ px = function(v) return v end })
    Z0.Bubbles = { poll = noop, syncColours = noop, layoutNotes = noop,
        current = function() if abSay then return abSay, 1 end return nil end,
        notes = function() return nil end,
        layout = function(L, bar) abBar = bar; L.x0, L.y0, L.x1, L.y1 = -10, -10, 10, 10 end }
end
boot(1000000, abSetup)
local okA, errA = loadPiece(Z .. "ZeD_ActionBar.lua", "ZeD_ActionBar.lua")
check("ACTION BAR: ZeD_ActionBar.lua loads on the stubs", okA, errA)
if okA then
    HF.wrapAll()
    local AB = ENV.ZeD.ActionBar
    local job = { phase = "run", label = "READING", frac = 0.5 }
    AB.state = function() return job end
    AB.mode = function() return "simple" end
    AB.k = function() return 1 end
    AB.headScreen = function() return 500, 300 end
    AB.sizeSimple = function() return 40, 8 end
    AB.verboseWidth = function() return 40 end
    check("ACTION BAR: not one of HF's wraps (the speech on the same layer stays)", HF._wrapped["ZeD_ActionBarLayer.prerender"] == nil)
    local layer = ENV.ZeD_ActionBarLayer:new(0)
    abSay = "Hello"
    layer:prerender()
    check("ACTION BAR: shown, the bar at its own alpha", layer._drawSt == job and layer._drawA == 1 and abBar == "simple")
    HF.debugIdle(0, 10500)
    layer:prerender()
    check("ACTION BAR: at half, the bar at half (_drawA)", layer._drawSt == job and near(layer._drawA, 0.5, 1e-6), layer._drawA)
    HF.debugIdle(0, 11500)
    layer:prerender()
    check("ACTION BAR: faded, no bar and it leaves the layout", layer._drawSt == nil and abBar == nil)
    check("ACTION BAR: ... the speech stays", layer._drawSp == "Hello")
    abSay = nil
    layer:prerender()
    check("ACTION BAR: faded with nothing said: nothing at all", layer._drawSt == nil and layer._drawSp == nil)
    local alphaWas = HF.alpha
    HF.alpha = function() return 1 end
    layer:prerender()
    check("ACTION BAR: with HF.alpha forced to 1 the faded bar is back (the check can fail)", layer._drawSt == job)
    HF.alpha = alphaWas
end

-- ===========================================================================
section("HINT STRIP")
-- ===========================================================================
-- The real ZeD_HintStrip.lua: faded, it draws nothing, and its prerender still sizes and places it.
local function hsSetup(env)
    env.ZeD_Panel = joPanel()
    env.getPlayerScreenLeft, env.getPlayerScreenTop = function() return 0 end, function() return 0 end
    env.getPlayerScreenWidth, env.getPlayerScreenHeight = function() return 1920 end, function() return 1080 end
    local Z0 = env.ZeD
    Z0.T = palette({ px = function(v) return v end })
    Z0.Safe = { on = function() return false end }
    Z0.PadGlyphs = { stripW = function() return 120 end, stripH = function() return 20 end,
        drawStrip = function(panel, x, y, w) panel:drawRect(x, y, w, 20, 1, 0.5, 0.5, 0.5); panel:drawText("A", x, y, 1, 1, 1, 1, "F2") end }
    Z0.Atoms = { frame = function(panel, x, y, w, h) panel:drawRectBorder(x, y, w, h, 1, 0, 0, 0) end }
    Z0.Belt.getHUD = function() return nil end
    Z0.Moodles.rect = function() return nil end
end
boot(1000000, hsSetup)
local okHs, errHs = loadPiece(Z .. "ZeD_HintStrip.lua", "ZeD_HintStrip.lua")
check("HINT STRIP: ZeD_HintStrip.lua loads on the stubs", okHs, errHs)
if okHs then
    HF.wrapAll()
    local H = ENV.ZeD.HintStrip
    H.prompts = function() return { { glyph = "A", label = "Open door" } } end
    H.teach = function() return nil end
    local hs = ENV.ZeD_HintStripHUD:new(0)
    hs:prerender(); hs:render()
    local nShown = #hs.javaObject.calls
    check("HINT STRIP: shown, it draws", nShown > 0 and hs.width > 0)
    HF.debugIdle(0, 11500)
    hs.javaObject.calls = {}
    hs.width, hs.height, hs.x, hs.y = 0, 0, 0, 0
    hs:prerender(); hs:render()
    check("HINT STRIP: faded, nothing drawn", #hs.javaObject.calls == 0, #hs.javaObject.calls)
    check("HINT STRIP: ... its prerender still sized and placed it", hs.width > 0 and hs.height == 20 and hs.y > 0 and hs._p ~= nil)
    check("HINT STRIP: ... its pointer handlers still give every press away", hs:onMouseDown() == false and hs:onMouseMove() == false)
end

-- ===========================================================================
section("SEE-THROUGH")
-- ===========================================================================
boot(1000000); tick()
check("SEE-THROUGH: 100 to start", HF.alpha(0) == 1 and ENV.ZeD.Settings.hudSee() == 100, HF.alpha(0))
local reads = {}
for i = 1, 7 do W.see = i; tick(); reads[i] = HF.alpha(0) end
local readsRight = true
for i, v in ipairs({ 1, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4 }) do if not near(reads[i], v) then readsRight = false end end
check("SEE-THROUGH: the seven steps, 100 to 40", readsRight, table.concat(reads, " "))
check("SEE-THROUGH: at 40 the HUD takes clicks", HF.live(0) == true)
W.see = 5; tick()
HF.wake(0, "test"); advance(9900)
check("SEE-THROUGH: at 60, all there at 9.9 s", near(HF.alpha(0), 0.6), HF.alpha(0))
advance(600)
check("SEE-THROUGH: ... halfway through the fade it is half of that, and takes clicks", near(HF.alpha(0), 0.3, 0.02) and HF.live(0) == true, HF.alpha(0))
advance(100)
check("SEE-THROUGH: ... past halfway it lets go, as a solid one does", HF.live(0) == false, HF.alpha(0))
advance(400)
check("SEE-THROUGH: ... and is gone at 11 s", HF.alpha(0) == 0, HF.alpha(0))
local wasA = HF.alpha(0)
HF.wake(0, "test")
check("SEE-THROUGH: a wake does not jump", HF.alpha(0) == wasA, HF.alpha(0))
advance(1000)
check("SEE-THROUGH: ... and comes back to 60, no further", near(HF.alpha(0), 0.6), HF.alpha(0))
W.opt = 1; tick(); advance(60000, 1000)
check("SEE-THROUGH: with the fade Off it stays at 60, and takes clicks", near(HF.alpha(0), 0.6) and HF.live(0) == true, HF.alpha(0))
OPTS.hudSee.element = { selected = 7 }; tick()
check("SEE-THROUGH: the options screen's pick shows at once", near(HF.alpha(0), 0.4), HF.alpha(0))
OPTS.hudSee.element = nil; W.see = 1; tick()
check("SEE-THROUGH: back at 100 it is solid", HF.alpha(0) == 1)
-- the draws
boot(1000000); W.see = 5; tick()
local realS = fakeReal()
local elS = { javaObject = realS, playerNum = 0 }
HF.run(elS, 0, function() drawAll(elS) end)
local okSee, whySee = scaledRight(realS.calls, 0.6)
check("SEE-THROUGH: at 60 every draw is at 60, words and pictures", okSee, whySee)
check("SEE-THROUGH: ... and the element is its own again", elS.javaObject == realS and rawget(elS, "_hfOn") == nil)
-- wrong or missing: solid
for _, bad in ipairs({ { "missing" }, { "throws", function() error("x") end }, { "a word", function() return "x" end }, { "over", function() return 250 end } }) do
    boot(1000000); ENV.ZeD.Settings.hudSee = bad[2]; tick()
    check("SEE-THROUGH: a setting that is " .. bad[1] .. " reads as solid", HF.alpha(0) == 1, HF.alpha(0))
end
boot(1000000); ENV.ZeD.Settings.hudSee = function() return 3 end; tick()
check("SEE-THROUGH: never under 40", near(HF.alpha(0), 0.4), HF.alpha(0))
check("SEE-THROUGH: no errors", tickErrors() == nil, tickErrors())
boot(1000000); W.see = 9; tick()
check("SEE-THROUGH: a saved step that is not there reads as solid", HF.alpha(0) == 1, HF.alpha(0))

-- ===========================================================================
section("WIRED")
-- ===========================================================================
local OG = readFile(Z .. "ZeD_MainMenuOptionGroups.lua") or ""
local EN = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""
local CX = readFile(ROOT .. "ZeDUI/i18n/UI_ZeD.context.md") or ""
boot(1000000)
local c = OPTS and OPTS.hudFade
check("WIRED: Settings.lua makes addComboBox(\"hudFade\") with its name and help", has(SETTINGS, 'opts:addComboBox("hudFade"')
    and c ~= nil and c.name == "UI_ZeD_Settings_HudFade" and c.tip == "UI_ZeD_Settings_HudFadeTip")
check("WIRED: four items, the second (10 seconds) the default", c ~= nil and #c.items == 4 and c.items[2].def == true
    and not c.items[1].def and not c.items[3].def and not c.items[4].def
    and c.items[1].label == "UI_Off" and c.items[2].label == "UI_ZeD_Settings_HudFade10"
    and c.items[3].label == "UI_ZeD_Settings_HudFade30" and c.items[4].label == "UI_ZeD_Settings_HudFade60")
check("WIRED: the option is ZeD.Settings.hudFadeOption", c ~= nil and ENV.ZeD.Settings.hudFadeOption == c)
check("WIRED: the nameKeys entry (its name, help, Default: and the Defaults button)", has(SETTINGS, 'hudFade = "UI_ZeD_Settings_HudFade",'))
check("WIRED: not an addition (no preset or additions table names it)", select(2, string.gsub(SETTINGS, '"hudFade"', "")) == 1)
-- (the presets name an addition by its bare key, smartAttach = OFF: the additions' block, from setUpAdditions to its
-- PRESETS, must not name hudFade in any form)
local addA = string.find(SETTINGS, "local function setUpAdditions()", 1, true)
local addB = addA and string.find(SETTINGS, "ZeD.Settings.ADDITION_PRESETS = PRESETS", addA, true)
local addBlk = (addA and addB) and string.sub(SETTINGS, addA, addB) or ""
check("WIRED: ... IDS and PRESETS found (the check can fail)", has(addBlk, "local IDS = {") and has(addBlk, "local PRESETS = {")
    and has(addBlk, "smartAttach = OFF"))
check("WIRED: ... and neither names hudFade, as \"hudFade\" or as hudFade =", not string.find(addBlk, "hudFade", 1, true))
local hudAt = string.find(OG, '"UI_ZeD_Options_ZedHud"', 1, true)
local ctlAt = string.find(OG, '{ "UI_ZeD_Options_ZedControls"', 1, true)
local rowAt = string.find(OG, '{ "hudFade", "radio" }', 1, true)
check("WIRED: the radio row is in the HUD group, after Watch", hudAt and rowAt and ctlAt and rowAt > hudAt and rowAt < ctlAt
    and rowAt > string.find(OG, '{ "watchPlace", "radio", fullOnly = true }', 1, true))
check("WIRED: in Lite too (no fullOnly)", not has(OG, '{ "hudFade", "radio", fullOnly'))
local keys = { "UI_ZeD_Settings_HudFade", "UI_ZeD_Settings_HudFadeTip", "UI_ZeD_Settings_HudFade10", "UI_ZeD_Settings_HudFade30",
               "UI_ZeD_Settings_HudFade60" }
local missing = {}
for _, k in ipairs(keys) do
    if not has(EN, '"' .. k .. '": "') then missing[#missing + 1] = "EN " .. k end
    if not has(CX, "| `" .. k .. "` | `") then missing[#missing + 1] = "context " .. k end
end
check("WIRED: the five English keys and their context rows", #missing == 0, table.concat(missing, ", "))
local tip = string.match(EN, '"UI_ZeD_Settings_HudFadeTip": "([^"]*)"') or ""
check("WIRED: the help names the hints and says an open inventory keeps them up", has(tip, "the hints") and has(tip, "an open inventory keeps them up"))
check("WIRED: the help: no Oxford comma, no middle dot", not has(tip, ", and the") and not has(tip, ", or ") and not string.find(tip, "\194\183"))
check("WIRED: the help fits the band (about 300 characters)", #tip <= 310, #tip)
check("WIRED: the words of the choices", has(EN, '"UI_ZeD_Settings_HudFade10": "10 seconds"') and has(EN, '"UI_ZeD_Settings_HudFade60": "1 minute"')
    and has(EN, '"UI_ZeD_Settings_HudFade": "Fade when left alone"'))
-- See-through (punch 326)
local cs = OPTS and OPTS.hudSee
check("WIRED: see-through: its option, named with HUD for the game's Mods page, 100 to 40, 100 the default", cs ~= nil
    and cs.name == "UI_ZeD_Settings_SeeThrough (UI_ZeD_Options_ZedHud)" and cs.tip == "UI_ZeD_Settings_HudSeeTip" and #cs.items == 7
    and cs.items[1].label == "100" and cs.items[7].label == "40" and cs.items[1].def == true and not cs.items[2].def and cs.zedPlainLabel == true)
local seeAt = string.find(OG, '{ "hudSee", "scale" }', 1, true)
check("WIRED: see-through: a slider in the HUD group, before Fade when left alone", seeAt and rowAt and seeAt > hudAt and seeAt < rowAt)
check("WIRED: see-through: ZeD setup's row is plain See-through with its own help", has(SETTINGS, 'hudSee = "UI_ZeD_Settings_SeeThrough",')
    and has(SETTINGS, 'hudSee = "UI_ZeD_Settings_HudSeeTip",') and has(OG, "c.labelKey = opt.zedNameKey"))
check("WIRED: see-through: no preset or addition names it", not string.find(addBlk, "hudSee", 1, true) and select(2, string.gsub(SETTINGS, '"hudSee"', "")) == 1)
local langs, noTip = 0, {}
for _, l in ipairs({ "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP", "KO", "NL", "NO", "PL",
    "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }) do
    local s = readFile(ROOT .. "42/media/lua/shared/Translate/" .. l .. "/UI.json") or ""
    local t = string.match(s, '"UI_ZeD_Settings_HudSeeTip": "([^"]*)"') or ""
    if string.find(t, "100", 1, true) and string.find(t, "40", 1, true) and string.find(t, "HUD", 1, true) then langs = langs + 1 else noTip[#noTip + 1] = l end
end
check("WIRED: see-through: its help in 28 languages, each with 100, 40 and HUD", langs == 28, table.concat(noTip, " "))
check("WIRED: see-through: its help has a context row", has(CX, "| `UI_ZeD_Settings_HudSeeTip` | `"))
check("WIRED: ZeD_HudFade.lua has no percent sign (Kahlua)", not has(SRC, "%"))
check("WIRED: ... no next()", not string.find(SRC, "[^%w_]next%s*%("))
check("WIRED: ... ASCII only", not string.find(SRC, "[\128-\255]"))
check("WIRED: ... compiles in Lua 5.1 (under 200 locals in every function and in the main chunk)", loadstring(SRC) ~= nil)
check("WIRED: ... CRLF like the repo's Lua", has(SRC, "\r\n") and not string.find(SRC, "[^\r]\n"))
check("WIRED: ... in the client folder the game loads whole, after MouseTick", has(SRC, 'require "ZeD/ZeD_MouseTick"')
    and has(SRC, "-- ZeD-UI/42/media/lua/client/ZeD/ZeD_HudFade.lua"))
check("WIRED: the tick on OnPreUIDraw (it runs while paused), OnGameStart and OnCreatePlayer",
    #ENV.Events.OnPreUIDraw.fns == 1 and #ENV.Events.OnGameStart.fns == 1 and #ENV.Events.OnCreatePlayer.fns == 1)
check("WIRED: MouseTick's listener", #W.listeners == 1)
check("WIRED: OnGameStart wraps again (load order)", has(SRC, "function HF.reset()") and has(SRC, "Events.OnGameStart.Add(function() HF.reset() end)"))
-- loaded twice (-debug): one hook, one listener
local fn2 = loadstring(SRC, "@ZeD_HudFade.lua")
setfenv(fn2, ENV)
pcall(fn2)
check("WIRED: a second load adds no second hook", #ENV.Events.OnPreUIDraw.fns == 1)
-- the pieces this sim does not run: each has the helper and its gates (false, not nil, from a faded press)
local function srcOf(name) return string.gsub(readFile(Z .. name) or "", "\r\n", "\n") end
local GATES = {
    { "ZeD_ErrorBox.lua", "function ZeD_ErrorNotice:onMouseDown(x, y)\n    if not hudLive() then return false end",
      "function ZeD_ErrorMarker:onMouseDown(x, y)\n    if not hudLive() then return false end",
      "local over = self:isMouseOver() and hudLive()", "if self:isMouseOver() and hudLive() then local hv = T.hover; self:drawRect(0, top0" },
    { "ZeD_MessagesWindow.lua", "function ZeD_DashNote:onMouseDown(x, y)\n    if not hudLive() then return false end",
      "if self:isMouseOver() and hudLive() then local hv = T.hover" },
    { "ZeD_SplitSpeed.lua", "function ZeD_SplitSpeed:onMouseMove(dx, dy)\n    if not hudLive() then self._hover = nil; return false end",
      "function ZeD_SplitSpeed:onMouseDown(x, y)\n    -- (faded: false, not nil: Java takes a press whose handler returns nil)\n    if not hudLive() then self._down = nil; return false end",
      "function ZeD_SplitSpeed:onMouseUp(x, y)\n    if not hudLive() then self._down = nil; return false end" },
    -- (the watch and the dash run above, but not these: the pointer keeping a popped watch up, the dash's hover)
    { "ZeD_Watch.lua", "local now = getTimestampMs()\n            if (self:isMouseOver() and hudLive()) or self._dragAt",
      "self:_placePopped(des.w * k, des.h * k)\n        local now = getTimestampMs()\n        if (self:isMouseOver() and hudLive()) or self._dragAt" },
    { "ZeD_Dashboard.lua", "    local mx, my = self:getMouseX(), self:getMouseY()\n    self._over = self:isMouseOver() and hudLive(self.playerNum)",
      "-- controls last, so a focus cue sits over the art\n    self._over = self:isMouseOver() and hudLive(self.playerNum)",
      "elseif self:isMouseOver() and hudLive(self.playerNum) then",
      "if not st.lampsOn or not self:isMouseOver() or not hudLive(self.playerNum) then return end",
      "    if not st.lampsOn then return end\n    if not self:isMouseOver() or not hudLive(self.playerNum) then return end" },
    { "Overrides/ContextMenu.lua", "    self._zedSpawned = true\n    -- A menu with options really opened",
      "pcall(HF.menuOpened, self.player, _isGamepadActive(self.player))" },
}
local HELPER_ARG = { ["ZeD_Dashboard.lua"] = "pn" }   -- (the helper's argument, where it takes one)
for _, g in ipairs(GATES) do
    local s = srcOf(g[1])
    local miss = {}
    local helper = "local function hudLive(" .. (HELPER_ARG[g[1]] or "") .. ")\n    local HF = ZeD.HudFade\n"
        .. "    if type(HF) ~= \"table\" or type(HF.live) ~= \"function\" then return true end"
    if g[1] ~= "Overrides/ContextMenu.lua" and not has(s, helper) then
        miss[#miss + 1] = "the helper"
    end
    for i = 2, #g do if not has(s, g[i]) then miss[#miss + 1] = g[i] end end
    check("WIRED: " .. g[1] .. " has its fade gates", #miss == 0, table.concat(miss, " | "))
end

-- ===========================================================================
section("PROOF")
-- ===========================================================================
-- the same faded checks, with HF.alpha forced to 1: they must fail
boot(1000000); tick()
local realP = fakeReal()
local elP = { javaObject = realP, playerNum = 0 }
local function fadedChecksPass()
    HF.debugIdle(0, 10500)
    realP.calls = {}
    HF.run(elP, 0, function() drawAll(elP) end)
    local okP = scaledRight(realP.calls, 0.5)
    HF.debugIdle(0, 11500)
    return okP and HF.alpha(0) == 0
end
check("PROOF: the faded checks pass as built", fadedChecksPass())
local alphaWas = HF.alpha
HF.alpha = function() return 1 end
check("PROOF: with HF.alpha forced to 1 they fail", fadedChecksPass() == false)
HF.alpha = alphaWas

print("hud_fade_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
