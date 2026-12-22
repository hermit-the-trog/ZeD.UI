-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES ON ZeD'S DESK (punch list 284, piece 5; mod id LifestyleHobbies, Workshop 3403870858).
-- Client; an organism (a window on the desk, the "lifestyle" view) and a desktop icon.
--
-- The mod puts four bubbles at the bottom right of the game's menu screen: Music, Disco, Home and Art. Pointing at
-- one shows a framed slideshow of the mod's pictures with that bubble's music (Music and Disco loop one song, Home
-- and Art play pieces one after another); clicking Art ten times turns its picture into a secret one; clicking Disco
-- drops it as a ball you can grab and throw around the screen.
-- (Hermit, Dec 3 2026: "one icon and a folder that opens up to all 4".) On ZeD's desk the bubbles stay hidden and
-- one Lifestyle icon in the desktop's left column (after In Memoriam; the ZeD menu lists it with the apps) opens a
-- folder window holding the four:
--   * pointing at one (the controller: moving onto it) plays its slideshow in the window's picture box, with its
--     music, the mod's own way (the menu's music silenced while it plays, put back after);
--   * a click (the controller: A) on Art counts toward its secret picture, the mod's own counting;
--   * a click (A) on Disco throws the mod's own disco ball out of the folder: it falls over the desk, bounces and
--     can be grabbed and thrown with the mouse, as the mod's ball is; Disco again throws it once more from where
--     it lies (how a controller moves it).
-- Leaving the window stops the music. The bubbles' words are the mod's (UI_mainscreen_ls...).
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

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

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuNotes"
require "ZeD/ZeD_MainMenuMail"
require "ZeD/ZeD_MainMenuMemoriam"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local LM = {}
ZeD.ModSupport.LifestyleMenu = LM

if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_LS_App = "Lifestyle",
        UI_ZeD_LS_Items = "4 items",
        UI_ZeD_LS_Point = "Point at one to see its pictures and hear its music.",
        UI_ZeD_LS_PointPad = "Move onto one to see its pictures and hear its music.",
        UI_ZeD_LS_Throw = "Throw",
        UI_ZeD_LS_HelpDisco = "Click to throw the disco ball onto the desk; click again to throw it from where it lies.",
        UI_ZeD_LS_HelpDiscoPad = "A throws the disco ball onto the desk; A again throws it from where it lies.",
    })
end
local function tr(k, ...) return ZeD.tr(k, ...) end

