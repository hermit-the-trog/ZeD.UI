-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuDescEdit.lua
-- ============================================================================
-- THE DESCRIPTION EDITOR. Client; an organism (a window on the desk, the
-- "wsdesc" view). Block-based layout controls, so a Workshop description is
-- easy to work on and comes out legible enough that people read it.
--
-- A Workshop description as blocks (ZeD_WorkshopText): add a heading, text,
-- a list, a numbered list, a picture, a quote, code, a table, a divider, a
-- link or a spoiler from the palette, or a whole section readers look for
-- (Features, Requirements, Load order, Compatibility, Known issues,
-- Changelog, Credits). The picked block is edited in place; text blocks get
-- bold / italic / underline / strike / link, which put Steam's codes at the
-- cursor (the game's text boxes have no selection to wrap). Blocks move up
-- and down and go away with their icon buttons. On the right the description
-- the way Steam's page shows it, or as Steam's codes. The band counts the
-- characters against what the game leaves of Steam's 8,000, undoes and redoes,
-- and hands the text back to the upload window (Use this description) or drops
-- it (Cancel).
--
-- The upload window (ZeD_MainMenuWorkshop.lua) opens this view with
-- MM.wsEditor = { text, title, limit, done }: Use this description (or Keep,
-- when leaving asks) calls done with the new text, and either way the editor
-- goes back to the "workshop" view, which keeps its form as it was.
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_WorkshopText"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui
local BB = ZeD.BB

-- the palette's and the preview's shares of the body's width; the cards' measures in design units
local PAL_SHARE, PREVIEW_SHARE = 0.2, 0.36
local CARD_PAD, CARD_GAP, HEAD_H = 8, 8, 28   -- (HEAD_H: a card's small buttons and 6u to the field under them, punch 351)

local function copyBlocks(bs)
    local out = {}
    for i, b in ipairs(bs) do out[i] = { kind = b.kind, text = b.text } end
    return out
end

-- ============================================================================
ZeD_MMDescEdit = ZeD_MMWindow:derive("ZeD_MMDescEdit")

function ZeD_MMDescEdit:new()
    local o = ZeD_MMWindow.new(self, "wsdesc")
    o.noResetControl = true
    o.blocks = {}
    o.sel = nil
    o.cscroll, o.pscroll = 0, 0
    o.view = "steam"        -- "steam" | "codes"
    o.undo, o.redo = {}, {}
    o.confirm = false
    return o
end

function ZeD_MMDescEdit:createChildren()
    ZeD_Window.createChildren(self)
    self.edit = UI.newEntry(self)
    self.edit:setMultipleLine(true)
    self.edit:setMaxLines(200)
    self.edit.onTextChange = function() self:typed() end
    self.edit.onEscape = function() self.edit:unfocus() end
    self.edit:setVisible(false)
end

function ZeD_MMDescEdit:onShow()
    local src = MM.wsEditor or { text = "" }
    self.src = src
    self.blocks = BB.parse(src.text or "")
    if #self.blocks == 0 then self.blocks = { { kind = "h1", text = (src.title ~= "" and src.title) or ZeD.tr("UI_ZeD_DescEdit_DefaultTitle") }, { kind = "text", text = "" } } end
    self.sel = 1
    self.cscroll, self.pscroll = 0, 0
    self.undo, self.redo = {}, {}
    self.confirm = false
    self._leaveGo, self._leaveView = nil, nil
    self.focusId = nil
    self:loadEdit()
end

-- the picked block's text into the entry
function ZeD_MMDescEdit:loadEdit()
    local b = self.blocks[self.sel or 0]
    self._loading = true
    self.edit:setText(b and b.text or "")
    self._loading = false
    self._typedSnap = false
end

function ZeD_MMDescEdit:snapshot()
    self.undo[#self.undo + 1] = { blocks = copyBlocks(self.blocks), sel = self.sel }
    if #self.undo > 100 then table.remove(self.undo, 1) end   -- (oldest goes first)
    self.redo = {}
end

function ZeD_MMDescEdit:typed()
    if self._loading then return end
    local b = self.blocks[self.sel or 0]
    if not b then return end
    if not self._typedSnap then self:snapshot(); self._typedSnap = true end   -- one undo step per block edited
    b.text = self.edit:getText()
    self._grown = true
end

function ZeD_MMDescEdit:select(i)
    if i == self.sel then return end
    self.sel = i
    self:loadEdit()
    MM.hoverSound()
end

function ZeD_MMDescEdit:restore(from, to)
    local s = table.remove(from)
    if not s then return end
    to[#to + 1] = { blocks = copyBlocks(self.blocks), sel = self.sel }
    self.blocks, self.sel = s.blocks, s.sel
    if self.sel and self.sel > #self.blocks then self.sel = #self.blocks end
    self:loadEdit()
    MM.clickSound()
end

-- a new block after the picked one
function ZeD_MMDescEdit:add(kind, text, quiet)
    if not quiet then self:snapshot() end
    local at = (self.sel or #self.blocks) + 1
    table.insert(self.blocks, at, { kind = kind, text = text or "" })
    self.sel = at
    self:loadEdit()
    self._scrollToSel = true
    if not quiet then MM.clickSound() end
end

function ZeD_MMDescEdit:addSection(s)
    self:snapshot()
    self:add("h2", BB.text(s[1]), true)
    self:add(s[2], BB.text(s[3]), true)
    MM.clickSound()
end

function ZeD_MMDescEdit:move(i, d)
    local j = i + d
    if j < 1 or j > #self.blocks then return end
    self:snapshot()
    self.blocks[i], self.blocks[j] = self.blocks[j], self.blocks[i]
    if self.sel == i then self.sel = j elseif self.sel == j then self.sel = i end
    self._scrollToSel = true
    MM.clickSound()
end

function ZeD_MMDescEdit:remove(i)
    self:snapshot()
    table.remove(self.blocks, i)
    if #self.blocks == 0 then self.sel = nil
    else self.sel = math.min(i, #self.blocks) end
    self:loadEdit()
    MM.clickSound()
end

function ZeD_MMDescEdit:setLevel(i, kind)
    local b = self.blocks[i]
    if not b or b.kind == kind then return end
    self:snapshot()
    b.kind = kind
    MM.clickSound()
end

-- Steam's codes at the cursor of the picked block, the cursor between them
function ZeD_MMDescEdit:wrapAtCursor(open, close)
    local e = self.edit
    local text = e:getText()
    local pos = 0
    pcall(function() pos = e:getCursorPos() end)
    pos = math.max(0, math.min(pos, #text))
    self:typed()
    self._loading = true
    e:setText(text:sub(1, pos) .. open .. close .. text:sub(pos + 1))
    self._loading = false
    local b = self.blocks[self.sel or 0]
    if b then b.text = e:getText() end
    UI.typeIn(e)
    pcall(function() e:setCursorPos(pos + #open) end)
    MM.clickSound()
end

-- the whole description in Steam's codes; the band counts it on every frame, so it is written again only when a block
-- came, went, moved or changed (QA's hunt c30-S4, Dec 22 2026): the blocks are compared with those it was written from
function ZeD_MMDescEdit:text()
    local k, bs = self._textKept, self.blocks
    if k and k.n == #bs then
        local same = true
        for i, b in ipairs(bs) do
            if k.kinds[i] ~= b.kind or k.texts[i] ~= b.text then same = false; break end
        end
        if same then return k.s end
    end
    k = { n = #bs, kinds = {}, texts = {}, s = BB.write(bs) }
    for i, b in ipairs(bs) do k.kinds[i], k.texts[i] = b.kind, b.text end
    self._textKept = k
    return k.s
end

function ZeD_MMDescEdit:finish(keep)
    MM.clickSound()
    self.edit:unfocus()
    self.edit:setVisible(false)
    if keep and self.src and self.src.done then self.src.done(self:text()) end
    local ws = MM.root and MM.root.workshopWin
    if ws then ws._fromEditor = true end
    -- (DK19, DK59, Nov 27 2026: left by the menu bar, an icon or the power button (askLeave), the text is answered
    -- here, then the Workshop asks its own question for its folders' unsaved edits, else the move goes on)
    -- (a move to the Workshop itself is this very step back)
    local go = self._leaveView ~= "workshop" and self._leaveGo or nil
    self._leaveGo, self._leaveView = nil, nil
    self._finishing = true
    MM.showView("workshop")
    self._finishing = nil
    if go and not (ws and MM.view == "workshop" and ws.askLeave and ws:askLeave(go)) then MM.leaveRun(go) end
end

--- The text differs from what the Workshop handed in.
function ZeD_MMDescEdit:changed()
    return self:text() ~= BB.write(BB.parse(self.src and self.src.text or ""))
end

-- Cancel, B, Escape and the close box: an open question is answered Cancel; text that changed asks first
function ZeD_MMDescEdit:back()
    if self.confirm then self.confirm = false; self._leaveGo, self._leaveView = nil, nil; self.focusId = nil; MM.clickSound(); return end
    if self:changed() then
        self.confirm = "leave"; self._leaveGo, self._leaveView = nil, nil; self.focusId = "confirm:yes"; MM.clickSound(); return
    end
    self:finish(false)
end

-- (DK19, DK59, Nov 27 2026) Left any way but Cancel (the menu bar, an icon, the power button): changed text asks
-- Back's question first (MM.leaveGuard); unchanged, the editor hands back to the Workshop when its folders hold
-- unsaved edits, so the Workshop asks its own; else the move goes through.
function ZeD_MMDescEdit:askLeave(go, view)
    if self._finishing then return false end
    if self:changed() then
        if self.confirm ~= "leave" then self.confirm = "leave"; self.focusId = "confirm:yes"; MM.clickSound() end
        self._leaveGo, self._leaveView = go, view
        return true
    end
    -- (the Workshop picked from the menu bar: back to it as Cancel goes, its form kept)
    if view == "workshop" then self:finish(false); return true end
    local ws = MM.root and MM.root.workshopWin
    if ws and ws.anyUnsaved and ws:anyUnsaved() then
        self._leaveGo, self._leaveView = go, view
        self:finish(false)
        return true
    end
    return false
end

-- ----------------------------------------------------------------------------
-- DRAWING
-- ----------------------------------------------------------------------------
function ZeD_MMDescEdit:prerender()
    local T = ZeD.T
    self._specs, self._hits = {}, {}
    -- the box's text into its block every frame (its change call comes before the key lands)
    local cur = self.blocks[self.sel or 0]
    if cur and not self._loading and self.edit:getText() ~= cur.text then self:typed() end
    local w, h = UI.placeOnTube(self)
    local t = self.src and self.src.title or ""
    self.title = (t ~= "") and ZeD.tr("UI_ZeD_DescEdit_TitleNamed", t) or ZeD.tr("UI_ZeD_DescEdit_Title")
    self.titleStats = {}
    ZeD_Window.prerender(self)
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bodyY, bodyH = tb + pad, stripY - tb - pad * 2
    local inner = w - pad * 4
    local pw = math.floor(inner * PAL_SHARE)
    local vw = math.floor(inner * PREVIEW_SHARE)
    local cw = inner - pw - vw
    self:drawPalette(pad, bodyY, pw, bodyH)
    self:drawCanvas(pad * 2 + pw, bodyY, cw, bodyH)
    self:drawPreview(pad * 3 + pw + cw, bodyY, vw, bodyH)
    self:buildStrip(stripY, stripH, w)
end

function ZeD_MMDescEdit:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

-- a column-wide button in the palette
function ZeD_MMDescEdit:palBtn(id, text, fn, x, y, w, row)
    local T = ZeD.T
    local bh = T.buttonH
    self._specs[#self._specs + 1] = { id = id, text = text, fn = fn, variant = "default", row = row, col = 1, x = x, y = y, w = w, h = bh, keepCase = true }
    return y + bh + T.px(4)
end

function ZeD_MMDescEdit:drawPalette(x, y, w, h)
    local T = ZeD.T
    UI.insetBox(self, x, y, w, h)
    local la = T.accent
    local f1 = T.fontF1
    local ix, iw = x + T.px(8), w - T.px(16)
    local cy = y + T.px(8)
    self:drawText(ZeD.tr("UI_ZeD_DescEdit_AddBlock"), ix, cy, la.r, la.g, la.b, la.a or 1, f1)
    cy = cy + MM.fontH(f1) + T.px(6)
    -- two to a row: the sections fit under them
    local half = math.floor((iw - T.px(4)) / 2)
    for i, k in ipairs(BB.KINDS) do
        local col = (i - 1) % 2
        local ny = self:palBtn("add:" .. k[1], BB.text(k[2]), function() self:add(k[1], BB.text(k[3])) end, ix + col * (half + T.px(4)), cy, half, 100 + math.floor((i - 1) / 2))
        self._specs[#self._specs].col = col + 1
        if col == 1 or i == #BB.KINDS then cy = ny end
    end
    cy = cy + T.px(8)
    self:drawText(ZeD.tr("UI_ZeD_DescEdit_AddSection"), ix, cy, la.r, la.g, la.b, la.a or 1, f1)
    cy = cy + MM.fontH(f1) + T.px(6)
    for i, s in ipairs(BB.SECTIONS) do
        if cy + T.buttonH > y + h - T.px(7) then break end   -- (the last one 6u clear of the box's edge)
        cy = self:palBtn("sec:" .. i, BB.text(s[1]), function() self:addSection(s) end, ix, cy, iw, 200 + i)
    end
end

-- a small button in a card's head: an icon button (its name is its hint), a push button with a mark's
-- letter, or a radio button (the heading level); all in the height of a row button
function ZeD_MMDescEdit:headBtn(id, x, y, opts)
    local T = ZeD.T
    local sz = T.buttonH - T.px(4)
    local w = sz
    if opts.text then
        w = MM.textW(T.fontF3, opts.text) + T.sp.buttonPadX * 2
        if opts.radio then w = ZeD.Atoms.radioSize() + T.px(5) + MM.textW(T.fontF3, opts.text) + T.px(6) end
        w = math.max(w, sz)
    end
    local b = { id = id, x = x - w, y = y, w = w, h = sz, fn = opts.fn, variant = opts.variant or "default", row = opts.row, col = opts.col,
                icon = opts.icon, text = opts.text or "", hint = opts.icon and opts.hint or nil, help = opts.hint, on = opts.on, radio = opts.radio,
                keepCase = true, disabled = opts.disabled, clipTop = self._cv.y, clipBot = self._cv.y + self._cv.h }
    self._specs[#self._specs + 1] = b
    return x - w - T.px(4)
end

-- a block's height on the canvas (its body as Steam shows it, or the entry while picked)
function ZeD_MMDescEdit:bodyH(b, i, w)
    local T = ZeD.T
    if i == self.sel then
        -- (asked twice a frame; the count of lines stays while the words, the width and the measures do)
        local ep = ZeD.Text and ZeD.Text.measureEpoch and ZeD.Text.measureEpoch() or nil
        local k = self._selLines
        local n = k and ep and k.text == b.text and k.w == w and k.ep == ep and k.n or nil
        if not n then
            n = 0
            for _, l in ipairs(BB.lines(b.text)) do n = n + math.max(1, #ZeD.Atoms.wrapText(l, T.fontF2, w - T.px(12))) end
            self._selLines = { text = b.text, w = w, ep = ep, n = n }
        end
        local lh = MM.fontH(T.fontF2) + T.px(2)
        return math.max(2, n + 1) * lh + T.px(8)
    end
    return BB.drawBlock(nil, b, 0, 0, w)
end

-- (translation keys; ZeD.tr turns one into the player's language where it draws)
local KIND_LABEL = { h1 = "UI_ZeD_DescEdit_KindHeading", h2 = "UI_ZeD_DescEdit_KindHeading", h3 = "UI_ZeD_DescEdit_KindHeading",
                     text = "UI_ZeD_DescEdit_KindText", list = "UI_ZeD_DescEdit_KindList", olist = "UI_ZeD_DescEdit_KindNumbered",
                     img = "UI_ZeD_DescEdit_KindPicture", quote = "UI_ZeD_DescEdit_KindQuote", code = "UI_ZeD_DescEdit_KindCode",
                     table = "UI_ZeD_DescEdit_KindTable", divider = "UI_ZeD_DescEdit_KindDivider", url = "UI_ZeD_DescEdit_KindLink",
                     spoiler = "UI_ZeD_DescEdit_KindSpoiler" }
-- the how-to line under a picked block of these kinds
local HOW = { list = "UI_ZeD_DescEdit_HowList", olist = "UI_ZeD_DescEdit_HowNumbered", table = "UI_ZeD_DescEdit_HowTable",
              url = "UI_ZeD_DescEdit_HowLink", img = "UI_ZeD_DescEdit_HowPicture" }
-- the kinds whose words take the inline marks (bold, italic, underline, strike, link)
local INLINE = { text = true, list = true, olist = true, quote = true, table = true, spoiler = true }

function ZeD_MMDescEdit:drawCanvas(x, y, w, h)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    UI.insetBox(self, x, y, w, h)
    self._cv = { x = x, y = y + T.px(1), w = w, h = h - T.px(2) }
    local pad = T.px(CARD_PAD)
    local cx, cw = x + T.px(8), w - T.px(16)
    local bodyW = cw - pad * 2
    local f1, f3, dim, ac = T.fontF1, T.fontF3, T.textDim, T.accent
    local gp = MM.gamepad()
    -- the cards' heights first: the picked one is kept in view
    local hs, total = {}, T.px(8)
    for i, b in ipairs(self.blocks) do
        local hh = T.px(HEAD_H) + self:bodyH(b, i, bodyW) + pad * 2
        if i == self.sel and HOW[b.kind] then hh = hh + MM.fontH(f3) + T.px(4) end
        hs[i] = hh
        total = total + hh + T.px(CARD_GAP)
    end
    -- (_grown: the words typed may reach past the canvas' foot. A field not in full view is hidden, and the pad keyboard
    -- goes with it: the card's foot is kept in view; punch 353, B7)
    if (self._scrollToSel or self._grown) and self.sel then
        local top = T.px(8)
        for i = 1, self.sel - 1 do top = top + hs[i] + T.px(CARD_GAP) end
        if self._scrollToSel and top < self.cscroll then self.cscroll = top - T.px(8)
        elseif top + hs[self.sel] > self.cscroll + h then self.cscroll = top + hs[self.sel] - h + T.px(8) end
        self._scrollToSel, self._grown = false, false
    end
    self.cscroll = math.max(0, math.min(self.cscroll, math.max(0, total - h)))
    self:setStencilRect(x + T.px(1), y + T.px(1), w - T.px(2), h - T.px(2))
    local cy = y + T.px(8) - self.cscroll
    local editShown = false
    for i, b in ipairs(self.blocks) do
        local hh = hs[i]
        local isSel = i == self.sel
        -- a card: surface 1 and a 1u frame; the picked one under the accent wash, the pointer's under T.hover,
        -- the controller's with its mark (under the words)
        local s1 = T.surf1
        self:drawRect(cx, cy, cw, hh, 1, s1.r, s1.g, s1.b)
        local cardFocus = gp and self.focusId == "card:" .. i
        MM.rowLook(self, cx, cy, cw, hh, isSel, (not gp) and MM.ctx.hot == "wsd:card:" .. i, cardFocus)
        ZeD.Atoms.frame(self, cx, cy, cw, hh, T.borderS)
        -- the head: what it is, then its buttons from the right
        local hy = cy + pad
        local lab = KIND_LABEL[b.kind] and ZeD.tr(KIND_LABEL[b.kind]) or ZeD.textCase(b.kind)
        self:drawText(lab, cx + pad, hy + math.floor((T.buttonH - T.px(4) - MM.fontH(f1)) / 2), ac.r, ac.g, ac.b, ac.a or 1, f1)
        local bx = cx + cw - pad
        local row = 1000 + i * 2
        bx = self:headBtn("del:" .. i, bx, hy, { icon = "no", hint = ZeD.tr("UI_ZeD_DescEdit_HintRemove"), fn = function() self:remove(i) end, row = row, col = 9, variant = "danger" })
        bx = self:headBtn("dn:" .. i, bx, hy, { icon = "move_down", hint = ZeD.tr("UI_ServerSettings_ButtonMoveDown"), fn = function() self:move(i, 1) end, row = row, col = 8, disabled = i == #self.blocks })
        bx = self:headBtn("up:" .. i, bx, hy, { icon = "move_up", hint = ZeD.tr("UI_ServerSettings_ButtonMoveUp"), fn = function() self:move(i, -1) end, row = row, col = 7, disabled = i == 1 })
        if isSel and (b.kind == "h1" or b.kind == "h2" or b.kind == "h3") then
            bx = bx - T.px(6)
            for lv = 3, 1, -1 do
                local k = "h" .. lv
                bx = self:headBtn("lv:" .. i .. ":" .. lv, bx, hy, { text = "H" .. lv, on = b.kind == k, radio = true, hint = ZeD.tr("UI_ZeD_DescEdit_HintLevel", lv), fn = function() self:setLevel(i, k) end, row = row, col = lv + 2 })
            end
        elseif isSel and INLINE[b.kind] then
            bx = bx - T.px(6)
            local marks = { { ZeD.tr("UI_ZeD_DescEdit_MarkLink"), "[url=https://]", "[/url]", ZeD.tr("UI_ZeD_DescEdit_HintLink") }, { ZeD.tr("UI_ZeD_DescEdit_MarkStrike"), "[strike]", "[/strike]", ZeD.tr("UI_ZeD_DescEdit_HintStrike") },
                            { ZeD.tr("UI_ZeD_DescEdit_MarkUnderline"), "[u]", "[/u]", ZeD.tr("UI_ZeD_DescEdit_HintUnderline") }, { ZeD.tr("UI_ZeD_DescEdit_MarkItalic"), "[i]", "[/i]", ZeD.tr("UI_ZeD_DescEdit_HintItalic") }, { ZeD.tr("UI_ZeD_DescEdit_MarkBold"), "[b]", "[/b]", ZeD.tr("UI_ZeD_DescEdit_HintBold") } }
            for mi, mk in ipairs(marks) do
                bx = self:headBtn("mk:" .. i .. ":" .. mi, bx, hy, { text = mk[1], hint = mk[4], fn = function() self:wrapAtCursor(mk[2], mk[3]) end, row = row, col = 7 - mi })
            end
        end
        -- the body
        local by = hy + T.px(HEAD_H)
        local bodyH = hh - (by - cy) - pad
        if isSel then
            local eh = self:bodyH(b, i, bodyW)
            local inView = by >= y + T.px(1) and by + eh <= y + h - T.px(1)
            if inView then
                UI.styleEntry(self.edit, cx + pad, by, bodyW, eh)
                editShown = true
            end
            if HOW[b.kind] then self:drawText(ZeD.tr(HOW[b.kind]), cx + pad, by + eh + T.px(4), dim.r, dim.g, dim.b, dim.a or 1, f3) end
        elseif by + bodyH > y and by < y + h then
            BB.drawBlock(self, b, cx + pad, by, bodyW)
        end
        -- the card answers a click and the controller (A types in it); a click on a card also
        -- puts the keys in its field, so typing goes straight into the block that was picked
        local cid = "card:" .. i
        self._specs[#self._specs + 1] = { id = cid, listRow = true, x = cx, y = cy, w = cw, h = T.px(HEAD_H) + pad, clipTop = self._cv.y, clipBot = self._cv.y + self._cv.h,
                                          fn = function() self:select(i); self._scrollToSel = true; UI.typeIn(self.edit) end, chosen = isSel, row = 1001 + i * 2, col = 1 }
        local vy0, vy1 = math.max(cy, y), math.min(cy + hh, y + h)
        if vy1 > vy0 and not (isSel and editShown) then
            self._hits[#self._hits + 1] = { id = "wsd:card:" .. i, x = ax + cx, y = ay + vy0, w = cw, h = vy1 - vy0, fn = function() self:select(i); self.focusId = cid; self.edit:focus() end }
        elseif vy1 > vy0 then   -- (the picked card: its head only; the press on the field goes through the glass to it, MM.entryUnder)
            self._hits[#self._hits + 1] = { id = "wsd:card:" .. i, x = ax + cx, y = ay + vy0, w = cw, h = math.max(0, math.min(by, vy1) - vy0), fn = function() self.focusId = cid; self.edit:focus() end }
        end
        cy = cy + hh + T.px(CARD_GAP)
    end
    if #self.blocks == 0 then
        ZeD.Molecules.drawEmptyLine(self, cx, y + T.px(8), cw, ZeD.tr("UI_ZeD_DescEdit_Empty"))
    end
    self:clearStencilRect()
    if self.edit:isVisible() ~= editShown then self.edit:setVisible(editShown) end
end

function ZeD_MMDescEdit:drawPreview(x, y, w, h)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local bs = T.borderS
    -- the two views as folder tabs
    local tH = T.tabH + T.px(6)
    ZeD.Surface.fill(self, x, y, w, tH, "surf2")
    local tx = x + T.px(8)
    for _, t in ipairs({ { "steam", ZeD.tr("UI_ZeD_DescEdit_TabSteam") }, { "codes", ZeD.tr("UI_ZeD_DescEdit_TabCodes") } }) do
        local hid = "wsd:tab:" .. t[1]
        local tw = ZeD.Molecules.drawTab(self, tx, y + tH - T.tabH, t[2], self.view == t[1], MM.ctx.hot == hid, false)
        self._hits[#self._hits + 1] = { id = hid, x = ax + tx, y = ay + y + tH - T.tabH, w = tw, h = T.tabH, fn = function()
            if self.view ~= t[1] then self.view = t[1]; self.pscroll = 0; MM.clickSound() end end }
        self._specs[#self._specs + 1] = { id = "view:" .. t[1], listRow = true, x = tx, y = y + tH - T.tabH, w = tw, h = T.tabH,
                                          fn = function() self.view = t[1]; self.pscroll = 0 end, row = 900, col = (t[1] == "steam") and 1 or 2 }
        tx = tx + tw + T.sp.tabGap
    end
    local py, ph = y + tH, h - tH
    -- Steam's page is dark whatever the theme: the preview keeps the base fill
    local b = T.base
    self:drawRect(x, py, w, ph, 1, b.r, b.g, b.b)
    ZeD.Atoms.frame(self, x, py, w, ph, bs)
    self._pv = { x = x, y = py, w = w, h = ph }
    local pad = T.px(12)
    self:setStencilRect(x + T.px(1), py + T.px(1), w - T.px(2), ph - T.px(2))
    local cy = py + pad - self.pscroll
    if self.view == "steam" then
        for _, blk in ipairs(self.blocks) do
            local bh = BB.drawBlock(nil, blk, 0, 0, w - pad * 2)
            if cy + bh > py and cy < py + ph then BB.drawBlock(self, blk, x + pad, cy, w - pad * 2) end
            cy = cy + bh + BB.gap(blk)
        end
    else
        local f3, c = T.fontF3, T.text
        local text = self:text()
        if not self._codeLines or self._codeLines.text ~= text then self._codeLines = { text = text, lines = BB.lines(text) } end
        for _, l in ipairs(self._codeLines.lines) do
            for _, wl in ipairs((l == "") and { "" } or ZeD.Atoms.wrapText(l, f3, w - pad * 2)) do
                if cy + MM.fontH(f3) > py and cy < py + ph then self:drawText(wl, x + pad, cy, c.r, c.g, c.b, c.a or 1, f3) end
                cy = cy + MM.fontH(f3) + T.px(2)
            end
        end
    end
    self:clearStencilRect()
    local total = cy + self.pscroll - py + pad
    self.pscroll = math.max(0, math.min(self.pscroll, math.max(0, total - ph)))
    -- (Nov 16 2026, punch list 258: a stop over a preview that runs long: Up and Down read it, MM.panePad)
    MM.panePad(self, #self._specs + 1, MM.paneView("wsd:preview", py, ph, self.pscroll, total,
        function(n) self.pscroll = n end), self._pv)
end

function ZeD_MMDescEdit:buildStrip(stripY, stripH, w)
    local T = ZeD.T
    local row = 1000000
    if self.confirm == "leave" then
        -- Cancel stays and edits on; Discard changes drops the text; Keep hands it back
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:cancel", getText("UI_btn_cancel"), function() self.confirm = false; self._leaveGo, self._leaveView = nil, nil; self.focusId = nil; MM.clickSound() end },
            { "confirm:no", ZeD.tr("UI_ZeD_MMWord_DiscardChanges"), function() self:finish(false) end, "danger" },
            { "confirm:yes", getText("ContextMenu_Keep"), function() self:finish(true) end, "primary" } },
            ZeD.tr("UI_ZeD_DescEdit_AskKeep"))
    else
        local n = BB.bytes(self:text())   -- (as Steam counts: Dec 22 2026)
        local limit = (MM.wsEditor and MM.wsEditor.limit) or BB.LIMIT   -- (Steam's 8,000 less what the game adds; the Workshop window's descRoom)
        local over = n > limit
        -- the count is the band's status line: a green square while it fits, red when it is over
        local ask = ZeD.tr(over and "UI_ZeD_DescEdit_CountOver" or "UI_ZeD_DescEdit_Count", BB.count(n), BB.count(limit))
        UI.stripSpecs(self, stripY, w, row,
            { { "undo", ZeD.tr("UI_ZeD_DescEdit_Undo"), function() self:restore(self.undo, self.redo) end, "default", #self.undo == 0 },
              { "redo", ZeD.tr("UI_ZeD_DescEdit_Redo"), function() self:restore(self.redo, self.undo) end, "default", #self.redo == 0 } },
            { { "cancel", getText("UI_btn_cancel"), function() self:back() end },
              { "use", ZeD.tr("UI_ZeD_DescEdit_UseThis"), function() self:finish(true) end, "primary", over } },
            ask, true, over and T.danger or T.positive)
    end
end

-- ----------------------------------------------------------------------------
-- KEYS, CONTROLLER, WHEEL
-- ----------------------------------------------------------------------------
function ZeD_MMDescEdit:joyB() self:back() end

function ZeD_MMDescEdit:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_btn_cancel") } }
end
function ZeD_MMDescEdit:keyEscape()
    if self.edit:isFocused() then self.edit:unfocus(); return true end
    self:back()
    return true
end
function ZeD_MMDescEdit:keyOther(key) return false end
function ZeD_MMDescEdit:close() self:back() end

function ZeD_MMDescEdit:wheel(del)
    local T = ZeD.T
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local function inside(r) return r and mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h end
    if inside(self._cv) then self.cscroll = self.cscroll + del * T.px(40); return true end
    if inside(self._pv) then self.pscroll = self.pscroll + del * T.px(40); return true end
    return false
end
function ZeD_MMDescEdit:onMouseWheel(del) return MM.wheel(del) end
-- the desk's wheel scrolls the cards or the preview, whichever the pointer is over, while the editor is up
local _wheel = MM.wheel
function MM.wheel(del)
    if MM.view == "wsdesc" and MM.root and MM.root.wsdescWin then return MM.root.wsdescWin:wheel(del) end
    return _wheel(del)
end

-- on the desk as the "wsdesc" view; only the upload window opens it
MM.addView("wsdesc", "wsdescWin", function() return ZeD_MMDescEdit:new() end)
