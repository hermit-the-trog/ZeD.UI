-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' DJ DECK, KEPT CLEAR OF THE CHARACTER AND WHOLE ON A CONTROLLER (punch 284, piece 6, part 3).
-- Client.
--
-- (Hermit, Dec 3 2026: the DJ soundboard stays the mod's deck, drawn as gear, kept clear of the character, made to
-- work fully on a controller.) Playing a DJ booth puts up the mod's deck (DJSoundboardOverlay: its picture, two
-- discs, the loop switches, the light switches, the small loop buttons, the 16 pads, the speed arrows, Close). ZeD
-- leaves its art and its sounds as they are and changes two things:
--   * where it sits: the mod put it 420 px under the middle of the screen; the game pushes it back onto the screen,
--     so on a short one it lay over the belt (at 1280x800, over the hotbar). ZeD puts it under the character's feet when it fits on the player's screen, else over the head, else
--     at the foot of the screen; across, in the middle as the mod had it. It follows the camera's zoom;
--   * the controller: the mod's deck took no pad (only its Close had a stop, and nothing gave the deck the pad). On a
--     controller the deck takes the pad when it goes up: the D-pad walks every control (the one beside it first),
--     A presses it as a click does, X on a pad records a loop (the mod's right click), B closes the deck. ZeD's
--     Controller highlight marks the control, and a strip under the deck names it in the mod's words (its pointer
--     text) and shows the pad's prompts. When the deck goes (Close, or the playing stopped) the pad goes back to the
--     character.
-- With the mouse the deck is the mod's, only placed. In safe mode (windows) it is the mod's in full.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local DJ = ZeD.ModSupport.LifestyleDJ or {}
ZeD.ModSupport.LifestyleDJ = DJ

