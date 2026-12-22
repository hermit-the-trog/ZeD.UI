-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_JournalBook.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE SURVIVOR JOURNAL AS A ZeD BOOK. Client; an organism (a full-screen panel over the dimmed
-- game), built the way the Survival Guide's book is (ZeD_SurvivalGuideBook.lua): the open book, a strip of buttons
-- under it, the game paused while it is open, Escape or B to close.
--
-- The book is the mod's own art (TIYL_Survivor_Journal.png, 1536 x 1024; the pages 168..1375 x 93..943 on it) with
-- the mod's four tabs on its edge: Life, Milestones, Health, Diary. Every word is the mod's (its UI_TIYL_* keys) in
-- ZeD's faces, and the game's handwriting face where the mod wrote by hand (ZeD has no handwriting face of its own).
-- No motion of any kind: a tab opens at once, lists turn a page of rows at a time. Hard corners, solid colours.
--
--   Life        left: the name, the character's own 3D figure in a frame (the game's ISUI3DModel, as the ID photo
--               and the Studio place it), Origin, Profession, Record began, then the traits in two columns.
--               right: Survival record (time survived, zombies killed, weight, place), Life so far.
--   Milestones  left Achieved, right In progress: a card each (the category's square and word, the name, what it
--               asks, the date or how far along).
--   Health      left: how the body is, ZeD's body figure (ZeD_BodyFigure, tinted by the Health tab's own rules:
--               ZeD.HealthTab.gatherData and tintPart), a part's injuries when it is picked, how you feel, what
--               shows; right: the mod's health events.
--   Diary       left: the entries, newest first; right: the entry (its date and number, time and place, its title
--               and text in ZeD text boxes). The strip carries Delete entry, New entry and Save entry.
--
-- A preserved journal (a past life, from its item's Read) is the same book, read only: its Life shows the final
-- record, Milestones what was earned, Health the note and the events, Diary the entries without editing.
--
-- Keys: Escape closes; Left / Right and Page Up / Page Down open the tab before or after; Home opens Life.
-- Controller: LB / RB open the tab before or after; the D-pad moves among the page's stops (a list, a body part,
-- a text box, a strip button), and left or right past the last stop opens the next tab; up and down on a list turn
-- its rows; A presses (on a text box: ZeD's pad keyboard); Y opens Life (the guide's contents key); B closes.
-- ============================================================================

require "ZeD/ModSupport/TIYL_Journal"
if not (ZeD and ZeD.TIYLJournal) then return end   -- (TIYL_Journal.lua stopped: the mod is off)

require "ISUI/ISPanelJoypad"
require "ISUI/ISUI3DModel"
require "ZeD/Tr"
require "ZeD/Atoms"
require "ZeD/Molecules"

local J = ZeD.TIYLJournal
J.books = J.books or {}

