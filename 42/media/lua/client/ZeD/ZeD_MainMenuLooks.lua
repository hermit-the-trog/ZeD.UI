-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuLooks.lua
-- ============================================================================
-- THE CHARACTER'S LOOKS ON THE MONITOR. Client; an organism (a window on the
-- desk, the "looks" view), built on the Options window (ZeD_MMOptions) and its
-- rows.
--
-- The last step of a new character, as a ZeD window in place of vanilla's
-- CharacterCreationMain. Vanilla's screen stays built and hidden as the
-- engine: its controls and handlers keep every rule (names re-rolled with the
-- sex, beards for men only, clothing choices from the occupation and traits,
-- tints and fabric types only where the item has them), its saved outfits file
-- is used as it is, and its PLAY starts the game. Its setVisible(true) is
-- redirected here. After a death, or for a second controller's new player, the
-- same window builds the next survivor (Overrides/Respawn.lua points
-- MainScreen's charCreationMain at the game's co-op creation screen).
--
--   left   vanilla's own 3D figure, moved into the window: turn it with the
--          arrows (or drag it, or LB / RB), Idle / Walk / Run under it
--   right  NAME (forename, surname, sex), BODY (skin as swatches, chest hair),
--          HAIR (style, colour as swatches, stubble), BEARD, VOICE (type, pitch,
--          a preview), CLOTHING (each slot: its item, its tint, its fabric type)
--   band   Back | Outfits..., Random | Play
-- ============================================================================

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuOptions"
require "OptionScreens/CharacterCreationMain"
require "ZeD/ZeD_GameCall"

local MM = ZeD.MainMenu
local U  = MM.U
local UI = MM.ui

-- the figure's share of the body's width; the rest in design units
local FIGURE_SHARE = 0.34
local SW, SW_GAP = 22, 6          -- a colour swatch and the gap between swatches
local TEX_W, TINT_W = 96, 28      -- a clothing row's fabric list box and tint swatch
local ROW_H = 32

local function ms() return MainScreen and MainScreen.instance end
local function looks() local m = ms(); return m and m.charCreationMain end
local function desc() local m = ms(); return m and m.desc end
local MARK = string.char(171)   -- the chosen row's mark in a pop-up (a guillemet)

local function comboText(c, i) local ok, t = pcall(function() return c:getOptionText(i) end); return ok and tostring(t or "") or "" end
-- vanilla's label without its trailing colon
local function label(key) return (tostring(getText(key) or ""):gsub(":%s*$", "")) end

-- the clothing slots top to bottom; any other slot follows by name
local SLOT_ORDER = { "Hat", "FullHat", "Mask", "MaskEyes", "Eyes", "LeftEye", "RightEye", "Ears", "Neck", "Necklace", "Scarf",
                     "Jacket", "JacketHat", "FullSuit", "FullSuitHead", "Dress", "Sweater", "SweaterHat", "Shirt", "ShortSleeveShirt",
                     "TankTop", "Tshirt", "Hands", "Belt", "BeltExtra", "Pants", "ShortPants", "Skirt", "Legs1", "Socks", "Shoes" }
local SLOT_RANK = {}
for i, s in ipairs(SLOT_ORDER) do SLOT_RANK[s] = i end

