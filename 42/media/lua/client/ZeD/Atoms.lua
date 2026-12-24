-- ZeD-UI/42/media/lua/client/ZeD/Atoms.lua
-- ============================================================================
-- ATOM FACTORIES & DRAW HELPERS — client; the atoms.
-- The smallest indivisible UI pieces. Each atom is either:
--   - A draw function (called inside a parent's render/prerender)
--   - A factory function (creates and returns a configured ISPanel/etc.)
--
-- All atoms read from ZeD.T (the active palette). When the theme changes,
-- atoms automatically pick up new colors on the next frame.
-- ============================================================================

require "ISUI/ISPanel"

ZeD = ZeD or {}
ZeD.Atoms = ZeD.Atoms or {}

--- Safely call a method on an item, returning nil on error or missing method.
function ZeD.Atoms.safeGet(item, m, ...)
    local fn = item[m]; if not fn then return nil end
    local ok, r = pcall(fn, item, ...); if ok then return r end; return nil
end

--- The ammo a gun (or magazine) takes: its full type ("Base.Bullets9mm") and the
--- name a player reads ("9mm Rounds"), or nil when it takes none. getAmmoType()
--- returns an AmmoType object on 42.21 and 42.22.2, whose getItemKey() is the
--- full type; should a build hand back the full type as a plain string, that is
--- read too.
--- The name is the ammo item's own display name, as the belt's ammo pouch shows it.
function ZeD.Atoms.ammoOf(item)
    if not item then return nil end
    local at = ZeD.Atoms.safeGet(item, "getAmmoType")
    if at == nil then return nil end
    local key
    if type(at) == "string" then
        key = at
    else
        -- (safeGet returns nil where the object has no getItemKey; tostring is the last resort)
        key = ZeD.Atoms.safeGet(at, "getItemKey") or tostring(at)
    end
    if type(key) ~= "string" or key == "" then return nil end
    local si = getScriptManager and getScriptManager():FindItem(key)
    local name = si and ZeD.Atoms.safeGet(si, "getDisplayName")
    if type(name) ~= "string" or name == "" then
        -- no script item: the part after the module's dot ("Base.Bullets9mm" -> "Bullets9mm"),
        -- or after a registry id's colon ("base:bullets_9mm" -> "bullets_9mm")
        name = key:match("[%.:]([^%.:]+)$") or key
    end
    return key, name
end

-- ============================================================================
-- 00. SHARED PIECES
-- Small helpers every look below leans on: the one hover delay, a window surface
-- that does not stack on the body, a 1u frame, the hard System 7 shadow, and the
-- window a panel sits in.
-- ============================================================================

local NO_OPTS = {}

-- The pause before any hover box (hint or detail card) shows. One value for the
-- whole UI; ZeD.Atoms.HINT_MS is the older name for it.
ZeD.HINT_DELAY_MS = 450
ZeD.Atoms.HINT_MS = ZeD.HINT_DELAY_MS

-- Words that arrive in capitals at draw time read in sentence case
-- (ZeD.textCase; until it lands, ZeD.btnCase follows the same rules).
local function textCase(s)
    if s == nil then return "" end
    local f = ZeD.textCase or ZeD.btnCase
    if f then return f(s) end
    return tostring(s)
end
ZeD.Atoms.textCase = textCase

--- A window surface (surf1..surf4) drawn so it does not add opacity over the
-- window body (the see-through setting). ZeD.Surface.fill does that; until it is
-- there, a plain fill in the token's colour.
function ZeD.Atoms.surfaceFill(panel, x, y, w, h, key)
    if w <= 0 or h <= 0 then return end
    local S = ZeD.Surface
    if S and S.fill then S.fill(panel, x, y, w, h, key); return end
    local c = ZeD.T[key] or ZeD.T.surf2
    panel:drawRect(x, y, w, h, c.a or 1, c.r, c.g, c.b)
end

--- A rectangle outline `t` px thick (default one hairline, 1u) drawn inside
-- (x, y, w, h), its corners painted once (no doubled alpha).
function ZeD.Atoms.frame(panel, x, y, w, h, color, alpha, t)
    if not color or w <= 0 or h <= 0 then return end
    t = t or ZeD.T.hair
    local a = (color.a or 1) * (alpha or 1)
    local r, g, b = color.r, color.g, color.b
    panel:drawRect(x, y, w, t, a, r, g, b)
    panel:drawRect(x, y + h - t, w, t, a, r, g, b)
    if h > 2 * t then
        panel:drawRect(x, y + t, t, h - 2 * t, a, r, g, b)
        panel:drawRect(x + w - t, y + t, t, h - 2 * t, a, r, g, b)
    end
end

--- System 7's hard shadow: 1u right and 1u down, black at 0.5. Only things that
-- pop up over the game cast it (menus, context lists, hover boxes, balloons,
-- wheel cells, dropdown lists). Draw it before or after the box; it sits outside.
function ZeD.Atoms.drawHardShadow(panel, x, y, w, h)
    local u = ZeD.T.hair
    panel:drawRect(x + w, y + u, u, h, 0.5, 0, 0, 0)      -- right, down to the corner
    panel:drawRect(x + u, y + h, w - u, u, 0.5, 0, 0, 0)  -- bottom, short of the corner
end

--- The top-level element a panel sits in (its window, or a HUD panel itself).
function ZeD.Atoms.rootOf(panel)
    local p, n = panel, 0
    while p and p.parent and n < 64 do p = p.parent; n = n + 1 end
    return p
end

--- The window a panel sits in: its ZeD_Window (ZeD.Surface.windowOf), else its
-- top-level element (a HUD panel, a main menu screen).
function ZeD.Atoms.windowOf(panel)
    local S = ZeD.Surface
    local w = S and S.windowOf and S.windowOf(panel)
    return w or ZeD.Atoms.rootOf(panel)
end

--- True when `anc` is `panel` or one of its parents.
function ZeD.Atoms.isAncestor(anc, panel)
    local p, n = panel, 0
    while p and n < 64 do
        if p == anc then return true end
        p = p.parent; n = n + 1
    end
    return false
end

--- True when the pointer is on another window standing over the one `panel` sits in: that window takes the hover,
-- so nothing under it lights or shows a card (QA, Dec 11 2026: the Keyboard map over the Character window, and the
-- inventory row under the map still showed its card). Windows are ZeD's, the game's (ISCollapsableWindow) and its
-- prompts (ISModalDialog); HUD layers, balloons, cards and menus are not. Read from the screen's own list, top first,
-- down to `panel`'s window; one read per window while the pointer stays still, a fresh one every 30 ms.
-- (the answer is kept on the window itself, Dec 22 2026: a table of them here held every window and menu ever pointed
-- at for the whole session)
local function isWindow(t)
    local c = getmetatable(t)
    for _ = 1, 12 do
        if c == nil then return false end
        if c == ZeD_Window or (ISCollapsableWindow and c == ISCollapsableWindow) or (ISModalDialog and c == ISModalDialog) then
            return true
        end
        c = getmetatable(c)
    end
    return false
end
function ZeD.Atoms.covered(panel)
    if type(panel) ~= "table" then return false end
    local root, n = panel, 0
    while type(root.parent) == "table" and n < 64 do root = root.parent; n = n + 1 end
    if not (root and root.javaObject and UIManager and UIManager.getUI) then return false end
    local ax, ay, now = getMouseX(), getMouseY(), getTimestampMs()
    local c = root._zedCov
    if c and c.x == ax and c.y == ay and now - c.t < 30 then return c.on end
    -- (the first window over the pointer above its own; its window not on the list at all: nothing said to be over it)
    local on, over, ui = false, false, UIManager.getUI()
    local me = root.javaObject
    for i = ui:size() - 1, 0, -1 do
        local el = ui:get(i)
        if el == me then on = over; break end
        if not over and el:isVisible() then
            local x, y = el:getAbsoluteX(), el:getAbsoluteY()
            if ax >= x and ay >= y and ax < x + el:getWidth() and ay < y + el:getHeight() then
                local t = el:getTable()
                over = type(t) == "table" and isWindow(t)
            end
        end
    end
    if not c then c = {}; root._zedCov = c end
    c.x, c.y, c.t, c.on = ax, ay, now, on
    return on
end

--- Mouse hover over a rect in panel space, for library pieces whose callers pass
-- no hover state. Off while the controller's mark is showing, so a pointer left
-- resting on a button never paints a second highlight beside the pad's.
-- A scrolled view: the clip a surface has set for the draw in progress
-- (setStencilRect, tracked by ZeD.Surface.clip) bounds the hover on its own, so
-- a row scrolled half under a header never lights while the pointer is on the
-- header. view (optional) says it outright, in the same panel space:
--   { x, y, w, h }  the part of the panel the rect can be seen in (the list's window)
--   { ox, oy }      the content is drawn shifted by this much (the rect is tested there)
function ZeD.Atoms.mouseIn(panel, x, y, w, h, view)
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.cuesVisible and F.cuesVisible() then return false end
    local mx, my = panel:getMouseX(), panel:getMouseY()
    if view then
        x, y = x + (view.ox or 0), y + (view.oy or 0)
        if view.w and view.h then
            local vx, vy = view.x or 0, view.y or 0
            if mx < vx or mx >= vx + view.w or my < vy or my >= vy + view.h then return false end
        end
    end
    if not (mx >= x and mx < x + w and my >= y and my < y + h) then return false end
    if ZeD.Atoms.covered(panel) then return false end
    local S = ZeD.Surface
    local c = S and S.clip and S.clip()
    if c then
        local ax, ay = getMouseX(), getMouseY()
        if ax < c.x0 or ax >= c.x1 or ay < c.y0 or ay >= c.y1 then return false end
    end
    return true
end

-- ============================================================================
-- 01. LABEL (draw helper)
-- Not a component — a draw function called inside a parent's render().
-- Three variants: heading, body, secondary.
-- ============================================================================

--- Draw a heading label (monospace, bold — system chrome voice)
-- @param panel  The parent ISPanel (provides drawing context)
-- @param text   String to draw
-- @param x, y   Position relative to parent
-- @param color  Optional color override (defaults to ZeD.T.textHead)
function ZeD.Atoms.drawHeading(panel, text, x, y, color)
    local c = color or ZeD.T.textHead
    local padTop = ZeD.T.sp.beforeHead or 0
    panel:drawText(text, x, y + padTop, c.r, c.g, c.b, c.a, ZeD.T.fontF1)
end

--- Draw a title (Bahnschrift Bold — display voice, 10% tracking baked in)
function ZeD.Atoms.drawTitle(panel, text, x, y, color)
    local c = color or ZeD.T.textHead
    panel:drawText(text, x, y, c.r, c.g, c.b, c.a, ZeD.T.fontF5)
end

--- Draw a stat value (K22 Xanthus — data voice, 42% tracking baked in)
function ZeD.Atoms.drawStat(panel, text, x, y, color)
    local c = color or ZeD.T.text
    panel:drawText(text, x, y, c.r, c.g, c.b, c.a, ZeD.T.fontF3)
end

--- Draw a body label (sans — content voice)
function ZeD.Atoms.drawBody(panel, text, x, y, color)
    local c = color or ZeD.T.text
    panel:drawText(text, x, y, c.r, c.g, c.b, c.a, ZeD.T.fontF2)
end

--- Draw a secondary label (monospace — metadata voice)
function ZeD.Atoms.drawSecondary(panel, text, x, y, color)
    local c = color or ZeD.T.textSec
    panel:drawText(text, x, y, c.r, c.g, c.b, c.a, ZeD.T.fontF1)
end

--- Draw right-aligned text (useful for metadata in list rows)
function ZeD.Atoms.drawTextRight(panel, text, x, y, font, color)
    local c = color or ZeD.T.textSec
    local tw = ZeD.TM:MeasureStringX(font or ZeD.T.fontF1, text)
    panel:drawText(text, x - tw, y, c.r, c.g, c.b, c.a, font or ZeD.T.fontF1)
end

-- ============================================================================
-- 02. DIVIDER (draw helper)
-- A 1px line for separating content. Horizontal or vertical.
-- ============================================================================

--- Draw a horizontal divider line
-- @param panel  The parent ISPanel
-- @param x      Left edge
-- @param y      Vertical position
-- @param w      Width of the line
-- @param strong If true, uses borderS (stronger). Default uses border.
function ZeD.Atoms.drawDividerH(panel, x, y, w, strong)
    local c = strong and ZeD.T.borderS or ZeD.T.border
    local h = ZeD.T.line(ZeD.T.borderW)  -- one hairline, two in High Contrast (T.borderW is design units; T.line keeps 2 = two hairlines at 1.25 / 1.5)
    panel:drawRect(x, y, w, h, c.a, c.r, c.g, c.b)
end

--- Draw a vertical divider line
function ZeD.Atoms.drawDividerV(panel, x, y, h, strong)
    local c = strong and ZeD.T.borderS or ZeD.T.border
    local w = ZeD.T.line(ZeD.T.borderW)
    panel:drawRect(x, y, w, h, c.a, c.r, c.g, c.b)
end

--- THE GAP between a line and a pressed thing (punch 351, the director's eye, Dec 23 2026: "Look for divider lines
-- that are drawn too close to buttons"). A button, chip, tab or field stands 6u clear of any line over or under it.
-- The height of a row or strip that holds a control h px tall and ends in its own line: draw the control in the
-- middle of it (7u down; the line over it or under it takes 1). The foot band (M.bandH) is this for a push button.
-- Rows ask here; no file counts its own room round a button.
function ZeD.Atoms.ctlRowH(h)
    return h + 2 * ZeD.T.px(7)
end

-- ============================================================================
-- 02b. SELECTIVE BORDER (draw helper)
-- Like drawRectBorder but only draws the edges specified in the edges table.
-- Used by structural containers to avoid double borders at flush edges.
-- ============================================================================

--- Draw a selective border around a rectangle
-- @param panel  The parent ISPanel
-- @param x, y   Top-left position
-- @param w, h   Dimensions
-- @param edges  Table {top=bool, right=bool, bottom=bool, left=bool} — nil means all true
-- @param strong If true, uses borderS. Default uses borderS (structural borders).
function ZeD.Atoms.drawBorder(panel, x, y, w, h, edges, strong)
    local T = ZeD.T
    local c = strong ~= false and T.borderS or T.border
    local bw = T.line(T.borderW)  -- T.borderW is design units (1, HC 2): that many hairlines; the HC test below reads the raw token

    -- Default: all edges drawn
    if not edges then
        panel:drawRectBorder(x, y, w, h, c.a, c.r, c.g, c.b)
        if T.borderW >= 2 then
            do local i = (panel.zedScaled and T.px(1)) or 1; panel:drawRectBorder(x + i, y + i, w - 2 * i, h - 2 * i, c.a, c.r, c.g, c.b) end  -- HC double ring: inset by the border's own thickness (scaled on ZeD panels)
        end
        return
    end

    -- Individual edges
    if edges.top then
        panel:drawRect(x, y, w, bw, c.a, c.r, c.g, c.b)
    end
    if edges.bottom then
        panel:drawRect(x, y + h - bw, w, bw, c.a, c.r, c.g, c.b)
    end
    if edges.left then
        panel:drawRect(x, y, bw, h, c.a, c.r, c.g, c.b)
    end
    if edges.right then
        panel:drawRect(x + w - bw, y, bw, h, c.a, c.r, c.g, c.b)
    end
end

-- ============================================================================
-- 03. ICON CONTAINER (draw helper)
-- Draws a texture centered in a fixed-size box.
-- The container itself is invisible — it just positions the texture.
-- ============================================================================

--- Draw an icon texture centered in a box
-- @param panel    The parent ISPanel
-- @param texture  A Texture object from getTexture()
-- @param x, y     Top-left of the container box
-- @param size     Container size (use ZeD.T.iconSm/iconMd/iconLg/iconXl)
-- @param alpha    Optional alpha (defaults to 1.0, use disabledAlpha for disabled)
-- ----------------------------------------------------------------------------
-- PIXEL ICONS: ZeD's own one-colour icons (drawn with ZeDUI/tools/wheelpx: the
-- wheels', the container row's, the item card's marks, the windows' small
-- controls), each drawn at 16 and 24 and doubled to 32 and 48, white on clear,
-- in media/textures/ZeD/wheel/<size>/zw_<id>.png. For an icon box of `box`
-- screen px the largest drawing that fits is drawn at its own size, centred,
-- never stretched; a box under 16 scales the 16 down. The zw_ prefix keeps a
-- name off the game's packed pictures (a plain map.png loads the game's own
-- "map"); nearest filtering keeps the pixels square. ZeD_Wheel's W.iconTex is this.
-- ----------------------------------------------------------------------------
ZeD.PxIcon = ZeD.PxIcon or {}
local PXI = ZeD.PxIcon
PXI.DIR = "media/textures/ZeD/wheel/"
PXI.SIZES = { 48, 32, 24, 16 }
local _pxTex = {}
local function pxTex(size, id)
    local path = PXI.DIR .. size .. "/zw_" .. id .. ".png"
    local t = _pxTex[path]
    if t == nil then
        t = Texture.getSharedTexture(path, 3) or false   -- 3 = nearest filtering
        _pxTex[path] = t
    end
    return t or nil
end

--- The drawing of icon `id` for a box of `box` px: texture, the size to draw it at.
function PXI.tex(id, box)
    if not id then return nil, box end
    for _, s in ipairs(PXI.SIZES) do
        if s <= box then
            local t = pxTex(s, id)
            if t then return t, s end
        end
    end
    return pxTex(16, id), box
end

--- True when ZeD has a pixel icon of this id.
function PXI.has(id) return id ~= nil and pxTex(16, id) ~= nil end

-- Pixel icons the right-click strip and list draw that ContextPxIcons does not name: ZeD's own rows (QA B8-2).
-- (an add-on's own rows add theirs with PXI.addWarm, below)
local WARM_EXTRA = { "backpack", "plus", "trash" }
local _warmed = {}   -- box size -> true once asked (cleared never: a size is asked once per game)
PXI._warmAdded = PXI._warmAdded or {}   -- the add-ons' icon ids (PXI.addWarm)

-- ask the game for icon id's picture (and its marks' pictures) at size px: the texture starts loading
local function warmOne(size, id)
    local base = PXI.DIR .. size .. "/zw_" .. id
    pcall(Texture.getSharedTexture, base .. ".png", 3)
    local sm = ZeD.PxIconStripMark and ZeD.PxIconStripMark[id]
    if (ZeD.PxIconMark and ZeD.PxIconMark[id]) or sm then
        pcall(Texture.getSharedTexture, base .. "_mk.png", 3)
    end
    -- (a strip icon with more than one mark: its further pictures, _mk2 and on; the Filter, Nov 22 2026)
    if type(sm) == "table" then
        for i = 2, #sm do pcall(Texture.getSharedTexture, base .. "_mk" .. i .. ".png", 3) end
    end
end

--- Ask the game for every strip/list icon's picture at the size PXI.tex would draw in a box of `box` px, so the
--- background load starts before a cell first draws (a loose picture is blank until it has loaded: knowledge bank
--- Q247). The answers are NOT kept: an early answer could be nil if the texture system is not ready yet. Same flag
--- (3 = nearest) as pxTex, because a texture's first load fixes its filtering (Q205). Once per box size. (QA B8-2)
function PXI.warm(box)
    box = tonumber(box) or 16
    if _warmed[box] then return end
    local map = ZeD.ContextPxIcons
    if not map then return end   -- the icon table is not loaded yet: try again on the next call
    _warmed[box] = true
    -- the size PXI.tex would pick: the largest drawing not above the box, 16 under 16
    local size = 16
    for _, s in ipairs(PXI.SIZES) do
        if s <= box then size = s; break end
    end
    _warmed[box] = size   -- (the size asked at this box: an add-on's icons added later are asked there too)
    for _, id in pairs(map) do warmOne(size, id) end
    for _, id in ipairs(WARM_EXTRA) do warmOne(size, id) end
    for _, id in ipairs(PXI._warmAdded) do warmOne(size, id) end
    -- (the inventory strips' icons and their marks: Icon color, the director, Nov 22 2026)
    for id in pairs(ZeD.PxIconStripMark or {}) do warmOne(size, id) end
end

--- (1.0 add-on API, ZeD_AddonAPI.lua) An add-on's pixel icons its right-click rows and lists draw, warmed with
--- ZeD's own so they never draw blank the first time. ids: a list of ZeD pixel icon ids. Any time: icons added after
--- the warm-up are asked for at once.
function PXI.addWarm(ids)
    if type(ids) ~= "table" then return end
    for _, id in ipairs(ids) do
        if type(id) == "string" then
            local have = false
            for _, old in ipairs(PXI._warmAdded) do if old == id then have = true end end
            if not have then
                PXI._warmAdded[#PXI._warmAdded + 1] = id
                for _, size in pairs(_warmed) do
                    if type(size) == "number" then warmOne(size, id) end
                end
            end
        end
    end
end

--- (1.0 add-on API) The color of an icon's mark (its plus, minus or arrow): "blue", "red" or "gold", as
--- ZeD.PxIconMark holds them. An id ZeD already colors keeps its color. Draws zw_<id>_mk.png over the ink.
function PXI.addMark(id, color)
    if type(id) ~= "string" or (color ~= "blue" and color ~= "red" and color ~= "gold") then return false end
    ZeD.PxIconMark = ZeD.PxIconMark or {}
    if ZeD.PxIconMark[id] == nil then ZeD.PxIconMark[id] = color end
    return true
end

--- Warm at the strip's and list's icon box (T.px(16)) now. (QA B8-2)
function PXI.warmNow()
    local T = ZeD.T
    pcall(PXI.warm, (T and T.px and T.px(16)) or 16)
end
pcall(PXI.warmNow)   -- at game start (Lua load); ContextPxIcons may not be loaded yet, so also on OnGameStart (QA B8-2)
if Events and Events.OnGameStart then Events.OnGameStart.Add(PXI.warmNow) end

--- The color of icon `id`'s mark (ZeD.PxIconMark: "blue", "red" or "gold"; the older "add" reads as blue and
--- "remove" as red), or nil when it has none.
--- set: the theme's set { blue =, red =, gold = } (T.marks, on a theme surface; an older pair { add =, remove = }
--- still works), or nil for the paper's set (ZeD.Ctx.markBlue / markRed / markGold: the strip and the wheels).
--- kind: the mark's color named by the caller ("blue", "red" or "gold"), in place of ZeD.PxIconMark's: the inventory
--- strips' buttons (ZeD.PxIconStripMark, a Same type that puts in). (Icon color, the director, Nov 22 2026)
local MARK_KIND = { add = "blue", remove = "red", blue = "blue", red = "red", gold = "gold" }
local MARK_PAPER = { blue = "markBlue", red = "markRed", gold = "markGold" }
local MARK_OLD = { blue = "add", red = "remove" }
function PXI.markColor(id, set, kind)
    kind = MARK_KIND[kind or (id and ZeD.PxIconMark and ZeD.PxIconMark[id])]
    if not kind then return nil end
    if type(set) == "table" then
        local c = set[kind] or (MARK_OLD[kind] and set[MARK_OLD[kind]])
        if c then return c end
        if set.add or set.blue then return nil end   -- (a set without this color: leave the mark ink)
    end
    local C = ZeD.Ctx
    return C and (C[MARK_PAPER[kind]] or (kind == "blue" and C.markAdd) or (kind == "red" and C.markRemove)) or nil
end

--- Draw pixel icon `id` centred in the box (x, y, box), tinted (default T.text).
--- marks: also draw the icon's mark in its color over the tint (punch list 138), the mark's own picture
--- (zw_<id>_mk.png at the same size) over the whole icon: true for the paper's set, or a set { blue =, red =, gold = }
--- (T.marks on a theme surface). Callers ask for it at rest only: a pointed cell or row draws the whole icon in its
--- one tint, marks included.
--- markKind: the mark's color by name, in place of ZeD.PxIconMark's (PXI.markColor; the inventory strips: Icon color,
--- the director, Nov 22 2026). A list of names is an icon with more than one mark, each its own color: the first
--- name colors zw_<id>_mk.png, the second zw_<id>_mk2.png, and on (the strip's Filter: red and blue in, blue out).
function ZeD.Atoms.drawPxIcon(panel, id, x, y, box, alpha, tint, marks, markKind)
    local tex, s = PXI.tex(id, box)
    if not tex then return end
    local c = tint or ZeD.T.text
    local o = math.floor((box - s) / 2)
    panel:drawTextureScaledAspect(tex, x + o, y + o, s, s, alpha or 1, c.r, c.g, c.b)
    if marks then
        if type(markKind) == "table" then
            for i, k in ipairs(markKind) do
                local mc = PXI.markColor(id, marks, k)
                local mt = mc and pxTex(s, id .. "_mk" .. (i > 1 and tostring(i) or ""))
                if mt then panel:drawTextureScaledAspect(mt, x + o, y + o, s, s, alpha or 1, mc.r, mc.g, mc.b) end
            end
        else
            local mc = PXI.markColor(id, marks, markKind)
            local mt = mc and pxTex(s, id .. "_mk")
            if mt then panel:drawTextureScaledAspect(mt, x + o, y + o, s, s, alpha or 1, mc.r, mc.g, mc.b) end
        end
    end
end

function ZeD.Atoms.drawIcon(panel, texture, x, y, size, alpha, tint)
    if not texture then return end
    local a = alpha or 1.0
    -- Tint color: defaults to theme text color so white icons match the theme
    local T = ZeD.T
    local r, g, b = 1, 1, 1
    if tint then
        r, g, b = tint.r, tint.g, tint.b
    elseif T then
        r, g, b = T.text.r, T.text.g, T.text.b
    end
    -- drawTextureScaledAspect fits into bounding box preserving aspect — pass size directly
    panel:drawTextureScaledAspect(texture, x, y, size, size, a, r, g, b)
end

--- drawIcon for a world sprite (Nov 14 2026, punch list 200): a tile's picture fills only part of its tile (a
--- coffee table is a low thing in a tall tile), so the drawn pixels (the texture's offset and size in its sheet) are
--- scaled to fill the box, centered. The whole tile is drawn at that scale: the game places the drawn part inside it.
function ZeD.Atoms.drawIconTrim(panel, texture, x, y, size, alpha, tint)
    if not texture then return end
    local ok, ox, oy, tw, th, ow, oh = pcall(function()
        return texture:getOffsetX(), texture:getOffsetY(), texture:getWidth(), texture:getHeight(),
            texture:getWidthOrig(), texture:getHeightOrig()
    end)
    if not ok or not (tw and th and ow and oh) or tw <= 0 or th <= 0 or ow <= 0 or oh <= 0 then
        return ZeD.Atoms.drawIcon(panel, texture, x, y, size, alpha, tint)
    end
    local r, g, b = 1, 1, 1
    if tint then r, g, b = tint.r, tint.g, tint.b end
    local k = math.min(size / tw, size / th)
    local dx = x + (size - tw * k) / 2 - ox * k
    local dy = y + (size - th * k) / 2 - oy * k
    panel:drawTextureScaled(texture, dx, dy, ow * k, oh * k, alpha or 1.0, r, g, b)
end

-- ============================================================================
-- 04. FILL BAR (draw helper)
-- A horizontal bar showing a value as a proportion of a maximum: separate segments in the framed strip, ten for an
-- amount, five for a status (graduated: green, yellow, red, a condition or a health).
-- ============================================================================

--- Draw a fill bar
-- @param panel     The parent ISPanel
-- @param x, y      Top-left position
-- @param w         Total width of the bar (at least ZeD.Atoms.fillBarMinW() for ten distinct segments)
-- @param percent   Fill amount, 0.0 to 1.0
-- @param graduated If true, a status bar: five segments and the status color (ZeD.Atoms.statusColor)
-- @param fillColor Optional fixed fill color (overrides graduated logic)
-- @param h         Optional height; default T.fillBarH (13 / 15 Large). List rows use ZeD.Atoms.fillBarCompactH()
-- @param label     Optional: what the bar reads, for the help line ("Condition" gives "Condition 64%");
--                  nil gives the value alone ("64%")
-- @return hovered  true while the pointer is on the bar (its value is in the help line)
--
-- The System 7 "About This Macintosh" bar — a chunky strip, not a glowing line:
-- a framed strip with a dark well; no 1-5 unit lines, no glow, no gradient. Every condition and amount bar
-- draws through here.
-- An amount's fill is ten separate segments (ZeD.Atoms.drawSegFill), lit or dark, never part-lit, one per tenth —
-- the segments help read the amount at a glance. Rounding is strict: a
-- segment lights only when its whole tenth is reached (4% lights none, 64% six, 100% all ten). A status bar (a
-- condition, a health: graduated) has five, rounded up, so it reads empty only at nothing left and a nearly new item
-- full (punch list 143, the director, Nov 10 2026: "Conditions should be OK with 5"). Pointing at the
-- bar puts the exact value in the window's help line. What moves on its own stays smooth (ZeD.Atoms.drawSmoothBar:
-- the progress band, uploads, crafting, a timed action's busy bar), as does a slider's track (its thumb sits
-- anywhere along it).
function ZeD.Atoms.fillBarCompactH()
    return ZeD.T.px(8)
end

local FILL_SEGS = 10
ZeD.Atoms.FILL_SEGS = FILL_SEGS
local SEG_FILL = { framed = true, exactH = true }   -- (the segment atom's framed look at the caller's height)

-- A status bar's segments (a condition, a health: ZeD.Atoms.drawFillBar's graduated bars). Skills keep ten, one a level.
local STATUS_SEGS = 5
ZeD.Atoms.STATUS_SEGS = STATUS_SEGS

--- How many of n segments a share lights: whole steps only (n default 10)
function ZeD.Atoms.fillSegsLit(percent, n)
    n = n or FILL_SEGS
    local p = percent or 0
    if p <= 0 then return 0 end
    if p >= 1 then return n end
    return math.floor(p * n + 1e-6)   -- (the 1e-6: 0.7 * 10 is 6.999... in floating point)
end

--- How many of a status bar's five segments a share lights: rounded up, so any share above nothing lights one and
--- only a whole one lights all five (95% reads as full, a broken item as empty)
function ZeD.Atoms.statusSegsLit(percent, n)
    n = n or STATUS_SEGS   -- (n: a status bar of fewer segments, a shaped grid's small square: three)
    local p = percent or 0
    if p <= 0 then return 0 end
    if p >= 1 then return n end
    return math.max(1, math.ceil(p * n - 1e-6))   -- (the 1e-6: 0.6 * 5 is 3.0000000000000004)
end

--- The status color of a share (a condition, a health, 0 to 1), by the segments it lights on a status bar: four or
--- five green (over 60%), two or three yellow, one or none red (20% and under). Every status bar and every reading
--- colored beside one asks here, so a bar and its words never disagree (punch list 143). text: the warning's text
--- shade (T.warningText) for words.
function ZeD.Atoms.statusColor(percent, text)
    local T = ZeD.T
    local lit = ZeD.Atoms.statusSegsLit(percent)
    if lit >= 4 then return T.positive end
    if lit >= 2 then return (text and T.warningText) or T.warning end
    return T.danger
end

--- The narrowest fill bar that still shows n (default 10) distinct segments: a hairline each, a hairline gap
-- between, the frame both sides (21 px at 1x and below, 42 at 2x)
function ZeD.Atoms.fillBarMinW(n)
    local T = ZeD.T
    n = n or FILL_SEGS
    return 2 * T.line(T.borderW) + (2 * n - 1) * T.hair
end

--- The bar at the right of a list row (Skills, ZeD.Molecules.drawStatBarRow): 41 units, ten 3-unit segments
function ZeD.Atoms.rowBarW()
    return ZeD.T.px(41)
end

-- "64%": a share as the help line words it (whole percent, rounded down as the segments are); kept per value
local _pctText = {}
function ZeD.Atoms.pctText(percent)
    local v = math.floor(math.max(0, math.min(1, percent or 0)) * 100 + 1e-6)
    local s = _pctText[v]
    if not s then s = tostring(v) .. "%"; _pctText[v] = s end
    return s
end

--- A load over a capacity, written the one way the mod writes it: "5.8 / 28 kg", the load to one decimal and the
--- capacity to one decimal without a ".0" when it is whole (UI_ZeD_Char_WeightOfMax). The inventory headings, the
--- Character window's title bar and the item card's capacity all use it. With no capacity (the floor) the load
--- alone, as a single weight is written: "2.0 kg".
function ZeD.Atoms.loadText(load, cap)
    local l = string.format("%.1f", tonumber(load) or 0)
    local cn = tonumber(cap) or 0
    if cn <= 0 then return ZeD.tr("UI_ZeD_Inv_LoadKg", l) end
    local c = string.format("%.1f", cn)
    if string.sub(c, -2) == ".0" then c = string.sub(c, 1, -3) end
    return ZeD.tr("UI_ZeD_Char_WeightOfMax", l, c)
end

--- The help line's words for a fill bar: "Condition 64%", or "64%" with no label
function ZeD.Atoms.fillBarHelp(percent, label)
    local s = ZeD.Atoms.pctText(percent)
    if label and label ~= "" then return ZeD.tr("UI_ZeD_Bar_Help", label, s) end
    return s
end

--- Draw n separate segments in the framed strip, k of them lit: the one look of every fill bar.
-- 1u frame (2u High contrast) round the T.base well, the cells inside sharing its width evenly with a hairline
-- of well between them; lit cells flat in the bar's colour, dark ones T.surf3. Skills give one segment per level
-- (n = 10), a farm plot's stages one per stage (n = 6); every other bar asks ZeD.Atoms.drawFillBar (an amount 10,
-- a status 5).
-- @return hovered  true while the pointer is on the strip (the caller words the help line)
function ZeD.Atoms.drawSegFill(panel, x, y, w, h, n, k, color)
    local T = ZeD.T
    ZeD.Atoms.drawSegBar(panel, x, y, w, h, n, k, color or T.accent, T.surf3, T.hair, SEG_FILL)
    return ZeD.Atoms.mouseIn(panel, x, y, w, h)
end

-- segs (optional, Nov 17 2026, the director: "3 bars, 3 segments" in Multi-Slot's shaped grid): the strip's segment
-- count in place of the usual five (status) or ten (amount); nil keeps those.
function ZeD.Atoms.drawFillBar(panel, x, y, w, percent, graduated, fillColor, h, label, segs)
    local T = ZeD.T
    h = h or T.fillBarH
    percent = math.max(0.0, math.min(1.0, percent or 0))
    local fc = fillColor
    if not fc then fc = graduated and ZeD.Atoms.statusColor(percent) or T.accent end
    local hov
    if graduated then
        hov = ZeD.Atoms.drawSegFill(panel, x, y, w, h, segs or STATUS_SEGS, ZeD.Atoms.statusSegsLit(percent, segs), fc)
    else
        hov = ZeD.Atoms.drawSegFill(panel, x, y, w, h, segs or FILL_SEGS, ZeD.Atoms.fillSegsLit(percent, segs), fc)
    end
    if hov and ZeD.Help then ZeD.Help.set(panel, ZeD.Atoms.fillBarHelp(percent, label)) end
    return hov
end

--- The smooth strip (the fill bar's older, un-segmented look): a flat fill to the exact share. For what moves on
-- its own (the progress band, uploads, crafting, a timed action's busy bar), a slider's track, and the bare frame
-- and well other atoms draw their own marks in (percent 0: the ammo pouch's rounds, a Skills row extra's lane).
-- Same arguments as ZeD.Atoms.drawFillBar, less the label.
function ZeD.Atoms.drawSmoothBar(panel, x, y, w, percent, graduated, fillColor, h)
    local T = ZeD.T
    h = h or T.fillBarH
    local bw = T.line(T.borderW)  -- T.borderW is design units (1, HC 2): that many hairlines; the HC test below reads the raw token

    -- Clamp percent
    percent = math.max(0.0, math.min(1.0, percent or 0))

    -- The well (the empty portion): the deepest surface, solid, so the strip reads the same over any see-through
    local bg = T.base
    panel:drawRect(x, y, w, h, 1, bg.r, bg.g, bg.b)

    -- Fill portion
    local fillW = math.max(0, math.floor((w - bw * 2) * percent))
    if fillW > 0 then
        -- Determine fill color
        local fc
        if fillColor then
            fc = fillColor
        elseif graduated then
            fc = ZeD.Atoms.statusColor(percent)
        else
            fc = T.accent
        end
        -- Minimum visible width of 2 units so tiny values still show; a flat, solid fill (no half-alpha glow)
        fillW = math.max(T.px(2), fillW)
        panel:drawRect(x + bw, y + bw, fillW, h - bw * 2, 1, fc.r, fc.g, fc.b)
    end

    -- Border (drawn on top)
    local bc = T.borderS
    panel:drawRectBorder(x, y, w, h, bc.a, bc.r, bc.g, bc.b)
    -- If High Contrast, draw a second border inset by 1px for thickness
    if T.borderW >= 2 then
        do local i = (panel.zedScaled and T.px(1)) or 1; panel:drawRectBorder(x + i, y + i, w - 2 * i, h - 2 * i, bc.a, bc.r, bc.g, bc.b) end  -- HC double ring: inset by the border's own thickness (scaled on ZeD panels)
    end
end

-- ============================================================================
-- 04a. GRADIENT BAR (draw helper)
-- Multi-stop horizontal gradient bar with a needle indicator.
-- General-purpose gauge for any 0-1 metric visualization.
--
-- stops:   Array of color tables (defaults to thermal 5-stop spectrum)
-- needlePct: 0.0 to 1.0 — position of the white needle indicator
-- ============================================================================

function ZeD.Atoms.drawGradientBar(panel, x, y, w, h, needlePct, stops)
    local T = ZeD.T
    stops = stops or { T.tempCold, T.tempCool, T.tempNorm, T.tempWarm, T.tempHot }
    local numSegs = #stops - 1
    if numSegs < 1 then return end
    local segW = w / numSegs

    -- Solid steps (the status bars' rule: no half-alpha), each stop then the halfway colour
    -- to the next, on whole pixels so neighbours meet without a seam or an overlap
    local x0 = x
    for si = 1, numSegs do
        local c1 = stops[si]
        local c2 = stops[si + 1]
        local xm = x + math.floor((si - 0.5) * segW + 0.5)
        local x1 = (si == numSegs) and (x + w) or (x + math.floor(si * segW + 0.5))
        panel:drawRect(x0, y, xm - x0, h, 1, c1.r, c1.g, c1.b)
        panel:drawRect(xm, y, x1 - xm, h, 1, (c1.r + c2.r) / 2, (c1.g + c2.g) / 2, (c1.b + c2.b) / 2)
        x0 = x1
    end

    -- the frame: 1u, 2u on High contrast
    ZeD.Atoms.frame(panel, x, y, w, h, T.borderS, 1, T.line(T.borderW))

    local clampedPct = math.max(0, math.min(1, needlePct or 0))
    local needleX = x + math.floor(w * clampedPct)
    panel:drawRect(needleX - T.px(1), y - T.px(1), T.px(1) * 2, h + T.px(1) * 2, 0.9, 1.0, 1.0, 1.0)
end

-- ============================================================================
-- 04b. BAR SEGMENTS (draw helper)
-- Multi-segment fill bar — background + stacked fills + border, no button.
-- Used for zone-top condition readout in the clothing detail zone.
-- ============================================================================

--- Draw a multi-segment fill bar.
-- @param panel  ISPanel
-- @param x, y   Top-left (local coords)
-- @param w      Total width
-- @param h      Bar height (use T.fillBarH for standard)
-- @param segs   Array of {ratio=0..1, color={r,g,b,a}} drawn left-to-right
function ZeD.Atoms.drawBarSegs(panel, x, y, w, h, segs)
    local T = ZeD.T
    local bg = T.surf3
    panel:drawRect(x, y, w, h, bg.a, bg.r, bg.g, bg.b)
    local fx = x
    for _, seg in ipairs(segs) do
        if seg.ratio > 0 and seg.color then
            local fw = math.max(T.px(1), math.floor(w * seg.ratio))
            local c = seg.color
            panel:drawRect(fx, y, fw, h, c.a or 0.55, c.r, c.g, c.b)
            fx = fx + fw
        end
    end
    local bc = T.border
    panel:drawRectBorder(x, y, w, h, bc.a, bc.r, bc.g, bc.b)
end

-- ============================================================================
-- 04c. SEGMENTED BAR — K-of-N discrete cells
-- Different from drawBarSegs above: this draws N independent segment cells
-- left-to-right with a 1px gap between each. The first K are painted in
-- onColor, the remaining (N-K) in offColor. Used by the radio chassis for
-- BATT (4 segs) and VOL (8 segs) readouts on both Premium VFD and ValuTech LCD,
-- and (framed) every fill bar: ZeD.Atoms.drawSegFill.
-- ============================================================================

--- Draw N discrete segment cells with K of them lit.
-- @param panel    ISPanel
-- @param x, y     Top-left in panel-local coords
-- @param w, h     Total bar width / height
-- @param n        Total segment count (e.g., 8 for VOL)
-- @param k        Lit segment count, [0..n] (clamped)
-- @param onColor  Color for lit segments — RGBA table (framed: default the accent)
-- @param offColor Color for unlit segments — RGBA table (framed: nil shows the well)
-- @param gap      Pixels between segments (default 1)
-- @param opts     Optional { framed = true }: a meter in the window, the
--                 fill bar's look: a 1u borderS frame (2u High contrast) round a solid dark
--                 well (T.base), the cells inside it, at least 8u tall whatever h says.
--                 Without it the bare cells, as the radio's printed LCD draws them.
--                 { framed = true, exactH = true }: framed at h exactly (the fill bars:
--                 ZeD.Atoms.drawSegFill, whose grid-cell and slot strips are under 8u).
-- @return height  the height drawn (framed: at least 8u, or h with exactH)
-- The framed strip's cells for n cells in an inside w wide with gap between them: a flat list, each
-- cell's left edge from the inside's left then its width (2 numbers a cell), worked out as the strip
-- always did. Kept by n, gap and w (every fill bar of a list asks the same few each frame); past
-- SEG_KEEP kept the store starts over.
local SEG_KEEP = 256
local _seg, _segN = {}, 0
local function segCells(n, gap, w)
    local byN = _seg[n]
    if not byN then byN = {}; _seg[n] = byN end
    local byG = byN[gap]
    if not byG then byG = {}; byN[gap] = byG end
    local cells = byG[w]
    if cells then return cells end
    cells = {}
    local span = w + gap
    for i = 1, n do
        local s = math.floor((i - 1) * span / n)
        cells[#cells + 1] = s
        cells[#cells + 1] = math.floor(i * span / n) - gap - s
    end
    if _segN >= SEG_KEEP then _seg, _segN = {}, 0 end
    _segN = _segN + 1
    if w == w then
        byN = _seg[n] or {}; _seg[n] = byN
        byG = byN[gap] or {}; byN[gap] = byG
        byG[w] = cells
    end
    return cells
end

-- The framed strip's evenly spread cells (drawSegBar) for n cells in an inside w wide with gap between them, from the
-- inside's left: cellW a cell's width, widths each cell's, ends each cell's right edge, runs the gaps as runs the same
-- distance apart (by how many gaps show, made when first asked for: segRuns). Kept by n, gap and w, as segCells (tab
-- speed, Dec 10 2026: a tab's bars worked the same sums out again every frame).
local _geo, _geoN = {}, 0
local function segGeo(n, gap, w)
    local byN = _geo[n]
    local byG = byN and byN[gap]
    local g = byG and byG[w]
    if g then return g end
    g = { cellW = math.floor((w - (n - 1) * gap) / n), widths = {}, ends = {}, runs = {} }
    local cellW = g.cellW
    local pitch = cellW + gap
    local r = w - (n * cellW + (n - 1) * gap)         -- (spare pixels, fewer than n)
    local wa = math.ceil(r / 2)                        -- (the first wa cells and the last r - wa a pixel wider)
    local wbFrom = n - (r - wa)                        -- (cells past this one are wide at the far end)
    g.wa, g.wbFrom, g.pitch = wa, wbFrom, pitch
    for i = 1, n do
        local j = i - 1
        local cw = cellW + (((i <= wa) or (i > wbFrom)) and 1 or 0)
        g.widths[i] = cw
        g.ends[i] = j * pitch + math.min(j, wa) + math.max(0, j - wbFrom) + cw
    end
    if _geoN >= SEG_KEEP then _geo, _geoN = {}, 0 end
    _geoN = _geoN + 1
    if w == w then
        byN = _geo[n] or {}; _geo[n] = byN
        byG = byN[gap] or {}; byN[gap] = byG
        byG[w] = g
    end
    return g
end
-- the first `gaps` gaps as a flat list, three numbers a run: its first gap's place from the inside's left, how many
-- gaps, and the cells' width between them (the gap after cell i sits at the cell's right edge)
local function segRuns(g, gaps)
    local out = g.runs[gaps]
    if out then return out end
    out = {}
    local widths = g.widths
    local i = 1
    while i <= gaps do
        local cw = (i < gaps) and widths[i + 1] or g.cellW
        local m = 1
        while i + m <= gaps and widths[i + m] == cw do m = m + 1 end
        local n = #out
        out[n + 1], out[n + 2], out[n + 3] = g.ends[i], m, cw
        i = i + m
    end
    g.runs[gaps] = out
    return out
end

-- The gaps drawn over the cells in colour c (the well's), a run at a time (segRuns), x the inside's left: one draw a
-- run from the line texture seg.png (its row for this cell width and gap: gap lit, cellW clear, repeated, at 1:1
-- across and stretched down, nearest filtering: the gaps' own pixels, tinted), where the panel's rects are the plain
-- ones (ZeD.Atoms.lineJo, AtomExtensions); else one rect a gap.
local SEG_MAX_CELL, SEG_MAX_GAP, SEG_LEN = 64, 4, 1024
local function segGaps(panel, x, y, runs, gap, h, c)
    local A = ZeD.Atoms
    local jo = A.lineJo and gap <= SEG_MAX_GAP and gap == math.floor(gap) and A.lineJo(panel)
    local tex = jo and A.lineTex("seg")
    local r, g, b = c.r, c.g, c.b
    for i = 1, #runs, 3 do
        local gx, m, cellW = x + runs[i], runs[i + 1], runs[i + 2]
        local pitch = cellW + gap
        local spanW = (m - 1) * pitch + gap
        if tex and cellW <= SEG_MAX_CELL and spanW <= SEG_LEN then
            jo:DrawSubTextureRGBA(tex, 0, (gap - 1) * SEG_MAX_CELL + cellW - 1, spanW, 1, gx, y, spanW, h, r, g, b, 1)
        else
            for j = 0, m - 1 do panel:drawRect(gx + j * pitch, y, gap, h, 1, r, g, b) end
        end
    end
end

function ZeD.Atoms.drawSegBar(panel, x, y, w, h, n, k, onColor, offColor, gap, opts)
    local T = ZeD.T
    if n <= 0 then return 0 end
    gap = gap or T.px(1)
    if k < 0 then k = 0 end
    if k > n then k = n end
    if opts and opts.framed then
        local fh = opts.exactH and h or math.max(h, T.px(8))
        local bw = T.line(T.borderW)
        -- the frame as the strip in its colour with the well over its inside: two rects, not five (every fill
        -- bar draws here each frame, a list of them at once)
        local bs, bg = T.borderS, T.base
        panel:drawRect(x, y, w, fh, bs.a or 1, bs.r, bs.g, bs.b)
        x, y, w, h = x + bw, y + bw, w - 2 * bw, fh - 2 * bw
        onColor = onColor or T.accent
        -- an inside too short for a pixel per cell and every gap closes the gaps rather than drop a cell
        if w < n + (n - 1) * gap then gap = 0 end
        -- Every cell within a pixel of the others (the director, Nov 10 2026, after QA measured the Cond column:
        -- "Keep 10, spread evenly"; the two end cells used to take every pixel left over, 5 and 6 px beside 3):
        -- the spare pixels go one a cell to the cells nearest the two ends, as many at each end as they go, so the
        -- cells meet the frame at both ends. At most seven draws a bar: the frame, the lit cells as one rect, the
        -- dark cells (or the well) as one, then the gaps in the well's colour, a run per stretch of equal cells (segGaps).
        local geo = segGeo(n, gap, w)
        if geo.cellW >= 1 then
            -- (the k-th cell's right edge)
            local litEnd = x + w
            if k > 0 and k < n then
                local e = geo.ends[k]
                if not e then   -- (a share of a cell: none of the bars asks for one)
                    local j = k - 1
                    e = j * geo.pitch + math.min(j, geo.wa) + math.max(0, j - geo.wbFrom)
                        + geo.cellW + (((k <= geo.wa) or (k > geo.wbFrom)) and 1 or 0)
                end
                litEnd = x + e
            end
            if k > 0 then panel:drawRect(x, y, litEnd - x, h, 1, onColor.r, onColor.g, onColor.b) end
            if k < n then
                local rest = offColor or bg
                local from = (k > 0) and litEnd or x
                panel:drawRect(from, y, x + w - from, h, 1, rest.r, rest.g, rest.b)
            end
            -- (with no dark colour the cells past the lit ones are the well already: only the lit ones' gaps)
            local gaps = offColor and (n - 1) or math.max(0, k - 1)
            if gap > 0 and gaps > 0 then segGaps(panel, x, y, segRuns(geo, gaps), gap, h, bg) end
            return fh
        end
        panel:drawRect(x, y, w, h, 1, bg.r, bg.g, bg.b)
        -- (narrower than a pixel a cell: the cells share the inside unevenly, as they always did;
        -- each cell's left edge and width from the inside's left, kept by n, gap and width: segCells)
        local cells = segCells(n, gap, w)
        local i2 = 0
        for i = 1, n do
            local c = (i <= k) and onColor or offColor
            local cw = cells[i2 + 2]
            if c and cw > 0 then panel:drawRect(x + cells[i2 + 1], y, cw, h, 1, c.r, c.g, c.b) end
            i2 = i2 + 2
        end
        return fh
    end
    -- Width per segment after subtracting (n-1) gaps. Floor so we never overrun.
    local segW = math.floor((w - gap * (n - 1)) / n)
    if segW < T.px(1) then segW = T.px(1) end
    for i = 1, n do
        local sx = x + (i - 1) * (segW + gap)
        local c  = (i <= k) and onColor or offColor
        if c then
            panel:drawRect(sx, y, segW, h, c.a or 1.0, c.r, c.g, c.b)
        end
    end
    return h
end

-- ============================================================================
-- 05. CHECKBOX (draw helper)
-- A square toggle with an X mark when checked. System 6 style.
-- ============================================================================

--- Draw a checkbox
-- @param panel   The parent ISPanel
-- @param x, y    Top-left position
-- @param checked Boolean — is it on?
-- @param hovered Boolean — is the mouse over it?
-- @param disabled Boolean — is it grayed out?
function ZeD.Atoms.drawCheckbox(panel, x, y, checked, hovered, disabled)
    local T = ZeD.T
    local sz = T.checkboxSz
    local alpha = disabled and T.disabledAlpha or 1.0

    -- Background
    if checked then
        local ac = T.accent
        panel:drawRect(x, y, sz, sz, ac.a * alpha, ac.r, ac.g, ac.b)
    else
        local bg = hovered and T.hover or T.surf2
        panel:drawRect(x, y, sz, sz, bg.a * alpha, bg.r, bg.g, bg.b)
    end

    -- Border
    local bc = checked and T.accent or T.borderS
    panel:drawRectBorder(x, y, sz, sz, bc.a * alpha, bc.r, bc.g, bc.b)

    -- X mark when checked (two diagonal lines)
    if checked then
        local tc = T.textOnAccent
        local m = T.px(3)  -- margin from edge for the X
        -- Top-left to bottom-right
        -- PZ doesn't have drawLine, so we draw thin rects at angles
        -- Approximate with a series of 1px rects along the diagonal
        local u = T.px(1)  -- strokes are 1 design px; the loop steps one dot at a time
        for i = 0, sz - m * 2 - u, u do
            local px = x + m + i
            local py = y + m + i
            panel:drawRect(px, py, u, u, tc.a * alpha, tc.r, tc.g, tc.b)
            -- Other diagonal
            local py2 = y + sz - m - u - i
            panel:drawRect(px, py2, u, u, tc.a * alpha, tc.r, tc.g, tc.b)
        end
    end
end

-- ============================================================================
-- 05b. RADIO BUTTON (draw helper)
-- The System 7 round radio button, for one of a few choices: a pixel circle on
-- the hairline grid (12 x 12 cells, each T.hair square), the centre filled when
-- on. Round is right here (and on hardware knobs): it is a real 1993 part.
-- Status marks stay square.
-- ============================================================================

-- per row (0-based from the top): runs { firstCol, count } of the outline, the
-- inside and the centre dot
local RADIO_N = 12
local RADIO_OUT = {
    { {4, 4} }, { {2, 2}, {8, 2} }, { {1, 1}, {10, 1} }, { {1, 1}, {10, 1} },
    { {0, 1}, {11, 1} }, { {0, 1}, {11, 1} }, { {0, 1}, {11, 1} }, { {0, 1}, {11, 1} },
    { {1, 1}, {10, 1} }, { {1, 1}, {10, 1} }, { {2, 2}, {8, 2} }, { {4, 4} },
}
local RADIO_IN = { false, {4, 4}, {2, 8}, {2, 8}, {1, 10}, {1, 10}, {1, 10}, {1, 10}, {2, 8}, {2, 8}, {4, 4}, false }
local RADIO_DOT = { false, false, false, {4, 4}, {3, 6}, {3, 6}, {3, 6}, {3, 6}, {4, 4}, false, false, false }

--- The radio button's size in screen px (it is square).
function ZeD.Atoms.radioSize()
    return RADIO_N * ZeD.T.hair
end

--- Draw a radio button with its top-left at (x, y).
-- @param on    the choice is the current one
-- @param opts  optional { hover = bool, disabled = bool }
-- @return size (px, square)
function ZeD.Atoms.drawRadio(panel, x, y, on, opts)
    local T = ZeD.T
    opts = opts or NO_OPTS
    local u = T.hair
    local a = opts.disabled and T.disabledAlpha or 1
    local inner = (opts.hover and not opts.disabled) and T.hover or T.surf2
    local ia = (inner.a or 1) * a
    for r = 1, RADIO_N do
        local s = RADIO_IN[r]
        if s then panel:drawRect(x + s[1] * u, y + (r - 1) * u, s[2] * u, u, ia, inner.r, inner.g, inner.b) end
    end
    local bc = on and T.accent or T.borderS
    local ba = (bc.a or 1) * a
    for r = 1, RADIO_N do
        for _, s in ipairs(RADIO_OUT[r]) do
            panel:drawRect(x + s[1] * u, y + (r - 1) * u, s[2] * u, u, ba, bc.r, bc.g, bc.b)
        end
    end
    if on then
        local dc = T.accent
        local da = (dc.a or 1) * a
        for r = 1, RADIO_N do
            local s = RADIO_DOT[r]
            if s then panel:drawRect(x + s[1] * u, y + (r - 1) * u, s[2] * u, u, da, dc.r, dc.g, dc.b) end
        end
    end
    return RADIO_N * u
end

-- ============================================================================
-- 06. TAG (draw helper)
-- The one look for a small word that names a state: the status dot and the
-- word, as the Zombies Killed rows (drawStatRowDot). 16u tall, F1, sentence case,
-- and when the state has a status a 6u square mark in its colour, 4u before the
-- word. No box, no padding, no tinted fill, no coloured words: the mark carries
-- the colour. ZeD.Molecules.drawTag is the public name; A.drawBadge and the
-- card's flag chips draw through this, so every caller has the one look.
-- (until Nov 11 2026 each tag sat in a 1u borderS outline with 5u side padding:
-- the director, "pills and bordered chips read as modern web design")
-- ============================================================================

-- the tag's size and parts, shared by drawTag and tagW: width, the words as drawn,
-- font, mark size, mark gap, content width
local function tagMeasure(T, text, marked, opts)
    local font = opts.font or T.fontF1
    local s = text and tostring(text) or ""
    if not opts.keepCase then s = textCase(s) end
    local sq = marked and T.px(6) or 0
    local gap = marked and (opts.markGap or T.px(4)) or 0
    local contentW = sq + gap + ZeD.TM:MeasureStringX(font, s)
    return math.max(opts.minW or 0, contentW), s, font, sq, gap, contentW
end

--- The width drawTag draws for these words (marked = it carries a status mark;
-- opts as drawTag: font, minW, keepCase, markGap), so a layout can place a tag
-- before drawing it instead of copying its sizes. Its height is 16u (opts.h).
function ZeD.Atoms.tagW(text, marked, opts)
    local w = tagMeasure(ZeD.T, text, marked, opts or NO_OPTS)
    return w
end

--- Draw a tag.
-- @param statusColor  nil (no mark) or the colour of the 6u square mark
-- @param opts  optional { font, h, minW, keepCase, alpha, hollow, textColor, markGap }
--   h / minW give a room at least that size (drawBadge keeps the room it always had,
--   so callers that measure it themselves still line up); the mark and word are
--   centred in a wider room, from x otherwise. markGap = the room between the mark
--   and the word (4u). hollow = the mark as a 1u outline (an "off" state).
--   (frameColor, the outline's colour, is no longer read: there is no outline)
-- @return width, height
function ZeD.Atoms.drawTag(panel, x, y, text, statusColor, opts)
    local T = ZeD.T
    opts = opts or NO_OPTS
    local tm = ZeD.TM
    local w, s, font, sq, gap, contentW = tagMeasure(T, text, statusColor ~= nil, opts)
    local h = opts.h or T.px(16)
    local a = opts.alpha or 1
    local cx = x + math.floor((w - contentW) / 2)
    if statusColor then
        local sy = y + math.floor((h - sq) / 2)
        if opts.hollow then
            ZeD.Atoms.frame(panel, cx, sy, sq, sq, statusColor, a)
        else
            panel:drawRect(cx, sy, sq, sq, (statusColor.a or 1) * a, statusColor.r, statusColor.g, statusColor.b)
        end
        cx = cx + sq + gap
    end
    local tc = opts.textColor or T.text
    panel:drawText(s, cx, y + math.floor((h - tm:getFontHeight(font)) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * a, font)
    return w, h
end

-- a badge variant's status colour (accent and neutral carry no status: no mark)
local function badgeStatus(T, variant)
    if variant == "danger" then return T.danger
    elseif variant == "warning" then return T.warning
    elseif variant == "positive" then return T.positive
    elseif variant == "info" then return T.info end
    return nil
end

--- Draw a badge: now the tag look (drawTag), in the room the old badge took, so
-- the callers that measure that box themselves (text + badgePadX / badgePadY in
-- their font) still line up. The words read in sentence case whatever case they
-- arrive in; the variant becomes the status mark (danger, warning, positive,
-- info), accent and neutral draw none.
-- @return width, height
function ZeD.Atoms.drawBadge(panel, text, x, y, variant, disabled, font, noUpper)
    local T = ZeD.T
    local f = font or T.fontF3
    local s = text and tostring(text) or ""
    local old = noUpper and s or ZeD.upper(s)   -- the words the old box was measured on
    local tm = ZeD.TM
    local minW = tm:MeasureStringX(f, old) + T.sp.badgePadX * 2
    local h = tm:MeasureStringY(f, old) + T.sp.badgePadY * 2
    return ZeD.Atoms.drawTag(panel, x, y, s, badgeStatus(T, variant),
        { font = f, h = h, minW = minW, alpha = disabled and T.disabledAlpha or nil })
end

-- ============================================================================
-- 06b. STATUS MARKS (draw helpers)
-- A status is a 6u square in the status colour (no round dots anywhere in
-- the UI), one size everywhere. The `size` the callers pass is
-- the box they laid out for the mark: the square is centred in it, so rows that
-- were measured for a 7u or 8u dot stay lined up.
-- ============================================================================

local function markOrigin(x, y, size, sq)
    if not size then return x, y end
    local off = math.floor((size - sq) / 2)
    return x + off, y + off
end

--- A filled 6u status square.
function ZeD.Atoms.drawStatusDot(panel, x, y, color, size)
    if not color then return end
    local sq = ZeD.T.px(6)
    x, y = markOrigin(x, y, size or ZeD.T.px(7), sq)
    panel:drawRect(x, y, sq, sq, color.a or 1, color.r, color.g, color.b)
end

--- A hollow 6u status square (1u border): a state that is neither go nor stop
-- (a recipe that needs a station), NEEDS lines, unread.
function ZeD.Atoms.drawStatusHollow(panel, x, y, color, size)
    if not color then return end
    local sq = ZeD.T.px(6)
    x, y = markOrigin(x, y, size or ZeD.T.px(7), sq)
    ZeD.Atoms.frame(panel, x, y, sq, sq, color)
end

-- the older name of the hollow mark (it was a ring)
ZeD.Atoms.drawStatusRing = ZeD.Atoms.drawStatusHollow

--- A half status square: the outline with its left half filled (a half-read mark).
function ZeD.Atoms.drawStatusHalf(panel, x, y, color, size)
    if not color then return end
    local sq = ZeD.T.px(6)
    x, y = markOrigin(x, y, size or ZeD.T.px(7), sq)
    ZeD.Atoms.frame(panel, x, y, sq, sq, color)
    panel:drawRect(x, y, math.floor(sq / 2), sq, color.a or 1, color.r, color.g, color.b)
end

-- ============================================================================
-- 06c. LAMP (draw helper)
-- A lamp on a piece of hardware (a plate, a faceplate, the belt) stays round:
-- it is a real bulb, not a status mark. A filled circle made of whole screen-pixel
-- rows, so its edge is crisp at every scale (as the belt's discs); the rows are
-- worked out once per size, equal neighbouring rows merged into one rectangle.
-- ============================================================================

local _lampShapes, _lampN = {}, 0
local function lampShape(d)
    local e = _lampShapes[d]
    if e then return e end
    local rad = d / 2
    local rx, ry, rw, rh, n = {}, {}, {}, {}, 0
    for row = 0, d - 1 do
        local dy = math.abs(row + 0.5 - rad)
        local half = math.sqrt(math.max(0, rad * rad - dy * dy))
        local x0 = math.floor(rad - half + 0.5)
        local w = d - 2 * x0
        if w > 0 then
            if n > 0 and rx[n] == x0 and rw[n] == w and ry[n] + rh[n] == row then
                rh[n] = rh[n] + 1
            else
                n = n + 1
                rx[n], ry[n], rw[n], rh[n] = x0, row, w, 1
            end
        end
    end
    e = { n = n, x = rx, y = ry, w = rw, h = rh }
    -- (a handful of sizes in use; a long walk through the scales starts the table over)
    _lampN = _lampN + 1
    if _lampN > 32 then _lampShapes, _lampN = {}, 1 end
    _lampShapes[d] = e
    return e
end

--- Draw a round lamp in the box (x, y, d x d).
-- @param d      diameter in screen px (default T.px(6)); whole pixels
-- @param color  the lamp's colour
-- @param a      optional alpha (default the colour's own)
function ZeD.Atoms.drawLamp(panel, x, y, d, color, a)
    if not color then return end
    d = math.floor(d or ZeD.T.px(6))
    if d <= 0 then return end
    a = a or color.a or 1
    local e = lampShape(d)
    local ex, ey, ew, eh = e.x, e.y, e.w, e.h
    local r, g, b = color.r, color.g, color.b
    for i = 1, e.n do panel:drawRect(x + ex[i], y + ey[i], ew[i], eh[i], a, r, g, b) end
end

-- ============================================================================
-- 07. TOOLTIP BUBBLE (component factory)
-- A floating panel for hover information, drawn as the balloon (Balloon.lua):
-- the first "heading" line is its title, the rest its lines. Created as an
-- ISPanel that gets added to UIManager when shown, removed when hidden; it is
-- the box alone (no tail), sized to its words.
-- ============================================================================

ZeD_Tooltip = ISPanel:derive("ZeD_Tooltip")

function ZeD_Tooltip:new(x, y)
    local o = ISPanel:new(x, y, ZeD.T.px(100), ZeD.T.px(40))
    setmetatable(o, self)
    self.__index = self
    o.lines = {}           -- Array of {text=, variant=} where variant is "heading","body","secondary"
    o.moveWithMouse = false
    o.visible = false
    o.background = false
    return o
end

--- Set tooltip content. Call before showing.
-- @param lines  Array of {text=string, variant="heading"|"body"|"secondary"}
function ZeD_Tooltip:setContent(lines)
    self.lines = lines or {}
    self:recalcSize()
end

-- the balloon content for the lines: a heading is the title, a secondary line is figures (F3, dim)
function ZeD_Tooltip:_content()
    local T = ZeD.T
    local c = { kind = "rich", title = nil, lines = {} }
    for _, line in ipairs(self.lines) do
        if line.variant == "heading" and not c.title then
            c.title = line.text
        elseif line.variant == "secondary" then
            c.lines[#c.lines + 1] = { text = line.text, font = "F3", color = T.textDim }
        else
            c.lines[#c.lines + 1] = line.text
        end
    end
    if not c.title then
        -- one line and no heading: a hint
        if #c.lines == 1 and type(c.lines[1]) == "string" then c = { kind = "plain", title = c.lines[1] } end
    end
    self._c = c
    return c
end

function ZeD_Tooltip:recalcSize()
    local lay = ZeD.Balloon.layout(self:_content())
    self:setWidth(lay.w)
    self:setHeight(lay.h)
end

function ZeD_Tooltip:prerender() end

function ZeD_Tooltip:render()
    local c = self._c or self:_content()
    ZeD.Balloon.drawBox(self, c, 0, 0)
end

-- Register the tooltip class so it's available globally
ZeD.Atoms.Tooltip = ZeD_Tooltip

-- ============================================================================
-- 07b. HOVER BOXES
-- The hint (one line, for icon-only controls) and the detail card (a title and
-- lines) are both the balloon (Balloon.lua), anchored to the control: above a
-- row of controls, beside a column. The mouse sees it after ZeD.HINT_DELAY_MS
-- of rest (at once when a balloon was just up: moving along a row reads each
-- name); the controller's focus sees it once the pad has rested on the stop
-- PAD_TIP_MS (opts.pad, or opts.now as older callers say it).
--
-- (Nov 14 2026, punch list 230, the director: a trait on the ID card, and "pretty
-- much everything" with a balloon for the pointer, showed the pad nothing.) The
-- pad's rule, one for every surface: a stop whose surface shows the pointer a
-- balloon shows the same one once the pad has rested on it PAD_TIP_MS (the wait is
-- ZeD.Input.Focus.restedMs), beside the stop, through this same overlay pass (a
-- card drawn by the surface itself stayed under the drawer's later siblings). A
-- stop with no request of its own gets one here: its element's tip (el.tip = words,
-- a detail card, or a function(win, el) giving either; el.tipRect = where it points,
-- window-local), else the help words its surface stamped for the pad this frame
-- (padHelp: the words the help line gives the pointer, which the pad never sees,
-- the help line showing its buttons instead).
--
-- A balloon must sit above everything in its window, so a control does not draw
-- it itself: it asks for it each frame it is hovered or focused (requestHint /
-- requestDetailCard, keyed by its window, with its rectangle) and the window's
-- overlay pass draws it (ZeD.Focus.drawOverlay -> drawPendingHover). A request
-- lives for one frame; the delay restarts whenever the key changes. Surfaces
-- that keep their own hover state can use hoverReady(state, key) for the same
-- delay.
-- ============================================================================

local HOVER_STALE_MS = 150   -- a request older than this is from an earlier frame

--- (Older callers) where a box of w x h went for a point (ax, ay) in panel space: below-right of it,
-- flipped to stay on screen. The balloons place themselves (ZeD.Balloon.place).
function ZeD.Atoms.hoverBoxPlace(panel, ax, ay, w, h)
    local T = ZeD.T
    local x, y = ax + T.px(12), ay + T.px(18)
    local px0, py0 = panel:getAbsoluteX(), panel:getAbsoluteY()
    local core = getCore and getCore()
    if core then
        local sw, sh = core:getScreenWidth(), core:getScreenHeight()
        if px0 + x + w + T.hair > sw then x = ax - T.px(4) - w end
        if py0 + y + h + T.hair > sh then y = ay - T.px(4) - h end
        if px0 + x < 0 then x = -px0 end
        if py0 + y < 0 then y = -py0 end
    end
    return x, y
end

--- The balloon's box without its tail: shadow, solid surface 2, the strong border (two hairlines in
-- High contrast). For a hover card that lays out its own words.
function ZeD.Atoms.drawHoverShell(panel, x, y, w, h)
    local T = ZeD.T
    local s2 = T.surf2
    ZeD.Atoms.drawHardShadow(panel, x, y, w, h)
    panel:drawRect(x, y, w, h, 1, s2.r, s2.g, s2.b)
    ZeD.Atoms.frame(panel, x, y, w, h, T.borderS, 1, T.line(T.borderW or 1))
end

-- the control's rectangle in screen px from a rect in a panel's space (or the point (ax, ay) in it)
local function anchorOf(out, panel, rect, ax, ay)
    local x0, y0 = panel:getAbsoluteX(), panel:getAbsoluteY()
    if rect then
        out.x, out.y, out.w, out.h = x0 + rect.x, y0 + rect.y, rect.w or 1, rect.h or rect.w or 1
    else
        out.x, out.y, out.w, out.h = x0 + (ax or 0), y0 + (ay or 0), 1, 1
    end
    out.below, out.noFlip = nil, nil
    return out
end

local _hintC, _hintA = { kind = "plain" }, {}
--- Draw the one-line hint now on panel. rect = the control in panel space ({ x, y, w, h }; nil: the
-- point (ax, ay)); side = "above" (default: a row of controls) or "right" / "left" (a column).
-- @return x, y, w, h of the box in panel space, or nil when another balloon is up
function ZeD.Atoms.drawHintBox(panel, text, ax, ay, rect, side, key)
    if not text or text == "" then return end
    -- (a new table only when the words change: the balloon that is up keeps the one it drew)
    if _hintC.title ~= text then _hintC = { kind = "plain", title = text } end
    return ZeD.Balloon.draw(panel, _hintC, anchorOf(_hintA, panel, rect, ax, ay), side or "above",
        { key = key or ("hint:" .. text), owner = panel })
end

--- The shared hover delay for a surface that keeps its own state: call it every
-- frame with the hovered thing's key (nil when nothing is hovered); true once the
-- same key has been hovered for ZeD.HINT_DELAY_MS, or at once when a balloon was
-- just up (moving from one control to the next).
function ZeD.Atoms.hoverReady(st, key)
    if not st then return false end
    if key == nil then st.hoverKey = nil; return false end
    local now = getTimestampMs()
    if st.hoverKey ~= key then
        st.hoverKey, st.hoverSince = key, now
        st.hoverWarm = ZeD.Balloon and ZeD.Balloon.warm() or false
    end
    if st.hoverWarm then return true end
    return now - (st.hoverSince or now) >= ZeD.HINT_DELAY_MS
end

local _hoverReq = {}   -- [owner] = { kind, key, text, card, t, panel, rect, side, now }: this frame's request
-- (the delay, { key, since, lastT, warm }, is on the owner: owner._zedHoverSt; Dec 22 2026)

local function hoverRequest(owner, key, panel, rect, opts)
    local r = _hoverReq[owner]
    if not r then r = {}; _hoverReq[owner] = r end
    r.key, r.t, r.panel = key, getTimestampMs(), panel
    if rect then
        r.rx, r.ry, r.rw, r.rh = rect.x, rect.y, rect.w or 1, rect.h or rect.w or 1
    else
        r.rx = nil
    end
    r.side = opts and opts.side or nil
    r.pad = opts and (opts.pad or opts.now) or false
    r.below = opts and opts.below or nil
    return r
end

-- THE PAD'S WAIT (punch list 230). since = when this key's request began; true once the pad has rested PAD_TIP_MS:
-- on win's focused stop as ZeD.Input.Focus reads it, or (a surface with a focus of its own: the belt, the menus)
-- on the key.
ZeD.Atoms.PAD_TIP_MS = 400
local function padReady(win, since, now)
    local F = ZeD.Input and ZeD.Input.Focus
    local ms = F and F.restedMs and F.restedMs(win) or nil
    if ms ~= nil then return ms >= (F.PAD_TIP_MS or ZeD.Atoms.PAD_TIP_MS) end
    return now - (since or now) >= ZeD.Atoms.PAD_TIP_MS
end
ZeD.Atoms._padReady = padReady

-- (the pad's help words this frame are on the window: win._zedPadHelp = { text, panel, x, y, w, h, side, t }; Dec 22 2026)

--- The help words of the stop the controller is on (what ZeD.Help.set gives the pointer), for the pad's balloon
--- beside it: call it each frame the stop is focused. rect = the stop in panel's space ({ x, y, w, h }; nil: the
--- focused stop's own bounds); side as requestHint. A balloon the surface asks for itself wins over these words.
function ZeD.Atoms.padHelp(panel, text, rect, side)
    if not panel or not text or text == "" then return end
    local win = ZeD.Atoms.windowOf and ZeD.Atoms.windowOf(panel) or panel
    local h = win._zedPadHelp
    if not h then h = {}; win._zedPadHelp = h end
    h.text, h.panel, h.side, h.t = tostring(text), panel, side, getTimestampMs()
    if rect then h.x, h.y, h.w, h.h = rect.x, rect.y, rect.w or 1, rect.h or rect.w or 1 else h.x = nil end
end

local PAD_OPTS = {}
-- the focused stop's own balloon when its surface asked for none this frame: its tip, else its help words
local function autoRequest(win)
    local F = ZeD.Input and ZeD.Input.Focus
    local el = F and F.liveElement and F.liveElement(win) or nil
    if not el then return nil end
    if F.restedMs then F.restedMs(win) end   -- (asked every frame drawn, so the stop's wait runs whoever asks later)
    local tip, key = el.tip, nil
    if type(tip) == "function" then
        local ok, v = pcall(tip, win, el)
        tip = ok and v or nil
    end
    local panel, rect = win, nil
    local h = win._zedPadHelp
    if (tip == nil or tip == "") and h and getTimestampMs() - (h.t or 0) <= HOVER_STALE_MS then
        tip, panel = h.text, h.panel
        if h.x then rect = h end
        PAD_OPTS.side = h.side
    else
        PAD_OPTS.side = el.tipSide
    end
    if tip == nil or tip == "" then return nil end
    if not rect then
        rect = F.elementRect and F.elementRect(win, el) or nil
        panel = win
        if not rect then return nil end
    end
    key = "pad:" .. tostring(el.id or el.item or el.slotType or (tostring(el.x) .. ":" .. tostring(el.y)))
    PAD_OPTS.pad = true
    local r
    if type(tip) == "table" then
        r = hoverRequest(win, key, panel, rect, PAD_OPTS)
        r.kind, r.text, r.card = "card", nil, tip
    else
        r = hoverRequest(win, key, panel, rect, PAD_OPTS)
        r.kind, r.text, r.card = "hint", tostring(tip), nil
    end
    return r
end
ZeD.Atoms._autoRequest = autoRequest

--- Ask for the hint over `owner` (the window, or a HUD panel) this frame.
-- key names the hovered control (its id); panel = the control's panel (lets an
-- overlay of a window the owner sits in find the request); rect = the control in
-- panel's space { x, y, w, h }, which the balloon points at; opts = { side =
-- "above" (default) | "right" | "left" | "below", pad = true (or now = true: the
-- controller's focus, shown once the pad has rested PAD_TIP_MS) }.
function ZeD.Atoms.requestHint(owner, key, text, panel, rect, opts)
    if not owner or not text or text == "" then return end
    local r = hoverRequest(owner, key or text, panel, rect, opts)
    r.kind, r.text, r.card = "hint", text, nil
end

--- Ask for a detail card (the ZeD.Molecules.drawDetailCard spec) this frame; rect and opts as requestHint.
function ZeD.Atoms.requestDetailCard(owner, key, card, panel, rect, opts)
    if not owner or not card then return end
    local r = hoverRequest(owner, key or card.title or "card", panel, rect, opts)
    r.kind, r.text, r.card = "card", nil, card
end

--- Ask for a balloon of any content (the ZeD.Balloon content spec, a body and all: the loot card) this frame;
--- rect and opts as requestHint. The caller keeps content the same table while it shows the same thing.
function ZeD.Atoms.requestBalloon(owner, key, content, panel, rect, opts)
    if not owner or not content then return end
    local r = hoverRequest(owner, key or content, panel, rect, opts)
    r.kind, r.text, r.card, r.content = "content", nil, nil, content
end

-- a request's content: a new table only when its words change (the balloon keeps the one that is up)
local function contentOf(st, r)
    if r.kind == "content" then return r.content end
    if r.kind == "card" then
        local c = ZeD.Molecules and ZeD.Molecules.cardContent and ZeD.Molecules.cardContent(r.card)
        return c
    end
    if st.cText ~= r.text or not st.c then
        st.cText = r.text
        st.c = { kind = "plain", title = r.text }
    end
    return st.c
end

--- Draw the balloon asked for in `win` this frame, pointing at its control, once the
-- delay has passed. Called by the window's overlay pass (ZeD.Focus.drawOverlay)
-- and by the windows' hint layers; whichever runs first in a frame draws it.
-- noAuto: a hint layer's call (the overlay pass alone gives the pad's stop its own balloon: autoRequest)
function ZeD.Atoms.drawPendingHover(ov, win, noAuto)
    win = win or ov
    local owner, r = win, _hoverReq[win]
    if not r then
        for o, rr in pairs(_hoverReq) do
            if rr.panel and ZeD.Atoms.isAncestor(win, rr.panel) then owner, r = o, rr; break end
        end
    end
    if not r and not noAuto then r = autoRequest(win) end
    local st = win._zedHoverSt
    if not st then st = {}; win._zedHoverSt = st end
    local now = getTimestampMs()
    local Bn = ZeD.Balloon
    if not r then
        if st.lastT and now - st.lastT > HOVER_STALE_MS then st.key = nil end
        -- the pointer went from the control onto its balloon: it stays
        if Bn then Bn.redrawHeld(win, ov) end
        return
    end
    _hoverReq[owner] = nil
    if now - (r.t or 0) > HOVER_STALE_MS then st.key = nil; return end
    st.lastT = r.t
    if st.key ~= r.key then
        st.key, st.since = r.key, now
        -- (the pad waits its rest every time: no warm hand-on from the balloon before, punch list 230)
        st.warm = (not r.pad) and Bn and Bn.warm() or false
        -- (the place the pointer was when the hover began, for a caller that gave no rectangle)
        st.px, st.py = getMouseX(), getMouseY()
    end
    local waiting
    if r.pad then waiting = not padReady(win, st.since, now)
    else waiting = not st.warm and now - (st.since or now) < ZeD.HINT_DELAY_MS end
    if waiting then
        if Bn then Bn.redrawHeld(win, ov) end
        return
    end
    local c = contentOf(st, r)
    if not (c and Bn) then return end
    local a = st.a
    if not a then a = {}; st.a = a end
    local p = r.panel or ov
    if r.rx then
        a.x, a.y, a.w, a.h, a.below, a.noFlip = p:getAbsoluteX() + r.rx, p:getAbsoluteY() + r.ry, r.rw, r.rh, nil, nil
    else
        a.x, a.y, a.w, a.h, a.below, a.noFlip = st.px or 0, st.py or 0, 1, 1, nil, nil
    end
    if r.below then a.below = p:getAbsoluteY() + r.below end
    -- (the window's overlay clips at the window's edges: the balloon is kept inside them, punch list 230)
    local bd = st.bd
    if not bd then bd = {}; st.bd = bd end
    bd.x, bd.y, bd.w, bd.h = win:getAbsoluteX(), win:getAbsoluteY(), win:getWidth(), win:getHeight()
    -- (and up and down within the panel that asked: the window's foot strip draws over anything below it, QA's
    -- run: the Brave card's words went under "87 items")
    if r.panel and r.panel ~= win and r.panel.getAbsoluteY then
        local py, ph = r.panel:getAbsoluteY(), r.panel:getHeight()
        local top, bot = math.max(bd.y, py), math.min(bd.y + bd.h, py + ph)
        if bot - top > 0 then bd.y, bd.h = top, bot - top end
    end
    -- (the belt's names lie over its own boxes: the box under the pointer says its name at once. The name before was
    -- gone and the next one waited until it was stale, 150 ms with none: punch 353)
    if win._hintsOverBoxes and Bn.letGo then Bn.letGo(win, r.key) end
    Bn.draw(ov, c, a, r.side or "above", { key = r.key, since = st.since, owner = win, bounds = bd })
end

-- ----------------------------------------------------------------------------
-- Hover hint layer: the hint for controls that sit at a window's edge, where
-- their own panel is too narrow or sits under later siblings. The window keeps a
-- click-through layer as its LAST child; each frame the control's draw code
-- stamps win[field] = { key, text, x, y, w, h, side = "r"|"l", now } (window
-- space, the control's rect) while the pointer rests on it or the controller's
-- focus is on it, and the layer draws the balloon beside it after
-- ZeD.HINT_DELAY_MS (the focus: once the pad has rested PAD_TIP_MS). Nothing stamped = no hint (the
-- stamp is consumed). The layer also draws any hover box the library's
-- controls asked for in this window (drawPendingHover).
-- ----------------------------------------------------------------------------

local _layerA = {}
function ZeD.Atoms.newHintLayer(win, field)
    local layer = ISPanel:new(0, 0, 10, 10)
    layer:initialise()
    layer:instantiate()
    layer.background = false
    layer.javaObject:setConsumeMouseEvents(false)
    layer.prerender = function(self) end
    layer.onMouseDown = function() return false end
    layer.onMouseUp = function() return false end
    layer.onMouseWheel = function() return false end
    -- (the right button too: ISUIElement's own handlers return nothing, and on 42.22 that takes
    -- the click; the layer ate every right-click over the Character window's inventory while
    -- the drawer was shut)
    layer.onRightMouseDown = function() return false end
    layer.onRightMouseUp = function() return false end
    -- (the names joined once, Dec 22 2026: this draws on every frame of every window)
    local kf, sf, wf, hf, cf = field .. "Key", field .. "Since", field .. "Warm", field .. "Hush", field .. "C"
    layer.render = function(self)
        ZeD.Atoms.drawPendingHover(self, win, true)
        local c = win[field]
        win[field] = nil
        local Bn = ZeD.Balloon
        -- (hushHint: the control was clicked; its hint stays away until the pointer leaves it)
        if win[hf] and not (c and c.key == win[hf]) then win[hf] = nil end
        if win[hf] then return end
        if not c then
            win[kf] = nil
            if Bn then Bn.redrawHeld(self, self) end
            return
        end
        local now = getTimestampMs()
        -- (c.now: the controller's focus, which waits the pad's rest: punch list 230)
        if win[kf] ~= c.key then win[kf], win[sf], win[wf] = c.key, now, (not c.now) and Bn and Bn.warm() or false end
        if c.now then
            if not padReady(win, win[sf], now) then return end
        elseif not win[wf] and now - (win[sf] or now) < ZeD.HINT_DELAY_MS then return end
        if not Bn then return end
        local a = _layerA
        a.x, a.y = win:getAbsoluteX() + (c.x or 0), win:getAbsoluteY() + (c.y or 0)
        a.w, a.h, a.below, a.noFlip = c.w or 1, c.h or 1, nil, nil
        local side = (c.side == "l") and "left" or ((c.side == "r") and "right" or (c.side or "above"))
        local cc = win[cf]
        if not cc or cc.title ~= c.text then cc = { kind = "plain", title = c.text }; win[cf] = cc end
        Bn.draw(self, cc, a, side, { key = c.key, since = win[sf], owner = self })
    end
    return layer
end

--- The control key was clicked: its hint goes now, and stays away until the pointer leaves the control. (A pointer left
--- resting on a clicked tab kept its name up, over the drawer the click had just opened.)
function ZeD.Atoms.hushHint(win, field, key)
    win[field .. "Hush"] = key
    if ZeD.Balloon then ZeD.Balloon.dismiss() end
end

-- Keeps the layer the size of its window (call from the window's per-frame code,
-- or the strip draw that stamps the hint).
function ZeD.Atoms.syncHintLayer(win, layer)
    if layer and (layer:getWidth() ~= win:getWidth() or layer:getHeight() ~= win:getHeight()) then
        layer:setWidth(win:getWidth())
        layer:setHeight(win:getHeight())
    end
end

-- ============================================================================
-- 08-10. SCROLLBAR (draw helpers for track, thumb, arrow)
-- These are draw helpers that a scrollbar molecule will compose.
-- ============================================================================

--- Draw the scrollbar track (background gutter)
function ZeD.Atoms.drawScrollTrack(panel, x, y, w, h)
    local T = ZeD.T
    -- Track background provided by window body — only draw borders
    local bc = T.borderS
    panel:drawRect(x, y, T.px(1), h, bc.a, bc.r, bc.g, bc.b)         -- left
    panel:drawRect(x + w - T.px(1), y, T.px(1), h, bc.a, bc.r, bc.g, bc.b) -- right
end

--- Draw the scrollbar thumb
-- @param state  "default", "hover", or "dragging"
function ZeD.Atoms.drawScrollThumb(panel, x, y, w, h, state)
    local T = ZeD.T
    local bg
    if state == "dragging" then
        bg = ZeD.colorAlpha(T.accent, T.selectionA)
    elseif state == "hover" then
        bg = T.surf4
    else
        bg = T.surf3
    end
    panel:drawRect(x, y, w, h, bg.a, bg.r, bg.g, bg.b)
    -- Border
    local bc = T.borderS
    panel:drawRectBorder(x, y, w, h, bc.a, bc.r, bc.g, bc.b)
end

--- Draw a scrollbar arrow button
-- @param direction  "up", "down", "left", or "right"
-- @param state      "default", "hover", or "active"
function ZeD.Atoms.drawScrollArrow(panel, x, y, size, direction, state)
    local T = ZeD.T

    -- Background (default = transparent, window body shows through)
    if state == "active" then
        local bg = ZeD.colorAlpha(T.accent, 0.20)
        panel:drawRect(x, y, size, size, bg.a, bg.r, bg.g, bg.b)
    elseif state == "hover" then
        local bg = T.surf3
        panel:drawRect(x, y, size, size, bg.a, bg.r, bg.g, bg.b)
    end

    -- Border
    local bc = T.borderS
    panel:drawRectBorder(x, y, size, size, bc.a, bc.r, bc.g, bc.b)

    -- Arrow triangle (drawn with 1px rects — no font dependency)
    local gc
    if state == "active" then gc = T.accent
    elseif state == "hover" then gc = T.text
    else gc = T.textDim end

    local cx = x + math.floor(size / 2)  -- center x
    local cy = y + math.floor(size / 2)  -- center y
    local arrSz = math.max(T.px(3), math.floor(size / 4))  -- half-height of arrow (size arrives scaled; 1px rows rasterize at screen res)

    if direction == "up" then
        for row = 0, arrSz - 1 do
            local px = cx - row
            local py = cy - arrSz / 2 + row
            panel:drawRect(px, py, row * 2 + 1, 1, gc.a, gc.r, gc.g, gc.b)
        end
    elseif direction == "down" then
        for row = 0, arrSz - 1 do
            local px = cx - (arrSz - 1 - row)
            local py = cy - arrSz / 2 + row
            panel:drawRect(px, py, (arrSz - 1 - row) * 2 + 1, 1, gc.a, gc.r, gc.g, gc.b)
        end
    elseif direction == "left" then
        for col = 0, arrSz - 1 do
            local px = cx - arrSz / 2 + col
            local py = cy - col
            panel:drawRect(px, py, 1, col * 2 + 1, gc.a, gc.r, gc.g, gc.b)
        end
    else -- right
        for col = 0, arrSz - 1 do
            local px = cx - arrSz / 2 + col
            local py = cy - (arrSz - 1 - col)
            panel:drawRect(px, py, 1, (arrSz - 1 - col) * 2 + 1, gc.a, gc.r, gc.g, gc.b)
        end
    end
end

-- ============================================================================
-- 12. PROGRESS BAND — built from the library's parts.
-- A strip between the back bar and the flag strip on item cards (and on the
-- Vehicle cards) while a timed action runs on the thing. Two modes:
--   "active" — the accent: the status mark and the bar's fill
--   "danger" — the same in danger red (burning)
-- The words are default text after a 6u status square (no coloured words); the
-- bar is the smooth framed strip (ZeD.Atoms.drawSmoothBar: progress stays smooth); Cancel is an icon button
-- with an X at the right, centred on both rows. A content line closes it.
-- ============================================================================

-- the Cancel key's picture: an X of hairline steps, two hairlines thick
local function drawCrossGlyph(p, x, y, s, c)
    local u = ZeD.T.hair
    local t = 2 * u
    local a = c.a or 1
    for i = 0, s - t, u do
        p:drawRect(x + i, y + i, t, t, a, c.r, c.g, c.b)
        p:drawRect(x + i, y + s - t - i, t, t, a, c.r, c.g, c.b)
    end
end
ZeD.Atoms.drawCrossGlyph = drawCrossGlyph   -- (the cards' close key draws the same X: Molecules.drawCloseKey)

--- Draw a progress band.
--- Left, two rows: [mark] label ... time ... percent / the fill bar.
--- Right: the Cancel icon button, centred on both rows.
---
--- @param panel    The parent ISPanel
--- @param x, y     Top-left position
--- @param w        Total width of the band
--- @param mode     "active" or "danger"
--- @param label    Label string e.g. "Cooking" / "Burning" (any case: it reads in sentence case)
--- @param percent  0.0 .. 1.0
--- @param timeStr  Optional time string e.g. "2:30 left"; nil to omit
--- @param outRect  Optional table; on return holds {x,y,w,h} of the cancel button hit rect
--- @param compact  If true, 220w sizing preset; otherwise 480w preset
--- @param opts     Optional { focus = the ZeD.Focus.mark opts (or true) when Cancel has the
---                 controller's focus, hover (nil: the pointer is tested here), help (the
---                 help line's words; default "Cancel: stop doing this"), win,
---                 noCancel (true: no Cancel button and outRect left empty, for a band
---                 nothing can stop, e.g. food cooking on a stove) }
--- @return height  Total vertical pixels consumed (so caller can place the next element)
local _pbCancel = {}
function ZeD.Atoms.drawProgressBand(panel, x, y, w, mode, label, percent, timeStr, outRect, compact, opts)
    local T = ZeD.T
    if mode ~= "active" and mode ~= "danger" then return 0 end
    opts = opts or NO_OPTS
    local A = ZeD.Atoms
    local tm = ZeD.TM

    -- Sizing presets: the card's narrow (220w) and wide (480w) looks
    local padX, padTop, padBot, gapV, barH, btnS
    if compact then
        padX, padTop, padBot, gapV = T.px(8), T.px(6), T.px(7), T.px(4)
        barH, btnS = A.fillBarCompactH(), T.buttonH - T.px(4)
    else
        padX, padTop, padBot, gapV = T.px(12), T.px(6), T.px(7), T.px(5)
        barH, btnS = T.fillBarH, T.buttonH
    end
    local markC = (mode == "danger") and T.danger or T.accent
    local font = T.fontF1
    local labelH = T.fontF1H or tm:getFontHeight(font)

    -- Geometry: the two rows on the left, Cancel on the right, centred on them
    local colH = labelH + gapV + barH
    local innerH = math.max(colH, btnS)
    local totalH = padTop + innerH + padBot
    local btnX = x + w - padX - btnS
    local btnY = y + padTop + math.floor((innerH - btnS) / 2)
    local colX = x + padX
    local colR = btnX - T.px(8)
    -- no Cancel: the rows take its room too (beast W4)
    if opts.noCancel then colR = x + w - padX end
    local rowY = y + padTop + math.floor((innerH - colH) / 2)

    -- Row 1: the status mark and the words, the percent at the right, the time before it
    local sq = T.px(6)
    A.drawStatusDot(panel, colX, rowY + math.floor((labelH - sq) / 2), markC, sq)
    local lx = colX + sq + T.px(6)
    local tc = T.text
    -- (opts.noPercent: the bar alone says it; QA's visual noise audit 18, Nov 20 2026, the Vehicle tab's band)
    local wordsR = colR
    if not opts.noPercent then
        local pctStr = string.format("%d%%", math.floor((percent or 0) * 100))
        local pctX = colR - tm:MeasureStringX(font, pctStr)
        panel:drawText(pctStr, pctX, rowY, tc.r, tc.g, tc.b, tc.a or 1, font)
        wordsR = pctX - T.px(8)
    end
    local lab = textCase(label or "")
    local labelW = tm:MeasureStringX(font, lab)
    if timeStr and timeStr ~= "" then
        local timeW = tm:MeasureStringX(font, timeStr)
        local timeX = wordsR - timeW
        if timeX > lx + labelW + T.px(8) then
            local sc = T.textSec
            panel:drawText(timeStr, timeX, rowY, sc.r, sc.g, sc.b, sc.a or 1, font)
            wordsR = timeX - T.px(8)
        end
    end
    if wordsR > lx then
        panel:drawText(A.truncateText(lab, font, wordsR - lx), lx, rowY, tc.r, tc.g, tc.b, tc.a or 1, font)
    end

    -- Row 2: the framed fill bar in the mode's colour
    A.drawSmoothBar(panel, colX, rowY + labelH + gapV, math.max(T.px(8), colR - colX), percent or 0, false, markC, barH)

    -- Cancel: the icon button with an X (its hint names it; its help says what a press does).
    -- Skipped with opts.noCancel, and outRect then stays empty so no click or pad stop lands. (beast W4)
    if opts.noCancel then
        A.drawDividerH(panel, x, y + totalH - T.line(T.borderW), w, false)
        return totalH
    end
    local o = _pbCancel
    if opts.hover ~= nil then o.hover = opts.hover else o.hover = A.mouseIn(panel, btnX, btnY, btnS, btnS) end
    o.focus, o.win = opts.focus, opts.win
    o.hint, o.id = ZeD.tr("UI_Cancel"), "progressCancel"
    o.help = opts.help or ZeD.tr("UI_ZeD_Progress_CancelHelp")
    o.iconSize = math.max(T.px(6), math.floor(btnS * 0.4))
    ZeD.Molecules.drawIconButton(panel, btnX, btnY, btnS, drawCrossGlyph, o)

    -- A content line under the band
    local lt = T.line(T.borderW)
    A.drawDividerH(panel, x, y + totalH - lt, w, false)

    -- Out-param: cancel button hit rect for caller's mouse/gamepad dispatch
    if outRect then
        outRect.x, outRect.y, outRect.w, outRect.h = btnX, btnY, btnS, btnS
    end

    return totalH
end

-- ============================================================================
-- 13. FLAG CHIP — the tag look; the icon takes the square's place and the
-- words stay.
-- A small toggle in the FlagStrip molecule above the item card body: the 1u
-- outline, ZeD's pixel icon for the mark (ZeD.PxIcon) and its words; the icon
-- carries the state, in the kind's colour when on, dim when off:
--   "fav"     accent   (a star)
--   "nocraft" warning  (the craft tools, struck through)
--   "dispose" danger   (the bin)
-- The narrow card's chip is the icon alone. No tinted fill, no coloured words.
-- ============================================================================
ZeD.Atoms.FLAG_ICON = ZeD.Atoms.FLAG_ICON or {}
ZeD.Atoms.FLAG_ICON.fav, ZeD.Atoms.FLAG_ICON.nocraft, ZeD.Atoms.FLAG_ICON.dispose = "star", "craft_off", "trash"
-- (an add-on's mark puts its own icon here: ZeD.ItemCard.addMark's def.icon)
ZeD.Atoms.FLAG_CHIP_H = 22   -- design units: the chip's height (the 16u icon box and 3u each side)

--- A flag chip's width (compact: the icon alone).
function ZeD.Atoms.flagChipW(label, compact)
    local T = ZeD.T
    if compact then return T.px(22) end
    local tw = ZeD.TM:MeasureStringX(T.fontF1, textCase(tostring(label or "")))
    return math.max(T.px(22), T.px(16) + T.px(4) + tw + T.px(5) * 2)
end

--- Draw a flag chip.
--- @param panel    Parent ISPanel
--- @param x, y     Top-left position
--- @param kind     "fav" | "nocraft" | "dispose"
--- @param on       True = on, false = off
--- @param glyph    (unused since the icons: kept for older callers)
--- @param label    The chip's word (any case: it reads in sentence case) - ignored when compact
--- @param outRect  Optional table; on return holds {x,y,w,h} of the chip's hit rect
--- @param compact  If true, a 22u square chip, the icon alone; else the icon and the label
--- @param opts     Optional { hover = bool (the T.hover wash; nil: none), focus = the
---                 ZeD.Focus.mark opts when the chip has the controller's focus (the mark
---                 goes under the icon and words, which switch to the focus ink when it asks) }
--- @return width   Total horizontal pixels consumed (so the caller can advance its cursor)
function ZeD.Atoms.drawFlagChip(panel, x, y, kind, on, glyph, label, outRect, compact, opts)
    local T = ZeD.T
    opts = opts or NO_OPTS
    local onC
    if     kind == "nocraft" then onC = T.warning
    elseif kind == "dispose" then onC = T.danger
    else                          onC = T.accent end
    local h = T.px(ZeD.Atoms.FLAG_CHIP_H)
    local ic = on and onC or T.textDim
    local tc = on and T.text or T.textDim
    local w = ZeD.Atoms.flagChipW(label, compact)
    if opts.hover then
        local hv = T.hover
        panel:drawRect(x, y, w, h, hv.a or 1, hv.r, hv.g, hv.b)
    end
    if opts.focus and ZeD.Focus and ZeD.Focus.mark then
        if ZeD.Focus.mark(panel, x, y, w, h, opts.focus) then tc = T.textOnFocus; ic = T.textOnFocus end
    end
    ZeD.Atoms.frame(panel, x, y, w, h, T.borderS)
    local box = T.px(16)
    local iy = y + math.floor((h - box) / 2)
    local icon = ZeD.Atoms.FLAG_ICON[kind] or "star"
    if compact then
        ZeD.Atoms.drawPxIcon(panel, icon, x + math.floor((w - box) / 2), iy, box, ic.a or 1, ic)
    else
        local font = T.fontF1
        local s = textCase(tostring(label or ""))
        local cw = box + T.px(4) + ZeD.TM:MeasureStringX(font, s)
        local cx = x + math.floor((w - cw) / 2)
        ZeD.Atoms.drawPxIcon(panel, icon, cx, iy, box, ic.a or 1, ic)
        local fh = T.fontF1H or ZeD.TM:getFontHeight(font)
        panel:drawText(s, cx + box + T.px(4), y + math.floor((h - fh) / 2), tc.r, tc.g, tc.b, tc.a or 1, font)
    end
    if outRect then
        outRect.x, outRect.y, outRect.w, outRect.h = x, y, w, h
    end
    return w
end

-- ============================================================================
-- ACTION STRIP — shared state logic for icon action buttons
-- The strip is a reusable row of icon-only toggle/action buttons.
-- Plug it into a window footer, tab bar, between organisms, anywhere.
-- DEFS define what actions are available; getState/setState handle the data.
-- Drawing and interaction live in Molecules (drawActionStrip/updateActionStrip).
-- ============================================================================

ZeD.ActionStrip = {}

-- Toggle definitions: key, ZeD pixel icon id (ZeD.PxIcon, as the item card's marks), theme color key, tooltip text
-- Item toggle definitions (favorite, protect, unwanted)
ZeD.ActionStrip.TOGGLE_DEFS = {
    -- (tip_on / tip_off are vanilla translation keys: read them through ZeD.tr when a tooltip is drawn)
    {key="fav",      tex="star",      colorKey="accent", tip_on="ContextMenu_Unfavorite",     tip_off="IGUI_CraftUI_Favorite"},
    {key="protect",  tex="craft_off", colorKey="info",   tip_on="ContextMenu_UnsetNoRecipes", tip_off="ContextMenu_SetNoRecipes"},
    {key="unwanted", tex="trash",     colorKey="danger", tip_on="ContextMenu_Wanted",         tip_off="ContextMenu_Unwanted"},
}

local _safeGet = ZeD.Atoms.safeGet  -- reuse the public helper above

-- a window's player number (split-screen: never assume player 1)
function ZeD.playerNumOf(w)
    local p = w and w._playerObj
    return p and p:getPlayerNum() or 0
end

--- The part of the screen a local player sees: left, top, width, height in screen px. One player: the whole
--- screen. In split-screen the game gives each player a part (two players: halves, three or four: quarters), and
--- the first player's part shrinks when another joins. pn nil: the first player. Anything the game cannot answer
--- (no such player, a part with no size) is the whole screen.
function ZeD.playerRect(pn)
    pn = pn or 0
    -- (QA's stand-in for a second player, Nov 13 2026: a part set here is used as player pn's, so split view's fitting
    -- can be tried with one player and no second controller: ZeD._qaRect[0] = { x, y, w, h })
    local q = ZeD._qaRect and ZeD._qaRect[pn]
    if q then return q[1], q[2], q[3], q[4] end
    local core = getCore()
    local sw, sh = core:getScreenWidth(), core:getScreenHeight()
    -- (the game's Java side can throw; pcall turns a crash into a nil we can test)
    local okW, w = pcall(getPlayerScreenWidth, pn)
    local okH, h = pcall(getPlayerScreenHeight, pn)
    if not (okW and okH and type(w) == "number" and type(h) == "number" and w > 0 and h > 0) then
        return 0, 0, sw, sh
    end
    local okX, x = pcall(getPlayerScreenLeft, pn)
    local okY, y = pcall(getPlayerScreenTop, pn)
    return (okX and type(x) == "number") and x or 0, (okY and type(y) == "number") and y or 0, w, h
end

-- Split-screen (a known limit): ZeD's Character and World windows, and the focus that drives them by pad
-- (Input/FocusManager.lua: one focused window, the first pad), are the first local player's. Another local player
-- gets the game's own windows (inventory, loot, character info), their own, on their part of the screen and driven
-- by their pad: every way into ZeD's windows asks this first and, for them, answers nothing, so the game's own
-- answers (the callers fall back to the game's when ZeD returns false or nil). Before, their presses opened, moved and
-- closed the first player's windows. nil: the first player.
-- Split view (beta 13, being built): with ZeD.splitWindows on, players 2 to 4 get ZeD's windows too, each on their own
-- part of the screen (ZeD.screenOf). Off until every way in passes its player (docs/plans/SPLITSCREEN_PLAN_20261111.md).
ZeD.splitWindows = ZeD.splitWindows or false
-- (the director's test, Nov 13 2026: an empty file named ZeD_splitview_on.txt in Zomboid/Lua turns split view on from
-- the next game start, so it can be tried on keyboard and mouse plus one controller without the debug console)
do
    -- (through ZeD.Compat's storage reader, punch 314; Lua Console 93 carries this file without it: the old call)
    local C = ZeD.Compat
    local read = (C and C.fileReader) or function(n) return getFileReader(n, false) end
    local ok, r = pcall(read, "ZeD_splitview_on.txt")
    if ok and r then
        ZeD.splitWindows = true
        pcall(function() r:close() end)
        print("[ZeD] split view: on (ZeD_splitview_on.txt in Zomboid/Lua)")
    end
end
-- The least room a player's part needs for ZeD's pair with a drawer open, in design units (the director, Nov 13 2026,
-- choice A: below it that player gets the game's own windows). At the game's scale on a 1080p TV a half fits (960 x
-- 1080) and a quarter (960 x 540) does not; a 4K TV's quarters fit at 1.75; the Steam Deck's halves (640 x 800) do not.
-- An item's repairs from the game (FixingManager.getFixes), or nil. A mod's fixing script with no RequiredItem
-- makes getFixes throw a Java NullPointerException (QA sweep sw17, Nov 29 2026); the item cards and the car
-- screen ask from their render, so a throw reads as no repairs and the window keeps drawing.
function ZeD.getFixes(item)
    if not (FixingManager and item) then return nil end
    local ok, list = pcall(FixingManager.getFixes, item)
    if ok then return list end
    return nil
end

-- Has a mod wrapped the game's repair menu (its buildFixingMenu from another file than the game's)? Once per function.
local fixAsked, fixWrapped = nil, false
local function fixMenuWrapped()
    local M = ISInventoryPaneContextMenu
    local fn = M and M.buildFixingMenu
    if fn == fixAsked then return fixWrapped end
    fixAsked, fixWrapped = fn, false
    if type(fn) ~= "function" or not getFilenameOfClosure then return false end
    local ok, file = pcall(getFilenameOfClosure, fn)
    if ok and type(file) == "string" and file ~= "" then
        fixWrapped = string.gsub(file, "\\", "/"):match("ISUI/ISInventoryPaneContextMenu%.lua$") == nil
    end
    return fixWrapped
end

-- Whether the game's repair menu lists repair fi of the item's list (getFixes). A mod can leave one out of that menu
-- (Vehicle Repair Overhaul hides the game's repairs it replaces, in its wrap of buildFixingMenu); ZeD's cards leave
-- it out too. Told by running the menu's function with its rows caught; an error keeps the repair.
local fixSeen, fixSeenAt = {}, 0
function ZeD.fixListed(item, fixing, fi, pn, part)
    if not fixMenuWrapped() then return true end
    -- (the cards ask from their render: each answer is kept two seconds)
    local key = tostring(fixing:getName()) .. "|" .. tostring(item:getFullType()) .. "|" .. tostring(part ~= nil)
    local t = getTimestampMs()
    if t - fixSeenAt > 2000 then fixSeen, fixSeenAt = {}, t end
    if fixSeen[key] ~= nil then return fixSeen[key] end
    local M = ISInventoryPaneContextMenu
    local sub, used, pool = M.addFixerSubOption, M.tooltipsUsed, M.tooltipPool
    local n0 = type(used) == "table" and #used or 0
    local listed = false
    M.addFixerSubOption = function() listed = true; return {} end
    local ok = pcall(M.buildFixingMenu, item, pn or 0, fixing, fi, nil, nil, part)
    M.addFixerSubOption = sub
    -- (the tooltip the menu took from the game's pool goes back to it)
    if type(used) == "table" and type(pool) == "table" then
        while #used > n0 do pool[#pool + 1] = table.remove(used) end
    end
    fixSeen[key] = listed or not ok
    return fixSeen[key]
end

-- Whether any repair of the list is on the game's repair menu (ZeD.fixListed).
function ZeD.anyFixListed(item, list, pn, part)
    if not list then return false end
    for fi = 0, list:size() - 1 do
        if ZeD.fixListed(item, list:get(fi), fi, pn, part) then return true end
    end
    return false
end

ZeD.SPLIT_MIN_W, ZeD.SPLIT_MIN_H = 960, 600
function ZeD.partFits(pn)
    local _, _, w, h = ZeD.playerRect(pn)
    local px = (ZeD.T and ZeD.T.px) or function(v) return v end
    return w >= px(ZeD.SPLIT_MIN_W) and h >= px(ZeD.SPLIT_MIN_H)
end
function ZeD.windowsFor(pn)
    if pn == nil or pn == 0 then return true end
    return ZeD.splitWindows == true and type(pn) == "number" and pn >= 1 and pn <= 3 and ZeD.partFits(pn)
end

-- The no-craft chip is vanilla's own
-- "Set to be Unusable in Recipes" (item:setNoRecipes), so vanilla's crafting
-- honours it and the context menu shows it; the old ZeD-only mark
-- (modData.ZeD_noCraft, which nothing read) carries over once. playerNum: the
-- card's player (split-screen), 0 when not given.
local function _markPlayer(playerNum) return getSpecificPlayer(playerNum or 0) end

function ZeD.ActionStrip.getState(item, key, playerNum)
    if key == "fav" then
        return _safeGet(item, "isFavorite") or false
    elseif key == "protect" then
        local p = _markPlayer(playerNum)
        if not p then return false end
        local md = _safeGet(item, "getModData")
        if md and md.ZeD_noCraft == true then
            _safeGet(item, "setNoRecipes", p, true)
            md.ZeD_noCraft = nil
        end
        return _safeGet(item, "isNoRecipes", p) or false
    elseif key == "unwanted" then
        local p = _markPlayer(playerNum)
        if p then return _safeGet(item, "isUnwanted", p) or false end
        return false
    end
    return false
end

-- ============================================================================
-- WORD WRAP (shared utility)
-- Splits text into lines that fit within maxW pixels.
-- Handles paragraph breaks (\n) and returns a table of strings.
-- The answers are kept per font, width and text while the measures behind them are
-- (ZeD.Text.measureEpoch). The detail card, the help balloon, the needs lines and
-- the moodle note wrap the same words every frame, and every trial line would go
-- into the measure store, so the answers are kept. The width is kept by its whole pixel along
-- with the measures that decided the answer (the widest trial line that fit, the narrowest
-- that did not), so a width moving inside that pixel (a drawer or a resize on its way) gets
-- the kept answer only when those measures decide it the same way; otherwise it is wrapped
-- again. Two generations of WT_MAX answers. The table handed back is SHARED: read it, never
-- write into it (copy it first).
-- (The trial lines are still measured whole, never as words added up: kerning and the face a
-- string is drawn in (ZeD.Text.scriptFont) make a line's width more than its words' sum.)
-- ============================================================================

local wrapRaw
local WT_MAX = 2000
local WT = { cur = {}, old = {}, n = 0, epoch = nil, hits = 0, misses = 0 }
ZeD.Atoms._wrapMemo = WT   -- (QA: ZeDUI/tools/qa/wrap_memo_sim.lua reads the counts)

local function wtFind(gen, font, cell, text, maxW)
    local byF = gen[font]
    local byW = byF and byF[cell]
    local e = byW and byW[text]
    if e and (e.fit == nil or e.fit <= maxW) and (e.over == nil or e.over > maxW) then return e end
    return nil
end

function ZeD.Atoms.wrapText(text, font, maxW)
    local X = ZeD.Text
    local epoch = X and X.measureEpoch and X.measureEpoch() or nil
    if epoch == nil or font == nil or type(text) ~= "string" or type(maxW) ~= "number" or maxW ~= maxW then
        return (wrapRaw(text, font, maxW))
    end
    if epoch ~= WT.epoch then WT.cur, WT.old, WT.n, WT.epoch = {}, {}, 0, epoch end
    local cell = math.floor(maxW)
    local e = wtFind(WT.cur, font, cell, text, maxW)
    if e then
        WT.hits = WT.hits + 1
        return e.lines
    end
    e = wtFind(WT.old, font, cell, text, maxW)
    if e then
        WT.hits = WT.hits + 1
    else
        WT.misses = WT.misses + 1
        local lines, fit, over = wrapRaw(text, font, maxW)
        e = { lines = lines, fit = fit, over = over }
    end
    if WT.n >= WT_MAX then WT.old, WT.cur, WT.n = WT.cur, {}, 0 end
    local byF = WT.cur[font]
    if not byF then byF = {}; WT.cur[font] = byF end
    local byW = byF[cell]
    if not byW then byW = {}; byF[cell] = byW end
    byW[text] = e
    WT.n = WT.n + 1
    return e.lines
end

-- The wrap itself. Also returns the widest trial line that fit and the narrowest that did not.
wrapRaw = function(text, font, maxW)
    local lines = {}
    if not text or text == "" then return lines end
    local fit, over

    for paragraph in text:gmatch("[^\n]+") do
        local words = {}
        for word in paragraph:gmatch("%S+") do words[#words + 1] = word end
        local line = ""
        for _, word in ipairs(words) do
            local test = line == "" and word or (line .. " " .. word)
            local tw = ZeD.TM:MeasureStringX(font, test)
            if tw > maxW then
                if over == nil or tw < over then over = tw end
                if line ~= "" then lines[#lines + 1] = line end
                line = word
            else
                if fit == nil or tw > fit then fit = tw end
                line = test
            end
        end
        if line ~= "" then lines[#lines + 1] = line end
    end

    if #lines == 0 then lines[1] = text end
    return lines, fit, over
end

--- Truncate text with ellipsis ("...") to fit within maxW pixels.
--- Uses binary search for efficiency.
-- The answers are kept per font, width and text while the measures behind them are
-- (ZeD.Text.measureEpoch). Every list cuts the same
-- names to the same widths every frame. Past TT_MAX answers the store starts over.
-- The width is kept by its whole pixel (a drawer or a
-- resize on its way asks with a new fraction every frame) along with the measures that decided
-- the answer; a width inside that pixel gets the kept answer only when every one of those
-- comparisons comes out the same for it (ttSame), so the cut is never wider than the true maxW.
local truncateRaw
local TT_MAX = 4000
local _tt, _ttN, _ttEpoch = {}, 0, nil
local function ttSame(e, maxW)
    if e.full then return e.w <= maxW end
    if not (e.w > maxW) then return false end
    if e.dots then return maxW <= e.ell end
    if maxW <= e.ell then return false end
    local target = maxW - e.ell
    return (e.fit == nil or e.fit <= target) and (e.over == nil or e.over > target)
end
function ZeD.Atoms.truncateText(text, font, maxW)
    if maxW <= 0 then return "" end
    local X = ZeD.Text
    local epoch = X and X.measureEpoch and X.measureEpoch() or nil
    if epoch == nil or font == nil or type(text) ~= "string" then return (truncateRaw(text, font, maxW)) end
    if epoch ~= _ttEpoch or _ttN >= TT_MAX then _tt, _ttN, _ttEpoch = {}, 0, epoch end
    local cell = math.floor(maxW)
    local byF = _tt[font]
    if not byF then byF = {}; _tt[font] = byF end
    local byW = byF[cell]
    if not byW then byW = {}; byF[cell] = byW end
    local e = byW[text]
    if e == nil or not ttSame(e, maxW) then
        local s, rec = truncateRaw(text, font, maxW)
        rec.s = s
        e = rec
        byW[text] = e
        _ttN = _ttN + 1
    end
    return e.s
end
-- The cut itself. Also returns what decided it: the text's width (w) and whether it fit (full);
-- the dots' width (ell) and whether only the dots fit (dots); the widest start that fit before
-- the dots (fit) and the narrowest that did not (over).
truncateRaw = function(text, font, maxW)
    if maxW <= 0 then return "", {} end
    local tm = ZeD.TM
    local w = tm:MeasureStringX(font, text)
    if w <= maxW then return text, { w = w, full = true } end
    local ellW = tm:MeasureStringX(font, "...")
    if maxW <= ellW then return "...", { w = w, ell = ellW, dots = true } end
    local target = maxW - ellW
    local fit, over
    local lo, hi = 1, #text
    while lo < hi do
        local mid = math.floor((lo + hi + 1) / 2)
        local pw = tm:MeasureStringX(font, string.sub(text, 1, mid))
        if pw <= target then
            if fit == nil or pw > fit then fit = pw end
            lo = mid
        else
            if over == nil or pw < over then over = pw end
            hi = mid - 1
        end
    end
    return string.sub(text, 1, lo) .. "...", { w = w, ell = ellW, fit = fit, over = over }
end

function ZeD.ActionStrip.setState(item, key, value, playerNum)
    -- a mark set: the item card builds its model again (ItemCardOrganism.lua)
    ZeD.ActionStrip.gen = (ZeD.ActionStrip.gen or 0) + 1
    if key == "fav" then
        _safeGet(item, "setFavorite", value, true)
    elseif key == "protect" then
        local p = _markPlayer(playerNum)
        if p then _safeGet(item, "setNoRecipes", p, value and true or false) end
        local md = _safeGet(item, "getModData")
        if md then md.ZeD_noCraft = nil end
    elseif key == "unwanted" then
        local p = _markPlayer(playerNum)
        if p then _safeGet(item, "setUnwanted", p, value) end
    end
end
