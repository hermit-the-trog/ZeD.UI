-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Looks.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE KENTUCKY ID RECORD (the looks). Client; an organism, the "tiylLooks" view of the desk, full
-- screen. It stands in for the mod's TIYLAppearanceSkin, which redraws the game's looks screen onto its ID record
-- while a hometown's character is made with the mod's Custom appearance option on.
--
-- The director's call (Dec 1 2026, B): ZeD's own Looks window's parts go into the mod's form. So this is ZeD's Looks
-- window (ZeD_MainMenuLooks.lua: its rows, swatches, clothing rows, the 3D figure with its turn and pose buttons,
-- its outfits and its rules, all on the game's own looks screen as the engine), laid out on the mod's art:
--   the mod's:  the diner table, the trait form under the record (drawn solid: the mod drew it see-through), the ID
--               record at the mod's place and size, and its boxes: box 1 the character (name, sex, body, hair, beard,
--               voice), box 2 the clothing, the photo the figure; the record's stamp under the photo (Approved /
--               Incomplete) and the mod's words for the buttons and the sex row (UI_TIYL_Appearance_*).
--   ZeD's:      every row and control in the boxes (two of ZeD's list boxes, each scrolling on its own), the figure's
--               frame and buttons, the band at the foot (Back to assessment, Filed records, New applicant, File
--               record and begin), the controller's walk and mark.
-- The mod's fourth box (its buttons on the record) stays as art: the buttons are in ZeD's band at the foot.
-- Over the record everything draws in ZeD's Light colors with no list well or figure well of ZeD's (the director,
-- Dec 1 2026: the art has its own backgrounds); the drop-down boxes, swatches and name fields keep Light's own
-- faces. The band at the foot draws in the player's theme.
--
-- Controller: as ZeD's Looks window: the D-pad walks the rows of both boxes, the figure's buttons and the band; A
-- takes a row (a list, a swatch, a tick); LB / RB turn the figure; X New applicant; Y Filed records; B Back.
-- ============================================================================
require "ZeD/ModSupport/TIYL_Screen"
require "ZeD/ZeD_MainMenuLooks"

local Z = ZeD and ZeD.TIYL
if not (Z and Z.modOn and Z.modOn() and ZeD_TIYLScreen and ZeD_MMLooks) then return end

local MM = ZeD.MainMenu

local ART = "media/textures/ui/TIYL_Kentucky_ID_Record.png"
local TABLE = "media/textures/ui/TIYL_Diner_Table.png"
local UNDER = "media/textures/ui/TIYL_Trait_Assessment_Underlay.png"
local ART_W, ART_H = 2048, 1208
local UNDER_W, UNDER_H = 1719, 989
-- the record's boxes on its art, x y w h (the mod's BOX1_RECT, BOX2_RECT, PHOTO_RECT)
-- (QA Dec 1: box 2's heading, "Identification At Time of Photograph:", runs to two lines and ends at y 292 on the
-- art; the mod's rect starts at 270, so ZeD's rows covered its second line: box 2 starts below it)
local BOX1, BOX2, PHOTO = { 145, 286, 496, 817 }, { 656, 300, 480, 803 }, { 1327, 162, 598, 596 }

local function looks() local m = MainScreen and MainScreen.instance; return m and m.charCreationMain end
-- vanilla's label without its trailing colon (as ZeD's Looks window reads its row names)
local function label(key) return (tostring(getText(key) or ""):gsub(":%s*$", "")) end

-- ============================================================================
ZeD_TIYLLooks = ZeD_MMLooks:derive("ZeD_TIYLLooks")

