-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuMemoriam.lua
-- ============================================================================
-- IN MEMORIAM ON THE DESK (punch list 278). Client; an organism (a window on the desk, the "memoriam" view)
-- and the desktop's gravestone icon (the left column, after Mail; the ZeD menu lists it with the apps).
--
-- The window lists every character who died, from ZeD_InMemoriam.lua's file (kept outside the saves, so a
-- deleted save's dead are still here), newest first: the name, "Profession | N days | N killed" under it and
-- the date they died at the right. A Find field on top keeps the rows whose name or profession holds its
-- words. The band: "N remembered", Delete (asks first in the band, the Delete answer in the danger color,
-- the controller on Cancel) and Open (the default). With no one yet, one plain line says so.
-- Open shows that character's report in the same window (ZeD_InMemoriamView.lua's IM.drawReport, the whole
-- report scrolling as one piece), its band "N of M remembered", Copy and Close (the default); Close, B and
-- Escape go back to the list. Return opens / closes; the arrow keys walk the list or scroll the report.
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuNotes"
require "ZeD/ZeD_MainMenuMail"
require "ZeD/ZeD_InMemoriam"
require "ZeD/ZeD_InMemoriamView"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui
local IM = ZeD.InMemoriam

local ROW_H, FIND_H, STEP = 40, 34, 40     -- design units
local function tr(k, ...) return ZeD.tr(k, ...) end

--- Show the In Memoriam window; with id, that character's report.
function MM.openMemoriam(id)
    MM.ctx.open = nil
    MM._memWant = id
    MM.showView("memoriam")
end

