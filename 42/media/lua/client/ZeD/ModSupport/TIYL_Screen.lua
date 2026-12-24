-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Screen.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE FULL-SCREEN PAGE. Client; an organism the mod's four pages are built on (TIYL_Board,
-- TIYL_Jobs, TIYL_Traits; TIYL_Looks borrows its parts). ModSupport/ThisIsYourLife.lua says how they hang together.
--
-- The mod's pages fill the screen. This one does too, over ZeD's whole desk (the room, the monitor, the menu bar):
-- it is a view of the desk like any ZeD window (MM.addView), lifted over the desk's glass as it shows. What it
-- gives every page:
--   the mod's art     drawn at the mod's own place and size, worked out from the 1920 x 1080 the mod was drawn for
--   the foot          ZeD's band of keycap buttons, the default one rightmost (MM.band), with a line of the mod's
--                     words at its left, and under it the help line: the controller's buttons while a controller is
--                     in use (ZeD's button pictures), else what the button under the pointer does
--   a list            ZeD's list (rows, the selection wash, the scroll bar) in a box of the mod's art, on its paper
--   Light             all of it over the art in ZeD's Light colors, with no background of ZeD's own (Z.inLight);
--                     the foot in the player's theme
--   the controller    the D-pad walks every stop on the page by place (ZeD_MMWindow's walk, ZeD.SpatialNav),
--                     A presses, B goes back one step; the player's Controller highlight marks the stop
--   the pointer       the desk's: hit boxes laid while drawing, answered on release (MM.pointer)
-- Nothing moves: no animation, no fade, no hover lift or glow, no dimming over the page.
-- ============================================================================
require "ISUI/ISPanel"
require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ModSupport/ThisIsYourLife"

local Z = ZeD and ZeD.TIYL
if not (Z and Z.modOn and Z.modOn()) then return end

local MM = ZeD.MainMenu

-- the colour of the mod's printed and written words on its paper (its own ink, from TIYLProfessionSelect)
Z.INK = { r = 0.16, g = 0.145, b = 0.12 }
Z.INK_RED = { r = 0.58, g = 0.08, b = 0.06 }

local _tex = {}
--- A picture of the mod's (or the game's) by its path, loaded once; nil when it is not there.
function Z.tex(path)
    if not path then return nil end
    local t = _tex[path]
    if t == nil then
        local ok, v = pcall(getTexture, path)
        t = (ok and v) or false
        _tex[path] = t
    end
    return t or nil
end

-- ---------------------------------------------------------------------------
-- THE LIGHT THEME OVER THE ART (the director, Dec 1 2026: "The graphics have their own backgrounds. Can we remove our
-- background and just have the text? And in this case, it needs to be the light theme.")
-- Everything ZeD draws on the mod's art draws in ZeD's Light colors, whatever the player's theme: each page's
-- prerender and render run with ZeD.T swapped to a Light table (Z.inLight) and put back after, also when the draw
-- fails (pcall, the error passed on once the table is back). The band and help line at the page's foot draw in the
-- player's own theme (Z.inPlayer, inside the swap). The Light table is a copy of the shared one (its sizes, fonts and
-- px closure) with Light's colors written over it by ZeD.buildColors, the way a split view player's own table is
-- built (ZeD.Tfor); the player's accent and status set are kept. Nothing of the player's settings changes.
-- ---------------------------------------------------------------------------
local _outer = nil   -- the table in use before the swap, while a page draws in Light (nil: no swap)
local _light = nil   -- { S = the shared table it was built from, L = the Light table }

--- ZeD's Light colors on the shared table's sizes: built once per shared table (a new theme or text size makes a new
--- shared table, and so a new Light one). The shared table itself when the player is on Light with solid windows. Always
--- solid: See-through is for the game behind a window, and here the mod's art is behind (Dec 22 2026).
function Z.lightT()
    local S = ZeD._sharedT or ZeD.T
    if not S or not ZeD.buildColors then return nil end
    if S.baseKey == "light" and (S.surfaceAlpha or 1) >= 1 then return S end
    if _light and _light.S == S then return _light.L end
    local L = {}
    for k, v in pairs(S) do L[k] = v end
    ZeD.buildColors(L, "light", S.accentKey, S.statusKey, 1)
    _light = { S = S, L = L }
    return L
end

-- the table to put back: the one in use before, or the new shared table when a theme was applied during the draw
local function putBack(prev)
    local S = ZeD._sharedT
    if S and prev ~= S and (prev == nil or prev.themeGen ~= S.themeGen) then ZeD.T = S else ZeD.T = prev end
end

--- Run fn(...) with ZeD.T on the Light table, and put the table in use back after, also when fn fails (the error is
--- raised again once the table is back). Nested calls keep the outer swap.
function Z.inLight(fn, ...)
    if _outer ~= nil then return fn(...) end
    local L = Z.lightT()
    if not L or L == ZeD.T then return fn(...) end
    local prev = ZeD.T
    _outer = prev
    local sm = ZeD.Balloon and ZeD.Balloon.sameMeasures
    if sm then sm(prev, L) end   -- (same faces and sizes: the kept measures stay)
    ZeD.T = L
    local ok, err = pcall(fn, ...)
    _outer = nil
    if sm and (ZeD._sharedT == nil or ZeD._sharedT == prev) then sm(L, prev) end
    putBack(prev)
    if not ok then error(err) end
end

--- Inside Z.inLight: run fn(...) in the player's own table (the page's foot), then back to Light. Outside it: fn(...).
function Z.inPlayer(fn, ...)
    local outer = _outer
    if outer == nil then return fn(...) end
    local L = ZeD.T
    local sm = ZeD.Balloon and ZeD.Balloon.sameMeasures
    _outer = nil
    if sm then sm(L, outer) end   -- (same faces and sizes: the kept measures stay, as in Z.inLight. QA's compat-1)
    ZeD.T = outer
    local ok, err = pcall(fn, ...)
    _outer = outer
    if sm then sm(outer, L) end
    ZeD.T = L
    if not ok then error(err) end
end

--- A page class drawn in Light: its prerender and render each run inside Z.inLight.
function Z.lightPage(cls)
    local pre, ren = cls.prerender, cls.render
    if pre then cls.prerender = function(self) Z.inLight(pre, self) end end
    if ren then cls.render = function(self) Z.inLight(ren, self) end end
end

--- A picture drawn turned by angle degrees about its middle (the mod's tilted postcards and flyers: still pictures,
--- never turning).
function Z.drawRotated(p, tex, x, y, w, h, angle)
    if not tex then return end
    if not angle or angle == 0 then
        p:drawTextureScaled(tex, x, y, w, h, 1, 1, 1, 1)
        return
    end
    local cx, cy = x + w / 2, y + h / 2
    local th = math.rad(angle)
    local c, s = math.cos(th), math.sin(th)
    local hw, hh = w / 2, h / 2
    -- each corner turned about the middle
    local function pt(px, py) return cx + px * c - py * s, cy + px * s + py * c end
    local x1, y1 = pt(-hw, -hh)
    local x2, y2 = pt(hw, -hh)
    local x3, y3 = pt(hw, hh)
    local x4, y4 = pt(-hw, hh)
    p:drawTextureAllPoint(tex, x1, y1, x2, y2, x3, y3, x4, y4, 1, 1, 1, 1)
end

--- A picture that covers the whole page (the mod's corkboard and diner table): scaled to fill, centred.
function Z.drawCover(p, tex, W, H)
    if not tex then return end
    local tw, th = tex:getWidthOrig(), tex:getHeightOrig()
    if tw <= 0 or th <= 0 then return end
    local s = math.max(W / tw, H / th)
    local w, h = tw * s, th * s
    p:drawTextureScaled(tex, (W - w) / 2, (H - h) / 2, w, h, 1, 1, 1, 1)
end

-- ============================================================================
ZeD_TIYLScreen = ISPanel:derive("ZeD_TIYLScreen")

function ZeD_TIYLScreen:new(kind)
    local o = ISPanel.new(self, 0, 0, 100, 100)
    o.kind = kind
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._specs, o._hits, o._boxes = {}, {}, {}
    o.scrolls = {}
    o.focusId = nil
    o.confirm = false
    o.blocksBelow = true   -- (MM.pointer: nothing of the desk under the page answers through it)
    o.tiylFull = true      -- (ThisIsYourLife.lua: pop-ups and the wheel use the whole screen)
    o.isZeDWindow = true   -- (the focus mark and the help line find their window by it)
    o.onArt = true         -- (ZeD's list boxes draw no well or frame over the mod's art: MM.ui.insetBox)
    return o
end

-- the controller's walk over the page's stops: ZeD_MMWindow's own (rows of stops, and the move by place)
ZeD_TIYLScreen.focusRows = ZeD_MMWindow.focusRows
ZeD_TIYLScreen.focusPos = ZeD_MMWindow.focusPos
ZeD_TIYLScreen.listOf = ZeD_MMWindow.listOf
ZeD_TIYLScreen.specRect = ZeD_MMWindow.specRect
ZeD_TIYLScreen.chosenRow = ZeD_MMWindow.chosenRow
function ZeD_TIYLScreen:pctx() return MM.ctx end

--- The page over the whole screen (the desk it sits on may not start at the screen's corner). Returns W, H.
function ZeD_TIYLScreen:place()
    local p = self.parent
    local px, py = 0, 0
    if p then px, py = p:getAbsoluteX(), p:getAbsoluteY() end
    local W, H = getCore():getScreenWidth(), getCore():getScreenHeight()
    if self.x ~= -px or self.y ~= -py then self:setX(-px); self:setY(-py) end
    if self.width ~= W or self.height ~= H then self:setWidth(W); self:setHeight(H) end
    return W, H
end

--- Over everything of the desk (its glass, its dark), with the desk's pull-down over the page: each is taken out
--- of the desk and put back last, which draws it on top.
function ZeD_TIYLScreen:lift()
    Z.lift(self)
end
function Z.lift(win)
    local p = win.parent
    if not p then return end
    p:removeChild(win)
    p:addChild(win)
    local d = p.drop
    if d and d.parent == p then p:removeChild(d); p:addChild(d) end
end

function ZeD_TIYLScreen:onShow()
    Z.closeModScreens()
    self:lift()
    self.focusId = nil
    self.confirm = false
end

-- the help line's height (a ZeD window's)
function ZeD_TIYLScreen:stripH() return ZeD_Window.footerHeight(self) end
--- The foot's height: ZeD's band and the help line under it.
function ZeD_TIYLScreen:footH() return MM.bandH() + self:stripH() end

--- The mod's scale for a page drawn for 1920 x 1080 (its TIYLOriginMapBoard:scale).
function ZeD_TIYLScreen:scale() return math.min(self.width / 1920, self.height / 1080) end

--- A band button: { id, text, fn, variant, disabled, help }.
function Z.btn(id, text, fn, variant, disabled, help)
    return { id = id, text = text, fn = fn, variant = variant, disabled = disabled, help = help or MM.helpFor(id) }
end

--- The foot: ZeD's band at the page's foot (buttons right-aligned, the main one last; ask is the mod's line at its
--- left: a question with plain = false), and the help line under it. It sits off the art at the screen's foot, so it
--- draws in the player's own theme (Z.inPlayer), not the Light the page draws in.
local footNow
function ZeD_TIYLScreen:drawFoot(buttons, ask, plain)
    Z.inPlayer(footNow, self, buttons, ask, plain)
end
footNow = function(self, buttons, ask, plain)
    local T = ZeD.T
    local W, H = self.width, self.height
    local sh = self:stripH()
    local by = H - sh - MM.bandH()
    MM.band(self, by, W, 1000, buttons, ask, plain ~= false)
    MM.bandHits(self)
    -- the help line
    local s2 = T.surf2
    self:drawRect(0, H - sh, W, sh, 1, s2.r, s2.g, s2.b)
    ZeD.Atoms.drawDividerH(self, 0, H - sh, W, true)
    if MM.gamepad() then
        local pr = self:getFooterPrompts()
        if pr then ZeD.Molecules.drawGlyphPrompts(self, T.px(10), H - sh, sh, pr) end
    else
        local help = self:hoverHelp()
        if help and help ~= "" then
            local f, d = T.fontF3, T.textDim
            local line = ZeD.Atoms.truncateText(help, f, W - T.px(20))
            self:drawText(line, T.px(10), H - sh + math.floor((sh - MM.fontH(f)) / 2), d.r, d.g, d.b, d.a or 1, f)
        end
    end
end

-- what the stop under the pointer does (its help), for the help line
function ZeD_TIYLScreen:hoverHelp()
    local hot = MM.ctx.hot
    if type(hot) ~= "string" then return nil end
    -- (the page's name cut off the pointed thing's once, not put before every stop's: Dec 22 2026)
    local n = #self.kind
    if hot:sub(1, n) ~= self.kind or hot:sub(n + 1, n + 1) ~= ":" then return nil end
    local id = hot:sub(n + 2)
    for _, s in ipairs(self._specs) do
        if s.help and (s.id == id or (type(s.id) ~= "string" and tostring(s.id) == id)) then return s.help end
    end
    return nil
end

--- The mod's heading across the page's top (only the board has one): ZeD's title bar's height and print, straight on
--- the mod's art with no strip of its own (the director, Dec 1 2026). Returns its height.
function ZeD_TIYLScreen:drawTitle(text)
    local T = ZeD.T
    -- (QA Dec 1: with the strip's fill gone, small dark print on the dark cork was hard to read: the heading is ZeD's
    -- F4 in the mod's own heading colour, the warm gold it gives its title, straight on the art)
    local f, c = T.fontF4, { r = 0.88, g = 0.75, b = 0.42, a = 1 }
    local h = math.max(T.titleBarH, MM.fontH(f) + T.px(10))
    local t = ZeD.Atoms.truncateText(tostring(text or ""), f, self.width - T.px(40))
    self:drawText(t, math.floor((self.width - MM.textW(f, t)) / 2), math.floor((h - MM.fontH(f)) / 2), c.r, c.g, c.b, c.a or 1, f)
    return h
end
function ZeD_TIYLScreen:titleH()
    local T = ZeD.T
    local fh = (T.fontF4 and MM.fontH) and MM.fontH(T.fontF4) or 0
    return math.max(T.titleBarH, fh + T.px(10))
end

--- A stop on the page that is a part of the mod's art (a postcard, a flyer, a job's cell): its spec, its hit box,
--- and the controller's mark while it has the focus. extra: more of the spec's fields (help, row, col).
function ZeD_TIYLScreen:artStop(id, x, y, w, h, fn, extra)
    local sp = { id = id, x = x, y = y, w = w, h = h, fn = fn, row = 10, col = #self._specs + 1 }
    if extra then for k, v in pairs(extra) do sp[k] = v end end
    self._specs[#self._specs + 1] = sp
    if fn then
        local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
        self._hits[#self._hits + 1] = { id = self.kind .. ":" .. id, x = ax + x, y = ay + y, w = w, h = h, fn = fn }
    end
    if MM.gamepad() and self.focusId == id then ZeD.Focus.mark(self, x, y, w, h, MM.focusOpts(self, true)) end
    return sp
end

--- A ZeD list in a box of the mod's art: rows { h, fn, sel, help, ... } drawn by drawRow(self, r, x, y, w, h,
--- onFocus) under the row's wash; a row with fn (or stop) is a controller stop. key names the list (its scroll).
--- No well, frame or row lines of its own: the rows sit on the mod's paper (the director, Dec 1 2026); the chosen row's
--- wash, the pointer's and the controller's mark still show.
function ZeD_TIYLScreen:drawList(key, x, y, w, h, rows, drawRow)
    local T = ZeD.T
    local vy, vh = y + T.px(1), h - T.px(2)
    local total = 0
    for _, r in ipairs(rows) do total = total + r.h end
    local sbW = T.sp.scrollbarW
    local over = total > vh
    local rw = w - T.px(2) - (over and sbW or 0)
    local sc = math.max(0, math.min(self.scrolls[key] or 0, math.max(0, total - vh)))
    self.scrolls[key] = sc
    self._boxes[key] = { x = x, y = vy, w = w, h = vh, step = (rows[1] and rows[1].h) or T.px(30) }
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local gp = MM.gamepad()
    local mx, my = getMouseX() - ax, getMouseY() - ay
    local clip = { y = vy, h = vh }
    -- (each list its own row of stops, in the order the page draws them: the controller starts on the first list)
    self._listN = (self._listN or 0) + 1
    local order = 20 + self._listN
    self:setStencilRect(x + T.px(1), vy, w - T.px(2), vh)
    local ry = vy - sc
    for i, r in ipairs(rows) do
        -- (a row a page keeps from one frame to the next keeps its two names with it)
        if r._key ~= key or r._i ~= i or r._kind ~= self.kind then
            r._key, r._i, r._kind = key, i, self.kind
            r._id = key .. ":" .. i
            r._hit = self.kind .. ":" .. r._id
        end
        local id = r._id
        if r.fn or r.stop then
            -- (ry: the row's place in the whole list, for the controller's scroll to follow it)
            self._specs[#self._specs + 1] = { id = id, x = x + T.px(1), y = ry, w = rw, h = r.h, fn = r.fn, help = r.help,
                listId = key, clip = clip, scrollKey = key, ry = ry - vy + sc, rh = r.h, boxH = vh, row = order, col = i, sel = r.sel }
        end
        if ry + r.h > vy and ry < vy + vh then
            local focused = gp and self.focusId == id
            local hot = (not gp) and r.fn ~= nil and not MM.ctx.open and mx >= x and mx < x + rw
                and my >= math.max(ry, vy) and my < math.min(ry + r.h, vy + vh)
            local onFocus = MM.rowLook(self, x + T.px(1), ry, rw, r.h, r.sel, hot, focused, self)
            drawRow(self, r, x + T.px(1), ry, rw, r.h, onFocus)
            if r.fn then
                local cy = math.max(ry, vy)
                self._hits[#self._hits + 1] = { id = r._hit, x = ax + x, y = ay + cy, w = rw, h = math.min(ry + r.h, vy + vh) - cy, fn = r.fn }
            end
        end
        ry = ry + r.h
    end
    self:clearStencilRect()
    if over then
        MM.scrollBar(self, self.kind .. ":" .. key .. ":bar", x + w - T.px(1) - sbW, vy, sbW, vh, sc, total,
            function(v) self.scrolls[key] = v end, { step = self._boxes[key].step })
    end
end

-- the list the controller is in scrolls to keep its stop in sight
function ZeD_TIYLScreen:follow()
    for _, s in ipairs(self._specs) do
        if s.id == self.focusId and s.scrollKey then
            local sc = self.scrolls[s.scrollKey] or 0
            if s.ry < sc then sc = s.ry
            elseif s.ry + s.rh > sc + s.boxH then sc = s.ry + s.rh - s.boxH end
            self.scrolls[s.scrollKey] = sc
            return
        end
    end
end

-- ---------------------------------------------------------------------------
-- THE CONTROLLER AND THE KEYS (MM.joyDown / MM.joyDir / MM.keyRelease hand them in)
-- ---------------------------------------------------------------------------
function ZeD_TIYLScreen:joyDir(dir)
    if self.dirFirst and self:dirFirst(dir) then return end
    ZeD_MMWindow.joyDir(self, dir)
    self._edge = nil   -- (the page fills the screen: there is no desk past its edge to step onto)
    self:follow()
end
function ZeD_TIYLScreen:joyA() ZeD_MMWindow.joyA(self) end
function ZeD_TIYLScreen:joyB() self:back() end
function ZeD_TIYLScreen:keyEscape() self:back(); return true end
function ZeD_TIYLScreen:keyOther(key)
    if key == Keyboard.KEY_RETURN and self.enter then self:enter(); return true end
    return false
end
function ZeD_TIYLScreen:close() self:back() end
function ZeD_TIYLScreen:back() end

-- the wheel over one of the page's lists scrolls it
function ZeD_TIYLScreen:wheel(del)
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    for key, b in pairs(self._boxes) do
        if mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h then
            self.scrolls[key] = (self.scrolls[key] or 0) + del * b.step * 2
            return true
        end
    end
    return false
end
function ZeD_TIYLScreen:onMouseWheel(del) return MM.wheel(del) end
function ZeD_TIYLScreen:onMouseDown(x, y) return true end

function ZeD_TIYLScreen:getFooterPrompts()
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) } }
end

--- Every frame starts empty: the stops, the hit boxes and the lists are laid again as the page draws.
function ZeD_TIYLScreen:beginFrame()
    self._specs, self._hits, self._boxes = {}, {}, {}
    self._listN = 0
    if ZeD.Surface and ZeD.Surface.beginFrame then ZeD.Surface.beginFrame(self) end
    return self:place()
end

--- The page's last draw: the controller's mark over everything (ZeD.Focus, the window's overlay pass).
--- (QA's F7, Dec 24 2026: the hand on nothing yet starts on the page's first stop, as in ZeD's own windows)
function ZeD_TIYLScreen:endFrame()
    if (self.focusId == nil or self._handWaits) and MM.gamepad() then MM.ui.landHand(self) end
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(self, self) end
end
