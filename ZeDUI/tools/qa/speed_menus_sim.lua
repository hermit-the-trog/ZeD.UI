-- ZeDUI/tools/qa/speed_menus_sim.lua  (Dec 22 2026, Build; the director: the game still falls by more than 30 frames)
-- The menus, wheels, prompts, shared drawing and the list footer, made cheaper to run: the real files as they were
-- (BASE, from git) and as they are, run beside each other on stubs, with no game running. The same answers, less work:
--   LIST     the right-click list: its heading is asked for once, again when the menu is rebuilt; a level taller than
--            the screen draws the same on the screen, with nothing worked out for the rows below it
--   GUESS    the menu's best guess (ZeD_MenuGuess find): the same row on random menus
--   STRIP    the icon strip keeps an open submenu's cells, and drops them when the rows or the path change
--   DOTS     a cell that is off (AtomExtensions drawDisabledStipple): the same pixels at every scale, one call a row
--   LAYER    the hint layer of a window's edge: the same balloon asked for, frame by frame
--   KEPT     Atoms' hover answers stand on their window: nothing of a closed menu is held by the library
--   HOLD     a held scroll bar arrow: nothing for the first moments, then a row every 40 ms at any frame rate
--   FOOT     the list footer's Same type and Same type nearby: the same buttons lit and the same rows marked as BASE's,
--            on random bags, crates and containers in reach (room for all, for some, for none), with the clock standing
--            and with it running (sliced over frames); no frame of the job reads the lot; a row that says the same
--            keeps its buttons, one that changed does not; the marks go when another container comes on show
--   RING     the footer's controller stops: made again when a button's name or place changes, as BASE does
--   WHEEL    is there anything to eat, drink, smoke, take or read: the same yes or no as the whole list, in fewer asks
--   ESCAPE   a taker that fails is passed over, the next is asked, and the pause menu still gets the key
--   BOX      a text box's color goes to the game on a change of any part, and only then
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_menus_sim.lua [BASE: a revision, default the one before this]
-- It prints FAIL lines and a last line "speed_menus_sim: N checks, M failed"; exits 1 on a failure.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_menus_sim%.lua$", "")
local BASE = (arg and arg[1]) or "e4cc515d2"
local C = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        if failed <= 40 then print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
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
local function both(p)
    local new, old = readFile(p), gitShow(p)
    check("BASE " .. BASE .. " has " .. p, old ~= "", "git show failed")
    return new, old
