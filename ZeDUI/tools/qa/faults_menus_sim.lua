-- ZeDUI/tools/qa/faults_menus_sim.lua  (Dec 22 2026, Build; QA's hunt, the faults in the menus, wheels, prompts, the
-- controller's focus and the shared parts): each fault shown on the files as they were (BASE, from git), gone in the
-- files as they are, and the ordinary case beside it the same on both. No game running; the real source on stubs.
--   LOOP     a mod that wraps ISModalDialog.new, or the world menu, on top of ZeD's: each asked once, the game's last
--   NOTCH    a wheel notch on the older lists: three rows, whatever the list's length
--   PAUSE    the mouse, then a pause, then the pad: LB turns a tab during the pause
--   COVER    a press on a window over a bar that is given no window: the covered list stays
--   WORN     the Worn and held line: one click place, where it is drawn
--   PARTS    the dropdown's own box, the text box's outline, a long stat label
--   ROW      the mouse wheel over the list menu: the row it moves to is lit
--   JUMP     the icon strip's group jumps: no empty cell
--   WHEELS   the PvP switch in split screen, the weapon in hand, the twelfth slice, the lit slice every frame
--   GUESS    Remove Battery is no danger; Drop still is
--   TALL     a question taller than the screen keeps its answers on it
--   SPLIT    the window box's menu in its player's theme, saved places per player, another player's question
--   NIL      a width asked for nil
--   SUBMENU  the game's own submenus when ZeD's menu could not be made
--   PAD      Down past the lowest worn slot, holds whose window let go, the entry stop and the way back
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_menus_sim.lua [BASE: a revision, default the one before the hunt]
-- It prints FAIL lines and a last line "faults_menus_sim: N checks, M failed"; exits 1 on a failure.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_menus_sim%.lua$", "")
local BASE = (arg and arg[1]) or "e4cc515d2"
local C = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local say = print
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        say("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local function gitShow(p)
    local h = io.popen("git " .. (ROOT ~= "" and ('-C "' .. ROOT .. '" ') or "") .. "show " .. BASE .. ":" .. p .. " 2>nul")
    local s = h and h:read("*a") or ""
    if h then h:close() end
    return (s:gsub("\r\n", "\n"))
end
local SRC = {}
local function both(p)   -- { was, now }
    if not SRC[p] then
        SRC[p] = { gitShow(p), readFile(p) }
        check("BASE " .. BASE .. " has " .. p, SRC[p][1] ~= "", "git show failed")
    end
    return SRC[p]
end
local function cut(src, head, tail, may)
    local a = src:find(head, 1, true)
    if not a then
        if not may then error("not found: " .. head, 2) end
        return ""
    end
    local _, b = src:find(tail or "\nend\n", a, true)
    return src:sub(a, b or #src)
end
local function run(src, env, name)
    local fn = assert(loadstring(src, "@" .. name))
    setfenv(fn, env)
    return fn()
end
local function env(t) return setmetatable(t or {}, { __index = _G }) end
local noop = function() end
local NOW = 1000000
local function clock() return NOW end
local COLOR = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
local function px(v) return v end
-- events that can be fired; every one the game may be asked for
local function eventsOf(e, only)
    local E = {}
    e.Events = setmetatable({}, { __index = function(t, k)
        if only and not only[k] then return nil end
        local l = {}
        E[k] = l
        local ev = { Add = function(f) l[#l + 1] = f end, Remove = function(f) for i = #l, 1, -1 do if l[i] == f then table.remove(l, i) end end end }
        rawset(t, k, ev)
        return ev
    end })
    e.LuaEventManager = { AddEvent = noop }
    e.triggerEvent = function(k, ...) for _, f in ipairs(E[k] or {}) do f(...) end end
    return function(k, ...) for _, f in ipairs(E[k] or {}) do f(...) end end
end
-- runs f on the old source and on the new: was, now
local function pair(p, f) local s = both(p); return f(s[1], false), f(s[2], true) end

-- ===========================================================================
print("-- LOOP")
-- ===========================================================================
do
    local function world(src, order)   -- order: "bonds" | "rocco" | "both" | "fresh"
        local e = env({ require = noop, print = noop })
        local fire = eventsOf(e)
        local n, safe, calls, buildOk = 0, false, {}, true
        local function dialog()
            local c = {}
            c.__index = c
            function c:derive() return setmetatable({}, { __index = self }) end
            function c.new(self, x, y, w, h, text)
                n = n + 1
                calls[#calls + 1] = "game"
                if text == "boom" then error("the game's error", 0) end
                return { game = true, cls = self }
            end
            return c
        end
        for _, k in ipairs({ "ISModalDialog", "ISModalRichText", "ISTextBox", "ISAlarmClockDialog", "ISBombTimerDialog" }) do e[k] = dialog() end
        local function build() if not buildOk then error("no prompt") end return { kind = "question" } end
        e.ZeD = { T = { px = px }, Safe = { on = function() return safe end }, Prompt = { question = build, rich = build, textBox = build, alarm = build, timer = build } }
        e.ZeD_Prompt = {}
        local MD = e.ISModalDialog
        local gameNew = MD.new
        run(src, e, "Prompts.lua")
        local function wrapped(name, keep)   -- (the usual way: what is in the slot is kept and called)
            local original = keep or MD.new
            MD.new = function(self, ...)
                n = n + 1
                calls[#calls + 1] = name
                if n > 500 then error("loop", 0) end
                return original(self, ...)
            end
        end
        if order == "rocco" or order == "both" then wrapped("rocco", gameNew); fire("OnTick") end
        if order == "bonds" or order == "both" then wrapped("bonds"); fire("OnTick") end
        if order == "fresh" then local f; wrapped("bonds"); f = MD.new; for _ = 1, 50 do MD.new = f; fire("OnTick") end end
        return {
            MD = MD, setSafe = function(v) safe = v end, fail = function() buildOk = false end,
            ask = function(cls, text)
                n, calls = 0, {}
                local ok, r = pcall(MD.new, cls or MD, 0, 0, 10, 10, text or "t", false)
                return ok, r, table.concat(calls, ">")
            end,
            note = function() n, calls = 0, {}; local ok = pcall(MD._zedOrigNew, MD, 0, 0, 10, 10, "t", false); return ok, table.concat(calls, ">") end }
    end
    local P = C .. "Overrides/Prompts.lua"
    local was, now = pair(P, function(s) return world(s, "bonds") end)
    local okA, a = was.ask()
    local okB, b = now.ask()
    check("LOOP: a question on the class itself is ZeD's, with a mod's wrapper on, on both", okA and okB and a.kind == "question" and b.kind == "question")
    was.setSafe(true); now.setSafe(true)
    local ok1, e1 = was.ask()
    check("LOOP: (was) a question in safe mode went round without end", not ok1 and e1 == "loop", e1)
    local ok2, r2, c2 = now.ask()
    check("LOOP: safe mode's question: the mod's wrapper once, then the game's", ok2 and r2.game and c2 == "bonds>game", c2)
    local okN = was.note()
    check("LOOP: (was) safe mode's own note too", not okN)
    local okM, cM = now.note()
    check("LOOP: safe mode's note is the game's own", okM and cM == "game", cM)
    was.setSafe(false); now.setSafe(false)
    local sub = now.MD:derive("Mine")
    check("LOOP: (was) a mod's own dialog made from it", not (was.ask(was.MD:derive("Mine"))))
    local ok3, r3, c3 = now.ask(sub)
    check("LOOP: a mod's own dialog is the game's, of its own class", ok3 and r3.cls == sub and c3 == "bonds>game", c3)
    now.fail()
    local ok4, r4 = now.ask()
    check("LOOP: ZeD's prompt cannot be made: the game's", ok4 and r4.game == true)
    local ok5, e5 = now.ask(sub, "boom")
    check("LOOP: an error in the game's goes on to the caller", not ok5 and e5 == "the game's error", e5)
    local ok6, _, c6 = now.ask(sub)
    check("LOOP: and nothing is left stuck", ok6 and c6 == "bonds>game", c6)
    local wb = world(both(P)[2], "both")
    wb.setSafe(true)
    local ok7, _, c7 = wb.ask()
    check("LOOP: two mods, one over the game's and one over ZeD's: both once", ok7 and c7 == "bonds>rocco>game", c7)
    local wf = world(both(P)[2], "fresh")
    wf.setSafe(true)
    local ok8, _, c8 = wf.ask()
    check("LOOP: a wrapper set again 50 times still runs once", ok8 and c8 == "bonds>game", c8)
    local wn, on = pair(P, function(s) return world(s, "none") end)
    wn.setSafe(true); on.setSafe(true)
    local _, _, cw = wn.ask()
    local _, _, co = on.ask()
    check("LOOP: no mod: the game's alone, as before", cw == "game" and co == "game", cw .. "/" .. co)

    -- the world's right-click: Neat Building before ZeD, SaucedCarts after
    local function menu(src)
        local e = env({ getMouseX = function() return 7 end, getMouseY = function() return 8 end })
        local fire = eventsOf(e)
        local safe, calls, n, eats = false, {}, 0, 0
        e.ZeD = { Safe = { on = function() return safe end } }
        local W = { createMenu = function() calls[#calls + 1] = "game"; return { hide = noop } end }
        e.ISWorldObjectContextMenu = W
        W._NB_old_createMenu = W.createMenu
        local function neat(...) calls[#calls + 1] = "neat"; return W._NB_old_createMenu(...) end
        e._eats = function() eats = eats + 1; return false end
        local from = src:find("local worldUnder, worldDepth", 1, true) and "local worldUnder, worldDepth" or "local origWorldCreateMenu = V.worldCreateMenu"
        run("local V = { worldCreateMenu = ISWorldObjectContextMenu.createMenu }\nlocal function _isGamepadActive() return false end\nlocal _dragCancelEats = _eats\nlocal function _playerScreenAnchor() end\n"
            .. cut(src, from, "\n-- INVENTORY RMB PATH"), e, "world")
        W.createMenu = neat                -- (its options are applied at the game's boot)
        fire("OnGameStart")
        local sauced = W.createMenu
        W.createMenu = function(...) n = n + 1; calls[#calls + 1] = "sauced"; if n > 500 then error("loop", 0) end return sauced(...) end
        fire("EveryOneMinute")
        return { safe = function(v) safe = v end, click = function()
            calls, n, eats = {}, 0, 0
            local ok, m = pcall(W.createMenu, 0, {}, 1, 2, false)
            return ok, m, table.concat(calls, ">"), eats
        end }
    end
    local mWas, mNow = pair(C .. "Overrides/ContextMenu.lua", menu)
    check("LOOP: (was) no right-click opened a menu after the first minute", not (mWas.click()))
    local okW, m, c, eats = mNow.click()
    check("LOOP: a right-click: each mod once, then the game's", okW and c == "sauced>neat>game", c)
    check("LOOP: ZeD's own part of it once, the menu placed at the pointer", eats == 1 and m and m._zedAnchorX == 7, eats)
    mNow.safe(true)
    local okS, _, cS = mNow.click()
    check("LOOP: the same in safe mode", okS and cS == "sauced>neat>game", cS)
end

-- ===========================================================================
print("-- NOTCH")
-- ===========================================================================
do
    local M = C .. "Molecules.lua"
    local function bar(src)
        local e = env({ ZeD = { T = { px = px } }, ZeD_ScrollbarState = {} })
        run(cut(src, "function ZeD_ScrollbarState:scrollRange()") .. cut(src, "function ZeD_ScrollbarState:lineStep()")
            .. cut(src, "function ZeD_ScrollbarState:handleMouseWheel(del)")
            .. "function ZeD_ScrollbarState:setScrollPos(p) self.scrollPos = math.max(0, math.min(1, p)) end\n", e, "bar")
        return function(rows, view, notches)   -- the rows a notch moves
            local s = setmetatable({ scrollPos = 0, height = view * 24, barSizeRatio = view / rows }, { __index = e.ZeD_ScrollbarState })
            for _ = 1, notches or 1 do s:handleMouseWheel(1) end
            return s.scrollPos * (rows - view), s
        end
    end
    local was, now = pair(M, bar)
    check("NOTCH: (was) 19 rows a notch on a 395-row list", math.floor(was(395, 15) + 0.5) == 19, was(395, 15))
    for _, rows in ipairs({ 40, 120, 395, 1200 }) do
        check("NOTCH: three rows a notch on " .. rows .. " rows", math.abs(now(rows, 15) - 3) < 0.001, now(rows, 15))
    end
    check("NOTCH: (was) a list one row over its view: 20 notches to its end", was(16, 15, 10) < 0.6)
    check("NOTCH: now one", now(16, 15) == 1, now(16, 15))
    local _, s = now(395, 15)
    s:handleMouseWheel(-1)
    check("NOTCH: a notch back goes back", math.abs(s.scrollPos) < 1e-9, s.scrollPos)
end

-- ===========================================================================
-- the controller: FocusManager and the detector on one stand-in game
-- ===========================================================================
local BTN = {}
local function pad(focusSrc, detSrc)
    local e = env({ require = noop, print = noop })
    local fire = eventsOf(e)
    local G = { speed = 1, mouse = {}, down = {}, stick = 0, fire = fire, mode = "gamepad" }
    e.getTimestampMs, e.getGameSpeed = clock, function() return G.speed end
    e.getMouseX, e.getMouseY = function() return 0 end, function() return 0 end
    e.isMouseButtonDown = function(b) return G.mouse[b] == true end
    e.isDebugEnabled = function() return false end
    e.Keyboard = {}
    local J1, J2 = { id = 0, player = 0 }, { id = 1, player = 1 }
    e.JoypadState = { players = { J1 } }
    G.J1, G.J2, G.second = J1, J2, function() e.JoypadState.players[2] = J2 end
    e.Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3, LBumper = 4, RBumper = 5 }
    local names = {}
    e.JoypadButton = setmetatable({}, { __index = function(_, k)
        names[k] = names[k] or { isDown = function(_, id) return G.down[id .. k] == true end }
        return names[k]
    end })
    e.getJoypadData = function(pn) return e.JoypadState.players[pn + 1] end
    e.getJoypadFocus = function(pn) local j = e.JoypadState.players[pn + 1]; return j and j.focus end
    e.setJoypadFocus = function(pn, f) local j = e.JoypadState.players[pn + 1]; if j then j.focus = f end end
    e.updateJoypadFocus, e.setJoypadIgnoreAimUntilCentered = noop, noop
    e.isControllerConnected, e.getControllerCount = function(i) return i < #e.JoypadState.players end, function() return #e.JoypadState.players end
    e.getControllerAxisValue = function(i, a) return (i == 0 and a == 2) and G.stick or 0 end
    e.getCell = function() return { getDrag = noop } end
    e.getSpecificPlayer = function(pn)
        return pn < #e.JoypadState.players and { getPlayerNum = function() return pn end, isDead = function() return false end, isAiming = function() return false end } or nil
    end
    local byButton = { [0] = "confirm", [1] = "cancel", [2] = "context_menu", [3] = "window_control", [4] = "window_prev", [5] = "window_next" }
    e.ZeD = { Input = { Action = { fromGamepadButton = function(b) return { byButton[b] } end } }, tr = px, uiSound = noop, windowsFor = function() return true end }
    if detSrc then run(detSrc, e, "InputModeDetector.lua")
    else e.ZeD.Input.Detector = { getMode = function() return G.mode end } end
    run(readFile(C .. "Input/SpatialNav.lua"), e, "SpatialNav.lua")
    run(focusSrc, e, "FocusManager.lua")
    G.F, G.e = e.ZeD.Input.Focus, e
    local LET = { [0] = "A", [2] = "X", [4] = "LeftBump", [5] = "RightBump" }
    -- one frame, in the game's order: the pad is read, the tick every frame gets, the play's own tick, then the drawn
    -- frame, where the game hands the press over before anything else
    function G.frame(press, w, pn)
        NOW = NOW + 16
        if press ~= nil then G.down[(pn or 0) .. LET[press]] = true end
        fire("OnTickEvenPaused")
        if G.speed > 0 then fire("OnTick") end
        if press ~= nil then G.F.dispatchJoypadDown(w, press, { player = pn or 0 }) end
        fire("OnRenderTick")
    end
    function G.up(b, pn) G.down[(pn or 0) .. LET[b]] = nil end
    function G.win(label, ring, pn)
        local w = { _zedLabel = label, playerNum = pn or 0, shown = true, windowShaded = false, _focusRing = ring, _focusIdx = 1, x = 0, y = 0 }
        function w:isReallyVisible() return self.shown end
        function w:isVisible() return self.shown end
        function w:setWindowShaded(v) self.windowShaded = v end
        for _, k in ipairs({ "getX", "getY", "getAbsoluteX", "getAbsoluteY" }) do w[k] = function() return 0 end end
        function w:getWidth() return 800 end
        function w:getHeight() return 600 end
        return w
    end
    return G
end

-- ===========================================================================
print("-- PAUSE")
-- ===========================================================================
do
    local function play(isNew)
        local i = isNew and 2 or 1
        local G = pad(both(C .. "Input/FocusManager.lua")[i], both(C .. "Input/InputModeDetector.lua")[i])
        local turned, pressed = 0, 0
        local function tab(id) return { id = id, tabId = id, x = 0, y = 0, w = 10, h = 10, onActivate = function(w) turned = turned + 1; w._activeTab = id end } end
        local w = G.win("Character", { { zone = "charTabBar", focusable = true, elements = { tab("a"), tab("b"), tab("c") }, focusedElementIdx = 1 },
            { zone = "row", focusable = true, elements = { { id = "r", x = 20, y = 0, w = 10, h = 10, onActivate = function() pressed = pressed + 1 end } }, focusedElementIdx = 1 } })
        w._activeTab, w._focusIdx = "a", 2
        G.e.ZeD_CharacterWindow = { getWindow = function() return w end, isOpen = function() return true end }
        local function press(b)   -- (down on one frame, up on a later one)
            G.frame(b, w); for _ = 1, 4 do G.frame() end
            G.up(b); G.frame(); G.frame()
        end
        G.F.registerWindow(w)
        G.down["0A"] = true; G.frame(); G.up(0); NOW = NOW + 300   -- (the pad in use)
        G.F.claimFocus(w)
        NOW = NOW + 1000
        press(4)
        local inPlay = turned
        w._focusIdx = 2
        press(0)
        local aPlay = pressed
        NOW = NOW + 1000
        G.mouse[0] = true; G.frame(); G.mouse[0] = nil; for _ = 1, 20 do G.frame() end
        local mode1 = G.e.ZeD.Input.Detector.getMode(0)
        G.speed = 0
        for _ = 1, 20 do G.frame() end
        press(4)
        w._focusIdx = 2
        press(0)
        local r = { inPlay = inPlay, aPlay = aPlay, mode1 = mode1, turned = turned - inPlay, pressed = pressed - aPlay, mode = G.e.ZeD.Input.Detector.getMode(0) }
        NOW = NOW + 1000
        G.mouse[0] = true; G.frame(); G.mouse[0] = nil; for _ = 1, 3 do G.frame() end
        r.back = G.e.ZeD.Input.Detector.getMode(0)
        return r
    end
    local was, now = play(false), play(true)
    check("PAUSE: while playing LB turns a tab and A presses, on both", was.inPlay == 1 and now.inPlay == 1 and was.aPlay == 1 and now.aPlay == 1,
        was.inPlay .. "/" .. now.inPlay .. " " .. was.aPlay .. "/" .. now.aPlay)
    check("PAUSE: a click hands the input to the mouse, on both", was.mode1 == "kbm" and now.mode1 == "kbm", tostring(was.mode1) .. "/" .. tostring(now.mode1))
    check("PAUSE: (was) LB and A did nothing for the whole pause", was.turned == 0 and was.pressed == 0 and was.mode == "kbm", was.turned .. " " .. was.pressed)
    check("PAUSE: LB turns a tab during the pause", now.turned == 1 and now.mode == "gamepad", now.turned)
    check("PAUSE: A presses during the pause", now.pressed == 1, now.pressed)
    check("PAUSE: a click made in the pause counts in the pause", was.back == "kbm" and now.back == "kbm")
end

-- ===========================================================================
print("-- COVER")
-- ===========================================================================
do
    local function bar(src)
        local down, scrolled, over = false, 0, true
        local e = env({ getTimestampMs = clock, isMouseButtonDown = function() return down end })
        e.ZeD = { T = { px = px }, Molecules = {} }
        local SB = {}
        SB.__index = SB
        function SB:new() return setmetatable({ scrollPos = 0 }, SB) end
        SB.setBarSize, SB.draw, SB.handleMouseMove, SB.handleMouseUp = noop, noop, noop, noop
        function SB:handleMouseDown() scrolled = scrolled + 1 end
        e.ZeD_ScrollbarState = SB
        run("local BAR_REPEAT_MS, BAR_STALE_MS = 300, 200\n" .. cut(src, "function ZeD.Molecules.scrollBar("), e, "scrollBar")
        local win = { pointerOn = function() return over end }
        return function(given, panel, clear)
            over, scrolled = clear, 0
            panel.getMouseX, panel.getMouseY = function() return 5 end, function() return 50 end
            local function f() NOW = NOW + 16; e.ZeD.Molecules.scrollBar(panel, given and win or nil, "k", 0, 0, 14, 200, 0, 900, noop) end
            f(); f(); down = true; f(); down = false; f()
            return scrolled
        end, win
    end
    local was, now, wWas, wNow
    local s = both(C .. "Molecules.lua")
    was, wWas = bar(s[1]); now, wNow = bar(s[2])
    check("COVER: (was) a press on the window above paged the list under it", was(false, { parent = wWas }, false) == 1)
    check("COVER: it does not", now(false, { parent = wNow }, false) == 0)
    check("COVER: two panels deep, the same", now(false, { parent = { parent = wNow } }, false) == 0)
    local own = { pointerOn = function() return false end }
    check("COVER: a bar drawn on the window itself (the console), the same", now(false, own, false) == 0)
    check("COVER: with nothing over it the bar answers", now(false, { parent = wNow }, true) == 1 and was(false, { parent = wWas }, true) == 1)
    check("COVER: a bar given its window: as before", now(true, {}, false) == 0 and was(true, {}, false) == 0 and now(true, {}, true) == 1)
    check("COVER: a panel in no window (the HUD) answers as before", now(false, {}, false) == 1)
end

-- ===========================================================================
print("-- WORN")
-- ===========================================================================
do
    local function line(src)
        local e = env({ _ccFocus = {}, focusedKey = noop, zoneName = noop })
        e.ZeD = { T = { px = px, hover = COLOR, toneNorm = COLOR, fontF2 = 2 }, tr = px, TM = { getFontHeight = function() return 10 end },
                  Atoms = { mouseIn = function() return false end, truncateText = px } }
        e.CT = { PAD_X = 6 }
        run(cut(src, "function CT.drawWornLine(content") .. cut(src, "function CT.addZones(content)"), e, "worn")
        local ct = { _cc = { hits = { { key = "take", x = 1, y = 300, w = 20, h = 20, vx = 1, vw = 20 } } }, isMouseOver = noop, drawText = noop, zones = {} }
        function ct:addHitZone(id, x, y) self.zones[#self.zones + 1] = { id = id, y = y } end
        return function(y)   -- a drawn frame of the kept band: the zones, then the line
            ct.zones = {}
            e.CT.addZones(ct)
            e.CT.drawWornLine(ct, 0, y, 200, 24, 0, 280)
            return ct
        end
    end
    local was, now = pair(C .. "ContainerControls.lua", line)
    local a, b
    for i = 1, 20 do a, b = was(200 - i * 2), now(200 - i * 2) end
    check("WORN: (was) an entry more on every frame", #a._cc.hits == 21, #a._cc.hits)
    check("WORN: one entry", #b._cc.hits == 2, #b._cc.hits)
    local z = {}
    for _, v in ipairs(b.zones) do if v.id == "cc:2" then z[#z + 1] = v.y end end
    check("WORN: one click place, where it is drawn", #z == 1 and z[1] == 160, table.concat(z, ","))
    check("WORN: the band's own button keeps its place and number", b.zones[1].id == "cc:1" and b.zones[1].y == 300)
    check("WORN: the press it answers is the line's", b._cc.hits[2].key == "wornline" and b._cc.hits[2].spec.run ~= nil)
    a, b = was(-100), now(-100)
    check("WORN: (was) scrolled away, its click places stayed", #a.zones > 2, #a.zones)
    check("WORN: scrolled away, none is left", #b.zones == 1 and #b._cc.hits == 1, #b.zones)
end

-- ===========================================================================
print("-- PARTS")
-- ===========================================================================
do
    local M = C .. "Molecules.lua"
    local function drop(src)
        local e = env({ ZeD = { T = { inputH = 26, rowH = 30 } }, ZeD_Dropdown = {} })
        run(cut(src, "function ZeD_Dropdown:onMouseDown(x, y)") .. cut(src, "function ZeD_Dropdown:onMouseMove(dx, dy)"), e, "dropdown")
        local d = setmetatable({ options = {}, selectedId = "o9", scrollOffset = 2, isOpen = true, maxVisibleItems = 5, setHeight = noop }, { __index = e.ZeD_Dropdown })
        for i = 1, 10 do d.options[i] = { id = "o" .. i } end
        return d
    end
    local a, b = pair(M, drop)
    for _, d in ipairs({ a, b }) do d.getMouseY = function() return 10 end; d:onMouseMove(0, 0) end
    check("PARTS: (was) the box over a scrolled list lit a hidden choice", a.hoveredIndex == 2, a.hoveredIndex)
    check("PARTS: it lights none", b.hoveredIndex == -1, b.hoveredIndex)
    a:onMouseDown(5, 10); b:onMouseDown(5, 10)
    check("PARTS: (was) and a press on it picked that choice", a.selectedId == "o2", a.selectedId)
    check("PARTS: a press on the box only shuts the list", b.selectedId == "o9" and b.isOpen == false, b.selectedId)
    a, b = pair(M, drop)
    a:onMouseDown(5, 26 + 35); b:onMouseDown(5, 26 + 35)
    check("PARTS: a press on a row picks that row, on both", a.selectedId == "o4" and b.selectedId == "o4", b.selectedId)

    local function entry(src)
        local e = env({ ISPanel = { createChildren = noop }, ZeD_TextEntry = {} })
        local function box() return { getText = function() return "" end } end
        e.ISTextEntryBox = { new = function() return setmetatable(box(), { __index = function() return noop end }) end }
        e.ZeD = { T = { borderS = { r = 0.22, g = 0.22, b = 0.22, a = 1 } }, colorSync = function(t, s) t.r, t.g, t.b, t.a = s.r, s.g, s.b, s.a end }
        run(cut(src, "function ZeD_TextEntry:createChildren()"):gsub("entry%.javaObject:%w+%b()", "") .. cut(src, "function ZeD_TextEntry:prerender()"), e, "entry")
        local te = setmetatable({ width = 10, height = 10, addChild = noop }, { __index = e.ZeD_TextEntry })
        te:createChildren()
        local first = te._entry.borderColor.r
        e.ZeD.T = { borderS = { r = 0.46, g = 0.46, b = 0.46, a = 1 } }
        te:prerender()
        return { first = first, after = te._entry.borderColor.r }
    end
    a, b = pair(M, entry)
    check("PARTS: (was) a text box kept the outline of the theme it was made in", a.after == 0.22, a.after)
    check("PARTS: it takes the theme's", b.first == 0.22 and b.after == 0.46, b.after)

    local function stat(src)
        local e = env({ _statClassMark = noop, _resolveStatValColor = function() return COLOR end })
        e.ZeD = { T = { px = px, fontF1 = 1, fontF2 = 2, fontF1H = 10, fontF2H = 10, textDim = COLOR }, textCase = px, Molecules = {},
                  TM = { MeasureStringX = function(_, _, s) return #s * 6 end }, Atoms = { truncateText = function(s, _, w) return s:sub(1, math.floor(w / 6)) end } }
        run(cut(src, "function ZeD.Molecules.drawCardStatRow("), e, "stat")
        return function(label, value)
            local t = {}
            local p = { drawText = function(_, s, x, y) t[#t + 1] = { x = x, y = y, r = x + #s * 6 } end }
            local h = e.ZeD.Molecules.drawCardStatRow(p, 0, 0, 150, label, value, nil, nil, 80, true)
            return t[1].y == t[2].y and t[2].x < t[1].r, h, t[2].x
        end
    end
    a, b = pair(M, stat)
    check("PARTS: (was) a long label and its value ran together", a("A label of twenty ch", "12345678") == true)
    check("PARTS: they do not", b("A label of twenty ch", "12345678") == false)
    local _, h1, x1 = a("Weight", "1.5")
    local _, h2, x2 = b("Weight", "1.5")
    check("PARTS: a short label: the same row as before", h1 == h2 and x1 == x2)
end

-- ===========================================================================
print("-- ROW")
-- ===========================================================================
do
    local MX, MY = 0, 0
    local function list(src)
        local e = env({ require = noop, getMouseX = function() return MX end, getMouseY = function() return MY end, getTimestampMs = clock })
        e.getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
        local P = {}
        function P:derive(name) local c = setmetatable({}, { __index = self }); c.Type = name; return c end
        function P:new(x, y, w, h) return { x = x, y = y, width = w, height = h, _hitZones = {} } end
        for _, n in ipairs({ "setWantKeyEvents", "addToUIManager", "removeFromUIManager", "bringToTop", "update", "drawRectBorder", "drawText",
                             "drawTextureScaledAspect" }) do P[n] = noop end
        function P:clearHitZones() self._hitZones = {} end
        function P:addHitZone(id, x, y, w, h) self._hitZones[#self._hitZones + 1] = { id = id, x = x, y = y, w = w, h = h } end
        function P:hitTest(px0, py0, x, y, w, h) return px0 >= x and px0 < x + w and py0 >= y and py0 < y + h end
        local wash, hot = {}, {}
        P.drawRect = function(_, _, y, _, _, a) if a == 0.77 then wash[#wash + 1] = y end end
        P.getMouseX, P.getMouseY = e.getMouseX, e.getMouseY
        P.getAbsoluteX, P.getAbsoluteY = function() return 0 end, function() return 0 end
        P.isReallyVisible = function() return true end
        e.ZeD_Panel = P
        local A = setmetatable({ truncateText = px, textCase = px, hoverReady = function() return true end }, { __index = function() return noop end })
        e.ZeD = { T = setmetatable({ px = px, hair = 1, fontF1 = 1, fontF2 = 2, fontF1H = 10, fontF2H = 10, selectionA = 0.3, disabledAlpha = 0.5, checkboxSz = 10,
                                     hover = { r = 1, g = 1, b = 1, a = 0.77 } }, { __index = function() return COLOR end }),
                  TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 6 end, getFontHeight = function() return 10 end }, Atoms = A,
                  Focus = { mark = noop, drawOverlay = noop }, Balloon = { draw = noop, redrawHeld = noop },
                  ContextMenu = { Registry = { highlight = function(_, d) hot[1] = d and d.name or "none" end, getTargetDisplay = noop } } }
        run(src, e, "ZeD_ContextList.lua")
        local tree, fired = {}, nil
        for i = 1, 5 do tree[i] = { name = "Row " .. i, category = "a", disabled = function() return false end, onFire = function() fired = i end } end
        MX, MY = 400, 200
        local m = e.ZeD_ContextList:new(0, "cursor", 400, 200, nil, tree, nil)
        m:open()
        m:prerender(); m:update()
        local lv = m._levels[1]
        MX, MY = lv.x + 20, lv.y + lv.rows[2].y + 5
        m:update()
        return { lit = function() wash, hot = {}, {}; m:prerender(); return #wash, hot[1] end, m = m, lv = lv, fired = function() return fired end,
                 frame = function() NOW = NOW + 100; m:update() end }
    end
    local a, b = pair(C .. "ZeD_ContextList.lua", list)
    local n1, h1 = a.lit()
    MX, MY = b.lv.x + 20, b.lv.y + b.lv.rows[2].y + 5
    local n2, h2 = b.lit()
    check("ROW: the row under the pointer is lit, on both", n1 == 1 and n2 == 1 and h1 == "Row 2" and h2 == "Row 2", tostring(h1) .. "/" .. tostring(h2))
    a.m:onMouseWheel(1); b.m:onMouseWheel(1)
    a.frame(); b.frame()
    n1, h1 = a.lit(); n2, h2 = b.lit()
    check("ROW: (was) after a notch no row was lit", n1 == 0 and h1 == "none", h1)
    check("ROW: the row the notch moved to is lit", n2 == 1 and h2 == "Row 3", h2)
    MY = MY + 1
    b.frame()
    n2, h2 = b.lit()
    check("ROW: the mouse moved: the row under it again", n2 == 1 and h2 == "Row 2", h2)
    b.m:onMouseWheel(1); b.frame()
    b.m:onMouseDown(MX, MY); b.frame(); b.m:onMouseUp(MX, MY)
    check("ROW: a click still takes the row under the pointer", b.fired() == 2, b.fired())
end

-- ===========================================================================
print("-- JUMP")
-- ===========================================================================
do
    local function strip(src)
        local e = env({ getTimestampMs = clock, ZeD_ContextMenu = {} })
        e.ZeD = { T = { px = px, ctx = { cellW = 40, gap = 2, maxVisible = 10, cellH = 40, drilledBorderTop = 2, animMs = 180, gutter = 4, bumperMinW = 20, chevW = 10,
                                          targetCardMarginV = 4, labelMarginV = 4 } }, tr = px }
        local body = ""
        for _, h in ipairs({ "_layout(T)", "_stepPos(dir)", "_anchorSlot(visibleCount)", "nextGroup()", "prevGroup()", "_rebuildTrack()", "_currentItems()", "_currentParent()", "page(dir)" }) do
            body = body .. cut(src, "function ZeD_ContextMenu:" .. h)
        end
        body = body .. cut(src, "function ZeD_ContextMenu:_foldPos()", nil, true)
        run(body, e, "strip")
        return function(cats, sub, sel)
            local rows = {}
            for i, c in ipairs(cats) do rows[i] = { name = "r" .. i, category = c } end
            local m = setmetatable({ width = 1920, _layoutCache = {}, _scheduleSettle = noop, _animStartMs = 0,
                _ctx = { actions = sub and { { name = "Move to", children = rows } } or rows, path = sub and { 1 } or {}, selected = sel } }, { __index = e.ZeD_ContextMenu })
            m:_rebuildTrack()
            m:_layout(e.ZeD.T); m:_layout(e.ZeD.T)
            -- the worst of the next frames: is a slot of the strip with no cell behind it?
            local function blank()
                local bad = false
                for _ = 1, 14 do
                    NOW = NOW + 16
                    m:_layout(e.ZeD.T)
                    local n = #m._ctx.trackItems
                    for px0 = 1, 10 * 42 - 3, 20 do
                        local cell = math.floor((px0 - m._ctx.trackOriginX) / 42) + 1
                        if cell < 1 or cell > n then bad = true end
                    end
                end
                return bad
            end
            return m, blank
        end
    end
    local was, now = pair(C .. "ZeD_ContextMenu.lua", strip)
    local one = {}
    for i = 1, 11 do one[i] = "TRANSFER" end
    local function twice(make, cats, sub, sel, fn, n)
        local m, blank = make(cats, sub, sel)
        local bad = false
        for _ = 1, n do m[fn](m); bad = blank() or bad end
        return bad, m
    end
    check("JUMP: (was) LB twice in a submenu of one group left empty cells", (twice(was, one, true, 2, "prevGroup", 2)))
    local bad, m = twice(now, one, true, 2, "prevGroup", 2)
    check("JUMP: it does not", not bad)
    check("JUMP: the selection is where it was, and the track's cell there is that row", m._ctx.selected == 2 and m._ctx.trackItems[m._ctx.pos] == m._ctx.items[2], m._ctx.selected)
    -- every group list of 11 to 16 rows, LB and RB, one to four presses: the same row picked as before, no empty cell
    math.randomseed(20261222)
    local diff, holes, moved = 0, 0, 0
    for _ = 1, 300 do
        local cats, g = {}, 0
        for i = 1, math.random(11, 16) do if math.random(4) == 1 then g = g + 1 end; cats[i] = "g" .. g end
        local fn, n, sub, sel = math.random(2) == 1 and "prevGroup" or "nextGroup", math.random(4), math.random(2) == 1, math.random(2, 11)
        local _, m1 = twice(was, cats, sub, sel, fn, n)
        local h, m2 = twice(now, cats, sub, sel, fn, n)
        if m1._ctx.selected ~= m2._ctx.selected then diff = diff + 1 end
        if m2._ctx.selected ~= sel then moved = moved + 1 end
        if h or m2._ctx.trackItems[m2._ctx.pos] ~= m2._ctx.items[m2._ctx.selected] then holes = holes + 1 end
    end
    check("JUMP: 300 random menus: the same row picked as before", diff == 0 and moved > 150, diff .. ", moved " .. moved)
    check("JUMP: and never an empty cell", holes == 0, holes)
end

-- ===========================================================================
print("-- WHEELS")
-- ===========================================================================
do
    local D = C .. "ZeD_DpadWheels.lua"
    local function safeCall(f, ...) local ok, v = pcall(f, ...); if ok then return v end end
    local function pvp(src)
        local players, client = 2, false
        local e = env({ H = {}, tr = px, safe = safeCall, getText = px, isClient = function() return client end })
        e.Player = { canToggleSafety = function() return players > 1 end, toggleSafety = noop }
        e.IsoPlayer = { getCoopPVP = function() return true end }
        local slice = run(cut(src, "local function serverSlice(name, icon, h)") .. cut(src, "function H.safety(p, pn)") .. "return serverSlice", e, "pvp")
        return function(n, h) players = n; return slice("S", "i", h or e.H.safety({}, 0)) end
    end
    local a, b = pair(D, pvp)
    check("WHEELS: (was) the split screen's PvP switch said a server only", a(2).off == "UI_ZeD_Wheel_ServerOnly" and a(2).run ~= nil)
    check("WHEELS: it can be pressed", b(2).off == nil and b(2).run ~= nil, b(2).off)
    check("WHEELS: alone it is a server's, as before", a(1).off == "UI_ZeD_Wheel_ServerOnly" and b(1).off == "UI_ZeD_Wheel_ServerOnly", b(1).off)
    check("WHEELS: the Players slice stays off without a server", b(2, { detail = "d", run = noop }).off == "UI_ZeD_Wheel_ServerOnly")

    local function arms(src)
        local e = env({ H = {}, tr = px, safe = safeCall, instanceof = function() return true end, ISDPadWheels = {} })
        e.ZeD = {}
        run(cut(src, "function H.weapons(p)"), e, "weapons")
        local function gun(kind, cond) return { getCondition = function() return cond end, getConditionMax = function() return 10 end, getFullType = function() return kind end,
            getDisplayName = function() return kind end, getTex = noop, cond = cond } end
        return function(list, hand)
            local its = {}
            for i, v in ipairs(list) do its[i] = gun(v[1], v[2]) end
            local h = its[hand]
            local p = { getPlayerNum = function() return 0 end, isEquipped = function(_, it) return it == h end, getPrimaryHandItem = function() return h end, getSecondaryHandItem = noop,
                getInventory = function() return { getItems = function() return { size = function() return #its end, get = function(_, i) return its[i + 1] end } end } end }
            local out = {}
            for _, x in ipairs(e.H.weapons(p)) do out[x.key] = x.item == h and "hand" or x.item.cond end
            return out
        end
    end
    a, b = pair(D, arms)
    check("WHEELS: (was) a better axe after the one in hand stood for both", a({ { "Axe", 3 }, { "Axe", 10 } }, 1).Axe == 10)
    check("WHEELS: the axe in hand stands for axes, before or after", b({ { "Axe", 3 }, { "Axe", 10 } }, 1).Axe == "hand" and b({ { "Axe", 10 }, { "Axe", 3 } }, 2).Axe == "hand")
    local r = b({ { "Axe", 3 }, { "Bat", 2 }, { "Bat", 7 }, { "Bat", 5 } }, 1)
    check("WHEELS: a kind not in hand: the best of it", r.Bat == 7 and r.Axe == "hand", r.Bat)

    local function ring(src)
        local shown = {}
        local e = env({ getText = px, texOf = noop, BACK_TEX = "b", MAX_INNER = 11, present = noop, G = { level = noop }, safe = safeCall, getSpecificPlayer = function() return {} end })
        e.D = { state = {}, DIRS = { up = { build = "social" }, left = { build = "character" } }, back = noop }
        e.addEntry = function(menu, _, en) menu.s[#menu.s + 1] = en end
        e.ZeD = {}
        run(cut(src, "function D.pathOf(st, i, e)") .. cut(src, "local function fitRing(entries)", nil, true)
            .. cut(src, "local function showLevel(pn, st)") .. "local function show(pn) showLevel(pn, D.state[pn]) end\n" .. cut(src, "function D.enter(pn, e)"), e, "ring")
        return function(tabs, keyless)
            local menu = { s = {}, clear = function(m) m.s = {} end, addSlice = function(m) m.s[#m.s + 1] = { back = true } end }
            local list = {}
            for i, t in ipairs(tabs) do list[i] = { name = t, key = not keyless and t or nil, run = noop, off = t:sub(1, 1) == "-" and "not now" or nil } end
            local top = { name = "Tabs", key = "tabs", sub = function() return list end }
            local st = { dir = "left", path = { { entries = { top } } }, menu = menu }
            e.D.state[0] = st
            e.D.enter(0, top)
            return menu, st, function(en) e.D.enter(0, en) end, e.D.pathOf
        end
    end
    a, b = pair(D, ring)
    local many = {}
    for i = 1, 13 do many[i] = "t" .. i end
    local function names(menu) local t = {}; for i, x in ipairs(menu.s) do t[i] = x.back and "BACK" or x.name end return table.concat(t, " ") end
    local mA = a(many)
    check("WHEELS: (was) the tabs past the eleventh were not on the ring", names(mA) == "t1 t2 t3 t4 t5 t6 t7 t8 t9 t10 t11 BACK", names(mA))
    local mB, st, enter, pathOf = b(many)
    check("WHEELS: ten, then More, then Back", names(mB) == "t1 t2 t3 t4 t5 t6 t7 t8 t9 t10 ContextMenu_More BACK", names(mB))
    check("WHEELS: More takes no quick action of its own", pathOf(st, 11, mB.s[11]) == nil)
    check("WHEELS: the entries stand where their slices do (a quick action reads them by number)", #st.path[2].entries == 11 and st.path[2].entries[3] == mB.s[3])
    enter(mB.s[11])
    check("WHEELS: More holds the rest", names(mB) == "t11 t12 t13 BACK", names(mB))
    check("WHEELS: a tab in it keeps its own path", pathOf(st, 2, mB.s[2]) == "character:tabs:t12", pathOf(st, 2, mB.s[2]))
    local mK, sK, eK, pK = b(many, true)
    eK(mK.s[11])
    check("WHEELS: with no names of their own, their number in the whole list", pK(sK, 2, mK.s[2]) == "character:tabs:12", pK(sK, 2, mK.s[2]))
    local off = {}
    for i = 1, 12 do off[i] = "t" .. i end
    off[4], off[7] = "-t4", "-t7"
    local mO = b(off)
    check("WHEELS: twelve with two that can do nothing now: those left out, no More", names(mO) == "t1 t2 t3 t5 t6 t8 t9 t10 t11 t12 BACK", names(mO))
    local few = { "t1", "-t2", "t3" }
    check("WHEELS: a ring with room: as before, the off ones too", names((a(few))) == names((b(few))) and names((b(few))) == "t1 -t2 t3 BACK")
    local huge = {}
    for i = 1, 25 do huge[i] = "t" .. i end
    local mH, _, eH = b(huge)
    local seen = {}
    for _ = 1, 4 do
        local more
        for _, x in ipairs(mH.s) do if x.more then more = x elseif x.name then seen[x.name] = true end end
        if not more then break end
        eH(more)
    end
    local n = 0
    for _ in pairs(seen) do n = n + 1 end
    check("WHEELS: twenty-five: all reached", n == 25, n)

    local function wheel(src)
        local e = env({ require = noop, print = noop, remember = noop, ready = function() return true end })
        local at, drawn = 1, {}
        local W = { update = function(m) m._zedPoint = at end, draw = function(m) drawn[#drawn + 1] = m._zedPoint or 0 end }
        e.W, e.ISRadialMenu, e.ZeD = W, {}, { logOnce = noop, Safe = { on = noop } }
        run(cut(src, "local function hookRadial()") .. "hookRadial()", e, "wheels")
        local m = setmetatable({ _zed = true }, { __index = e.ISRadialMenu })
        for i = 1, 12 do at = i; if i % 6 == 1 then m:update() end; m:prerender() end   -- (the engine's update, ten times a second)
        return { late = drawn, plain = pcall(function() local v = setmetatable({}, { __index = e.ISRadialMenu }); v:update(); v:prerender(); assert(v._zedPoint == nil) end) }
    end
    a, b = pair(C .. "Overrides/Wheels.lua", wheel)
    local la, lb = 0, 0
    for i = 1, 12 do if a.late[i] ~= i then la = la + 1 end; if b.late[i] ~= i then lb = lb + 1 end end
    check("WHEELS: (was) the lit slice was behind the pointer on 10 frames of 12", la == 10, la)
    check("WHEELS: it is the one under the pointer on every frame", lb == 0, lb)
    check("WHEELS: the engine's own wheel is left alone", a.plain and b.plain)
end

-- ===========================================================================
print("-- GUESS")
-- ===========================================================================
do
    local EN = { ContextMenu_Drop = "Drop", ContextMenu_DropNamedItem = "Drop %1", ContextMenu_Remove_GroundItem = "Remove %1", ContextMenu_RemoveAllPatches = "Remove All Patches",
                 ContextMenu_Disassemble = "Disassemble" }
    local function guess(src)
        local e = env({ ZeD = {}, getText = function(k, x) local t = EN[k]; return t and (t:gsub("%%1", tostring(x))) or k end })
        run(src, e, "ZeD_MenuGuess.lua")
        return function(n) return e.ZeD.MenuGuess.isDanger({ name = n }) == true end
    end
    local a, b = pair(C .. "ZeD_MenuGuess.lua", guess)
    check("GUESS: (was) Remove Battery counted as throwing away", a("Remove Battery"))
    check("GUESS: it does not", not b("Remove Battery"))
    for _, n in ipairs({ "Drop", "Drop Hammer", "Remove All Patches", "Disassemble" }) do check("GUESS: " .. n .. " still does", a(n) and b(n)) end
end

-- ===========================================================================
print("-- TALL")
-- ===========================================================================
do
    local SW, SH = 1920, 1080
    local function prompts(src)
        local e = env({ require = noop, getText = px, getMouseX = function() return 900 end, getMouseY = function() return 500 end, UIFont = {} })
        e.getCore = function() return { getScreenWidth = function() return SW end, getScreenHeight = function() return SH end } end
        e.ISPanel = { initialise = noop }
        e.ISButton = { new = function(_, _, _, _, _, t) return { title = t, initialise = noop } end }
        local Win = {}
        function Win:derive(n) return setmetatable({ Type = n }, { __index = self }) end
        function Win:new(x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h }, { __index = self }) end
        for k, f in pairs({ setX = "x", setY = "y", setWidth = "width", setHeight = "height" }) do Win[k] = function(s, v) s[f] = v end end
        function Win:footerHeight() return 20 end
        Win.instantiate = noop
        Win.getMouseX, Win.getMouseY = function() return 0 end, function() return 0 end
        e.ZeD_Window = Win
        e.ZeD = { T = { px = px, scale = 1, titleBarH = 20, buttonH = 22, closeBoxSz = 11, fontF2 = 2, fontF3 = 3, fontF1 = 1, sp = { scrollbarW = 14, sm = 4, md = 6, titleBoxPad = 4 } },
                  TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #s * 6 end }, tr = px, btnCase = px, upper = string.upper, uiSound = noop,
                  Molecules = { bandH = function() return 32 end, buttonW = function(s) return #s * 6 + 20 end },
                  Atoms = { wrapText = function(t, _, w)
                      local out = {}
                      for para in (t .. "\n"):gmatch("([^\n]*)\n") do
                          local l = ""
                          for word in para:gmatch("%S+") do
                              if l ~= "" and (#l + 1 + #word) * 6 > w then out[#out + 1] = l; l = word else l = l == "" and word or l .. " " .. word end
                          end
                          out[#out + 1] = l
                      end
                      return out
                  end } }
        run(src, e, "ZeD_Prompt.lua")
        return function(text, yesno, kind)
            local p = e.ZeD.Prompt[kind or "question"](0, 0, 300, 100, text, yesno, nil, nil)
            p:initialise()
            local g = p._g
            local low = 0
            for _, b in ipairs(g.buttons) do low = math.max(low, p.y + b.y + b.h) end
            return p, low, #g.buttons
        end
    end
    local was, now = pair(C .. "ZeD_Prompt.lua", prompts)
    local wall = string.rep("word ", 1200)
    for _, k in ipairs({ { "question", true }, { "question", false }, { "rich", true } }) do
        local what = k[1] .. (k[2] and ", yes and no" or ", OK")
        local _, low1 = was(wall, k[2], k[1])
        local p, low2, n = now(wall, k[2], k[1])
        check("TALL: (was) the answers were under the screen's edge, " .. what, low1 > SH, low1)
        check("TALL: they are on it, " .. what, low2 <= SH and p.y >= 0 and n == (k[2] and 2 or 1), low2)
        local top = p._scroll
        p:onJoypadDirDown()
        check("TALL: the pad's Down scrolls the words, " .. what, p._scroll == top + 40, p._scroll)
        for _ = 1, 400 do p:onMouseWheel(1) end
        local last = p._blocks[1].lines
        check("TALL: the wheel reaches the last line, " .. what, p._scroll == p._maxScroll and p._maxScroll + p._g.rich.h == #last * 17 and p._scroll > 0, p._scroll)
        p:layout()
        check("TALL: the next frame keeps the place, " .. what, p._scroll == p._maxScroll)
        p:onJoypadDirUp()
        check("TALL: Up goes back, " .. what, p._scroll == p._maxScroll - 40)
    end
    for _, t in ipairs({ "Sleep here?", string.rep("a few words ", 30) }) do
        local p1, low1 = was(t, true)
        local p2, low2 = now(t, true)
        check("TALL: a question that fits: the same window as before", p1.x == p2.x and p1.y == p2.y and p1.width == p2.width and p1.height == p2.height and low1 == low2
            and #p1._g.msg.lines == #p2._g.msg.lines and p2._g.rich == nil)
    end
end

-- ===========================================================================
print("-- SPLIT")
-- ===========================================================================
do
    local function menu(src)
        local order = {}
        local e = env({ ZeD_WindowMenu = {}, rowsOf = px, JoypadState = { players = {} } })
        e.ZeD = { Theme = { adopt = function() order[#order + 1] = "adopt" end } }
        run(cut(src, "function ZeD_WindowMenu:open()"), e, "winmenu")
        local m = setmetatable({ _ctx = { actions = {} }, player = 1, _anchorX = 0, _anchorY = 0 }, { __index = function(_, k)
            return e.ZeD_WindowMenu[k] or function() order[#order + 1] = k end end })
        m._measure = function(_, t) t.w = 10 end
        m:open()
        return table.concat(order, " ")
    end
    local a, b = pair(C .. "ZeD_WindowMenu.lua", menu)
    check("SPLIT: (was) the window box's menu took no theme", not a:find("adopt", 1, true))
    check("SPLIT: its player's theme, before it is on the screen", (b:find("adopt", 1, true) or 1e9) < (b:find("addToUIManager", 1, true) or 0), b)

    local function places(src)
        local disk = {}
        local e = env({ require = noop })
        e.ZeD = { tr = px, T = { scale = 1, px = px, minWinW = 1 }, screenOf = function() return 1920, 1080, 0, 0 end, playerNumOf = function() return 0 end,
                  Compat = { fileReader = function(n)
                      if not disk[n] then return nil end
                      local it = disk[n]:gmatch("([^\n]*)\n")
                      return { readLine = function() return it() end, close = noop }
                  end, fileWriter = function(n) local t = {}; return { write = function(_, s) t[#t + 1] = s end, close = function() disk[n] = table.concat(t) end } end } }
        local side = { stateOf = function(w) return { x = w.x, y = w.y, w = 300, h = 300, activeTab = "loot" } end, applyState = function(w, s) w.x, w.y = s.x, s.y end }
        e.ZeD_CharacterWindow, e.ZeD_WorldWindow = side, side
        run(src, e, "ZeD_WindowPlaces.lua")
        local function win(k, pn, x)
            local w = { playerNum = pn, x = x, y = 5, pairKey = function() return k end, setWindowShaded = noop }
            function w:getX() return self.x end
            function w:getY() return self.y end
            function w:getWidth() return 300 end
            function w:getHeight() return 300 end
            function w:setX(v) self.x = v end
            function w:setY(v) self.y = v end
            return w
        end
        return e.ZeD.WindowPlaces, win, e.ZeD, disk
    end
    for i, s in ipairs(both(C .. "ZeD_WindowPlaces.lua")) do
        local P, win, Z, disk = places(s)
        Z.splitWindows = true
        local c1, c2 = win("char", 0, 100), win("char", 1, 900)
        P.save(c1); P.save(c2)
        c1.x, c2.x = 1, 2
        P.load()
        P.goTo(c1); P.goTo(c2)
        if i == 1 then check("SPLIT: (was) the second player's place was written over the first's", c1.x == 900 and c2.x == 900, c1.x .. "/" .. c2.x)
        else
            check("SPLIT: each player goes back to their own", c1.x == 100 and c2.x == 900, c1.x .. "/" .. c2.x)
            check("SPLIT: the first player's line is the one it always was", (disk["ZeD_window_places.txt"] or ""):find("\nchar|", 1, true) ~= nil)
            local w2 = win("world", 1, 700)
            P.save(w2); w2.x = 0; P.goTo(w2)
            check("SPLIT: the second player's World window keeps its right edge", w2.x == 700 and w2._anchorRightEdge == 1000, w2._anchorRightEdge)
            local g = { Type = "ZeD_GuideWindow", playerNum = 1 }
            check("SPLIT: a window outside the pair too", P.keyOf(g) == "ZeD_GuideWindow.p1", P.keyOf(g))
        end
        Z.splitWindows = false
        check("SPLIT: one player: the names as they were", P.keyOf(win("char", 0)) == "char" and P.keyOf({ Type = "ZeD_GuideWindow" }) == "ZeD_GuideWindow")
    end
end

-- ===========================================================================
print("-- NIL")
-- ===========================================================================
do
    local function tm(src)
        local e = env({ TM = {}, MC = { x = {}, xOld = {}, n = 0 }, S = {}, ZeD = {}, mcOn = function() return false end })
        e.X = { zoomOf = function() return 1 end, roleWidth = function(_, s) return #s * 7 end, realTM = function() return { MeasureStringY = function(_, _, s) return #s > 0 and 12 or 0 end } end }
        run(cut(src, "function TM:MeasureStringX(font, str)") .. cut(src, "function TM:MeasureStringY(font, str)"), e, "tm")
        return e.TM
    end
    local a, b = pair("42/media/lua/shared/ZeD/Scale.lua", tm)
    check("NIL: (was) nil measured as the word nil", a:MeasureStringX(1, nil) == 21 and a:MeasureStringY(1, nil) == 12)
    check("NIL: 0, as the game answers", b:MeasureStringX(1, nil) == 0 and b:MeasureStringY(1, nil) == 0)
    check("NIL: words and numbers as before", b:MeasureStringX(1, "abc") == 21 and b:MeasureStringX(1, 42) == 14 and b:MeasureStringY(1, 5) == 12 and b:MeasureStringX(1, "") == 0)
end

-- ===========================================================================
print("-- SUBMENU")
-- ===========================================================================
do
    local function menus(src)
        local drew = {}
        local e = env({ ISContextMenu = {}, _isGamepadActive = noop, ZeD_ContextMenu = { new = function() return { initialise = noop, open = noop } end } })
        local fails = false
        e.ZeD = { Safe = { on = noop }, logOnce = noop, ContextMenu = { Registry = { applyPins = noop,
            buildActionsFromVanilla = function() if fails then error("qa") end return { {} } end } } }
        e.V = { prerender = function(m) drew[#drew + 1] = m.name end, render = function(m) drew[#drew + 1] = m.name .. " inside" end }
        run(cut(src, "local origPrerender = V.prerender", "\nzedPrerender = ISContextMenu.prerender\n") .. cut(src, "local origRender = V.render", "\nfunction ISContextMenu:render()") ..
            cut(src, "function ISContextMenu:render()"):gsub("^function ISContextMenu:render%(%)", ""), e, "submenu")
        return function(fail)
            fails, drew = fail, {}
            local function m(name, parent)
                local o = setmetatable({ name = name, parent = parent, options = { {} }, x = 50, y = 50, isEmpty = noop }, { __index = e.ISContextMenu })
                function o:setX(v) self.x = v end
                function o:setY(v) self.y = v end
                function o:getX() return self.x end
                function o:getY() return self.y end
                return o
            end
            local top = m("top")
            local sub = m("sub", top)
            local deep = m("deep", sub)
            top:prerender(); top:render()
            sub:prerender(); sub:render()
            deep:prerender(); deep:render()
            return table.concat(drew, ","), sub.x
        end
    end
    local a, b = pair(C .. "Overrides/ContextMenu.lua", menus)
    local d1, x1 = a(true)
    local d2, x2 = b(true)
    check("SUBMENU: (was) the game's menu came with no submenus", d1 == "top,top inside" and x1 == -100000, d1)
    check("SUBMENU: they show, at any depth, where the game put them", d2 == "top,top inside,sub,sub inside,deep,deep inside" and x2 == 50, d2)
    d1, x1 = a(false); d2, x2 = b(false)
    check("SUBMENU: ZeD's menu up: the game's stay off the screen, as before", d1 == "" and d2 == "" and x1 == -100000 and x2 == -100000, d2)
end

-- ===========================================================================
print("-- PAD")
-- ===========================================================================
do
    local F = C .. "Input/FocusManager.lua"
    -- DOWN: the worn slots beside the list, its rows and its band
    local function rowsAt(n, x, id, zone)
        local t = {}
        for i = 1, n do t[i] = { id = id .. i, item = { n = i }, x = x, y = (i - 1) * 30, w = 100, h = 28 } end
        return t
    end
    local function charWin(G, entry)
        local band = { { id = "charCtl:floor", ccKey = "floor", x = 400, y = 300, w = 60, h = 20 }, { id = "charCtl:xfer", ccKey = "xfer", x = 470, y = 300, w = 60, h = 20 } }
        local w = G.win("Character", {
            { zone = "charTabContent", focusable = true, elements = rowsAt(4, 0, "slot"), focusedElementIdx = 4 },
            { zone = "charMainInv", focusable = true, elements = rowsAt(6, 400, "row"), focusedElementIdx = 6 },
            { zone = "charCtl", focusable = true, elements = band, focusedElementIdx = 1, walkLR = true, entryElementIdx = entry },
        })
        return w
    end
    local function make(src) return pad(src) end
    local a, b = pair(F, make)
    local function preview(G, zi, ei, dir, entry)
        local w = charWin(G, entry)
        w._focusIdx = zi
        w._focusRing[zi].focusedElementIdx = ei
        return G.F.previewMove(w, dir)
    end
    check("PAD: (was) Down past the lowest worn slot jumped to Transfer all", preview(a, 1, 4, "down").id == "charCtl:xfer", preview(a, 1, 4, "down").id)
    check("PAD: it stays", preview(b, 1, 4, "down").id == nil, preview(b, 1, 4, "down").id)
    check("PAD: Down between worn slots, as before", preview(b, 1, 2, "down").id == "slot3")
    check("PAD: Down past the list's last row still lands on Transfer all", preview(a, 2, 6, "down").id == "charCtl:xfer" and preview(b, 2, 6, "down").id == "charCtl:xfer")
    for _, z in ipairs({ "worldMainInv", "worldMC1", "charMC2" }) do
        local w = charWin(b)
        w._focusRing[2].zone = z
        w._focusIdx, w._focusRing[2].focusedElementIdx = 2, 6
        check("PAD: and from " .. z, b.F.previewMove(w, "down").id == "charCtl:xfer", b.F.previewMove(w, "down").id)
    end

    -- ENTRY: Right into the band, whose entry stop is Transfer all; the nearest is To floor
    local function entry(G)
        local w = charWin(G, 2)
        w._focusRing[1].elements = { { id = "low", x = 200, y = 300, w = 60, h = 20 } }
        w._focusIdx, w._focusRing[1].focusedElementIdx = 1, 1
        local told
        w._focusRing[3].elements[1].onFocus = function() told = "floor" end
        w._focusRing[3].elements[2].onFocus = function() told = "xfer" end
        G.F.registerWindow(w); G.F.claimFocus(w)
        w._focusIdx, w._focusRing[1].focusedElementIdx = 1, 1
        local dry = G.F.previewMove(w, "right").id
        G.F.dispatchJoypadDir(w, "right", { player = 0 })
        local at = w._focusRing[w._focusIdx].elements[w._focusRing[w._focusIdx].focusedElementIdx].id
        local back = G.F.previewMove(w, "left")
        G.F.dispatchJoypadDir(w, "left", { player = 0 })
        local z = w._focusRing[w._focusIdx]
        return { dry = dry, at = at, told = told, back = back.pass, home = z.elements[z.focusedElementIdx].id, note = w._landPrevId }
    end
    a, b = pair(F, make)
    local r1, r2 = entry(a), entry(b)
    check("PAD: the band's entry stop takes the focus, on both", r1.at == "charCtl:xfer" and r2.at == "charCtl:xfer", r2.at)
    check("PAD: (was) the other stop was told, and Left walked the band", r1.told == "floor" and r1.dry == "charCtl:floor" and r1.back ~= "back" and r1.home ~= "low", tostring(r1.told) .. " " .. tostring(r1.home))
    check("PAD: the stop that has the focus is told, and the dry run names it", r2.told == "xfer" and r2.dry == "charCtl:xfer", tostring(r2.told) .. " " .. tostring(r2.dry))
    check("PAD: Left goes back the way it came", r2.back == "back" and r2.home == "low", tostring(r2.back) .. " " .. tostring(r2.home))

    -- HOLDS: A, X or a bumper down as the window lets the pad go
    local function holds(G)
        local fired = {}
        local w = G.win("World", { { zone = "worldMainInv", focusable = true, focusedElementIdx = 1, elements = { { id = "r", x = 0, y = 0, w = 10, h = 10,
            onActivate = function() fired[#fired + 1] = "A" end, onContextMenu = function() fired[#fired + 1] = "X" end } } } })
        G.e.ZeD_WorldWindow = { getWindow = function() return w end }
        G.F.registerWindow(w)
        local function start() fired = {}; G.stick = 0; w.windowShaded = false; NOW = NOW + 2000; G.F.claimFocus(w); NOW = NOW + 2000; G.frame() end
        local function let(b) G.up(b); G.frame(); G.frame(); return table.concat(fired) end
        local out = {}
        start(); G.frame(0, w); G.frame(); out.tap = let(0)
        start(); G.frame(2, w); G.frame(); out.tapX = let(2)
        start(); G.frame(0, w); G.stick = 1; G.frame(); out.rolled = w.windowShaded and G.F.getFocusedWindow(0) == nil; G.stick = 0; out.aim = let(0)
        start(); G.frame(2, w); G.stick = 1; G.frame(); G.stick = 0; out.aimX = let(2)
        -- A down, then a menu takes the pad; A up while it is there; the menu shut
        start(); G.frame(0, w)
        local m = G.win("Menu", {}); G.J1.focus = m; G.frame(); G.up(0); G.frame(); m.shown = false; G.J1.focus = nil; G.frame(); G.frame()
        out.menu = table.concat(fired)
        -- the window closed under a held A
        start(); G.frame(0, w); G.F.unregisterWindow(w); out.shut = let(0); G.F.registerWindow(w)
        -- the same with the pair's other window up, which takes the pad
        local o = G.win("Character", { { zone = "charMainInv", focusable = true, focusedElementIdx = 1, elements = { { id = "o", x = 0, y = 0, w = 10, h = 10,
            onActivate = function() fired[#fired + 1] = "O" end, onContextMenu = function() fired[#fired + 1] = "O" end } } } })
        for _, k in ipairs({ { 0, "pass" }, { 2, "passX" } }) do
            G.F.registerWindow(o)
            start(); G.frame(k[1], w); G.F.unregisterWindow(w)
            out.took = G.F.getFocusedWindow(0) == o
            out[k[2]] = let(k[1])
            G.F.registerWindow(w); G.F.unregisterWindow(o)
        end
        start(); G.frame(0, w); G.frame(); out.after = let(0)
        return out
    end
    a, b = pair(F, make)
    local h1, h2 = holds(a), holds(b)
    check("PAD: a tap of A and of X works, on both", h1.tap == "A" and h2.tap == "A" and h1.tapX == "X" and h2.tapX == "X", h2.tap .. h2.tapX)
    check("PAD: the right stick rolls the window up, on both", h1.rolled and h2.rolled)
    check("PAD: (was) A held through it still pressed the row", h1.aim == "A" and h1.aimX == "X", h1.aim .. "," .. h1.aimX)
    check("PAD: it presses nothing", h2.aim == "" and h2.aimX == "", h2.aim .. "," .. h2.aimX)
    check("PAD: (was) A let go under a menu pressed the row once it shut", h1.menu == "A", h1.menu)
    check("PAD: it presses nothing", h2.menu == "", h2.menu)
    check("PAD: (was) a shut window's row was pressed", h1.shut == "A", h1.shut)
    check("PAD: it is not", h2.shut == "", h2.shut)
    check("PAD: (was) nor with the pair's other window taking the pad", h1.took and h1.pass == "A" and h1.passX == "X", h1.pass .. "," .. h1.passX)
    check("PAD: nothing is pressed, there or in the window that took it", h2.took and h2.pass == "" and h2.passX == "", h2.pass .. "," .. h2.passX)
    check("PAD: the next press works as ever", h1.after == "A" and h2.after == "A", h2.after)

    -- ANOTHER PLAYER'S QUESTION: player 2 has a prompt up, player 1 presses A in their own window
    local function other(G)
        G.second()
        local fired = 0
        local w = G.win("World", { { zone = "worldMainInv", focusable = true, focusedElementIdx = 1, elements = { { id = "r", x = 0, y = 0, w = 10, h = 10, onActivate = function() fired = fired + 1 end } } } })
        G.F.registerWindow(w); G.F.claimFocus(w)
        local q = G.win("Prompt", {}, 1)
        q.Type = "ZeD_Prompt"
        G.J2.focus = q
        NOW = NOW + 2000
        G.frame(); G.frame(0, w); G.frame(); G.up(0); G.frame(); G.frame()
        local held2, heldAny = G.F.held(1), G.F.held()
        G.J2.focus = nil
        G.J1.focus = q
        return { fired = fired, own = G.F.held(0), held2 = held2, any = heldAny }
    end
    a, b = pair(F, make)
    local o1, o2 = other(a), other(b)
    check("PAD: (was) player 2's question kept player 1's A from working", o1.fired == 0, o1.fired)
    check("PAD: it works", o2.fired == 1, o2.fired)
    check("PAD: a question on a player's own pad still holds it", o2.own and o2.held2 and o2.any)
end

print("faults_menus_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