-- vanilla's hair colours (the same desaturated list its picker shows)
local function hairColors()
    local d = desc()
    local out = {}
    if not d then return out end
    local list = d:getCommonHairColor()
    local info = ColorInfo.new()
    for i = 1, list:size() do
        local c = list:get(i - 1)
        info:set(c:getRedFloat(), c:getGreenFloat(), c:getBlueFloat(), 1)
        out[#out + 1] = { r = info:getR(), g = info:getG(), b = info:getB() }
    end
    return out
end

-- which swatch a colour is: the nearest one, when it is close enough to be that swatch; else nil
local function nearest(colors, r, g, b)
    local best, bestD = nil, 1e9
    for i, c in ipairs(colors) do
        local dd = (c.r - r) ^ 2 + (c.g - g) ^ 2 + (c.b - b) ^ 2
        if dd < bestD then best, bestD = i, dd end
    end
    if bestD < 0.004 then return best end
    return nil
end

-- Nov 15 2026, punch list 238: a clothing row's controls left to right, the ones it shows: the item,
-- its tint (when the item takes one), its fabric type (when there is a choice)
local function clothCols(r)
    local cols = { "item" }
    if r.tint and r.tint:isVisible() then cols[#cols + 1] = "tint" end
    if r.tex and r.tex:isVisible() and #(r.tex.options or {}) > 1 then cols[#cols + 1] = "tex" end
    return cols
end

-- ============================================================================
ZeD_MMLooks = ZeD_MMOptions:derive("ZeD_MMLooks")

-- (ZeD_MMWindow's new, not the Options window's: this window's kind is "looks"; the fields below are
-- the ones the Options window's new sets)
function ZeD_MMLooks:new()
    local o = ZeD_MMWindow.new(self, "looks")
    o.inGame = false
    o.noResetControl = true
    o.noHelpBand = true
    o.pageIdx = 1
    o.scroll = 0
    o.confirm = false     -- false | "save" | "replace" | "delete"
    o.snap = {}
    o.ctx = { hot = nil, press = nil, wasDown = false }
    return o
end

function ZeD_MMLooks:createChildren()
    ZeD_MMOptions.createChildren(self)          -- Find (unused here) and the band's field
    self.find:setVisible(false)
    self.field.onCommandEntered = function() self._enterAt = MM.now(); self:saveOutfit() end
    -- the two names, kept in step with vanilla's own fields
    self.fore = UI.newEntry(self)
    self.sur = UI.newEntry(self)
    for _, e in ipairs({ self.fore, self.sur }) do
        e:setVisible(false)
        e.onCommandEntered = function() self:nameEntered(e) end
    end
end

-- Return in a name field: the typed name goes to vanilla's field before the caret leaves (syncNames
-- copies ours over only while ours is focused; unfocused first, the old name would come back over it),
-- and the same Return does not also press Play
function ZeD_MMLooks:nameEntered(e)
    self._enterAt = MM.now()
    local v = looks()
    local theirs = v and ((e == self.fore and v.forenameEntry) or (e == self.sur and v.surnameEntry))
    if theirs and theirs:getText() ~= e:getText() then theirs:setText(e:getText()) end
    e:unfocus()
end

-- NG61 (Nov 27 2026): vanilla's voice preview sets the music state to InGame (its own FIXME: the menu music stops)
-- and nothing sets it back. At the main menu the state goes back to MainMenu once the preview has played, or as
-- this view is left. (In a game, after a death, InGame is the right state: left alone.)
local voiceMusic = false
local function atMainMenu() local m = ms(); return m and not m.inGame end
local function wrapVoiceDemo(v)
    local b = v and v.voiceDemoButton
    if not b or b._zedMusicWrap or not b.onclick then return end
    b._zedMusicWrap = true
    local orig = b.onclick
    b.onclick = function(target, btn, ...)
        local r = orig(target, btn, ...)
        if btn and btn.internal == "PLAYDEMOVOICE" and atMainMenu() then voiceMusic = true end
        return r
    end
end
local function restoreMenuMusic()
    if not voiceMusic then return end
    voiceMusic = false
    if atMainMenu() then pcall(function() getSoundManager():setMusicState("MainMenu") end) end
end
local function voicePlaying(v)
    if not (v and v.soundPlayer and v.soundRef and v.soundRef ~= 0) then return false end
    local ok, on = pcall(function() return v.soundPlayer:isPlaying(v.soundRef) end)
    return ok and on and true or false
end

function ZeD_MMLooks:onShow()
    local v = looks()
    wrapVoiceDemo(v)
    self.confirm = false
    self.field:setVisible(false)
    self.scroll = 0
    self.focusId = nil
    self._swMem, self._clothFor = {}, nil   -- (the controller's place in each swatch grid and clothing row, fresh per character)
    if not v then return end
    -- what vanilla's setVisible(true) does: dress for the occupation and traits, clothing lists
    if desc() then
        pcall(function() v:randomGenericOutfit() end)
        pcall(function() v:checkAllClothingOptions() end)
    end
    -- vanilla's 3D figure moves in here
    local model = v.avatarPanel and v.avatarPanel.avatarPanel
    if model and model.parent ~= self then self:addChild(model) end
    self._model = model
end

-- NG62 (Nov 27 2026): vanilla's 3D figure goes back into vanilla's avatar panel, under its turn buttons and pose
-- list, when this view is left or safe mode hands the menu back; onShow takes it again
function ZeD_MMLooks:returnParts()
    local v = looks()
    local ap = v and v.avatarPanel
    local model = ap and ap.avatarPanel
    restoreMenuMusic()   -- (NG61)
    if not model or model.parent ~= self then return end
    ap:addChild(model)   -- (ISUIElement:addChild detaches it from this window first)
    -- (added last it would draw over the buttons: they go back on top, as vanilla built them)
    for _, k in ipairs({ "turnLeftButton", "turnRightButton", "animCombo" }) do
        local b = ap[k]
        if b and b.parent == ap then ap:removeChild(b); ap:addChild(b) end
    end
    pcall(function() v:rescaleAvatarViewer() end)
end

-- the names: our fields follow vanilla's (a new sex or RANDOM re-rolls them) unless typed in
function ZeD_MMLooks:syncNames()
    local v = looks()
    if not v then return end
    for _, pair in ipairs({ { self.fore, v.forenameEntry }, { self.sur, v.surnameEntry } }) do
        local ours, theirs = pair[1], pair[2]
        if ours:isFocused() then
            if ours:getText() ~= theirs:getText() then theirs:setText(ours:getText()) end
        elseif ours:getText() ~= theirs:getText() then
            ours:setText(theirs:getText())
        end
    end
end

-- ROWS -----------------------------------------------------------------------------
function ZeD_MMLooks:rowsNow()
    local v = looks()
    local d = desc()
    local rows = {}
    if not v or not d then return rows end
    local male = not d:isFemale()
    local function head(t) rows[#rows + 1] = { kind = "header", text = t } end
    head(getText("IGUI_Name"))
    rows[#rows + 1] = { kind = "name", label = label("UI_characreation_forename"), entry = self.fore, key = "fore" }
    rows[#rows + 1] = { kind = "name", label = label("UI_characreation_surname"), entry = self.sur, key = "sur" }
    rows[#rows + 1] = { kind = "combo", label = getText("IGUI_char_Sex"), control = v.genderCombo }
    head(label("UI_characreation_body"))
    rows[#rows + 1] = { kind = "swatch", label = label("UI_SkinColor"), colors = v.skinColors or {}, cur = v.skinColor, key = "skin",
        pick = function(i) v.colorPickerSkin.index = i; v:onSkinColorPicked(v.skinColors[i], true) end }
    -- another mod's rows (ZeD/ModSupport): Spongie's Character Customisation adds its own
    local spn = ZeD.ModSupport and ZeD.ModSupport.SPNCC
    if male or (spn and spn.bodyHairForAll) then rows[#rows + 1] = { kind = "tick", label = label("UI_ChestHair"), control = v.chestHairTickBox } end
    if spn then spn.looksRows(v, rows, head) end
    head(label("UI_characreation_hair"))
    rows[#rows + 1] = { kind = "combo", label = label("UI_characreation_hairtype"), control = v.hairTypeCombo }
    local hc = hairColors()
    local cur = d:getHumanVisual():getHairColor()
    rows[#rows + 1] = { kind = "swatch", label = label("UI_characreation_color"), colors = hc, key = "hair",
        cur = cur and nearest(hc, cur:getRedFloat(), cur:getGreenFloat(), cur:getBlueFloat()) or nil,
        pick = function(i) v:onHairColorPicked(hc[i], true) end }
    rows[#rows + 1] = { kind = "tick", label = label("UI_Stubble"), control = v.hairStubbleTickBox }
    if male then
        head(label("UI_characreation_beard"))
        rows[#rows + 1] = { kind = "combo", label = label("UI_characreation_beardtype"), control = v.beardTypeCombo }
        rows[#rows + 1] = { kind = "tick", label = label("UI_Stubble"), control = v.beardStubbleTickBox }
    end
    head(label("UI_characreation_voice"))
    rows[#rows + 1] = { kind = "combo", label = label("UI_characreation_voicetype"), control = v.voiceTypeCombo }
    rows[#rows + 1] = { kind = "slider", label = label("UI_characreation_voicepitch"), control = v.voicePitchSlider }
    rows[#rows + 1] = { kind = "button", label = "", control = v.voiceDemoButton }
    head(label("UI_characreation_clothing"))
    if v.outfitCombo then rows[#rows + 1] = { kind = "combo", label = getText("UI_ClothingType_Outfit"), control = v.outfitCombo } end
    local slots = {}
    for loc, combo in pairs(v.clothingCombo or {}) do
        local lbl = v.clothingComboLabel and v.clothingComboLabel[loc]
        slots[#slots + 1] = { loc = loc, combo = combo, text = lbl and lbl:getName() or tostring(loc) }
    end
    table.sort(slots, function(a, b)
        local ra, rb = SLOT_RANK[a.loc] or 999, SLOT_RANK[b.loc] or 999
        if ra ~= rb then return ra < rb end
        return a.text < b.text
    end)
    for _, s in ipairs(slots) do
        rows[#rows + 1] = { kind = "cloth", label = s.text, loc = s.loc, control = s.combo,
            tint = v.clothingColorBtn and v.clothingColorBtn[s.loc], tex = v.clothingTextureCombo and v.clothingTextureCombo[s.loc] }
    end
    return rows
end

-- deliberate no-ops: the Options window marks changed rows and asks before leaving unapplied changes,
-- but here vanilla's own controls take every choice as it is made, so there is nothing to mark or ask
function ZeD_MMLooks:isChanged(r) return false end
function ZeD_MMLooks:anyChanged() return false end
function ZeD_MMLooks:snapshot() end

-- a swatch row is as tall as its lines of swatches
function ZeD_MMLooks:rowHeight(r, cw)
    local T = ZeD.T
    if r.kind == "swatch" then
        local per = math.max(1, math.floor((cw + T.px(SW_GAP)) / (T.px(SW) + T.px(SW_GAP))))
        per = math.min(per, 10)
        local lines = math.max(1, math.ceil(#r.colors / per))
        r._per = per   -- (Nov 15 2026, punch list 239: the D-pad's Up and Down step a line of this many)
        return math.max(T.px(ROW_H), lines * (T.px(SW) + T.px(SW_GAP)) + T.px(10))
    end
    -- (names over the controls, labelAbove: a clothing row's fabric box takes a line of its own under the item's)
    if r.kind == "cloth" and self.labelAbove then
        local tex = false
        for _, k in ipairs(clothCols(r)) do if k == "tex" then tex = true end end
        if tex then return T.px(ROW_H) + T.px(24) + T.px(6) end
    end
    return ZeD_MMOptions.rowHeight(self, r, cw)
end

-- a list box drawn in a given width (the clothing rows split theirs)
function ZeD_MMLooks:drawBox(c, x, y, w, h, id, clip, pickRow)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local hot = MM.ctx.hot == self.kind .. ":" .. id
    MM.drawDropBox(self, x, y, w, h, comboText(c, c.selected), hot and not MM.gamepad())
    local top, bot = math.max(y, clip.y), math.min(y + h, clip.y + clip.h)
    if bot > top then
        self._hits[#self._hits + 1] = { id = self.kind .. ":" .. id, x = ax + x, y = ay + top, w = w, h = bot - top, sound = true,
            fn = function() self:openCombo({ control = c }, { x = ax + x, y = ay + y, w = w, h = h }) end }
    end
end

function ZeD_MMLooks:drawControl(r, cx, ry, cw, rh, rowId, clip)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local midY = ry + math.floor(rh / 2)
    local inView = ry >= clip.y and ry + rh <= clip.y + clip.h
    if r.kind == "name" then
        local fh = T.px(24)
        local e = r.entry
        if inView then
            UI.styleEntry(e, cx, midY - math.floor(fh / 2), math.min(cw, T.px(280)), fh)
            if not e:isVisible() then e:setVisible(true) end
            self._shown[e] = true
            self._hits[#self._hits + 1] = { id = self.kind .. ":" .. rowId .. ":name", x = ax + e.x, y = ay + e.y, w = e.width, h = e.height, fn = function() e:focus() end }
        end
        return
    elseif r.kind == "swatch" then
        local s, g = T.px(SW), T.px(SW_GAP)
        local per = math.min(10, math.max(1, math.floor((cw + g) / (s + g))))
        local bs = T.borderS
        local y0 = ry + T.px(6)
        -- (Nov 15 2026, punch list 239: the controller's cursor in this grid, when the row has the focus)
        local at = (MM.gamepad() and self:focusedRow() == r) and self:swatchAt(r) or nil
        for i, c in ipairs(r.colors) do
            local col, line = (i - 1) % per, math.floor((i - 1) / per)
            local x = cx + col * (s + g)
            local y = y0 + line * (s + g)
            local id = rowId .. ":sw" .. i
            -- colour wells, as System 7 has them in the Color control panel: the chosen one in a 2u frame,
            -- the one under the pointer (or the controller's cursor) in a 1u frame; the cursor on the chosen one
            -- in a 1u frame outside its 2u one
            self:drawRect(x, y, s, s, 1, c.r, c.g, c.b)
            ZeD.Atoms.frame(self, x, y, s, s, bs)
            local th = T.textHead
            if i == r.cur then
                ZeD.Atoms.frame(self, x - T.px(3), y - T.px(3), s + 2 * T.px(3), s + 2 * T.px(3), th, 1, T.px(2))
                if i == at then ZeD.Atoms.frame(self, x - T.px(5), y - T.px(5), s + 2 * T.px(5), s + 2 * T.px(5), th) end
            elseif i == at or MM.ctx.hot == self.kind .. ":" .. id then ZeD.Atoms.frame(self, x - T.px(2), y - T.px(2), s + 2 * T.px(2), s + 2 * T.px(2), th) end
            local top, bot = math.max(y, clip.y), math.min(y + s, clip.y + clip.h)
            if bot > top then
                self._hits[#self._hits + 1] = { id = self.kind .. ":" .. id, x = ax + x, y = ay + top, w = s, h = bot - top, sound = true,
                    fn = function() r.pick(i); MM.clickSound() end }
            end
        end
        return
    elseif r.kind == "cloth" then
        local bh = T.px(24)
        local by = midY - math.floor(bh / 2)
        local cols = clothCols(r)
        local tint, tex = false, false
        for _, k in ipairs(cols) do if k == "tint" then tint = true elseif k == "tex" then tex = true end end
        -- (Dec 1 2026, QA: in a narrow box (This Is Your Life's ID record at 1280x800) the item and fabric boxes ran past
        -- the box: the row now shares what it has, the fabric box giving way first, nothing narrower than 36 / 40 units)
        local texW = T.px(TEX_W)
        local avail = math.min(T.px(280), cw) - (tint and (T.px(TINT_W) + T.px(8)) or 0) - (tex and T.px(8) or 0)
        if tex and avail - texW < T.px(80) then texW = math.max(T.px(36), math.floor(avail * 0.4)) end
        local iw = math.max(T.px(40), avail - (tex and texW or 0))
        -- (names over the controls, labelAbove: the item box and its tint across the row's width, the fabric box on
        -- a line under them; QA Dec 1, This Is Your Life's ID record at 1280x800 cut the item names short)
        local texX, texY = nil, by
        if self.labelAbove then
            by = ry + math.floor((T.px(ROW_H) - bh) / 2)
            iw = math.max(T.px(40), cw - (tint and (T.px(TINT_W) + T.px(8)) or 0))
            if tex then
                texX, texY = cx, by + bh + T.px(6)
                texW = math.min(cw, T.px(TEX_W) * 2)
            end
        end
        -- (Nov 15 2026, punch list 238: on a controller the focused row's chosen control wears a 1u frame, as the
        -- pointer's does; each control's place is kept so A opens its list or palette there)
        local padCol = (MM.gamepad() and self:focusedRow() == r) and self:clothCol(r) or nil
        local function ring(rx, rw)
            local o = T.px(2)
            ZeD.Atoms.frame(self, rx - o, by - o, rw + 2 * o, bh + 2 * o, T.textHead)
        end
        self:drawBox(r.control, cx, by, iw, bh, rowId .. ":item", clip)
        r._itemAt = { x = ax + cx, y = ay + by, w = iw, h = bh }
        if padCol == "item" then ring(cx, iw) end
        local x = cx + iw + T.px(8)
        if tint then
            local b = r.tint.backgroundColor or { r = 1, g = 1, b = 1 }
            local bs = T.borderS
            local sw = T.px(TINT_W)
            self:drawRect(x, by, sw, bh, 1, b.r or 1, b.g or 1, b.b or 1)
            ZeD.Atoms.frame(self, x, by, sw, bh, bs)
            local id = rowId .. ":tint"
            if MM.ctx.hot == self.kind .. ":" .. id or padCol == "tint" then ring(x, sw) end
            r._tintAt = { x = ax + x, y = ay + by, w = sw, h = bh }
            local top, bot = math.max(by, clip.y), math.min(by + bh, clip.y + clip.h)
            local loc, btn = r.loc, r.tint
            if bot > top then
                self._hits[#self._hits + 1] = { id = self.kind .. ":" .. id, x = ax + x, y = ay + top, w = sw, h = bot - top, sound = true,
                    fn = function() self:openPalette({ control = btn, onColor = function(col) looks():onClothingColorPicked(col, true, loc) end },
                                                     { x = ax + x, y = ay + by, w = sw, h = bh }) end }
            end
            x = x + sw + T.px(8)
        end
        if tex then
            local tx = texX or x
            self:drawBox(r.tex, tx, texY, texW, bh, rowId .. ":tex", clip)
            r._texAt = { x = ax + tx, y = ay + texY, w = texW, h = bh }
            if padCol == "tex" then
                local o = T.px(2)
                ZeD.Atoms.frame(self, tx - o, texY - o, texW + 2 * o, bh + 2 * o, T.textHead)
            end
        end
        return
    end
    ZeD_MMOptions.drawControl(self, r, cx, ry, cw, rh, rowId, clip)
end

-- the palette's pick: a clothing tint
function ZeD_MMLooks:pickColor(col)
    local p = self._palette
    self._palette = nil
    if p and p.row and p.row.onColor then p.row.onColor(col) end
    MM.clickSound()
end

-- THE FIGURE ---------------------------------------------------------------------------
local ANIMS = { { "IGUI_anim_Idle", "EventIdle" }, { "IGUI_anim_Walk", "EventWalk" }, { "IGUI_anim_Run", "EventRun" } }

function ZeD_MMLooks:turn(dir)
    local m = self._model
    if not m then return end
    local d = m:getDirection()
    if dir < 0 then m:setDirection(d:RotRight()) else m:setDirection(d:RotLeft()) end
end

function ZeD_MMLooks:pose(i)
    local m = self._model
    local a = ANIMS[i]
    if not m or not a then return end
    self.anim = i
    m:setState(nil)
    m:reportEvent(a[2])
end

function ZeD_MMLooks:drawFigure(x, y, w, h)
    local T = ZeD.T
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local bh = T.buttonH
    local boxH = h - bh - T.px(10)
    UI.insetBox(self, x, y, w, boxH)
    local m = self._model
    if m and m.parent == self then
        -- the figure keeps vanilla's 1 : 2 frame, centred in the box
        local mh = boxH - T.px(12)
        local mw = math.min(w - T.px(12), math.floor(mh / 2))
        local mx, my = x + math.floor((w - mw) / 2), y + T.px(6)
        if m.x ~= mx or m.y ~= my then m:setX(mx); m:setY(my) end
        if m.width ~= mw or m.height ~= mh then m:setWidth(mw); m:setHeight(mh) end
        -- dragging across the figure turns it, a step per stretch of the drag
        self._hits[#self._hits + 1] = { id = "looks:figure", x = ax + x, y = ay + y, w = w, h = boxH, drag = function(mxx)
            local last = self._dragX
            if not last then self._dragX = mxx; return end
            local step = T.px(40)
            if mxx - last >= step then self:turn(1); self._dragX = mxx
            elseif last - mxx >= step then self:turn(-1); self._dragX = mxx end
        end }
    end
    -- under it: turn left, the pose, turn right
    local by = y + boxH + T.px(10)
    local bw = bh
    local function btn(id, text, bx, bwid, fn, extra)
        local b = { id = id, text = text, x = bx, y = by, w = bwid, h = bh, fn = fn, variant = "default", row = 900, col = (id == "turnL") and 1 or ((id == "pose") and 2 or 3) }
        if extra then for k, v in pairs(extra) do b[k] = v end end
        self._specs[#self._specs + 1] = b
    end
    -- turn left, turn right: icon buttons with a triangle each; the pose is a pop-up menu
    btn("turnL", "", x, bw, function() self:turn(-1) end, { iconFn = MM.glyphLeft, hint = ZeD.tr("UI_ZeD_Looks_TurnLeft") })
    btn("turnR", "", x + w - bw, bw, function() self:turn(1) end, { iconFn = MM.glyphRight, hint = ZeD.tr("UI_ZeD_Looks_TurnRight") })
    local pw = w - bw * 2 - T.px(16)
    local cur = ANIMS[self.anim or 1]
    btn("pose", ZeD.textCase(getText(cur[1])), x + bw + T.px(8), pw, function()
        local items = {}
        for i, a in ipairs(ANIMS) do
            local t = getText(a[1])
            if i == (self.anim or 1) then t = t .. "  " .. MARK end
            items[#items + 1] = { text = t, fn = function() self:pose(i) end }
        end
        MM.openPopup("pose", items, { x = ax + x + bw + T.px(8), y = ay + by, w = pw, h = bh }, true)
    end, { dropBox = true })
end

-- DRAWING ----------------------------------------------------------------------------
function ZeD_MMLooks:prerender()
    local T = ZeD.T
    self:syncNames()
    if voiceMusic and not voicePlaying(looks()) then restoreMenuMusic() end   -- (NG61: the preview has played)
    if not isMouseButtonDown(0) then self._dragX = nil end
    self._specs, self._hits = {}, {}
    local w, h = UI.placeOnTube(self)
    local v = looks()
    self.title = ZeD.tr("UI_ZeD_Looks_Title")
    local name = (self.fore:getText() or "") .. " " .. (self.sur:getText() or "")
    self.titleStats = { { text = name, noMark = true } }
    ZeD_Window.prerender(self)
    local tb = T.titleBarH
    local pad = T.px(U.STACK_PAD)
    local stripH = MM.bandH()
    local stripY = h - self:footerHeight() - stripH
    local bodyY, bodyH = tb + pad, stripY - tb - pad * 2
    local fw = math.floor((w - pad * 3) * FIGURE_SHARE)
    self:drawFigure(pad, bodyY, fw, bodyH)
    self._shown = {}
    self:drawRows(pad * 2 + fw, bodyY, w - pad * 3 - fw, bodyH, self:rowsNow(), nil, false)
    -- a name field whose row is out of view hides
    for _, e in ipairs({ self.fore, self.sur }) do
        if not self._shown[e] and e:isVisible() then
            if e:isFocused() then e:unfocus() end
            e:setVisible(false)
        end
    end
    self:buildStrip(stripY, stripH, w)
end

-- SAVED OUTFITS (vanilla's file) --------------------------------------------------------
function ZeD_MMLooks:outfitItems()
    local v = looks()
    local t = {}
    if not v then return t end
    local cur = v.savedBuilds.options[v.savedBuilds.selected]
    for i, n in ipairs(v.savedBuilds.options) do
        local text = tostring(n)
        if n == cur then text = text .. "  " .. MARK end
        t[#t + 1] = { text = text, fn = function() self:loadOutfit(i) end }
    end
    if #t > 0 then t[#t + 1] = "-" end
    t[#t + 1] = { text = ZeD.tr("UI_ZeD_Looks_SaveOutfit"), fn = function() self:setConfirm("save") end }
    if cur then t[#t + 1] = { text = ZeD.tr("UI_ZeD_Looks_DeleteOutfit", tostring(cur)), fn = function() self:setConfirm("delete") end } end
    return t
end

function ZeD_MMLooks:openOutfits()
    for _, b in ipairs(self._specs) do
        if b.id == "outfits" then
            MM.openPopup("outfits", self:outfitItems(), { x = self:getAbsoluteX() + b.x, y = self:getAbsoluteY() + b.y, w = b.w, h = b.h }, true)
            return
        end
    end
end

function ZeD_MMLooks:loadOutfit(i)
    local v = looks()
    if not v then return end
    MM.clickSound()
    v.savedBuilds.selected = i
    v:loadOutfit(v.savedBuilds)
end

-- A name an outfit already has asks first, as a build's does on the Traits page (punch 352; the game writes over it with
-- no question). replace = true is the question's yes, with the name held from the field.
function ZeD_MMLooks:saveOutfit(replace)
    local v = looks()
    local name = replace and (self._replaceName or "") or (self.field:getText() or "")
    if not v or not v:saveBuildValidate(name) then return end
    if not replace and CharacterCreationMain.readSavedOutfitFile()[name] ~= nil then
        self._replaceName = name
        self:setConfirm("replace")
        return
    end
    self._replaceName = nil
    v:saveBuildStep2({ internal = "OK", parent = { entry = { getText = function() return name end } } }, nil)
    self:setConfirm(false)
    MM.clickSound()
end

-- the question's Cancel: back to the name, still typed
function ZeD_MMLooks:renameOutfit()
    local name = tostring(self._replaceName or "")
    self:setConfirm("save")
    self.field:setText(name)
    if ZeD.selectDefault then ZeD.selectDefault(self.field) end
end

-- the outfit goes from the file; the character on screen stays (vanilla loaded another)
function ZeD_MMLooks:deleteOutfit()
    local v = looks()
    local cur = v and v.savedBuilds.options[v.savedBuilds.selected]
    if cur then
        local builds = CharacterCreationMain.readSavedOutfitFile()
        builds[cur] = nil
        CharacterCreationMain.writeSaveFile(builds)
        local names = {}
        for k, _ in pairs(builds) do names[#names + 1] = k end
        table.sort(names)
        v.savedBuilds.options = names
        v.savedBuilds.selected = 0
    end
    self:setConfirm(false)
end

function ZeD_MMLooks:commitText() if self.confirm == "save" then self:saveOutfit() end end

-- The answer the controller lands on when a question opens: deleting or replacing an outfit loses it, so
-- those questions land on Cancel and Delete and Replace need a deliberate move; naming an outfit lands on
-- Save, with the keys already in the name field.
local SAFE_ANSWER = { delete = "confirm:no", replace = "confirm:no" }
function ZeD_MMLooks:setConfirm(mode)
    if self.confirm == mode then return end
    -- (B on a question goes back to the stop it was asked from)
    if mode and not self.confirm then self._backFocus = self.focusId end
    self.confirm = mode
    MM.ctx.open = nil
    if mode == "save" then
        local v = looks()
        local text = v and v.savedBuilds.options[v.savedBuilds.selected] or nil
        if not text then text = ((self.fore:getText() or "") .. " " .. (self.sur:getText() or "")):gsub("^%s+", ""):gsub("%s+$", "") end
        if text == "" then text = ZeD.tr("UI_ZeD_Looks_PresetName") end
        self.field:setText(tostring(text))
        self.field:setVisible(true)
        self.field:focus()
        if ZeD.selectDefault then ZeD.selectDefault(self.field) end   -- (typing replaces the name offered)
    else
        self.field:setVisible(false)
        if self.field:isFocused() then self.field:unfocus() end
    end
    self.focusId = mode and (SAFE_ANSWER[mode] or "confirm:yes") or self._backFocus
    if not mode then self._backFocus = nil end
end

-- THE STRIP + LEAVING ----------------------------------------------------------------------
function ZeD_MMLooks:random()
    local v = looks()
    if not v then return end
    MM.clickSound()
    v:onOptionMouseDown({ internal = "RANDOM" }, 0, 0)
end

-- Play and Back are vanilla's own NEXT and BACK, after the desk steps aside (MM.toVanilla)
function ZeD_MMLooks:play()
    local v = looks()
    if not v then return end
    self:syncNames()
    MM.clickSound()
    MM.handOver(v, v.onOptionMouseDown, { internal = "NEXT" })
end

function ZeD_MMLooks:back()
    local v = looks()
    MM.clickSound()
    if not v then MM.showView("newgame"); return end
    self:syncNames()
    MM.toVanilla()
    v:onOptionMouseDown({ internal = "BACK" }, 0, 0)
end

function ZeD_MMLooks:buildStrip(stripY, stripH, w)
    local T = ZeD.T
    local row = 1000
    if self.confirm == "save" then
        local ask = ZeD.tr("UI_ZeD_Looks_AskOutfitName")
        local v = looks()
        local valid = v and v:saveBuildValidate(self.field:getText() or "") or false
        local fx = UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_save"), function() self:saveOutfit() end, "primary", not valid } }, ask, true)
        local firstBtn = w
        for _, b in ipairs(self._specs) do if b.row == row then firstBtn = math.min(firstBtn, b.x) end end
        local fh = T.px(24)
        local fy, fw = stripY + math.floor((stripH - fh) / 2), math.max(T.px(80), firstBtn - T.px(12) - fx)
        UI.styleEntry(self.field, fx, fy, fw, fh)
        -- the name's controller stop, left of the buttons: A opens the pad keyboard (punch 352)
        if UI.fieldStop then UI.fieldStop(self, self.field, "field:band", fx, fy, fw, fh, row, 0) end
    elseif self.confirm == "replace" then
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:renameOutfit() end },
            { "confirm:yes", ZeD.tr("UI_ZeD_Traits_Replace"), function() self:saveOutfit(true) end, "danger" } },
            ZeD.tr("UI_ZeD_Looks_AskReplaceOutfit", tostring(self._replaceName or "")))
    elseif self.confirm == "delete" then
        local v = looks()
        UI.stripSpecs(self, stripY, w, row, {}, {
            { "confirm:no", getText("UI_btn_cancel"), function() self:setConfirm(false) end },
            { "confirm:yes", getText("UI_btn_delete"), function() self:deleteOutfit() end, "danger" } },
            ZeD.tr("UI_ZeD_Looks_AskDeleteOutfit", tostring(v and v.savedBuilds.options[v.savedBuilds.selected] or "")))
    else
        local pb = looks() and looks().playButton   -- (Play says what the game's own button says: a mod may have a step before it)
        UI.stripSpecs(self, stripY, w, row,
            { { "back", getText("UI_btn_back"), function() self:back() end } },
            { { "outfits", ZeD.tr("UI_ZeD_Looks_Outfits"), function() self:openOutfits() end },
              { "random", getText("UI_characreation_random"), function() self:random() end },
              { "play", pb and pb.title or getText("UI_btn_play"), function() self:play() end, "primary" } })
    end
end

-- ROWS ON A CONTROLLER ---------------------------------------------------------------------
-- Nov 15 2026, punch lists 238 and 239: a swatch row is a grid the D-pad walks (a swatch left and right, a
-- line up and down; Up off its top line or Down off its bottom one leaves the row) and A takes the swatch under
-- the cursor. A clothing row's controls (item, tint, fabric type) are walked with left and right; A opens the
-- one with the cursor. The cursor in each grid stays where it was left, so coming back lands on it again.

-- the controller's cursor in a swatch row: where it was left, else the chosen swatch
function ZeD_MMLooks:swatchAt(r)
    local n = #r.colors
    local mem = self._swMem or {}
    local i = mem[r.key or r.label] or r.cur or 1
    return math.max(1, math.min(math.max(n, 1), i))
end

-- a D-pad press in a swatch row's grid; false when the press leaves the row (Up off the top line, Down
-- off the bottom one)
function ZeD_MMLooks:swatchDir(r, dir)
    local n = #r.colors
    if n == 0 then return false end
    local per = math.max(1, r._per or n)
    local i = self:swatchAt(r)
    local j = i
    if dir == "left" then j = math.max(1, i - 1)
    elseif dir == "right" then j = math.min(n, i + 1)
    elseif dir == "up" then
        if i - per < 1 then return false end
        j = i - per
    else
        -- (down from past the end of a short last line lands on its last swatch)
        if math.floor((i - 1) / per) >= math.floor((n - 1) / per) then return false end
        j = math.min(n, i + per)
    end
    if j ~= i then
        self._swMem = self._swMem or {}
        self._swMem[r.key or r.label] = j
        MM.hoverSound()
    end
    return true
end

-- the controller's control in a clothing row (the item when the row has just taken the focus)
function ZeD_MMLooks:clothCol(r)
    local cols = clothCols(r)
    if self._clothFor ~= self.focusId then self._clothFor, self._clothIdx = self.focusId, 1 end
    local i = math.max(1, math.min(#cols, self._clothIdx or 1))
    return cols[i], i, cols
end

-- Up and Down in a swatch grid move by a line before they leave the row
function ZeD_MMLooks:joyDir(dir)
    if not self._palette and not self.confirm and (dir == "up" or dir == "down") then
        local r = self:focusedRow()
        if r and r.kind == "swatch" and self:swatchDir(r, dir) then return end
    end
    ZeD_MMOptions.joyDir(self, dir)
end

-- A on a row: a name brings up the on-screen keyboard, a swatch row takes the swatch under the cursor, a
-- clothing row opens the list or palette of the control the cursor is on; the rest as in Options
function ZeD_MMLooks:activateRow(r)
    local T = ZeD.T
    local anchor = { x = self:getAbsoluteX() + self.width / 2, y = self:getAbsoluteY() + self.height / 3, w = T.px(280), h = T.px(24) }
    if r.kind == "name" then
        local jd = MM.gamepad() and MM.joypad()
        if jd and OnScreenKeyboard and OnScreenKeyboard.Show then
            local osk = OnScreenKeyboard.Show(jd.player or 0, r.entry, jd)
            if osk then osk.prevFocus = jd.focus; jd.focus = osk; updateJoypadFocus(jd); return end
        end
        r.entry:focus()
    elseif r.kind == "swatch" then
        local i = self:swatchAt(r)
        if r.colors[i] then r.pick(i); MM.clickSound() end
    elseif r.kind == "cloth" then
        local col = self:clothCol(r)
        if col == "tint" then
            -- (the palette opens by the tint swatch, as the pointer's click opens it)
            local loc, btn = r.loc, r.tint
            self:openPalette({ control = btn, onColor = function(c) looks():onClothingColorPicked(c, true, loc) end }, r._tintAt or anchor)
        elseif col == "tex" then
            self:openCombo({ control = r.tex }, r._texAt or anchor)
        else
            self:openCombo({ control = r.control }, anchor)
        end
    else
        ZeD_MMOptions.activateRow(self, r)
    end
end

-- left / right on a row: the cursor to the next swatch, or to the clothing row's next control (it stops at
-- the ends, so a press never drops out of the window); a name takes no nudge
function ZeD_MMLooks:nudge(r, dir)
    if r.kind == "swatch" then
        self:swatchDir(r, dir < 0 and "left" or "right")
        return true
    elseif r.kind == "cloth" then
        local _, i, cols = self:clothCol(r)
        local j = math.max(1, math.min(#cols, i + dir))
        if j ~= i then self._clothIdx = j; MM.hoverSound() end
        return true
    elseif r.kind == "name" then
        return false
    end
    return ZeD_MMOptions.nudge(self, r, dir)
end

function ZeD_MMLooks:joyBumper(dir) self:turn(dir) end
function ZeD_MMLooks:joyB()
    if self._palette then self._palette = nil; return end
    if self.confirm == "replace" then self:renameOutfit(); return end   -- (one step back, as its Cancel)
    if self.confirm then self:setConfirm(false); return end
    self:back()
end
function ZeD_MMLooks:joyX() if not self.confirm then self:random() end end
function ZeD_MMLooks:joyY() if not self.confirm then self:openOutfits() end end

function ZeD_MMLooks:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.confirm or self._palette then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
    local t = {}
    local r = self:focusedRow()
    -- (Nov 15 2026, punch lists 238/239: left and right on a swatch or clothing row move the cursor, they change nothing)
    if r and (r.kind == "combo" or r.kind == "slider") then t[#t + 1] = { glyph = "<>", label = ZeD.tr("UI_ZeD_Options_PromptChange") } end
    t[#t + 1] = { glyph = "A", label = ZeD.tr((r and r.onFold) and "UI_ZeD_Options_PromptToggle" or "UI_ZeD_MainMenu_PromptSelect") }
    t[#t + 1] = { glyph = "LB", label = "" }
    t[#t + 1] = { glyph = "RB", label = ZeD.tr("UI_ZeD_Looks_PromptTurn") }
    t[#t + 1] = { glyph = "X", label = getText("UI_mapspawn_random") }
    t[#t + 1] = { glyph = "Y", label = ZeD.tr("UI_ZeD_Looks_PromptOutfits") }
    t[#t + 1] = { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) }
    return t
end

function ZeD_MMLooks:keyEscape()
    if self._palette then self._palette = nil; return true end
    if self.confirm == "replace" then self:renameOutfit(); return true end
    if self.confirm then self:setConfirm(false); return true end
    if self.fore:isFocused() then self.fore:unfocus(); return true end
    if self.sur:isFocused() then self.sur:unfocus(); return true end
    self:back()
    return true
end

function ZeD_MMLooks:keyOther(key)
    -- (the Return that finished a name or an outfit's name must not also press Play)
    if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end
    if self.field:isFocused() or self.fore:isFocused() or self.sur:isFocused() or self.confirm then return false end
    if key == Keyboard.KEY_RETURN then self:play(); return true end
    if key == Keyboard.KEY_LEFT then self:turn(-1); return true end
    if key == Keyboard.KEY_RIGHT then self:turn(1); return true end
    return false
end

function ZeD_MMLooks:close() self:back() end

-- the wheel on "looks": an open pop-up first, else the rows (each screen chains its view onto MM.wheel)
local _wheel = MM.wheel
function MM.wheel(del)
    if MM.view == "looks" and MM.root and MM.root.looksWin then
        if MM.dropWheel and MM.dropWheel(del) then return true end
        return MM.root.looksWin:wheel(del)
    end
    return _wheel(del)
end

-- on the desk as the "looks" view; vanilla's charCreationMain:setVisible(true) lands here
MM.addView("looks", "looksWin", function() return ZeD_MMLooks:new() end, "charCreationMain")