DJ.DECK_H = 320          -- (the mod's deck, without ZeD's strip)
DJ.HEAD_Z = 0.62         -- (the top of the head above the feet, in floors: ZeD_ActionBar's measure)
local U = { MARGIN = 16, STRIP_H = 24 }

-- ZeD's own words for the deck's arrows (the mod gives them none); the rest are the mod's
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_DJ_Song = "Change the song",
        UI_ZeD_DJ_Faster = "Speed up",
        UI_ZeD_DJ_Slower = "Slow down",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end

--- The strip's height: 24u, or taller where its words or the pad's pictures need it (a small screen's large text
--- would otherwise run its letters and the buttons' circles past the strip's foot).
function DJ.stripH()
    local T, TM = ZeD.T, ZeD.TM
    local h = px(U.STRIP_H)
    if not (T and TM) then return h end
    local fh = 0
    for _, f in ipairs({ T.fontF2, T.fontF5 }) do
        if f then fh = math.max(fh, TM:getFontHeight(f)) end
    end
    -- (the pad's pictures are 13 px at the smallest; the prompts' box is the strip less 4u)
    return math.max(h, fh + px(6), 13 + px(4) + px(2))
end

--- Does the deck show its strip? (the pad in it, or QA's stand-in for one)
function DJ.showsStrip(deck) return DJ.hasPad(deck) or DJ.qaPad == true end

--- Is ZeD looking after the deck? (Safe mode for windows hands it back to the mod.)
function DJ.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return ZeD.T ~= nil
end

local function padOf(pn)
    return JoypadState and JoypadState.players and JoypadState.players[pn + 1] or nil
end

--- Does the deck hold the player's pad?
function DJ.hasPad(deck)
    local jd = padOf(deck.playerNum or 0)
    return jd ~= nil and jd.focus == deck
end

-- ---------------------------------------------------------------------------
-- WHERE IT SITS
-- ---------------------------------------------------------------------------
--- The deck's place on the player's screen: under the feet when it fits, else over the head, else the screen's
--- foot; across, the middle of the screen (the mod's). Returns x, y.
function DJ.place(pn, chr, w, h)
    local l, t = getPlayerScreenLeft(pn), getPlayerScreenTop(pn)
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local m = px(U.MARGIN)
    local x = l + math.floor((sw - w) / 2)
    local foot = t + sh - h
    if not chr then return x, foot end
    local ok, fy, hy = pcall(function()
        local cx, cy, cz = chr:getX(), chr:getY(), chr:getZ()
        return isoToScreenY(pn, cx, cy, cz), isoToScreenY(pn, cx, cy, cz + DJ.HEAD_Z)
    end)
    if not (ok and fy and hy) then return x, foot end
    local below = math.floor(fy + m)
    if below + h <= t + sh then return x, below end
    local above = math.floor(hy - m - h)
    if above >= t then return x, above end
    return x, foot
end

-- ---------------------------------------------------------------------------
-- THE CONTROLS (the deck's own children, in deck coordinates)
-- ---------------------------------------------------------------------------
local ARROW_WORDS = { RIGHTLEFT = "UI_ZeD_DJ_Song", UP = "UI_ZeD_DJ_Faster", DOWN = "UI_ZeD_DJ_Slower" }

-- a control's name: the mod's pointer text, ZeD's word for an arrow, the mod's word on its Close
local function nameOf(el)
    if el.internal and ARROW_WORDS[el.internal] then return tr(ARROW_WORDS[el.internal]) end
    if el.internal == "Close" then return getText("UI_DJBooth_Close") end
    local t = el.mouseovertext
    if t and t ~= "" then return tostring(t) end
    return nil
end

--- The deck's controls, each { el, x, y, w, h, kind ("button" | "image" | "close"), record (a pad: X records) }.
function DJ.stops(deck)
    local out = {}
    local function add(el, kind, record)
        if type(el) ~= "table" or not el.getX then return end
        out[#out + 1] = { el = el, x = el:getX(), y = el:getY(), w = el:getWidth(), h = el:getHeight(), kind = kind, record = record }
    end
    local b = deck.buttons or {}
    for _, el in ipairs(b.arrows or {}) do add(el, "button") end
    for _, el in ipairs(b.vynils or {}) do add(el, "image") end
    for _, el in ipairs(b.switch or {}) do add(el, "image") end
    for _, k in ipairs({ "a", "b", "c", "d", "e", "f" }) do add(deck.switchLight and deck.switchLight[k], "image") end
    for _, el in ipairs(b.sB or {}) do add(el, "image") end
    for _, el in ipairs(b.bBR or {}) do add(el, "image") end
    for _, el in ipairs(b.bBL or {}) do add(el, "image", true) end
    add(deck.ok, "close")
    return out
end

--- Where the pad lands: the Kick pad (the left pads' bottom left), else the first control.
function DJ.landing(deck, stops)
    local kick = deck.buttons and deck.buttons.bBL and deck.buttons.bBL[2]
    for i, st in ipairs(stops) do if st.el == kick then return i end end
    return (#stops > 0) and 1 or nil
end

-- the nearest control in a direction: first the ones in line with it, the closest; else centre to centre with
-- straight lines preferred (the playlists' and the car radio's way)
local function nearest(stops, cur, dx, dy)
    if not cur then return nil end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore, line, lineAlong, lineAcross = nil, nil, nil, nil, nil
    for i, h in ipairs(stops or {}) do
        if h ~= cur then
            local hx, hy = h.x + h.w / 2, h.y + h.h / 2
            local along = (hx - cx) * dx + (hy - cy) * dy
            local across = math.abs((hx - cx) * dy) + math.abs((hy - cy) * dx)
            if along > 2 then
                local ov
                if dx ~= 0 then ov = math.min(cur.y + cur.h, h.y + h.h) - math.max(cur.y, h.y)
                else ov = math.min(cur.x + cur.w, h.x + h.w) - math.max(cur.x, h.x) end
                if ov > 0 and (not lineAlong or along < lineAlong or (along == lineAlong and across < lineAcross)) then
                    line, lineAlong, lineAcross = i, along, across
                end
                local score = along + across * 2.5
                if not bestScore or score < bestScore then best, bestScore = i, score end
            end
        end
    end
    return line or best
end
DJ.nearest = nearest

function DJ.focused(deck)
    local st = deck._zedStops
    return st and deck._zedFoc and st[deck._zedFoc] or nil
end

function DJ.move(deck, dx, dy)
    local st = deck._zedStops
    if not st then return end
    local cur = DJ.focused(deck)
    if not cur then deck._zedFoc = DJ.landing(deck, st); return end
    local n = nearest(st, cur, dx, dy)
    if n then
        deck._zedFoc = n
        pcall(function() getSoundManager():playUISound("UISelectListItem") end)
    end
end

--- A press on the focused control, as a click on it (record: the right click a pad has, X).
function DJ.press(deck, record)
    local st = DJ.focused(deck)
    if not st then return false end
    local el = st.el
    if st.kind == "button" or st.kind == "close" then
        if record then return false end
        pcall(function() getSoundManager():playUISound("UIActivateButton") end)   -- (a click's own sound)
        deck:onClick(el)
        return true
    end
    if record then
        if not st.record or not el.onRightMouseUp then return false end
        el:onRightMouseUp(0, 0)
        return true
    end
    if el.onMouseUp then el:onMouseUp(0, 0); return true end
    return false
end

--- The pad's prompts for the focused control.
function DJ.prompts(deck)
    local st = DJ.focused(deck)
    local out = { { glyph = "A", label = tr("UI_ZeD_Prompt_Press") } }
    if st and st.record then out[#out + 1] = { glyph = "X", label = getText("UI_DJBooth_LoopRecord") } end
    out[#out + 1] = { glyph = "B", label = getText("UI_DJBooth_Close") }
    return out
end

-- ---------------------------------------------------------------------------
-- EACH FRAME: the place, the pad, the mark and the strip
-- ---------------------------------------------------------------------------
function DJ.tick(deck)
    local pn = deck.playerNum or 0
    -- the first frame up: the controls, and the pad for a player on one
    if not deck._zedInit then
        deck._zedInit = true
        deck._zedStops = DJ.stops(deck)
        if padOf(pn) and setJoypadFocus then
            deck._zedFoc = DJ.landing(deck, deck._zedStops)
            setJoypadFocus(pn, deck)
        end
    end
    -- the strip under the deck while the pad is in it
    local h = DJ.DECK_H + (DJ.showsStrip(deck) and DJ.stripH() or 0)
    if deck.height ~= h then deck:setHeight(h) end
    local x, y = DJ.place(pn, deck.character, deck.width, h)
    if deck.x ~= x or deck.y ~= y then deck:setX(x); deck:setY(y) end
end

local _fo = {}
function DJ.draw(deck)
    if not DJ.showsStrip(deck) then return end
    local T = ZeD.T
    local st = DJ.focused(deck)
    if st and ZeD.Focus and ZeD.Focus.mark then
        _fo.win, _fo.pad, _fo.focused = deck, true, true
        -- (a platter's box runs past the deck's foot: the mark stops at the deck's edge, clear of the strip; the
        -- corners look draws px(3) and a hair outside its box, the ants px(2), so the box ends that much higher)
        local my = st.y - px(2)
        local mh = math.max(px(4), math.min(st.y + st.h + px(2), DJ.DECK_H - px(3) - (T.hair or 1)) - my)
        ZeD.Focus.mark(deck, st.x - px(2), my, st.w + px(4), mh, _fo)
    end
    -- the strip: the control's name, then the pad's prompts
    local y, w, h = DJ.DECK_H, deck.width, DJ.stripH()
    local s2, bs = T.surf2, T.borderS
    deck:drawRect(0, y, w, h, 1, s2.r, s2.g, s2.b)
    deck:drawRect(0, y, w, T.hair or 1, bs.a or 1, bs.r, bs.g, bs.b)
    local x = px(10)
    local name = st and nameOf(st.el) or nil
    if name then
        local f2 = T.fontF2
        local tc = T.textHead or T.text
        local room = math.floor(w / 2)
        local s = ZeD.Atoms.truncateText(name, f2, room)
        deck:drawText(s, x, y + math.floor((h - ZeD.TM:getFontHeight(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        x = x + ZeD.TM:MeasureStringX(f2, s) + px(16)
    end
    if ZeD.Molecules and ZeD.Molecules.drawGlyphPrompts then
        ZeD.Molecules.drawGlyphPrompts(deck, x, y, h, DJ.prompts(deck))
    end
    -- the mark's top part (the hand, the corners, the ants): the deck's render runs after its controls draw,
    -- so this is its overlay pass, as a HUD panel's
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(deck, deck) end
end
DJ.nameOf = nameOf

-- the pad goes back to the character when the deck goes
function DJ.release(deck)
    local pn = deck.playerNum or 0
    local jd = padOf(pn)
    if jd and jd.focus == deck and setJoypadFocus then setJoypadFocus(pn, nil) end
end

-- ---------------------------------------------------------------------------
-- HOOKING THE MOD'S DECK
-- ---------------------------------------------------------------------------
local function wrap()
    local D = DJSoundboardOverlay
    if not D or D._zedDJ then return end
    D._zedDJ = true
    local base = ISPanelJoypad or {}
    local function origOf(name) return rawget(D, name) or base[name] end
    local oUpdate, oRender = origOf("update"), origOf("render")
    local oGain, oDown = origOf("onGainJoypadFocus"), origOf("onJoypadDown")
    local oUp, oDn, oLeft, oRight = origOf("onJoypadDirUp"), origOf("onJoypadDirDown"), origOf("onJoypadDirLeft"), origOf("onJoypadDirRight")
    local oDestroy, oClose = origOf("destroy"), origOf("close")
    D._zedOrig = { update = oUpdate, render = oRender, onGainJoypadFocus = oGain, onJoypadDown = oDown, destroy = oDestroy, close = oClose }

    function D:update(...)
        if oUpdate then oUpdate(self, ...) end
        if DJ.inZeD() then DJ.tick(self) end
    end
    function D:render(...)
        if oRender then oRender(self, ...) end
        if DJ.inZeD() then DJ.draw(self) end
    end
    -- (the mod's lit its Close for the pad; ZeD's mark is on the control instead)
    function D:onGainJoypadFocus(jd)
        if not DJ.inZeD() then if oGain then return oGain(self, jd) end return end
        if base.onGainJoypadFocus then base.onGainJoypadFocus(self, jd) end
        if not self._zedFoc and self._zedStops then self._zedFoc = DJ.landing(self, self._zedStops) end
    end
    function D:onJoypadDown(button, jd)
        if not DJ.inZeD() then if oDown then return oDown(self, button, jd) end return end
        if button == Joypad.AButton then DJ.press(self, false)
        elseif button == Joypad.XButton then DJ.press(self, true)
        elseif button == Joypad.BButton then self:onClick(self.ok) end
    end
    local function dir(o, dx, dy)
        return function(self, ...)
            if not DJ.inZeD() then if o then return o(self, ...) end return end
            DJ.move(self, dx, dy)
        end
    end
    D.onJoypadDirUp = dir(oUp, 0, -1)
    D.onJoypadDirDown = dir(oDn, 0, 1)
    D.onJoypadDirLeft = dir(oLeft, -1, 0)
    D.onJoypadDirRight = dir(oRight, 1, 0)
    function D:destroy(...)
        if oDestroy then oDestroy(self, ...) end
        DJ.release(self)
    end
    function D:close(...)
        if oClose then oClose(self, ...) end
        DJ.release(self)
    end
end
DJ.wrap = wrap

pcall(wrap)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() pcall(wrap) end) end

return DJ
