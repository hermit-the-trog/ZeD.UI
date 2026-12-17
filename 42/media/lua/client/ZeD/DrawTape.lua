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
        keep({ k = K_TEXTZ, t = font, s = str, x = x, y = y - _y0, z = p, r = q, g = r, b = s, a = t })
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
    "isMouseOver", "getMouseX", "getMouseY", "isVisible", "isReallyVisible" }
for _, name in ipairs(ASKS) do
    REC[name] = function() return _real[name](_real) end
end
-- anything else: done, and the part is not kept
setmetatable(REC, { __index = function(_, name)
    return function(_, ...)
        _bad = true
        return _real[name](_real, ...)
    end
end })
DT._rec = REC

-- a surface's claim made while a part is written down (ZeD_Surface.lua): the claim has to be made again each frame
local function onClaim(panel, x, y, w, h)
    if panel ~= _panel then return end
    _claims = _claims or {}
    _claims[#_claims + 1] = { x = x, y = y - _y0, w = w, h = h }
end

-- ----------------------------------------------------------------------------
-- Writing down and playing back
-- ----------------------------------------------------------------------------
--- Ends the writing and keeps nothing (also: a part that failed half way left it open).
function DT.cancel()
    if not _panel then return end
    if _panel.javaObject == REC then _panel.javaObject = _real end
    _panel, _real, _ops, _claims = nil, nil, nil, nil
    ZeD.Surface.onClaim = nil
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

function DT.play(panel, tp, y0)
    local jo = panel.javaObject
    if jo == nil or panel.isCollapsed then return end
    local ops = tp.ops
    for i = 1, tp.n do
        local o = ops[i]
        local k = o.k
        if k == K_RECT then jo:DrawTextureScaledColor(o.t, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_TEXTZ then jo:DrawText(o.t, o.s, o.x, y0 + o.y, o.z, o.r, o.g, o.b, o.a)
        elseif k == K_TEXT then jo:DrawText(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_SUB then jo:DrawSubTextureRGBA(o.t, o.sx, o.sy, o.sw, o.sh, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_ASPECT then jo:DrawTextureScaledAspect(o.t, o.x, y0 + o.y, o.w, o.h, o.r, o.g, o.b, o.a)
        elseif k == K_PLAIN then jo:DrawTextureScaled(o.t, o.x, y0 + o.y, o.w, o.h, o.a)
        elseif k == K_UNI then jo:DrawTextureScaledUniform(o.t, o.x, y0 + o.y, o.w, o.r, o.g, o.b, o.a)
        elseif k == K_COLOR then jo:DrawTextureColor(o.t, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_RIGHT then jo:DrawTextRight(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
        elseif k == K_CENTRE then jo:DrawTextCentre(o.t, o.s, o.x, y0 + o.y, o.r, o.g, o.b, o.a)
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

--- The tapes of one list. m, t and a .. n: what its drawing depends on (the model, the theme, the columns).
function DT.sheet(owner, key, m, t, a, b, c, d, e, f, g, h, i, j, k, l, n)
    if DT.off or key == nil then return nil end
    -- (someone watching this panel's own drawing, another mod or QA's release test, Dec 17 2026: a played tape would go
    -- past their hook, so the panel draws for real while it is there)
    if type(owner) == "table" and (rawget(owner, "drawText") ~= nil or rawget(owner, "drawTextRight") ~= nil) then return nil end
    if owner.javaObject == REC then DT.cancel() end   -- (a part that failed half way, last frame)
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
if Events and Events.OnKeyPressed and not DT._hooked then
    DT._hooked = true
    Events.OnKeyPressed.Add(function() ZeD.DrawTape.drop() end)
end

return DT
