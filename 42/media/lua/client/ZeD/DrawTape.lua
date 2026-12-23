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
--   tp = DT.wholeStop(s, id, most)           ... to here; keeps it (the same table each time). Its calls are played
--                                            with DT.play(panel, tp, 0)
--   DT.wholeCancel()                         ends that writing and keeps nothing
--
-- ITS ROWS LIVE ON THEIR OWN (Dec 22 2026). With the rows' calls copied into it a whole list had to be drawn anew
-- about four times a second, every row of it at once (3 ms of one frame, 10 and more for a grid), and could not be
-- played at all while the pointer was on a row or a thing was moving. So a row now has its own tape for as long as
-- the list keeps its layout (a list built anew keeps it, a row that moved up plays where it now is), and the whole
-- list holds a place for it instead of its calls. Who plays the list (InventoryRenderer's U.run) draws the row
-- under the pointer and the one that is moving for real in their places, and of the rows whose time is up a few a
-- redraw, in turn. A row that came out the same as last time is left alone twice as long.
--   op, at = DT.hole(panel, y, x)            a row's place in the whole list being written down: what is drawn next is
--                                            the row's own (op.t: its tape, set by the caller; at: op's place)
--   DT.filled(panel)                         ... and the list's writing goes on
--   tp = DT.row(s, id)                       a row's tape, or nil. Its time is up: s.now >= tp.till, or tp.at < s.due
--                                            (it was drawn before the list was built anew or something was pressed)
--   tp = DT.rowStart(panel, s, id, y, x)     writes the row down over its last tape; the caller's own fields stand on it
--   tp = DT.rowStop(s, soon)                 ... to here (nil: not kept, tp.bad). soon: it may change any moment
--   DT.list(panel, tp)                       plays a whole list through tp.run(panel, tp), its maker's own player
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
local K_TAPE, K_LIST = 16, 17                     -- (a whole list: a row's own tape; a panel at rest: a whole list. Both by reference)

local _row, _diff = nil, false                    -- (the row's tape being written over, and whether it came out otherwise than last time)
local _x0 = 0                                     -- (where it starts from in x: a grid's cell)
-- one call kept, over the same call of the last time where there is one (a row's tape; any other starts empty)
local function keep(k, t, s, x, y, w, h, r, g, b, a, sx, sy, sw, sh)
    local n = _n + 1
    _n = n
    x, y = x - _x0, y - _y0
    local o = _ops[n]
    if o == nil then
        _diff = true
        _ops[n] = { k = k, t = t, s = s, x = x, y = y, w = w, h = h, r = r, g = g, b = b, a = a, sx = sx, sy = sy, sw = sw, sh = sh }
        return
    end
    if o.k == k and o.x == x and o.y == y and o.w == w and o.h == h and o.t == t and o.s == s
       and o.r == r and o.g == g and o.b == b and o.a == a
       and (sx == nil or (o.sx == sx and o.sy == sy and o.sw == sw and o.sh == sh)) then return end
    _diff = true
    o.k, o.t, o.s, o.x, o.y, o.w, o.h = k, t, s, x, y, w, h
    o.r, o.g, o.b, o.a, o.sx, o.sy, o.sw, o.sh = r, g, b, a, sx, sy, sw, sh
end

-- ----------------------------------------------------------------------------
-- The stand-in: the drawing calls a panel's Java object takes from ZeD's atoms
-- ----------------------------------------------------------------------------
local REC = {}
function REC.DrawTextureScaledColor(_, tex, x, y, w, h, r, g, b, a)
    _real:DrawTextureScaledColor(tex, x, y, w, h, r, g, b, a)
    keep(K_RECT, tex, nil, x, y, w, h, r, g, b, a)
end
-- (DrawText(font, text, x, y, r, g, b, a), or with a zoom after y)
function REC.DrawText(_, font, str, x, y, p, q, r, s, t)
    if t == nil then
        _real:DrawText(font, str, x, y, p, q, r, s)
        keep(K_TEXT, font, str, x, y, nil, nil, p, q, r, s)
    else
        _real:DrawText(font, str, x, y, p, q, r, s, t)
        keep(K_TEXTZ, font, str, x, y, p, nil, q, r, s, t)
    end
end
function REC.DrawTextureScaledAspect(_, tex, x, y, w, h, r, g, b, a)
    _real:DrawTextureScaledAspect(tex, x, y, w, h, r, g, b, a)
    keep(K_ASPECT, tex, nil, x, y, w, h, r, g, b, a)
end
function REC.DrawTextureScaled(_, tex, x, y, w, h, a)
    _real:DrawTextureScaled(tex, x, y, w, h, a)
    keep(K_PLAIN, tex, nil, x, y, w, h, nil, nil, nil, a)
end
function REC.DrawSubTextureRGBA(_, tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    _real:DrawSubTextureRGBA(tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
    keep(K_SUB, tex, nil, x, y, w, h, r, g, b, a, sx, sy, sw, sh)
end
-- (the Health tab's figure and words, Dec 14 2026: a texture at its own size, one scaled whole, words to the right or
-- centred)
function REC.DrawTextureColor(_, tex, x, y, r, g, b, a)
    _real:DrawTextureColor(tex, x, y, r, g, b, a)
    keep(K_COLOR, tex, nil, x, y, nil, nil, r, g, b, a)
end
-- (DrawTexture(tex, x, y, a); the four-corner form is not kept)
function REC.DrawTexture(_, tex, x, y, a, ...)
    if select("#", ...) > 0 then
        _bad = true
        return _real:DrawTexture(tex, x, y, a, ...)
    end
    _real:DrawTexture(tex, x, y, a)
    keep(K_TEX, tex, nil, x, y, nil, nil, nil, nil, nil, a)
end
function REC.DrawTextureScaledUniform(_, tex, x, y, sc, r, g, b, a)
    _real:DrawTextureScaledUniform(tex, x, y, sc, r, g, b, a)
    keep(K_UNI, tex, nil, x, y, sc, nil, r, g, b, a)
end
function REC.DrawTextRight(_, font, str, x, y, r, g, b, a)
    _real:DrawTextRight(font, str, x, y, r, g, b, a)
    keep(K_RIGHT, font, str, x, y, nil, nil, r, g, b, a)
end
function REC.DrawTextCentre(_, font, str, x, y, r, g, b, a)
    _real:DrawTextCentre(font, str, x, y, r, g, b, a)
    keep(K_CENTRE, font, str, x, y, nil, nil, r, g, b, a)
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
local _wstill = false      -- (the panel is being compared as well, DT.still: it notes the list as one, DT.wholeStop)
local _ref = false         -- (what is drawn right now is a row's own, or a list's that is noted as one: its claims are not noted)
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
local _sc = nil                                    -- (... its claims, apart from its calls: a part played back makes its own after its calls)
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
    if panel ~= _sp or _ref or _wp then return end
    _sclaims = true
    local c, b = _sc, _sc.k * 4      -- (as it came out, in its window's own coordinates)
    if c[b + 1] ~= x0 or c[b + 2] ~= y0 or c[b + 3] ~= x1 or c[b + 4] ~= y1 then
        _sdiff = true
        c[b + 1], c[b + 2], c[b + 3], c[b + 4] = x0, y0, x1, y1
    end
    c.k = c.k + 1
end
local function onClaim(panel, x, y, w, h)
    if panel == _wp and not _ref then wkeep({ k = K_CLAIM, x = x, y = y, w = w, h = h }) end
    if panel ~= _panel then return end
    _claims = _claims or {}
    _claims[#_claims + 1] = { x = x - _x0, y = y - _y0, w = w, h = h }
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
    if _row then _row.bad = true end      -- (half written over)
    _panel, _real, _ops, _claims, _row = nil, nil, nil, nil, nil
    hearClaims()
end

-- row, x: a row's tape to write over, and where the row starts in x (DT.rowStart); else what is drawn is written down
-- anew
function DT.start(panel, y, row, x)
    if _panel then DT.cancel() end
    local jo = panel.javaObject
    if jo == nil or jo == REC then return false end
    _panel, _real, _y0, _x0 = panel, jo, y, x or 0
    _ops, _n, _claims, _bad = row and row.ops or {}, 0, nil, false
    _row, _diff = row, false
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

-- ----------------------------------------------------------------------------
-- A list's rows: a tape each, kept as long as the list's layout is
-- ----------------------------------------------------------------------------
DT.ROWS_MAX = 240                     -- (rows seen before the oldest go: past this they are kept once more, then forgotten)
DT.ROWS_REST_MS = 5000                -- (a list not shown for this long lets its rows go when another one comes)

local function rowPut(s, id, tp)
    if s.rows[id] == nil then
        s.rowsN = s.rowsN + 1
        if s.rowsN > DT.ROWS_MAX then s.rowsWas, s.rows, s.rowsN = s.rows, {}, 1 end
    end
    s.rows[id] = tp
end

function DT.row(s, id)
    if s == nil then return nil end
    local tp = s.rows[id]
    if tp == nil and s.rowsWas then
        tp = s.rowsWas[id]
        if tp then rowPut(s, id, tp) end
    end
    return tp
end

function DT.rowStart(panel, s, id, y, x)
    if s == nil then return nil end
    local tp = DT.row(s, id)
    if tp == nil then
        tp = { ops = {}, n = 0, till = 0, at = 0 }
        rowPut(s, id, tp)
    end
    return DT.start(panel, y, tp, x) and tp or nil
end

function DT.rowStop(s, soon)
    local tp = _row
    if not _panel or tp == nil then return nil end
    local n, claims = _n, _claims
    local good = not _bad and n <= DT.MAX_OPS and _panel.javaObject == REC
    local same = not _diff and n == tp.n and not tp.bad
    DT.cancel()                       -- (marks it bad: half written over)
    if not good then return nil end
    tp.n, tp.claims, tp.bad = n, claims, nil
    _made = _made + 1
    local life = DT.LIFE_MS + (_made * 37) % DT.SPREAD_MS
    if same and not soon then life = life * 2 end
    if ZeD.Refresh and ZeD.Refresh.ms then life = ZeD.Refresh.ms(life) end
    tp.at, tp.till = s.now, s.now + life
    DT.rowsMade = (DT.rowsMade or 0) + 1      -- (for QA's count)
    return tp
end

--- Ends a whole list's writing and keeps nothing (also: a list that failed half way left it open).
function DT.wholeCancel()
    if not _wp then return end
    if _panel == _wp then DT.cancel() end                       -- (a part of it was being written down too)
    if _wp.javaObject == OUT or (_ref and _wp.javaObject == _wreal) then _wp.javaObject = _wstill and STILL or _wreal end
    if _wstill then _sdiff = true end                           -- (what it drew was not noted by the panel being compared)
    _wp, _wreal, _wops, _wstill, _ref = nil, nil, nil, false, false
    hearClaims()
end

function DT.wholeStart(panel)
    if _wp then DT.wholeCancel() end
    if _panel then DT.cancel() end
    local jo = panel.javaObject
    if jo == nil or jo == REC or jo == OUT then return false end
    _wstill = jo == STILL
    _wp, _wreal = panel, _wstill and _sreal or jo
    _wops, _wn, _wbad, _ref = {}, 0, nil, false
    panel.javaObject = OUT
    ZeD.Surface.onClaim = onClaim
    return true
end

function DT.hole(panel, y, x)
    if _wp ~= panel or panel.javaObject ~= OUT then return nil end
    local o = { k = K_TAPE, y = y, x = x or 0 }
    wkeep(o)
    panel.javaObject, _ref = _wreal, true
    return o, _wn
end

function DT.filled(panel)
    if _wp ~= panel then return end
    if _panel == panel then DT.cancel() end
    _ref = false
    if panel.javaObject == _wreal then panel.javaObject = OUT else _wbad = _wbad or "a row" end
end

DT.WHOLE_MAX = 4000   -- (the most calls a whole list's tape may hold)
function DT.wholeStop(s, id, most)
    if not _wp then return nil end
    local ops, n, bad = _wops, _wn, _wbad
    local good = bad == nil and n <= (most or DT.WHOLE_MAX) and _wp.javaObject == OUT and _panel ~= _wp and s ~= nil and not s.live
    local compared = _wstill
    if good then _wstill = false end      -- (it is noted below)
    if good and compared then _wp.javaObject = STILL end
    DT.wholeCancel()
    DT.wholeBad = bad or DT.wholeBad      -- (what kept a list off its tape last, for QA's count)
    if not good then return nil end
    _made = _made + 1
    local life = DT.LIFE_MS + (_made * 37) % DT.SPREAD_MS
    if ZeD.Refresh and ZeD.Refresh.ms then life = ZeD.Refresh.ms(life) end
    -- (one table for as long as the list keeps its layout: a panel at rest holds it by reference)
    local tp = s.wholes[id]
    if not tp then tp = {}; s.wholes[id] = tp end
    tp.ops, tp.n, tp.till = ops, n, s.now + life
    s.tapes[id] = tp
    if compared then note(K_LIST, tp) end
    return tp
end

--- Plays a whole list through its maker's own player (tp.run), as one call where its panel is being compared.
function DT.list(panel, tp)
    local run = tp.run
    if panel == _sp and panel.javaObject == STILL then
        note(K_LIST, tp)
        panel.javaObject, _ref = _sreal, true
        if run then run(panel, tp) else DT.play(panel, tp, 0) end
        panel.javaObject, _ref = STILL, false
        return
    end
    if run then run(panel, tp) else DT.play(panel, tp, 0) end
end

-- (from, to: these of its calls only; x0: a row's own place in x, 0 for everything else)
function DT.play(panel, tp, y0, from, to, x0)
    local jo = panel.javaObject
    if jo == nil or panel.isCollapsed then return end
    local ops = tp.ops
    x0 = x0 or 0
    for i = from or 1, to or tp.n do
        local o = ops[i]
        local k = o.k
        if k == K_RECT then jo:DrawTextureScaledColor(o.t, x0 + o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_TAPE then
            local t = o.t
            if t and not t.bad then DT.play(panel, t, y0 + o.y, nil, nil, x0 + o.x) end
        elseif k == K_TEXTZ then jo:DrawText(o.t, o.s, x0 + o.x, y0 + o.y, o.w, o.r, o.g, o.b, o.a)
        elseif k == K_TEXT then jo:DrawText(o.t, o.s, x0 + o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_SUB then jo:DrawSubTextureRGBA(o.t, o.sx, o.sy, o.sw, o.sh, x0 + o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_ASPECT then jo:DrawTextureScaledAspect(o.t, x0 + o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_PLAIN then jo:DrawTextureScaled(o.t, x0 + o.x, y0 + o.y, o.w, o.h, o.a)
        elseif k == K_UNI then jo:DrawTextureScaledUniform(o.t, x0 + o.x, y0 + o.y, o.w, o.r, o.g, o.b, o.a)
        elseif k == K_COLOR then jo:DrawTextureColor(o.t, x0 + o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_RIGHT then jo:DrawTextRight(o.t, o.s, x0 + o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_CENTRE then jo:DrawTextCentre(o.t, o.s, x0 + o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_CLIP then panel:setStencilRect(o.x, y0 + o.y, o.w, o.h)
        elseif k == K_UNCLIP then panel:clearStencilRect()
        elseif k == K_CLAIM then ZeD.Surface.claim(panel, o.x, y0 + o.y, o.w, o.h)
        elseif k == K_LIST then DT.list(panel, o.t)
        else jo:DrawTexture(o.t, x0 + o.x, y0 + o.y, o.a) end
    end
    local claims = tp.claims
    if claims then
        for i = 1, #claims do
            local c = claims[i]
            ZeD.Surface.claim(panel, x0 + c.x, y0 + c.y, c.w, c.h)
        end
    end
end

-- ----------------------------------------------------------------------------
-- A list's sheet
-- ----------------------------------------------------------------------------
local MAX_SHEETS = 12   -- (a panel's containers on show or just left; past this it starts over)
local _up, _now = false, 0      -- (this redraw: under way, its clock)
local _press = false            -- (... a mouse button is down on the interface, or the controller is in use)

-- someone's own drawText or drawTextRight on this panel (not its class's)
local function watched(owner)
    if type(owner) ~= "table" then return false end
    local c = getmetatable(owner)
    if type(c) ~= "table" then return owner.drawText ~= nil or owner.drawTextRight ~= nil end
    return owner.drawText ~= c.drawText or owner.drawTextRight ~= c.drawTextRight
end

--- The tapes of one list. m, t and a .. n: what its drawing depends on (the model, the theme, the columns). Its rows'
--- own (s.rows, DT.row) do not depend on m, c and d (a list: its model, its height, where its rows begin): they stay.
function DT.sheet(owner, key, m, t, a, b, c, d, e, f, g, h, i, j, k, l, n)
    -- (a panel left on a stand-in is put back first, whatever comes next: Dec 22 2026)
    if owner.javaObject == REC then DT.cancel() end   -- (a part that failed half way, last frame)
    if _wp ~= nil and _wp == owner then DT.wholeCancel() end   -- (a whole list that did)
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
        local t0 = getTimestampMs()
        for _, o in pairs(all.of) do
            if t0 - (o.was or 0) > DT.ROWS_REST_MS then o.rows, o.rowsWas, o.rowsN = {}, nil, 0 end
        end
        s = { tapes = {}, wholes = {}, rows = {}, rowsN = 0, due = 0, turn = 0 }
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
        if s.t ~= t or s.gen ~= _gen or s.a ~= a or s.b ~= b or s.e ~= e or s.f ~= f or s.g ~= g or s.h ~= h or s.i ~= i
           or s.j ~= j or s.k ~= k or s.l ~= l or s.n ~= n or s.see ~= see or s.acc ~= acc then
            s.rows, s.rowsWas, s.rowsN = {}, nil, 0
        elseif s.m ~= m then
            s.due = getTimestampMs()      -- (built anew: its rows play on, and are looked at again in turn)
        end
        s.see, s.acc = see, acc
        s.m, s.t, s.gen, s.a, s.b, s.c, s.d, s.e, s.f = m, t, _gen, a, b, c, d, e, f
        s.g, s.h, s.i, s.j, s.k, s.l, s.n = g, h, i, j, k, l, n
        s.tapes = {}
    end
    -- a button held over the list: all but its rows for real (a row shows nothing of a press), and nothing left of
    -- before once it is let go. A press anywhere on the interface: its rows are looked at again after it (what the
    -- press changed on them shows within a third of a second, whatever it was: a setting, a menu's answer).
    local down = isMouseButtonDown and (isMouseButtonDown(0) or isMouseButtonDown(1)) and owner:isMouseOver() or false
    if down then
        s.live = true
    elseif s.live then
        s.live = false
        s.tapes = {}
    end
    if _press or down then s.pressed = true
    elseif s.pressed then
        s.pressed = false
        s.due = getTimestampMs()
    end
    s.now = getTimestampMs()
    if s.now < (s.was or 0) then s.tapes, s.rows, s.rowsWas, s.rowsN, s.due = {}, {}, nil, 0, 0 end   -- (the clock went back)
    if s.now - (s.was or s.now) > 1000 then s.rows, s.rowsWas, s.rowsN = {}, nil, 0 end   -- (on show again: not what its things were then)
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
DT.LOOKS    = 3                  -- the real draws of panels at rest in one redraw (panel._stillW: one that counts for
                                 -- more, a list's 2); the next ones wait their turn ...
DT.LATE_MS  = 80                 -- ... this long at most
DT.stillOff = false              -- (QA's switch)

local _busy, _looks = true, 0                          -- (this redraw: a press, the real draws so far)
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
    _up, _looks, _ref = true, 0, false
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
    _press = press
    if press then DT.wake() end
    _busy = _now < _busyTill or (getNumActivePlayers ~= nil and getNumActivePlayers() > 1)   -- (split view: each redraw for real, as before)
end

--- Is something being pressed on the interface? (a button held on the world, an aim or a swing, is not)
function DT.pressed()
    if not _up then return isMouseButtonDown(0) or isMouseButtonDown(1) or isMouseButtonDown(2) end
    return _press
end
--- Does win show the controller's mark in this redraw?
function DT.padIn(win) return _padWin ~= nil and win == _padWin end
--- This redraw's clock.
function DT.now() return _up and _now or getTimestampMs() end

-- the panel left on its stand-in by a draw that failed: its own Java object back, nothing kept
local function stillDrop()
    if not _sp then return end
    if _panel == _sp then DT.cancel() end
    if _wp == _sp then DT.wholeCancel() end
    if _sp.javaObject == STILL then _sp.javaObject = _sreal end
    _sp, _sreal, _sops, _ref = nil, nil, nil, false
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
        r = { ops = {}, n = 0, sc = { k = 0, n = 0 }, till = 0, rest = 0, step = 0, miss = 0, seen = 0, made = (_made * 13) % 40 }
        all[id] = r
    end
    local win = panel._dtWin or (ZeD.Surface.windowOf and ZeD.Surface.windowOf(panel))
    if over == nil then
        -- (the pointer's own place: isMouseOver is no under an open menu's sheet, and the panel's hover reads the place. QA's still-1)
        over = _padWin ~= nil and win == _padWin
        if not over then
            local mx, my = panel:getMouseX(), panel:getMouseY()
            over = mx >= 0 and my >= 0 and mx < panel:getWidth() and my < panel:getHeight()
        end
    end
    if DT.off then return draw(panel) end   -- (QA's switch: what is kept stays as it is)
    if not _up or _busy or over or a == false or DT.stillOff or panel.isCollapsed or watched(panel) then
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
        if now < r.till or (r.till > 0 and _looks + (panel._stillW or 1) > DT.LOOKS and now < r.till + DT.LATE_MS) then
            DT.play(panel, r, 0)
            local c = r.sc
            for i = 0, c.n - 1 do ZeD.Surface.claimAt(win, c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3], c[i * 4 + 4]) end
            return
        end
    else
        r.t, r.w, r.h, r.see, r.acc, r.gen, r.x, r.y, r.seen = T, w, h, see, acc, _gen, px, py, now
        r.a, r.b, r.c, r.d, r.e, r.f, r.g, r.h2 = a, b, c, d, e, f, g, h2
        r.till, r.rest, r.step, r.miss = 0, 0, 0, 0
    end
    local jo = panel.javaObject
    if now < r.rest or jo == nil or jo == REC or jo == OUT then return draw(panel) end
    -- for real, each call compared with the last real draw's
    _looks = _looks + (panel._stillW or 1)
    _sp, _sreal, _sops, _sn, _sdiff, _sbad, _sclaims = panel, jo, r.ops, 0, false, nil, false
    _sc = r.sc
    _sc.k = 0
    panel.javaObject = STILL
    hearClaims()
    draw(panel)
    local same = not _sdiff and _sbad == nil and _sn == r.n and _sc.k == _sc.n and _sp == panel and panel.javaObject == STILL
    r.n, _sc.n = _sn, _sc.k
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
DT._fns.done = function() _up = false; stillDrop(); DT.wholeCancel(); DT.cancel() end   -- (a row that failed while its side was played back, too)

return DT