-- ---------------------------------------------------------------------------
-- The four, as the mod's MainScreenHook.lua has them (its picture counts, its songs)
-- ---------------------------------------------------------------------------
LM.THEMES = {
    { k = "music", photos = 49, loop = "GuitarAcoustic06MyOldKentuckyHomeLOOP" },
    { k = "disco", photos = 42, loop = "slow4LOOP" },
    { k = "home", photos = 39 },
    { k = "art", photos = 23 },
}
LM.PIECES = {
    home = { "Piano05AboutStrange", "Piano05Etude", "Piano10ChildrensCorner", "Piano09PreludeInF", "Piano06WaltzInBbMajor",
             "Piano06Waltz", "Piano07PineAppleRag" },
    art = { "World5", "World6", "World11", "World12", "World13", "World15", "World17" },
}
-- A new picture after this long. The mod counts past its delayTotal, 30, in MainScreen:update, which the game runs every
-- 100 ms: 32 of those. (QA's hunt c46-B1, Dec 22 2026: counted in drawn frames here, it was six times too fast at 60 a second.)
LM.EVERY_MS = 3200
local function theme(k)
    for _, t in ipairs(LM.THEMES) do if t.k == k then return t end end
    return nil
end
LM.theme = theme

-- the mod's random numbers where it has them (LSUtil.rdm_inst), the game's otherwise
local function rnd1(n)      -- 1..n
    local R = LSUtil and LSUtil.rdm_inst
    if R then return R:random(n) end
    return ZombRand(n) + 1
end

--- A piece for Home or Art, not the one just played (the mod's getMusicPiece).
function LM.piece(old, k)
    local list = {}
    for _, s in ipairs(LM.PIECES[k] or {}) do if s ~= old then list[#list + 1] = s end end
    if #list == 0 then return old end
    return list[rnd1(#list)]
end

--- The mod's picture number n of a theme.
function LM.tex(k, n) return getTexture("media/ui/screenshots/" .. k .. tostring(n) .. ".png") end

-- The next picture's number. A picture stays in memory once shown, about 1 MB each, and Lua cannot let it go (Dec 22
-- 2026): each theme's order is drawn once a session, cut to 24 as the mod cuts its own (MAX_PHOTOS), and gone round.
LM.MAX_PHOTOS = 24
local orders, orderAt = {}, {}
local function nextPicture(th)
    local o = orders[th.k]
    if not o then
        local all = {}
        for n = 0, th.photos do all[#all + 1] = n end    -- (the files start at 0)
        o = {}
        for i = 1, math.min(LM.MAX_PHOTOS, #all) do
            local j = i - 1 + rnd1(#all - i + 1)
            all[i], all[j] = all[j], all[i]
            o[i] = all[i]
        end
        orders[th.k], orderAt[th.k] = o, 0
    end
    orderAt[th.k] = orderAt[th.k] % #o + 1
    return o[orderAt[th.k]]
end

-- ---------------------------------------------------------------------------
-- THE PLAYER: one theme's slideshow and music at a time (LM.P: what plays, else nil)
-- ---------------------------------------------------------------------------
--- Start a theme's slideshow and music (the mod's enableImgMenu).
function LM.start(k)
    local th = theme(k)
    if not th then return end
    LM.stop()
    local sm = getSoundManager()
    sm:playUISound("UIHighlightMainMenuItem")
    local vol = sm:getMusicVolume()
    local n = nextPicture(th)
    local sound = th.loop or LM.piece(LM._lastPiece, k)
    sm:setMusicVolume(0)
    sm:playMusic(sound)
    LM._lastPiece = (not th.loop) and sound or LM._lastPiece
    LM.P = { k = k, sound = sound, vol = vol, digits = { 0, 0, n }, pos = 1, n = n, tex = LM.tex(k, n),
        nextAt = getTimestampMs() + LM.EVERY_MS }
end

--- Stop it and give the menu's music its volume back (the mod's disableImgMenu).
function LM.stop()
    local P = LM.P
    if not P then return end
    LM.P = nil
    local sm = getSoundManager()
    -- The mod's own player took over (the pointer went from the folder straight onto the thrown ball): it started
    -- while ours had the music's volume at nothing, so it kept that nothing to give back, and the menu's music stayed
    -- silent once both had stopped (QA's piece 5 recheck, sighting c). It plays on; the volume it gives back is the
    -- real one, and the volume stays where it put it. Ours stops unless it is the very song it plays (Disco's loop).
    local m = MainScreen and MainScreen.instance
    local bd = m and m.bubbleData
    if bd and bd.menuPlay ~= nil and bd.menuPlay ~= 0 then
        bd.menuOV = P.vol
        if P.sound ~= bd.menuPlay then sm:stopMusic(P.sound) end
        return
    end
    sm:stopMusic(P.sound)
    sm:setMusicVolume(P.vol)
end

-- a picture read from the disk in the background: whole yet?
local function ready(t)
    local ok, r = pcall(function() return t:isReady() end)
    return not ok or r ~= false
end

--- Each frame it plays: the next picture after the delay; Home and Art go on to another piece when one ends.
function LM.tick()
    local P = LM.P
    if not P then return end
    local th = theme(P.k)
    local now = getTimestampMs()
    -- (the last picture stays until the next one is loaded, as in the mod, or the well blinks)
    if P.want and ready(P.want) then P.tex, P.want = P.want, nil end
    if now >= P.nextAt then
        P.nextAt = now + LM.EVERY_MS
        local d = nextPicture(th)
        P.pos = P.pos + 1
        if P.pos > 3 then P.pos = 1 end
        P.digits[P.pos] = d
        P.n, P.want = d, LM.tex(P.k, d)
    end
    -- (a song that cannot play, the game's music at nothing, is tried once a second, not on every frame)
    if not th.loop and (now >= (P.songAt or 0) or now < (P.songNow or 0)) then
        local sm = getSoundManager()
        if not sm:isPlayingMusic() or P.sound ~= sm:getCurrentMusicName() then
            if sm:isPlayingMusic() then sm:stopMusic(sm:getCurrentMusicName()) end
            P.sound = LM.piece(P.sound, P.k)
            LM._lastPiece = P.sound
            sm:playMusic(P.sound)
            P.songNow, P.songAt = now, now + 1000
        end
    end
end

--- Play the theme wanted this frame (nil: none), and move it on.
function LM.sync(want)
    local cur = LM.P and LM.P.k or nil
    if want ~= cur then
        if want then LM.start(want) else LM.stop() end
    end
    LM.tick()
end

-- ---------------------------------------------------------------------------
-- THE MOD'S OWN PARTS: its bubbles (their pictures), Art's counting, Disco's ball
-- ---------------------------------------------------------------------------
local function screen()
    local m = MainScreen and MainScreen.instance
    if m and not m.inGame then return m end
    return nil
end

--- A theme's picture: the mod's bubble as it is now (Art's turns into the secret one), else its file.
function LM.bubbleTex(k)
    local m = screen()
    local b = m and m["bubble_" .. k]
    if b and b.texture then return b.texture end
    return getTexture("media/ui/bubbles/bubble_" .. k .. ".png")
end

--- A click on Art: the mod's own (it counts, and past ten turns the picture).
function LM.artClick()
    local m = screen()
    local b = m and m.bubble_art
    if b and b.onclick then
        local ok, err = pcall(b.onclick, b.target or m, b)
        if not ok and ZeD.logOnce then ZeD.logOnce("Lifestyle art click", err) end
    end
end

--- Is the disco ball out on the desk?
function LM.ballOut() return LM._out == true and screen() ~= nil end

--- Throw the mod's disco ball: the first time out of the folder from (ax, ay), its top left on the screen, at ZeD's
--- size; after that up and toward the screen's middle from where it lies. The mod's own code moves it from there
--- (MainScreen:update) and lets the mouse grab and throw it.
function LM.throw(ax, ay)
    local m = screen()
    local b = m and m.bubble_disco
    if not (b and b.onclick) then return end
    local T = ZeD.T
    local k = T.px(100) / 100
    if not LM._out then
        local sz = T.px(30)
        b:setWidth(sz)
        b:setHeight(sz)
        local x = math.floor(ax - m:getAbsoluteX())
        local y = math.floor(ay - m:getAbsoluteY())
        b:setX(x)
        b:setY(y)
        b.fx, b.fy = x, y
        b.dragging = false
        -- (no hover label: ZeD has no tooltips, the folder's help line says it, and at 1280x800 the label, pushed up
        -- over the ball at the screen's foot, took the pointer off it and the mod's own slideshow never came;
        -- QA's piece 5 run, sighting a. ISImage:updateTooltip puts a showing one away.)
        b.mouseovertext = nil
        LM._out = true
        b:setVisible(true)
        b:onclick()                       -- (the mod's: its gravity on, a whoosh, and it falls)
        b.vy = 0.5 * k
        return
    end
    local dir = (b:getX() + b:getWidth() / 2 < m:getWidth() / 2) and 1 or -1
    b.gravityActive, b.grounded, b.dragging = true, false, false
    b.vx = dir * (6 + ZombRand(6)) * k
    b.vy = -(22 + ZombRand(8)) * k
    getSoundManager():playUISound("UI_WOOSH")
end

-- ---------------------------------------------------------------------------
-- THE DESKTOP'S ICON (media/textures/ZeD/mainmenu/icons/lifestyle.png) and the ZeD menu's item
-- ---------------------------------------------------------------------------
local MM = ZeD.MainMenu
if not MM then return end
local U  = MM.U
local UI = MM.ui

--- Show the Lifestyle folder.
function MM.openLifestyle()
    MM.ctx.open = nil
    MM.showView("lifestyle")
end

local LS_ITEM = { id = "lifestyle", menu = "UI_ZeD_LS_App", open = function() MM.openLifestyle() end }
LS_ITEM.labelFn = function() return tr("UI_ZeD_LS_App") end
MM.leftApps = MM.leftApps or {}
do
    local have = false
    for _, a in ipairs(MM.leftApps) do if a.id == "lifestyle" then have = true end end
    if not have then MM.leftApps[#MM.leftApps + 1] = LS_ITEM end
end
pcall(function() Texture.getSharedTexture("media/textures/ZeD/mainmenu/icons/lifestyle.png", 3) end)

-- ---------------------------------------------------------------------------
-- THE FOLDER WINDOW
-- ---------------------------------------------------------------------------
local WIN_W, PIC = 720, 72      -- design units: the window's width, a bubble's picture

ZeD_MMLifestyle = ZeD_MMWindow:derive("ZeD_MMLifestyle")

function ZeD_MMLifestyle:new()
    local o = ZeD_MMWindow.new(self, "lifestyle")
    o.noResetControl = true
    return o
end

function ZeD_MMLifestyle:onShow()
    self.focusId = "ls:music"
end

-- leaving the window stops the music
function ZeD_MMLifestyle:onViewLeft() LM.stop() end

function ZeD_MMLifestyle:close()
    MM.clickSound()
    LM.stop()
    MM.showView("desktop")
end
function ZeD_MMLifestyle:back() self:close() end

--- The theme pointed at (the controller: the one it is on), else nil.
function ZeD_MMLifestyle:wanted()
    if MM.view ~= "lifestyle" or not self:isVisible() then return nil end
    local m = screen()
    if m and m.bubbleData and m.bubbleData.menuPlay ~= 0 then return nil end   -- (the mod's own ball plays: it has the music)
    if MM.gamepad() then
        local f = self.focusId or ""
        if f:sub(1, 3) == "ls:" then return f:sub(4) end
        return nil
    end
    local hot = MM.ctx.hot or ""
    if hot:sub(1, 13) == "lifestyle:ls:" then return hot:sub(14) end
    return nil
end

--- A click or A on one of the four: Disco throws the ball, Art counts.
function ZeD_MMLifestyle:press(k)
    if MM.gamepad() then self.focusId = "ls:" .. k end
    if k == "disco" then
        local c = self._cellAt and self._cellAt.disco
        if c then LM.throw(self:getAbsoluteX() + c.ix, self:getAbsoluteY() + c.iy) end
    elseif k == "art" then
        LM.artClick()
    end
end

function ZeD_MMLifestyle:getStatusLine()
    return tr(MM.gamepad() and "UI_ZeD_LS_PointPad" or "UI_ZeD_LS_Point")
end

function ZeD_MMLifestyle:prerender()
    local T = ZeD.T
    local L = MM.layout()
    self._specs, self._hits = {}, {}
    local f2 = T.fontF2
    local pad = T.px(U.STACK_PAD)
    local tb = T.titleBarH
    local stripH = MM.bandH()
    local foot = self:footerHeight()
    local w = math.min(T.px(WIN_W), L.tw - T.px(40))
    local bw = w - pad * 2
    local isz = T.px(PIC)
    local nameH = MM.fontH(f2) + T.px(4)
    local rowH = T.px(10) + isz + T.px(6) + nameH + T.px(10)
    local wellH = math.floor(bw * 9 / 16)
    local room = L.th - T.px(U.BAR_H) - T.px(24)
    local h = tb + pad + rowH + pad + wellH + pad + stripH + foot
    if h > room then
        wellH = math.max(T.px(60), wellH - (h - room))
        h = tb + pad + rowH + pad + wellH + pad + stripH + foot
    end
    local x = L.tx + math.floor((L.tw - w) / 2)
    local y = L.ty + T.px(U.BAR_H) + math.floor((L.th - T.px(U.BAR_H) - h) / 2)
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    self.title = getText("UI_mainscreen_ls")
    self.titleStats = { { text = tr("UI_ZeD_LS_Items"), noMark = true } }
    ZeD_Window.prerender(self)

    local gp = MM.gamepad()
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local want = self:wanted()

    -- the four, across a box
    local bx, by = pad, tb + pad
    UI.insetBox(self, bx, by, bw, rowH)
    local cw = math.floor(bw / #LM.THEMES)
    self._cellAt = {}
    for i, th in ipairs(LM.THEMES) do
        local k = th.k
        local id = "ls:" .. k
        local hid = "lifestyle:" .. id
        local cx = bx + (i - 1) * cw
        local c = { x = cx, y = by, w = cw, h = rowH, ix = cx + math.floor((cw - isz) / 2), iy = by + T.px(10) }
        self._cellAt[k] = c
        local onF = false
        if gp and self.focusId == id and ZeD.Focus and ZeD.Focus.mark then
            onF = ZeD.Focus.mark(self, cx + T.px(2), by + T.px(2), cw - T.px(4), rowH - T.px(4), MM.focusOpts(self))
        end
        local out = (k == "disco") and LM.ballOut()
        local tex = LM.bubbleTex(k)
        if tex then self:drawTextureScaledAspect(tex, c.ix, c.iy, isz, isz, out and T.disabledAlpha or 1, 1, 1, 1) end
        -- its name under it, on a theme backing; the one playing in the accent, as a selected icon's name is
        local name = ZeD.Atoms.truncateText(getText("UI_mainscreen_ls_" .. k), f2, cw - T.px(12))
        local nw = MM.textW(f2, name)
        local nx = cx + math.floor((cw - nw) / 2)
        local ly = c.iy + isz + T.px(6)
        local playing = want == k
        if playing then
            local ac, on = T.accent, T.textOnAccent
            self:drawRect(nx - T.px(4), ly, nw + T.px(8), nameH, 1, ac.r, ac.g, ac.b)
            self:drawText(name, nx, ly + T.px(2), on.r, on.g, on.b, 1, f2)
        else
            local tc = onF and T.textOnFocus or T.text
            self:drawText(name, nx, ly + T.px(2), tc.r, tc.g, tc.b, tc.a or 1, f2)
        end
        self._hits[#self._hits + 1] = { id = hid, x = ax + cx, y = ay + by, w = cw, h = rowH, fn = function() self:press(k) end }
        self._specs[#self._specs + 1] = { id = id, noDraw = true, x = cx, y = by, w = cw, h = rowH, row = 1, col = i,
                                          fn = function() self:press(k) end }
        if (playing or (gp and self.focusId == id)) and ZeD.Help then
            local line = getText("UI_mainscreen_ls") .. " - " .. getText("UI_mainscreen_ls_" .. k)
            if k == "disco" then line = line .. ". " .. tr(gp and "UI_ZeD_LS_HelpDiscoPad" or "UI_ZeD_LS_HelpDisco") end
            ZeD.Help.set(self, line)
        end
    end

    -- the picture box: the slideshow while one plays, a plain line otherwise
    LM.sync(want)
    local wy = by + rowH + pad
    UI.insetBox(self, bx, wy, bw, wellH)
    local P = LM.P
    if P and P.tex then
        self:drawTextureScaledAspect(P.tex, bx + T.px(1), wy + T.px(1), bw - T.px(2), wellH - T.px(2), 1, 1, 1, 1)
    else
        local line = self:getStatusLine()
        local lw = MM.textW(f2, line)
        local d = T.textDim
        self:drawText(line, bx + math.max(T.px(8), math.floor((bw - lw) / 2)), wy + math.floor((wellH - MM.fontH(f2)) / 2),
            d.r, d.g, d.b, d.a or 1, f2)
    end

    local stripY = h - foot - stripH
    UI.stripSpecs(self, stripY, w, 1000, {}, { { "close", getText("UI_btn_close"), function() self:close() end, "primary" } })
end

function ZeD_MMLifestyle:render()
    UI.drawStripAndButtons(self)
    ZeD_Window.render(self)
end

function ZeD_MMLifestyle:joyB() self:close() end
function ZeD_MMLifestyle:getFooterPrompts()
    if not MM.gamepad() then return nil end
    if self.focusId == "ls:disco" then
        return { { glyph = "A", label = tr("UI_ZeD_LS_Throw") }, { glyph = "B", label = tr("UI_ZeD_Close") } }
    end
    if self.focusId == "close" then
        return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = tr("UI_ZeD_Close") } }
    end
    return { { glyph = "B", label = tr("UI_ZeD_Close") } }
end
function ZeD_MMLifestyle:keyEscape() self:close(); return true end
function ZeD_MMLifestyle:keyOther(key)
    if key == Keyboard.KEY_RETURN then self:close(); return true end
    return false
end

-- on the desk as the "lifestyle" view (its icon and the ZeD menu reach it through MM.openLifestyle)
MM.addView("lifestyle", "lifestyleWin", function() return ZeD_MMLifestyle:new() end)

-- Whatever leaves the window (the desk put away for a game, another view) leaves the music too; once the menu is
-- gone the ball is back in the mod's hands.
function LM.guard()
    local m = MainScreen and MainScreen.instance
    if LM.P and not (MM.view == "lifestyle" and m and not m.inGame and MM.isUp(m)) then LM.stop() end
    if LM._out and (not m or m.inGame) then LM._out = false end
end
if Events and Events.OnPreUIDraw then Events.OnPreUIDraw.Add(function() pcall(LM.guard) end) end