end
local function cut(src, head, tail)
    local a = src:find(head, 1, true)
    if not a then return "" end
    local _, b = src:find(tail or "\nend\n", a, true)
    return src:sub(a, b or #src)
end
local function run(src, env, name)
    local fn = assert(loadstring(src, "@" .. name))
    setfenv(fn, env)
    return fn()
end
local noop = function() end
math.randomseed(20261222)
local rnd = math.random
local NOW, TICK = 1000000, 0   -- (TICK: ms the clock moves each time it is asked, for work that watches it)
local function clock() NOW = NOW + TICK; return NOW end
local COLOR = { r = 0.2, g = 0.4, b = 0.6, a = 1 }

-- ===========================================================================
print("-- LIST")
-- ===========================================================================
local SW, SH, MX, MY = 1920, 1080, -1, -1
local function listEnv(src)
    local e = setmetatable({}, { __index = _G })
    local ops, asks = {}, { head = 0, off = 0 }
    e.getMouseX, e.getMouseY, e.getTimestampMs = function() return MX end, function() return MY end, clock
    e.getCore = function() return { getScreenWidth = function() return SW end, getScreenHeight = function() return SH end } end
    e.require = noop
    local P = {}
    function P:derive(name) local c = setmetatable({}, { __index = self }); c.Type = name; return c end
    function P:new(x, y, w, h) return { x = x, y = y, width = w, height = h, _hitZones = {} } end
    for _, n in ipairs({ "setWantKeyEvents", "addToUIManager", "removeFromUIManager", "bringToTop", "update" }) do P[n] = noop end
    -- (each op: its kind, its y, then all it was given)
    local function draw(kind, yAt)
        return function(_, ...) ops[#ops + 1] = { kind, (select(yAt, ...)), ... } end
    end
    P.drawRect, P.drawRectBorder = draw("rect", 2), draw("border", 2)
    P.drawText, P.drawTextureScaledAspect = draw("text", 3), draw("tex", 3)
    P.getMouseX, P.getMouseY = function() return MX end, function() return MY end
    P.getAbsoluteX, P.getAbsoluteY = function() return 0 end, function() return 0 end
    e.ZeD_Panel = P
    local panelSrc = readFile(C .. "ZeD_Panel.lua")
    for _, head in ipairs({ "function ZeD_Panel:hitTest(", "function ZeD_Panel:hitZoneAt(", "function ZeD_Panel:clearHitZones(",
                            "function ZeD_Panel:addHitZone(" }) do run(cut(panelSrc, head), e, "panel") end
    local A = { truncateText = function(s) return s end, textCase = function(s) return s end, hoverReady = function() return true end }
    for n, yAt in pairs({ drawPxIcon = 3, drawIcon = 3, drawIconTrim = 3, drawCheckbox = 2, drawStatusDot = 2, drawTriangleRight = 2,
                          frame = 2, drawHardShadow = 2 }) do A[n] = draw(n, yAt) end
    local balloons = {}
    e.ZeD = {
        T = setmetatable({ px = function(v) return v end, hair = 1, fontF1 = 1, fontF2 = 2, fontF1H = 10, fontF2H = 10, selectionA = 0.3,
                           disabledAlpha = 0.5, checkboxSz = 10 }, { __index = function() return COLOR end }),
        TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 6 end, getFontHeight = function() return 10 end },
        Atoms = A,
        Focus = { mark = function(_, ...) ops[#ops + 1] = { "mark", (select(2, ...)), ... }; return true end, drawOverlay = noop },
        Balloon = { draw = function(_, c, a) balloons[#balloons + 1] = tostring(c.title) .. "@" .. a.x .. "," .. a.y end, redrawHeld = noop },
        ContextMenu = { Registry = {
            highlight = function(_, d) ops[#ops + 1] = { "lit", 0, d and d.name or "none" } end,
            getTargetDisplay = function(t) asks.head = asks.head + 1; return t.name, t.tex end,
            keyOf = function(_, def) return def and def.name end,
            findByKey = function(items, k) for i, d in ipairs(items) do if d.name == k then return i, d end end end,
            childrenOf = function(d) return d.children end,
        } },
    }
    run(src, e, "ZeD_ContextList.lua")
    return { ops = ops, asks = asks, balloons = balloons, L = e.ZeD_ContextList }
end
local function clear(t) for i = #t, 1, -1 do t[i] = nil end end
local function onScreen(ops)
    local out = {}
    for _, o in ipairs(ops) do
        if type(o[2]) ~= "number" or o[2] < SH then
            local s = {}
            for i = 1, #o do s[i] = type(o[i]) == "table" and "table" or tostring(o[i]) end
            out[#out + 1] = table.concat(s, "|")
        end
    end
    return table.concat(out, "\n")
end
local function menuTree(asks, n)
    local function def(i, k)
        return { name = (k or "Row ") .. i, category = (i % 7 == 0) and "b" or "a", iconTexture = {}, note = (i % 5 == 0) and "note" or nil,
                 body = "what row " .. i .. " does",
                 disabled = function() asks.off = asks.off + 1; return i % 3 == 0 end,
                 stateKind = function() return i % 3 == 0 and "bad" or "ok" end, onFire = noop }
    end
    local kids = {}
    for i = 1, n do kids[i] = def(i, "Kid ") end
    local tree = {}
    for i = 1, 8 do tree[i] = def(i) end
    tree[2].children = kids
    return tree
end
do
    local newSrc, oldSrc = both(C .. "ZeD_ContextList.lua")
    local N, O = listEnv(newSrc), listEnv(oldSrc)
    local function start(X, n)
        MX, MY = 400, 200
        local m = X.L:new(0, "cursor", 400, 200, { name = "  Crowbar ", tex = { getWidth = noop } }, menuTree(X.asks, n), nil)
        m:open()
        return m
    end
    local a, b = start(N, 1200), start(O, 1200)
    N.asks.head, O.asks.head = 0, 0
    for _ = 1, 20 do a:prerender(); b:prerender() end
    check("LIST: the heading is not asked for again while the menu is up", N.asks.head == 0, N.asks.head)
    check("LIST: (it was, on every frame)", O.asks.head == 20, O.asks.head)
    -- step by step, the two menus side by side: the same on the screen
    local function step(what, f)
        if f then f(a); f(b) end
        clear(N.ops); clear(O.ops); clear(N.balloons); clear(O.balloons)
        N.asks.off, O.asks.off = 0, 0
        a:prerender(); b:prerender()
        check("LIST: the same drawing on the screen, " .. what, onScreen(N.ops) == onScreen(O.ops) and #N.ops > 20, #N.ops .. "/" .. #O.ops)
        check("LIST: the same balloon, " .. what, table.concat(N.balloons, ";") == table.concat(O.balloons, ";"))
        local zn, zo = 0, 0
        for _, z in ipairs(a._hitZones) do if z.y < SH then zn = zn + 1 end end
        for _, z in ipairs(b._hitZones) do if z.y < SH then zo = zo + 1 end end
        check("LIST: the same click zones on the screen, " .. what, zn == zo and zn > 0, zn .. "/" .. zo)
        for li, lv in ipairs(a._levels) do
            local ok = true
            for ri, r in ipairs(lv.rows) do if r.y ~= b._levels[li].rows[ri].y then ok = false end end
            check("LIST: every row knows its place, " .. what .. ", level " .. li, ok)
        end
    end
    step("as it opens")
    step("the long submenu open", function(m) m._levels[1].sel = 2; m:_openSub(1, false) end)
    check("LIST: the rows past the screen are not asked if they are off", N.asks.off < 80 and O.asks.off > 1200, N.asks.off .. "/" .. O.asks.off)
    local past = 900   -- (a row of its own, not the line between two groups)
    while not a._levels[2].rows[past].def do past = past + 1 end
    step("the keys on a row past the screen", function(m) m._nav = "key"; m._levels[2].sel = past end)
    local litOne = false
    for _, o in ipairs(N.ops) do if o[1] == "lit" and o[3] == a._levels[2].rows[past].def.name then litOne = true end end
    check("LIST: that row still lights the game's outline", litOne)
    step("the pad on it", function(m) m._nav = "pad" end)
    step("the pointer on a row", function(m) m._nav = "mouse"; m._levels[2].sel = 3; MX, MY = m._levels[2].x + 20, 70 end)
    -- a rebuilt menu, another target: the heading follows
    N.asks.head = 0
    for _, X in ipairs({ { a, N }, { b, O } }) do X[1]:refreshTree(menuTree(X[2].asks, 6), { name = "Axe" }) end
    check("LIST: a rebuilt menu asks for its heading once", N.asks.head == 1, N.asks.head)
    step("rebuilt in place")
    check("LIST: and not again", N.asks.head == 1, N.asks.head)
    local seen = false
    for _, o in ipairs(N.ops) do if o[1] == "text" and o[3] == "Axe" then seen = true end end
    check("LIST: it shows the new one", seen)
    -- a menu that names itself, and one with nothing to name
    local c = N.L:new(0, "cursor", 400, 200, { name = "x" }, menuTree(N.asks, 3), nil)
    c.headText = "Feed"
    N.asks.head = 0
    c:open(); clear(N.ops); c:prerender()
    local words
    for _, o in ipairs(N.ops) do if o[1] == "text" and o[3] == "Feed" then words = true end end
    check("LIST: a menu with a name of its own shows that", words == true and N.asks.head == 0)
    c = N.L:new(0, "cursor", 400, 200, { name = "  " }, menuTree(N.asks, 3), nil)
    c:open()
    check("LIST: a target with no name gets no heading", c._levels[1].head == false)
end

-- ===========================================================================
print("-- GUESS")
-- ===========================================================================
do
    local newSrc, oldSrc = both(C .. "ZeD_MenuGuess.lua")
    local function load(src)
        local e = setmetatable({}, { __index = _G })
        e.ZeD = {}
        e.getText = function(k) return k end
        run(src, e, "ZeD_MenuGuess.lua")
        return e.ZeD.MenuGuess
    end
    local N, O = load(newSrc), load(oldSrc)
    local names = { "Eat", "Read", "Drop", "Wear", "Move" }
    local bad, hit = 0, 0
    for _ = 1, 400 do
        local function def(deep)
            local grey = rnd(3) == 1
            local d = { name = names[rnd(#names)], disabled = function() return grey end }
            if rnd(6) == 1 then d.name = "ContextMenu_Drop" end
            if rnd(12) == 1 then d.heading = true end
            if deep and rnd(2) == 1 then
                d.children = {}
                for i = 1, rnd(5) do d.children[i] = def(false) end
            elseif rnd(8) == 1 then d.subOption = 4 end
            return d
        end
        local tree = {}
        for i = 1, rnd(8) do tree[i] = def(true) end
        for _, want in ipairs({ "Eat", "Wear", "ContextMenu_Drop" }) do
            local t = function(d) return d.name == want end
            local n, o = N.find(tree, nil, t), O.find(tree, nil, t)
            if n ~= o then bad = bad + 1 end
            if o then hit = hit + 1 end
        end
    end
    check("GUESS: the same row on 1,200 random menus", bad == 0 and hit > 200, bad .. ", found " .. hit)
end

-- ===========================================================================
print("-- STRIP")
-- ===========================================================================
do
    local newSrc = readFile(C .. "ZeD_ContextMenu.lua")
    local calls = 0
    local pre = cut(newSrc, "function ZeD_ContextMenu:prerender()")
    local block = cut(pre, "    local node = self._ctx.actions", "\n    end\n")
    check("STRIP: the kept list is there", block ~= "")
    local e = setmetatable({ ZeD_ContextMenu = {}, ZeD = { tr = function(k) return k end } }, { __index = _G })
    run(cut(newSrc, "function ZeD_ContextMenu:_currentItems()"), e, "items")
    run("function ZeD_ContextMenu:frame()\n" .. block .. "\nend", e, "frame")
    local real = e.ZeD_ContextMenu._currentItems
    e.ZeD_ContextMenu._currentItems = function(s) calls = calls + 1; return real(s) end
    local kids = { { name = "a" }, { name = "b" } }
    local m = setmetatable({ _ctx = { path = {}, actions = { { name = "x" }, { name = "y", children = kids } } } }, { __index = e.ZeD_ContextMenu })
    m:frame()
    check("STRIP: the top level is the menu's own list", m._ctx.items == m._ctx.actions)
    m._ctx.path = { 2 }
    m._ctx.items = real(m)   -- (what opening it does, _rebuildTrack)
    m:frame()
    calls = 0
    local held = m._ctx.items
    for _ = 1, 50 do m:frame() end
    check("STRIP: an open submenu's cells are kept", calls == 0 and m._ctx.items == held, calls)
    check("STRIP: Back first, then its rows", held[1].isBack and held[2] == kids[1] and held[3] == kids[2] and #held == 3)
    kids[3] = { name = "c" }
    m:frame()
    check("STRIP: a row more: a new list", #m._ctx.items == 4)
    m._ctx.actions[1].children = { { name = "q" }, { name = "r" }, { name = "s" } }   -- (as many as the one open now)
    m._ctx.path = { 1 }
    m:frame()
    check("STRIP: another submenu: its own rows", #m._ctx.items == 4 and m._ctx.items[2].name == "q")
    m._ctx.path = {}
    m:frame()
    check("STRIP: back at the top: the menu's own list", m._ctx.items == m._ctx.actions)
end

-- ===========================================================================
print("-- DOTS")
-- ===========================================================================
do
    local newSrc, oldSrc = both(C .. "AtomExtensions.lua")
    local px = dofile(ROOT .. "ZeDUI/tools/qa/linetex_pixels.lua").dash_h
    local lit = {}
    for y, row in ipairs(px.rows) do
        lit[y - 1] = {}
        for i = 1, #row, 2 do for x = row[i], row[i + 1] - 1 do lit[y - 1][x] = true end end
    end
    local canvas, calls
    local function dot(x, y, a) local k = x .. "," .. y; canvas[k] = (canvas[k] or 0) + a end
    local UI = {}
    function UI:drawRect(x, y, w, h, a) calls = calls + 1; for i = x, x + w - 1 do for j = y, y + h - 1 do dot(i, j, a) end end end
    local JO = {}
    function JO:DrawSubTextureRGBA(_, sx, sy, sw, sh, dx, dy, dw, dh, r, g, b, a)
        calls = calls + 1
        for i = 0, dw - 1 do for j = 0, dh - 1 do
            if lit[sy + math.floor(j * sh / dh)][sx + math.floor(i * sw / dw)] then dot(dx + i, dy + j, a) end
        end end
    end
    local function load(src)
        local e = setmetatable({ ZeD = { Atoms = {} }, ISUIElement = UI,
            Texture = { getSharedTexture = function(p) return { path = p } end } }, { __index = _G })
        run(src, e, "AtomExtensions.lua")
        return e.ZeD
    end
    local N, O = load(newSrc), load(oldSrc)
    local function paint(Z, own, x, y, w, h)
        canvas, calls = {}, 0
        local p = setmetatable({ javaObject = JO }, { __index = UI })
        if own then p.drawRect = function(self, ...) return UI.drawRect(self, ...) end end
        Z.Atoms.drawDisabledStipple(p, x, y, w, h, { r = 1, g = 1, b = 1, a = 0.55 })
        return canvas, calls
    end
    local function same(c1, c2)
        for k, v in pairs(c1) do if c2[k] ~= v then return false end end
        for k, v in pairs(c2) do if c1[k] ~= v then return false end end
        return true
    end
    for i = 10, 70, 2 do
        local sc = i * 0.05
        local T = { px = function(n) return math.floor(n * sc + 0.5) end }
        N.T, O.T = T, T
        for _, units in ipairs({ 5, 22, 34, 44 }) do
            local s = T.px(units)
            local c1, n1 = paint(O, false, 7, 5, s, s + 3)
            local c2, n2 = paint(N, false, 7, 5, s, s + 3)
            check("DOTS: the same pixels at scale " .. sc .. ", cell " .. s, same(c1, c2))
            check("DOTS: a call a row at scale " .. sc .. ", cell " .. s, n2 <= math.ceil((s + 3) / math.max(1, T.px(1))) and n2 <= n1, n1 .. "/" .. n2)
            check("DOTS: a panel whose rects are its own: the rects", same(c1, (paint(N, true, 7, 5, s, s + 3))))
            local c4 = paint(O, false, 7.5, 5, s, s)
            check("DOTS: a cell between two pixels (the strip sliding): as before", same(c4, (paint(N, false, 7.5, 5, s, s))))
        end
    end
    local T = { px = function(n) return n end }
    N.T, O.T = T, T
    local _, was = paint(O, false, 0, 0, 22, 22)
    local _, now = paint(N, false, 0, 0, 22, 22)
    check("DOTS: 22 calls for the strip's cell, 242 before", now == 22 and was == 242, now .. "/" .. was)
end

-- ===========================================================================
print("-- LAYER and KEPT")
-- ===========================================================================
do
    local newSrc, oldSrc = both(C .. "Atoms.lua")
    local function layer(src)
        local asked = {}
        local e = setmetatable({}, { __index = _G })
        e.getTimestampMs = function() return NOW end
        e.ISPanel = { new = function() return { initialise = noop, instantiate = noop, javaObject = { setConsumeMouseEvents = noop } } end }
        e.ZeD = { HINT_DELAY_MS = 450, Atoms = { drawPendingHover = noop },
                  Balloon = { warm = function() return e.warm end, redrawHeld = function() asked[#asked + 1] = "held" end, dismiss = noop,
                              draw = function(_, c, a, side, o) asked[#asked + 1] = c.title .. a.x .. "," .. a.y .. side .. tostring(o.key) .. o.since end } }
        run("local padReady = function(_, s, n) return n - s >= 400 end\nlocal _layerA = {}\n" .. cut(src, "function ZeD.Atoms.newHintLayer(win, field)") ..
            cut(src, "function ZeD.Atoms.hushHint(win, field, key)"), e, "layer")
        local win = { getAbsoluteX = function() return 10 end, getAbsoluteY = function() return 20 end }
        return { win = win, l = e.ZeD.Atoms.newHintLayer(win, "_tip"), asked = asked, e = e }
    end
    local N, O = layer(newSrc), layer(oldSrc)
    for i = 1, 600 do
        NOW = NOW + 60
        local r, warm = rnd(20), rnd(9) == 1
        for _, X in ipairs({ N, O }) do
            X.e.warm = warm
            local k = math.floor(i / 20)
            if r > 2 then X.win._tip = { key = "k" .. k, text = "t" .. k, x = 1, y = 2, w = 3, h = 4, side = "r", now = i % 100 > 60 } end
            if i % 97 == 0 then X.e.ZeD.Atoms.hushHint(X.win, "_tip", "k" .. k) end
            X.l:render()
        end
    end
    check("LAYER: 600 frames, the same balloons", table.concat(N.asked, "\n") == table.concat(O.asked, "\n") and #N.asked > 60, #N.asked)
    -- the hover's answers: on the window, and let go with it
    local e = setmetatable({}, { __index = _G })
    local reads = 0
    e.getMouseX, e.getMouseY, e.getTimestampMs = function() return MX end, function() return MY end, function() return NOW end
    e.ZeD, e.ZeD_Window = { Atoms = {} }, {}
    e.UIManager = { getUI = function() reads = reads + 1; return { size = function() return 0 end } end }
    run(cut(newSrc, "local function isWindow(t)") .. cut(newSrc, "function ZeD.Atoms.covered(panel)"), e, "covered")
    local cov = e.ZeD.Atoms.covered
    local w1, w2 = { javaObject = {} }, { javaObject = {} }
    cov(w1); cov(w1)
    check("KEPT: one read of the screen's list while the pointer is still", reads == 1, reads)
    cov(w2)
    check("KEPT: another window: its own answer", reads == 2, reads)
    MX = MX + 1; cov(w1)
    check("KEPT: the pointer moved: asked again", reads == 3, reads)
    NOW = NOW + 31; cov(w1)
    check("KEPT: 30 ms on: asked again", reads == 4, reads)
    local weak = setmetatable({}, { __mode = "k" })
    weak[w1] = true
    w1 = nil
    collectgarbage(); collectgarbage()
    local n = 0
    for _ in pairs(weak) do n = n + 1 end
    check("KEPT: a window gone from the screen is let go", n == 0, n)
    check("KEPT: no list of windows is left in Atoms.lua", not newSrc:find("_hoverSt[", 1, true) and not newSrc:find("_padHelp[", 1, true) and not newSrc:find("_cov[", 1, true))
end

-- ===========================================================================
print("-- HOLD")
-- ===========================================================================
do
    local newSrc, oldSrc = both(C .. "Molecules.lua")
    local function rows(src, frameMs, ms)
        local down, n = false, 0
        local e = setmetatable({}, { __index = _G })
        e.getTimestampMs, e.isMouseButtonDown = function() return NOW end, function() return down end
        e.ZeD = { T = { px = function(v) return v end }, Molecules = {} }
        local SB = {}
        SB.__index = SB
        function SB:new() return setmetatable({ scrollPos = 0 }, SB) end
        SB.setBarSize, SB.draw, SB.handleMouseMove = noop, noop, noop
        function SB:handleMouseDown() self.downPressed = true end
        function SB:handleMouseUp() self.downPressed = false end
        function SB:lineStep() return 0.001 end
        function SB:setScrollPos() n = n + 1 end
        e.ZeD_ScrollbarState = SB
        run("local BAR_REPEAT_MS, BAR_STALE_MS = 300, 200\n" .. cut(src, "function ZeD.Molecules.scrollBar("), e, "bar")
        local panel = { getMouseX = function() return 5 end, getMouseY = function() return 5 end }
        local function frame() NOW = NOW + frameMs; e.ZeD.Molecules.scrollBar(panel, nil, "k", 0, 0, 10, 200, 0, 1000, noop, { step = 20 }) end
        frame(); down = true; frame()
        local first = nil
        for i = 1, math.floor(ms / frameMs) do frame(); if n > 0 and not first then first = i * frameMs end end
        local held = n
        down = false; frame(); frame()
        return held, first, n
    end
    for _, f in ipairs({ 8, 16, 33 }) do
        local n, first, after = rows(newSrc, f, 2300)
        check("HOLD: about 25 rows a second at " .. f .. " ms a frame", n >= 28 and n <= 51, n)
        check("HOLD: the first repeat after the hold's start at " .. f .. " ms a frame", first and first > 300 and first <= 300 + 2 * f, first)
        check("HOLD: let go, it stops", after == n)
    end
    check("HOLD: (it was a row every frame)", (rows(oldSrc, 8, 2300)) > 240)
end

-- ===========================================================================
print("-- FOOT")
-- ===========================================================================
-- things and containers with what the footer asks of them, each ask counted
local ASKS = 0
local EXTRA = { ["Base.Cap0"] = { "Cap1", "Cap2" }, ["Base.Cap1"] = { "Cap0" } }
local function list(t) return { size = function() ASKS = ASKS + 1; return #t end, get = function(_, i) ASKS = ASKS + 1; return t[i + 1] end } end
local function thing(t, w)
    local it = { t = t, w = w, fav = rnd(9) == 1, eq = rnd(12) == 1, unw = rnd(10) == 1 }
    function it:getFullType() ASKS = ASKS + 1; return self.t end
    function it:getClothingItemExtra() ASKS = ASKS + 1; return EXTRA[self.t] and list(EXTRA[self.t]) or nil end
    function it:getModule() return "Base" end
    function it:isFavorite() ASKS = ASKS + 1; return self.fav end
    function it:isEquipped() ASKS = ASKS + 1; return self.eq end
    function it:isUnwanted() ASKS = ASKS + 1; return self.unw end
    function it:getUnequippedWeight() ASKS = ASKS + 1; return self.w end
    function it:isItemType() ASKS = ASKS + 1; return self.t == "Base.T3" end   -- (T3: the key ring)
    function it:hasTag() ASKS = ASKS + 1; return false end
    return it
end
local WEIGHT = {}
local function randomType(kinds)
    local t = rnd(7) == 1 and ("Base.Cap" .. rnd(0, 2)) or ("Base.T" .. rnd(0, kinds or 40))
    WEIGHT[t] = WEIGHT[t] or rnd(1, 8) / 4
    return t
end
local function box(n, room, kind, kinds)
    local c = { things = {}, room = room, kind = kind or "crate" }
    for i = 1, n do local t = randomType(kinds); c.things[i] = thing(t, WEIGHT[t]) end
    local l = list(c.things)
    function c:getItems() return l end
    function c:getType() return self.kind end
    function c:hasRoomFor(_, w) ASKS = ASKS + 1; return w <= self.room end
    function c:isEmpty() return #self.things == 0 end
    function c:isEmptyOrUnwanted() for _, it in ipairs(self.things) do if not it.unw then return false end end; return true end
    function c:getOutermostContainer() return nil end
    function c:getContainingItem() return nil end
    function c:getParent() return nil end
    return c
end
local function ccEnv(src)
    local e = setmetatable({}, { __index = _G })
    local HAND = {}
    e.require, e.getTimestampMs = noop, clock
    e.Events = { OnPreUIDraw = { Add = function(f) HAND[#HAND + 1] = f end } }
    e.moduleDotType = function(m, t) return m .. "." .. t end
    e.getText = function(k) return k end
    e.Translator = { getLanguage = function() return { name = function() return "EN" end } end }
    e.instanceof = function() return false end
    e.getPlayerHotbar = function() return nil end
    e.ItemType, e.ItemTag = {}, {}
    e.isClient = function() return false end
    e.isGamePaused = function() return false end
    e.sorts = 0
    e.ISInventoryPane = { sortItemsByTypeAndWeight = function(_, items)
        e.sorts = e.sorts + 1
        table.sort(items, function(a, b)
            if a.w ~= b.w then return a.w < b.w end
            if a.t ~= b.t then return a.t < b.t end
            return a.id < b.id
        end)
    end }
    e.ISInventoryPage = { GetFloorContainer = function() return e.floor end }
    e.gates = {}
    e.ZeD = {
        T = setmetatable({ px = function(v) return v end, buttonH = 20 }, { __index = function() return COLOR end }),
        tr = function(k, a) return a and (k .. tostring(a)) or k end, playerNumOf = function() return 0 end,
        logOnce = function(k, m) e.err = k .. ": " .. tostring(m) end,
        ContainerGates = { get = function() return nil end, refuses = function(c) return e.gates[c] == true end },
        ItemRules = { filter = function(i) return i end },
        InventoryRenderer = { hardGen = function() return e.gen or 0 end, padMarkCountOf = function() return 0 end, carWindowShut = function() return false end },
        Molecules = { bandH = function() return 30 end, buttonW = function(l) return #l * 6 + 10 end },
        PxIcon = { has = function() return true end },
    }
    e.ZeD_CharacterWindow = { isOpen = function() return true end, getWindow = function() return { _mainContent = e.char } end }
    e.ZeD_WorldWindow = { isOpen = function() return true end, getWindow = function() return { _mainContent = e.world, _containers = e.near } end }
    run(src, e, "ContainerControls.lua")
    e.frame = function() for _, f in ipairs(HAND) do f() end end
    return e
end
local function specOf(content, id)
    for _, m in ipairs(content._cc.moves or {}) do if m.id == id then return m end end
    return {}
end
local function sameSet(a, b)
    a, b = a or {}, b or {}
    for k in pairs(a) do if not b[k] then return false end end
    for k in pairs(b) do if not a[k] then return false end end
    return true
end
do
    local newSrc, oldSrc = both(C .. "ContainerControls.lua")
    local N, O = ccEnv(newSrc), ccEnv(oldSrc)
    local ids = 0
    local function set(inv, crate, near)
        for _, c in ipairs({ inv, crate }) do for _, it in ipairs(c.things) do ids = ids + 1; it.id = ids end end
        local po = { getPlayerNum = function() return 0 end, getInventory = function() return inv end }
        for _, e in ipairs({ N, O }) do
            e.char = { _ccSide = "char", _ccEntry = {}, _playerObj = po, _inventory = inv }
            e.world = { _ccSide = "world", _ccEntry = {}, _playerObj = po, _inventory = crate }
            e.near = {}
            for i, c in ipairs(near) do e.near[i] = { inventory = c, locked = (i % 5 == 0) or nil } end
        end
    end
    local function frames(e, n)
        for _ = 1, n do e.frame(); e.ZeD.ContainerControls.layout(e.char, 400); e.ZeD.ContainerControls.layout(e.world, 400) end
    end
    local lit = 0
    local function compare(what)
        for _, p in ipairs({ { "char", "same" }, { "char", "near" }, { "world", "same" }, { "char", "xfer" }, { "world", "take" } }) do
            local a, b = specOf(N[p[1]], p[2]), specOf(O[p[1]], p[2])
            check("FOOT: " .. p[1] .. " " .. p[2] .. ": lit or not, " .. what, a.enabled == b.enabled and a.enabled ~= nil, tostring(a.enabled) .. "/" .. tostring(b.enabled))
            check("FOOT: " .. p[1] .. " " .. p[2] .. ": the same rows marked, " .. what, sameSet(a.marks, b.marks))
            if b.enabled then lit = lit + 1 end
        end
        check("FOOT: no job left, " .. what, not N.char._cc.kindJob and not N.world._cc.kindJob)
    end
    for round = 1, 60 do
        local near = {}
        local kinds = rnd(3) == 1 and 400 or 40   -- (many kinds: few in common)
        local crate = box(rnd(0, 120), rnd(0, 60), nil, kinds)
        for i = 1, rnd(0, 7) do near[i] = box(rnd(0, 60), ({ 0, rnd(1, 20), 1000 })[rnd(3)], rnd(5) == 1 and "floor" or nil, kinds) end
        near[#near + 1] = crate
        local inv = box(rnd(0, 150), 50, nil, kinds)
        if round % 7 == 0 then near[#near + 1] = inv end
        set(inv, crate, near)
        TICK = 0
        frames(O, 3)
        frames(N, 3)
        compare("the clock standing, round " .. round)
        -- the same, the clock running: the job goes over frames
        set(inv, crate, near)
        TICK = 1
        frames(N, 160)
        TICK = 0
        frames(O, 3)
        compare("over frames, round " .. round)
    end
    check("FOOT: no error on the way", N.err == nil and N.char._cc.lastErr == nil and O.char._cc.lastErr == nil, tostring(N.err) .. " " .. tostring(N.char._cc.lastErr))
    check("FOOT: (most were lit, some were not)", lit > 200 and lit < 600, lit)
    -- a big one: how much one frame asks
    local inv, crate, near = box(500, 50), box(900, 60), {}
    for i = 1, 9 do near[i] = box(200, i % 2 == 0 and 15 or 500) end
    set(inv, crate, near)
    TICK = 0
    ASKS = 0; frames(O, 1)
    local whole = ASKS
    TICK = 1
    local worst, first = 0, nil
    for i = 1, 3000 do
        ASKS = 0; frames(N, 1)
        if i == 1 then first = ASKS elseif ASKS > worst then worst = ASKS end
        if not N.char._cc.kindJob and not N.world._cc.kindJob and i > 5 then break end
    end
    TICK = 0
    frames(O, 2); frames(N, 3)
    compare("a full crate and nine containers near")   -- (the clock runs out every 16 things here: the most frames it can take)
    check("FOOT: no frame asks a tenth of what one did", worst * 10 < whole and first * 4 < whole, worst .. ", first " .. first .. ", was " .. whole)
    print("   asks of the game in one frame: " .. whole .. " before; now " .. first .. " on the first, " .. worst .. " at most after")
    -- nothing changed: the same row, so the kept drawing (keyed on it) stays
    frames(N, 3)
    local mv, ob, bt = N.char._cc.moves, N.char._cc.objs, N.char._cc.bottom
    local made, builds, at = 0, 0, N.char._cc.frame
    for _ = 1, 40 do
        NOW = NOW + 500
        frames(N, 2)
        if N.char._cc.bottom ~= bt then made = made + 1; bt = N.char._cc.bottom end
        if N.char._cc.frame ~= at then builds = builds + 1; at = N.char._cc.frame end
    end
    check("FOOT: 20 seconds with nothing changed: the row stays the same one", builds >= 5 and made == 0 and N.char._cc.moves == mv and N.char._cc.objs == ob, made .. " of " .. builds)
    -- a kind goes away: greyed, laid out again
    local function empty(c) while #c.things > 0 do table.remove(c.things) end end
    empty(crate)
    for _, c in ipairs(near) do empty(c) end
    NOW = NOW + 4000
    frames(N, 200); frames(O, 5)
    compare("the crate emptied")
    check("FOOT: a button that went grey is a new row", N.char._cc.bottom ~= bt)
    -- containers with no room for anything: the game's sort, which no slice can cut, is not asked
    set(box(200, 50), box(50, 0), { box(80, 0), box(80, 0.1), box(80, 0.2) })
    N.sorts, O.sorts = 0, 0
    frames(N, 5); frames(O, 5)
    compare("full containers near")
    check("FOOT: full containers: no order worked out", N.sorts == 0 and O.sorts > 0, N.sorts .. "/" .. O.sorts)
    -- the list goes off the screen with its job half done, and comes back to things that changed: the old job does not
    -- end on what it read then
    local sack = box(400, 50)
    set(sack, box(600, 60), { box(300, 900), box(300, 900) })
    TICK = 1
    frames(N, 6)
    local half = N.char._cc.kindJob
    check("FOOT: (a job half done)", half ~= nil and half.i > 0)
    for i = #sack.things, 1, -1 do if i % 2 == 0 then sack.things[i] = thing("Base.T0", 1); ids = ids + 1; sack.things[i].id = ids end end
    NOW = NOW + 900   -- (as many things as before, no event: nothing but the gap tells)
    frames(N, 2)
    check("FOOT: back on the screen: the job starts over", N.char._cc.kindJob ~= half and N.char._cc.kindNext == nil)
    check("FOOT: back on the screen: no mark from before", specOf(N.char, "same").marks == nil and specOf(N.char, "near").marks == nil)
    for _ = 1, 3000 do frames(N, 1); if not N.char._cc.kindJob and not N.world._cc.kindJob then break end end
    TICK = 0
    frames(O, 5)
    compare("a list that was away")
    -- things keep landing: the job is not started over for ever
    set(box(400, 50), box(600, 60), { box(300, 900), box(300, 900) })
    frames(N, 1)
    TICK = 1
    local done, last = 0, nil
    for i = 1, 400 do
        if i % 10 == 0 then
            local it = thing(randomType(), 1)
            ids = ids + 1; it.id = ids
            N.world._inventory.things[#N.world._inventory.things + 1] = it
        end
        frames(N, 1)
        local got = N.char._cc.kindGot
        if got and got.same and got.same ~= last then last = got.same; done = done + 1 end
    end
    check("FOOT: with things landing all the time the marks still come round", done >= 2, done)
    TICK = 0
    -- another container on show: no mark of the last one; a side that refuses: grey
    frames(N, 300)
    local old = specOf(N.world, "same").marks
    local other = box(900, 60)
    TICK = 5
    N.world._inventory = other
    frames(N, 2)
    local m = specOf(N.world, "same").marks
    local stale = false
    for it in pairs(m or {}) do if old[it] then stale = true end end
    check("FOOT: another container: the last one's marks are gone at once", old ~= nil and not stale)
    TICK = 0
    NOW = NOW + 1000
    frames(N, 200)
    O.world._inventory = other
    N.gates[other], O.gates[other] = true, true
    NOW = NOW + 4000
    frames(N, 5); frames(O, 5)
    check("FOOT: a side that refuses things: grey, as before", specOf(N.char, "same").enabled == false and specOf(O.char, "same").enabled == false
        and specOf(N.char, "near").enabled == specOf(O.char, "near").enabled)
    -- a mod's button that changes its words is a new row; one with no id gets one
    local label = "Search"
    N.ZeD.ContainerControls.addProvider("mod", function(side) if side == "world" then return { { label = label, enabled = true, run = noop } } end end)
    N.gates[other] = nil
    N.world._cc.frame = -1000; frames(N, 3)
    local bt2 = N.world._cc.bottom
    check("FOOT: a mod's button with no id has one", N.world._cc.objs[1] and N.world._cc.objs[1].id == "mod:1")
    N.world._cc.frame = -1000; frames(N, 3)
    check("FOOT: it says the same: the same row", N.world._cc.bottom == bt2)
    -- (the row that stays runs what its maker made last, on what is there now)
    local ran, made2, held2 = nil, 0, nil
    N.ZeD.ContainerControls.addProvider("mod", function(side)
        if side ~= "world" then return end
        made2 = made2 + 1
        local mine, got2 = made2, {}
        held2 = got2
        return { { label = label, enabled = true, run = function() ran = mine end, marks = got2 } }
    end)
    N.world._cc.frame = -1000; frames(N, 3)
    N.world._cc.objs[1].run()
    check("FOOT: the same row runs its newest press", ran == made2 and made2 >= 1, tostring(ran) .. "/" .. made2)
    check("FOOT: the same row marks its newest things", held2 ~= nil and N.world._cc.objs[1].marks == held2)
    check("FOOT: and it is the same row still", N.world._cc.bottom == bt2)
    label = "Stop"
    N.world._cc.frame = -1000; frames(N, 3)
    check("FOOT: it says something else: a new row", N.world._cc.bottom ~= bt2 and N.world._cc.objs[1].label == "Stop")

    -- =======================================================================
    print("-- RING")
    -- =======================================================================
    local function ring(e)
        local stops = {}
        e.ZeD.Input = { Focus = { setRingZoneElements = function(_, zn, els, seat)
            local s = { zn, tostring(seat) }
            for _, el in ipairs(els) do s[#s + 1] = el.id .. el.x .. "," .. el.y .. "," .. el.w end
            stops[#stops + 1] = NOW .. table.concat(s, ";")
        end, setZoneFocusable = noop } }
        return stops
    end
    local rn, ro = ring(N), ring(O)
    local wn, wo = { _focusRing = {} }, { _focusRing = {} }
    local cn = { _ccSide = "char", _cc = { bottom = {} }, getX = noop, getWidth = noop }
    local co = { _ccSide = "char", _cc = { bottom = {} }, getX = noop, getWidth = noop }
    local hits = {}
    for _ = 1, 500 do
        NOW = NOW + 1
        local r = rnd(12)
        if r == 1 then hits = {}; for k = 1, rnd(0, 6) do hits[k] = { key = "k" .. rnd(9), x = rnd(50), y = 4, w = 20, h = 20 } end
        elseif r == 2 and hits[1] then hits[1].x = rnd(50)
        elseif r == 3 and hits[2] then hits[2].w = rnd(20, 22)
        elseif r == 4 and hits[1] then hits[1].y = rnd(3, 5)
        elseif r == 5 and hits[1] then hits[#hits].key = "k" .. rnd(9)
        elseif r == 6 then
            local on = rnd(2) == 1
            cn._cc.bottom, co._cc.bottom = on and {} or nil, on and {} or nil
        end
        cn._cc.hits, co._cc.hits = hits, hits
        N.ZeD.ContainerControls.syncFocus(wn, cn)
        O.ZeD.ContainerControls.syncFocus(wo, co)
    end
    check("RING: 500 frames, the same stops made on the same frames", table.concat(rn, "\n") == table.concat(ro, "\n") and #rn > 50 and #rn < 450, #rn .. "/" .. #ro)
end

-- ===========================================================================
print("-- WHEEL")
-- ===========================================================================
do
    local newSrc = readFile(C .. "ZeD_QuickWheel.lua")
    local e = setmetatable({}, { __index = _G })
    local asks = 0
    e.require, e.getText = noop, function(k) return k end
    e.ItemTag, e.MoodleType, e.FluidCategory = { SMOKABLE = 1, CONSUMABLE = 2 }, {}, {}
    e.instanceof = function(it, k) asks = asks + 1; return it.is == k end
    e.ZeD = {}
    run(newSrc, e, "ZeD_QuickWheel.lua")
    local Q = e.ZeD.QuickWheel
    local kinds = { "Food", "Literature", "Item" }
    local p = {}
    function p:getMoodles() return { getMoodleLevel = function() return p.full and 4 or 0 end } end
    function p:isKnownPoison(it) return it.poison end
    function p:tooDarkToRead() return p.dark end
    function p:getVehicle() return nil end
    local bad, more, less, yes = 0, 0, 0, 0
    for _ = 1, 300 do
        local things = {}
        for i = 1, rnd(0, 14) do
            local k = kinds[rnd(3)]
            local it = { is = rnd(5) == 1 and "DrainableComboItem" or k, k = k, hung = rnd(2) == 1 and -1 or 0, poison = rnd(3) == 1, tag = rnd(3) }
            function it:getCategory() asks = asks + 1; return self.k end
            function it:hasTag(t) asks = asks + 1; return self.tag == t end
            function it:getFullType() return self.k end
            function it:getHungChange() return self.hung end
            function it:isBurnt() return false end
            function it:getRequireInHandOrInventory() return nil end
            things[i] = it
        end
        local inv = { getItems = function() return { size = function() return #things end, get = function(_, i) return things[i + 1] end } end }
        function p:getInventory() return inv end
        p.full, p.dark = rnd(6) == 1, rnd(6) == 1
        local all = Q.carried(p)
        for _, id in ipairs({ "eat", "drink", "smoke", "pills", "read" }) do
            local g = Q.group(id)
            asks = 0; local n = #Q.collect(p, g); more = more + asks
            asks = 0; local any = Q.any(p, g, all); less = less + asks
            if any then yes = yes + 1 end
            if any ~= (n > 0) or Q.any(p, g) ~= any then bad = bad + 1 end
        end
    end
    check("WHEEL: the same yes or no on 1,500 asks", bad == 0 and yes > 300 and yes < 1200, bad .. ", yes " .. yes)
    check("WHEEL: in fewer asks of the game", less < more, less .. "/" .. more)
    local ring = cut(readFile(C .. "ZeD_DpadWheels.lua"), "D.B.character = function(p, pn)")
    check("WHEEL: the Character ring sorts no list as it opens", ring:find("local weapons, eat, drink = H.hasWeapon(p), H.hasQuick(p, \"eat\", all)", 1, true) ~= nil)
end

-- ===========================================================================
print("-- ESCAPE")
-- ===========================================================================
do
    local newSrc = readFile(C .. "Overrides/Prompts.lua")
    local block = cut(newSrc, "    if not pauseUp and not dragUp and isEscape(key) and ZeD.EscapeTakers then", "\n    end\n")
    local logged, asked, paused = 0, {}, 0
    local e = setmetatable({ ZeD = { logOnce = function() logged = logged + 1 end }, paused = function() paused = paused + 1 end }, { __index = _G })
    local press = run("return function(key)\nlocal pauseUp, dragUp = false, false\nlocal function isEscape() return true end\n" .. block ..
        "\npaused()\nend", e, "escape")
    e.ZeD.EscapeTakers = { a = function() asked[#asked + 1] = "a"; error("boom") end, b = function() asked[#asked + 1] = "b"; return false end }
    press(1)
    check("ESCAPE: the one beside the one that failed is asked too", #asked == 2 and logged == 1, #asked)
    check("ESCAPE: none took it: the pause menu has the key", paused == 1, paused)
    e.ZeD.EscapeTakers.c = function() return true end
    press(1)
    check("ESCAPE: one that takes it keeps it", paused == 1, paused)
    local F = readFile(C .. "Input/FocusManager.lua")
    check("ESCAPE: a paused game works the focus asked for a tick later", F:find("if ok and sp == 0 then _onTick(); _focusSoonTick() end", 1, true) ~= nil)
end

-- ===========================================================================
print("-- BOX")
-- ===========================================================================
do
    local newSrc = readFile("42/media/lua/shared/ZeD/Scale.lua")
    local sets = {}
    local e = setmetatable({ ZeD = {}, X = { entryFont = function() return nil end } }, { __index = _G })
    run(cut(newSrc, "function X.fitEntry(entry)"), e, "fit")
    local tb = { javaObject = { setTextRGBA = function(_, r, g, b, a) sets[#sets + 1] = r .. "," .. g .. "," .. b .. "," .. a end, setPlaceholderTextRGBA = noop } }
    local c = { r = 0.1, g = 0.2, b = 0.3, a = 1 }
    e.ZeD.T = { text = c, textDim = c }
    for _ = 1, 10 do e.X.fitEntry(tb) end
    check("BOX: set once", #sets == 1, #sets)
    for _, k in ipairs({ "r", "g", "b", "a" }) do
        local n = #sets
        c[k] = c[k] / 2
        e.X.fitEntry(tb); e.X.fitEntry(tb)
        check("BOX: " .. k .. " changed: set again, once", #sets == n + 1)
    end
    local n = #sets
    tb.zedDrawsText = true
    e.X.fitEntry(tb); e.X.fitEntry(tb)
    check("BOX: the owner draws the words: the box's are hidden", #sets == n + 1 and sets[#sets]:sub(-2) == ",0", sets[#sets])
end

print("speed_menus_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
