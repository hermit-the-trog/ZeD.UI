-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuNotes.lua
-- ============================================================================
-- THE DESK'S NOTES: one sticky note always on the desktop, plus the CletusWorks notepad, whose
-- pages live in the Documents folder. Client-side; two organisms (the sticky's field, the
-- notepad window). ZeD_DeskNotes.lua is the model; this file draws.
--
-- PASTIES, the sticky notes (the director, Nov 10 2026: "what if sticky was an icon, when clicked it creates a new
-- sticky on the desk. Starts with none." and "'Pasties' is the app name"). The Pasties icon heads the desktop's left
-- column; opening it sticks a new note beside it, each stepped down and right from the last, up to eight (the icon
-- greys out then). A note lies on the desktop under the windows, over the icons; its top strip drags it, the box at
-- that strip's end throws it away (asking first when it has words: Throw away or Keep). Its words are typed in place:
-- a click puts the caret in it (a window over it keeps its own part). On a controller a note is a stop: A picks it up,
-- the D-pad moves it, A puts it down, B puts it back, X writes on it, Y throws it away. It saves itself a moment after
-- the typing stops and whenever it lets go of the keys. Pale yellow paper whatever the theme: a note stuck on the
-- screen, not part of the system. The model is ZeD_DeskNotes.lua (N.pasties).
--
-- CLETUSWORKS (named after ClarisWorks, the all-in-one on every school Mac in 1993; the desktop
-- icon reads CletusWorks, the window "CletusWorks Notepad") is a ZeD window on the monitor with one page in it. The
-- band holds New, Open, Rename, Delete and Save; the page's name is in the title bar's stats and the band's line
-- says whether it is saved, or that the page is full (N.TEXT_MAX: the box takes no more). A new page becomes a note
-- when it is first saved. The notes are listed in the desktop's one Documents folder
-- (ZeD_MainMenuDocs.lua), and Open goes to that list. Delete asks in the band, as every question on the desk does, and
-- lands on Cancel. Leaving a page with unsaved words (the close box, B, New, another note opened from Documents) asks
-- "Save changes?" first: Discard changes, Cancel, Save. Any other way out (another desktop icon, the menu bar) asks
-- nothing: the page stays as it was, and words not saved yet are kept as a draft (ZeD_DeskNotes), so a game started
-- from the menu bar loses nothing: the notepad opens with them next time.
--
-- The ZeD menu (the logo, where System 7 kept its desk accessories) opens CletusWorks too.
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuDesktop"
require "ZeD/ZeD_DeskNotes"
require "ISUI/ISTextEntryBox"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui
local N  = ZeD.DeskNotes

-- design units
local STICKY_W, STICKY_H, STICKY_TOP, STICKY_PAD = 124, 124, 9, 5
local STICKY_LINES = 12
local STICKY_SAVE_MS = 800           -- the sticky saves this long after the typing stops
local DRAFT_MS = 1500                -- unsaved words go to the draft at most this often
local PAGE_W = 720                   -- the notepad window's widest
local PAGE_LINES = 1000

-- the sticky's paper: pale yellow on every theme (a note stuck on the screen), its strip a shade darker
-- (paper and strip at the paper tone, Tokens.lua: no large near-white areas; the hint ink dark enough for 4.5 : 1 on it)
local PAPER = ZeD.paperTone({ r = 1.0, g = 0.95, b = 0.6 })
local PAPER_TOP = ZeD.paperTone({ r = 0.93, g = 0.84, b = 0.38 })
local PAPER_EDGE = { r = 0.32, g = 0.27, b = 0.1 }
local INK = { r = 0.1, g = 0.1, b = 0.12 }
local INK_HINT = { r = 0.24, g = 0.215, b = 0.135 }

local function tr(k, ...) return ZeD.tr(k, ...) end
local function gamepadJoy() return MM.gamepad() and JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad() or nil end

--- A field with the controller: ZeD's keyboard types into it; with the mouse or keys, the caret.
local function editField(entry)
    local jd = gamepadJoy()
    if jd and OnScreenKeyboard and OnScreenKeyboard.Show then
        local ok, osk = pcall(OnScreenKeyboard.Show, jd.player or 0, entry, jd)
        if ok and osk then
            osk.prevFocus = jd.focus
            jd.focus = osk
            updateJoypadFocus(jd)
            return
        end
    end
    entry:focus()
end
MM.editField = editField

-- ============================================================================
-- THE STICKY NOTE: its field (a child of the desk, added after the icons: under every window)
-- ============================================================================
ZeD_MMSticky = ISPanel:derive("ZeD_MMSticky")

--- A Pastie's field panel, one a slot (id 1 to 8), made once by the desk (ZeD_MainMenu.lua) so they all sit under the
--- windows; the icon layer places the field of each note on the desk each frame, and the others stay off screen.
function ZeD_MMSticky:new(id)
    local o = ISPanel:new(-10000, -10000, 10, 10)
    setmetatable(o, self)
    self.__index = self
    o.pastieId = id
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._changedAt = nil
    return o
end

function ZeD_MMSticky:createChildren()
    local e = ISTextEntryBox:new("", 0, 0, 100, 100)
    e:initialise()
    e:instantiate()
    e:setMultipleLine(true)
    e:setMaxLines(STICKY_LINES)
    e:setMaxTextLength(N.STICKY_MAX)
    e.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    e.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    e.onTextChange = function() self._changedAt = MM.now() end
    e.onOtherKey = function(entry, key)
        if key == Keyboard.KEY_ESCAPE then entry:unfocus(); self:keep() end
    end
    pcall(function()
        e.javaObject:setTextRGBA(INK.r, INK.g, INK.b, 1)
        e.javaObject:setPlaceholderTextRGBA(INK_HINT.r, INK_HINT.g, INK_HINT.b, 1)
    end)
    self:addChild(e)
    self.entry = e
    e:setText(self.pastieId and N.pastie(self.pastieId) and N.pastieText(self.pastieId) or "")
    self._hint = nil
end

-- the words to the file, if they changed (a slot whose note was thrown away keeps nothing)
function ZeD_MMSticky:keep()
    self._changedAt = nil
    local id = self.pastieId
    if not (id and N.pastie(id)) then return end
    local text = self.entry:getText() or ""
    if text ~= N.pastieText(id) then N.savePastie(id, text) end
end

-- the slots' fields
local function fields() return (MM.root and MM.root.pasties) or {} end
local function fieldOf(id) return fields()[id] end

-- placed over its paper by the icon layer each frame (c: the cell, in the desk's coordinates)
function ZeD_MMSticky:place(c)
    local T = ZeD.T
    local x, y, w, h = c.x, c.y, c.w, c.h
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    local top, pad = T.px(STICKY_TOP), T.px(STICKY_PAD)
    local e = self.entry
    local ex, ey, ew, eh = pad, top + pad, w - pad * 2, h - top - pad * 2
    if e.x ~= ex or e.y ~= ey then e:setX(ex); e:setY(ey) end
    if e.width ~= ew or e.height ~= eh then e:setWidth(ew); e:setHeight(eh) end
    local f = ZeD.Text and ZeD.Text.entryFont and ZeD.Text.entryFont()
    if f and e._zedFont ~= f then e._zedFont = f; e:setFont(f) end
    local hint = tr("UI_ZeD_Desk_StickyHint")
    -- (ZeD draws the hint, in its face at the scale, wrapped to the paper: ZeD.Text.ownPlaceholder)
    if self._hint ~= hint then
        self._hint = hint
        if ZeD.Text and ZeD.Text.ownPlaceholder then ZeD.Text.ownPlaceholder(e, hint, INK_HINT, STICKY_LINES)
        else pcall(function() e:setPlaceholderText(hint) end) end
    end
    self._placedAt = MM.now()
end

function ZeD_MMSticky:prerender()
    -- (not placed in the last half second: the icon layer stopped drawing it, so the field goes too; a note under
    -- another has its words drawn by the icon layer instead, ZeD_MMSticky:live)
    local shown = self._placedAt ~= nil and MM.now() - self._placedAt < 500 and self:live()
    if self.entry:isVisible() ~= shown then self.entry:setVisible(shown) end
end

--- Is this note's own text box up? The game's box draws over every paper the icon layer draws, so a note that lies
--- under another one shows its words through the icon layer instead, in the pile's order (QA's Mac run, Nov 10
--- 2026: a lower note's words showed over the note on top of it). Its box comes up while it is typed in, and for a
--- moment after a press or an open wakes it (which also brings it to the top).
function ZeD_MMSticky:live()
    local e = self.entry
    if e and e:isFocused() then return true end
    if self._wokeAt ~= nil and MM.now() - self._wokeAt < 400 then return true end
    return not self._covered
end

--- Bring this note to the top of the pile and its text box up, before a press or an open reaches it.
function ZeD_MMSticky:wake()
    self._wokeAt = MM.now()
    self._covered = false
    if self.pastieId then N.raisePastie(self.pastieId) end
    if self.entry and not self.entry:isVisible() then self.entry:setVisible(true) end
end

function ZeD_MMSticky:update()
    ISPanel.update(self)
    local e = self.entry
    -- a press anywhere else lets go of the keys (the glass takes presses, so the field never hears them)
    local down = ZeD.MouseTick and ZeD.MouseTick.down() or false
    if down and not self._wasDown and e:isFocused() then
        local mx, my = getMouseX(), getMouseY()
        local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
        if not (mx >= ax and my >= ay and mx < ax + self.width and my < ay + self.height) then
            e:unfocus()
            self:keep()
        end
    end
    self._wasDown = down
    if self._changedAt and (MM.now() - self._changedAt >= STICKY_SAVE_MS or not e:isFocused()) then self:keep() end
end

-- the field under the pointer takes the press (MM.entryUnder hands the glass's press to a field): the sticky's,
-- when it shows there and nothing on the monitor lies over it. Each MM function this file wraps (entryUnder,
-- menuItems, wheel, showView) keeps its base once in MM._notes*Base, so a Lua reload never wraps the wrapper.
local _entryUnder = MM._notesEntryBase or MM.entryUnder
MM._notesEntryBase = _entryUnder
function MM.entryUnder(mx, my)
    local e = _entryUnder(mx, my)
    if e then return e end
    if MM.ctx.open or MM.waking or MM.powerOff or MM.poweringOn() or MM.blocked() then return nil end
    -- (the notes in the order they lie, the top of the pile last: the last one under the pointer has it, and its
    -- words take the press only where the press lands in them; a note's box can be down while another lies over
    -- it, so its place is read from its field, placed every frame)
    -- (the paper's place, from the icon layer's cell: a note asking "Throw this note away?" has its field moved off,
    -- and a press on its Keep went through to the note under it, which came to the top: QA's Mac run, Nov 10 2026)
    local icons = MM.root and MM.root.icons
    local ox, oy = icons and icons:getAbsoluteX() or 0, icons and icons:getAbsoluteY() or 0
    local top, topAsks = nil, false
    for _, pa in ipairs(N.pasties()) do
        local st = fieldOf(pa.id)
        local c = icons and icons:find("pastie:" .. pa.id)
        if st and st.entry and c and st._placedAt and MM.now() - st._placedAt < 500 then
            local ax, ay = ox + c.x, oy + c.y
            if mx >= ax and my >= ay and mx < ax + c.w and my < ay + c.h then top, topAsks = st, MM._pastieAsk[pa.id] == true end
        end
    end
    if topAsks then return nil end   -- (its question's buttons have the press)
    local se = nil
    if top then
        local e2 = top.entry
        local ex, ey = e2:getAbsoluteX(), e2:getAbsoluteY()
        if mx >= ex and my >= ey and mx < ex + e2.width and my < ey + e2.height then se = e2 end
    end
    if not se then return nil end
    local w = MM.activeWindow()
    if w and w ~= MM.root.icons and w:isVisible() then
        local wx, wy = w:getAbsoluteX(), w:getAbsoluteY()
        if mx >= wx and my >= wy and mx < wx + w.width and my < wy + w.height then return nil end
    end
    -- (a note under another had its box down: up it comes, on top, with the caret, as the press goes on to it)
    if not se:isVisible() or not N.pasties()[#N.pasties()] or N.pasties()[#N.pasties()].id ~= top.pastieId then
        local hidden = not se:isVisible()
        top:wake()
        if hidden then editField(se) end
    end
    return se
end

--- Is a Pastie typing (its keys are its own)?
function MM.stickyTyping()
    for _, st in pairs(fields()) do
        if st.entry and st.entry:isFocused() then return true end
    end
    return false
end

-- the close box at the strip's right end (punch list 114, the director: "a small X close box in the note's corner"),
-- in the desk's coordinates
local function closeBox(c)
    local T = ZeD.T
    local top = T.px(STICKY_TOP)
    local s = math.max(T.px(5), top - T.px(2))
    return { x = c.x + c.w - T.px(2) - s, y = c.y + math.floor((top - s) / 2), w = s, h = s }
end

-- a note asking "Throw this note away?" (its close box pressed with words on it): id -> true
MM._pastieAsk = MM._pastieAsk or {}

-- the question's two buttons, in the desk's coordinates: Throw away over Keep, each the note's width (side by side
-- each had half of it, and "Throw away" read "Throw ..." at 1x and 1.75x: QA's Mac run, Nov 10 2026)
local function askButtons(c)
    local T = ZeD.T
    local pad, bh, gap = T.px(STICKY_PAD), T.px(18), T.px(4)
    local bw = c.w - pad * 2
    local yKeep = c.y + c.h - pad - bh
    return { x = c.x + pad, y = yKeep - gap - bh, w = bw, h = bh }, { x = c.x + pad, y = yKeep, w = bw, h = bh }
end

local function drawButton(p, b, text, danger, over)
    local T = ZeD.T
    local fill = over and PAPER_TOP or PAPER
    p:drawRect(b.x, b.y, b.w, b.h, 1, fill.r, fill.g, fill.b)
    p:drawRectBorder(b.x, b.y, b.w, b.h, 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
    local f = T.fontF2
    local s = ZeD.Atoms.truncateText(text, f, b.w - T.px(4))
    local tw = MM.textW(f, s)
    local ink = danger and ZeD.Ctx and (ZeD.Ctx.markRed or ZeD.Ctx.markRemove) or INK
    p:drawText(s, b.x + math.floor((b.w - tw) / 2), b.y + math.floor((b.h - MM.fontH(f)) / 2), ink.r, ink.g, ink.b, 1, f)
end

-- does a note higher in the pile lie over this one? (the icon layer's cells, in the order they draw: the notes last,
-- the top of the pile last)
local function covered(c)
    local icons = MM.root and MM.root.icons
    local cells = icons and icons._cells
    if not cells then return false end
    local after = false
    for _, o in ipairs(cells) do
        if o == c then after = true
        elseif after and o.item and o.item.pastieId and o.x < c.x + c.w and c.x < o.x + o.w and o.y < c.y + c.h and c.y < o.y + o.h then
            return true
        end
    end
    return false
end

-- lines of text wrapped to w in font f: the words greedily, each line break kept, at most n lines
local function wrapLines(text, f, w, n)
    local out = {}
    for para in (text .. "\n"):gmatch("(.-)\n") do
        local cur = nil
        for word in para:gmatch("%S+") do
            local try = cur and (cur .. " " .. word) or word
            if cur and MM.textW(f, try) > w then out[#out + 1] = cur; cur = word else cur = try end
        end
        out[#out + 1] = cur or ""
        if #out >= n then break end
    end
    while #out > n do out[#out] = nil end
    return out
end

-- a note's words as its box would show them (or its hint, empty), for a note whose box is down
local function drawWords(p, st, c)
    local T = ZeD.T
    local e = st.entry
    local pad = T.px(3)
    local x0, y0 = c.x + e.x + pad, c.y + e.y + pad
    local w = e.width - pad * 2
    local text = e:getText() or ""
    local f, ink = e._zedFont or T.fontF2, INK
    if not string.find(text, "%S") then text, f, ink = tr("UI_ZeD_Desk_StickyHint"), T.fontF2, INK_HINT end
    local lh = MM.fontH(f)
    local room = math.max(1, math.floor((e.height - pad) / lh))
    for i, l in ipairs(wrapLines(text, f, w, math.min(room, STICKY_LINES))) do
        p:drawText(l, x0, y0 + (i - 1) * lh, ink.r, ink.g, ink.b, 1, f)
    end
end

-- the paper, drawn by the icon layer (under the windows); sel: the desktop's selection is on it
local function drawSticky(p, c, sel)
    local T = ZeD.T
    local top = T.px(STICKY_TOP)
    local id = c.item.pastieId
    local hid = "desk:" .. c.item.id
    -- (picked up on a controller or held by the mouse: lifted off the desk, its shadow longer)
    local icons = MM.root and MM.root.icons
    local held = icons and ((icons._carry and icons._carry.id == c.item.id) or (icons._drag and icons._drag.id == c.item.id))
    local sh = held and T.px(5) or T.px(2)
    p:drawRect(c.x + sh, c.y + sh, c.w, c.h, 0.35, 0, 0, 0)                                -- (its shadow)
    p:drawRect(c.x, c.y, c.w, c.h, 1, PAPER.r, PAPER.g, PAPER.b)
    p:drawRect(c.x, c.y, c.w, top, 1, PAPER_TOP.r, PAPER_TOP.g, PAPER_TOP.b)
    p:drawRect(c.x, c.y + top, c.w, T.px(1), 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
    p:drawRectBorder(c.x, c.y, c.w, c.h, 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
    -- the close box: an outlined square with an x, in the paper's edge ink; the pointer on it fills it
    local b = closeBox(c)
    local mx, my = getMouseX(), getMouseY()
    local over = MM.ctx.hot == hid and mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h
    if over then p:drawRect(b.x, b.y, b.w, b.h, 1, PAPER.r, PAPER.g, PAPER.b) end
    p:drawRectBorder(b.x, b.y, b.w, b.h, 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
    -- (the x in whole units, a unit square a step, so it keeps its pixels at every scale)
    local u = math.max(1, T.px(1))
    local n = math.floor((b.w - u * 4) / u)
    for i = 0, n - 1 do
        p:drawRect(b.x + u * (2 + i), b.y + u * (2 + i), u, u, 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
        p:drawRect(b.x + u * (1 + n - i), b.y + u * (2 + i), u, u, 1, PAPER_EDGE.r, PAPER_EDGE.g, PAPER_EDGE.b)
    end
    -- the desktop's selection (the controller's focus): the accent round it
    local st = fieldOf(id)
    local typing = st and st.entry and st.entry:isFocused()
    if (sel and MM.view == "desktop") or typing then
        local ac = T.accent
        local b = T.px(2)
        p:drawRectBorder(c.x - b, c.y - b, c.w + b * 2, c.h + b * 2, 1, ac.r, ac.g, ac.b)
        p:drawRectBorder(c.x - b + 1, c.y - b + 1, c.w + b * 2 - 2, c.h + b * 2 - 2, 1, ac.r, ac.g, ac.b)
    end
    if MM._pastieAsk[id] then
        -- the question over the words: the paper, the line, Throw away and Keep
        local pad = T.px(STICKY_PAD)
        p:drawRect(c.x + 1, c.y + top + T.px(1), c.w - 2, c.h - top - T.px(1) - 1, 1, PAPER.r, PAPER.g, PAPER.b)
        local f = T.fontF2
        local q = tr("UI_ZeD_Desk_PastieAsk")
        local lines, cur = {}, nil
        for word in q:gmatch("%S+") do
            local try = cur and (cur .. " " .. word) or word
            if cur and MM.textW(f, try) > c.w - pad * 2 then lines[#lines + 1] = cur; cur = word else cur = try end
        end
        if cur then lines[#lines + 1] = cur end
        local lh = MM.fontH(f)
        for i, l in ipairs(lines) do p:drawText(l, c.x + pad, c.y + top + pad + (i - 1) * lh, INK.r, INK.g, INK.b, 1, f) end
        local bThrow, bKeep = askButtons(c)
        local function on(r) return MM.ctx.hot == r and true or false end
        drawButton(p, bThrow, tr("UI_ZeD_Desk_PastieThrow"), true, on(hid .. ":throw"))
        drawButton(p, bKeep, tr("UI_ZeD_Cl_Keep"), false, on(hid .. ":keep"))
        if st then st:place({ x = -10000, y = -10000, w = c.w, h = c.h }) end   -- (the words step aside while it asks)
        return
    end
    if not st then return end
    st:place(c)
    -- under another note: the words (or the hint) drawn here, in the pile's order, and the game's box down
    st._covered = covered(c)
    local live = st:live()
    if st.entry:isVisible() ~= live then st.entry:setVisible(live) end
    if not live then drawWords(p, st, c) end
end

-- ============================================================================
-- THE DESKTOP'S LEFT SIDE (ZeD_MainMenuDesktop.lua lays it out): Pasties and its notes, the apps, the files
-- ============================================================================
--- Answer a note's question: true throws it away, false keeps it.
function MM.answerPastie(id, throw)
    MM._pastieAsk[id] = nil
    if throw then
        local st = fieldOf(id)
        if st and st.entry then
            if st.entry:isFocused() then st.entry:unfocus() end
            st.entry:setText("")
        end
        N.throwPastie(id)
    end
    MM.clickSound()
end

-- a note's desktop item (ZeD_MainMenuDesktop.lua drags it by its strip and lays it out at its own place)
local _items = {}
local function noteItem(pid)
    local it = _items[pid]
    if it then return it end
    it = {
        id = "pastie:" .. pid, pastieId = pid,
        size = function() local T = ZeD.T; return T.px(STICKY_W), T.px(STICKY_H) end,
        draw = drawSticky,
        open = function()
            local st = fieldOf(pid)
            if st and st.entry and not MM._pastieAsk[pid] then st:wake(); editField(st.entry) end
        end,
        -- picked up or dragged: on top of the pile
        raise = function() N.raisePastie(pid) end,
        place = function() local pa = N.pastie(pid); if pa then return pa.fx, pa.fy end end,
        moveTo = function(fx, fy, keep) N.movePastie(pid, fx, fy, keep) end,
        grabH = function() return ZeD.T.px(STICKY_TOP) end,
        closeBox = closeBox,
        -- the close box: a note with words asks first; returns true when the note is gone
        close = function()
            local st = fieldOf(pid)
            if st and st.keep then st:keep() end
            if string.find(N.pastieText(pid) or "", "%S") then
                MM._pastieAsk[pid] = true
                if st and st.entry and st.entry:isFocused() then st.entry:unfocus() end
                return false
            end
            MM.answerPastie(pid, true)
            return true
        end,
        asking = function() return MM._pastieAsk[pid] == true end,
        answer = function(throw) MM.answerPastie(pid, throw); return throw end,
        -- the question's buttons take the pointer over the note
        hits = function(_, c)
            if not MM._pastieAsk[pid] then return nil end
            local bThrow, bKeep = askButtons(c)
            local hid = "desk:" .. "pastie:" .. pid
            return { { id = hid .. ":throw", x = bThrow.x, y = bThrow.y, w = bThrow.w, h = bThrow.h, fn = function() MM.answerPastie(pid, true) end },
                     { id = hid .. ":keep", x = bKeep.x, y = bKeep.y, w = bKeep.w, h = bKeep.h, fn = function() MM.answerPastie(pid, false) end } }
        end,
    }
    _items[pid] = it
    return it
end

--- Pasties (its icon, the ZeD menu): a new note beside the icon, stepped down and right from the last; on a controller
--- the selection goes to it, with the mouse the caret does.
function MM.newPastie()
    MM.ctx.open = nil
    if N.pastiesFull() then return nil end
    local T = ZeD.T
    local iw, ih = T.px(STICKY_W), T.px(STICKY_H)
    local room = MM.deskRoom and MM.deskRoom(iw, ih)
    local icons = MM.root and MM.root.icons
    local c = icons and icons:find("pasties")
    local fx, fy, clear = 0, 0, true
    if room then
        local x0 = c and (c.x + c.w + T.px(8)) or room.x0
        local y0 = c and c.y or room.y0
        local k = #N.pasties() * T.px(14)
        local x, y
        x, y, clear = MM.pastieSpot(room, iw, ih, x0 + k, y0 + k)
        fx, fy = MM._stickyFractions(room, x, y)
    end
    local id = N.newPastie(fx, fy)
    if not id then return nil end
    local st = fieldOf(id)
    if st and st.entry then st.entry:setText("") end
    MM.clickSound()
    if icons then
        icons.focusId = "pastie:" .. id
        -- (the caret goes in only where the note shows: one under a window would take the typing out of sight)
        if not MM.gamepad() and clear and st and st.entry then st:wake(); st.entry:focus() end
    end
    return id
end

--- Where a new note goes (the desk's coordinates, its top left): at (x, y), the stepped place beside the icon, when
--- that is clear; else the nearest clear place beside the open window, an icon or another note. Clear means, in
--- turn: off the open window, the desktop's icons and nearly on top of another note (each note's strip still shows,
--- as the stepped ones do); off the window and the icons; off the window alone. The third answer is false when no
--- place on the desk is off the window (the note goes to (x, y), under it).
--- QA's Mac runs, Nov 10 2026: with the Main menu window open, as it is at the start, a new note opened under it and
--- the typing went into it; then, beside it, the notes lay over the Project Zomboid and New game icons, and a second
--- note almost on top of the first (the step stopped at the desk's right edge).
function MM.pastieSpot(room, iw, ih, x, y)
    local T = ZeD.T
    local gap, step = T.px(8), T.px(14)
    x, y = math.max(room.x0, math.min(room.x1, x)), math.max(room.y0, math.min(room.y1, y))
    local icons = MM.root and MM.root.icons
    local wins, things, notes = {}, {}, {}
    local w = (MM.view ~= "desktop") and MM.activeWindow() or nil
    if icons and w and w ~= icons and w:isVisible() then
        local ox, oy = icons:getAbsoluteX(), icons:getAbsoluteY()
        wins[1] = { x = w:getAbsoluteX() - ox, y = w:getAbsoluteY() - oy, w = w.width, h = w.height }
    end
    for _, c in ipairs(icons and icons._cells or {}) do
        local r = { x = c.x, y = c.y, w = c.w, h = c.h }
        if c.item and c.item.pastieId then notes[#notes + 1] = r else things[#things + 1] = r end
    end
    local function over(list, px, py)
        for _, r in ipairs(list) do
            if px < r.x + r.w and r.x < px + iw and py < r.y + r.h and r.y < py + ih then return true end
        end
        return false
    end
    local function onTop(px, py)
        for _, r in ipairs(notes) do if math.abs(px - r.x) < step and math.abs(py - r.y) < step then return true end end
        return false
    end
    local function clear(tier, px, py)
        if over(wins, px, py) then return false end
        if tier <= 2 and over(things, px, py) then return false end
        if tier == 1 and onTop(px, py) then return false end
        return true
    end
    -- the places to try: beside every window, icon and note, and a step on from each note
    local xs, ys = { x }, { y }
    for _, list in ipairs({ wins, things, notes }) do
        for _, r in ipairs(list) do
            xs[#xs + 1] = r.x + r.w + gap; xs[#xs + 1] = r.x - iw - gap; xs[#xs + 1] = r.x
            ys[#ys + 1] = r.y + r.h + gap; ys[#ys + 1] = r.y - ih - gap; ys[#ys + 1] = r.y
        end
    end
    for _, r in ipairs(notes) do xs[#xs + 1] = r.x + step; ys[#ys + 1] = r.y + step end
    for tier = 1, 3 do
        if clear(tier, x, y) then return x, y, true end
        local bx, by, bd = nil, nil, nil
        for _, cx in ipairs(xs) do
            if cx >= room.x0 and cx <= room.x1 then
                for _, cy in ipairs(ys) do
                    if cy >= room.y0 and cy <= room.y1 and clear(tier, cx, cy) then
                        local d = (cx - x) * (cx - x) + (cy - y) * (cy - y)
                        if not bd or d < bd then bx, by, bd = cx, cy, d end
                    end
                end
            end
        end
        if bx then return bx, by, true end
    end
    return x, y, false
end

local PASTIES_ITEM = { id = "pasties", label = "", open = function() MM.newPastie() end, off = function() return N.pastiesFull() end }

--- Show the notepad, on page id when given (openNote is the same door, for the Documents list).
function MM.openNotepad(id)
    MM.ctx.open = nil
    MM._noteWant = id or false        -- (false: the notepad as it was, or a new page)
    MM.showView("notepad")
end
function MM.openNote(id) MM.openNotepad(id) end

local CLETUS_ITEM = { id = "cletusworks", label = "", open = function() MM.openNotepad() end }
-- (the notes are not icons of their own; one Documents folder lists them all)
local DOCS_ITEM = { id = "documents", label = "", open = function() MM.openDocs() end }

MM.leftApps = MM.leftApps or {}       -- more apps after CletusWorks (ZeD_MainMenuMail.lua adds Mail)
local _left = { key = nil, list = nil }
--- The desktop's left column, top to bottom: Pasties, CletusWorks, the apps, Documents; then the Pasties' notes, which
--- lie where they were put (rebuilt when a note, an app or the mail count changes).
-- (beta 21, Lite: "If vanilla does it, so does Lite": the game's main menu has no desk apps, so in Lite the left
-- column and the ZeD menu leave out Pasties, CletusWorks, the apps, Documents and the notes; a note keeps its file)
local function liteDesk() return ZeD.Settings and ZeD.Settings.lite and ZeD.Settings.lite() or false end
local NO_LEFT = {}
function MM.leftItems()
    if liteDesk() then return NO_LEFT end
    local MSq = ZeD.MailStore and ZeD.MailStore.seq or 0
    local key = tostring(N.seq) .. ":" .. tostring(#MM.leftApps) .. ":" .. tostring(MSq)
    if _left.key == key and _left.list then return _left.list end
    CLETUS_ITEM.label = tr("UI_ZeD_Desk_CletusWorks")
    DOCS_ITEM.label = tr("UI_ZeD_Desk_Documents")
    PASTIES_ITEM.label = tr("UI_ZeD_Desk_Pasties")
    local out = { PASTIES_ITEM, CLETUS_ITEM }
    for _, a in ipairs(MM.leftApps) do
        if a.labelFn then a.label = a.labelFn() end   -- (an app's name can carry a count: ProtoPOP3 Mail (2))
        out[#out + 1] = a
    end
    out[#out + 1] = DOCS_ITEM
    for _, pa in ipairs(N.pasties()) do out[#out + 1] = noteItem(pa.id) end
    _left.key, _left.list = key, out
    return out
end

-- The ZeD menu (where System 7 kept the desk accessories): CletusWorks Notepad, and the apps after it
local _menuItems = MM._notesMenuBase or MM.menuItems
MM._notesMenuBase = _menuItems
function MM.menuItems(key)
    local t = _menuItems(key)
    -- (the desk after a death has no notepad or app views to show: picking one there blanked the monitor)
    if key ~= "zed" or MM.respawn or liteDesk() then return t end
    local out = {}
    for i, it in ipairs(t) do
        out[#out + 1] = it
        if i == 1 then
            out[#out + 1] = "-"
            out[#out + 1] = { text = tr("UI_ZeD_Desk_NotepadTitle"), fn = function() MM.openNotepad() end }
            -- (Pasties: a new note, as its icon makes; gray with eight on the desk)
            out[#out + 1] = { text = tr("UI_ZeD_Desk_Pasties"), fn = function() MM.newPastie() end, disabled = N.pastiesFull() }
            for _, a in ipairs(MM.leftApps) do
                if a.menu then out[#out + 1] = { text = tr(a.menu), fn = a.open } end
            end
        end
    end
    return out
end

-- ============================================================================
-- CLETUSWORKS NOTEPAD
-- ============================================================================
ZeD_MMNotepad = ZeD_MMWindow:derive("ZeD_MMNotepad")

function ZeD_MMNotepad:new()
    local o = ZeD_MMWindow.new(self, "notepad")
    o.noResetControl = true
    o.doc = nil            -- { id (nil: not on the desktop yet), name, saved (the words as last saved) }
    o.confirm = false      -- false | "delete" | "rename" | "unsaved"
    o.pending = nil        -- what runs once "Save changes?" is answered
    o.note = nil           -- a line for the band (full, a write that failed)
    return o
end

function ZeD_MMNotepad:createChildren()
    ZeD_Window.createChildren(self)
    local e = UI.newEntry(self)
    e:setMultipleLine(true)
    e:setMaxLines(PAGE_LINES)
    e:setMaxTextLength(N.TEXT_MAX)
    e.onTextChange = function() self.note = nil end
    e.onEscape = function() e:unfocus() end
    self.edit = e
    self.renameEntry = UI.newEntry(self)
    self.renameEntry.onCommandEntered = function() self:rename() end
    self.renameEntry.onEscape = function() self:setConfirm(false) end
    self.renameEntry:setVisible(false)
end

function ZeD_MMNotepad:text() return N.clean(self.edit:getText() or "", N.TEXT_MAX) end

function ZeD_MMNotepad:dirty()
    local d = self.doc
    if not d then return false end
    return self:text() ~= (d.saved or "")
end

function ZeD_MMNotepad:load(doc, text)
    self.doc = doc
    self.edit:setText(text or doc.saved or "")
    pcall(function() self.edit:setCursorPos(0) end)
    pcall(function() self.edit:setYScroll(0) end)
    self.note = nil
end

function ZeD_MMNotepad:newPage()
    self:load({ id = nil, name = N.freshName(tr("UI_ZeD_Desk_Untitled")), saved = "" }, "")
end

function ZeD_MMNotepad:openId(id)
    local n = N.get(id)
    if not n then self:newPage(); return end
    local text = N.read(id) or ""
    self:load({ id = id, name = n.name, saved = text }, text)
    N.clearDraft()
end

-- runs fn now, or after "Save changes?" when the page has words not saved
function ZeD_MMNotepad:leave(fn)
    if self:dirty() then
        self.pending = fn
        self:setConfirm("unsaved")
        return
    end
    N.clearDraft()
    fn()
end

-- every time the window shows: the page it was asked for, else the page as it was, else last time's draft, else a new page
function ZeD_MMNotepad:onShow()
    local want = MM._noteWant
    MM._noteWant = nil
    self.focusId = "doc"
    if not self.doc then
        local d = N.draft()
        if d then
            local n = (d.id ~= 0) and N.get(d.id) or nil
            if n then self:load({ id = d.id, name = n.name, saved = N.read(d.id) or "", recovered = true }, d.text)
            else self:load({ id = nil, name = (d.name ~= "" and d.name) or N.freshName(tr("UI_ZeD_Desk_Untitled")), saved = "", recovered = true }, d.text) end
        elseif want then
            self:openId(want)
        else
            self:newPage()
        end
        if not (want and self.doc and self.doc.id ~= want) then return end
    end
    if self.doc.id and not N.get(self.doc.id) then self.doc.id = nil end   -- (deleted while away: a page not on the desktop)
    if self.doc.id then self.doc.name = N.get(self.doc.id).name end         -- (renamed in Documents while away)
    if want and want ~= self.doc.id then
        self:leave(function() self:openId(want) end)
    end
end

-- ACTIONS ---------------------------------------------------------------------

function ZeD_MMNotepad:save()
    local d = self.doc
    if not d then return false end
    local text = self:text()
    if d.id then
        if not N.save(d.id, text) then self.note = tr("UI_ZeD_Desk_WriteFailed"); return false end
    else
        local n, err = N.create(d.name, text)
        if not n then
            self.note = (err == "full") and tr("UI_ZeD_Desk_Full", N.MAX) or tr("UI_ZeD_Desk_WriteFailed")
            return false
        end
        d.id, d.name = n.id, n.name
    end
    d.saved, d.recovered = text, nil
    N.clearDraft()
    self.note = nil
    MM.clickSound()
    return true
end

function ZeD_MMNotepad:doNew() self:leave(function() self:newPage(); self.focusId = "doc" end) end

function ZeD_MMNotepad:openItems()
    local items = {}
    for _, n in ipairs(N.list()) do
        local id = n.id
        items[#items + 1] = { text = n.name, check = self.doc and self.doc.id == id, fn = function()
            if self.doc and self.doc.id == id then return end
            self:leave(function() self:openId(id); self.focusId = "doc" end)
        end }
    end
    if #items == 0 then items[1] = { text = tr("UI_ZeD_Desk_NoNotes"), disabled = true } end
    return items
end

-- Open: the Documents window's list (its Open comes back here, through "Save changes?" when the page has unsaved words)
function ZeD_MMNotepad:doOpen() MM.openDocs("notepad") end

-- the name the rename field holds, or nil and why not
function ZeD_MMNotepad:renameCheck()
    local d = self.doc
    if not d then return nil end
    local name = self.renameEntry:getText() or ""
    if d.id then
        local clean, err = N.checkName(d.id, name)
        if not clean then return nil, err end
        return clean
    end
    local clean = N.cleanName(name)
    if clean == "" then return nil, "empty" end
    if N.taken(clean) then return nil, "taken" end
    return clean
end

function ZeD_MMNotepad:startRename()
    if not self.doc then return end
    self:setConfirm("rename")
    self.renameEntry:setText(self.doc.name)
    self.renameEntry:setVisible(true)
    editField(self.renameEntry)
    if ZeD.selectDefault then ZeD.selectDefault(self.renameEntry) end   -- (typing replaces the old name, as a desktop's rename does)
end

function ZeD_MMNotepad:rename()
    local name = self:renameCheck()
    if not name then return end
    local d = self.doc
    if d.id then
        if not N.rename(d.id, name) then return end
        d.name = N.get(d.id).name
    else
        d.name = name
    end
    self:setConfirm(false)
end

function ZeD_MMNotepad:delete()
    local d = self.doc
    if not (d and d.id) then return end
    N.delete(d.id)
    self._backFocus = nil                      -- (deleted: on to the new page)
    self:setConfirm(false)
    self:newPage()
end

function ZeD_MMNotepad:close()
    if self.confirm then self:setConfirm(false); return end
    if self.edit:isFocused() then self.edit:unfocus() end
    self:leave(function()
        MM.clickSound()
        MM.showView("desktop")
    end)
end
function ZeD_MMNotepad:back() self:close() end

-- the question or the field in the band; false closes it
function ZeD_MMNotepad:setConfirm(mode)
    if self.confirm == mode then return end
    -- (Dec 24 2026, QA's note: B or Cancel goes back to the stop the question was asked from, as in the other windows)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.clickSound()
    if mode ~= "rename" then
        self.renameEntry:setVisible(false)
        if self.renameEntry:isFocused() then self.renameEntry:unfocus() end
    end
    if mode == "unsaved" or mode == "delete" or mode == "rename" then
        if self.edit:isFocused() then self.edit:unfocus() end
        self.focusId = "confirm:no"            -- (a question that loses work lands on Cancel)
    else
        self.pending = nil
        self.focusId = self._backFocus or "doc"
        self._backFocus = nil
    end
end

-- "Save changes?" answered: Save keeps the words, Discard changes drops them; either way what was asked goes on
function ZeD_MMNotepad:answer(keep)
    local fn = self.pending
    if keep and not self:save() then self:setConfirm(false); return end
    if not keep and self.doc then self.edit:setText(self.doc.saved or "") end
    N.clearDraft()
    self.pending = nil
    self:setConfirm(false)
    if fn then fn() end
end

-- LAYOUT + DRAWING ---------------------------------------------------------------

function ZeD_MMNotepad:update()
    ZeD_MMWindow.update(self)
    -- words not saved go to the draft now and then, and the draft goes once nothing is unsaved
    local t = MM.now()
    if not self.doc then return end
    if self:dirty() then
        if not self._draftAt or t - self._draftAt >= DRAFT_MS then
            self._draftAt = t
            N.saveDraft(self.doc.id or 0, self.doc.name, self:text())
        end
    elseif N.draft() and MM.view == "notepad" then
        N.clearDraft()
    end
end

function ZeD_MMNotepad:prerender()
    local T = ZeD.T
    local L = MM.layout()
    self._specs, self._hits = {}, {}
    if not self.doc then self:newPage() end
    local d = self.doc
    -- the window: centred on the monitor below the menu bar, at most PAGE_W wide
    local barH = T.px(U.BAR_H)
    local gap = T.px(12)
    local w = math.min(T.px(PAGE_W), L.tw - T.px(40))
    local h = L.th - barH - gap * 2
    local x = L.tx + math.floor((L.tw - w) / 2)
    local y = L.ty + barH + gap
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    self.title = tr("UI_ZeD_Desk_NotepadTitle")
    self.titleStats = { { text = d.name, noMark = true } }
    ZeD_Window.prerender(self)

    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    -- the page: one inset box, the field inside it
    local bx, by, bw, bh = pad, tb + pad, w - pad * 2, stripY - tb - pad * 2
    UI.insetBox(self, bx, by, bw, bh)
    UI.styleEntry(self.edit, bx + T.px(1), by + T.px(1), bw - T.px(2), bh - T.px(2))
    self._page = { x = bx, y = by, w = bw, h = bh }
    -- the controller's stop for the page (A: the keyboard); the pointer's press goes through the glass to the field
    self._specs[#self._specs + 1] = { id = "doc", listRow = true, noDraw = true, row = 1, col = 1, x = bx, y = by, w = bw, h = bh,
                                      fn = function() editField(self.edit) end, help = tr("UI_ZeD_Desk_HelpDocument") }
    if MM.gamepad() and self.focusId == "doc" and not self.edit:isFocused() then
        local ac = T.accent
        self:drawRectBorder(bx - T.px(2), by - T.px(2), bw + T.px(4), bh + T.px(4), 1, ac.r, ac.g, ac.b)
    end

    local row = 1000
    if self.confirm == "unsaved" then
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:discard", ZeD.tr("UI_ZeD_MMWord_DiscardChanges"), function() self:answer(false) end, "danger", false, tr("UI_ZeD_Desk_HelpDiscard") },
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_save"), function() self:answer(true) end, "primary", false, tr("UI_ZeD_Desk_HelpSave") } },
            tr("UI_ZeD_Desk_AskSave", d.name))
    elseif self.confirm == "delete" then
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_delete"), function() self:delete() end, "danger", false, tr("UI_ZeD_Desk_HelpDelete") } },
            tr("UI_ZeD_Desk_AskDelete", d.name))
    elseif self.confirm == "rename" then
        local valid, why = self:renameCheck()
        local whyText = (why == "taken") and tr("UI_ZeD_Desk_NameTaken") or ((why == "empty") and tr("UI_ZeD_Desk_NameEmpty") or tr("UI_ZeD_Desk_HelpRename"))
        local fx = UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_rename"), function() self:rename() end, "primary", valid == nil, valid and tr("UI_ZeD_Desk_HelpRename") or whyText } },
            tr("UI_ZeD_Desk_AskRename"), true)
        local firstBtn = w
        for _, b in ipairs(self._specs) do if b.row == row then firstBtn = math.min(firstBtn, b.x) end end
        local fh = T.px(24)
        UI.styleEntry(self.renameEntry, fx, stripY + math.floor((stripH - fh) / 2), math.max(T.px(80), firstBtn - T.px(12) - fx), fh)
        self._specs[#self._specs + 1] = { id = "field:rename", listRow = true, noDraw = true, row = row, col = 0,
                                          x = fx, y = stripY + math.floor((stripH - fh) / 2), w = math.max(T.px(80), firstBtn - T.px(12) - fx), h = fh,
                                          fn = function() editField(self.renameEntry) end }
    else
        local dirty = self:dirty()
        local status, color
        if self.note then status, color = self.note, T.danger
        elseif #(self.edit:getText() or "") >= N.TEXT_MAX then status, color = tr("UI_ZeD_Desk_NoteFull", N.TEXT_MAX), T.warning
        elseif dirty and d.recovered then status, color = tr("UI_ZeD_Desk_Recovered"), T.warning
        elseif dirty then status, color = tr("UI_ZeD_Desk_NotSaved"), T.warning
        elseif d.id then status, color = tr("UI_ZeD_Desk_Saved"), T.positive
        else status, color = tr("UI_ZeD_Desk_NotOnDesktop"), T.textDim end
        UI.stripSpecs(self, stripY, w, row, {},
            { { "new", getText("UI_btn_new"), function() self:doNew() end, "default", false, tr("UI_ZeD_Desk_HelpNew") },
              { "open", getText("IGUI_Open"), function() self:doOpen() end, "default", false, tr("UI_ZeD_Desk_HelpOpen") },
              { "rename", getText("UI_btn_rename"), function() self:startRename() end, "default", false, tr("UI_ZeD_Desk_HelpRename") },
              { "delete", getText("UI_btn_delete"), function() self:setConfirm("delete") end, "default", d.id == nil,
                d.id and tr("UI_ZeD_Desk_HelpDelete") or tr("UI_ZeD_Desk_HelpDeleteNone") },
              { "save", getText("UI_btn_save"), function() self:save() end, "primary", not dirty and d.id ~= nil, tr("UI_ZeD_Desk_HelpSave") } },
            status, true, color)
    end
end

function ZeD_MMNotepad:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

function ZeD_MMNotepad:getStatusLine() return tr("UI_ZeD_Desk_HelpDocument") end

-- KEYS, CONTROLLER, WHEEL ----------------------------------------------------------
function ZeD_MMNotepad:joyB()
    if self.confirm then self:setConfirm(false); return end
    self:close()
end
function ZeD_MMNotepad:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Close") } }
end
function ZeD_MMNotepad:keyEscape()
    if self.edit:isFocused() then self.edit:unfocus(); return true end
    if self.confirm then self:setConfirm(false); return true end
    self:close()
    return true
end
function ZeD_MMNotepad:keyOther(key) return false end

function ZeD_MMNotepad:wheel(del)
    local r = self._page
    if not r then return false end
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    if mx < r.x or my < r.y or mx > r.x + r.w or my > r.y + r.h then return false end
    local e = self.edit
    pcall(function() e:setYScroll(math.min(0, (e:getYScroll() or 0) - del * ZeD.T.px(40))) end)
    return true
end
function ZeD_MMNotepad:onMouseWheel(del) return MM.wheel(del) end
local _wheel = MM._notesWheelBase or MM.wheel
MM._notesWheelBase = _wheel
function MM.wheel(del)
    if MM.view == "notepad" and MM.root and MM.root.notepadWin then return MM.root.notepadWin:wheel(del) end
    return _wheel(del)
end

-- leaving the notepad by any way at all (the menu bar, a game starting): the unsaved words go to the draft at once
local _show = MM._notesShowBase or MM.showView
MM._notesShowBase = _show
--- The notepad's unsaved words to the draft now, while it is the view (DK51, Nov 27 2026: also before a game
--- started past MM.showView, File > Continue: ZeD_MainMenu.lua's fire).
function MM.flushNotepad()
    local np = MM.root and MM.root.notepadWin
    if np and np.doc and MM.view == "notepad" and np:dirty() then
        pcall(N.saveDraft, np.doc.id or 0, np.doc.name, np:text())
    end
end
function MM.showView(view, joypadData)
    if view ~= "notepad" then MM.flushNotepad() end
    return _show(view, joypadData)
end

MM.addView("notepad", "notepadWin", function() return ZeD_MMNotepad:new() end)
