-- ZeDUI/tools/qa/draw_cheaper_292_sim.lua  (Dec 6 2026, Build; punch 292, the director: "Cheaper to draw.")
-- The window pieces drawn dot by dot or row by row, now one textured draw each, painted both ways at many UI scales
-- and compared pixel by pixel (colors blended in draw order, as the screen does), with no game running:
--   RIDGE   ZeD.Atoms.drawResizeRidges (the grow box's three ridges and their shadows), the real AtomExtensions.lua
--           as it was (BASE) and as it is: the same pixels; with the line textures, a few draws in place of dozens
--   GROW    Organisms' own drawRidges (the lit grow box and the bottom-left corner's mirrored one), cut from the real
--           file both ways: the same pixels, lit and mirrored too
--   CLOSE   ZeD.Atoms.drawCloseBox's X: the same pixels, plain and hovered
--   STRIPE  ZeD.Atoms.hStripes against the rows it stands for; the window title bar (Organisms) and the
--           pop-up title bar (Molecules) hand it their rows (read from the source)
--   EDGE    the belt's inkEdge (cut from ZeD_Belt.lua both ways): the same pixels at every hairline width
--   METER   the belt's bars read ItemMeter's kept answer (ofStack), as the lists' do (read from the source)
--   NOTEX   a panel whose rects are its own (a fade) and a game with no line textures: the rects, as before
-- The textures' own pixels are worked out here by the rule make_line_tex.py draws them by (and checks them against).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/draw_cheaper_292_sim.lua [BASE: a revision, default HEAD]
-- It prints FAIL lines, the draw counts, and a last line "draw_cheaper_292_sim: N checks, M failed"; exits 1 on a
-- failure.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]draw_cheaper_292_sim%.lua$", "")
local BASE = (arg and arg[1]) or "HEAD"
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
local DIR = "42/media/lua/client/ZeD/"
local floor = math.floor

-- ---------------------------------------------------------------------------
-- the textures' pixels, by make_line_tex.py's rule
-- ---------------------------------------------------------------------------
local _stair = {}
local function stairLit(u, d, mirror)
    local k = u .. ":" .. d .. ":" .. tostring(mirror)
    local e = _stair[k]
    if e then return e end
    e = {}
    local steps = floor(d / u)
    for s = 0, steps do
        local fl = floor(d * s / steps)
        local ce = -floor(-d * s / steps)
        local x, y = fl, d - ce
        if mirror then x = d - x end
        for i = 0, u - 1 do for j = 0, u - 1 do e[(x + i) .. "," .. (y + j)] = true end end
    end
    _stair[k] = e
    return e
end
local TEX = {}
TEX["media/textures/ZeD/lines/stair.png"] = function(X, Y)
    if X < 0 or Y < 0 or X >= 384 or Y >= 47 * 48 then return false end
    local cb, d = floor(X / 48), floor(Y / 48) + 1
    local mirror, u = cb >= 4, cb % 4 + 1
    if d < u or d > 48 - u then return false end
    return stairLit(u, d, mirror)[(X % 48) .. "," .. (Y % 48)] == true
end
TEX["media/textures/ZeD/lines/seg_v.png"] = function(X, Y)
    if X < 0 or Y < 0 or X >= 256 or Y >= 1024 then return false end
    local g, c = floor(X / 64) + 1, X % 64 + 1
    return Y % (c + g) < g
end

-- ---------------------------------------------------------------------------
-- a canvas that blends in draw order, and the panels that paint on it
-- ---------------------------------------------------------------------------
local canvas, counts
local function reset() canvas, counts = {}, { rect = 0, tex = 0, border = 0 } end
local function blend(x, y, a, r, g, b)
    local k = x .. "," .. y
    local c = canvas[k] or { 0.3, 0.3, 0.3 }
    canvas[k] = { c[1] * (1 - a) + r * a, c[2] * (1 - a) + g * a, c[3] * (1 - a) + b * a }
end
local function paintRect(x, y, w, h, a, r, g, b)
    for i = x, x + w - 1 do for j = y, y + h - 1 do blend(i, j, a, r, g, b) end end
end
local function same(c1, c2)
    for k, v in pairs(c1) do
        local o = c2[k] or { 0.3, 0.3, 0.3 }
        for i = 1, 3 do if math.abs(v[i] - o[i]) > 1e-9 then return false, k end end
    end
    for k, v in pairs(c2) do
        if not c1[k] then
            for i = 1, 3 do if math.abs(v[i] - 0.3) > 1e-9 then return false, k end end
        end
    end
    return true
