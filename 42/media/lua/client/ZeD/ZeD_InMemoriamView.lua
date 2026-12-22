-- ZeD-UI/42/media/lua/client/ZeD/ZeD_InMemoriamView.lua
-- ============================================================================
-- IN MEMORIAM, DRAWN (punch list 278). Client; a molecule (the report) and an organism (the window in game).
--
-- IM.drawReport draws one report (ZeD_InMemoriam.lua) on any panel: the obituary on the left (a small
-- "IN MEMORIAM", the name, the dates line, the paragraphs) and the Life Facts label on the right, stacked one
-- over the other when the width is short. The label is the item card's Nutrition Facts label (Molecules'
-- drawFactsTitle and drawFactsRow) inside a 2u frame, with the label's heavy rules. Both the desk's window
-- (ZeD_MainMenuMemoriam.lua) and the window here use it; the whole report scrolls as one piece.
--
-- ZeD_InMemoriamWin, the window over the death screen (its "Pay your respects" button, Overrides/PostDeath.lua):
-- title "In Memoriam", the report, the band: "N of M remembered" at the left, Copy and Close (the default) at
-- the right. Copy puts IM.plainText on the clipboard and shows a small green check beside the button.
-- Escape, Return and the close box close it; the wheel scrolls. Controller: B closes, A presses the button
-- with the focus (Close at first), Left and Right move between Copy and Close, Up and Down scroll. Closing
-- hands the controller back to whatever had it (the death screen) and runs the caller's onClose.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Organisms"
require "ZeD/ZeD_InMemoriam"

ZeD = ZeD or {}
local IM = ZeD.InMemoriam
ZeD.InMemoriamWin = ZeD.InMemoriamWin or {}
local IMW = ZeD.InMemoriamWin

local function px(n) return ZeD.T.px(n) end
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function tw(f, s) return ZeD.TM:MeasureStringX(f, s) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end

-- sizes in design units
local U = { FACTS_W = 280, GAP = 18, TWO_COL = 560, FRAME = 2, FPAD = 8, PARA_GAP = 8, LINE_GAP = 3 }

-- a panel that draws nothing: the label is laid out on it to learn its height
local NULL = {}
function NULL:drawText() end
function NULL:drawRect() end
function NULL:drawRectBorder() end
function NULL:drawTextureScaled() end
function NULL:drawTextureScaledAspect() end