function ZeD_TIYLLooks:new()
    local o = ZeD_MMLooks.new(self)
    o.kind = "tiylLooks"
    o.tiylFull = true      -- (ThisIsYourLife.lua: pop-ups and the wheel use the whole screen)
    o.scrolls = { a = 0, b = 0 }
    o.onArt = true         -- (no list well or figure well of ZeD's over the record: MM.ui.insetBox)
    return o
end

-- the full-screen page's own: its place, its lift over the desk, its foot
ZeD_TIYLLooks.place = ZeD_TIYLScreen.place
ZeD_TIYLLooks.stripH = ZeD_TIYLScreen.stripH
ZeD_TIYLLooks.footH = ZeD_TIYLScreen.footH
ZeD_TIYLLooks.hoverHelp = ZeD_TIYLScreen.hoverHelp
ZeD_TIYLLooks.drawFoot = ZeD_TIYLScreen.drawFoot

function ZeD_TIYLLooks:onShow()
    ZeD_MMLooks.onShow(self)   -- (dresses for the job, the game's 3D figure moves in here)
    Z.closeModScreens()
    Z.lift(self)
    self.scrolls = { a = 0, b = 0 }
end

-- no window frame here: the page has no title bar or close box (ZeD_Window's update watches those)
function ZeD_TIYLLooks:update() ISPanel.update(self) end

-- the record's place and size (the mod's artLayout: 80 percent of the room above ZeD's foot)
function ZeD_TIYLLooks:artLayout()
    local foot = self:footH()
    local s = math.min(self.width * 0.80 / ART_W, (self.height - foot) * 0.80 / ART_H)
    local w, h = ART_W * s, ART_H * s
    return { x = (self.width - w) / 2, y = (self.height - foot - h) / 2, w = w, h = h, s = s }
end
local function onArt(a, r) return a.x + r[1] * a.s, a.y + r[2] * a.s, r[3] * a.s, r[4] * a.s end

-- the rows split between the record's two boxes: the character first, the clothing (from its heading on) second
function ZeD_TIYLLooks:splitRows()
    local rows = self:rowsNow()
    local cloth = label("UI_characreation_clothing")
    local a, b = {}, {}
    local into = a
    local sexWord = getText("IGUI_char_Sex")
    for _, r in ipairs(rows) do
        if r.kind == "header" and r.text == cloth then into = b end
        -- (the sex row in the mod's own word for it)
        if r.kind == "combo" and r.label == sexWord then r.label = getText("UI_TIYL_Appearance_Sex") end
        into[#into + 1] = r
    end
    return a, b
end

-- one of the two lists: ZeD's Options rows (ZeD_MMOptions.drawRows) with this list's scroll and its own names for
-- the controller's stops ("orowa:3"), each stop given its place on the page so the D-pad can walk both lists
-- (not drawBox: that is ZeD's Looks window's own, a clothing row's list box)
function ZeD_TIYLLooks:drawPart(key, x, y, w, h, rows)
    local pre = "orow" .. key .. ":"
    local mine = self.focusId
    local f = tostring(mine or "")
    -- (drawRows marks the row whose stop is "orow:<n>": this list's own stop, under the name drawRows gives it)
    -- (the clothing row's control under the pad, ZeD_MMLooks:clothCol, is kept against the focus's name: renamed with
    -- it both ways, or the two names reset it every frame and Right never left the item box: QA Dec 1)
    if f:sub(1, #pre) == pre then
        self.focusId = "orow:" .. f:sub(#pre + 1)
        if self._clothFor == f then self._clothFor = self.focusId end
    elseif f:sub(1, 4) == "orow" then self.focusId = nil end
    local kind = self.kind
    self.kind = kind .. key            -- (the list's pointer boxes and scroll bar by their own names)
    self.scroll = self.scrolls[key] or 0
    local n0 = #self._specs
    -- (the clothing box is narrow on the record. QA Dec 1, 1280x800: a fixed 30 percent name column cut the slot names
    -- and left the item names cut too. The name column is now as wide as the longest slot name in this language
    -- (measured) when the controls still have room beside it; else each name stands on its own line over its row's
    -- controls, which then take the row's whole width: ZeD_MMOptions.drawRows' labelAbove)
    self.labelShare, self.labelAbove = nil, nil
    if key == "b" then
        local T = ZeD.T
        local f2 = T.fontF2
        local inner = w - T.px(2) - T.sp.scrollbarW
        local longest = 0
        for _, r in ipairs(rows) do
            if r.kind ~= "header" and r.label then longest = math.max(longest, MM.textW(f2, tostring(r.label))) end
        end
        local lw = longest + T.px(30)
        if inner > 0 and inner - lw - T.px(22) >= T.px(260) then self.labelShare = lw / inner else self.labelAbove = true end
    end
    ZeD_MMOptions.drawRows(self, x, y, w, h, rows, nil, false)
    self.labelShare, self.labelAbove = nil, nil
    self.scrolls[key] = self.scroll
    self.kind = kind
    -- (a clothing row that took the focus during the draw, or kept it, goes back under the list's own name)
    if self._clothFor ~= nil and self._clothFor == self.focusId and self.focusId ~= mine then self._clothFor = mine end
    self.focusId = mine
    local L = self._list
    self._boxes = self._boxes or {}
    self._boxes[key] = { x = L.x, y = L.y, w = L.w, h = L.h }
    for i = n0 + 1, #self._specs do
        local s = self._specs[i]
        if s.listRow and s.id and s.id:sub(1, 5) == "orow:" then
            s.id = pre .. s.id:sub(6)
            s.x, s.y, s.w, s.h = L.x, L.y + s.ry - self.scroll, L.w, s.rh
            s.clip = { y = L.y, h = L.h }
            s.listId = key
            s.scrollKey, s.boxH = key, L.h
        end
    end
end

function ZeD_TIYLLooks:prerender()
    local T = ZeD.T
    self:syncNames()
    if not isMouseButtonDown(0) then self._dragX = nil end
    self._specs, self._hits, self._boxes = {}, {}, {}
    if ZeD.Surface and ZeD.Surface.beginFrame then ZeD.Surface.beginFrame(self) end
    local W, H = self:place()
    self:drawRect(0, 0, W, H, 1, 0.02, 0.02, 0.02)
    Z.drawCover(self, Z.tex(TABLE), W, H)
    -- the trait form under the record (the mod's assessmentLayout), solid
    local foot = self:footH()
    local us = math.min(W * 0.78 / UNDER_W, (H - foot) * 0.78 / UNDER_H)
    local under = Z.tex(UNDER)
    if under then self:drawTextureScaled(under, (W - UNDER_W * us) / 2, (H - foot - UNDER_H * us) / 2, UNDER_W * us, UNDER_H * us, 1, 1, 1, 1) end
    local a = self:artLayout()
    local art = Z.tex(ART)
    if art then self:drawTextureScaled(art, a.x, a.y, a.w, a.h, 1, 1, 1, 1) end
    -- the photo: the figure, its turn and pose buttons under it
    local px, py, pw, ph = onArt(a, PHOTO)
    self:drawFigure(px, py, pw, ph)
    -- the record's stamp under the photo: approved once both names are written (the mod's words, its red ink)
    local fore, sur = (self.fore:getText() or ""):gsub("^%s+", ""):gsub("%s+$", ""), (self.sur:getText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local stamp = getText((fore ~= "" and sur ~= "") and "UI_TIYL_Appearance_Approved" or "UI_TIYL_Appearance_Incomplete")
    local f2, ink = T.fontF2, Z.INK_RED
    self:drawText(stamp, px + (pw - MM.textW(f2, stamp)) / 2, py + ph + 4 * a.s, ink.r, ink.g, ink.b, 1, f2)
    -- the two boxes
    self._shown = {}
    local ra, rb = self:splitRows()
    local x1, y1, w1, h1 = onArt(a, BOX1)
    self:drawPart("a", x1, y1, w1, h1, ra)
    local x2, y2, w2, h2 = onArt(a, BOX2)
    self:drawPart("b", x2, y2, w2, h2, rb)
    -- a name field whose row is out of view hides
    for _, e in ipairs({ self.fore, self.sur }) do
        if not self._shown[e] and e:isVisible() then
            if e:isFocused() then e:unfocus() end
            e:setVisible(false)
        end
    end
    -- (the band and its name field off the art, in the player's own theme)
    Z.inPlayer(self.buildFoot, self)
end

-- the band: ZeD's Looks window's, in the mod's words for its buttons; its questions as ZeD's
function ZeD_TIYLLooks:buildFoot()
    local T = ZeD.T
    local v = looks()
    if self.confirm == "save" then
        local ask = ZeD.tr("UI_ZeD_Looks_AskOutfitName")
        local valid = v and v:saveBuildValidate(self.field:getText() or "") or false
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end),
                        Z.btn("confirm:yes", getText("UI_TIYL_Common_File"), function() self:saveOutfit() end, "primary", not valid) }, ask, false)
        local first = self.width
        for _, b in ipairs(self._specs) do if b.row == 1000 then first = math.min(first, b.x) end end
        local fx = MM.bandFieldX(ask)
        local fh = T.px(24)
        local by = self.height - self:stripH() - MM.bandH()
        local fw = math.max(T.px(80), first - T.px(12) - fx)
        MM.ui.styleEntry(self.field, fx, by + math.floor((MM.bandH() - fh) / 2), fw, fh)
        MM.ui.fieldStop(self, self.field, "field:band", fx, by, fw, MM.bandH(), 1000, 0)   -- (the pad's way to the name, as on Traits)
    elseif self.confirm == "replace" then
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:renameOutfit() end),
                        Z.btn("confirm:yes", ZeD.tr("UI_ZeD_Traits_Replace"), function() self:saveOutfit(true) end, "danger") },
                      ZeD.tr("UI_ZeD_Looks_AskReplaceOutfit", tostring(self._replaceName or "")), false)
    elseif self.confirm == "delete" then
        self:drawFoot({ Z.btn("confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end),
                        Z.btn("confirm:yes", getText("UI_TIYL_Common_Remove"), function() self:deleteOutfit() end, "danger") },
                      ZeD.tr("UI_ZeD_Looks_AskDeleteOutfit", tostring(v and v.savedBuilds.options[v.savedBuilds.selected] or "")), false)
    else
        self:drawFoot({ Z.btn("back", getText("UI_TIYL_Appearance_BackToAssessment"), function() self:back() end),
                        Z.btn("outfits", getText("UI_TIYL_Appearance_FiledRecords"), function() self:openOutfits() end),
                        Z.btn("random", getText("UI_TIYL_Appearance_NewApplicant"), function() self:random() end),
                        Z.btn("play", getText("UI_TIYL_Appearance_FileRecordBegin"), function() self:play() end, "primary") }, nil)
    end
end

-- the page's last draw: the figure's buttons and the palette (ZeD's Looks window's render), the controller's mark
function ZeD_TIYLLooks:render()
    ZeD_MMLooks.render(self)
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(self, self) end
end

-- the D-pad: as ZeD's Looks window (a swatch grid, a clothing row's controls, the palette), the list the stop is in
-- scrolled to keep it in sight; the page fills the screen, so a press past its edge goes nowhere
function ZeD_TIYLLooks:joyDir(dir)
    if self._palette then self:paletteDir(dir); return end
    if not self.confirm and (dir == "up" or dir == "down") then
        local r = self:focusedRow()
        if r and r.kind == "swatch" and self:swatchDir(r, dir) then return end
    end
    if not self.confirm and (dir == "left" or dir == "right") then
        local r = self:focusedRow()
        if r and self:nudge(r, dir == "left" and -1 or 1) then return end
    end
    ZeD_MMWindow.joyDir(self, dir)
    self._edge = nil
    ZeD_TIYLScreen.follow(self)
end

-- the wheel over one of the boxes scrolls it
function ZeD_TIYLLooks:wheel(del)
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    for key, b in pairs(self._boxes or {}) do
        if mx >= b.x and mx < b.x + b.w and my >= b.y and my < b.y + b.h then
            self.scrolls[key] = (self.scrolls[key] or 0) + del * ZeD.T.px(32) * 2
            return true
        end
    end
    return false
end
function ZeD_TIYLLooks:onMouseWheel(del) return MM.wheel(del) end

-- (drawn in ZeD's Light colors over the mod's art, the foot in the player's theme: TIYL_Screen.lua's Z.inLight)
Z.lightPage(ZeD_TIYLLooks)

MM.addView("tiylLooks", "tiylLooksWin", function() return ZeD_TIYLLooks:new() end)