-- the art and where its parts sit, in the art's own pixels
local ART = "media/textures/ui/TIYL_Survivor_Journal.png"
local AW, AH = 1536, 1024
local BOOK = { l = 168, t = 93, r = 1375, b = 943, mid = 764 }
local MARGIN = 38
local PAGE_W = (BOOK.r - BOOK.l) / 2 - MARGIN * 2
local LEFT_X, RIGHT_X, TOP_Y = BOOK.l + MARGIN, BOOK.mid + MARGIN, BOOK.t + 24
-- (the director, Dec 1 2026: narrower tabs. The tabs are painted into the art, 1352..1426 wide: the art is drawn
-- up to CUT, then each tab is drawn back from the art as its base, a stretch of its body and its cut-cornered end,
-- ending at x + w, so it keeps its colour and corners)
-- (y: each tab's top on the art; h: the drawn tab's height, taller than the art's 102 so the stacked words have room
-- at small sizes, centred where the art's tab is; the gaps between tabs stay)
local TAB = { x = 1376, w = 32, h = 136, artH = 102, y = { 146, 310, 475, 643 } }   -- (x: the tab's part past the cover)
local TAB_ART_R, TAB_CAP, CUT, TAB_BASE, TAB_CAPV = 1426, 14, 1378, 1360, 14
local TOP = 34          -- room left over the book for the game's "Game Paused" box (as the guide's book)
local ART_TOP = 70      -- the cover's top edge on the art (above it the art is empty)
local STRIP_Y = 955     -- the strip's top on the art's scale
-- (the director, Dec 1 2026: "Anything that pops out as its own thing needs a closing box, an X box." ZeD_Window's
-- close box on the cover's top-left corner: the cover's edges are art x 146 and y 76 with a rounded corner about 25
-- px round, and (158, 88) is the first solid point on its diagonal; from there the box keeps clear of the pages' words,
-- which start at LEFT_X, TOP_Y)
local CLOSE_AT = { x = 158, y = 88 }

-- the inks: the mod's hand ink and its printed brown, and a rule line; all solid
local INK = { r = 0.27, g = 0.14, b = 0.07 }
local LABEL = { r = 0.42, g = 0.27, b = 0.16 }
local DIM = { r = 0.56, g = 0.44, b = 0.32 }
local TABINK = { r = 0.40, g = 0.30, b = 0.20 }   -- (an unopened tab's word: darker than DIM, on the tabs' colours)
local RULE = { r = 0.74, g = 0.65, b = 0.52 }
local DANGER = { r = 0.62, g = 0.08, b = 0.06 }
local FRAME_FILL = { r = 0.95, g = 0.94, b = 0.90 }
local ROW_ON = { r = 0.85, g = 0.80, b = 0.68 }    -- the picked diary row: a solid step under the paper
local DESK = { r = 0.0, g = 0.0, b = 0.0, a = 0.62 } -- the dimmed game behind, as the guide's book

local PAGES = {
    { key = "UI_TIYL_Journal_TabLifeShort" }, { key = "UI_TIYL_Journal_TabMilestonesShort" },
    { key = "UI_TIYL_Journal_TabHealthShort" }, { key = "UI_TIYL_Journal_TabDiaryTitle" },
}

local function tr(k, ...) return ZeD.tr(k, ...) end
local function sound(name) pcall(function() ZeD.uiSound(name or "UIActivateButton") end) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end
local function upper(s) return ZeD.upper and ZeD.upper(s) or string.upper(s) end
-- (QA Dec 1: the game's handwriting face lacks many Chinese letters (a heading lost its first letter): in the languages
-- written in such letters the mod's hand is set in ZeD's F3 face instead)
local HAND_LANGS = { CN = true, CH = true, JP = true, KO = true, TH = true }
local _handLang, _handFace = nil, nil
local function HW()
    local ok, lang = pcall(function() return tostring(Translator.getLanguage():name()) end)
    lang = ok and lang or "EN"
    if lang ~= _handLang then
        _handLang = lang
        _handFace = HAND_LANGS[lang] and (ZeD.T and ZeD.T.fontF3) or UIFont.Handwritten
    end
    return _handFace or UIFont.Handwritten
end
local HW_LINE = 24   -- the handwriting's line height on the page, in the art's pixels
-- The face a text box writes a ZeD role in (role: "fontF2", "fontF3"; s: the book's zoom, nil before its layout).
-- (QA Dec 1: the diary's title stood far too large and was cut by its box. A text box is the game's own Java box: it
-- draws its face at the face's native size, and ZeD's role faces are 64 px distance-field atlases zoomed at draw time,
-- so a box given T.fontF2 wrote at 64 px. It takes the baked face nearest the role's px at the book's zoom
-- (ZeD.Text.entryFontAt, the faces ZeD's own text boxes use). With the game's fonts standing in, ZeD.Text's
-- fallback, the role face is a game font already drawn at its own size, and is kept.)
local function boxFace(role, s)
    local T = ZeD.T
    local f = T and T[role]
    local px = f and T.fontPx and T.fontPx[f]
    local X = ZeD.Text
    if not (px and X and X.entryFontAt) then return f or UIFont.Small end
    local root = (ZeD.Scale and ZeD.Scale.root and ZeD.Scale.root()) or 1
    if root <= 0 then root = 1 end
    local ok, face = pcall(X.entryFontAt, px * (s or root) / root)
    return (ok and face) or f
end
local function fh(font) return ZeD.TM:getFontHeight(font) end

-- ---------------------------------------------------------------------------
-- THE PANEL
-- ---------------------------------------------------------------------------
ZeD_TIYLBook = ISPanelJoypad:derive("ZeD_TIYLBook")

function ZeD_TIYLBook:new(pn)
    local o = ISPanelJoypad.new(self, 0, 0, 100, 100)
    o.playerNum = pn or 0
    o.background = false
    o.moveWithMouse = false
    o.page = 1
    o.scroll = {}        -- [list id] = the first row shown (0 = from the top)
    o.stops = {}         -- this frame's controller stops, { id, x, y, w, h, list }
    o.tex = getTexture(ART)
    o:setWantKeyEvents(true)
    return o
end

-- the art's x, y on screen, in panel px (a for the art's own pixels)
function ZeD_TIYLBook:ax(a) return self._ix + a * self._s end
function ZeD_TIYLBook:ay(a) return self._iy + a * self._s end
function ZeD_TIYLBook:au(a) return a * self._s end

function ZeD_TIYLBook:createChildren()
    ISPanelJoypad.createChildren(self)
    -- the character's own figure (an ISUI3DModel draws outside any clip: it is shown only where nothing covers it)
    local m = ISUI3DModel:new(0, 0, 10, 10)
    m:initialise()
    m:instantiate()
    m:setState("idle")
    m:setDirection(IsoDirections.S)
    m:setIsometric(false)
    m:setDoRandomExtAnimations(false)
    m:setZoom(0)             -- (the ID photo's full body: zoom 0, y offset 0)
    m:setVisible(false)
    self:addChild(m)
    self.figure = m
    -- the diary's title and text: ZeD text boxes in the mod's ink
    self.titleBox = self:makeBox(1, 80, boxFace("fontF2"))   -- (the director, Dec 1: F4 stood far too large on the page)
    self.bodyBox = self:makeBox(128, 4000, (HW() == UIFont.Handwritten) and HW() or boxFace("fontF3"))
end

-- a ZeD text box on the page: lines, the most characters, the face; the ink set here and kept (zedEntry off, so
-- ZeD's theme colour does not take the text back to the window's light words)
function ZeD_TIYLBook:makeBox(lines, maxLen, font)
    local b = ZeD_TextEntry:new(0, 0, 100, 30, "")
    b.maxLines, b.maxLength = lines, maxLen
    b:initialise()
    b:instantiate()
    self:addChild(b)
    local e = b._entry
    if e then
        e.zedEntry = false
        e:setFont(font)
        e.javaObject:setTextRGBA(INK.r, INK.g, INK.b, 1)
        e.borderColor = { r = LABEL.r, g = LABEL.g, b = LABEL.b, a = 1 }
        if lines > 1 then pcall(function() e:addScrollBars() end) end
    end
    -- (the diary's stand-in editors call this: a preserved journal or the dead read only)
    function b.setEditableZeD(box, on) if box._entry then box._entry:setEditable(on and true or false) end end
    b:setVisible(false)
    return b
end

-- the unit: the art's pixels to screen px, the UI scale at most, smaller when the book would not fit
function ZeD_TIYLBook:layout()
    local pn = self.playerNum
    local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
    local sx, sy = getPlayerScreenLeft(pn), getPlayerScreenTop(pn)
    if self.x ~= sx then self:setX(sx) end
    if self.y ~= sy then self:setY(sy) end
    if self.width ~= sw then self:setWidth(sw) end
    if self.height ~= sh then self:setHeight(sh) end
    local T = ZeD.T
    local root = T.root or (T.px(100) / 100)
    local bandH = ZeD.Molecules.bandH()
    local used = STRIP_Y - ART_TOP
    local s = math.min(math.max(root, 1), (sw - 16) / AW, (sh - TOP - bandH - 16) / used)
    self._s = s
    -- (QA Dec 1: the game's handwriting face has one size, so at 1280x800 it stood about three times its labels and
    -- ran over the cards. It is drawn zoomed so its line is HW_LINE art pixels on the page, never larger than itself.)
    local hwH = ZeD.TM:getFontHeight(UIFont.Handwritten)
    self._hz = (hwH and hwH > 0) and math.min(1, HW_LINE * s / hwH) or 1
    -- (a text box cannot zoom its face: where the handwriting would be well over its line, the diary's text box
    -- writes in ZeD's F3 face instead)
    -- (both boxes take a baked face at the book's zoom, boxFace: a role face of ZeD's would write at 64 px)
    local e = self.bodyBox and self.bodyBox._entry
    if e then
        local want = (self._hz < 0.75 or HW() ~= UIFont.Handwritten) and boxFace("fontF3", s) or HW()
        if e._tiylFont ~= want then pcall(function() e:setFont(want) end); e._tiylFont = want end
    end
    local te = self.titleBox and self.titleBox._entry
    if te then
        local want = boxFace("fontF2", s)
        if te._tiylFont ~= want then pcall(function() te:setFont(want) end); te._tiylFont = want end
    end
    local total = used * s + bandH
    self._ix = math.floor((sw - AW * s) / 2)
    self._iy = math.floor(TOP + (sh - TOP - total) / 2 - ART_TOP * s)
end

-- ---------------------------------------------------------------------------
-- TYPE
-- ---------------------------------------------------------------------------
function ZeD_TIYLBook:text(s, x, y, font, c)
    local z = (font == UIFont.Handwritten) and self._hz or 1
    if z < 1 then self:drawTextZoomed(tostring(s or ""), x, y, z, c.r, c.g, c.b, 1, font)
    else self:drawText(tostring(s or ""), x, y, c.r, c.g, c.b, 1, font) end
end
-- (the handwriting is measured at its zoom: a width w on the page is w / zoom in the face's own pixels)
function ZeD_TIYLBook:fit(s, font, w)
    local z = (font == UIFont.Handwritten) and self._hz or 1
    return ZeD.Atoms.truncateText(tostring(s or ""), font, w / z)
end
function ZeD_TIYLBook:textW(font, s) return ZeD.TM:MeasureStringX(font, s) * ((font == UIFont.Handwritten) and self._hz or 1) end
-- a page heading: the mod's words by hand, centred, a rule under them
function ZeD_TIYLBook:heading(s, ax, w)
    local x, y = self:ax(ax), self:ay(TOP_Y)
    local pw = self:au(w)
    local t = self:fit(s, HW(), pw - self:au(36))
    self:text(t, x + (pw - self:textW(HW(), t)) / 2, y, HW(), INK)
    self:drawRect(x + self:au(20), y + self:au(38), pw - self:au(40), math.max(1, math.floor(self._s)), 1, RULE.r, RULE.g, RULE.b)
end
-- a field: its label in ZeD's small capitals, its value by hand under it
function ZeD_TIYLBook:field(label, value, ax, ay, aw)
    local x, y = self:ax(ax), self:ay(ay)
    local F1 = ZeD.T.fontF1
    self:text(upper(label), x, y, F1, LABEL)
    self:text(self:fit(value, HW(), self:au(aw)), x, y + fh(F1) + self:au(4), HW(), INK)
end
-- a section label with its rule (Traits, Life so far)
function ZeD_TIYLBook:section(s, ax, ay, aw)
    local x, y = self:ax(ax), self:ay(ay)
    local F1 = ZeD.T.fontF1
    self:text(upper(s), x, y, F1, LABEL)
    self:drawRect(x, y + fh(F1) + self:au(4), self:au(aw), math.max(1, math.floor(self._s)), 1, RULE.r, RULE.g, RULE.b)
end

-- ---------------------------------------------------------------------------
-- LISTS: a page of rows at a time (no scrolling motion); the mod's own cue under a list with more rows
-- ---------------------------------------------------------------------------
-- id: the list's name; n: its rows; area: the art rect {x, y, w, h}; rowH in art px; draw(i, x, y) draws row i.
-- The list is one controller stop; Up and Down turn it a row at a time (J.pad below).
function ZeD_TIYLBook:list(id, n, area, rowH, draw, newer)
    local per = math.max(1, math.floor(area.h / rowH))
    local maxFirst = math.max(0, n - per)
    local first = math.max(0, math.min(self.scroll[id] or 0, maxFirst))
    self.scroll[id] = first
    self._lists[id] = { per = per, maxFirst = maxFirst, n = n }
    for k = 1, per do
        local i = first + k
        if i > n then break end
        draw(i, self:ax(area.x), self:ay(area.y + (k - 1) * rowH))
    end
    local r = { x = self:ax(area.x), y = self:ay(area.y), w = self:au(area.w), h = self:au(area.h) }
    r.id, r.list = "list:" .. id, id
    if n > 0 then self.stops[#self.stops + 1] = r end
    -- (the mod's cue words: "^ EARLIER  1 / 3  MORE v", or NEWER and OLDER on the lists that run newest first)
    if maxFirst > 0 then
        local up = getText(newer and "UI_TIYL_Journal_Newer" or "UI_TIYL_Journal_Earlier")
        local down = getText(newer and "UI_TIYL_Journal_Older" or "UI_TIYL_Journal_More")
        local cue = (first > 0 and ("^ " .. up .. "   ") or "") .. tostring(first + 1) .. " / " .. tostring(maxFirst + 1) ..
            (first < maxFirst and ("   " .. down .. " v") or "")
        local F1 = ZeD.T.fontF1
        self:text(cue, r.x + (r.w - ZeD.TM:MeasureStringX(F1, cue)) / 2, r.y + r.h + self:au(4), F1, DIM)
    end
    return r, first, per
end

-- turn a list by d rows; true when it moved
function ZeD_TIYLBook:turnList(id, d)
    local L = self._lists and self._lists[id]
    if not L then return false end
    local v = math.max(0, math.min(L.maxFirst, (self.scroll[id] or 0) + d))
    if v == (self.scroll[id] or 0) then return false end
    self.scroll[id] = v
    sound("UISelectListItem")
    return true
end

-- the controller's mark on a stop drawn this frame (the system's Controller highlight)
local _fo = {}
function ZeD_TIYLBook:focusOn(id)
    if not (self.joyfocus and self.focusId == id) then return nil end
    _fo.win, _fo.focused, _fo.pad = self, true, true
    return _fo
end
function ZeD_TIYLBook:markStop(r)
    local fo = r and self:focusOn(r.id)
    if fo and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(self, r.x, r.y, r.w, r.h, fo) end
end

-- ---------------------------------------------------------------------------
-- LIFE
-- ---------------------------------------------------------------------------
-- What a page reads, kept half a second as the health figure's is (Dec 22 2026: each page asked the mod for all of it on
-- every frame, the milestones counted again with it). make(a, b) reads it; of and n are what else it depends on (the
-- diary's entries and their number). Turning the page, opening the book and every diary action drop it all.
local KEEP_MS = 500
function ZeD_TIYLBook:keep(id, player, make, a, b, of, n)
    local all = self._data
    if not all then all = {}; self._data = all end
    local k, now = all[id], getTimestampMs()
    if k and k.player == player and k.archive == self.archive and k.of == of and k.n == n and now >= k.at and now - k.at < KEEP_MS then
        return k.v
    end
    local v = make(a, b)
    if not k then k = {}; all[id] = k end
    k.v, k.player, k.archive, k.of, k.n, k.at = v, player, self.archive, of, n, now
    return v
end

function ZeD_TIYLBook:drawLife(player)
    local L = self:keep("life", player, J.lifeOf, player, self.archive)
    self:heading(L.name, LEFT_X, PAGE_W)
    local traitsY
    if L.final then
        -- (a past life: no figure; the four fields down the left page, as the mod lays them)
        for i, row in ipairs(L.rows) do self:field(row[1], row[2], LEFT_X + 24, TOP_Y + 68 + (i - 1) * 64, PAGE_W - 48) end
        traitsY = TOP_Y + 68 + #L.rows * 64 + 8
    else
        -- the figure's frame: solid, hard corners; the figure itself is placed in placeFigure
        local fx, fy, fw, fhh = self:ax(LEFT_X + 14), self:ay(TOP_Y + 60), self:au(166), self:au(250)
        self:drawRect(fx, fy, fw, fhh, 1, FRAME_FILL.r, FRAME_FILL.g, FRAME_FILL.b)
        self:drawRectBorder(fx, fy, fw, fhh, 1, LABEL.r, LABEL.g, LABEL.b)
        self._figRect = { x = fx + 1, y = fy + 1, w = fw - 2, h = fhh - 2 }
        for i, row in ipairs(L.rows) do self:field(row[1], row[2], LEFT_X + 188, TOP_Y + 68 + (i - 1) * 64, PAGE_W - 200) end
        traitsY = TOP_Y + 338
    end
    -- the traits, two to a row
    self:section(getText("UI_TIYL_Journal_Traits"), LEFT_X + 22, traitsY, PAGE_W - 44)
    local traits = L.traits
    local rowsN = math.ceil(#traits / 2)
    local area = { x = LEFT_X + 14, y = traitsY + 34, w = PAGE_W - 14, h = BOOK.b - 42 - (traitsY + 34) }
    local r = self:list("traits", rowsN, area, 31, function(i, x, y)
        for c = 0, 1 do
            local t = traits[(i - 1) * 2 + c + 1]
            if t then self:text(self:fit(t, HW(), self:au(240)), x + self:au(8 + c * 245), y, HW(), INK) end
        end
    end)
    self:markStop(r)
    -- the right page: the record and the life so far
    self:heading(getText(L.final and "UI_TIYL_Journal_FinalRecord" or "UI_TIYL_Journal_SurvivalRecord"), RIGHT_X, PAGE_W)
    for i, row in ipairs(L.record) do self:field(row[1], row[2], RIGHT_X + 26, TOP_Y + 64 + (i - 1) * 63, PAGE_W - 52) end
    self:section(getText("UI_TIYL_Journal_LifeSoFar"), RIGHT_X + 26, TOP_Y + 350, PAGE_W - 48)
    local tl = L.timeline
    local area2 = { x = RIGHT_X + 26, y = TOP_Y + 384, w = PAGE_W - 40, h = BOOK.b - 42 - (TOP_Y + 384) }
    local r2 = self:list("timeline", #tl, area2, 34, function(i, x, y)
        self:text(self:fit(tl[i], HW(), self:au(PAGE_W - 50)), x, y, HW(), INK)
    end)
    self:markStop(r2)
end

-- the figure over its frame on the living Life page only, nowhere else (nothing is drawn over it)
function ZeD_TIYLBook:placeFigure(player)
    local m = self.figure
    if not m then return end
    local show = self.page == 1 and not self.archive and player ~= nil and self._figRect ~= nil
    if show then
        if m._chr ~= player then m:setCharacter(player); m._chr = player end
        local r = self._figRect
        if m.x ~= r.x then m:setX(r.x) end
        if m.y ~= r.y then m:setY(r.y) end
        if m.width ~= r.w then m:setWidth(r.w) end
        if m.height ~= r.h then m:setHeight(r.h) end
    end
    if m:getIsVisible() ~= show then m:setVisible(show) end
end

-- ---------------------------------------------------------------------------
-- MILESTONES
-- ---------------------------------------------------------------------------
function ZeD_TIYLBook:drawCards(id, cards, ax, empty)
    local T = ZeD.T
    local area = { x = ax + 10, y = TOP_Y + 62, w = PAGE_W - 20, h = BOOK.b - 70 - (TOP_Y + 62) }
    local F1, F2 = T.fontF1, T.fontF2
    local r = self:list(id, #cards, area, 128, function(i, x, y)
        local c = cards[i]
        local w, h = self:au(area.w), self:au(118)
        self:drawRectBorder(x, y, w, h, 1, LABEL.r, LABEL.g, LABEL.b)
        local pad = self:au(12)
        -- (the category: ZeD's tag, a solid square in the mod's colour and the mod's word)
        ZeD.Atoms.drawTag(self, x + pad, y + self:au(6), c.tag, c.color, { font = F1, keepCase = true, textColor = LABEL })
        self:text(self:fit(c.title, HW(), w - pad * 2), x + pad, y + self:au(28), HW(), INK)
        if c.desc then self:text(self:fit(c.desc, F2, w - pad * 2), x + pad, y + self:au(62), F2, LABEL) end
        self:text(self:fit(c.detail, F1, w - pad * 2), x + pad, y + self:au(90), F1, LABEL)
    end)
    self:markStop(r)
    if #cards == 0 and empty then self:text(getText(empty), self:ax(ax + 22), self:ay(TOP_Y + 62), HW(), DIM) end
end

function ZeD_TIYLBook:drawMilestones(player)
    local M = self:keep("milestones", player, J.milestonesOf, player, self.archive)
    if self.archive then
        self:heading(getText("UI_TIYL_Journal_MilestonesEarned"), LEFT_X, PAGE_W)
        self:heading(getText("UI_TIYL_Journal_CareerMilestones"), RIGHT_X, PAGE_W)
        self:drawCards("achieved", M.achieved, LEFT_X, "UI_TIYL_Journal_NoMilestonesRecorded")
        self:text(getText("UI_TIYL_Journal_NoCareerMilestonesRecorded"), self:ax(RIGHT_X + 24), self:ay(TOP_Y + 68), HW(), DIM)
        return
    end
    self:heading(getText("UI_TIYL_Journal_Achieved"), LEFT_X, PAGE_W)
    self:heading(getText("UI_TIYL_Journal_InProgress"), RIGHT_X, PAGE_W)
    self:drawCards("achieved", M.achieved, LEFT_X, "UI_TIYL_Journal_NothingRecorded")
    self:drawCards("progress", M.inProgress, RIGHT_X, nil)
end

-- ---------------------------------------------------------------------------
-- HEALTH
-- ---------------------------------------------------------------------------
-- the mod's words for what is wrong with a part (its describeBodyPart, read the same way)
local function partLines(bp)
    local out = {}
    local function add(ok, key) if ok then out[#out + 1] = getText(key) end end
    pcall(function()
        add(bp:bitten(), "UI_TIYL_Health_Bitten")
        add(bp:scratched(), "UI_TIYL_Health_Scratched")
        add(bp:isCut(), "UI_TIYL_Health_Laceration")
        add(bp:deepWounded(), "UI_TIYL_Health_DeepWound")
        add(bp:getFractureTime() > 0, "UI_TIYL_Health_Fractured")
        add(bp:isInfectedWound(), "UI_TIYL_Health_WoundInfected")
        add(bp:getBurnTime() > 0, "UI_TIYL_Health_Burned")
        add(bp:bandaged(), "UI_TIYL_Health_Bandaged")
        add(bp:stitched(), "UI_TIYL_Health_Stitched")
        add(bp:getSplintFactor() > 0, "UI_TIYL_Health_Splinted")
    end)
    return out
end
J.partLines = partLines

-- the mod's one line for the body's health, by his or her
local function conditionText(health, female)
    local sfx = female and "_F" or "_M"
    if health >= 90 then return getText("UI_TIYL_Health_Condition90" .. sfx) end
    if health >= 70 then return getText("UI_TIYL_Health_Condition70" .. sfx) end
    if health >= 50 then return getText("UI_TIYL_Health_Condition50" .. sfx) end
    if health >= 25 then return getText("UI_TIYL_Health_Condition25" .. sfx) end
    return getText("UI_TIYL_Health_Condition0" .. sfx)
end

-- how you feel: the game's own moodle words, read as the mod reads them
local function feelingLines(player)
    local lines = {}
    pcall(function()
        local stats, moodles = player:getStats(), player:getMoodles()
        local function band(v)
            if v >= 0.9 then return 4 elseif v >= 0.7 then return 3 elseif v >= 0.5 then return 2 elseif v >= 0.3 then return 1 end
            return 0
        end
        local function stat(key, s) local l = band(stats:get(s)); if l > 0 then lines[#lines + 1] = getText("Moodles_" .. key .. "_lvl" .. l) end end
        local function mood(key, m) local l = moodles:getMoodleLevel(m); if l > 0 then lines[#lines + 1] = getText("Moodles_" .. key .. "_lvl" .. l) end end
        stat("Hungry", CharacterStat.HUNGER); stat("Thirst", CharacterStat.THIRST); stat("Sick", CharacterStat.SICKNESS)
        stat("Wet", CharacterStat.WETNESS); stat("Bored", CharacterStat.BOREDOM)
        mood("Tired", MoodleType.TIRED); mood("Pain", MoodleType.PAIN); mood("Stress", MoodleType.STRESS)
        mood("Panic", MoodleType.PANIC); mood("Unhappy", MoodleType.UNHAPPY)
        mood("Hyperthermia", MoodleType.HYPERTHERMIA); mood("Hypothermia", MoodleType.HYPOTHERMIA)
    end)
    if #lines == 0 then lines[1] = getText("UI_TIYL_Health_FeelFine") end
    return lines
end

-- what shows: one line a hurt part, "Part: what, what"
local function injuryLines(player)
    local out = {}
    pcall(function()
        local body = player:getBodyDamage()
        for i = 0, 16 do
            local t = BodyPartType.FromIndex(i)
            local bp = body:getBodyPart(t)
            if bp then
                local l = partLines(bp)
                if #l > 0 then out[#out + 1] = BodyPartType.getDisplayName(t) .. ": " .. table.concat(l, ", ") end
            end
        end
    end)
    return out
end

-- ZeD's body figure, one for the book (as the medical check keeps one)
local FIG = nil
local function figure()
    if not FIG and ZeD_BodyFigure then
        FIG = ZeD_BodyFigure:new(0, 0, 100, 100)
        FIG:initialise()
        FIG:loadTextures()
        FIG.boneLift = true
    end
    return FIG
end

function ZeD_TIYLBook:drawEvents(player)
    local ev = self:keep("events", player, J.healthEventsOf, player, self.archive)
    self:heading(getText("UI_TIYL_Health_EventsHeading"), RIGHT_X, PAGE_W)
    local F1 = ZeD.T.fontF1
    local area = { x = RIGHT_X + 8, y = TOP_Y + 62, w = PAGE_W - 16, h = BOOK.b - 70 - (TOP_Y + 62) }
    local r = self:list("events", #ev, area, 58, function(i, x, y)
        self:text(self:fit(ev[i].when, F1, self:au(area.w)), x, y, F1, LABEL)
        self:text(self:fit(ev[i].text, HW(), self:au(area.w)), x, y + self:au(20), HW(), INK)
    end, true)
    self:markStop(r)
    if #ev == 0 then self:text(getText("UI_TIYL_Health_NoEvents"), self:ax(RIGHT_X + 8), self:ay(TOP_Y + 62), HW(), DIM) end
end

function ZeD_TIYLBook:drawHealth(player)
    local T = ZeD.T
    self:heading(getText("UI_TIYL_Health_RecordHeading"), LEFT_X, PAGE_W)
    self:drawEvents(player)
    if self.archive or not player then
        local key = self.archive and "UI_TIYL_Health_ArchiveNote" or "UI_TIYL_Health_NoRecord"
        self:text(self:fit(getText(key), HW(), self:au(PAGE_W - 48)), self:ax(LEFT_X + 24), self:ay(TOP_Y + 60), HW(), INK)
        return
    end
    -- the figure (the Health tab's read, at most twice a second: the game is paused under the book)
    local now = getTimestampMs()
    if not self._hd or now - (self._hdAt or 0) > 500 then
        local ok, d = pcall(ZeD.HealthTab.gatherData, player)
        self._hd, self._hdAt = ok and d or nil, now
    end
    local d = self._hd
    local fig = figure()
    if d and fig then
        if d.isFemale ~= nil then fig:setSex(d.isFemale) end
        for name, health in pairs(d.partHealth or {}) do ZeD.HealthTab.tintPart(fig, d, name, health) end
        fig:setSkinTone(d.skinTone)
        for name in pairs(d.partHealth or {}) do fig:setPartWounds(name, d.woundsByFigure and d.woundsByFigure[name]) end
        fig.selectedPart = self.part
        -- the controller's mark under a focused part (last frame's rects), then the figure
        for _, pr in ipairs(self._partRects or {}) do self:markStop(pr) end
        fig:drawAt(self, self:ax(LEFT_X + 10), self:ay(TOP_Y + 60), self:au(160), self:au(340))
        self._partRects = {}
        for _, pr in ipairs(fig:getPartRects()) do
            local s = { x = pr.x, y = pr.y, w = pr.w, h = pr.h, id = "part:" .. pr.name, part = pr.name }
            self._partRects[#self._partRects + 1] = s
            self.stops[#self.stops + 1] = s
        end
    end
    -- the one line, and the infection in red when it is there
    local bx = LEFT_X + 200
    local bw = self:au(PAGE_W - 214)
    local body = player:getBodyDamage()
    local female = player:isFemale()
    self:text(self:fit(conditionText(body:getHealth(), female), HW(), bw), self:ax(bx), self:ay(TOP_Y + 55), HW(), INK)
    if body:IsInfected() then
        self:text(self:fit(getText(female and "UI_TIYL_Health_Infected_F" or "UI_TIYL_Health_Infected_M"), T.fontF4, bw),
            self:ax(bx), self:ay(TOP_Y + 84), T.fontF4, DANGER)
    end
    -- the picked part
    local y = TOP_Y + 130
    local bp = self.part and d and d.partByFigure and d.partByFigure[self.part]
    if bp then
        self:text(self:fit(ZeD.partLabel and ZeD.partLabel(self.part) or self.part, T.fontF4, bw), self:ax(bx), self:ay(y), T.fontF4, INK)
        local lines = partLines(bp)
        for i, l in ipairs(lines) do self:text(self:fit(l, HW(), bw), self:ax(bx), self:ay(y + 30 + (i - 1) * 22), HW(), LABEL) end
        if #lines == 0 then self:text(self:fit(getText("UI_TIYL_Health_NoInjuriesHere"), T.fontF2, bw), self:ax(bx), self:ay(y + 30), T.fontF2, DIM) end
    else
        self:text(self:fit(getText("UI_TIYL_Health_ClickToInspect"), T.fontF2, bw), self:ax(bx), self:ay(y), T.fontF2, DIM)
    end
    -- how you feel, what shows
    local ly = TOP_Y + 430
    local lw = self:au(PAGE_W - 48)
    self:text(getText("UI_TIYL_Health_HowYouFeel"), self:ax(LEFT_X + 24), self:ay(ly), T.fontF4, INK)
    ly = ly + 26
    for _, l in ipairs(self:keep("feeling", player, feelingLines, player)) do self:text(self:fit(l, HW(), lw), self:ax(LEFT_X + 24), self:ay(ly), HW(), LABEL); ly = ly + 24 end
    ly = ly + 14
    self:text(getText("UI_TIYL_Health_VisibleInjuries"), self:ax(LEFT_X + 24), self:ay(ly), T.fontF4, INK)
    ly = ly + 26
    local inj = self:keep("injuries", player, injuryLines, player)
    if #inj == 0 then self:text(self:fit(getText("UI_TIYL_Health_NothingWrong"), HW(), lw), self:ax(LEFT_X + 24), self:ay(ly), HW(), DIM) end
    for i, l in ipairs(inj) do
        if ly > BOOK.b - 60 then
            self:text(getText("UI_TIYL_Health_AndMore", tostring(#inj - i + 1)), self:ax(LEFT_X + 24), self:ay(ly), T.fontF2, DIM)
            break
        end
        self:text(self:fit(l, HW(), lw), self:ax(LEFT_X + 24), self:ay(ly), HW(), LABEL)
        ly = ly + 24
    end
end

-- ---------------------------------------------------------------------------
-- DIARY
-- ---------------------------------------------------------------------------
function ZeD_TIYLBook:entries(player)
    if self.archive then return self.archive.entries or {} end
    local rec = J.record(player)
    return rec and rec.entries or {}
end

function ZeD_TIYLBook:drawDiary(player)
    local T = ZeD.T
    local st = self.diary
    if not self.archive then
        if self._fresh then self._fresh = nil; self:reopenKept(player) end
        J.run(st, "prepareDiary")
        J.fixDraft(st, player)
        local b = self._base
        if not b or b.of ~= (st.diaryIsNew and st.diaryDraft or st.diarySelectedId) then self:settle(player) end
    end
    self:heading(getText("UI_TIYL_Journal_DiaryEntries"), LEFT_X, PAGE_W)
    self:heading(getText(self.archive and "UI_TIYL_Journal_PreservedEntry" or "UI_TIYL_Journal_PersonalEntry"), RIGHT_X, PAGE_W)
    local all = self:entries(player)
    local rows = self:keep("diary", player, J.diaryOf, all, nil, all, #all)
    self._diaryRows = rows
    -- (the open entry's place in the mod's list; none while a new entry is being written)
    local cur = nil
    if not st.diaryIsNew then cur = st.diarySelected end
    if not self.diaryCursor then self.diaryCursor = (self.scroll.diary or 0) + 1 end
    local area = { x = LEFT_X + 12, y = TOP_Y + 66, w = PAGE_W - 24, h = BOOK.b - 50 - (TOP_Y + 66) }
    self._rowRects = {}
    local r = self:list("diary", #rows, area, 88, function(i, x, y)
        local e = rows[i]
        local w = self:au(area.w)
        -- (the open entry: a solid step under the paper; the controller's row cursor: the system's highlight)
        if e.index == cur then self:drawRect(x, y, w, self:au(80), 1, ROW_ON.r, ROW_ON.g, ROW_ON.b) end
        local rr = { x = x, y = y, w = w, h = self:au(80), id = "row:" .. tostring(i), row = i }
        self._rowRects[#self._rowRects + 1] = rr
        if self.joyfocus and self.focusId == "list:diary" and self.diaryCursor == i then
            if ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(self, rr.x, rr.y, rr.w, rr.h, self:focusOn("list:diary")) end
        end
        self:text(self:fit(e.title, HW(), w - self:au(20)), x + self:au(10), y + self:au(4), HW(), INK)
        self:text(self:fit(e.line, T.fontF2, w - self:au(20)), x + self:au(10), y + self:au(46), T.fontF2, LABEL)
        self:drawRect(x + self:au(6), y + self:au(78), w - self:au(12), math.max(1, math.floor(self._s)), 1, RULE.r, RULE.g, RULE.b)
    end, true)
    if #rows == 0 then
        self:text(getText(self.archive and "UI_TIYL_Diary_NoEntriesPreserved" or "UI_TIYL_Diary_NoEntriesFiled"),
            self:ax(LEFT_X + 22), self:ay(TOP_Y + 66), HW(), DIM)
    end
    -- the open entry: its date and number, its time and place, then its title and text in the boxes
    local e = (st.diaryIsNew and st.diaryDraft) or (st.diarySelected and all[st.diarySelected]) or nil
    local show = e ~= nil
    local x = RIGHT_X + 22
    local w = PAGE_W - 44
    if e then
        self:text(self:fit(J.defaultTitle(e), HW(), self:au(w)), self:ax(x), self:ay(TOP_Y + 63), HW(), INK)
        self:text(self:fit(getText("UI_TIYL_Diary_TimeLocationDash", tostring(e.time or ""), J.placeShown(e.location)), T.fontF2, self:au(w)),
            self:ax(x), self:ay(TOP_Y + 104), T.fontF2, LABEL)
        self:text(upper(getText("UI_TIYL_Diary_EntryTitle")), self:ax(x), self:ay(TOP_Y + 142), T.fontF1, LABEL)
    end
    self:placeBox(self.titleBox, show, x, TOP_Y + 164, w, 32, "box:title")
    self:placeBox(self.bodyBox, show, x, TOP_Y + 208, w, BOOK.b - 40 - (TOP_Y + 208), "box:text")
end

-- a text box at its place on the page, a controller stop while it shows
function ZeD_TIYLBook:placeBox(b, show, ax, ay, aw, ah, id)
    if not b then return end
    if show then
        local x, y, w, h = self:ax(ax), self:ay(ay), self:au(aw), self:au(ah)
        if b.x ~= x then b:setX(x) end
        if b.y ~= y then b:setY(y) end
        if b.width ~= w then b:setWidth(w) end
        if b.height ~= h then b:setHeight(h) end
        local s = { x = x, y = y, w = w, h = h, id = id, box = b }
        self.stops[#self.stops + 1] = s
        self:markStop(s)
    end
    if b:getIsVisible() ~= show then b:setVisible(show) end
end

-- the open entry's text boxes hide on every other page
function ZeD_TIYLBook:hideBoxes()
    for _, b in ipairs({ self.titleBox, self.bodyBox }) do
        if b and b:getIsVisible() then
            if b._entry and b._entry:isFocused() then b._entry:unfocus() end
            b:setVisible(false)
        end
    end
end

-- true while the player types in the diary (keys belong to the box then)
function ZeD_TIYLBook:typing()
    for _, b in ipairs({ self.titleBox, self.bodyBox }) do
        if b and b._entry and b:getIsVisible() and b._entry:isFocused() then return true end
    end
    return false
end

-- (Dec 22 2026: Close, New entry and a pick of another row lost an entry not saved yet.) Its words are kept for the
-- character while the game runs and put back when that entry shows again: self.kept = { player, at (the entry last left
-- unsaved), words = { ["new"] or an entry's id = { title, text, and a new one's date, time and place } } }. A save or a
-- delete drops them; the mod's record holds only what was saved.
function ZeD_TIYLBook:keptFor(player)
    if not self.kept or self.kept.player ~= player then self.kept = { player = player, words = {} } end
    return self.kept
end

-- the boxes' words against the open entry as it was loaded (self._base): kept when they differ
function ZeD_TIYLBook:keepWords()
    local st, b = self.diary, self._base
    if not (st and b) then return end
    local title, text = st.diaryTitleEditor:getText(), st.diaryEditor:getText()
    local k = self:keptFor(b.player)
    if title == b.title and text == b.text then k.words[b.key] = nil; return end
    local d = b.draft
    k.words[b.key] = { title = (title ~= b.title) and title or nil, text = text,
        date = d and d.date, time = d and d.time, location = d and d.location }
    k.at = b.key
end

-- an entry was just loaded into the boxes: note it as it is, then put its kept words back (said: the strip's line stays)
function ZeD_TIYLBook:settle(player, said)
    local st = self.diary
    local d = st.diaryIsNew and st.diaryDraft or nil
    local id = not st.diaryIsNew and st.diarySelectedId or nil
    self._base = nil
    if not (player and (d or id)) then return end
    local key = d and "new" or tostring(id)
    local w = not player:isDead() and self:keptFor(player).words[key] or nil
    -- (a new entry keeps when and where its words were begun; its number is the mod's, now)
    if w and d then
        d.date, d.time, d.location = w.date, w.time, w.location
        st.diaryTitleEditor:setText(J.defaultTitle(d))
    end
    self._base = { key = key, of = d or id, draft = d, player = player,
        title = st.diaryTitleEditor:getText(), text = st.diaryEditor:getText() }
    if not w then return end
    if w.title then st.diaryTitleEditor:setText(w.title) end
    st.diaryEditor:setText(w.text)
    if not said then st.diaryStatus = tr("UI_ZeD_Cm_NotSaved") end
end

-- the Diary's first draw after the book opens: on the entry last left unsaved (the mod opens the newest one)
function ZeD_TIYLBook:reopenKept(player)
    local k = self.kept
    if not k or k.player ~= player or player:isDead() then return end
    local at = (k.at and k.words[k.at]) and k.at or "new"
    -- (that one saved since: any other still waiting, or its words would sit there unseen)
    if not k.words[at] then
        at = nil
        for key in pairs(k.words) do at = key; break end
        if not at then return end
    end
    if at == "new" then J.run(self.diary, "newDiaryEntry"); return end
    for i, e in ipairs(self:entries(player)) do
        if tostring(e.id or "") == at then J.run(self.diary, "selectDiaryEntry", i, e.id); return end
    end
end

-- the diary's actions, all the mod's own methods (TIYL_Journal.lua J.diaryState)
function ZeD_TIYLBook:diaryDo(what, arg)
    self._data = nil    -- (what it does shows at once)
    local st = self.diary
    local player = getSpecificPlayer(self.playerNum)
    if what == "select" then
        local row = self._diaryRows and self._diaryRows[arg]
        if row then
            self:keepWords()
            if J.run(st, "selectDiaryEntry", row.index, row.id) and not self.archive then self:settle(player) end
            sound("UISelectListItem")
        end
    elseif what == "new" then
        self:keepWords()
        if J.run(st, "newDiaryEntry") then J.fixDraft(st, player); self:settle(player) end
        sound()
    elseif what == "save" then
        local b = self._base
        if J.run(st, "saveDiaryEntry") then
            J.fixDraft(st, player)
            if b then self:keptFor(b.player).words[b.key] = nil end
            self:settle(player, true)
        end
        sound()
    elseif what == "delete" then
        local b = self._base
        if J.run(st, "deleteDiaryEntry") and b then self:keptFor(b.player).words[b.key] = nil end
        -- (the mod leaves no draft after a delete; a new one is ready, its words kept)
        local said = st.diaryStatus
        if J.run(st, "newDiaryEntry") then J.fixDraft(st, player); self:settle(player, true) end
        st.diaryStatus = said
        sound()
    end
end

-- ---------------------------------------------------------------------------
-- THE TABS AND THE STRIP
-- ---------------------------------------------------------------------------
-- (the director, Dec 1 2026: the tab words stacked, one letter under the next, in ZeD's regular type; the game
-- cannot turn text on its side, and stacked letters read in every language, Chinese and Japanese included)
local _letters = {}
local function lettersOf(word)
    local t = _letters[word]
    if t then return t end
    t = {}
    local up = string.upper(word)
    for k = 1, #up do
        local ch = up:sub(k, k)
        if ch ~= " " then t[#t + 1] = ch end   -- (a space between two words is a short gap, below)
    end
    _letters[word] = t
    return t
end

function ZeD_TIYLBook:drawTabs()
    local T = ZeD.T
    self._tabs = {}
    for i, p in ipairs(PAGES) do
        local r = { x = self:ax(TAB.x), y = self:ay(TAB.y[i] - (TAB.h - TAB.artH) / 2), w = self:au(TAB.w), h = self:au(TAB.h), page = i }
        self._tabs[i] = r
        local letters = lettersOf(getText(p.key))
        local n = math.max(1, #letters)
        local roomH, roomW = r.h - self:au(10), r.w - self:au(8)
        -- the largest face whose stacked letters fit the tab (a letter's step is most of its line: capitals have
        -- no descenders to keep room for); past the smallest face, the steps close up to fit
        local f, step = T.fontF5, nil
        for _, cand in ipairs({ T.fontF1, T.fontF3, T.fontF5 }) do
            if cand then
                local st = math.floor(fh(cand) * 0.82)
                local wide = 0
                for _, ch in ipairs(letters) do wide = math.max(wide, ZeD.TM:MeasureStringX(cand, ch)) end
                if st * n <= roomH and wide <= roomW then f, step = cand, st; break end
            end
        end
        if not step then step = math.max(1, math.floor(roomH / n)) end
        local on = i == self.page
        local c = on and INK or TABINK
        local top = r.y + (r.h - step * n) / 2 - (fh(f) - step) / 2
        local cx = r.x + r.w / 2
        for k, ch in ipairs(letters) do
            local lw = ZeD.TM:MeasureStringX(f, ch)
            -- (the director, Dec 1: the tab letters bolder: each drawn twice, the second a pixel or two right)
            local lx, ly = math.floor(cx - lw / 2), math.floor(top + (k - 1) * step)
            self:text(ch, lx, ly, f, c)
            self:text(ch, lx + math.max(1, math.floor(self._s * 0.6)), ly, f, c)
        end
        -- (the open tab: its word in the ink with a solid rule down its left side; no wash)
        if on then
            local rw = math.max(2, math.floor(2 * self._s))
            self:drawRect(r.x + self:au(2), r.y + (r.h - step * n) / 2, rw, step * n, 1, INK.r, INK.g, INK.b)
        end
    end
end

local _band = { buttons = {}, lead = {} }
local function btn(t, i, id, label, variant, self)
    local b = t[i] or {}
    t[i] = b
    b.id, b.label, b.variant = id, ZeD.btnCase(label), variant
    b.focus = self:focusOn("btn:" .. id)
    b.pressed = self._down == "btn:" .. id
    b.disabled = nil
    return b
end

function ZeD_TIYLBook:drawStrip()
    local spec = _band
    for k in pairs(spec.buttons) do spec.buttons[k] = nil end
    for k in pairs(spec.lead) do spec.lead[k] = nil end
    spec.question, spec.status, spec.win = nil, nil, self
    local diary = self.page == 4 and not self.archive
    local dead = (getSpecificPlayer(self.playerNum) == nil) or getSpecificPlayer(self.playerNum):isDead()
    if diary and self._askDelete then
        -- (a delete cannot be undone: the band asks first, as every ZeD band does)
        spec.question = tr("UI_ZeD_TIYLJ_DeleteAsk")
        btn(spec.buttons, 1, "cancel", getText("UI_Cancel"), nil, self)
        btn(spec.buttons, 2, "delete", getText("UI_TIYL_Diary_DeleteEntry"), "danger", self)
    elseif diary then
        local st = self.diary
        if st.diaryStatus then
            local kept = st.diaryStatus == tr("UI_ZeD_Cm_NotSaved")
            spec.status = { text = st.diaryStatus, color = kept and ZeD.T.warning or ZeD.T.positive }
        end
        if not st.diaryIsNew and st.diarySelected and not dead then btn(spec.lead, 1, "ask", getText("UI_TIYL_Diary_DeleteEntry"), nil, self) end
        btn(spec.buttons, 1, "close", getText("UI_TIYL_Common_Close"), nil, self)
        btn(spec.buttons, 2, "new", getText("UI_TIYL_Diary_NewEntry"), nil, self).disabled = dead or nil
        btn(spec.buttons, 3, "save", getText("UI_TIYL_Diary_SaveEntry"), "primary", self).disabled = dead or nil
    else
        btn(spec.buttons, 1, "close", getText("UI_TIYL_Common_Close"), "primary", self)
    end
    local x, w = self:ax(BOOK.l), self:au(BOOK.r - BOOK.l)
    local _, rects = ZeD.Molecules.drawBand(self, x, self:ay(STRIP_Y), w, spec)
    -- (the strip's buttons are stops: lead first, then the rest left to right)
    for _, set in ipairs({ rects.lead or {}, rects.buttons or {} }) do
        for _, r in pairs(set) do
            self.stops[#self.stops + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, id = "btn:" .. tostring(r.id), btn = r.id }
        end
    end
    self._strip = rects
end

function ZeD_TIYLBook:press(id)
    if id == "close" then J.closeBook(self.playerNum); return end
    if id == "cancel" then self._askDelete = nil; sound(); return end
    if id == "ask" then self._askDelete = true; sound(); self.focusId = "btn:cancel"; return end
    if id == "delete" then self._askDelete = nil; self:diaryDo("delete"); self.focusId = nil; return end
    local dead = getSpecificPlayer(self.playerNum) == nil or getSpecificPlayer(self.playerNum):isDead()
    if dead then return end
    if id == "new" then self:diaryDo("new") elseif id == "save" then self:diaryDo("save") end
end

-- ---------------------------------------------------------------------------
-- DRAW
-- ---------------------------------------------------------------------------
-- the book's art, its tabs drawn back narrower (TAB.w) from the art's own tabs
function ZeD_TIYLBook:drawBookArt()
    local tex, sc = self.tex, self._s
    local tw, th = tex:getWidth(), tex:getHeight()
    local fx, fy = tw / AW, th / AH          -- (the texture's pixels per art pixel, in case it loads at another size)
    -- everything left of CUT: the cover and pages
    self:drawSubTexture(tex, 0, 0, CUT * fx, AH * fy, self._ix, self._iy, CUT * sc, AH * sc, 1, 1, 1, 1)
    -- one strip of a tab (art x sx, sw wide) drawn at art x dx, dw wide, from art y sy (sh tall) to art y dy (dh
    -- tall): its top and bottom ends as they are (their cut corners), a one-pixel row of the middle stretched
    local function strip(sx, sw, dx, dw, sy, sh, dy, dh)
        local cv = TAB_CAPV
        local X, W = self._ix + dx * sc, dw * sc
        self:drawSubTexture(tex, sx * fx, sy * fy, sw * fx, cv * fy, X, self._iy + dy * sc, W, cv * sc, 1, 1, 1, 1)
        self:drawSubTexture(tex, sx * fx, (sy + sh / 2) * fy, sw * fx, 1 * fy, X, self._iy + (dy + cv) * sc, W,
            (dh - 2 * cv) * sc, 1, 1, 1, 1)
        self:drawSubTexture(tex, sx * fx, (sy + sh - cv) * fy, sw * fx, cv * fy, X, self._iy + (dy + dh - cv) * sc, W,
            cv * sc, 1, 1, 1, 1)
    end
    local right = TAB.x + TAB.w
    local bodyW = right - TAB_CAP - CUT
    for _, ty in ipairs(TAB.y) do
        local sy, sh = ty, TAB.artH + 1                        -- (the art's tab, row for row: 146..248 and so on)
        local dh = TAB.h + 1
        local dy = sy - (dh - sh) / 2
        strip(TAB_BASE, CUT - TAB_BASE, TAB_BASE, CUT - TAB_BASE, sy, sh, dy, dh)   -- its base at the cover's edge
        if bodyW > 0 then strip(CUT + 8, 1, CUT, bodyW, sy, sh, dy, dh) end           -- its body, narrower
        strip(TAB_ART_R - TAB_CAP, TAB_CAP, right - TAB_CAP, TAB_CAP, sy, sh, dy, dh)   -- its cut-cornered end
    end
end

function ZeD_TIYLBook:prerender()
    if not ZeD.T then return end
    local ok, err = pcall(self.layout, self)
    if not ok then ZeD.logOnce("tiyl journal book", err); J.closeBook(self.playerNum); return end
    self.stops, self._lists, self._figRect = {}, {}, nil
    self:drawRect(0, 0, self.width, self.height, DESK.a, DESK.r, DESK.g, DESK.b)
    if self.tex then self:drawBookArt() end
    local player = getSpecificPlayer(self.playerNum)
    if self.archive == nil and player == nil then J.closeBook(self.playerNum); return end
    local drawn, derr = pcall(function()
        if self.page == 1 then self:drawLife(player)
        elseif self.page == 2 then self:drawMilestones(player)
        elseif self.page == 3 then self:drawHealth(player)
        else self:drawDiary(player) end
    end)
    if not drawn then ZeD.logOnce("tiyl journal page " .. tostring(self.page), derr) end
    if self.page ~= 4 then self:hideBoxes() end
    self:placeFigure(player)
    self:drawTabs()
    self:drawStrip()
    ZeD.Atoms.popCloseDraw(self, math.floor(self:ax(CLOSE_AT.x)), math.floor(self:ay(CLOSE_AT.y)))
    -- (the controller lands on the page's first stop; a stop gone from the page gives way to the first)
    if self.joyfocus then
        local found = false
        for _, s in ipairs(self.stops) do if s.id == self.focusId then found = true; break end end
        if not found then self.focusId = self.stops[1] and self.stops[1].id or nil end
    end
end

function ZeD_TIYLBook:render()
    ISPanelJoypad.render(self)
    -- (the hand of the controller's mark, after everything the book drew)
    if self.joyfocus and ZeD.Focus and ZeD.Focus.drawOverlay then pcall(ZeD.Focus.drawOverlay, self, self) end
end

function ZeD_TIYLBook:update()
    ISPanelJoypad.update(self)
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    self.joyfocus = (jd and jd.focus == self) and jd or (J.qaJoy and self or nil)
end

-- ---------------------------------------------------------------------------
-- MOVING ABOUT
-- ---------------------------------------------------------------------------
function ZeD_TIYLBook:setPage(i)
    -- (wrapped by hand: Kahlua's % keeps a negative sign, so (0 - 1) % 4 would be -1)
    if i < 1 then i = #PAGES elseif i > #PAGES then i = 1 end
    if i == self.page then return end
    self.page = i
    self._data = nil
    self._askDelete = nil
    self.focusId = nil
    sound("UISelectListItem")
end

-- the stop under the controller, and the nearest stop in a direction (dx, dy one of -1, 0, 1)
function ZeD_TIYLBook:stopById(id)
    for _, s in ipairs(self.stops or {}) do if s.id == id then return s end end
    return nil
end
function ZeD_TIYLBook:moveFocus(dx, dy)
    local cur = self:stopById(self.focusId)
    if not cur then
        if self.stops[1] then self.focusId = self.stops[1].id; return true end
        return false
    end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore = nil, nil
    for _, s in ipairs(self.stops) do
        if s ~= cur then
            local sx, sy = s.x + s.w / 2, s.y + s.h / 2
            local along = (sx - cx) * dx + (sy - cy) * dy          -- (how far in the direction asked)
            local across = math.abs((sx - cx) * dy) + math.abs((sy - cy) * dx)
            if along > 1 then
                local score = along + across * 2
                if not bestScore or score < bestScore then best, bestScore = s, score end
            end
        end
    end
    if best then self.focusId = best.id; sound("UISelectListItem"); return true end
    return false
end

-- Up or Down on the focused stop: a list turns (the diary moves its row cursor) before the hand leaves it
function ZeD_TIYLBook:vertical(d)
    local s = self:stopById(self.focusId)
    if s and s.list == "diary" then
        local n = #(self._diaryRows or {})
        local c = (self.diaryCursor or ((self.scroll.diary or 0) + 1)) + d
        if c >= 1 and c <= n then
            self.diaryCursor = c
            local L = self._lists.diary
            local first = self.scroll.diary or 0
            if L and c > first + L.per then self.scroll.diary = c - L.per end
            if c <= first then self.scroll.diary = c - 1 end
            sound("UISelectListItem")
            return
        end
    elseif s and s.list then
        if self:turnList(s.list, d) then return end
    end
    self:moveFocus(0, d)
end

function ZeD_TIYLBook:activate()
    local s = self:stopById(self.focusId)
    if not s then return end
    if s.btn then self:press(s.btn)
    elseif s.part then self.part = s.part; sound()
    elseif s.box then
        -- (a read-only box takes no typing: a preserved journal, or the dead)
        local ok, editable = pcall(function() return s.box._entry:isEditable() end)
        if ok and editable and ZeD.Keyboard and ZeD.Keyboard.edit then ZeD.Keyboard.edit(s.box, self.playerNum) end
    elseif s.list == "diary" then self:diaryDo("select", self.diaryCursor or ((self.scroll.diary or 0) + 1))
    end
end

-- ---------------------------------------------------------------------------
-- MOUSE AND KEYS
-- ---------------------------------------------------------------------------
function ZeD_TIYLBook:hitStrip(x, y)
    for _, s in ipairs(self.stops or {}) do if s.btn and inRect(s, x, y) then return s.btn end end
    return nil
end
function ZeD_TIYLBook:onMouseDown(x, y)
    -- (a click off the text boxes ends the typing: the book's keys are its own again)
    for _, tb in ipairs({ self.titleBox, self.bodyBox }) do
        if tb and tb._entry and tb._entry:isFocused() then tb._entry:unfocus() end
    end
    if ZeD.Atoms.popCloseDown(self, x, y) then return true end   -- (the close box: it closes on the release)
    local b = self:hitStrip(x, y)
    if b then
        -- (a greyed button takes no press)
        for _, e in ipairs(_band.buttons) do if e.id == b and e.disabled then return true end end
        self._down = "btn:" .. b; return true
    end
    for _, r in ipairs(self._tabs or {}) do if inRect(r, x, y) then self:setPage(r.page); return true end end
    if self.page == 3 then
        for _, r in ipairs(self._partRects or {}) do if inRect(r, x, y) then self.part = r.part; sound(); return true end end
    end
    if self.page == 4 then
        for _, r in ipairs(self._rowRects or {}) do
            if inRect(r, x, y) then self.diaryCursor = r.row; self:diaryDo("select", r.row); return true end
        end
    end
    return true
end
function ZeD_TIYLBook:onMouseUp(x, y)
    local shut, held = ZeD.Atoms.popCloseUp(self, x, y)
    if shut then J.closeBook(self.playerNum); return true end
    if held then return true end
    local down = self._down
    self._down = nil
    local b = self:hitStrip(x, y)
    if down and b and down == "btn:" .. b then self:press(b) end
    return true
end
function ZeD_TIYLBook:onMouseUpOutside(x, y) ZeD.Atoms.popCloseUp(self, x, y); self._down = nil end
-- the wheel turns the list under the pointer a row at a time
function ZeD_TIYLBook:onMouseWheel(del)
    local mx, my = self:getMouseX(), self:getMouseY()
    for _, s in ipairs(self.stops or {}) do
        if s.list and inRect(s, mx, my) then self:turnList(s.list, del > 0 and 1 or -1); return true end
    end
    return true
end

-- a key that sets the game's speed (SpeedControlsHandler, single player only): the open book is the pause, so these stop here
-- (QA's hunt c39-B2, Dec 22 2026; as the guide's book)
local SPEED_KEYS = { "PAUSE", "NORMAL_SPEED", "FAST_FORWARD_X1", "FAST_FORWARD_X2", "FAST_FORWARD_X3" }
local function speedKey(key)
    if isClient() then return false end
    local core = getCore()
    for _, id in ipairs(SPEED_KEYS) do if core:isKey(KeybindId[id], key) then return true end end
    return core:isKey("Step Forward", key)
end
function ZeD_TIYLBook:isKeyConsumed(key)
    if key == Keyboard.KEY_ESCAPE then return true end
    local ok, speed = pcall(speedKey, key)
    return ok and speed == true
end
function ZeD_TIYLBook:onKeyPress(key)
    if self:typing() then return end
    if key == Keyboard.KEY_ESCAPE then J.closeBook(self.playerNum); GameKeyboard.eatKeyPress(key)
    elseif key == Keyboard.KEY_LEFT or key == Keyboard.KEY_PRIOR then self:setPage(self.page - 1)
    elseif key == Keyboard.KEY_RIGHT or key == Keyboard.KEY_NEXT then self:setPage(self.page + 1)
    elseif key == Keyboard.KEY_HOME then self:setPage(1) end
end

-- the controller (the guide's book's map): LB / RB the tabs, D-pad the stops, A presses, Y Life, B closes, and Start in
-- single player (the open book is the pause: the game answered Start with Play, and ran again behind the pages. Dec 22 2026)
function ZeD_TIYLBook:onGainJoypadFocus(jd) self.joyfocus = jd end
function ZeD_TIYLBook:onLoseJoypadFocus(jd) self.joyfocus = nil end
function ZeD_TIYLBook:onJoypadDown(button, jd)
    if isClient() and ZeD.padStart and ZeD.padStart(button, jd, self.playerNum) then return end
    if button == Joypad.BButton or button == Joypad.Start then
        if self._askDelete then self._askDelete = nil; sound() else J.closeBook(self.playerNum) end
    elseif button == Joypad.LBumper then self:setPage(self.page - 1)
    elseif button == Joypad.RBumper then self:setPage(self.page + 1)
    elseif button == Joypad.YButton then self:setPage(1)
    elseif button == Joypad.AButton then self:activate() end
end
function ZeD_TIYLBook:onJoypadDirLeft() if not self:moveFocus(-1, 0) then self:setPage(self.page - 1) end end
function ZeD_TIYLBook:onJoypadDirRight() if not self:moveFocus(1, 0) then self:setPage(self.page + 1) end end
function ZeD_TIYLBook:onJoypadDirUp() self:vertical(-1) end
function ZeD_TIYLBook:onJoypadDirDown() self:vertical(1) end

-- ---------------------------------------------------------------------------
-- ENTRY (the hook in TIYL_Journal.lua sends the mod's ways in here)
-- ---------------------------------------------------------------------------
--- Open player pn's journal: the living one (archive nil) or a preserved one (its item's TIYLArchive), on Life.
--- The game pauses while it is open and its "Game Paused" box is hidden, as for the guide's book.
function J.openBook(pn, archive)
    pn = pn or 0
    local bk = J.books[pn]
    if not bk then
        bk = ZeD_TIYLBook:new(pn)
        bk:initialise()
        bk:instantiate()
        J.books[pn] = bk
    end
    if not bk:isReallyVisible() or bk.archive ~= archive then
        bk:keepWords()   -- (a preserved journal opened over the living one)
        bk._base, bk._fresh, bk._data = nil, true, nil
        -- (the figure copies what is worn when it is given its character: given again at each opening, or it keeps the
        -- clothes of the first one. QA's hunt c48-B6, Dec 22 2026)
        if bk.figure then bk.figure._chr = nil end
        bk.archive = archive
        bk.page, bk.scroll, bk.part, bk.focusId, bk.diaryCursor, bk._askDelete, bk._hd = 1, {}, nil, nil, nil, nil, nil
        bk.diary = J.diaryState(pn, archive, function() return bk.titleBox end, function() return bk.bodyBox end)
        if archive then
            -- (a past life: its newest entry open, read only)
            local n = #(archive.entries or {})
            bk.diary.diaryTitleEditor:setEditable(false)
            bk.diary.diaryEditor:setEditable(false)
            if n > 0 then J.run(bk.diary, "selectDiaryEntry", n) end
        end
    end
    if not bk:isReallyVisible() then
        bk:setVisible(true)
        bk:addToUIManager()
        bk:setAlwaysOnTop(true)   -- (QA Dec 1: as the guide's book: a HUD button sat over the strip's Close at 1280x800)
        pcall(setGameSpeed, 0)
        -- (split view: the first book to open keeps the game's own paused-notice setting; the last to close puts it back)
        if J._pausedMsg == nil then pcall(function() J._pausedMsg = UIManager.isShowPausedMessage() end) end
        pcall(function() UIManager.setShowPausedMessage(false) end)
    end
    bk:bringToTop()
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if jd then
        if jd.focus ~= bk then bk._prevFocus = jd.focus end
        jd.focus = bk
        jd.activeWhilePaused = true
        updateJoypadFocus(jd)
    end
    return bk
end

--- True while player pn's book is open (on that archive, or on the living journal when archive is nil).
function J.isBookOpen(pn, archive)
    local bk = J.books[pn or 0]
    return bk ~= nil and bk:isReallyVisible() and bk.archive == archive
end

--- True while player pn types in the diary.
function J.typing(pn)
    local bk = J.books[pn or 0]
    return bk ~= nil and bk:isReallyVisible() and bk:typing()
end

--- Close player pn's book: the game runs again, its "Game Paused" box as it was, the controller back where it was.
function J.closeBook(pn)
    local bk = J.books[pn or 0]
    if not (bk and bk:isReallyVisible()) then return end
    bk:keepWords()   -- (every way out comes here: Close, the close box, Escape, B and the mod's own key)
    bk:hideBoxes()
    if bk.figure then bk.figure:setVisible(false) end
    bk:setVisible(false)
    bk:removeFromUIManager()
    J._closedAt = getTimestampMs()
    -- (split view: the game runs again only when no other player's book is still open)
    local other = false
    for opn, ob in pairs(J.books) do if opn ~= (pn or 0) and ob:isReallyVisible() then other = true end end
    if not other then
        if J._pausedMsg ~= nil then pcall(function() UIManager.setShowPausedMessage(J._pausedMsg) end); J._pausedMsg = nil end
        pcall(setGameSpeed, 1)
    end
    local jd = JoypadState and JoypadState.players and JoypadState.players[(pn or 0) + 1]
    if jd then
        jd.focus = bk._prevFocus
        bk._prevFocus = nil
        updateJoypadFocus(jd)
    end
end

function J.closeAll()
    for pn in pairs(J.books) do J.closeBook(pn) end
end

-- Escape (the prompts' key hook asks first): an open book closes and the game's pause menu stays shut; the press
-- that just closed it from the book's own key handler is taken too
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
-- (split view: Escape is the keyboard's, so only the first player's window takes it)
ZeD.EscapeTakers.tiylJournal = function()
    for pn, bk in pairs(J.books) do
        if pn == 0 and bk:isReallyVisible() then
            if bk:typing() then return false end
            J.closeBook(pn)
            return true
        end
    end
    return J._closedAt ~= nil and (getTimestampMs() - J._closedAt) < 300
end