-- ---------------------------------------------------------------------------
-- THE LIFE FACTS LABEL
-- ---------------------------------------------------------------------------
-- the label's rows inside its frame, from (x, y), w wide; returns the height drawn
local function drawFactsRows(p, x, y, w, rows)
    local T, M, A = ZeD.T, ZeD.Molecules, ZeD.Atoms
    local c = T.text
    local cy = y
    for _, row in ipairs(rows) do
        if row.k == "title" then
            cy = cy + M.drawFactsTitle(p, x, cy, w, row.label, false)
        elseif row.k == "serving" then
            local s = T.textSec or T.textDim
            p:drawText(A.truncateText(row.label, T.fontF2, w), x, cy, s.r, s.g, s.b, s.a or 1, T.fontF2)
            cy = cy + fh(T.fontF2) + px(2)
        elseif row.k == "thick" or row.k == "mid" then
            -- (the label's heavy rules: the thick one under the serving line and at the foot, the middle one under the days)
            local t = T.line(row.k == "thick" and 6 or 3)
            cy = cy + px(2)
            p:drawRect(x, cy, w, t, c.a or 1, c.r, c.g, c.b)
            cy = cy + t + px(2)
        elseif row.k == "rule" then
            cy = cy + px(2)
            p:drawRect(x, cy, w, T.line(1), c.a or 1, c.r, c.g, c.b)
            cy = cy + T.line(1) + px(2)
        elseif row.k == "row" or row.k == "sub" then
            cy = cy + M.drawFactsRow(p, x, cy, w, row.label, row.value or "", nil, row.k == "sub", false)
        elseif row.k == "foot" then
            local s = T.textDim
            for _, l in ipairs(A.wrapText(row.label, T.fontF5 or T.fontF3, w)) do
                p:drawText(l, x, cy, s.r, s.g, s.b, s.a or 1, T.fontF5 or T.fontF3)
                cy = cy + fh(T.fontF5 or T.fontF3)
            end
        end
    end
    return cy - y
end

--- The Life Facts label at (x, y), w wide, framed; returns its height. p = nil only measures.
function IM.drawFacts(p, x, y, w, r, rows)
    local T = ZeD.T
    rows = rows or IM.facts(r)
    local fr, pad = T.line(U.FRAME), px(U.FPAD)
    local inner = drawFactsRows(NULL, x + fr + pad, y + fr + pad, w - (fr + pad) * 2, rows)
    local h = inner + (fr + pad) * 2
    if p then
        local c = T.text
        p:drawRect(x, y, w, fr, c.a or 1, c.r, c.g, c.b)
        p:drawRect(x, y + h - fr, w, fr, c.a or 1, c.r, c.g, c.b)
        p:drawRect(x, y + fr, fr, h - fr * 2, c.a or 1, c.r, c.g, c.b)
        p:drawRect(x + w - fr, y + fr, fr, h - fr * 2, c.a or 1, c.r, c.g, c.b)
        drawFactsRows(p, x + fr + pad, y + fr + pad, w - (fr + pad) * 2, rows)
    end
    return h
end

-- ---------------------------------------------------------------------------
-- THE OBITUARY
-- ---------------------------------------------------------------------------
local function drawObituary(p, x, y, w, r)
    local T, A = ZeD.T, ZeD.Atoms
    local cy = y
    local d, c = T.textDim, T.text
    local head = ZeD.upper and ZeD.upper(ZeD.tr("UI_ZeD_Mem_Title")) or ZeD.tr("UI_ZeD_Mem_Title")
    if p then p:drawText(A.truncateText(head, T.fontF1, w), x, cy, d.r, d.g, d.b, d.a or 1, T.fontF1) end
    cy = cy + fh(T.fontF1) + px(4)
    local hc = T.textHead or T.text
    for _, l in ipairs(A.wrapText(tostring(r.name or ""), T.fontF4, w)) do
        if p then p:drawText(l, x, cy, hc.r, hc.g, hc.b, hc.a or 1, T.fontF4) end
        cy = cy + fh(T.fontF4)
    end
    local dl = IM.datesLine(r)
    if dl ~= "" then
        cy = cy + px(2)
        for _, l in ipairs(A.wrapText(dl, T.fontF3, w)) do
            if p then p:drawText(l, x, cy, d.r, d.g, d.b, d.a or 1, T.fontF3) end
            cy = cy + fh(T.fontF3)
        end
    end
    cy = cy + px(12)
    local lh = fh(T.fontF2) + px(U.LINE_GAP)
    for i, para in ipairs(IM.obituary(r)) do
        if i > 1 then cy = cy + px(U.PARA_GAP) end
        for _, l in ipairs(A.wrapText(para, T.fontF2, w)) do
            if p then p:drawText(l, x, cy, c.r, c.g, c.b, c.a or 1, T.fontF2) end
            cy = cy + lh
        end
    end
    return cy - y
end

--- The report's height at width w, kept until the width, the scale, the text size, the language or the report
--- changes. Only this height is kept, for the scroll: the draw lays the report out again each frame it shows.
local _meas = { key = nil, h = 0 }
function IM.reportHeight(w, r)
    local T = ZeD.T
    local key = tostring(r and r.id) .. ":" .. tostring(w) .. ":" .. tostring(T.scale) .. ":" .. tostring(T.fontF2)
        .. ":" .. tostring(ZeD.currentSize) .. ":" .. tostring(ZeD.tr("UI_ZeD_Mem_LifeFacts"))
    if _meas.key ~= key then _meas.key, _meas.h = key, IM.drawReport(nil, 0, 0, w, r) end
    return _meas.h
end

--- One report at (x, y), w wide: the obituary and the Life Facts beside it (or under it when w is short).
--- Returns its height. p = nil only measures. (The caller clips and scrolls: y is already moved by the scroll.)
function IM.drawReport(p, x, y, w, r)
    if not r then return 0 end
    local T = ZeD.T
    local gap = px(U.GAP)
    local rows = IM.facts(r)
    if w >= px(U.TWO_COL) then
        local fw = math.min(px(U.FACTS_W), math.floor(w * 0.45))
        local ow = w - fw - gap
        local oh = drawObituary(p, x, y, ow, r)
        local fh2 = IM.drawFacts(p, x + ow + gap, y, fw, r, rows)
        return math.max(oh, fh2)
    end
    local oh = drawObituary(p, x, y, w, r)
    local fw = math.min(w, px(U.FACTS_W + 40))
    local fy = y + oh + gap
    local fh2 = IM.drawFacts(p, x, fy, fw, r, rows)
    return oh + gap + fh2
end

-- ---------------------------------------------------------------------------
-- THE CHECK: a plain "done" is a small green check, no words (Bubbles' 7 x 7 mark)
-- ---------------------------------------------------------------------------
local CHECK = { "......#", ".....##", "#...##.", "##.##..", ".###...", "..#....", "......." }
IM.CHECK_MS = 1500

--- The check, k screen px a dot, its top left at (x, y).
function IM.drawCheck(p, x, y, k)
    local c = ZeD.T.positive or ZeD.T.text
    for j = 1, #CHECK do
        local row = CHECK[j]
        for i = 1, #row do
            if string.sub(row, i, i) == "#" then p:drawRect(x + (i - 1) * k, y + (j - 1) * k, k, k, 1, c.r, c.g, c.b) end
        end
    end
end

--- Puts the report on the clipboard as plain text; true when it went.
function IM.copy(r)
    if not r then return false end
    local ok = pcall(function() Clipboard.setClipboard(IM.plainText(r)) end)
    return ok
end

--- "1 of 3 remembered", or nil when the report is not among those kept.
function IM.ofLine(r)
    local i = r and IM.indexOf(r.id)
    if not i then return nil end
    return ZeD.tr("UI_ZeD_Mem_OfRemembered", i, IM.count())
end

-- ============================================================================
-- THE WINDOW IN GAME
-- ============================================================================
ZeD_InMemoriamWin = ZeD_Window:derive("ZeD_InMemoriamWin")

local W_U, MAX_H = 760, 0.82            -- design units; the tallest it gets, as a share of the screen
local STEP_U = 40                       -- one D-pad press or wheel notch of scroll

function ZeD_InMemoriamWin:new(rep, playerNum)
    local o = ZeD_Window.new(self, 0, 0, 100, 100, "")
    o.rep = rep
    o.resizable = false
    o.pin = false
    o.anchorLeft, o.anchorRight, o.anchorTop, o.anchorBottom = true, false, true, false
    o.moveWithMouse = false
    o.playerNum = playerNum or 0
    o.scroll = 0
    o.focus = 2                         -- the band's buttons: 1 Copy, 2 Close (the default)
    o:setWantKeyEvents(true)
    return o
end

function ZeD_InMemoriamWin:createChildren()
    ZeD_Window.createChildren(self)
    self.minimumWidth, self.minimumHeight = 0, 0
end

-- always solid: a page to read, whatever See-through says
function ZeD_InMemoriamWin:_surfaceAlpha(T)
    local base = (T.surf1 and T.surf1.a) or 1
    if base >= 0.999 then return nil end
    return 1
end

function ZeD_InMemoriamWin:layout()
    local T = ZeD.T
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local w = math.min(px(W_U), sw - px(20))
    local pad = px(14)
    local tb = self:titleBarHeight()
    local fixed = tb + ZeD.Molecules.bandH() + self:footerHeight()
    local total = IM.reportHeight(w - pad * 2, self.rep) + pad * 2
    local viewH = math.max(px(80), math.min(total, math.floor(sh * MAX_H) - fixed))
    self._view = { y = tb, h = viewH, total = total, pad = pad }
    self._maxScroll = math.max(0, total - viewH)
    self.scroll = math.max(0, math.min(self.scroll, self._maxScroll))
    local h = fixed + viewH
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h); self._placed = false end
    -- (centered on the screen, again whenever its size changes; a move by the title bar keeps until then)
    if not self._placed then
        self._placed = true
        self:setX(math.floor((sw - w) / 2)); self:setY(math.floor((sh - h) / 2))
    end
end

-- one options table for ZeD.Focus.mark, reused every frame
local _fo = {}
local function focusOpts(self) _fo.win, _fo.pad, _fo.focused = self, true, true; return _fo end

function ZeD_InMemoriamWin:prerender()
    local T = ZeD.T
    if not T or self._done then return end
    self.title = ZeD.tr("UI_ZeD_Mem_Title")
    self.minimumWidth, self.minimumHeight = 0, 0
    self:layout()
    ZeD_Window.prerender(self)
    self.minimumWidth, self.minimumHeight = 0, 0
    ZeD.Help.set(self, ZeD.tr("UI_ZeD_Mem_Help"))
    local w, v = self.width, self._view
    -- the report, clipped and scrolled as one piece
    self:setStencilRect(0, v.y, w, v.h)
    IM.drawReport(self, v.pad, v.y + v.pad - self.scroll, w - v.pad * 2, self.rep)
    self:clearStencilRect()
    if self._maxScroll > 0 then
        local d = T.textDim
        local th = math.max(px(20), math.floor(v.h * v.h / math.max(1, v.total)))
        local ty = v.y + math.floor((v.h - th) * self.scroll / self._maxScroll)
        self:drawRect(w - px(6), ty, px(4), th, 0.6, d.r, d.g, d.b)
    end
    -- the band: how many are remembered, Copy, Close (the default)
    local M = ZeD.Molecules
    local by = self.height - self:footerHeight() - M.bandH()
    local pad = self.joyfocus ~= nil
    local mouse = not pad and self:isMouseOver()
    local list = {
        { label = ZeD.tr("UI_ZeD_Msg_CopyOne"), id = "copy", help = ZeD.tr("UI_ZeD_Mem_HelpCopy"),
          hover = (not mouse) and false or nil, focus = (pad and self.focus == 1) and focusOpts(self) or nil },
        { label = ZeD.tr("UI_ZeD_Close"), id = "close", variant = "primary",
          hover = (not mouse) and false or nil, focus = (pad and self.focus == 2) and focusOpts(self) or nil },
    }
    local of = IM.ofLine(self.rep)
    local _, out = M.drawBand(self, 0, by, w, { buttons = list, status = of and { text = of } or nil, win = self })
    self._btns = out.buttons
    -- the done check, just left of Copy, for a moment after a copy
    local cb = out.buttons[1]
    if cb and self._copiedAt and getTimestampMs() - self._copiedAt < IM.CHECK_MS then
        local k = math.max(1, px(2))
        IM.drawCheck(self, cb.x - k * 7 - px(6), cb.y + math.floor((cb.h - k * 7) / 2), k)
    end
end

function ZeD_InMemoriamWin:render() ZeD_Window.render(self) end

function ZeD_InMemoriamWin:getFooterPrompts()
    if not self.joyfocus then return nil end
    local out = {}
    if (self._maxScroll or 0) > 0 then out[#out + 1] = { glyph = "D-PAD", label = ZeD.tr("UI_ZeD_CMap_Scroll") } end
    out[#out + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Prompt_Press") }
    out[#out + 1] = { glyph = "B", label = ZeD.tr("UI_ZeD_Close") }
    return out
end

function ZeD_InMemoriamWin:doCopy()
    if IM.copy(self.rep) then self._copiedAt = getTimestampMs() end
end

function ZeD_InMemoriamWin:press(i)
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    if i == 1 then self:doCopy() else self:close() end
end

--- Closes it: the controller goes back to what had it, then the caller's onClose.
function ZeD_InMemoriamWin:close()
    if self._done then return end
    self._done = true
    IMW.closedAt = getTimestampMs()
    self:setVisible(false)
    self:removeFromUIManager()
    if IMW.win == self then IMW.win = nil end
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    if jd and jd.focus == self then
        jd.focus = self.prevFocus
        updateJoypadFocus(jd)
    end
    if self.onClose then pcall(self.onClose, self) end
end

function ZeD_InMemoriamWin:scrollBy(d)
    self.scroll = math.max(0, math.min(self._maxScroll or 0, (self.scroll or 0) + d))
end

function ZeD_InMemoriamWin:update()
    ZeD_Window.update(self)
    if self._done then return end
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    self.joyfocus = (jd and jd.focus == self) and jd or (IMW.qaJoy and self or nil)
end

-- ---------------------------------------------------------------------------
-- MOUSE, KEYS AND CONTROLLER
-- ---------------------------------------------------------------------------
local function btnAt(self, x, y)
    for i, b in ipairs(self._btns or {}) do if inRect(b, x, y) then return i end end
    return nil
end

function ZeD_InMemoriamWin:onMouseDown(x, y)
    local cb = self:closeRect()
    if cb and inRect(cb, x, y) then return true end
    if y < self:titleBarHeight() then self.moving = true; return true end
    self._down = btnAt(self, x, y)
    return true
end
function ZeD_InMemoriamWin:onMouseUp(x, y)
    self.moving = false
    local d = self._down
    self._down = nil
    if d and btnAt(self, x, y) == d then self:press(d) end
    return true
end
function ZeD_InMemoriamWin:onMouseUpOutside() self.moving = false; self._down = nil; return true end
function ZeD_InMemoriamWin:onMouseMove(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
    return true
end
function ZeD_InMemoriamWin:onMouseMoveOutside(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
end
function ZeD_InMemoriamWin:onMouseWheel(del) self:scrollBy(del * px(STEP_U)); return true end

-- Escape and Return close it (Return presses Close, the default); the keys go no further
function ZeD_InMemoriamWin:isKeyConsumed(key) return key == Keyboard.KEY_ESCAPE or key == Keyboard.KEY_RETURN end
function ZeD_InMemoriamWin:onKeyPress(key)
    if key == Keyboard.KEY_ESCAPE or key == Keyboard.KEY_RETURN then
        self:close()
        pcall(function() GameKeyboard.eatKeyPress(key) end)
    end
end

function ZeD_InMemoriamWin:onGainJoypadFocus(jd) self.joyfocus = jd end
function ZeD_InMemoriamWin:onLoseJoypadFocus() self.joyfocus = nil end
function ZeD_InMemoriamWin:onJoypadDown(button)
    if button == Joypad.AButton then self:press(self.focus)
    elseif button == Joypad.BButton then self:close() end
end
local function step(self, i)
    if self.focus ~= i then self.focus = i; pcall(function() ZeD.uiSound("UISelectListItem") end) end
end
function ZeD_InMemoriamWin:onJoypadDirLeft() step(self, 1) end
function ZeD_InMemoriamWin:onJoypadDirRight() step(self, 2) end
function ZeD_InMemoriamWin:onJoypadDirUp() self:scrollBy(-px(STEP_U)) end
function ZeD_InMemoriamWin:onJoypadDirDown() self:scrollBy(px(STEP_U)) end

-- ---------------------------------------------------------------------------
-- OPENING ONE
-- ---------------------------------------------------------------------------
--- Shows a report over everything (the death screen), with the controller of player pn on it.
--- onClose(win) runs once it has closed. Returns the window.
function IMW.open(rep, pn, onClose)
    if not rep then return nil end
    if IMW.win then IMW.win:close() end
    pn = pn or 0
    local win = ZeD_InMemoriamWin:new(rep, pn)
    win.onClose = onClose
    win:initialise()
    win:instantiate()
    win:addToUIManager()
    win:setAlwaysOnTop(true)
    win:layout()
    IMW.win = win
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if jd then
        win.prevFocus = jd.focus
        setJoypadFocus(pn, win)
    end
    return win
end

--- Is the window up (the death screen's keys wait while it is, and for a moment after it closes)?
function IMW.isOpen()
    if IMW.win and not IMW.win._done then return true end
    return IMW.closedAt ~= nil and getTimestampMs() - IMW.closedAt < 300
end

-- Escape from anywhere closes it
function IMW.takeEscape()
    if IMW.win and not IMW.win._done then IMW.win:close(); return true end
    return false
end
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
ZeD.EscapeTakers.inMemoriam = IMW.takeEscape

return IMW
