-- ZeD-UI/42/media/lua/client/ZeD/AtomExtensions.lua
-- ============================================================================
-- ATOM EXTENSIONS — client; atoms.
-- Draw helpers the organisms need beyond Atoms.lua: disclosure triangles,
-- groove dividers, bevel panels, the context-menu primitives.
-- Require this AFTER Atoms.lua — it adds onto the same ZeD.Atoms table.
-- ============================================================================

ZeD = ZeD or {}
ZeD.Atoms = ZeD.Atoms or {}

-- ---------------------------------------------------------------------------
-- ROUNDED RECT HELPERS — shared by all button-like elements
-- System 7 corner: 2 inset rows per corner.
-- Row 0: 2px inset, Row 1: 1px inset, then full width.
-- ---------------------------------------------------------------------------
-- Design units; the corner is pixel art on the hairline grid: row r spans [r * T.hair, (r + 1) * T.hair), so every
-- step is the same size at any scale (on T.px(r) edges the two rows came out 2 and 1 px tall at 1.5)
local ROUND_RADIUS = {2, 1}

--- Draw a filled rounded rectangle
function ZeD.Atoms.fillRounded(panel, x, y, w, h, r, g, b, a)
    local u = ZeD.T.hair
    for i, inset in ipairs(ROUND_RADIUS) do
        local ix = inset * u
        panel:drawRect(x + ix, y + (i - 1) * u, w - ix * 2, u, a, r, g, b)
        panel:drawRect(x + ix, y + h - i * u, w - ix * 2, u, a, r, g, b)
    end
    local midTop = #ROUND_RADIUS * u
    local midH   = h - midTop * 2
    if midH > 0 then
        panel:drawRect(x, y + midTop, w, midH, a, r, g, b)
    end
end

--- Draw a 1px rounded border outline
function ZeD.Atoms.borderRounded(panel, x, y, w, h, r, g, b, a)
    local u = ZeD.T.hair
    for i, inset in ipairs(ROUND_RADIUS) do
        local row = i - 1
        local ix = inset * u
        panel:drawRect(x + ix, y + row * u,           w - ix * 2, u, a, r, g, b)
        panel:drawRect(x + ix, y + h - (row + 1) * u, w - ix * 2, u, a, r, g, b)
    end
    local midTop = #ROUND_RADIUS * u
    local midH   = h - midTop * 2
    if midH > 0 then
        panel:drawRect(x,         y + midTop, u, midH, a, r, g, b)
        panel:drawRect(x + w - u, y + midTop, u, midH, a, r, g, b)
    end
end

--- System 7 double border: outer 1px + 1px gap + inner 1px
-- ROUND_RADIUS {2,1} means outer top rows at y+0..y+1, sides start at y+2.
-- Inner offset: x+2 keeps 1px side gap; y+3 keeps 1px gap after outer's y+1 row.
function ZeD.Atoms.borderDoubleRounded(panel, x, y, w, h, r, g, b, a)
    local u = ZeD.T.hair   -- on the same hairline grid as the corners
    ZeD.Atoms.borderRounded(panel, x, y, w, h, r, g, b, a)
    ZeD.Atoms.borderRounded(panel, x + 2 * u, y + 3 * u, w - 4 * u, h - 6 * u, r, g, b, a)
end

-- ---------------------------------------------------------------------------
-- BEVEL PANELS — the radio chassis look.
-- recessedPanel = inset look. Top + left painted in `hi` (the DARK bevel — a
-- shadow cast by the chassis edge above the recess); bottom + right in `sh`
-- (the LIGHT bevel — light catching the lower lip of the recess). Mirrors
-- the dark-grey control panels carved into the silver Premium chassis.
--
-- raisedPanel = inverted bevel. Top + left = light, bottom + right = dark.
-- For chassis areas that sit PROUD of the surrounding surface (the brand-bar
-- silver pill, optional control groups). Same call shape so callers can swap
-- one for the other without rearguments.
--
-- Both atoms paint solid bg + 1px four-edge bevel. Caller provides the colors;
-- typical usage `ZeD.Atoms.recessedPanel(p, x, y, w, h, T.radio.pt.recessedBg,
-- T.radio.pt.recessedHi, T.radio.pt.recessedSh)`.
-- ---------------------------------------------------------------------------

--- Filled rectangle with 4-edge inset bevel (top+left dark, bottom+right light).
function ZeD.Atoms.recessedPanel(panel, x, y, w, h, bgColor, hiColor, shColor)
    local T = ZeD.T
    if w <= 0 or h <= 0 then return end
    if bgColor then
        panel:drawRect(x, y, w, h, bgColor.a or 1.0, bgColor.r, bgColor.g, bgColor.b)
    end
    if hiColor then
        -- Top edge (1px across full width)
        panel:drawRect(x, y, w, T.px(1), hiColor.a or 1.0, hiColor.r, hiColor.g, hiColor.b)
        -- Left edge (1px down full height — overlaps top corner harmlessly)
        panel:drawRect(x, y, T.px(1), h, hiColor.a or 1.0, hiColor.r, hiColor.g, hiColor.b)
    end
    if shColor then
        -- Bottom edge
        panel:drawRect(x, y + h - T.px(1), w, T.px(1), shColor.a or 1.0, shColor.r, shColor.g, shColor.b)
        -- Right edge
        panel:drawRect(x + w - T.px(1), y, T.px(1), h, shColor.a or 1.0, shColor.r, shColor.g, shColor.b)
    end
end

