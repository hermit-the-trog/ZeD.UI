-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Board.lua
-- ============================================================================
-- THIS IS YOUR LIFE: THE CORKBOARD ("Where are you from?"). Client; an organism, the "tiyl" view of the desk, full
-- screen (TIYL_Screen.lua). It comes up from ZeD's town list when the player picks the mod's hidden town, and it
-- stands in for the mod's TIYLOriginMapBoard (and for ZeD's Hometown page, which it replaces).
--
-- The mod's:  its layout (the map in the middle, the postcards round it, tilted as the mod tilts them; the picked
--             card's back on the left and the map moved right; six of the game's flyers pinned at the sides; the
--             Spawn Selector's note), worked out from the mod's 1920 x 1080; its art (the corkboard, the postcards
--             and their back, the game's flyers and its world map); its words (UI_TIYL_*, read with getText; the card
--             back's words in the game's handwriting, as the mod writes them).
-- ZeD's:      the heading and the band at the foot (Back, Posters / Choose another, This is your life), the
--             carousel's turn buttons, every letter of print, the controller's walk and mark. Over the art all of it
--             draws in ZeD's Light colors with no strip or plate of its own (the heading, the posters' count); the
--             band in the player's theme (the director, Dec 1 2026).
-- Gone:       the see-through header and footer, the hover lift, glow and outline, the card's flip and slide, the map's
--             eased zoom (it jumps), the faded neighbours in the carousel, the grey veil over a locked poster.
--             The save name and seed boxes too: ZeD's town list already holds them for a new world.
--
-- Controller: the D-pad walks the postcards, the flyers that tell a story, the note and the band; A picks; B goes
-- back one step (the carousel to the board, a picked card to the board, the board to the town list). In the
-- carousel the bumpers turn the posters and A on a poster with a story picks it.
-- ============================================================================
require "ZeD/ModSupport/TIYL_Screen"
require "OptionScreens/MapSpawnSelect"

local Z = ZeD and ZeD.TIYL
if not (Z and Z.modOn and Z.modOn() and ZeD_TIYLScreen) then return end

local MM = ZeD.MainMenu

