-- ZeD-UI/42/media/lua/client/ZeD/DrawTape.lua
-- ============================================================================
-- ZeD.DrawTape: a part that draws the same thing again is not worked out again (1.2, Dec 14 2026)
-- ============================================================================
-- QA's count of the two item lists (Dec 14 2026, 4K): 3.1 ms of every redraw, and nearly all of it Lua working out
-- words, widths, colors and buttons that came out the same as the frame before; the draws themselves are a few dozen
-- calls. So a part that is at rest (a row nobody points at, the heading's buttons, the band's) is drawn once for real
-- with its calls written down, and the frames after play those calls back.
--
-- How: while a part draws, the panel's javaObject is REC, a Lua table with the same drawing calls. Each call goes on
-- to the real one at once (so the first frame looks as it always did) and is kept: the numbers, with y counted from
-- the part's own top, so a scrolled row still fits. Any call REC does not know goes through too, and the part is
-- then not kept: it draws for real every frame, as before.
--
-- A tape lives LIFE_MS at most (a quarter second to a third, each its own, so no one frame makes them all again),
-- and goes at once when the list is laid out or built anew, when a mouse button goes down over the list, on a key,
-- and when the theme, the scale or the column's width changes. What can change between two frames is never on a tape:
-- the pointer's row, the controller's, one that is moving or cooking, everything while the Filter narrows.
--
--   s = DT.sheet(owner, key, m, t, a .. n)   the tapes of one list (key: its container). Any of the values another
--                                            than last frame: a new sheet, nothing on it. s.live: nothing is kept now
--   tp = DT.get(s, id)                       the part's tape while it may be played, else nil
--   DT.play(panel, tp, y)                    draws it with its top at y
--   DT.start(panel, y)                       writes down what the panel draws from here on
--   tp = DT.stop(s, id, most)                ... to here; keeps it (nil when it could not; most: the calls it may hold)
--   DT.cancel()                              ends the writing and keeps nothing
--
-- A WHOLE LIST AT REST (the steady frame, Dec 21 2026). With every row on its tape a list still worked out its columns,
-- its heading row, its stripes, its click zones and its scroll bar on each of the 60 redraws a second, to the same
-- result: about half of what a list cost. So a list nothing is happening to (InventoryRenderer's listTaped says when)
-- writes down everything it draws from its layout on, the rows' own tapes with it, its clips and its surfaces'
-- claims in their order, and the frames after play that back in one go. It is one more tape on the list's sheet, so
-- it goes with the others (another model, layout, theme, a key, a quarter second).
--   DT.wholeStart(panel)                     writes down all the panel draws from here on (parts' tapes play into it)
--   tp = DT.wholeStop(s, id, most)           ... to here; keeps it. Its calls are played with DT.play(panel, tp, 0)
--   DT.wholeCancel()                         ends that writing and keeps nothing
--
-- A PANEL AT REST (the steady frame, Dec 22 2026). QA's and Build's counts of a redraw: nearly all of it is Lua working
-- out what it worked out a sixtieth of a second ago, for the belt, the tab strips, the bags' strip, the frames, the
-- lists. DT.still draws any of them for real, writes the calls down and compares them, one by one, with its last real
-- draw. The same twice: it is at rest, and its calls are played for a while (60 ms, then 120, then 200) before it is
-- drawn for real and compared again. One that changes by itself (a bar, an easing) never says the same twice and is
-- drawn for real, as before. It draws for real at once while a mouse button is down on the interface, a key or a
-- controller's button was just pressed, the pointer is over it, the controller's mark is in its window (the mark, its
-- balloon and its help words are asked for anew in every redraw), or its size, its theme or its see-through changed.
--   DT.still(panel, id, draw, most, over, a .. h)   draw(panel), or its last calls again. most: the longest it is
--                                            played for, in ms (nil: 200). over: is the pointer, or the controller's
--                                            mark, on it (nil: the panel is asked; false: it shows nothing of either).
--                                            a .. h: what else it shows that must be seen at once (any of them another
--                                            value than last time: for real); a false: for real now
-- What a draw leaves behind (click zones, places, widths) stays as its last real draw left it.

require "ZeD/ZeD_Surface"

ZeD = ZeD or {}
ZeD.DrawTape = ZeD.DrawTape or {}
local DT = ZeD.DrawTape

DT.LIFE_MS   = 250
DT.SPREAD_MS = 90
DT.MAX_OPS   = 400    -- (a part that draws more than this is not a small part: never kept)
DT.off       = false  -- (QA's switch: true draws everything for real)

local _panel, _real, _y0 = nil, nil, 0        -- the panel being written down, its own Java object, the part's top
local _ops, _n, _claims, _bad = nil, 0, nil, false
local _gen = 0        -- goes up on a key: every sheet starts over
local _made = 0       -- (spreads the tapes' ends)

local K_RECT, K_TEXT, K_TEXTZ, K_ASPECT, K_SUB, K_PLAIN = 1, 2, 3, 4, 5, 6
local K_COLOR, K_TEX, K_UNI, K_RIGHT, K_CENTRE = 7, 8, 9, 10, 11
local K_CLIP, K_UNCLIP, K_CLAIM = 12, 13, 14      -- (a whole list's tape only: its clips and its surfaces' claims)
local K_CLAIMED = 15                              -- (a panel at rest: a claim as it came out, in its window's own coordinates)

local function keep(o)
    _n = _n + 1
    _ops[_n] = o
end

-- ----------------------------------------------------------------------------
-- The stand-in: the drawing calls a panel's Java object takes from ZeD's atoms
-- ----------------------------------------------------------------------------
local REC = {}
function REC.DrawTextureScaledColor(_, tex, x, y, w, h, r, g, b, a)
    _real:DrawTextureScaledColor(tex, x, y, w, h, r, g, b, a)
    keep({ k = K_RECT, t = tex, x = x, y = y - _y0, w = w, h = h, r = r, g = g, b = b, a = a })
end
-- (DrawText(font, text, x, y, r, g, b, a), or with a zoom after y)
function REC.DrawText(_, font, str, x, y, p, q, r, s, t)
    if t == nil then
        _real:DrawText(font, str, x, y, p, q, r, s)
        keep({ k = K_TEXT, t = font, s = str, x = x, y = y - _y0, r = p, g = q, b = r, a = s })
    else
        _real:DrawText(font, str, x, y, p, q, r, s, t)
        keep({ k = K_TEXTZ, t = font, s = str, x = x, y = y - _y0, w = p, r = q, g = r, b = s, a = t })
    end
end
function REC.DrawTextureScaledAspect(_, tex, x, y, w, h, r, g, b, a)
    _real:DrawTextureScaledAspect(tex, x, y, w, h, r, g, b, a)
    keep({ k = K_ASPECT, t = tex, x = x, y = y - _y0, w = w, h = h, r = r, g = g, b = b, a = a })
end
function REC.DrawTextureScaled(_, tex, x, y, w, h, a)
    _real:DrawTextureScaled(tex, x, y, w, h, a)
    keep({ k = K_PLAIN, t = tex, x = x, y = y - _y0, w = w, h = h, a = a })
end
function REC.DrawSubTextureRGBA(_, tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    _real:DrawSubTextureRGBA(tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    keep({ k = K_SUB, t = tex, sx = sx, sy = sy, sw = sw, sh = sh, x = x, y = y - _y0, w = w, h = h, r = r, g = g, b = b, a = a })
end
-- (the Health tab's figure and words, Dec 14 2026: a texture at its own size, one scaled whole, words to the right or
-- centred)
function REC.DrawTextureColor(_, tex, x, y, r, g, b, a)
    _real:DrawTextureColor(tex, x, y, r, g, b, a)
    keep({ k = K_COLOR, t = tex, x = x, y = y - _y0, r = r, g = g, b = b, a = a })
end
-- (DrawTexture(tex, x, y, a); the four-corner form is not kept)
function REC.DrawTexture(_, tex, x, y, a, ...)
    if select("#", ...) > 0 then
        _bad = true
        return _real:DrawTexture(tex, x, y, a, ...)
    end
    _real:DrawTexture(tex, x, y, a)
    keep({ k = K_TEX, t = tex, x = x, y = y - _y0, a = a })
end
function REC.DrawTextureScaledUniform(_, tex, x, y, sc, r, g, b, a)
    _real:DrawTextureScaledUniform(tex, x, y, sc, r, g, b, a)
    keep({ k = K_UNI, t = tex, x = x, y = y - _y0, w = sc, r = r, g = g, b = b, a = a })
end
function REC.DrawTextRight(_, font, str, x, y, r, g, b, a)
    _real:DrawTextRight(font, str, x, y, r, g, b, a)
    keep({ k = K_RIGHT, t = font, s = str, x = x, y = y - _y0, r = r, g = g, b = b, a = a })
end
function REC.DrawTextCentre(_, font, str, x, y, r, g, b, a)
    _real:DrawTextCentre(font, str, x, y, r, g, b, a)
    keep({ k = K_CENTRE, t = font, s = str, x = x, y = y - _y0, r = r, g = g, b = b, a = a })
end
-- questions a drawing part asks about its place: answered by the real one, nothing to keep
local ASKS = { "getAbsoluteX", "getAbsoluteY", "getXScroll", "getYScroll", "getX", "getY", "getWidth", "getHeight",
    "isMouseOver", "getMouseX", "getMouseY", "isVisible", "isReallyVisible", "isPointOver" }
for _, name in ipairs(ASKS) do
    REC[name] = function(_, ...) return _real[name](_real, ...) end
end
-- anything else: done, and the part is not kept
setmetatable(REC, { __index = function(_, name)
    return function(_, ...)
        _bad = true
        return _real[name](_real, ...)
    end
end })
DT._rec = REC

-- ----------------------------------------------------------------------------
-- The whole list's stand-in: the same calls, kept where they were drawn (no part's top to count from), and the
-- clips. A part being written down inside it draws through it (REC's real one is then this), a part's tape played
-- inside it plays into it.
-- ----------------------------------------------------------------------------
local _wp, _wreal, _wops, _wn, _wbad = nil, nil, nil, 0, nil
local function wkeep(o)
    _wn = _wn + 1
    _wops[_wn] = o
end
local OUT = {}
function OUT.DrawTextureScaledColor(_, tex, x, y, w, h, r, g, b, a)
    _wreal:DrawTextureScaledColor(tex, x, y, w, h, r, g, b, a)
    wkeep({ k = K_RECT, t = tex, x = x, y = y, w = w, h = h, r = r, g = g, b = b, a = a })
end
function OUT.DrawText(_, font, str, x, y, p, q, r, s, t)
    if t == nil then
        _wreal:DrawText(font, str, x, y, p, q, r, s)
        wkeep({ k = K_TEXT, t = font, s = str, x = x, y = y, r = p, g = q, b = r, a = s })
    else
        _wreal:DrawText(font, str, x, y, p, q, r, s, t)
        wkeep({ k = K_TEXTZ, t = font, s = str, x = x, y = y, w = p, r = q, g = r, b = s, a = t })
    end
end
function OUT.DrawTextureScaledAspect(_, tex, x, y, w, h, r, g, b, a)
    _wreal:DrawTextureScaledAspect(tex, x, y, w, h, r, g, b, a)
    wkeep({ k = K_ASPECT, t = tex, x = x, y = y, w = w, h = h, r = r, g = g, b = b, a = a })
end
function OUT.DrawTextureScaled(_, tex, x, y, w, h, a)
    _wreal:DrawTextureScaled(tex, x, y, w, h, a)
    wkeep({ k = K_PLAIN, t = tex, x = x, y = y, w = w, h = h, a = a })
end
function OUT.DrawSubTextureRGBA(_, tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    _wreal:DrawSubTextureRGBA(tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    wkeep({ k = K_SUB, t = tex, sx = sx, sy = sy, sw = sw, sh = sh, x = x, y = y, w = w, h = h, r = r, g = g, b = b, a = a })
end
function OUT.DrawTextureColor(_, tex, x, y, r, g, b, a)
    _wreal:DrawTextureColor(tex, x, y, r, g, b, a)
    wkeep({ k = K_COLOR, t = tex, x = x, y = y, r = r, g = g, b = b, a = a })
end
function OUT.DrawTexture(_, tex, x, y, a, ...)
    if select("#", ...) > 0 then
        _wbad = "DrawTexture, four corners"
        return _wreal:DrawTexture(tex, x, y, a, ...)
    end
    _wreal:DrawTexture(tex, x, y, a)
    wkeep({ k = K_TEX, t = tex, x = x, y = y, a = a })
end
function OUT.DrawTextureScaledUniform(_, tex, x, y, sc, r, g, b, a)
    _wreal:DrawTextureScaledUniform(tex, x, y, sc, r, g, b, a)
    wkeep({ k = K_UNI, t = tex, x = x, y = y, w = sc, r = r, g = g, b = b, a = a })
end
function OUT.DrawTextRight(_, font, str, x, y, r, g, b, a)
    _wreal:DrawTextRight(font, str, x, y, r, g, b, a)
    wkeep({ k = K_RIGHT, t = font, s = str, x = x, y = y, r = r, g = g, b = b, a = a })
end
function OUT.DrawTextCentre(_, font, str, x, y, r, g, b, a)
    _wreal:DrawTextCentre(font, str, x, y, r, g, b, a)
    wkeep({ k = K_CENTRE, t = font, s = str, x = x, y = y, r = r, g = g, b = b, a = a })
end
-- (the clips: played back through the panel's own setStencilRect and clearStencilRect, which the surfaces watch)
function OUT.setStencilRect(_, x, y, w, h)
    wkeep({ k = K_CLIP, x = x, y = y, w = w, h = h })
    return _wreal:setStencilRect(x, y, w, h)
end
function OUT.clearStencilRect(_)
    wkeep({ k = K_UNCLIP })
    return _wreal:clearStencilRect()
end
for _, name in ipairs(ASKS) do
    OUT[name] = function(_, ...) return _wreal[name](_wreal, ...) end
end
-- anything else: done, and the list is not kept (the name is kept for QA's count)
setmetatable(OUT, { __index = function(_, name)
    return function(_, ...)
        _wbad = name
        return _wreal[name](_wreal, ...)
    end
end })
DT._out = OUT

-- ----------------------------------------------------------------------------
-- A panel at rest: its stand-in. Each call goes on to the real one and is compared with the same call of the panel's
-- last real draw, in place: the list of calls is written once and only what differs is written again.
-- ----------------------------------------------------------------------------
DT.STILL_MAX = 700                                -- (the most calls a panel at rest may make)
local _sp, _sreal, _sops, _sn = nil, nil, nil, 0  -- the panel being compared, its own Java object, its calls, how many so far
local _sdiff, _sbad, _sclaims = false, nil, false
local function note(k, t, s, x, y, w, h, r, g, b, a, sx, sy, sw, sh)
    local n = _sn + 1
    _sn = n
    local o = _sops[n]
    if o == nil then
        _sdiff = true
        if n > DT.STILL_MAX then _sbad = "too many calls"; return end
        _sops[n] = { k = k, t = t, s = s, x = x, y = y, w = w, h = h, r = r, g = g, b = b, a = a, sx = sx, sy = sy, sw = sw, sh = sh }
        return
    end
    if o.k == k and o.x == x and o.y == y and o.w == w and o.h == h and o.t == t and o.s == s
       and o.r == r and o.g == g and o.b == b and o.a == a
       and (sx == nil or (o.sx == sx and o.sy == sy and o.sw == sw and o.sh == sh)) then return end
    _sdiff = true
    o.k, o.t, o.s, o.x, o.y, o.w, o.h = k, t, s, x, y, w, h
    o.r, o.g, o.b, o.a, o.sx, o.sy, o.sw, o.sh = r, g, b, a, sx, sy, sw, sh
end
local STILL = {}
function STILL.DrawTextureScaledColor(_, tex, x, y, w, h, r, g, b, a)
    _sreal:DrawTextureScaledColor(tex, x, y, w, h, r, g, b, a)
    note(K_RECT, tex, nil, x, y, w, h, r, g, b, a)
end
function STILL.DrawText(_, font, str, x, y, p, q, r, s, t)
    if t == nil then
        _sreal:DrawText(font, str, x, y, p, q, r, s)
        note(K_TEXT, font, str, x, y, nil, nil, p, q, r, s)
    else
        _sreal:DrawText(font, str, x, y, p, q, r, s, t)
        note(K_TEXTZ, font, str, x, y, p, nil, q, r, s, t)
    end
end
function STILL.DrawTextureScaledAspect(_, tex, x, y, w, h, r, g, b, a)
    _sreal:DrawTextureScaledAspect(tex, x, y, w, h, r, g, b, a)
    note(K_ASPECT, tex, nil, x, y, w, h, r, g, b, a)
end
function STILL.DrawTextureScaled(_, tex, x, y, w, h, a)
    _sreal:DrawTextureScaled(tex, x, y, w, h, a)
    note(K_PLAIN, tex, nil, x, y, w, h, nil, nil, nil, a)
end
function STILL.DrawSubTextureRGBA(_, tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    _sreal:DrawSubTextureRGBA(tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    note(K_SUB, tex, nil, x, y, w, h, r, g, b, a, sx, sy, sw, sh)
end
function STILL.DrawTextureColor(_, tex, x, y, r, g, b, a)
    _sreal:DrawTextureColor(tex, x, y, r, g, b, a)
    note(K_COLOR, tex, nil, x, y, nil, nil, r, g, b, a)
end
function STILL.DrawTexture(_, tex, x, y, a, ...)
    if select("#", ...) > 0 then
        _sbad = "DrawTexture, four corners"
        return _sreal:DrawTexture(tex, x, y, a, ...)
    end
    _sreal:DrawTexture(tex, x, y, a)
    note(K_TEX, tex, nil, x, y, nil, nil, nil, nil, nil, a)
end
function STILL.DrawTextureScaledUniform(_, tex, x, y, sc, r, g, b, a)
    _sreal:DrawTextureScaledUniform(tex, x, y, sc, r, g, b, a)
    note(K_UNI, tex, nil, x, y, sc, nil, r, g, b, a)
end
function STILL.DrawTextRight(_, font, str, x, y, r, g, b, a)
    _sreal:DrawTextRight(font, str, x, y, r, g, b, a)
    note(K_RIGHT, font, str, x, y, nil, nil, r, g, b, a)
end
function STILL.DrawTextCentre(_, font, str, x, y, r, g, b, a)
    _sreal:DrawTextCentre(font, str, x, y, r, g, b, a)
    note(K_CENTRE, font, str, x, y, nil, nil, r, g, b, a)
end
function STILL.setStencilRect(_, x, y, w, h)
    note(K_CLIP, nil, nil, x, y, w, h)
    return _sreal:setStencilRect(x, y, w, h)
end
function STILL.clearStencilRect(_)
    note(K_UNCLIP)
    return _sreal:clearStencilRect()
end
for _, name in ipairs(ASKS) do
    STILL[name] = function(_, ...) return _sreal[name](_sreal, ...) end
end
-- (what a panel sets about itself while it draws, its place and size: done, and no part of what it shows)
for _, name in ipairs({ "setX", "setY", "setWidth", "setHeight", "setVisible" }) do
    STILL[name] = function(_, ...) return _sreal[name](_sreal, ...) end
end
setmetatable(STILL, { __index = function(_, name)
    return function(_, ...)
        _sbad = name
        return _sreal[name](_sreal, ...)
    end
end })
DT._still = STILL

-- a surface's claim made while a part is written down (ZeD_Surface.lua): the claim has to be made again each frame.
-- A whole list keeps it among its calls, in its place: the clip in force cuts a claim as it cuts what is drawn.
local function onClaimed(panel, x0, y0, x1, y1)
    if panel == _sp then _sclaims = true; note(K_CLAIMED, nil, nil, x0, y0, x1, y1) end
end
local function onClaim(panel, x, y, w, h)
    if panel == _wp then wkeep({ k = K_CLAIM, x = x, y = y, w = w, h = h }) end
    if panel ~= _panel then return end
    _claims = _claims or {}
    _claims[#_claims + 1] = { x = x, y = y - _y0, w = w, h = h }
end

-- ----------------------------------------------------------------------------
-- Writing down and playing back
-- ----------------------------------------------------------------------------
-- (a surface's claims are listened to while anything is being written down)
local function hearClaims()
    ZeD.Surface.onClaim = (_panel or _wp) and onClaim or nil
    ZeD.Surface.onClaimed = _sp and onClaimed or nil
end
--- Ends the writing and keeps nothing (also: a part that failed half way left it open).
function DT.cancel()
    if not _panel then return end
    if _panel.javaObject == REC then _panel.javaObject = _real end
    _panel, _real, _ops, _claims = nil, nil, nil, nil
    hearClaims()
end

function DT.start(panel, y)
    if _panel then DT.cancel() end
    local jo = panel.javaObject
    if jo == nil or jo == REC then return false end
    _panel, _real, _y0 = panel, jo, y
    _ops, _n, _claims, _bad = {}, 0, nil, false
    panel.javaObject = REC
    ZeD.Surface.onClaim = onClaim
    return true
end

function DT.stop(s, id, most)
    if not _panel then return nil end
    local ops, n, claims = _ops, _n, _claims
    local good = not _bad and n <= (most or DT.MAX_OPS) and _panel.javaObject == REC
    DT.cancel()
    if not good or s == nil or s.live then return nil end
    _made = _made + 1
    local life = DT.LIFE_MS + (_made * 37) % DT.SPREAD_MS
    if ZeD.Refresh and ZeD.Refresh.ms then life = ZeD.Refresh.ms(life) end
    local tp = { ops = ops, n = n, claims = claims, till = s.now + life }
    s.tapes[id] = tp
    return tp
end

function DT.get(s, id)
    if s == nil or s.live then return nil end
    local tp = s.tapes[id]
    if tp == nil then return nil end
    if s.now >= tp.till then s.tapes[id] = nil; return nil end
    return tp
end

--- Ends a whole list's writing and keeps nothing (also: a list that failed half way left it open).
function DT.wholeCancel()
    if not _wp then return end
    if _panel == _wp then DT.cancel() end                       -- (a part of it was being written down too)
    if _wp.javaObject == OUT then _wp.javaObject = _wreal end
    _wp, _wreal, _wops = nil, nil, nil
    hearClaims()
end

function DT.wholeStart(panel)
    if _wp then DT.wholeCancel() end
    if _panel then DT.cancel() end
    local jo = panel.javaObject
    if jo == nil or jo == REC or jo == OUT then return false end
    _wp, _wreal = panel, jo
    _wops, _wn, _wbad = {}, 0, nil
    panel.javaObject = OUT
    ZeD.Surface.onClaim = onClaim
    return true
end

DT.WHOLE_MAX = 4000   -- (the most calls a whole list's tape may hold)
function DT.wholeStop(s, id, most)
    if not _wp then return nil end
    local ops, n, bad = _wops, _wn, _wbad
    local good = bad == nil and n <= (most or DT.WHOLE_MAX) and _wp.javaObject == OUT and _panel ~= _wp
    DT.wholeCancel()
    DT.wholeBad = bad or DT.wholeBad      -- (what kept a list off its tape last, for QA's count)
    if not good or s == nil or s.live then return nil end
    _made = _made + 1
    local life = DT.LIFE_MS + (_made * 37) % DT.SPREAD_MS
    if ZeD.Refresh and ZeD.Refresh.ms then life = ZeD.Refresh.ms(life) end
    local tp = { ops = ops, n = n, till = s.now + life }
    s.tapes[id] = tp
    return tp
end

function DT.play(panel, tp, y0)
    local jo = panel.javaObject
    if jo == nil or panel.isCollapsed then return end
    local ops = tp.ops
    for i = 1, tp.n do
        local o = ops[i]
        local k = o.k
        if k == K_RECT then jo:DrawTextureScaledColor(o.t, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_TEXTZ then jo:DrawText(o.t, o.s, o.x, y0 + o.y, o.w, o.r, o.g, o.b, o.a)
        elseif k == K_TEXT then jo:DrawText(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_SUB then jo:DrawSubTextureRGBA(o.t, o.sx, o.sy, o.sw, o.sh, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_ASPECT then jo:DrawTextureScaledAspect(o.t, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_PLAIN then jo:DrawTextureScaled(o.t, o.x, y0 + o.y, o.w, o.h, o.a)
        elseif k == K_UNI then jo:DrawTextureScaledUniform(o.t, o.x, y0 + o.y, o.w, o.r, o.g, o.b, o.a)
        elseif k == K_COLOR then jo:DrawTextureColor(o.t, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_RIGHT then jo:DrawTextRight(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_CENTRE then jo:DrawTextCentre(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_CLIP then panel:setStencilRect(o.x, y0 + o.y, o.w, o.h)
        elseif k == K_UNCLIP then panel:clearStencilRect()
        elseif k == K_CLAIMED then ZeD.Surface.claimAt(panel._dtWin, o.x, o.y, o.w, o.h)
        elseif k == K_CLAIM then ZeD.Surface.claim(panel, o.x, y0 + o.y, o.w, o.h)
        else jo:DrawTexture(o.t, o.x, y0 + o.y, o.a) end
    end
    local claims = tp.claims
    if claims then
        for i = 1, #claims do
            local c = claims[i]
            ZeD.Surface.claim(panel, c.x, y0 + c.y, c.w, c.h)
        end
    end
end

-- ----------------------------------------------------------------------------
-- A list's sheet
-- ----------------------------------------------------------------------------
local MAX_SHEETS = 12   -- (a panel's containers on show or just left; past this it starts over)

-- someone's own drawText or drawTextRight on this panel (not its class's)
local function watched(owner)
    if type(owner) ~= "table" then return false end
    local c = getmetatable(owner)
    if type(c) ~= "table" then return owner.drawText ~= nil or owner.drawTextRight ~= nil end
    return owner.drawText ~= c.drawText or owner.drawTextRight ~= c.drawTextRight
end

--- The tapes of one list. m, t and a .. n: what its drawing depends on (the model, the theme, the columns).
function DT.sheet(owner, key, m, t, a, b, c, d, e, f, g, h, i, j, k, l, n)
    -- (a panel left on a stand-in is put back first, whatever comes next: Dec 22 2026)
    if owner.javaObject == REC then DT.cancel() end   -- (a part that failed half way, last frame)
    if owner.javaObject == OUT then DT.wholeCancel() end   -- (a whole list that did)
    if DT.off or key == nil then return nil end
    -- (someone watching this panel's own drawing, another mod or QA's release test, Dec 17 2026: a played tape would go
    -- past their hook, so the panel draws for real while it is there)
    -- (Dec 21 2026: "its own" is "not its class's". The game's rawget goes on to a table's class when the table has no
    -- such field, so asking rawget for a hook answered with the class's drawText on every panel, and no tape had
    -- played in the game since Dec 17.)
    if watched(owner) then return nil end
    local all = owner._drawTapes
    if not all then all = { n = 0, of = {} }; owner._drawTapes = all end
    local s = all.of[key]
    if not s then
        if all.n >= MAX_SHEETS then all.n, all.of = 0, {} end
        s = { tapes = {} }
        all.of[key] = s
        all.n = all.n + 1
    end
    -- (the window's own accent and see-through: ZeD.T's colors are swapped for them while it draws, in place, so the
    -- theme table alone does not tell; the see-through eases to solid while the window is in use, Organisms.lua)
    local win = owner._dtWin or (ZeD.Surface.windowOf and ZeD.Surface.windowOf(owner))
    if win then owner._dtWin = win end
    local see, acc = nil, nil
    if win then see, acc = win._seeA, win._accentKey end
    if s.m ~= m or s.t ~= t or s.gen ~= _gen or s.a ~= a or s.b ~= b or s.c ~= c or s.d ~= d or s.e ~= e or s.f ~= f
       or s.g ~= g or s.h ~= h or s.i ~= i or s.j ~= j or s.k ~= k or s.l ~= l or s.n ~= n or s.see ~= see or s.acc ~= acc then
        s.see, s.acc = see, acc
        s.m, s.t, s.gen, s.a, s.b, s.c, s.d, s.e, s.f = m, t, _gen, a, b, c, d, e, f
        s.g, s.h, s.i, s.j, s.k, s.l, s.n = g, h, i, j, k, l, n
        s.tapes = {}
    end
    -- a button held over the list: everything for real, and nothing left of before once it is let go
    local down = isMouseButtonDown and (isMouseButtonDown(0) or isMouseButtonDown(1)) and owner:isMouseOver() or false
    if down then
        s.live = true
    elseif s.live then
        s.live = false
        s.tapes = {}
    end
    s.now = getTimestampMs()
    if s.now < (s.was or 0) then s.tapes = {} end   -- (the clock went back)
    s.was = s.now
    return s
end

--- Every tape starts over (a key, or a change its maker knows of).
function DT.drop() _gen = _gen + 1 end

-- ----------------------------------------------------------------------------
-- A panel at rest
-- ----------------------------------------------------------------------------
DT.STEPS    = { 60, 120, 200 }   -- how long a panel that did not change is played before it is looked at again, in ms
DT.AFTER_MS = 150                -- after a press everything is drawn for real this long: what it set off shows at once
DT.LOOKS    = 3                  -- the real draws of panels at rest in one redraw; the next ones wait their turn ...
DT.LATE_MS  = 80                 -- ... this long at most
DT.stillOff = false              -- (QA's switch)

local _up, _now, _busy, _looks = false, 0, true, 0     -- (this redraw: under way, its clock, a press, the real draws so far)
local _busyTill = 0
local _padWin = nil                                    -- (the window that shows the controller's mark: its panels are asked for it each redraw)
local _world = { false, false }                        -- (the left and the right button, pressed on the world and not on the interface)

--- Draws every panel for real for a while: something was pressed, or a caller knows of a change.
function DT.wake(ms)
    local t = getTimestampMs() + (ms or DT.AFTER_MS)
    if t > _busyTill or _busyTill - t > 60000 then _busyTill = t end
end

-- once a redraw, before anything draws: is something being pressed?
local function stillFrame()
    _up, _looks = true, 0
    _now = getTimestampMs()
    if _busyTill - _now > 60000 then _busyTill = 0 end   -- (the clock went back)
    local l, r = isMouseButtonDown(0), isMouseButtonDown(1)
    if not l then _world[1] = false end
    if not r then _world[2] = false end
    local press = (l and not _world[1]) or (r and not _world[2]) or isMouseButtonDown(2)
    local I = ZeD.Input
    local Fo = I and I.Focus
    local pw = Fo and Fo.getFocusedWindow and Fo.getFocusedWindow(0) or nil
    if pw and not press then
        -- (the controller, while a window of ZeD's holds it: a button, a stick or a trigger; InputModeDetector.lua)
        local D = I.Detector
        local at = D and D.padMs
        if at and _now >= at and _now - at < 60 then press = true end
    end
    -- (the mark goes to another window, comes, or goes as the mouse is used: all for real at once)
    if pw and Fo.cuesVisible and not Fo.cuesVisible(0) then pw = nil end
    if pw ~= _padWin then _padWin = pw; press = true end
    if press then DT.wake() end
    _busy = _now < _busyTill or (getNumActivePlayers ~= nil and getNumActivePlayers() > 1)   -- (split view: each redraw for real, as before)
end

-- the panel left on its stand-in by a draw that failed: its own Java object back, nothing kept
local function stillDrop()
    if not _sp then return end
    if _panel == _sp then DT.cancel() end
    if _wp == _sp then DT.wholeCancel() end
    if _sp.javaObject == STILL then _sp.javaObject = _sreal end
    _sp, _sreal, _sops = nil, nil, nil
    hearClaims()
end

function DT.still(panel, id, draw, most, over, a, b, c, d, e, f, g, h2)
    if _sp then
        if _sp ~= panel then return draw(panel) end   -- (another panel's draw is under way: this one is no part of it)
        stillDrop()
    end
    local all = panel._stills
    if not all then all = {}; panel._stills = all end
    local r = all[id]
    if not r then
        _made = _made + 1
        r = { ops = {}, n = 0, till = 0, rest = 0, step = 0, miss = 0, seen = 0, made = (_made * 13) % 40 }
        all[id] = r
    end
    local win = panel._dtWin or (ZeD.Surface.windowOf and ZeD.Surface.windowOf(panel))
    if over == nil then over = (_padWin ~= nil and win == _padWin) or panel:isMouseOver() end
    if not _up or _busy or over or a == false or DT.off or DT.stillOff or panel.isCollapsed or watched(panel) then
        r.till, r.rest, r.step, r.miss = 0, 0, 0, 0
        return draw(panel)
    end
    local see, acc = nil, nil
    if win then panel._dtWin = win; see, acc = win._seeA, win._accentKey end
    local T, w, h, now = ZeD.T, panel:getWidth(), panel:getHeight(), _now
    -- (its place in its window, when it claims a surface there: the claim is made again where it was)
    local px, py = 0, 0
    if r.placed and win and panel ~= win then
        px, py = panel:getX(), panel:getY()
        local up = panel.parent
        if up and up ~= win then px, py = px + up:getX(), py + up:getY() end
    end
    if r.t == T and r.w == w and r.h == h and r.see == see and r.acc == acc and r.gen == _gen and r.x == px and r.y == py
       and r.a == a and r.b == b and r.c == c and r.d == d and r.e == e and r.f == f and r.g == g and r.h2 == h2
       and now >= r.seen and now - r.seen < 300 then
        r.seen = now
        if now < r.till or (r.till > 0 and _looks >= DT.LOOKS and now < r.till + DT.LATE_MS) then
            return DT.play(panel, r, 0)
        end
    else
        r.t, r.w, r.h, r.see, r.acc, r.gen, r.x, r.y, r.seen = T, w, h, see, acc, _gen, px, py, now
        r.a, r.b, r.c, r.d, r.e, r.f, r.g, r.h2 = a, b, c, d, e, f, g, h2
        r.till, r.rest, r.step, r.miss = 0, 0, 0, 0
    end
    local jo = panel.javaObject
    if now < r.rest or jo == nil or jo == REC or jo == OUT then return draw(panel) end
    -- for real, each call compared with the last real draw's
    _looks = _looks + 1
    _sp, _sreal, _sops, _sn, _sdiff, _sbad, _sclaims = panel, jo, r.ops, 0, false, nil, false
    panel.javaObject = STILL
    hearClaims()
    draw(panel)
    local same = not _sdiff and _sbad == nil and _sn == r.n and _sp == panel and panel.javaObject == STILL
    r.n = _sn
    local bad = _sbad
    if _sclaims and not r.placed then r.placed, same = true, false end   -- (its place was not looked at yet)
    stillDrop()
    if same then
        local step = r.step + 1
        if step > #DT.STEPS then step = #DT.STEPS end
        r.step, r.miss = step, 0
        local ms = DT.STEPS[step]
        if most and ms > most then ms = most end
        r.till = now + ms + r.made
    elseif bad then
        DT.stillBad = bad            -- (what keeps a panel from being kept, for QA's count)
        r.n, r.till, r.step = 0, 0, 0
        r.rest = now + 2000
    else
        -- (it changed: looked at once more in the next redraw; one that goes on changing is let be for a while)
        r.till, r.step = 0, 0
        r.miss = r.miss + 1
        if r.miss > 1 then r.rest = now + math.min(r.miss - 1, 4) * 60 end
    end
end

-- the keys that only move the character change no panel: walking, running, aiming and hitting leave every tape alone
local MOVES = { "Forward", "Backward", "Left", "Right", "Run", "Sprint", "Crouch", "Aim", "Melee", "Attack/Click", "Brake" }
local function movesOnly(key)
    if type(key) ~= "number" then return false end
    if key >= 10000 then return true end              -- (a mouse button pressed on the world: the game tells of it as a key)
    local C = getCore and getCore()
    if not C or not C.isKey then return false end
    for i = 1, #MOVES do
        local ok, is = pcall(C.isKey, C, MOVES[i], key)
        if ok and is then return true end
    end
    return false
end
function DT.onKey(key)
    if movesOnly(key) then return end
    DT.drop()
    DT.wake()
end

if Events and Events.OnKeyPressed and not DT._hooked then
    DT._hooked = true
    -- (each looks its function up when it is called, so a reloaded file's is the one in use)
    DT._fns = {}
    Events.OnKeyPressed.Add(function(key) ZeD.DrawTape.onKey(key) end)
    if Events.OnKeyStartPressed then Events.OnKeyStartPressed.Add(function(key) ZeD.DrawTape.onKey(key) end) end
    -- (the game tells of these two only when no part of the interface took the press)
    if Events.OnMouseDown then Events.OnMouseDown.Add(function() ZeD.DrawTape._fns.world(1) end) end
    if Events.OnRightMouseDown then Events.OnRightMouseDown.Add(function() ZeD.DrawTape._fns.world(2) end) end
    if Events.OnPreUIDraw then Events.OnPreUIDraw.Add(function() ZeD.DrawTape._fns.frame() end) end
    if Events.OnPostUIDraw then Events.OnPostUIDraw.Add(function() ZeD.DrawTape._fns.done() end) end
end
DT._fns = DT._fns or {}
DT._fns.world = function(b) _world[b] = true end
DT._fns.frame = stillFrame
DT._fns.done = function() _up = false; stillDrop() end

return DT