--- Filled rectangle with 4-edge outset bevel (top+left light, bottom+right dark).
function ZeD.Atoms.raisedPanel(panel, x, y, w, h, bgColor, hiColor, shColor)
    local T = ZeD.T
    if w <= 0 or h <= 0 then return end
    if bgColor then
        panel:drawRect(x, y, w, h, bgColor.a or 1.0, bgColor.r, bgColor.g, bgColor.b)
    end
    if hiColor then
        -- Top edge in LIGHT bevel
        panel:drawRect(x, y, w, T.px(1), hiColor.a or 1.0, hiColor.r, hiColor.g, hiColor.b)
        -- Left edge in LIGHT bevel
        panel:drawRect(x, y, T.px(1), h, hiColor.a or 1.0, hiColor.r, hiColor.g, hiColor.b)
    end
    if shColor then
        -- Bottom edge in DARK bevel
        panel:drawRect(x, y + h - T.px(1), w, T.px(1), shColor.a or 1.0, shColor.r, shColor.g, shColor.b)
        -- Right edge in DARK bevel
        panel:drawRect(x + w - T.px(1), y, T.px(1), h, shColor.a or 1.0, shColor.r, shColor.g, shColor.b)
    end
end

--- Accent ring for focus chrome. Draws a solid rectangular border of the
-- given thickness INSIDE the rect at (x,y,w,h). Four rects = top, bottom, left,
-- right. Used to highlight the window currently holding joypad focus.
--
-- `thickness` in px (typically 2). `color` is a color table {r,g,b,a}. Keeping
-- it a single-arg color rather than r,g,b,a so callers can pass T.accent / T.accentBright
-- directly without unpacking.
function ZeD.Atoms.drawAccentRing(panel, x, y, w, h, thickness, color)
    if not color or w <= 0 or h <= 0 or thickness <= 0 then return end
    local r, g, b, a = color.r, color.g, color.b, color.a
    -- Top edge
    panel:drawRect(x, y, w, thickness, a, r, g, b)
    -- Bottom edge
    panel:drawRect(x, y + h - thickness, w, thickness, a, r, g, b)
    -- Left edge (don't double-draw the corners; inset by thickness top/bottom)
    panel:drawRect(x, y + thickness, thickness, h - thickness * 2, a, r, g, b)
    -- Right edge
    panel:drawRect(x + w - thickness, y + thickness, thickness, h - thickness * 2, a, r, g, b)
end

-- ---------------------------------------------------------------------------
-- CHEVRONS — drawn here a row of whole pixels at a time, not scaled textures,
-- so they stay sharp at every size and UI scale. In a size x size box: the
-- stroke size / 6 thick (at least 1 px), its point at the box's middle.
-- ---------------------------------------------------------------------------
-- (each row's stroke offset, kept by size: the arrows of a list are drawn every frame at one size)
local _arrowRows = {}
local function _arrowOffsets(s)
    local rows = _arrowRows[s]
    if rows then return rows end
    local t = math.max(1, math.floor(s / 6 + 0.5))
    local half = math.floor(s / 2)
    local w = half + t                                     -- the chevron's depth
    local ox = math.floor((s - w) / 2)
    rows = { t = t, fwd = {}, back = {} }
    for row = 0, s - 1 do
        local e = math.floor(math.abs(row - (s - 1) / 2))  -- rows away from the point
        local p = math.max(0, half - e)                    -- the stroke's place along the depth
        rows.fwd[row + 1] = ox + p                         -- (right and down)
        rows.back[row + 1] = ox + (w - t - p)              -- (left and up)
    end
    _arrowRows[s] = rows
    return rows
end

-- ---------------------------------------------------------------------------
-- SEARCH ICON — the magnifier every search box wears at its left. A plain
-- 9 x 9 pixel map, one rect per run of pixels: no texture, so no smoothing
-- and nothing to load. One helper for all the fields, so they match.
-- ---------------------------------------------------------------------------
local SEARCH_MAP = {
    ".XXXX....",
    "X....X...",
    "X....X...",
    "X....X...",
    "X....X...",
    ".XXXX....",
    "......XX.",
    ".......XX",
    "........X",
}
local SEARCH_N = 9
-- (each row's runs of set pixels, found once: {start, length, ...})
local _searchRuns
local function _searchRunsOf()
    if _searchRuns then return _searchRuns end
    _searchRuns = {}
    for r = 1, SEARCH_N do
        local row, runs, c = SEARCH_MAP[r], {}, 1
        while c <= SEARCH_N do
            if string.sub(row, c, c) == "X" then
                local e = c
                while e < SEARCH_N and string.sub(row, e + 1, e + 1) == "X" do e = e + 1 end
                runs[#runs + 1] = c - 1
                runs[#runs + 1] = e - c + 1
                c = e + 1
            else
                c = c + 1
            end
        end
        _searchRuns[r] = runs
    end
    return _searchRuns
end

--- The magnifier at x, centred in the height h starting at y, in `color`
-- (default T.textDim, read fresh). Each map pixel is one design unit rounded
-- to whole screen pixels, so it stays sharp at any UI scale. Returns its width.
function ZeD.Atoms.drawSearchIcon(panel, x, y, h, color)
    local T = ZeD.T
    local c = color or T.textDim
    local cell = math.max(1, math.floor(T.px(1) + 0.5))
    local size = SEARCH_N * cell
    local oy = y + math.floor((h - size) / 2)
    local a = c.a or 1
    local rows = _searchRunsOf()
    for r = 1, SEARCH_N do
        local runs = rows[r]
        for i = 1, #runs, 2 do
            panel:drawRect(x + runs[i] * cell, oy + (r - 1) * cell, runs[i + 1] * cell, cell, a, c.r, c.g, c.b)
        end
    end
    return size
end

-- ---------------------------------------------------------------------------
-- PIXEL MAP — any small picture written as rows of "X" (set) and "." (clear),
-- drawn one rect per run of set pixels, each pixel cell screen pixels square.
-- The runs are found once per map table and kept on it, so a map drawn every
-- frame costs only its rects. Returns the picture's width and height.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawPxMap(panel, map, x, y, cell, color)
    local runs = map._runs
    if not runs then
        runs = {}
        for r = 1, #map do
            local row, out, c, n = map[r], {}, 1, #map[r]
            while c <= n do
                if string.sub(row, c, c) == "X" then
                    local e = c
                    while e < n and string.sub(row, e + 1, e + 1) == "X" do e = e + 1 end
                    out[#out + 1] = c - 1
                    out[#out + 1] = e - c + 1
                    c = e + 1
                else
                    c = c + 1
                end
            end
            runs[r] = out
        end
        map._runs = runs
    end
    local c = color or ZeD.T.text
    local a = c.a or 1
    for r = 1, #runs do
        local rr = runs[r]
        for i = 1, #rr, 2 do
            panel:drawRect(x + rr[i] * cell, y + (r - 1) * cell, rr[i + 1] * cell, cell, a, c.r, c.g, c.b)
        end
    end
    return #(map[1] or "") * cell, #map * cell
end

-- ---------------------------------------------------------------------------
-- LINE TEXTURES — pixel lines drawn as one textured draw instead of one rect a
-- dash or a row (media/textures/ZeD/lines, made by ZeDUI/tools/linetex/
-- make_line_tex.py): white where the line is, clear elsewhere, tinted with the
-- colour and alpha the rects had and drawn at 1:1 with nearest filtering, so
-- the pixels are the rects' pixels. Each rect is a call from Lua into the
-- engine, and those calls, not the Lua, are most of what a panel costs to draw.
-- ---------------------------------------------------------------------------
local LINE_DIR = "media/textures/ZeD/lines/"
local _lineTex = {}
--- One of the line textures ("dash_h", "dash_v", "chev"), loaded once; nil when the game has none.
function ZeD.Atoms.lineTex(name)
    local t = _lineTex[name]
    if t == nil then
        t = (Texture and Texture.getSharedTexture(LINE_DIR .. name .. ".png", 3)) or false   -- 3 = nearest filtering
        _lineTex[name] = t
    end
    return t or nil
end

--- The panel's Java element, when its rects are the plain ones (a class with a drawRect of its own,
--- such as a fade, keeps its rects) and it draws at all; else nil, and the caller draws rects.
function ZeD.Atoms.lineJo(panel)
    if panel.isCollapsed then return nil end
    local dr = panel.drawRect
    local L, UI = ZeD.LeanDraw, ISUIElement
    if not ((L and dr == L.drawRect) or (UI and dr == UI.drawRect)) then return nil end
    return panel.javaObject
end

-- Dots in a staircase, one textured draw (stair.png, make_line_tex.py): the staircase (u, D) is dots u px square,
-- dot s (0 .. steps, steps = floor(D / u)) at (ox + floor(D s / steps), oy + D - ceil(D s / steps)), rising to the
-- right; mirror: at (ox + D - floor(D s / steps), same y), falling to the right. Draws dots sA to sB (a run of them:
-- the picture cut round those dots; dots stand at least u apart both ways, so the cut holds no other). The grow box's
-- ridges and the close box's X were a rect a dot, about forty a window a frame (Dec 6 2026, punch 292: cheaper to
-- draw). Returns false when it cannot (no texture, a size off the sheet, a panel whose rects are its own): the
-- caller draws its rects as before.
local STAIR_CELL, STAIR_U = 48, 4
local floor, ceil = math.floor, math.ceil
function ZeD.Atoms.stairDots(panel, ox, oy, u, D, mirror, sA, sB, a, r, g, b)
    if not (u >= 1 and u <= STAIR_U and u == floor(u) and D >= u and D + u <= STAIR_CELL and D == floor(D)) then return false end
    local jo = ZeD.Atoms.lineJo(panel)
    local tex = jo and ZeD.Atoms.lineTex("stair")
    if not tex then return false end
    if sA > sB then return true end
    local steps = floor(D / u)
    local xa, xb = floor(D * sA / steps), floor(D * sB / steps)
    local ya, yb = D - ceil(D * sA / steps), D - ceil(D * sB / steps)
    local x0, x1
    if mirror then x0, x1 = D - xb, D - xa + u else x0, x1 = xa, xb + u end
    local w, h = x1 - x0, ya + u - yb
    local col = ((mirror and STAIR_U or 0) + u - 1) * STAIR_CELL
    jo:DrawSubTextureRGBA(tex, col + x0, (D - 1) * STAIR_CELL + yb, w, h, ox + x0, oy + yb, w, h, r, g, b, a)
    return true
end

-- Rows sh px tall across x .. x + w, at y0, y0 + pitch, ... up to y1 (as `for y = y0, y1, pitch`): one textured
-- draw (seg_v.png) where the rows fit the sheet, else a rect a row. The window title bar's stripes (Dec 6 2026).
function ZeD.Atoms.hStripes(panel, x, w, y0, y1, pitch, sh, a, r, g, b)
    if w <= 0 or pitch <= 0 or y1 < y0 then return end
    local n = floor((y1 - y0) / pitch) + 1
    local gap = pitch - sh
    local H = (n - 1) * pitch + sh
    if sh >= 1 and sh <= 4 and sh == floor(sh) and gap >= 1 and gap <= 64 and gap == floor(gap) and H <= 1024 then
        local jo = ZeD.Atoms.lineJo(panel)
        local tex = jo and ZeD.Atoms.lineTex("seg_v")
        if tex then
            jo:DrawSubTextureRGBA(tex, (sh - 1) * 64 + gap - 1, 0, 1, H, x, y0, w, H, r, g, b, a)
            return
        end
    end
    for k = 0, n - 1 do panel:drawRect(x, y0 + k * pitch, w, sh, a, r, g, b) end
end

-- each size's row in chev.png: the four arrows (right, left, down, up) side by side, s + 1 apart
local CHEV_MAX = 40
local _chevY = {}
do
    local y = 0
    for s = 2, CHEV_MAX do _chevY[s] = y; y = y + s + 1 end
end
local CHEV_COL = { rt = 0, lf = 1, dn = 2 }   -- (anything else is "up", the fourth)

local function _drawArrow(panel, name, x, y, size, color)
    local c = color or ZeD.T.textDim
    local s = math.floor(size)
    if s < 2 then return end
    local a, r, g, b = c.a or 1, c.r, c.g, c.b
    -- the arrow as one draw from chev.png, where the panel's rects are the plain ones
    if s <= CHEV_MAX then
        local jo = ZeD.Atoms.lineJo(panel)
        local tex = jo and ZeD.Atoms.lineTex("chev")
        if tex then
            jo:DrawSubTextureRGBA(tex, (CHEV_COL[name] or 3) * (s + 1), _chevY[s], s, s, x, y, s, s, r, g, b, a)
            return
        end
    end
    local rows = _arrowOffsets(s)
    local t = rows.t
    if name == "rt" then
        local off = rows.fwd
        for row = 0, s - 1 do panel:drawRect(x + off[row + 1], y + row, t, 1, a, r, g, b) end
    elseif name == "lf" then
        local off = rows.back
        for row = 0, s - 1 do panel:drawRect(x + off[row + 1], y + row, t, 1, a, r, g, b) end
    elseif name == "dn" then
        local off = rows.fwd
        for row = 0, s - 1 do panel:drawRect(x + row, y + off[row + 1], 1, t, a, r, g, b) end
    else
        local off = rows.back
        for row = 0, s - 1 do panel:drawRect(x + row, y + off[row + 1], 1, t, a, r, g, b) end
    end
end

-- ---------------------------------------------------------------------------
-- DISCLOSURE TRIANGLE — Right-pointing (collapsed)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawTriangleRight(panel, x, y, size, color)
    _drawArrow(panel, "rt", x, y, size, color)
end

-- ---------------------------------------------------------------------------
-- DISCLOSURE TRIANGLE — Down-pointing (expanded)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawTriangleDown(panel, x, y, size, color)
    _drawArrow(panel, "dn", x, y, size, color)
end

-- ---------------------------------------------------------------------------
-- DISCLOSURE TRIANGLE — Up-pointing (scrollbar up arrow)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawTriangleUp(panel, x, y, size, color)
    _drawArrow(panel, "up", x, y, size, color)
end

--- A strip's [^ v] scroll row, w wide (the container strips and the window tab strips): its inside between the
--- strip's own left and right lines (kindL / kindR: what lies on that side, below), split in
--- two equal halves by a vertical hairline (the director, Nov 25 2026: "Maybe there should be a line dividing up
--- and down as well"). Returns L, M, M2, R: the up half [L, M), the line [M, M2), the down half [M2, R). The arrows
--- centre in their halves (stripArrowX); the hover fills and the press areas end at the line (the director:
--- "the scroll buttons on the container strip are not on center"; they were centred on w/2 of the full width).
-- Each side's kind, by what lies there (QA's measures at 4K, Dark and High Contrast, Nov 25 2026):
--   "own"   the strip's own hairline inside its w (one hairline in every theme)
--   "frame" the window's frame or the drawer's divider inside its w (the border weight: two hairlines in HC)
--   "edge"  the frame just outside its w: nothing inside, but High Contrast's heavier frame reaches in by its extra
--   "own+edge" its own hairline with the frame just past it (the Character window's bag strip's right)
local function stripInset(kind)
    local T = ZeD.T
    if kind == "own" then return T.px(1) end
    if kind == "own+edge" then return T.px(1) + T.line(T.borderW) - T.line(1) end
    if kind == "frame" then return T.line(T.borderW) end
    return T.line(T.borderW) - T.line(1)   -- "edge"
end
function ZeD.Atoms.stripArrowHalves(w, kindL, kindR)
    local hl = ZeD.T.px(1)
    local L = stripInset(kindL)
    local R = w - stripInset(kindR)
    local half = math.floor((R - L - hl) / 2)
    local M = L + half
    return L, M, M + hl, R
end
--- The line between the halves, in the separator's colour, from the row's top line (y) to its bottom (y2)
function ZeD.Atoms.stripArrowLine(panel, M, M2, y, y2)
    local c = ZeD.T.borderS
    panel:drawRect(M, y, M2 - M, y2 - y, c.a or 1, c.r, c.g, c.b)
end
--- An arrow's x (its size s box) centred in [a, b)
function ZeD.Atoms.stripArrowX(a, b, s)
    return a + math.floor((b - a - math.floor(s)) / 2)
end

-- ---------------------------------------------------------------------------
-- DISCLOSURE TRIANGLE — Left-pointing (back/submenu navigation)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawTriangleLeft(panel, x, y, size, color)
    _drawArrow(panel, "lf", x, y, size, color)
end

-- ---------------------------------------------------------------------------
-- GROOVE DIVIDER — System 7.1 dark/light line pair
-- Draws at (x, y) across the given width. Total height: 2px.
-- Creates implied depth without drop shadows.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawGroove(panel, x, y, width)
    local T = ZeD.T
    local dk = T.grooveDark
    local lt = T.grooveLight
    -- two hairlines of the same thickness: T.px(2) - T.px(1) made the light line 2 px under a 1 px
    -- dark one at 1.25 and 1 px under 2 px at 1.5. The pair totals T.grooveH (= T.px(2) at 1x and 2x).
    local u = T.hair
    panel:drawRect(x, y, width, u, dk.a, dk.r, dk.g, dk.b)
    panel:drawRect(x, y + u, width, u, lt.a, lt.r, lt.g, lt.b)
end

-- ---------------------------------------------------------------------------
-- SYSTEM 7 RESIZE RIDGES — diagonal ridge pairs for resize grip
-- Draws three diagonal ridge pairs in a square area at (x, y, size).
-- Used in the bottom-right corner of windows, integrated with scrollbar.
-- Each pair is a light line + shadow offset, drawn pixel-by-pixel along
-- the diagonal from lower-left to upper-right.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawResizeRidges(panel, x, y, size)
    local T = ZeD.T
    local lt = T.textDim  -- light ridge
    local dk = T.base     -- dark ridge
    -- one ridge dot = 1 design px (u); steps count dots, not screen px, so dots never overlap (alpha would stack)
    local u = T.px(1)
    for i = 0, 2 do
        local offset = T.px(i * 4)
        local x1 = x + size - T.px(4) - offset
        local y1 = y + size - T.px(2)
        local x2 = x + size - T.px(2)
        local y2 = y + size - T.px(4) - offset
        local steps = math.floor(math.max(math.abs(x2 - x1), math.abs(y2 - y1)) / u)
        if steps > 0 then
            -- (each line as one textured draw where it can: stairDots, the same dots)
            local D = x2 - x1
            local even = D == y1 - y2
            if not (even and ZeD.Atoms.stairDots(panel, x1, y1 - D, u, D, false, 0, steps, T.ridgeLightA, lt.r, lt.g, lt.b)) then
                for s = 0, steps do
                    local px = x1 + math.floor((x2 - x1) * s / steps)
                    local py = y1 + math.floor((y2 - y1) * s / steps)
                    panel:drawRect(px, py, u, u, T.ridgeLightA, lt.r, lt.g, lt.b)
                end
            end
            -- Shadow line (1px offset): the dots inside the box, a run of them
            local lo, hi, run = nil, nil, true
            for s = 0, steps do
                local px = x1 + math.floor((x2 - x1) * s / steps) + u
                local py = y1 + math.floor((y2 - y1) * s / steps) + u
                if px < x + size - u and py < y + size - u then
                    if hi and hi < s - 1 then run = false end
                    lo = lo or s
                    hi = s
                end
            end
            if lo and not (even and run and ZeD.Atoms.stairDots(panel, x1 + u, y1 - D + u, u, D, false, lo, hi, T.ridgeDarkA, dk.r, dk.g, dk.b)) then
                for s = 0, steps do
                    local px = x1 + math.floor((x2 - x1) * s / steps) + u
                    local py = y1 + math.floor((y2 - y1) * s / steps) + u
                    if px < x + size - u and py < y + size - u then
                        panel:drawRect(px, py, u, u, T.ridgeDarkA, dk.r, dk.g, dk.b)
                    end
                end
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- GROW BOX — System 7.1 resize handle (bg + border + ridges)
-- Composite atom: draws the complete grow box at the given position.
-- Used by ZeD_Window and CharacterWindow in the bottom-right corner.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawGrowBox(panel, x, y, size)
    local T = ZeD.T
    local bg = T.surf2
    panel:drawRect(x, y, size, size, bg.a, bg.r, bg.g, bg.b)
    panel:drawRectBorder(x, y, size, size, T.borderS.a, T.borderS.r, T.borderS.g, T.borderS.b)
    ZeD.Atoms.drawResizeRidges(panel, x, y, size)
end

-- ---------------------------------------------------------------------------
-- CLOSE BOX — System 6 close box with X mark
-- Draws a small square button with an X glyph inside.
-- @param panel   ISPanel drawing context
-- @param x, y    Top-left position
-- @param size    Box dimensions (square)
-- @param hovered Boolean — show hover highlight
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawCloseBox(panel, x, y, size, hovered)
    local T = ZeD.T
    -- Background: the box's own fill, the hover wash over it at the wash's alpha
    local bg = T.surf2
    panel:drawRect(x, y, size, size, 1, bg.r, bg.g, bg.b)
    if hovered then panel:drawRect(x, y, size, size, T.hover.a, T.hover.r, T.hover.g, T.hover.b) end
    -- Border
    panel:drawRectBorder(x, y, size, size, T.borderS.a, T.borderS.r, T.borderS.g, T.borderS.b)
    -- X mark (two 1px diagonals)
    local m = math.max(T.px(3), math.floor(size * 0.25))  -- margin from edge
    local tc = T.textDim
    -- strokes are 1 design px (u); the loop steps one dot at a time so dots don't overlap
    local u = T.px(1)
    -- (the two strokes as one textured draw each where they can: stairDots, the same dots; Dec 6 2026)
    local lim = size - m * 2 - u
    local n = (lim >= 0) and (math.floor(lim / u) + 1) or 0
    local D = (n - 1) * u
    if n >= 2 and ZeD.Atoms.stairDots(panel, x + m, y + m, u, D, true, 0, n - 1, tc.a, tc.r, tc.g, tc.b) then
        ZeD.Atoms.stairDots(panel, x + m, y + size - m - u - D, u, D, false, 0, n - 1, tc.a, tc.r, tc.g, tc.b)
        return
    end
    for i = 0, size - m * 2 - u, u do
        local px = x + m + i
        panel:drawRect(px, y + m + i, u, u, tc.a, tc.r, tc.g, tc.b)
        panel:drawRect(px, y + size - m - u - i, u, u, tc.a, tc.r, tc.g, tc.b)
    end
end

-- ---------------------------------------------------------------------------
-- THE CLOSE BOX'S RECT AND HIT (ZeD_Window's title bar and every pop-out ask these, so the boxes stay alike)
-- closeBoxRect(x, y, r)  the box at (x, y): T.closeBoxSz square, read fresh (the scale and the text size move it);
--                        r is filled and returned (a new table when nil)
-- inCloseBox(r, mx, my)  the point on the box, its edges included (ZeD_Window's title-bar test)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.closeBoxRect(x, y, r)
    local sz = ZeD.T.closeBoxSz
    r = r or {}
    r.x, r.y, r.w, r.h = x, y, sz, sz
    return r
end

function ZeD.Atoms.inCloseBox(r, mx, my)
    if not (r and mx and my) then return false end
    return mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
end

-- ---------------------------------------------------------------------------
-- A POP-OUT'S CLOSE BOX (the director, Dec 1 2026: "All of our own appliance faces and books. Anything that pops
-- out as its own thing needs a closing box, an X box."). A surface that stands on its own with no title bar (a
-- machine's face, the car radio, the siren controller, the seat pop-out, the books) wears ZeD_Window's close box:
-- the same drawing (drawCloseBox), size and hit test (closeBoxRect, inCloseBox). A mouse target only: B and Escape
-- still close as they did. The surface keeps the box's rect on itself (_popClose) and asks:
--   popCloseDraw(panel, x, y)  each frame, where the box is (panel px): draws it, the pointer's wash on it
--   popCloseDown(panel, x, y)  a press: true when it is on the box (the box holds it; the caller returns true)
--   popCloseUp(panel, x, y)    the release: closes, held. closes when the press and the release were both on the
--                              box (the caller then runs its own close path); held when the press was the box's
--                              (the caller returns without doing anything else with the release)
--   popCloseLid()              the room a frameless face leaves over itself for the box: the box and a 6u gap
-- ---------------------------------------------------------------------------
function ZeD.Atoms.popCloseLid()
    return ZeD.T.closeBoxSz + ZeD.T.px(6)   -- (clear of the face's top line: punch 351)
end

function ZeD.Atoms.popCloseDraw(panel, x, y)
    local r = ZeD.Atoms.closeBoxRect(x, y, panel._popClose)
    panel._popClose = r
    -- (QA Dec 1: on the first frame a surface shows, its body may not be drawn yet (a texture still loading, a face
    -- placed a frame late), and the box floated alone over the world: the box waits three drawn frames after the
    -- surface comes up, a gap of more than a quarter second between draws counting as coming up again)
    local now = getTimestampMs and getTimestampMs() or 0
    if not panel._popCloseAt or now - panel._popCloseAt > 250 then panel._popCloseN = 0 end
    panel._popCloseAt = now
    panel._popCloseN = (panel._popCloseN or 0) + 1
    if panel._popCloseN < 3 then return r end
    local over = ZeD.Atoms.inCloseBox(r, panel:getMouseX(), panel:getMouseY())
    if over and panel.isMouseOver and not panel:isMouseOver() then over = false end
    ZeD.Atoms.drawCloseBox(panel, r.x, r.y, r.w, over)
    return r
end

function ZeD.Atoms.popCloseDown(panel, x, y)
    if ZeD.Atoms.inCloseBox(panel._popClose, x, y) then
        panel._popCloseHeld = true
        return true
    end
    -- (a press off the box: a hold left from a release outside the surface never eats this click's release)
    panel._popCloseHeld = nil
    return false
end

function ZeD.Atoms.popCloseUp(panel, x, y)
    local held = panel._popCloseHeld == true
    panel._popCloseHeld = nil
    if not held then return false, false end
    return ZeD.Atoms.inCloseBox(panel._popClose, x, y), true
end

-- NOTE: drawStatusDot lives in Atoms.lua — signature: (panel, x, y, color, size).
-- A string-based version here once shadowed the Atoms version, and every caller
-- (they pass color tables) silently rendered dim/hollow. Don't re-add one;
-- use Atoms.drawStatusDot with a color table directly.

-- ---------------------------------------------------------------------------
-- PILL BUTTON — the old exercise / view selector, now drawn as the one push
-- button (the house rule: no pills) in the same rect, so its callers turn
-- cohesive before they move to push buttons or radio buttons by meaning.
-- Active: the push button solid accent with its words in textOnAccent (the
-- "active" state). Enabled: the default push button. Not enabled: disabled
-- (the whole control at T.disabledAlpha). The label keeps the caller's font
-- (its width was measured for it) and is centred.
-- ---------------------------------------------------------------------------
local _pillOn = {}
function ZeD.Atoms.drawPillButton(panel, x, y, w, h, text, active, enabled, font)
    local T = ZeD.T
    local M = ZeD.Molecules
    if not (M and M.drawButton) then return end
    if active then
        _pillOn.fill, _pillOn.text = T.accent, T.textOnAccent
        M.drawButton(panel, x, y, w, h, text, "primary", false, _pillOn, { font = font })
    else
        M.drawButton(panel, x, y, w, h, text, "default", false, nil, { font = font, disabled = not enabled })
    end
end

-- ---------------------------------------------------------------------------
-- LEGEND SWATCH — 8x14 tall rectangle used as color-coded status indicator
-- in recipe/training-material legends and row chips.
-- ghost: true → low alpha fill + faint border (for "missing"/"unknown").
-- Returns swatch width (8) for layout advancement.
-- ---------------------------------------------------------------------------
local SWATCH_W = 8   -- design units (also ZeD.Atoms.SWATCH_W / SWATCH_H); callers wrap with T.px
local SWATCH_H = 14

function ZeD.Atoms.drawLegendSwatch(panel, x, y, color, ghost)
    local T = ZeD.T
    local a = ghost and 0.08 or (color.a or 0.85)
    panel:drawRect(x, y, T.px(SWATCH_W), T.px(SWATCH_H), a, color.r, color.g, color.b)
    if ghost then
        local bd = ZeD.T.border
        panel:drawRectBorder(x, y, T.px(SWATCH_W), T.px(SWATCH_H), bd.a * 0.3, bd.r, bd.g, bd.b)
    end
    return T.px(SWATCH_W)
end

ZeD.Atoms.SWATCH_W = SWATCH_W
ZeD.Atoms.SWATCH_H = SWATCH_H

-- ===========================================================================
-- CONTEXT-MENU ATOMS — primitives for the unified horizontal strip menu.
-- Each atom is self-contained: takes a panel, draws, returns nothing. Uses
-- T.ctx tokens (see Tokens.lua) so geometry stays consistent across the
-- molecule composition layer above.
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- drawSteppedShadow — the pop-ups' shadow, now the one System 7 hard shadow
-- every pop-up shares: 1u right and 1u down, black at 0.5 (ZeD.Atoms.
-- drawHardShadow). Every caller is a pop-up (context strip and its balloons,
-- context lists, wheel cells, menus, the seat chooser), so they all take the one
-- look; `color` is no longer read.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawSteppedShadow(panel, x, y, w, h, color)
    ZeD.Atoms.drawHardShadow(panel, x, y, w, h)
end

-- ---------------------------------------------------------------------------
-- drawDisabledStipple — 45° diagonal 1px dot pattern in (x, y, w, h).
-- Used to overlay disabled context cells. Each row shifts one pixel so the
-- dots line up on a /-direction diagonal. Caller supplies color (typically
-- ZeD.colorAlpha(T.text, 0.35) — dim but readable against paper).
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawDisabledStipple(panel, x, y, w, h, color)
    local T = ZeD.T
    local a = color.a or 1
    -- one stipple dot = 1 design px (u); the loops step in dots
    local u = T.px(1)
    -- (Dec 22 2026: a rect a dot was 242 calls into the game for one cell of the right-click strip, and more on a
    -- wheel. A dotted row is a row of dash_h.png, u px on and u px off, drawn u px tall: 22 calls, the same pixels.)
    if u >= 1 and u <= 32 and u == floor(u) and w <= 1024 and x == floor(x) and y == floor(y) then
        local jo = ZeD.Atoms.lineJo(panel)
        local tex = jo and ZeD.Atoms.lineTex("dash_h")
        if tex then
            local r, g, b = color.r, color.g, color.b
            local odd = false
            for dy = 0, h - u, u do
                local sx = odd and u or 0
                odd = not odd
                local n = floor((w - u - sx) / (2 * u))   -- (dots after the row's first)
                if n >= 0 then
                    local rw = n * 2 * u + u
                    jo:DrawSubTextureRGBA(tex, 0, u - 1, rw, 1, x + sx, y + dy, rw, u, r, g, b, a)
                end
            end
            return
        end
    end
    for dy = 0, h - u, u do
        local startX = (math.floor(dy / u) % 2) * u   -- odd rows shift right one pixel → diagonal
        for dx = startX, w - u, u * 2 do
            panel:drawRect(x + dx, y + dy, u, u, a, color.r, color.g, color.b)
        end
    end
end

-- ---------------------------------------------------------------------------
-- drawCornerTri3x3 — 3x3 right-triangle, hypotenuse facing top-left.
-- Pixels (relative to x,y):
--   . . #        row 0: 1px at far right
--   . # #        row 1: 2px starting at x+1
--   # # #        row 2: 3px full width
-- Use for submenu indicator (bottom-right of a cell with children).
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawCornerTri3x3(panel, x, y, color)
    local T = ZeD.T
    local a = color.a or 1
    -- design-unit pixel art on the hairline grid: each cell T.hair square at every scale
    local p1 = T.hair
    local p2, p3 = 2 * p1, 3 * p1
    panel:drawRect(x + p2, y,      p3 - p2, p1,      a, color.r, color.g, color.b)
    panel:drawRect(x + p1, y + p1, p3 - p1, p2 - p1, a, color.r, color.g, color.b)
    panel:drawRect(x,      y + p2, p3,      p3 - p2, a, color.r, color.g, color.b)
end

-- ---------------------------------------------------------------------------
-- drawCornerSq3x3 — 3x3 solid square. Used for pin indicator (top-right of
-- a pinned cell). One drawRect, sized from T.ctx.pinDotSz in callers.
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawCornerSq3x3(panel, x, y, color)
    local T = ZeD.T
    local a = color.a or 1
    panel:drawRect(x, y, 3 * T.hair, 3 * T.hair, a, color.r, color.g, color.b)   -- 3 x 3 hairline cells
end

-- ---------------------------------------------------------------------------
-- drawContextPointerDown — outlined triangle pointing DOWN. Used on the
-- floating label above the strip — apex of the pointer touches the selected
-- cell's top edge. x = horizontal center of apex, y = top of pointer block.
-- Renders as a 6x3 ink outer with a 4x2 paper inner cut into rows 0 and 1,
-- leaving row 2 as a solid 2-px ink apex.
--
-- Layout (ink = #, paper = .):
--   #. . . . #       row 0 (top, 6 wide)  — flanks ink, center paper
--   #. . #             row 1 (middle, 4 wide) — flanks ink, center paper
--     # #                 row 2 (apex, 2 wide) — all ink
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawContextPointerDown(panel, x, y, inkColor, paperColor)
    local T = ZeD.T
    local ia, pa = inkColor.a or 1, paperColor.a or 1
    -- design-unit pixel art on the hairline grid (each cell T.hair square), half-widths mirror around x
    local p1 = T.hair
    local p2, p3 = 2 * p1, 3 * p1
    -- Ink outer (6 -> 4 -> 2 triangle)
    panel:drawRect(x - p3, y,      p3 * 2, p1,      ia, inkColor.r, inkColor.g, inkColor.b)
    panel:drawRect(x - p2, y + p1, p2 * 2, p2 - p1, ia, inkColor.r, inkColor.g, inkColor.b)
    panel:drawRect(x - p1, y + p2, p1 * 2, p3 - p2, ia, inkColor.r, inkColor.g, inkColor.b)
    -- Paper inner (4 wide row 0, 2 wide row 1) — carves the cutout
    panel:drawRect(x - p2, y,      p2 * 2, p1,      pa, paperColor.r, paperColor.g, paperColor.b)
    panel:drawRect(x - p1, y + p1, p1 * 2, p2 - p1, pa, paperColor.r, paperColor.g, paperColor.b)
end

-- ---------------------------------------------------------------------------
-- drawContextPointerUp — outlined triangle pointing UP. Used on the balloon's
-- top edge, pointing at the target card directly above it. x = horizontal
-- center of apex, y = top of apex (widest row is at y+2).
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawContextPointerUp(panel, x, y, inkColor, paperColor)
    local T = ZeD.T
    local ia, pa = inkColor.a or 1, paperColor.a or 1
    -- the same raster rule as drawContextPointerDown
    local p1 = T.hair
    local p2, p3 = 2 * p1, 3 * p1
    -- Ink outer (2 -> 4 -> 6 inverted triangle)
    panel:drawRect(x - p1, y,      p1 * 2, p1,      ia, inkColor.r, inkColor.g, inkColor.b)
    panel:drawRect(x - p2, y + p1, p2 * 2, p2 - p1, ia, inkColor.r, inkColor.g, inkColor.b)
    panel:drawRect(x - p3, y + p2, p3 * 2, p3 - p2, ia, inkColor.r, inkColor.g, inkColor.b)
    -- Paper inner (carves middle + bottom of outline, leaves apex solid ink)
    panel:drawRect(x - p1, y + p1, p1 * 2, p2 - p1, pa, paperColor.r, paperColor.g, paperColor.b)
    panel:drawRect(x - p2, y + p2, p2 * 2, p3 - p2, pa, paperColor.r, paperColor.g, paperColor.b)
end

-- ---------------------------------------------------------------------------
-- drawBumper — paper System 7 block with 2px stepped shadow and centered
-- F1-Chrome label. Used at both ends of the context strip for group-jump.
--   label:     text displayed centered (typically « or »)
--   isPressed: bumper renders with shadow collapsed and content shifted 1/1
--              (System 7 "pressed button" convention)
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawBumper(panel, x, y, w, h, label, isPressed, T)
    T = T or ZeD.T
    -- Context-menu bumpers use locked paper/ink so they read the same
    -- on every theme (matches drawContextCell).
    local ink   = { r = 0.08, g = 0.08, b = 0.08, a = 1 }
    local paper = { r = 0.95, g = 0.95, b = 0.95, a = 1 }
    local dx, dy = 0, 0
    if isPressed then
        dx, dy = T.px(1), T.px(1)   -- shift into the shadow's space to fake the click depress
    else
        ZeD.Atoms.drawSteppedShadow(panel, x, y, w, h, ink)
    end
    -- Paper fill + ink border
    panel:drawRect(x + dx, y + dy, w, h, paper.a or 1, paper.r, paper.g, paper.b)
    panel:drawRectBorder(x + dx, y + dy, w, h, ink.a or 1, ink.r, ink.g, ink.b)
    -- Centered label (F1 chrome — mono bold)
    if label and label ~= "" then
        local font = T.fontF1 or T.fontF2
        local tw = ZeD.TM:MeasureStringX(font, label)
        local th = ZeD.TM:getFontHeight(font)
        panel:drawText(label,
            x + dx + math.floor((w - tw) / 2),
            y + dy + math.floor((h - th) / 2),
            ink.r, ink.g, ink.b, 1, font)
    end
end

-- ---------------------------------------------------------------------------
-- drawTruncChevron — the strip's end box: 12 wide, as tall as a cell, filled
-- with the accent and framed in the strip's ink, its 5px triangle in the
-- accent's own text color (every accent clears 3 : 1 against it). Used only
-- when the strip is truncating (N > 10). The triangle is the drawTriangle
-- atoms because PZ bitmap fonts lack reliable arrow glyphs.
--   dir:     "left" points at the start of the list, "right" at its end
--   pressed: the content shifts 1u into the shadow, as the bumper's does
-- ---------------------------------------------------------------------------
local CHEV_INK = { r = 0.08, g = 0.08, b = 0.08, a = 1 }   -- the strip's locked ink (drawContextCell)
function ZeD.Atoms.drawTruncChevron(panel, x, y, dir, T, pressed)
    T = T or ZeD.T
    local ctx   = T.ctx
    local w, h  = ctx.chevW, ctx.cellH
    local ac, on = T.accent, T.textOnAccent or CHEV_INK
    if pressed then
        x, y = x + T.px(1), y + T.px(1)
    else
        ZeD.Atoms.drawSteppedShadow(panel, x, y, w, h, CHEV_INK)
    end
    panel:drawRect(x, y, w, h, 1, ac.r, ac.g, ac.b)
    ZeD.Atoms.frame(panel, x, y, w, h, CHEV_INK, 1, T.hair)
    local triSz = T.px(5)
    local tx = x + math.floor((w - triSz) / 2)
    local ty = y + math.floor((h - triSz) / 2)
    if dir == "left" or dir == "prev" then
        ZeD.Atoms.drawTriangleLeft(panel, tx, ty, triSz, on)
    else
        ZeD.Atoms.drawTriangleRight(panel, tx, ty, triSz, on)
    end
end

-- ---------------------------------------------------------------------------
-- drawBackGlyph — accent-colored ◂ triangle sized to fit a context cell.
-- The cell background is drawn by drawContextCell; this atom only paints the
-- glyph. The back cell keeps its accent glyph color whether the cell is
-- active or not (only the cell bg inverts).
-- ---------------------------------------------------------------------------
function ZeD.Atoms.drawBackGlyph(panel, x, y, w, h, isActive, T)
    T = T or ZeD.T
    local triSz = T.px(8)   -- larger than the chevron — this is the cell's primary glyph
    local tx = x + math.floor((w - triSz) / 2)
    local ty = y + math.floor((h - triSz) / 2)
    -- When the back cell is selected, the cell bg is accent — switch the glyph
    -- to locked paper so the triangle stays visible. Otherwise accent on paper.
    -- Paper is locked to near-white for cross-theme consistency.
    local color = isActive and {r = 0.95, g = 0.95, b = 0.95, a = 1} or T.accent
    ZeD.Atoms.drawTriangleLeft(panel, tx, ty, triSz, color)
end