-- the desktop's icon (media/textures/ZeD/mainmenu/icons/memoriam.png) and the ZeD menu's item
local MEM_ITEM = { id = "memoriam", menu = "UI_ZeD_Mem_Title", open = function() MM.openMemoriam() end }
MEM_ITEM.labelFn = function() return tr("UI_ZeD_Mem_Title") end
MM.leftApps = MM.leftApps or {}
do
    local have = false
    for _, a in ipairs(MM.leftApps) do if a.id == "memoriam" then have = true end end
    if not have then MM.leftApps[#MM.leftApps + 1] = MEM_ITEM end
end

ZeD_MMMemoriam = ZeD_MMWindow:derive("ZeD_MMMemoriam")

function ZeD_MMMemoriam:new()
    local o = ZeD_MMWindow.new(self, "memoriam")
    o.noResetControl = true
    o.sel = nil              -- the picked report's id
    o.open = nil             -- the report shown (its id), nil: the list
    o.scroll = 0             -- the list's scroll
    o.rscroll = 0            -- the report's
    o.confirm = false        -- false | "delete"
    return o
end

function ZeD_MMMemoriam:createChildren()
    ZeD_Window.createChildren(self)
    self.find = UI.newEntry(self)
    self.find.onTextChange = function() self.scroll = 0; self:keepSel() end
    -- (a focused field takes Return itself: it lets go of the keys, and the same Return is not an Open)
    self.find.onCommandEntered = function() self._enterAt = MM.now(); self.find:unfocus() end
end

-- the reports the Find field lets through, newest first
function ZeD_MMMemoriam:rows()
    local q = string.lower(tostring(self.find and self.find:getInternalText() or ""))
    local out = {}
    for _, r in ipairs(IM.list()) do
        local hay = string.lower(tostring(r.name or "") .. " " .. tostring(r.prof or ""))
        if q == "" or string.find(hay, q, 1, true) then out[#out + 1] = r end
    end
    return out
end

-- the pick stays on a row that shows, else the first
function ZeD_MMMemoriam:keepSel()
    local rows = self:rows()
    for _, r in ipairs(rows) do if r.id == self.sel then return end end
    self.sel = rows[1] and rows[1].id or nil
end

function ZeD_MMMemoriam:onShow()
    IM.reset()                                  -- (read again: a death in game since the last look)
    self.confirm = false
    if self.find then self.find:setText("") end
    local want = MM._memWant
    MM._memWant = nil
    self.open = nil
    if want and IM.get(want) then self.sel = want; self:showReport(want) else self:keepSel() end
    -- (nobody remembered yet: on nothing, and the hand starts on Find, MM.ui.landHand; "close" is a stop only an open
    -- report has, so nothing was marked. QA's F7, its second read, Dec 24 2026)
    if not self.open then self.focusId = self.sel and ("row:" .. self.sel) or nil end
end

function ZeD_MMMemoriam:showReport(id)
    if not IM.get(id) then return end
    if self.find:isFocused() then self.find:unfocus() end
    self.open, self.rscroll, self._copiedAt = id, 0, nil
    self.focusId = "close"
end

function ZeD_MMMemoriam:openSel()
    if not (self.sel and IM.get(self.sel)) then return end
    MM.clickSound()
    self:showReport(self.sel)
end

function ZeD_MMMemoriam:backToList()
    MM.clickSound()
    self.open = nil
    self.focusId = self.sel and ("row:" .. self.sel) or nil
end

function ZeD_MMMemoriam:delete()
    -- (the next report is the one now in its place, else the last: far down a long list the first row was out of sight,
    -- and nothing was marked. Dec 24 2026)
    local at = 1
    for i, r in ipairs(self:rows()) do if r.id == self._dTarget then at = i end end
    if self._dTarget then IM.remove(self._dTarget) end   -- (QA's F10: never a report picked since, as Load game)
    local rows = self:rows()
    local after = rows[math.min(at, #rows)]
    self.sel = after and after.id or nil
    self._backFocus = nil                      -- (deleted: on to the next report's row)
    self:setConfirm(false)
    self:followFocus()
end

function ZeD_MMMemoriam:setConfirm(mode)
    if self.confirm == mode then return end
    -- (Dec 24 2026, QA's note: B or Cancel goes back to the stop the question was asked from, as in the other windows)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    -- (QA's F10, Dec 24 2026: the report the question opened on is kept: words typed in Find under it can move the pick)
    if mode then self._dTarget = self.sel end
    if mode then
        if self.find:isFocused() then self.find:unfocus() end
        self.focusId = "confirm:no"            -- (a question that loses something lands on Cancel)
    else
        self.focusId = self._backFocus or (self.sel and ("row:" .. self.sel)) or nil
        self._backFocus = nil
    end
end

function ZeD_MMMemoriam:close()
    if self.confirm then self:setConfirm(false); return end
    if self.open then self:backToList(); return end
    MM.clickSound()
    MM.showView("desktop")
end
function ZeD_MMMemoriam:back() self:close() end

function ZeD_MMMemoriam:place()
    local T, L = ZeD.T, MM.layout()
    local barH, gap = T.px(U.BAR_H), T.px(12)
    local w = math.min(T.px(self.open and 760 or 600), L.tw - T.px(40))
    local h = L.th - barH - gap * 2
    local x = L.tx + math.floor((L.tw - w) / 2)
    local y = L.ty + barH + gap
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    return w, h
end

-- the list: the Find row, then the rows in a box
function ZeD_MMMemoriam:drawList(x, y, w, h)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    UI.insetBox(self, x, y, w, h)
    local fH = T.px(FIND_H)
    ZeD.Surface.fill(self, x + T.px(1), y + T.px(1), w - 2 * T.px(1), fH - T.px(1), "surf2")
    ZeD.Atoms.drawDividerH(self, x, y + fH, w, true)
    local f2, f3, c = T.fontF2, T.fontF3, T.text
    local label = tr("UI_ZeD_Saves_Find")
    self:drawText(label, x + T.px(8), y + math.floor((fH - MM.fontH(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
    local ex = x + T.px(8) + MM.textW(f2, label) + T.px(8)
    local eh = T.px(24)
    UI.styleEntry(self.find, ex, y + math.floor((fH - eh) / 2), x + w - T.px(8) - ex, eh)
    if not self.find:isVisible() then self.find:setVisible(true) end
    self._hits[#self._hits + 1] = { id = "memoriam:find", x = ax + self.find.x, y = ay + self.find.y, w = self.find.width, h = self.find.height,
                                    fn = function() if not self.confirm then self.find:focus() end end }
    UI.fieldStop(self, self.find, "find", self.find.x, self.find.y, self.find.width, self.find.height, 1)
    -- the rows
    local vy, vh = y + fH + T.px(1), h - fH - T.px(2)
    self._list = { x = x, y = vy, w = w, h = vh }
    local rows = self:rows()
    local rh = T.px(ROW_H)
    self.scroll = math.max(0, math.min(self.scroll, math.max(0, #rows * rh - vh)))
    if #rows == 0 then
        local none = (IM.count() == 0) and tr("UI_ZeD_Mem_NoOne") or tr("UI_ZeD_Mem_NoMatch")
        ZeD.Molecules.drawEmptyLine(self, x + T.px(8), vy + T.px(8), w - T.px(16), none)
    end
    local gp = MM.gamepad()
    self:setStencilRect(x + T.px(1), vy, w - T.px(2), vh)
    for i, r in ipairs(rows) do
        local ry = vy + (i - 1) * rh - self.scroll
        local id = "row:" .. r.id
        local isSel = r.id == self.sel
        if ry + rh > vy and ry < vy + vh then
            local hid = "memoriam:" .. id
            local onF = MM.rowLook(self, x + T.px(1), ry, w - T.px(2), rh, isSel, (not gp) and MM.ctx.hot == hid, gp and self.focusId == id, self)
            self:drawRect(x + T.px(1), ry + rh - T.px(1), w - T.px(2), T.px(1), T.border.a, T.border.r, T.border.g, T.border.b)
            local tc = onF and T.textOnFocus or T.text
            local dc = onF and T.textOnFocus or T.textDim
            local date = IM.dateText(r.dy, r.dm, r.dd) or ""
            local dw = MM.textW(f3, date)
            local ty = ry + math.floor((rh - MM.fontH(f2) - MM.fontH(f3)) / 2)
            self:drawText(date, x + w - T.px(10) - dw, ty, dc.r, dc.g, dc.b, dc.a or 1, f3)
            local room = w - T.px(30) - dw
            self:drawText(ZeD.Atoms.truncateText(tostring(r.name or ""), f2, room), x + T.px(10), ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
            self:drawText(ZeD.Atoms.truncateText(IM.rowLine(r), f3, room), x + T.px(10), ty + MM.fontH(f2), dc.r, dc.g, dc.b, dc.a or 1, f3)
            local vy0, vy1 = math.max(ry, vy), math.min(ry + rh, vy + vh)
            local rid = r.id
            self._hits[#self._hits + 1] = { id = hid, x = ax + x, y = ay + vy0, w = w, h = vy1 - vy0, fn = function()
                if self.confirm then return end
                -- (a second click on the picked row within 450 ms opens it, as on the desktop)
                local now = MM.now()
                if self.sel == rid and self._lastAt and now - self._lastAt < 450 then self:openSel(); return end
                self.sel, self._lastAt, self.focusId = rid, now, id
                MM.hoverSound()
            end }
        end
        local rid = r.id
        self._specs[#self._specs + 1] = { id = id, listRow = true, listId = "memoriam", clip = self._list, row = 10 + i, col = 1,
                                          x = x, y = ry, w = w, h = rh, chosen = isSel,
                                          fn = function()
                                              if self.confirm then return end
                                              if self.sel == rid then self:openSel() else self.sel = rid; MM.hoverSound() end
                                          end }
    end
    self:clearStencilRect()
end

-- the report, scrolled as one piece in a box
function ZeD_MMMemoriam:drawOpen(x, y, w, h, r)
    local T = ZeD.T
    UI.insetBox(self, x, y, w, h)
    local pad = T.px(14)
    local total = IM.reportHeight(w - pad * 2, r) + pad * 2
    self._report = { x = x, y = y, w = w, h = h, max = math.max(0, total - h) }
    self.rscroll = math.max(0, math.min(self.rscroll, self._report.max))
    self:setStencilRect(x + T.px(1), y + T.px(1), w - T.px(2), h - T.px(2))
    IM.drawReport(self, x + pad, y + pad - self.rscroll, w - pad * 2, r)
    self:clearStencilRect()
    if self._report.max > 0 then
        local d = T.textDim
        local th = math.max(T.px(20), math.floor(h * h / math.max(1, total)))
        local ty = y + math.floor((h - th) * self.rscroll / self._report.max)
        self:drawRect(x + w - T.px(6), ty, T.px(4), th, 0.6, d.r, d.g, d.b)
    end
end

function ZeD_MMMemoriam:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    local w, h = self:place()
    local r = self.open and IM.get(self.open) or nil
    if self.open and not r then self.open = nil end
    self.title = tr("UI_ZeD_Mem_Title")
    self.titleStats = {}
    ZeD_Window.prerender(self)
    ZeD.Help.set(self, tr("UI_ZeD_Mem_Help"))
    local tb, pad = T.titleBarH, T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bx, by, bw, bh = pad, tb + pad, w - pad * 2, stripY - tb - pad * 2
    local row = 1000
    if r then
        if self.find:isVisible() then self.find:setVisible(false) end
        self:drawOpen(bx, by, bw, bh, r)
        UI.stripSpecs(self, stripY, w, row, {},
            { { "copy", tr("UI_ZeD_Msg_CopyOne"), function() if IM.copy(r) then self._copiedAt = getTimestampMs() end end, "default", false, tr("UI_ZeD_Mem_HelpCopy") },
              { "close", getText("UI_btn_close"), function() self:backToList() end, "primary" } },
            IM.ofLine(r), true)
        return
    end
    self:drawList(bx, by, bw, bh)
    local sel = self.sel and IM.get(self.sel)
    if self.confirm == "delete" then
        sel = self._dTarget and IM.get(self._dTarget)
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_delete"), function() self:delete() end, "danger", false, tr("UI_ZeD_Mem_HelpDelete") } },
            tr("UI_ZeD_Mem_AskDelete", sel and sel.name or ""))
    else
        UI.stripSpecs(self, stripY, w, row, {},
            { { "delete", getText("UI_btn_delete"), function() self:setConfirm("delete") end, "default", sel == nil, tr("UI_ZeD_Mem_HelpDelete") },
              { "open", tr("UI_ZeD_Open"), function() self:openSel() end, "primary", sel == nil, tr("UI_ZeD_Mem_HelpOpen") } },
            tr("UI_ZeD_Mem_Remembered", IM.count()), true)
    end
end

function ZeD_MMMemoriam:render()
    UI.drawStripAndButtons(self)
    -- the done check beside Copy, for a moment after a copy (a plain "done" is a small green check, no words)
    if self.open and self._copiedAt and getTimestampMs() - self._copiedAt < IM.CHECK_MS then
        for _, s in ipairs(self._specs) do
            if s.id == "copy" and s.x then
                local k = math.max(1, ZeD.T.px(2))
                IM.drawCheck(self, s.x - k * 7 - ZeD.T.px(6), s.y + math.floor((s.h - k * 7) / 2), k)
            end
        end
    end
    ZeD_Window.render(self)
end

-- the controller: Up and Down scroll an open report; everything else as every desk window
function ZeD_MMMemoriam:joyDir(dir)
    if self.open and (dir == "up" or dir == "down") and not self.confirm then
        self.rscroll = self.rscroll + (dir == "up" and -1 or 1) * ZeD.T.px(STEP)
        return
    end
    ZeD_MMWindow.joyDir(self, dir)
    self:followFocus()
end

-- the list follows the controller's row: it is the picked one, scrolled into sight
function ZeD_MMMemoriam:followFocus()
    local f = self.focusId or ""
    if f:sub(1, 4) == "row:" then
        self.sel = f:sub(5)
        local rows, rh, L = self:rows(), ZeD.T.px(ROW_H), self._list
        for i, r in ipairs(rows) do
            if r.id == self.sel and L then
                local top = (i - 1) * rh
                if top < self.scroll then self.scroll = top
                elseif top + rh > self.scroll + L.h then self.scroll = top + rh - L.h end
            end
        end
    end
end

function ZeD_MMMemoriam:joyB() self:close() end
function ZeD_MMMemoriam:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    if self.open then
        return { { glyph = "D-PAD", label = tr("UI_ZeD_CMap_Scroll") }, { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") },
                 { glyph = "B", label = tr("UI_ZeD_Close") } }
    end
    return { { glyph = "A", label = tr("UI_ZeD_Open") }, { glyph = "B", label = tr("UI_ZeD_Close") } }
end
function ZeD_MMMemoriam:keyEscape()
    if self.find:isFocused() then self.find:unfocus(); return true end
    self:close()
    return true
end
function ZeD_MMMemoriam:keyOther(key)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.find:isFocused() then return false end
    if self.confirm == "delete" then return key == Keyboard.KEY_RETURN end   -- (Dec 22 2026: as Load game, Delete is only the band's button)
    if self.open then
        if key == Keyboard.KEY_RETURN then self:backToList(); return true end
        if key == Keyboard.KEY_UP or key == Keyboard.KEY_DOWN then self:joyDir(key == Keyboard.KEY_UP and "up" or "down"); return true end
        return false
    end
    if key == Keyboard.KEY_RETURN then self:openSel(); return true end
    if key == Keyboard.KEY_DELETE and self.sel then self:setConfirm("delete"); return true end
    if key == Keyboard.KEY_UP or key == Keyboard.KEY_DOWN then
        local rows = self:rows()
        local at = 0
        for i, r in ipairs(rows) do if r.id == self.sel then at = i end end
        local n = math.max(1, math.min(#rows, at + (key == Keyboard.KEY_UP and -1 or 1)))
        if rows[n] then
            self.sel = rows[n].id
            self.focusId = "row:" .. self.sel
            self:followFocus()
            MM.hoverSound()
        end
        return true
    end
    return false
end

function ZeD_MMMemoriam:wheel(del)
    local T = ZeD.T
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local r = self.open and self._report or self._list
    if not r or mx < r.x or my < r.y or mx > r.x + r.w or my > r.y + r.h then return false end
    if self.open then self.rscroll = self.rscroll + del * T.px(STEP) else self.scroll = self.scroll + del * T.px(ROW_H) end
    return true
end
function ZeD_MMMemoriam:onMouseWheel(del) return MM.wheel(del) end
-- the wheel scrolls the list or the report while In Memoriam is up. Keep the base MM.wheel once, so a Lua
-- reload never wraps the wrapper.
local _wheel = MM._memWheelBase or MM.wheel
MM._memWheelBase = _wheel
function MM.wheel(del)
    if MM.view == "memoriam" and MM.root and MM.root.memoriamWin then return MM.root.memoriamWin:wheel(del) end
    return _wheel(del)
end

-- on the desk as the "memoriam" view (its gravestone icon and the ZeD menu reach it through MM.openMemoriam)
MM.addView("memoriam", "memoriamWin", function() return ZeD_MMMemoriam:new() end)