local CORKBOARD = "media/textures/ui/TIYL_Corkboard.png"
local NOTE = "media/textures/ui/TIYL_SpawnSelector_Note.png"
local FLYER_DIR = "media/textures/printMedia/FlyerPics/"
-- the mod's own numbers (TIYLOriginMapBoard.lua): the note's width and tilt, the map's shape, the cards' tilts
local NOTE_W, NOTE_ANGLE, MAP_ASPECT = 150, -8, 1.2122
local CARD_ANGLES = { -6, 4, -3, 6, -5, 4, -6, 5, -4, 3, -5 }
-- the game's flyers the mod pins on its board (its FLYER_POOL, file names under media/textures/printMedia/FlyerPics)
local FLYER_POOL = {
    "A1Hay.png", "AMZ.png", "AlsAutoShop.png", "AmericanTire.png", "BBurgFire.png", "BakeSale.png", "BeefChunk.png",
    "Brenford.png", "Brott.png", "Bruiser.png", "Bunker.png", "CGECorp.png", "CarFixation.png", "CardinalPlaza.png",
    "CatfishRestaurant.png", "CircuitalHealing.png", "Coalfield.png", "Crossroads.png", "Darkwallow.png", "Delilah.png",
    "DinerInTheWoods.png", "DixieCabin.png", "DragRacing.png", "DuCase.png", "EPTools.png", "EkronCC.png",
    "ElveeArena.png", "FallasChurch.png", "FarmersMarket.png", "FarmingDV.png", "Fashionabelle.png", "FiveAlarm.png",
    "Fossoil8.png", "Gallery.png", "Gnome.png", "GoldenSunset.png", "GrandOhio.png", "GreenesEkron.png",
    "GunsUnlimited.png", "Havisham.png", "HighStreetApts.png", "HitVids1.png", "HobbsPerkins.png",
    "IrvingtonGunClub.png", "July4Dixie.png", "KnoxBank1.png", "KnoxGunClub.png", "KnoxPack.png", "LSU.png", "LVA.png",
    "LVFD.png", "LVPD.png", "Leafhill.png", "Lectromax.png", "Lennys.png", "Library.png", "LoveDuet.png",
    "LowryCourt.png", "MadDansDen.png", "MailJobEkron.png", "MarchRidgeSchoolJob.png", "McCoyLogging.png",
    "Meadshire.png", "MuldraughPD.png", "MusicFest.png", "NailsandNuts.png", "Nolans.png", "Onyx.png", "OvoFarms.png",
    "PileOCrepeJob.png", "PizzaWhirledRosewood.png", "Pondview.png", "ReadyPrep.png", "RedOak.png",
    "RiversideJuly4.png", "RiversidePD.png", "RosewoodFD.png", "Roxy.png", "RustyRifle.png", "SHS.png", "Sammies.png",
    "ScarletOak.png", "SeaShanty.png", "ShelterBBurg.png", "SleepEazzze.png", "Speedway.png", "SpiffosDixie.png",
    "SpiffosLV.png", "SpiffosWP.png", "StuartandLog.png", "SunsetPines.png", "Sunstar.png", "SureFitness.png",
    "TacoDelPancho.png", "Twiggys.png", "UStoreIt1.png", "Upscale.png", "WHGC.png", "WMCC.png", "WPDIY.png",
    "WPTownHall.png", "WestPointCabin.png", "WizardsKeep.png", "house787.png", "house845.png",
}
-- where the six flyers hang: x and y as shares of the page, the width at 1920 x 1080, the tilt (its FLYER_SLOTS)
local FLYER_SLOTS = {
    { 0.012, 0.105, 248, -7 }, { 0.882, 0.095, 258, 6 }, { 0.005, 0.370, 236, 5 },
    { 0.895, 0.365, 244, -5 }, { 0.035, 0.650, 258, -4 }, { 0.875, 0.645, 250, 5 },
}
-- the card back's ink (the mod's)
local BACK_INK = { r = 0.34, g = 0.15, b = 0.10 }

-- ============================================================================
-- THE MAP: the game's world map as the mod pins it (Muldraugh's map picture), ZeD's spawn map underneath (it never
-- takes the mouse); a picked hometown is jumped to, never glided to
-- ============================================================================
ZeD_TIYLBoardMap = ZeD_MMSpawnMap:derive("ZeD_TIYLBoardMap")
function ZeD_TIYLBoardMap:new(x, y, w, h) return MapSpawnSelectImage.new(self, x, y, w, h) end

local function loadWorldMap(mp)
    local info = getMapInfo and getMapInfo("Muldraugh, KY")
    local pyramid = info and info.spawnSelectImagePyramid
    if pyramid then
        mp:setImagePyramid(pyramid)
    else
        mp:initMapData("media/maps/Muldraugh, KY")
        mp:setImagePyramid("spawnSelectImagePyramid.zip")
    end
end

-- ============================================================================
ZeD_TIYLBoard = ZeD_TIYLScreen:derive("ZeD_TIYLBoard")