end

ISUIElement = {}
function ISUIElement:drawRect(x, y, w, h, a, r, g, b) counts.rect = counts.rect + 1; paintRect(x, y, w, h, a, r, g, b) end
function ISUIElement:drawRectBorder(x, y, w, h, a, r, g, b)
    counts.border = counts.border + 1
    paintRect(x, y, 1, h, a, r, g, b); paintRect(x + 1, y, w - 2, 1, a, r, g, b)
    paintRect(x + w - 1, y, 1, h, a, r, g, b); paintRect(x + 1, y + h - 1, w - 2, 1, a, r, g, b)
end
local JO = {}
function JO:DrawSubTextureRGBA(tex, sx, sy, sw, sh, dx, dy, dw, dh, r, g, b, a)
    counts.tex = counts.tex + 1
    local lit = TEX[tex.path]
    for i = 0, dw - 1 do
        for j = 0, dh - 1 do
            if lit(sx + floor(i * sw / dw), sy + floor(j * sh / dh)) then blend(dx + i, dy + j, a, r, g, b) end
        end
    end
end
local function texPanel() return setmetatable({ javaObject = JO }, { __index = ISUIElement }) end
local function ownPanel()   -- (a panel whose rects are its own, as a fade's: no textures)
    local p = setmetatable({ javaObject = JO }, { __index = ISUIElement })
    p.drawRect = function(self, ...) return ISUIElement.drawRect(self, ...) end
    return p
end
local texOn = true
Texture = { getSharedTexture = function(path) if not texOn then return nil end; return { path = path } end }

-- ---------------------------------------------------------------------------
-- the tokens at a scale, and the code both ways
-- ---------------------------------------------------------------------------
local function tokens(sc)
    local hair = math.max(1, floor(sc + 0.5))
    return {
        px = function(n) return floor(n * sc + 0.5) end, hair = hair, scale = sc,
        textDim = { r = 0.6, g = 0.62, b = 0.64, a = 1 }, base = { r = 0.1, g = 0.1, b = 0.12, a = 1 },
        accent = { r = 0.83, g = 0.57, b = 0.16, a = 1 }, surf2 = { r = 0.16, g = 0.16, b = 0.18, a = 0.92 },
        borderS = { r = 0.4, g = 0.4, b = 0.42, a = 1 }, hover = { r = 1, g = 1, b = 1, a = 0.12 },
        ridgeLightA = 0.6, ridgeDarkA = 0.5,
    }
end
local function loadAtoms(src, name)
    local env = setmetatable({ ZeD = { Atoms = {} } }, { __index = _G })
    local fn = assert(loadstring(src, "@" .. name))
    setfenv(fn, env)
    fn()
    return env
end
local newSrc, oldSrc = readFile(DIR .. "AtomExtensions.lua"), gitShow(DIR .. "AtomExtensions.lua")
check("BASE " .. BASE .. " has AtomExtensions.lua", oldSrc ~= "", "git show failed")
local NEW, OLD = loadAtoms(newSrc, "new"), loadAtoms(oldSrc, "old")
-- a local function cut from a file's source, loaded into env
local function cut(src, head, env, ret)
    local a = src:find(head, 1, true)
    if not a then return nil end
    local b = src:find("\nend\n", a, true)
    local fn = assert(loadstring(src:sub(a, b + 4) .. "return " .. ret, "@cut:" .. ret))
    setfenv(fn, env)
    return fn()
end

-- paint f(panel) on a fresh canvas; the canvas and the counts
local function paint(panelOf, f)
    reset()
    f(panelOf())
    return canvas, counts
end

local SCALES = {}
for i = 10, 70 do SCALES[#SCALES + 1] = i * 0.05 end   -- (0.5 to 3.5: 1280x800 at 0.75, 1080p 1, 4K 1.75, Large text)
SCALES[#SCALES + 1] = 1.75 * 1.15
SCALES[#SCALES + 1] = 0.75 * 1.15

-- ===========================================================================
-- RIDGE and CLOSE
-- ===========================================================================
local tally = {}
local function tallyAdd(k, n) tally[k] = (tally[k] or 0) + n end
for _, sc in ipairs(SCALES) do
    local T = tokens(sc)
    NEW.ZeD.T, OLD.ZeD.T = T, T
    for _, units in ipairs({ 14, 15, 16, 18 }) do
        local size = T.px(units)
        local c1, n1 = paint(texPanel, function(p) OLD.ZeD.Atoms.drawResizeRidges(p, 7, 5, size) end)
        c1 = canvas; local old = { rect = n1.rect }
        local c2, n2 = paint(texPanel, function(p) NEW.ZeD.Atoms.drawResizeRidges(p, 7, 5, size) end)
        local ok, at = same(c1, c2)
        check("RIDGE: the same pixels at scale " .. sc .. ", size " .. size, ok, at)
        if units == 14 then tallyAdd("ridge old " .. sc, old.rect); tallyAdd("ridge new " .. sc, n2.rect + n2.tex) end
        local c3 = paint(ownPanel, function(p) NEW.ZeD.Atoms.drawResizeRidges(p, 7, 5, size) end)
        check("NOTEX: ridges on a panel with its own rects: the same pixels, rects", (same(c1, c3)) and counts.tex == 0)
    end
    for _, sz in ipairs({ T.px(9), T.px(11), T.px(12), T.px(14) }) do
        for _, hov in ipairs({ false, true }) do
            local c1, n1 = paint(texPanel, function(p) OLD.ZeD.Atoms.drawCloseBox(p, 3, 4, sz, hov) end)
            local oldN = n1.rect + n1.border * 4
            c1 = canvas
            local c2, n2 = paint(texPanel, function(p) NEW.ZeD.Atoms.drawCloseBox(p, 3, 4, sz, hov) end)
            local ok, at = same(c1, c2)
            check("CLOSE: the same pixels at scale " .. sc .. ", size " .. sz .. (hov and ", hovered" or ""), ok, at)
            if not hov and sz == T.px(12) then tallyAdd("close old " .. sc, oldN); tallyAdd("close new " .. sc, n2.rect + n2.tex + n2.border * 4) end
        end
    end
end

-- ===========================================================================
-- GROW (Organisms' drawRidges, cut both ways)
-- ===========================================================================
local orgNew, orgOld = readFile(DIR .. "Organisms.lua"), gitShow(DIR .. "Organisms.lua")
local HEAD_R = "local function drawRidges(p, x, y, size, lt, la, mirror)"
local rNew = cut(orgNew, HEAD_R, setmetatable({ ZeD = NEW.ZeD }, { __index = _G }), "drawRidges")
local rOld = cut(orgOld, HEAD_R, setmetatable({ ZeD = OLD.ZeD }, { __index = _G }), "drawRidges")
check("GROW: drawRidges found in both Organisms.lua", rNew ~= nil and rOld ~= nil)
if rNew and rOld then
    for _, sc in ipairs(SCALES) do
        local T = tokens(sc)
        NEW.ZeD.T, OLD.ZeD.T = T, T
        for _, mirror in ipairs({ false, true }) do
            for _, lit in ipairs({ false, true }) do
                local size = T.px(14)
                local lt, la = lit and T.accent or T.textDim, lit and 1 or 0.6
                paint(texPanel, function(p) rOld(p, 20, 9, size, lt, la, mirror) end)
                local c1, oldN = canvas, counts.rect
                paint(texPanel, function(p) rNew(p, 20, 9, size, lt, la, mirror) end)
                local ok, at = same(c1, canvas)
                check("GROW: the same pixels at scale " .. sc .. (mirror and ", mirrored" or "") .. (lit and ", lit" or ""), ok, at)
                if not lit then tallyAdd("grow" .. (mirror and "M" or "") .. " old " .. sc, oldN); tallyAdd("grow" .. (mirror and "M" or "") .. " new " .. sc, counts.rect + counts.tex) end
                paint(ownPanel, function(p) rNew(p, 20, 9, size, lt, la, mirror) end)
                check("NOTEX: Organisms' ridges on a panel with its own rects: the same", (same(c1, canvas)) and counts.tex == 0)
            end
        end
    end
end

-- ===========================================================================
-- STRIPE
-- ===========================================================================
for _, sc in ipairs(SCALES) do
    local T = tokens(sc)
    NEW.ZeD.T = T
    for _, units in ipairs({ 17, 20, 22, 26 }) do
        local tbH = T.px(units)
        for _, seg in ipairs({ { 0, 300 }, { 37, 12 }, { 120, 1 } }) do
            local y0, y1, pitch, sh = 3 + T.px(2), 3 + tbH - T.px(2), T.px(4), T.px(1)
            paint(texPanel, function(p) for sy = y0, y1, pitch do p:drawRect(seg[1], sy, seg[2], sh, 0.35, 0.2, 0.2, 0.22) end end)
            local c1, oldN = canvas, counts.rect
            paint(texPanel, function(p) NEW.ZeD.Atoms.hStripes(p, seg[1], seg[2], y0, y1, pitch, sh, 0.35, 0.2, 0.2, 0.22) end)
            local ok, at = same(c1, canvas)
            check("STRIPE: the same pixels at scale " .. sc .. ", bar " .. tbH, ok, at)
            check("STRIPE: ... one draw", counts.rect + counts.tex == 1 or oldN <= 1, counts.rect + counts.tex)
        end
    end
end
check("STRIPE: the window title bar hands its runs to hStripes",
    orgNew:find("local sh, sy0, sy1, pitch = T.px(1), T.px(2), tbH - T.px(2), T.px(4)", 1, true) ~= nil
    and select(2, orgNew:gsub("HS%(self, x0, ", "")) == 3)
local molNew = readFile(DIR .. "Molecules.lua")
check("STRIPE: the pop-up title bar too",
    molNew:find("A.hStripes(panel, x, w, y + T.px(2), y + tbH - T.px(2), T.px(4), T.px(1), stripeA,", 1, true) ~= nil)

-- ===========================================================================
-- EDGE (the belt's inkEdge, cut both ways)
-- ===========================================================================
local beltNew, beltOld = readFile(DIR .. "ZeD_Belt.lua"), gitShow(DIR .. "ZeD_Belt.lua")
local INK = { r = 0.05, g = 0.05, b = 0.05, a = 1 }
local function beltEnv(T) return setmetatable({ ZeD = { T = T }, INK = INK }, { __index = _G }) end
for _, sc in ipairs(SCALES) do
    local T = tokens(sc)
    local eNew = cut(beltNew, "local function inkEdge(p, x, y, w, h, c)", beltEnv(T), "inkEdge")
    local eOld = cut(beltOld, "local function inkEdge(p, x, y, w, h, c)", beltEnv(T), "inkEdge")
    for _, box in ipairs({ { 40, 38 }, { 12, 9 }, { T.px(36), T.px(44) }, { 3, 3 } }) do
        for _, c in ipairs({ nil, { r = 0.9, g = 0.5, b = 0.1, a = 0.7 } }) do
            paint(texPanel, function(p) eOld(p, 5, 6, box[1], box[2], c) end)
            local c1, oldN = canvas, counts.rect + counts.border * 4
            paint(texPanel, function(p) eNew(p, 5, 6, box[1], box[2], c) end)
            local ok, at = same(c1, canvas)
            check("EDGE: the same pixels at scale " .. sc .. ", box " .. box[1] .. "x" .. box[2], ok, at)
            check("EDGE: ... no more Java calls", counts.rect + counts.border * 4 <= oldN)
        end
    end
end

-- ===========================================================================
-- METER
-- ===========================================================================
check("METER: the belt's bars read ItemMeter's kept answer",
    beltNew:find("if IM.ofStack then kind, f = IM.ofStack(item, nil) else kind, f = IM.of(item) end", 1, true) ~= nil)

-- ===========================================================================
-- NOTEX: no textures in the game
-- ===========================================================================
texOn = false
do
    local env = loadAtoms(newSrc, "new-notex")
    local T = tokens(1.75)
    env.ZeD.T, OLD.ZeD.T = T, T
    paint(texPanel, function(p) OLD.ZeD.Atoms.drawResizeRidges(p, 7, 5, T.px(14)); OLD.ZeD.Atoms.drawCloseBox(p, 40, 4, T.px(12)) end)
    local c1 = canvas
    paint(texPanel, function(p) env.ZeD.Atoms.drawResizeRidges(p, 7, 5, T.px(14)); env.ZeD.Atoms.drawCloseBox(p, 40, 4, T.px(12)) end)
    check("NOTEX: no line textures: the same pixels, rects", (same(c1, canvas)) and counts.tex == 0)
end
texOn = true

-- the counts at the scales the windows are played at
for _, sc in ipairs({ 0.75, 1, 1.75 }) do
    print(string.format("draws at scale %.2f: grow box ridges %d -> %d, corner ridges %d -> %d, close box %d -> %d",
        sc, tally["ridge old " .. sc] or -1, tally["ridge new " .. sc] or -1, tally["growM old " .. sc] or -1,
        tally["growM new " .. sc] or -1, tally["close old " .. sc] or -1, tally["close new " .. sc] or -1))
end

print("draw_cheaper_292_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