function ZeD_TIYLBoard:new()
    local o = ZeD_TIYLScreen.new(self, "tiyl")
    o.sel = nil          -- the picked hometown (TIYL.Origins' entry)
    o.posters = false    -- the poster carousel is up
    o.pi = 1             -- the carousel's poster
    o.flyers = {}
    return o
end

-- the six flyers of this visit (the mod's chooseFlyers: a turn of the pool by the clock)
local function chooseFlyers()
    local out = {}
    local start = math.floor((getTimestampMs and getTimestampMs() or 0) / 1000) % #FLYER_POOL
    for i, slot in ipairs(FLYER_SLOTS) do
        local name = FLYER_POOL[((start + (i - 1) * 7) % #FLYER_POOL) + 1]
        out[#out + 1] = { file = name, fx = slot[1], fy = slot[2], w = slot[3], angle = slot[4] }
    end
    return out
end

-- a flyer's story (single player only, the mod's rule)
local function storyOf(file)
    if isClient() then return nil end
    local ok, st = pcall(function() return TIYL.PosterStories.forFlyer(file) end)
    return ok and st or nil
end

function ZeD_TIYLBoard:onShow()
    ZeD_TIYLScreen.onShow(self)
    self.sel, self.posters, self.pi = nil, false, 1
    self.flyers = chooseFlyers()
    self._posterList = nil
    if not self.map then
        local mp = ZeD_TIYLBoardMap:new(0, 0, 10, 10)
        mp:initialise()
        mp:instantiate()
        self:addChild(mp)
        pcall(loadWorldMap, mp)
        self.map = mp
    end
    self.map.zedGoal = { key = "all" }
    self.map.zedShownKey = nil
end

-- ---------------------------------------------------------------------------
-- LAYOUT (the mod's, with ZeD's title strip and foot in place of its header and footer)
-- ---------------------------------------------------------------------------
function ZeD_TIYLBoard:mapLayout()
    local s = self:scale()
    local top, foot = self:titleH(), self:footH()
    local avail = self.height - top - foot
    if self.sel then
        local x = math.max(self.width * 0.39, 735 * s)
        local h = math.min(avail * 0.82, 765 * s)
        local w = h * MAP_ASPECT
        local maxW = self.width - x - 52 * s
        if w > maxW then w = maxW; h = w / MAP_ASPECT end
        return { x = x + (maxW - w) * 0.42, y = top + (avail - h) / 2, w = w, h = h }
    end
    local h = math.min(avail * 0.88, 820 * s)
    local w = h * MAP_ASPECT
    return { x = (self.width - w) / 2, y = top + (avail - h) / 2, w = w, h = h }
end

-- the postcards round the map (the mod's cardLayout: three along the top, down the right, along the bottom, up the
-- left; with a card picked, three, five and three, the left side kept for its back)
function ZeD_TIYLBoard:cardLayout()
    local map = self:mapLayout()
    local s = self:scale()
    local top, foot = self:titleH(), self:footH()
    local cw = math.max(170, 292 * s)
    local ch = cw * 0.666
    local left = math.max(cw / 2 + 22 * s, map.x - cw * 0.35)
    local right = math.min(self.width - cw / 2 - 22 * s, map.x + map.w + cw * 0.35)
    local yTop = math.max(top + ch / 2 + 12 * s, map.y - ch * 0.18)
    local yBot = math.min(self.height - foot - ch / 2 - 12 * s, map.y + map.h + ch * 0.18)
    local pts = {}
    local function add(cx, cy)
        local i = #pts + 1
        pts[i] = { cx - cw / 2, cy - ch / 2, CARD_ANGLES[((i - 1) % #CARD_ANGLES) + 1] }
    end
    local function hEdge(y, x0, x1, n) for i = 1, n do add(x0 + (x1 - x0) * i / (n + 1), y) end end
    local function vEdge(x, y0, y1, n) for i = 1, n do add(x, y0 + (y1 - y0) * i / (n + 1)) end end
    if self.sel then
        hEdge(yTop, left, right, 3); vEdge(right, yTop, yBot, 5); hEdge(yBot, right, left, 3)
    else
        hEdge(yTop, left, right, 3); vEdge(right, yTop, yBot, 3); hEdge(yBot, right, left, 3); vEdge(left, yBot, yTop, 3)
    end
    local out, slot = {}, 1
    for _, o in ipairs(TIYL.Origins) do
        if o ~= self.sel and pts[slot] then
            out[#out + 1] = { origin = o, x = pts[slot][1], y = pts[slot][2], w = cw, h = ch, angle = (s >= 0.75) and pts[slot][3] or 0 }
            slot = slot + 1
        end
    end
    return out
end

-- the picked card's back, on the left (the mod's reverseLayout)
function ZeD_TIYLBoard:reverseLayout()
    local s = self:scale()
    local top, foot = self:titleH(), self:footH()
    local w = math.min(self.width * 0.385, 735 * s)
    local h = w * 0.666
    return { x = 34 * s, y = top + (self.height - top - foot - h) / 2, w = w, h = h }
end

-- the Spawn Selector's note, pinned above the top right card (the mod's spawnSelectorRect)
function ZeD_TIYLBoard:noteRect()
    local tex = Z.tex(NOTE)
    if not tex then return nil end
    local map = self:mapLayout()
    local s = self:scale()
    local top = self:titleH()
    local cw = math.max(170, 292 * s)
    local ch = cw * 0.666
    local right = math.min(self.width - cw / 2 - 22 * s, map.x + map.w + cw * 0.35)
    local yTop = math.max(top + ch / 2 + 12 * s, map.y - ch * 0.18)
    local w = NOTE_W * s
    local h = w * tex:getHeightOrig() / tex:getWidthOrig()
    local cx = math.min(right + cw * 0.16, self.width - w / 2 - 8 * s)
    local cy = math.max(yTop - ch * 0.16, top + h / 2 + 6 * s)
    return { x = cx - w / 2, y = cy - h / 2, w = w, h = h, tex = tex }
end

-- the carousel's posters: the ones with a story first (by the story's id), then the rest (by name) (posterStoryList)
function ZeD_TIYLBoard:posterList()
    if self._posterList then return self._posterList end
    local with, without = {}, {}
    for _, f in ipairs(FLYER_POOL) do
        local st = storyOf(f)
        if st then with[#with + 1] = { file = f, story = st } else without[#without + 1] = { file = f } end
    end
    table.sort(with, function(a, b) return tostring(a.story.id) < tostring(b.story.id) end)
    table.sort(without, function(a, b) return a.file < b.file end)
    local list = {}
    for _, e in ipairs(with) do list[#list + 1] = e end
    for _, e in ipairs(without) do list[#list + 1] = e end
    self._posterList = list
    return list
end

-- the poster in the middle of the carousel (posterImageRect)
function ZeD_TIYLBoard:posterRect(tex)
    local s = self:scale()
    local top, foot = self:titleH(), self:footH()
    local availH = self.height - top - foot - 70 * s
    local availW = self.width * 0.55
    local ratio = tex and (tex:getHeightOrig() / tex:getWidthOrig()) or 0.72
    local h = availH
    local w = h / ratio
    if w > availW then w = availW; h = w * ratio end
    return { x = (self.width - w) / 2, y = top + 20 * s + (availH - h) / 2, w = w, h = h }
end

-- ---------------------------------------------------------------------------
-- ACTIONS
-- ---------------------------------------------------------------------------
function ZeD_TIYLBoard:pickCard(o)
    if o == self.sel then return end
    MM.clickSound()
    self.sel = o
    self.focusId = "confirm"
    -- the map shows the hometown at the mod's zoom, at once
    local a = o.homeArea or o.knowledgeArea
    if self.map then
        if a then self.map.zedGoal = { key = "o:" .. tostring(o.id), x = (a.x1 + a.x2) / 2, y = (a.y1 + a.y2) / 2, z = 13 }
        else self.map.zedGoal = { key = "all" } end
        self.map.zedShownKey = nil   -- (ZeD_MMSpawnMap jumps on a fresh goal; a glide only follows a shown one)
    end
end

function ZeD_TIYLBoard:chooseAnother()
    MM.clickSound()
    local was = self.sel
    self.sel = nil
    self.focusId = was and ("card:" .. tostring(was.id)) or nil
    if self.map then self.map.zedGoal = { key = "all" }; self.map.zedShownKey = nil end
end

-- (QA Dec 1: named confirmCard: the shared page's self.confirm field, the asking state, hid a method named confirm)
function ZeD_TIYLBoard:confirmCard() if self.sel then Z.pick("origin", self.sel.id) end end

function ZeD_TIYLBoard:openPosters()
    if isClient() or self.sel or #self:posterList() == 0 then return end
    MM.clickSound()
    self.posters = true
    self.focusId = "poster"
end

function ZeD_TIYLBoard:closePosters()
    MM.clickSound()
    self.posters = false
    self.focusId = "posters"
end

function ZeD_TIYLBoard:turnPoster(d)
    local n = #self:posterList()
    local i = self.pi + d
    if i < 1 or i > n then return end
    self.pi = i
    MM.hoverSound()
end

function ZeD_TIYLBoard:back()
    if self.posters then self:closePosters(); return end
    if self.sel then self:chooseAnother(); return end
    Z.leaveBoard()
end
function ZeD_TIYLBoard:enter() if self.sel and not self.posters then self:confirmCard() end end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
function ZeD_TIYLBoard:prerender()
    local W, H = self:beginFrame()
    Z.drawCover(self, Z.tex(CORKBOARD), W, H)
    local mp = self.map
    if self.posters then
        if mp and mp:isVisible() then mp:setVisible(false) end
        return
    end
    -- the flyers (a flyer that tells a story is a stop; the others are the board's paper)
    local s = self:scale()
    for i, f in ipairs(self.flyers) do
        local tex = Z.tex(FLYER_DIR .. f.file)
        if tex then
            local w = f.w * s
            local h = w * tex:getHeightOrig() / tex:getWidthOrig()
            local x, y = W * f.fx, H * f.fy
            Z.drawRotated(self, tex, x, y, w, h, f.angle)
            local st = storyOf(f.file)
            if st then
                self:artStop("flyer:" .. tostring(st.id), x, y, w, h, function() Z.pick("story", st.id) end, { row = 30, col = i })
            end
        end
    end
    -- the map on its paper mat (the mod's mat colour and frame line), the map itself a child drawn over it
    local m = self:mapLayout()
    local b = 18 * s
    self:drawRect(m.x - b, m.y - b, m.w + b * 2, m.h + b * 2, 1, 0.83, 0.77, 0.61)
    self:drawRectBorder(m.x - b, m.y - b, m.w + b * 2, m.h + b * 2, 1, 0.28, 0.20, 0.11)
    if mp then
        if not mp:isVisible() then mp:setVisible(true) end
        if mp.x ~= m.x or mp.y ~= m.y then mp:setX(m.x); mp:setY(m.y) end
        if mp.width ~= m.w or mp.height ~= m.h then mp:setWidth(m.w); mp:setHeight(m.h) end
    end
end

function ZeD_TIYLBoard:render()
    if self.posters then
        self:drawCarousel()
    else
        self:drawBoard()
    end
    local title = getText(self.posters and "UI_TIYL_Origin_PostersTitle" or "UI_TIYL_Origin_WhereFrom")
    self:drawTitle(title)
    local btns
    if self.posters then
        btns = { Z.btn("close", getText("UI_TIYL_Common_Close"), function() self:closePosters() end) }
    elseif self.sel then
        btns = { Z.btn("back", getText("UI_TIYL_Common_Back"), function() Z.leaveBoard() end),
                 Z.btn("choose", getText("UI_TIYL_Origin_ChooseDifferent"), function() self:chooseAnother() end),
                 Z.btn("confirm", getText("UI_TIYL_Origin_ThisIsYourLife"), function() self:confirmCard() end, "primary") }
    else
        btns = { Z.btn("back", getText("UI_TIYL_Common_Back"), function() Z.leaveBoard() end) }
        if not isClient() then btns[2] = Z.btn("posters", getText("UI_TIYL_Origin_Posters"), function() self:openPosters() end) end
    end
    local ask = getText(self.posters and "UI_TIYL_Origin_PostersSubtitle" or "UI_TIYL_Origin_ChoosePostcard")
    self:drawFoot(btns, ask)
    self:endFrame()
end

function ZeD_TIYLBoard:drawBoard()
    -- the note (with the Spawn Selector mod on)
    if TIYL.spawnSelectorModActive and TIYL.spawnSelectorModActive() then
        local n = self:noteRect()
        if n then
            Z.drawRotated(self, n.tex, n.x, n.y, n.w, n.h, NOTE_ANGLE)
            self:artStop("note", n.x, n.y, n.w, n.h, function() Z.pick("note") end, { row = 12 })
        end
    end
    -- the postcards (a still tilt each; the one under the pointer stays where it is)
    for i, c in ipairs(self:cardLayout()) do
        Z.drawRotated(self, Z.tex(c.origin.cardTexture or c.origin.texture), c.x, c.y, c.w, c.h, c.angle)
        local o = c.origin
        local name = TIYL.Origins.getText and TIYL.Origins.getText(o, "name") or tostring(o.name)
        self:artStop("card:" .. tostring(o.id), c.x, c.y, c.w, c.h, function() self:pickCard(o) end, { row = 10, col = i, help = name })
    end
    if self.sel then self:drawReverse(self.sel) end
end

-- a line of words cut to fit a width at a zoom (the mod's wrap)
local function wrap(text, width, font, zoom)
    local out, line = {}, ""
    for word in string.gmatch(text or "", "%S+") do
        local cand = (line == "") and word or (line .. " " .. word)
        if line ~= "" and ZeD.TM:MeasureStringX(font, cand) * zoom > width then
            out[#out + 1] = line
            line = word
        else
            line = cand
        end
    end
    if line ~= "" then out[#out + 1] = line end
    return out
end

-- the picked card's back: the mod's postcard back and its words, written in the game's handwriting
function ZeD_TIYLBoard:drawReverse(o)
    local s = self:scale()
    local L = self:reverseLayout()
    local x, y, w, h = L.x, L.y, L.w, L.h
    local back = Z.tex(TIYL.Origins.backTexture)
    if back then self:drawTextureScaled(back, x, y, w, h, 1, 1, 1, 1)
    else self:drawRect(x, y, w, h, 1, 0.93, 0.89, 0.77) end
    local font = UIFont.Handwritten
    local zoom = math.max(0.55, h / 808)
    local lineH = ZeD.TM:getFontHeight(font) * zoom + 4 * s
    local c = BACK_INK
    local function say(t, tx, ty) self:drawTextZoomed(t, tx, ty, zoom, c.r, c.g, c.b, 0.95, font) end
    local lx, lw = x + w * 0.065, w * 0.39
    say(getText("UI_TIYL_Origin_DearSurvivor"), lx, y + h * 0.25)
    local ly = y + h * 0.32
    local tx = TIYL.Origins.getText
    for i, line in ipairs(wrap(tx(o, "blurb"), lw, font, zoom)) do
        if i <= 7 then say(line, lx, ly); ly = ly + lineH end
    end
    local name = tx(o, "name")
    local rx = x + w * 0.535
    say(getText("UI_TIYL_Origin_OriginLabel", string.upper(name)), rx, y + h * 0.39)
    say(getText("UI_TIYL_Origin_StartingRecord"), rx, y + h * 0.445)
    local lines = { "- " .. getText("UI_TIYL_Origin_BeginIn", name) }
    local traitsOn = false
    pcall(function() traitsOn = TIYL.Settings.originTraitsEnabled() end)
    if traitsOn then
        lines[#lines + 1] = "- " .. getText("UI_TIYL_Origin_MapRevealed")
        lines[#lines + 1] = "- " .. getText("UI_TIYL_Origin_StressSlower")
        lines[#lines + 1] = "- " .. tx(o, "uniqueBenefit")
    end
    ly = y + h * 0.52
    for _, l in ipairs(lines) do say(l, rx, ly); ly = ly + h * 0.09 end
end

-- the carousel: one poster in the middle at the mod's size, its count under it, the turn buttons at the mod's places
function ZeD_TIYLBoard:drawCarousel()
    local T = ZeD.T
    local list = self:posterList()
    local e = list[self.pi]
    if not e then return end
    local s = self:scale()
    local tex = Z.tex(FLYER_DIR .. e.file)
    local r = self:posterRect(tex)
    if tex then self:drawTextureScaled(tex, r.x, r.y, r.w, r.h, 1, 1, 1, 1) end
    local story = e.story
    self:artStop("poster", r.x, r.y, r.w, r.h, story and function() Z.pick("story", story.id) end or nil, { row = 10, col = 2 })
    -- the count and, for a poster with no story, the mod's word that it is locked (ZeD's print straight on the board,
    -- no plate: the director, Dec 1 2026)
    local f2 = T.fontF2
    local words = { getText("UI_TIYL_Origin_PosterCount", tostring(self.pi), tostring(#list)) }
    if not story then words[2] = getText("UI_TIYL_Origin_PosterLocked") end
    local ty = r.y + r.h + 14 * s
    for i, t in ipairs(words) do
        local tw = MM.textW(f2, t)
        local pw, ph = tw + T.px(16), MM.fontH(f2) + T.px(6)
        local px = math.floor((self.width - pw) / 2)
        local c = (i == 2) and (T.dangerText or T.danger) or T.text
        self:drawText(t, px + T.px(8), ty + T.px(3), c.r, c.g, c.b, c.a or 1, f2)
        ty = ty + ph + T.px(4)
    end
    -- the turn buttons (ZeD's keycaps with a triangle), where the mod put its arrows
    local top, foot = self:titleH(), self:footH()
    local cy = top + 20 * s + (self.height - top - foot - 70 * s) / 2
    local bs = math.max(T.buttonH, math.floor(56 * s))
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local gp = MM.gamepad()
    local defs = { { "prev", -1, MM.glyphLeft, self.pi <= 1 }, { "next", 1, MM.glyphRight, self.pi >= #list } }
    for i, d in ipairs(defs) do
        local bx = math.floor(self.width * 0.5 + d[2] * self.width * 0.31 - bs / 2)
        local b = { id = d[1], text = "", x = bx, y = math.floor(cy - bs / 2), w = bs, h = bs, iconFn = d[3], variant = "default",
                    disabled = d[4], row = 10, col = (i == 1) and 1 or 3, fn = function() self:turnPoster(d[2]) end }
        self._specs[#self._specs + 1] = b
        local hid = self.kind .. ":" .. b.id
        local hot = not gp and MM.ctx.hot == hid
        MM.drawBtn(self, b, hot, gp and self.focusId == b.id, hot and MM.ctx.press == hid)
        self._hits[#self._hits + 1] = { id = hid, x = ax + b.x, y = ay + b.y, w = b.w, h = b.h, fn = b.fn, disabled = b.disabled, sound = true }
    end
end

-- ---------------------------------------------------------------------------
-- CONTROLLER
-- ---------------------------------------------------------------------------
function ZeD_TIYLBoard:joyBumper(dir) if self.posters then self:turnPoster(dir) end end

function ZeD_TIYLBoard:getFooterPrompts()
    local t = { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") } }
    if self.posters then
        t[#t + 1] = { glyph = "LB", label = "" }
        t[#t + 1] = { glyph = "RB", label = ZeD.tr("UI_ZeD_Options_PromptPage") }
    end
    t[#t + 1] = { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) }
    return t
end

-- (drawn in ZeD's Light colors over the mod's art, the foot in the player's theme: TIYL_Screen.lua's Z.inLight)
Z.lightPage(ZeD_TIYLBoard)

MM.addView("tiyl", "tiylWin", function() return ZeD_TIYLBoard:new() end)
