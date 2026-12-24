-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenu.lua
-- ============================================================================
-- MAIN MENU + PAUSE MENU. Client; the desk the whole main menu lives on. This
-- file is the room, the menu bar and its pull-downs, the CRT glass, the
-- pointer and the shared window frame; the other ZeD_MainMenu*.lua files hang
-- their screens on it as windows and views. Its organisms: ZeD_MMDesk (the
-- room), ZeD_MMBar, ZeD_MMDrop (an open menu or pop-up), ZeD_MMGlass,
-- ZeD_MMWake, and ZeD_MMWindow (the Project Zomboid window, and in game the
-- pause window). MM holds what every screen shares: the band, the buttons,
-- the scroll bar, the focus mark, the sounds, text measuring.
--
-- The main menu is the owner's desk: one 480 x 270 pixel-art picture drawn
-- at a whole multiple (4x at 1080p, 6x at 1440p, 8x at 4K) so its pixels stay
-- square. The CRT's screen (240 x 180 of those pixels) holds the menu: a menu
-- bar and the Project Zomboid window, a ZeD window like the Character and
-- World windows. Everything is placed from MM.layout(): the room, or on a
-- screen too small for the 1080p menu (a Steam Deck, 720p) the desk leaning
-- in. The wallpaper (the desktop) is vanilla's old painting, Build 42's title
-- video, or one of ZeD OS's patterns, flats and pictures (Settings, Desktop...;
-- ZeD_MainMenuDesktops.lua, Desktops, Nov 22 2026). Small life on the desk: the hard disk light, the floppy
-- light, the warm light from off screen, lightning in the painting. None of it
-- does anything; the case's power button is Quit. The same room comes back
-- after a death (Overrides/Respawn.lua) and after a kick or a lost connection
-- (ZeD_LeftScreen.lua).
--
-- In game, Escape opens the pause window: a ZeD window over the dimmed world.
--
-- How it hangs together. Overrides/MainMenu.lua hooks vanilla's MainScreen and
-- calls in here (MM.attach, MM.afterPrerender, MM.joyDown / joyDir /
-- keyRelease). An item opens its ZeD window, or, where vanilla's screen still
-- does the job, runs vanilla's own handler with vanilla's item
-- (MainScreen.onMenuItemMouseDownMainMenu); vanilla's labels stay alive,
-- parked off-screen. Load Game and New Game (ZeD_MainMenuSaves), Mods,
-- Options, the desktop's icons and the sticky note are made by name in
-- ZeD_MMDesk:createChildren; every other window registers itself with
-- MM.addView, and MM.showView puts one view on the monitor at a time.
-- Vanilla's own screens stay built: when vanilla shows one that has a ZeD
-- window, MM.redirect or MM.mirror puts that view up instead.
--
-- Clicks: every panel here registers hit boxes while it draws and the update
-- pass tests the mouse against them. Child panels do not get mouse events
-- reliably, and on the desk the glass lies over every window and takes the
-- mouse anyway. Buttons act on release over the button that took the press.
-- ============================================================================

require "ISUI/ISPanel"
require "ZeD/Organisms"
require "ZeD/Input/SpatialNav"
require "ZeD/ZeD_MouseTick"
require "ZeD/ZeD_Popups"
require "ZeD/PixelFonts"
require "ZeD/MenuNote"
require "ZeD/ZeD_MainMenuDesktops"   -- ZeD.Desktops: the desktop's options and drawing (Desktops, Nov 22 2026)

ZeD = ZeD or {}
ZeD.MainMenu = ZeD.MainMenu or {}
local MM = ZeD.MainMenu

-- ---------------------------------------------------------------------------
-- THE DESK PICTURE (native pixels of desk.png)
-- ---------------------------------------------------------------------------
local TEX = "media/textures/ZeD/mainmenu/"
local DESK_W, DESK_H = 480, 270
local TUBE_X, TUBE_Y, TUBE_W, TUBE_H = 120, 30, 240, 180   -- the CRT's screen
local EDGE_ROW = 184             -- the desktop's front edge row at the picture's sides
-- margins (only where the tube forces a smaller multiple, e.g. ultrawide): the night room's
-- edges differ by side (the warm light is on the left), so each half of the screen gets its own
-- (measured from the desk render, which is graded to Build 42's night room)
local WALL_L = { r = 0x00 / 255, g = 0x06 / 255, b = 0x13 / 255 }
local WALL_R = { r = 0x00 / 255, g = 0x07 / 255, b = 0x12 / 255 }
local DESK_L = { r = 0x0a / 255, g = 0x06 / 255, b = 0x11 / 255 }
local DESK_R = { r = 0x00 / 255, g = 0x03 / 255, b = 0x12 / 255 }
-- lights and moving parts: { x, y, w, h } in native pixels
local HDD      = { 146, 246, 3, 2 }    -- orange hard disk light (drawn lit in the picture)
local FLOPPY   = { 300, 262, 3, 2 }    -- green floppy light (drawn lit in the picture)
local HDD_OFF    = { r = 0x01 / 255, g = 0x07 / 255, b = 0x0e / 255 }   -- dark lens plastic in the room's light
local FLOPPY_OFF = { r = 0x00 / 255, g = 0x0c / 255, b = 0x14 / 255 }
-- (desk v8, Nov 14 2026: the black radio stands where the boombox was and has no meter, so the drifting tuning
-- needle and its dial picture are gone)
local POWER    = { 126, 243, 10, 10 }  -- the case's power button: Quit
-- the change note on the corkboard: the paper is in the picture, the words are written on it (MM.drawNote)
local NOTE_INK     = { r = 0x00 / 255, g = 0x0f / 255, b = 0x34 / 255 }   -- the note's ballpoint, measured from the render
local NOTE_INK_DIM = { r = 0x00 / 255, g = 0x09 / 255, b = 0x2f / 255 }   -- on a lamp dip
local NOTE_X, NOTE_HEAD_Y, NOTE_HEAD_ROOM = 52, 17, 40                    -- the heading: to the paper's right edge
local NOTE_LINE_Y, NOTE_LINE_MAX = { 30, 37, 44, 51, 58 }, 10             -- the lines: each just above its blue rule

-- The wallpaper: vanilla's old title painting and its lightning frame, drawn from the
-- game's own files (the mod ships no copies of them and overrides none). The game keeps each
-- picture as four tiles, media/ui/Title*.png, 1024 + 896 wide by 1024 + 56 tall, that fit
-- together into 1920 x 1080; here they are scaled to the tube's height and cut to its 4:3
-- around the figures (1440 wide from x 470). The engine draws the same picture itself only
-- when the title video is off, and then under the desk, where it does not show.
local WALL_TILES = { "media/ui/Title.png", "media/ui/Title2.png", "media/ui/Title3.png", "media/ui/Title4.png" }
local WALL_ZAP_TILES = { "media/ui/Title_lightning.png", "media/ui/Title_lightning2.png", "media/ui/Title_lightning3.png", "media/ui/Title_lightning4.png" }
local WALL_W, WALL_H, WALL_SPLIT_X, WALL_SPLIT_Y, WALL_CROP_X = 1920, 1080, 1024, 1024, 470
local WALL_DIM = 0.55        -- the wallpaper sits back behind the windows

-- The desktop choice (Desktops, Nov 22 2026): an option id of ZeD.Desktops ("painting", the painting above;
-- "video", Build 42's own title screen, a video (media/videos/title_screen_background.bik) played on the tube,
-- with the painting standing in while the game's video effects are off; or a pattern, flat or picture). Kept in
-- Zomboid/Lua/ZeD_wallpaper.txt, one line; the old words "original" and "new" still read (ZeD.Desktops.idOf).
local WALL_FILE, WALL_VIDEO = "ZeD_wallpaper.txt", "title_screen_background.bik"
local WALL_VIDEO_W, WALL_VIDEO_H = 1280, 720

-- ---------------------------------------------------------------------------
-- DESIGN UNITS (1 unit = 1 px at 1080p; T.px scales them)
-- ---------------------------------------------------------------------------
local BAR_H, BAR_PAD, BAR_ITEM_PAD = 24, 6, 11
local DROP_MIN_W, DROP_ROW_H, DROP_PAD_X, DROP_PAD_Y, DROP_SEP_H = 236, 26, 16, 3, 9
local DROP_PIC_U, DROP_RIGHT_U = 15, 220   -- a row's button pictures (about this tall), its right-hand words' widest
local MAIN_W, PAUSE_W = 660, 360
local STACK_PAD, STACK_GAP = 12, 8
local CARD_PAD, THUMB, CARD_GAP = 10, 128, 14
local WIDE_H, BIG_PAD_X = 34, 22
local HEAD_H = 37
local MOD_ROW_H = 28   -- (the pause window's Mods page)
local WIN_TOP, WIN_TOP_FIRST = 20, 86   -- below the menu bar: with Continue / without
-- The two framings of the desk: the room, and leaning in where the screen is small.
-- The 1080p menu needs a monitor SMALL_W x SMALL_H design units. Where the room's monitor holds it, the room
-- framing is the only one (every desktop size on Auto lands here). Where it does not (a Steam
-- Deck, 720p, 1366 x 768), the main view and the desktop stay in the room in the small layout (the window
-- narrows to the room left of the icon block) and every other view leans in: the desk at the smallest whole
-- multiple whose monitor holds the menu, the monitor whole on screen, LEAN_BEZEL desk px of the right bezel in
-- view. The move between framings is a dip: DIP_MS to black, the switch, DIP_MS back.
local SMALL_W, SMALL_H = 960, 720
local SMALL_MAIN_MIN_W, SMALL_MAIN_H = 360, 471   -- the band's five buttons; the main window at small text
local LEAN_BEZEL = 10
local DIP_MS = 100

-- (the month names' translation keys; ZeD.tr turns one into the player's language where it shows)
local MONTHS = { "UI_ZeD_MainMenu_MonthJan", "UI_ZeD_MainMenu_MonthFeb", "UI_ZeD_MainMenu_MonthMar",
    "UI_ZeD_MainMenu_MonthApr", "UI_ZeD_MainMenu_MonthMay", "UI_ZeD_MainMenu_MonthJun",
    "UI_ZeD_MainMenu_MonthJul", "UI_ZeD_MainMenu_MonthAug", "UI_ZeD_MainMenu_MonthSep",
    "UI_ZeD_MainMenu_MonthOct", "UI_ZeD_MainMenu_MonthNov", "UI_ZeD_MainMenu_MonthDec" }
local DOT = " | "   -- the separator: ZeD OS's pipe (never a middle dot)

-- ---------------------------------------------------------------------------
-- STATE
-- ---------------------------------------------------------------------------
MM.ctx = MM.ctx or { open = nil, hot = nil, press = nil, wasDown = false }   -- main menu pointer
MM.root  = MM.root  or nil   -- the desk (main menu only)
MM.pause = MM.pause or nil   -- the pause window (in game only)
MM.forceGamepad = MM.forceGamepad or false   -- QA: draw focus + prompts without a controller

-- ---------------------------------------------------------------------------
-- SMALL HELPERS
-- ---------------------------------------------------------------------------
local _tex = {}
-- The desk's pixel art loads with nearest filtering so every pixel stays square at 4x / 6x / 8x;
-- the painting (smooth) loads as getTexture does, linear. Filtering is a per-texture flag fixed
-- at its first load (TextureFlags.FILTER_MIN_NEAREST 1 + FILTER_MAG_NEAREST 2).
local NEAREST = 3
local function tex(path, smooth)
    local t = _tex[path]
    if t == nil then
        if smooth then t = getTexture(path) else t = Texture.getSharedTexture(path, NEAREST) end
        t = t or false
        _tex[path] = t
    end
    return t or nil
end

-- Start the desk's pictures loading while the game is still booting: the engine streams
-- loose textures, and the menu stays dark until these are in (ZeD_MMWake). Asked for once
-- here and not cached, so a texture system not yet ready cannot leave a "missing" behind.
pcall(function()
    for _, n in ipairs({ "desk.png", "desk_lampdim.png" }) do Texture.getSharedTexture(TEX .. n, NEAREST) end
    for i = 1, 4 do getTexture(WALL_TILES[i]); getTexture(WALL_ZAP_TILES[i]) end
end)

local function rnd(a, b) return a + (b - a) * ZombRand(10000) / 10000 end

local function now() return getTimestampMs() end
MM._bootMs = MM._bootMs or now()   -- the About block's UPTIME counts from here (the game's boot)

local function ms() return MainScreen and MainScreen.instance end

--- A controller is driving the menu (vanilla's main-menu joypad has focus on MainScreen).
function MM.gamepad()
    if MM.forceGamepad then return true end
    -- back at the desk after a death (Overrides/Respawn.lua): the respawning player's controller, on the desk
    local r = MM.respawn
    if r then return r.joypadData ~= nil and MM.root ~= nil and r.joypadData.focus == MM.root end
    local jd = JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad()
    return jd ~= nil and jd.focus == ms()
end

--- The controller driving the desk: the main menu's, or the respawning player's.
function MM.joypad()
    local r = MM.respawn
    if r then return r.joypadData end
    return JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad() or nil
end

local _hoverSound = nil
local function hoverSound()
    local sm = getSoundManager()
    if _hoverSound then sm:stopUISound(_hoverSound) end
    local ok, id = pcall(function() return ZeD.uiSound("UIHighlightMainMenuItem") end)
    _hoverSound = ok and id or nil   -- (nil when ZeD setup's UI sounds is Off)
end
local function clickSound() pcall(function() ZeD.uiSound("UIActivateMainMenuItem") end) end

local function textW(font, s) return ZeD.TM:MeasureStringX(font, s) end
local function fontH(font) return ZeD.TM:getFontHeight(font) end

-- A mouse click falls through to the desk only when nothing else is on top of it.
local function blocked()
    if UIManager.isModalVisible and UIManager.isModalVisible() then return true end
    local m = ms()
    if not m then return true end
    if m.termsOfServiceDialog then return true end
    if m.quitToDesktopDialog then return true end
    if m.checkSavefileModal then return true end
    if m.animPopup and m.animPopup:isReallyVisible() then return true end
    if m.infoModList and m.infoModList:isVisible() and m.infoModList:isMouseOver() then return true end
    -- vanilla screens we hand over to (Advanced sounds, the controller page) own the mouse while up
    if m.mainOptions and m.mainOptions.gameSounds and m.mainOptions.gameSounds:isVisible() then return true end
    if MM._vanillaOptions then return true end
    local ds = DebugScenarios and DebugScenarios.instance
    if ds and ds:isVisible() and ds:isMouseOver() then return true end
    if MM.modOver and MM.modOver() then return true end   -- (a mod's window in front of the desk: ZeD_MenuItems.lua)
    return false
end

-- ---------------------------------------------------------------------------
-- LAYOUT: the desk at the largest whole multiple that covers the screen while
-- the CRT's screen stays on it; margins (ultrawide) get the wall and desktop.
-- ---------------------------------------------------------------------------
--- The room: the desk at the largest whole multiple that covers the screen with the monitor on it.
function MM.roomLayout()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local c = MM._layout
    if c and c.sw == sw and c.sh == sh then return c end
    local s = math.max(1, math.ceil(math.max(sw / DESK_W, sh / DESK_H) - 0.001))
    local ox, oy
    while true do
        ox = math.floor((sw - DESK_W * s) / 2)
        oy = math.floor((sh - DESK_H * s) / 2)
        local tx, ty = ox + TUBE_X * s, oy + TUBE_Y * s
        if s <= 1 or (tx >= 0 and ty >= 0 and tx + TUBE_W * s <= sw and ty + TUBE_H * s <= sh) then break end
        s = s - 1
    end
    c = { sw = sw, sh = sh, s = s, ox = ox, oy = oy,
          tx = ox + TUBE_X * s, ty = oy + TUBE_Y * s, tw = TUBE_W * s, th = TUBE_H * s }
    MM._layout = c
    return c
end

-- Does this framing's monitor hold the 1080p menu (SMALL_W x SMALL_H design units)?
function MM.roomHolds(L)
    local T = ZeD.T
    return L.tw >= T.px(SMALL_W) and L.th >= T.px(SMALL_H)
end

-- Leaning in: the desk at the smallest whole multiple whose monitor holds the menu, the monitor whole on the
-- screen and centred top to bottom, LEAN_BEZEL desk px of the right bezel in view and the lamp side getting
-- the rest; the picture slid back where a screen edge would show. nil where the room is already as big
-- as the screen allows (then the room is all there is).
function MM.leanLayout()
    local T = ZeD.T
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local m = T.scale or 1
    local c = MM._lean
    if c and c.sw == sw and c.sh == sh and c.m == m then return c.ok and c or nil end
    local room = MM.roomLayout()
    local want = math.max(1, math.ceil(math.max(T.px(SMALL_W) / TUBE_W, T.px(SMALL_H) / TUBE_H) - 0.001))
    local fitS = math.floor(math.min(sw / TUBE_W, sh / TUBE_H))
    local s = math.min(want, fitS)
    if s <= room.s then MM._lean = { sw = sw, sh = sh, m = m, ok = false }; return nil end
    local oy = math.floor((sh - TUBE_H * s) / 2) - TUBE_Y * s
    local ox = sw - (TUBE_X + TUBE_W + LEAN_BEZEL) * s
    if ox > 0 then ox = 0 end
    if ox + DESK_W * s < sw then ox = sw - DESK_W * s end
    if ox + TUBE_X * s < 0 then ox = -TUBE_X * s end
    if ox + (TUBE_X + TUBE_W) * s > sw then ox = sw - (TUBE_X + TUBE_W) * s end
    if oy > 0 then oy = 0 end
    if oy + DESK_H * s < sh then oy = sh - DESK_H * s end
    if oy + TUBE_Y * s < 0 then oy = -TUBE_Y * s end
    if oy + (TUBE_Y + TUBE_H) * s > sh then oy = sh - (TUBE_Y + TUBE_H) * s end
    c = { sw = sw, sh = sh, m = m, ok = true, lean = true, s = s, ox = ox, oy = oy,
          tx = ox + TUBE_X * s, ty = oy + TUBE_Y * s, tw = TUBE_W * s, th = TUBE_H * s }
    MM._lean = c
    return c
end

--- The small layout fits the room when the main window, narrowed to the room left of the icon block, still
--- holds the band's buttons and ends inside the monitor, and the icon block's columns stay on the monitor.
function MM.smallFits(L)
    local T = ZeD.T
    local blk = MM.iconBlock and MM.iconBlock(L) or nil
    if not blk then return true end
    if L.tw - blk.edge * 2 - blk.w - blk.gap < T.px(SMALL_MAIN_MIN_W) then return false end
    local win = MM.root and MM.root.win
    local h = (win and win.height and win.height > 0) and win.height or T.px(SMALL_MAIN_H)
    if T.px(BAR_H) + T.px(WIN_TOP) + h > L.th then return false end
    return blk.fits
end

-- Which framing the view on show wants.
function MM.wantFraming()
    local room = MM.roomLayout()
    if MM.roomHolds(room) then return "room" end
    if not MM.leanLayout() then return "room" end
    local v = MM.view or "main"
    if v == "main" or v == "desktop" then return MM.smallFits(room) and "room" or "lean" end
    return "lean"
end

--- The framing in use: everything on the desk reads it (the picture, the lights, the
--- power button, the bar, the windows, the pop-ups, the glass). It changes only at the bottom of a dip.
function MM.layout()
    if MM._framing == "lean" then return MM.leanLayout() or MM.roomLayout() end
    return MM.roomLayout()
end

-- Every frame before the desk is drawn: the first framing is taken at once; a change starts a dip (DIP_MS
-- down to black, the switch at the bottom, DIP_MS back up). Power-on, power-off and the wake keep the framing
-- of the view they started in: no dip starts while they run.
function MM.framingTick(t)
    local want = MM.wantFraming()
    if MM._framing == nil then MM._framing = want; return end
    local d = MM._dip
    if d then
        local e = t - d.t0
        if e >= DIP_MS and not d.switched then MM._framing = d.to; d.switched = true end
        if e >= DIP_MS * 2 then MM._dip = nil end
        return
    end
    if want ~= MM._framing and not MM.powerOff and not MM.poweringOn() and not MM.waking then
        MM._dip = { t0 = t, to = want }
    end
end

-- The dip's darkness this frame, 0 to 1 (drawn over the glass).
function MM.dipAlpha(t)
    local d = MM._dip
    if not d then return 0 end
    local e = t - d.t0
    if e < DIP_MS then return e / DIP_MS end
    return math.max(0, 1 - (e - DIP_MS) / DIP_MS)
end

-- the scale's clamp while the desk is up and no game is loaded (shared/ZeD/Scale.lua, S.compute)
if ZeD.Scale then
    ZeD.Scale.menuUp = function()
        local m = MainScreen and MainScreen.instance
        return MM.root ~= nil and m ~= nil and not m.inGame
    end
end

-- native rect -> screen rect
local function nat(L, r) return L.ox + r[1] * L.s, L.oy + r[2] * L.s, r[3] * L.s, r[4] * L.s end

-- ---------------------------------------------------------------------------
-- SMALL LIFE ON THE DESK
-- ---------------------------------------------------------------------------
local life = {}
MM._life = life   -- (the QA bridge, QABridge.lua, can start a lightning strike: life.zap.nextAt = 0)

local function lifeTick(t)
    -- hard disk: a burst of flicker every few seconds
    local h = life.hdd
    if not h then h = { nextAt = t + rnd(1500, 4000), on = false }; life.hdd = h end
    -- a game starting: the disk works the whole time the monitor switches off
    if MM.powerOff and (not h.stopAt or h.stopAt - t < 200) then
        h.stopAt = t + 600
        if not h.flipAt then h.on = true; h.flipAt = t + rnd(30, 140) end
    end
    if h.stopAt then
        if t >= h.stopAt then h.stopAt = nil; h.on = false; h.nextAt = t + rnd(2500, 9000)
        elseif t >= h.flipAt then h.on = not h.on; h.flipAt = t + rnd(30, 140) end
    elseif t >= h.nextAt then
        h.stopAt = t + rnd(250, 1400); h.on = true; h.flipAt = t + rnd(30, 140)
    end
    -- floppy: a read now and then
    local f = life.floppy
    if not f then f = { nextAt = t + rnd(15000, 40000) }; life.floppy = f end
    if f.stopAt then
        if t >= f.stopAt then f.stopAt = nil; f.nextAt = t + rnd(25000, 60000) end
    elseif t >= f.nextAt then
        f.stopAt = t + rnd(700, 1600)
    end
    -- lamp: a few dim / lit beats every so often (odd beats are dim)
    local l = life.lamp
    if not l then l = { nextAt = t + rnd(6000, 15000) }; life.lamp = l end
    if l.beats then
        if t >= l.beatEnd then
            l.i = l.i + 1
            if l.i > #l.beats then l.beats = nil; l.nextAt = t + rnd(9000, 26000)
            else l.beatEnd = t + l.beats[l.i] end
        end
    elseif t >= l.nextAt then
        l.beats = {}
        for i = 1, 2 + ZombRand(3) * 2 do l.beats[i] = rnd(40, 110) end
        l.i = 1; l.beatEnd = t + l.beats[1]
    end
    -- lightning in the painting: a strike, sometimes doubled
    local z = life.zap
    if not z then z = { nextAt = t + rnd(5000, 12000) }; life.zap = z end
    if z.t0 and t - z.t0 > 1200 then z.t0 = nil; z.nextAt = t + rnd(9000, 20000) end
    if not z.t0 and t >= z.nextAt then z.t0 = t; z.double = ZombRand(3) == 0 end
end

local function flash(t, peak)
    if t < 0 then return 0 end
    if t < 50 then return peak * t / 50 end
    return math.max(0, peak * (1 - (t - 50) / 600))
end
local function zapLevel(t)
    local z = life.zap
    if not (z and z.t0) then return 0 end
    local dt = t - z.t0
    local v = flash(dt, 1)
    if z.double then v = math.max(v, flash(dt - 220, 0.75)) end
    return math.min(1, v)
end

-- ---------------------------------------------------------------------------
-- DRAWING THE DESK, THE WALLPAPER, THE GLASS
-- ---------------------------------------------------------------------------
--- The room into panel p at layout L, time t: the margins, the desk picture (dipped on a lamp beat), the
--- change note and the lights. Also ticks the small life (ZeD_LeftScreen.lua draws the room too).
function MM.drawDesk(p, L, t)
    local s = L.s
    -- margins (a screen wider or taller than the picture): wall above the desk's edge, desktop
    -- below, each half of the screen in its own side's colours
    local edge = L.oy + EDGE_ROW * s
    local half = math.floor(L.sw / 2)
    if edge > 0 then
        p:drawRect(0, 0, half, edge, 1, WALL_L.r, WALL_L.g, WALL_L.b)
        p:drawRect(half, 0, L.sw - half, edge, 1, WALL_R.r, WALL_R.g, WALL_R.b)
    end
    if edge < L.sh then
        p:drawRect(0, edge, half, L.sh - edge, 1, DESK_L.r, DESK_L.g, DESK_L.b)
        p:drawRect(half, edge, L.sw - half, L.sh - edge, 1, DESK_R.r, DESK_R.g, DESK_R.b)
    end
    -- the lamp lights the whole left side: on a dim beat the whole picture is the dipped one
    lifeTick(t)
    local l = life.lamp
    local dipped = l.beats and l.i % 2 == 1
    local desk = tex(TEX .. (dipped and "desk_lampdim.png" or "desk.png"))
    if desk then p:drawTextureScaledAspect(desk, L.ox, L.oy, DESK_W * s, DESK_H * s, 1, 1, 1, 1) end
    MM.drawNote(p, L, dipped)

    if not life.hdd.on then
        local x, y, w, h = nat(L, HDD)
        p:drawRect(x, y, w, h, 1, HDD_OFF.r, HDD_OFF.g, HDD_OFF.b)
    end
    if not life.floppy.stopAt then
        local x, y, w, h = nat(L, FLOPPY)
        p:drawRect(x, y, w, h, 1, FLOPPY_OFF.r, FLOPPY_OFF.g, FLOPPY_OFF.b)
    end
end

-- ---------------------------------------------------------------------------
-- THE CHANGE NOTE. The menu writes on the paper in the desk picture, in the game's pixel faces at the desk's
-- own multiple, so a release changes a word list (MenuNote.lua) and the heading follows the version: no art
-- changes.
-- ---------------------------------------------------------------------------
--- The note's heading for a version: 0.3.0-beta4 "BETA 4"; 0.3.0-beta3a "BETA 3A"; a release, 1.0.0, "V1.0";
--- an Unstable build, 1.0.16, "V1.0.16" (Hermit, Dec 2 2026: the note's version number updated); anything else
--- (the dev copy) "DEV".
function MM.noteHeading(v)
    v = tostring(v or "")
    local b = v:match("%-[bB][eE][tT][aA](%w+)$")
    if b then return "BETA " .. b:upper() end
    local maj, min, pat = v:match("^(%d+)%.(%d+)%.?(%d*)")
    if maj and tonumber(maj) >= 1 and not v:find("-", 1, true) then
        if pat ~= "" and tonumber(pat) > 0 then return "V" .. maj .. "." .. min .. "." .. pat end
        return "V" .. maj .. "." .. min
    end
    return "DEV"
end

-- a word's solid runs in a pixel face, added to out as { x, y, w } in art pixels; a glyph the face lacks is left out.
-- Returns the x past the word's last pixel.
local function noteRuns(out, face, s, x, y)
    local F = ZeD.PixelFonts[face]
    local cx = x
    local first = true
    for i = 1, #s do
        local g = F[s:sub(i, i)]
        if g then
            if not first then cx = cx + 1 end
            first = false
            for ry, row in ipairs(g) do
                local col = 1
                while col <= #row do
                    if row:sub(col, col) == "1" then
                        local e = col
                        while row:sub(e + 1, e + 1) == "1" do e = e + 1 end
                        out[#out + 1] = { x = cx + col - 1, y = y + ry - 1, w = e - col + 1 }
                        col = e + 1
                    else
                        col = col + 1
                    end
                end
            end
            cx = cx + #g[1]
        end
    end
    return cx
end
MM._noteRuns = noteRuns

-- what the note says, worked out once
local function noteWords()
    if MM._note then return MM._note end
    local out = {}
    -- the heading, or on a hotfix whose letter does not fit the paper ("BETA 13A" is 45 px, the room 40) the beta's
    -- own number ("BETA 13"); nothing if even that is too wide
    local words = MM.noteHeading(MM.zedVersion())
    -- (a build number too wide for the paper drops back to V1.0)
    local tries = { words, (words:gsub("^(BETA %d+)%a+$", "%1")), (words:gsub("^(V%d+%.%d+)%.%d+$", "%1")) }
    for _, w in ipairs(tries) do
        local head = {}
        if noteRuns(head, "57", w, NOTE_X, NOTE_HEAD_Y) - NOTE_X <= NOTE_HEAD_ROOM then
            for _, r in ipairs(head) do out[#out + 1] = r end
            break
        end
    end
    for i, y in ipairs(NOTE_LINE_Y) do
        local line = ZeD.MenuNote and ZeD.MenuNote[i]
        if line then noteRuns(out, "35", tostring(line):upper():sub(1, NOTE_LINE_MAX), NOTE_X, y) end
    end
    MM._note = out
    return out
end

-- the words, over the desk picture, in the room's light
function MM.drawNote(p, L, dipped)
    local s = L.s
    local c = dipped and NOTE_INK_DIM or NOTE_INK
    local runs = noteWords()
    for i = 1, #runs do
        local r = runs[i]
        p:drawRect(L.ox + r.x * s, L.oy + r.y * s, r.w * s, s, 1, c.r, c.g, c.b)
    end
end

--- The desktop choice, an option id of ZeD.Desktops ("painting", "video", "classic", ...), read from its file once.
--- (Desktops, Nov 22 2026: was MM.wallpaper, "original" or "new"; ZeD.Desktops.idOf reads those old words, and
--- anything it does not know, or no file, gives the painting)
function MM.desktop()
    if MM._wall == nil then
        local l = nil
        local r = ZeD.Compat.fileReader(WALL_FILE)
        if r then
            l = r:readLine()
            r:close()
        end
        MM._wall = ZeD.Desktops.idOf(l)
    end
    return MM._wall
end

--- Choose the desktop and keep the choice in its file (the id, one line). An id that names nothing is the painting.
function MM.setDesktop(id)
    id = ZeD.Desktops.idOf(id)
    MM._wall = id
    local wr = ZeD.Compat.fileWriter(WALL_FILE)
    if wr then wr:write(id .. "\n"); wr:close() end
    clickSound()
end

-- the title video, started once (nil when it cannot play)
local function wallVideo()
    if MM._wallVid == nil then
        MM._wallVid = false
        local ok, v = pcall(getVideo, WALL_VIDEO, WALL_VIDEO_W, WALL_VIDEO_H)
        if ok and v then MM._wallVid = v end
    end
    return MM._wallVid or nil
end

-- The four tiles of a 1920 x 1080 picture, scaled to the tube's height and cut to its 4:3
-- (the tile edges land on the same whole pixels, so no seam shows between them).
local function drawTiles(p, tiles, tx, ty, tw, th, alpha)
    local a, b, c, d = tex(tiles[1], true), tex(tiles[2], true), tex(tiles[3], true), tex(tiles[4], true)
    if not (a and b and c and d) then return false end
    if ZeD.Desktops.menuMod() then return ZeD.Desktops.drawMenuMod(p, a, b, c, d, tx, ty, tw, th, alpha) end
    local k = th / WALL_H
    local x0 = tx - math.floor(WALL_CROP_X * k)
    local x1, x2 = x0 + math.floor(WALL_SPLIT_X * k), x0 + math.floor(WALL_W * k)
    local y1, y2 = ty + math.floor(WALL_SPLIT_Y * k), ty + th
    p:setStencilRect(tx, ty, tw, th)
    p:drawTextureScaled(a, x0, ty, x1 - x0, y1 - ty, alpha, 1, 1, 1)
    p:drawTextureScaled(b, x1, ty, x2 - x1, y1 - ty, alpha, 1, 1, 1)
    p:drawTextureScaled(c, x0, y1, x1 - x0, y2 - y1, alpha, 1, 1, 1)
    p:drawTextureScaled(d, x1, y1, x2 - x1, y2 - y1, alpha, 1, 1, 1)
    p:clearStencilRect()
    return true
end

--- The desktop fills the tube. ZeD OS's own desktops (patterns, flats, art tiles, the flags) draw through
--- ZeD.Desktops.draw, undimmed: they are made at the middle tone. The game's two pictures draw as before (MM.drawGameArt).
--- Both callers come here: the desk's prerender and the left screen's (ZeD_LeftScreen.lua). (Desktops, Nov 22 2026)
function MM.drawWallpaper(p, L, t)
    local id = MM.desktop()
    if ZeD.Desktops.draw(p, id, L.tx, L.ty, L.tw, L.th) then return end
    MM.drawGameArt(p, id, L.tx, L.ty, L.tw, L.th, t, true)
end

--- The game's own picture in the rect x, y, w, h (the tube, or a swatch of the Desktop window), dimmed by WALL_DIM: the
--- title video when id is "video", the game's video effects are on and the video plays; else the painting (cut to its
--- 4:3) with the lightning over it. fresh: advance the video a frame (the tube does; a swatch does only while the tube
--- shows something else, so the video moves once a frame). (Desktops, Nov 22 2026: was the body of MM.drawWallpaper)
function MM.drawGameArt(p, id, tx, ty, tw, th, t, fresh)
    -- the title video, cut to the rect's 4:3 (its middle, where the room is)
    if id == "video" and ZeD.Compat.videoEffectsOn() then
        local v = wallVideo()
        if v then
            p:drawRect(tx, ty, tw, th, 1, 0, 0, 0)
            if fresh then v:RenderFrame() end
            local vw = math.floor(th * 16 / 9)
            p:setStencilRect(tx, ty, tw, th)
            p:drawTextureScaled(v, tx - math.floor((vw - tw) / 2), ty, vw, th, 1, 1, 1, 1)
            p:drawRect(tx, ty, tw, th, WALL_DIM, 0, 0, 0)      -- (inside the clip: in a window that scrolls the rect is one level up until its own clip is back)
            p:clearStencilRect()
            return
        end
    end
    drawTiles(p, WALL_TILES, tx, ty, tw, th, 1)
    local zap = zapLevel(t)
    local mod = ZeD.Desktops.menuMod()
    if mod and not mod.zap then zap = 0 end      -- (a mod's picture with no lightning of its own: not the painting's over it)
    if zap > 0 then drawTiles(p, WALL_ZAP_TILES, tx, ty, tw, th, zap) end
    p:setStencilRect(tx, ty, tw, th)      -- (as the video's dim)
    p:drawRect(tx, ty, tw, th, WALL_DIM, 0, 0, 0)
    p:clearStencilRect()
end

-- The tube's edges falling off into the dark, over everything on the screen.
-- (No scanlines: the director, Dec 4 2026, punch 286: "remove the stripes behind the window on the desktop screens.
-- It should only be in the toolbar." The stripes are ZeD's window title bar's alone.)
function MM.drawGlass(p, L)
    local tx, ty, tw, th = L.tx, L.ty, L.tw, L.th
    MM.drawPowerOff(p, L)   -- (a game starting: the picture collapses under the glass)
    MM.drawPowerOn(p, L)    -- (the menu arriving: the picture opens out of a line)
    local band = math.max(1, math.floor(math.min(tw, th) * 0.008))
    for i = 1, 8 do   -- soft: the menu bar along the top edge keeps its contrast
        local d = i * band
        p:drawRect(tx, ty, tw, d, 0.025, 0, 0, 0)
        p:drawRect(tx, ty + th - d, tw, d, 0.025, 0, 0, 0)
        p:drawRect(tx, ty + d, d, th - 2 * d, 0.025, 0, 0, 0)
        p:drawRect(tx + tw - d, ty + d, d, th - 2 * d, 0.025, 0, 0, 0)
    end
end

-- ---------------------------------------------------------------------------
-- THE MENU ARRIVING: THE MONITOR SWITCHES ON. The switch-on pulls the eye to the
-- monitor as the one spot on the desk that answers. The power-off played backwards
-- and slower, as a 1993 CRT warms up: the room comes up with the tube dark, a dot
-- lights in the middle, draws out into a line, the line opens into the picture, and
-- the picture settles from a phosphor glare. It starts ON_DELAY_FADE after the room's
-- fade begins (ON_DELAY_QUICK with no fade) and takes about 0.95 s; at boot, back from
-- a game and after a mod reload (each builds the menu anew). The pointer waits until
-- the picture is open.
-- ---------------------------------------------------------------------------
local ON_DOT, ON_LINE, ON_OPEN, ON_SETTLE = 90, 140, 240, 480
local ON_DELAY_FADE, ON_DELAY_QUICK = 380, 120   -- after the room's fade starts / with no fade
local ON_GLOW = { r = 0.86, g = 0.94, b = 1.0 }

--- True while the switch-on is still opening the picture (its settle doesn't count): nothing answers yet.
function MM.poweringOn()
    local o = MM.powerOn
    if not o then return false end
    return now() - o.t0 < ON_DOT + ON_LINE + ON_OPEN
end

function MM.drawPowerOn(p, L)
    local o = MM.powerOn
    if not o or MM.powerOff then return end
    local dt = now() - o.t0
    local tx, ty, tw, th = L.tx, L.ty, L.tw, L.th
    if dt >= ON_DOT + ON_LINE + ON_OPEN + ON_SETTLE then MM.powerOn = nil; return end
    local px = math.max(1, L.s)   -- one pixel of the desk picture
    local cx, cy = tx + tw / 2, ty + th / 2
    local c = ON_GLOW
    if dt < 0 then p:drawRect(tx, ty, tw, th, 1, 0, 0, 0); return end   -- dark until it is switched on
    if dt < ON_DOT then
        -- a dot lights in the middle
        local k = dt / ON_DOT
        p:drawRect(tx, ty, tw, th, 1, 0, 0, 0)
        local d = px * 2
        p:drawRect(math.floor(cx - d), math.floor(cy - d), d * 2, d * 2, 0.35 * k, c.r, c.g, c.b)
        p:drawRect(math.floor(cx - d / 2), math.floor(cy - d / 2), d, d, k, c.r, c.g, c.b)
        return
    end
    local d = dt - ON_DOT
    if d < ON_LINE then
        -- the dot draws out into a line, both ways
        local k = d / ON_LINE
        k = 1 - (1 - k) * (1 - k)
        local lw = math.max(px * 2, math.floor(tw * k))
        local lx = math.floor(cx - lw / 2)
        p:drawRect(tx, ty, tw, th, 1, 0, 0, 0)
        p:drawRect(lx, math.floor(cy - px * 1.5), lw, px * 3, 0.3, c.r, c.g, c.b)
        p:drawRect(lx, math.floor(cy - px / 2), lw, px, 1, c.r, c.g, c.b)
        return
    end
    d = d - ON_LINE
    if d < ON_OPEN then
        -- the line opens into the picture, glaring as it goes
        local k = d / ON_OPEN
        k = 1 - (1 - k) * (1 - k)
        local bh = math.max(px, math.floor(th * k))
        local by = math.floor(cy - bh / 2)
        p:drawRect(tx, ty, tw, by - ty, 1, 0, 0, 0)
        p:drawRect(tx, by + bh, tw, ty + th - by - bh, 1, 0, 0, 0)
        p:drawRect(tx, by, tw, bh, 0.85 - 0.5 * k, c.r, c.g, c.b)
        return
    end
    -- the glare settles off the picture
    local k = (d - ON_OPEN) / ON_SETTLE
    p:drawRect(tx, ty, tw, th, 0.35 * (1 - k) * (1 - k), c.r, c.g, c.b)
end

-- ---------------------------------------------------------------------------
-- STARTING A GAME: THE MONITOR SWITCHES OFF
-- The engine draws the loading screen itself, black, and no Lua draws over it.
-- Every vanilla start ends in forceChangeState(LoadingQueueState.new()); from the desk
-- the monitor switches off first, as a 1993 CRT does (the picture squeezes into a
-- bright line, the line into a dot, the dot fades) while the hard disk works, and then
-- the engine takes over. About 0.6 s (OFF_TOTAL); nothing on the desk answers meanwhile.
-- ---------------------------------------------------------------------------
local OFF_SQUEEZE, OFF_LINE, OFF_DOT, OFF_HOLD = 170, 150, 180, 100
local OFF_TOTAL = OFF_SQUEEZE + OFF_LINE + OFF_DOT + OFF_HOLD
local PHOSPHOR = { r = 0.86, g = 0.94, b = 1.0 }

MM._origForceChangeState = MM._origForceChangeState or forceChangeState   -- (kept once, so a Lua reload never wraps the wrapper)
function forceChangeState(state, ...)
    local loading = state ~= nil and instanceof(state, "LoadingQueueState")
    local o = MM.powerOff
    if loading and o and o.state then return end   -- (a second start, Return or A again, while the first switches off)
    local m = ms()
    local root = MM.root
    if loading and not o and root and root:isVisible() and m and not m.inGame then
        MM.switchOff({ state = state })
        return
    end
    return MM._origForceChangeState(state, ...)
end

--- The monitor switches off, and then what waits on it goes on: o.state, vanilla's start (the loading
--- screen); o.run, a function (back at the desk after a death, Play: the game makes the character,
--- Overrides/Respawn.lua, through the same switch-off as starting a game).
function MM.switchOff(o)
    o.t0 = now()
    MM.powerOff = o
    MM.ctx.open, MM.ctx.hot, MM.ctx.press = nil, nil, nil
end

--- From the desk's update: once the switch-off has played, what waited on it goes on (vanilla's start to the
--- loading screen, or o.run). A start that never leaves the menu brings the monitor back after 2 s.
function MM.powerOffTick()
    local o = MM.powerOff
    if not o then return end
    local t = now()
    if (o.state or o.run) and t - o.t0 >= OFF_TOTAL then
        local st, run = o.state, o.run
        o.state, o.run, o.firedAt = nil, nil, t
        if run then run() else MM._origForceChangeState(st) end
    elseif not o.state and not o.run and o.firedAt and t - o.firedAt > 2000 then
        MM.powerOff = nil   -- still on the menu (the start did not go through): the monitor comes back
    end
end

function MM.drawPowerOff(p, L)
    local o = MM.powerOff
    if not o then return end
    local dt = now() - o.t0
    local tx, ty, tw, th = L.tx, L.ty, L.tw, L.th
    local px = math.max(1, L.s)   -- one pixel of the desk picture
    local cx, cy = tx + tw / 2, ty + th / 2
    local c = PHOSPHOR
    if dt < OFF_SQUEEZE then
        -- the picture squeezes toward the middle, brightening as it goes
        local k = dt / OFF_SQUEEZE
        local bh = math.max(px, math.floor(th * (1 - k * k)))
        local by = math.floor(cy - bh / 2)
        p:drawRect(tx, ty, tw, by - ty, 1, 0, 0, 0)
        p:drawRect(tx, by + bh, tw, ty + th - by - bh, 1, 0, 0, 0)
        p:drawRect(tx, by, tw, bh, 0.15 + 0.75 * k, c.r, c.g, c.b)
        return
    end
    p:drawRect(tx, ty, tw, th, 1, 0, 0, 0)
    local d = dt - OFF_SQUEEZE
    if d < OFF_LINE then
        -- the line draws in from both ends
        local k = d / OFF_LINE
        local lw = math.max(px * 2, math.floor(tw * (1 - k * k)))
        local lx = math.floor(cx - lw / 2)
        p:drawRect(lx, math.floor(cy - px * 1.5), lw, px * 3, 0.3, c.r, c.g, c.b)
        p:drawRect(lx, math.floor(cy - px / 2), lw, px, 1, c.r, c.g, c.b)
        return
    end
    d = d - OFF_LINE
    if d < OFF_DOT then
        -- the dot fades
        local a = 1 - d / OFF_DOT
        local ds = px * 2
        p:drawRect(math.floor(cx - ds * 1.5), math.floor(cy - ds * 1.5), ds * 3, ds * 3, a * 0.3, c.r, c.g, c.b)
        p:drawRect(math.floor(cx - ds / 2), math.floor(cy - ds / 2), ds, ds, a, c.r, c.g, c.b)
    end
end

-- ---------------------------------------------------------------------------
-- WHAT THE MENU SHOWS (read from vanilla)
-- ---------------------------------------------------------------------------
--- A game mode's name in the player's language (vanilla's IGUI_Gametime_ words), or the mode as given.
function MM.modeName(mode)
    mode = tostring(mode or "")
    return getTextOrNull("IGUI_Gametime_" .. mode) or mode
end

--- A save folder named by date (vanilla's default) reads "<Mode>, <Mon> <D>".
--- The game's own copies keep their tag: "..._crash" -> "Sandbox, Oct 12 (crash)".
function MM.saveTitle(name, mode)
    name = tostring(name or "")
    local _, mo, d, rest = name:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)_%d%d%-%d%d%-%d%d(.*)$")
    if mo and MONTHS[tonumber(mo)] then
        local t = ZeD.tr("UI_ZeD_MainMenu_SaveDate", MM.modeName(mode), ZeD.tr(MONTHS[tonumber(mo)]), tonumber(d))
        local tag = rest and rest:match("^_(.+)$")
        if tag then t = t .. " (" .. tag:gsub("_", " ") .. ")" elseif rest and rest ~= "" then t = t .. rest end
        return t
    end
    return name
end

--- A save's map list ("Brandenburg, KY;...;Muldraugh, KY"): the whole county reads as
--- Knox Country (vanilla's own name for it); a single map reads as itself.
function MM.mapText(mapName)
    local list = tostring(mapName or "Muldraugh, KY")
    if list:find(";") and list:find("Muldraugh, KY", 1, true) then return ZeD.tr("UI_ZeD_MainMenu_KnoxCountry") end
    return list:match("^[^;]+") or list
end

local function clock12(h, m)
    local h12 = h % 12
    if h12 == 0 then h12 = 12 end
    -- (the order is the language's: Korean, Japanese and Chinese put AM / PM first)
    return ZeD.tr("UI_ZeD_MainMenu_Clock12", h12, string.format("%02d", m),
        ZeD.tr(h >= 12 and "UI_ZeD_MainMenu_PM" or "UI_ZeD_MainMenu_AM"))
end

--- getLastPlayedDate's text -> "Oct 14 2026, 7:52 PM" (unknown shapes pass through)
function MM.playedText(raw)
    raw = tostring(raw or "")
    local y, mo, d, h, mi = raw:match("(%d%d%d%d)[%-/%.](%d%d?)[%-/%.](%d%d?)[ T_](%d%d?)[:%-](%d%d)")
    if not y then
        d, mo, y, h, mi = raw:match("(%d%d?)[%-/%.](%d%d?)[%-/%.](%d%d%d%d)[ T_](%d%d?)[:%-](%d%d)")
    end
    if y and MONTHS[tonumber(mo)] then
        return ZeD.tr("UI_ZeD_MainMenu_PlayedDate", ZeD.tr(MONTHS[tonumber(mo)]), tonumber(d), y, clock12(tonumber(h), tonumber(mi)))
    end
    return raw
end

--- The latest save (vanilla's Continue), read once each time the menu shows.
function MM.refresh()
    MM._cont = false
    local m = ms()
    if not (m and not m.inGame and m.latestSaveOption and m.latestSaveOption:isVisible()) then return end
    local mode, world = MainScreen.latestSaveGameMode, MainScreen.latestSaveWorld
    if not (mode and world) then return end
    local key = mode .. getFileSeparator() .. world
    -- (42.23: where the game refuses these to mods, ZeD_SaveAccess reads them through its own Load screen)
    local SA = ZeD.SaveAccess
    if SA then SA.forget() end
    -- (42.23: before the game has built its Load screen there is nothing to read the save through; the wake
    -- waits for it, then reads the card again: MM.readyChecks.continueInfo)
    MM._contWait = SA and not SA.ready() or false
    local info = SA and SA.info(key) or nil
    if type(info) ~= "table" then info = {} end
    local c = { key = key }
    c.title = MM.saveTitle(info.saveName or world, info.gameMode or mode)
    local who = nil
    if info.players and info.players[1] then who = info.players[1].name end
    c.who = who
    c.dead = info.playerAlive == false
    c.where = MM.modeName(info.gameMode or mode) .. DOT .. MM.mapText(info.mapName)
    local played = SA and SA.lastPlayed(key) or nil
    c.played = played and ZeD.tr("UI_ZeD_MainMenu_LastPlayed", MM.playedText(played)) or nil
    -- a failed picture never takes the menu down with it
    local okT, th = pcall(function() return SA and SA.thumb(key) or nil end)
    c.thumb = okT and th or nil
    MM._cont = c
end
function MM.continueInfo() return MM._cont or nil end

-- the Continue card's picture streams in like the desk's: the menu waits for it (without the
-- wait it pops in about two seconds after the card at boot)
MM.readyChecks = MM.readyChecks or {}
MM.readyChecks.continueInfo = function()
    if not MM._contWait then return true end
    local SA = ZeD.SaveAccess
    if SA and SA.ready() then MM.refresh() end
    return not MM._contWait
end
MM.readyChecks.continueThumb = function()
    local c = MM._cont
    if not (c and c.thumb) then return true end
    local ok, r = pcall(function() return c.thumb:isReady() end)
    return (not ok) or r
end

--- Is there a save to load (vanilla's own flag)?
function MM.hasSaves() local m = ms(); if m and m.hasSaveFiles then return true end; return false end

function MM.modCount()
    local ok, n = pcall(function() return getActivatedMods():size() end)
    return ok and n or 0
end

-- The game's mods for the pause window's Mods page, with vanilla's checks
-- (ISPauseModListUI): not found, not available, errors reported this session.
function MM.pauseMods()
    local t = {}
    local list = getActivatedMods()
    for i = 0, list:size() - 1 do
        local id = list:get(i)
        local info = getModInfoByID(id)
        local e = { id = id, name = id }
        if not info then e.status, e.bad = ZeD.tr("UI_ZeD_MainMenu_ModNotFound"), true
        else
            e.name = info:getName()
            if not info:isAvailable() then e.status, e.bad = ZeD.tr("UI_ZeD_MainMenu_ModNotAvailable"), true
            elseif PauseBuggedModList and PauseBuggedModList[e.name] then e.status, e.bad = ZeD.tr("UI_ZeD_MainMenu_ModErrors"), true end
        end
        t[#t + 1] = e
    end
    return t
end

-- (QA's hunt c30-S1, Dec 22 2026: the page draws every frame, and each asked the game four things about every mod.
-- The list is kept on the window while the page shows, and read again when the number of mods or of mods with errors
-- changes; build drops it on any other page, so each opening reads it afresh.)
function MM.pauseModsKept(win)
    local n, bad = MM.modCount(), 0
    if PauseBuggedModList then for _ in pairs(PauseBuggedModList) do bad = bad + 1 end end
    if not win._modItems or win._modItemsN ~= n or win._modItemsBad ~= bad then
        win._modItems, win._modItemsN, win._modItemsBad = MM.pauseMods(), n, bad
    end
    return win._modItems
end

function MM.version()
    if not MM._version then
        local ok, v = pcall(function() return getCore():getVersion() end)
        MM._version = ok and (tostring(v or ""):match("^(%S+)") or "") or ""   -- "42.21.0 4a0e9546ec" -> "42.21.0"
    end
    return MM._version
end

-- ZeD-UI's own version, from its mod.info (the staged copy is stamped with the build's version,
-- e.g. 0.3.0-beta1). The About block shows it beside the game's build, so a bug report carries both.
function MM.zedVersion()
    if not MM._zedVersion then
        local ok, v = pcall(function()
            local mi = getModInfoByID and getModInfoByID("ZeD_UI")
            return mi and mi:getModVersion()
        end)
        MM._zedVersion = (ok and v and tostring(v) ~= "") and tostring(v) or "?"
    end
    return MM._zedVersion
end

-- the menu bar's clock: real time in the player's 12- or 24-hour choice, read at most once a second
local _clock = { at = -1, s = "", fmt = nil }
function MM.clock()
    local t = now()
    if t - _clock.at < 1000 then return _clock.s end
    _clock.at = t
    local ok24, v24 = pcall(function() return getCore():getOptionClock24Hour() end)
    local fmt = (ok24 and v24 == false) and "h:mm a" or "HH:mm"
    local ok, s = pcall(function()
        if _clock.fmt ~= fmt then _clock.fmt = fmt; _clock.sdf = SimpleDateFormat.new(fmt, Locale.ENGLISH) end
        return _clock.sdf:format(Calendar.getInstance():getTime())
    end)
    _clock.s = ok and tostring(s) or ""
    return _clock.s
end

-- in game: the character, the save, the day and time
function MM.pauseInfo()
    local p = getSpecificPlayer(0)
    local name = getText("EC_CraftLogicTooltip_Paused")
    if p then
        local ok, n = pcall(function() local d = p:getDescriptor(); return d:getForename() .. " " .. d:getSurname() end)
        if ok and n then name = n end
    end
    local save = ""
    if isClient() then
        local ok, s = pcall(getServerName)
        save = ok and tostring(s or "") or ""
    else
        local ok, s = pcall(function() return MM.saveTitle(getWorld():getWorld(), tostring(getWorld():getGameMode())) end)
        save = ok and s or ""
    end
    local gt = getGameTime()
    local day = math.floor((gt:getWorldAgeHours() or 0) / 24) + 1
    local hour, min = gt:getHour(), gt:getMinutes()
    local ok24, v24 = pcall(function() return getCore():getOptionClock24Hour() end)
    local tstr = (ok24 and v24 == false) and clock12(hour, min) or string.format("%02d:%02d", hour, min)
    return { name = name, save = save, when = ZeD.tr("UI_ZeD_MainMenu_DayTime", day, tstr) }
end

-- ---------------------------------------------------------------------------
-- ACTIONS: a ZeD window or page where one stands in; otherwise vanilla's handler with
-- vanilla's item (fire), as when the item is clicked
-- ---------------------------------------------------------------------------
local function fire(field)
    local m = ms()
    local item = m and m[field]
    if not item then return end
    MM.ctx.open = nil
    -- (DK51, Nov 27 2026: a game started past MM.showView, File > Continue, saves the notepad's unsaved words to the
    -- draft first, as every view change does: ZeD_MainMenuNotes.lua)
    if MM.flushNotepad then pcall(MM.flushNotepad) end
    MainScreen.onMenuItemMouseDownMainMenu(item, 0, 0)
end

MM.act = {
    -- (DK19, Nov 27 2026: a window with unsaved work asks first, as for any other way off it)
    continue  = function() if MM.leaveGuard(MM.act.continue) then return end; fire("latestSaveOption") end,
    -- New Game and Load Game open on the monitor (ZeD_MainMenuSaves.lua); vanilla's
    -- SOLO item also copies the default mods into the new game's list
    newGame   = function()
        MM.ctx.open = nil
        local m = ms()
        if not m or m.delay > 0 then return end
        clickSound()
        local other = false
        pcall(function()
            local cur = ActiveMods.getById("currentGame")
            cur:copyFrom(ActiveMods.getById("default"))
            other = ActiveMods.requiresResetLua(cur)
        end)
        -- (QA, Dec 22 2026: Server settings left by the menu bar or an icon, with nothing changed, keeps the server's
        -- mods loaded. The game starts a new world with whatever is loaded and only writes the player's list into the
        -- save, so that world began without the player's mods.) The game's own reload for a new game's mods: it comes
        -- back to this window.
        if other then
            if not MM.leaveGuard(MM.act.newGame, "newgame") then getCore():DelayResetLua("currentGame", "NewGameMods") end
            return
        end
        MM.showView("newgame")
    end,
    load      = function()
        MM.ctx.open = nil
        local m = ms()
        if not m or m.delay > 0 or not MM.hasSaves() then return end
        clickSound()
        MM.showView("load")
    end,
    join      = function() MM.ctx.open = nil; clickSound(); MM.showView("join") end,   -- ZeD_MainMenuJoin.lua (vanilla's item hides the menu after its screen shows)
    host      = function()   -- ZeD_MainMenuHost.lua: vanilla's COOP item without its trailing menu hide
        MM.ctx.open = nil; clickSound()
        local c = ms() and ms().onlineCoopScreen
        -- (Ache, Dec 10 2026: no hosting with ZeD on. 42.23 up to RC3 refuses the screen's look at the saved world
        -- when ZeD is what started it, so the screen never came up: run by the game, ZeD_GameCall.lua)
        if c then ZeD.GameCall.call(c, c.aboutToShow, nil, { done = function() c:setVisible(true, JoypadState.getMainMenuJoypad()) end }) end
    end,
    tutorial  = function() if MM.leaveGuard(MM.act.tutorial) then return end; fire("tutorialOption") end,   -- (DK19, Nov 27 2026)
    options   = function() MM.openOptions() end,   -- ZeD_MainMenuOptions.lua (main menu and in game)
    mods      = function() MM.openMods() end,   -- the mod manager on the monitor (ZeD_MainMenuMods.lua)
    -- (vanilla's WORKSHOP item hides the menu after opening its screen: the monitor's window opens directly)
    workshop  = function() MM.ctx.open = nil; if MM.views and ms() and ms().workshopSubmit then MM.showView("workshop") else fire("workshopOption") end end,
    credits   = function() MM.ctx.open = nil; MM.clickSound(); MM.showView("credits") end,   -- ZeD_MainMenuCredits.lua (vanilla's item hides the menu after opening its screen)
    -- the terms on the monitor (ZeD_MainMenuTerms.lua); vanilla's own window when that view is missing
    tos       = function()
        MM.ctx.open = nil
        local m = ms()
        if not m then return end
        if MM.root and MM.hasView and MM.hasView("terms") then clickSound(); MM.showView("terms") else m:onClickTermsOfService() end
    end,
    reportBug = function() MM.ctx.open = nil; local m = ms(); if m then m:onClickReportBug() end end,
    resetLua  = function() getCore():ResetLua("default", "Force") end,
    scenarios = function()
        MM.ctx.open = nil
        local ds, m = DebugScenarios and DebugScenarios.instance, ms()
        if not (ds and m) then return end
        if ds:isVisible() then ds:setVisible(false)
        else m:removeChild(ds); m:addChild(ds); ds:setVisible(true) end   -- re-added last: above the desk
    end,
    -- quitting asks in the window's band
    askQuit   = function()   -- (from the desktop or another screen the main window comes up to ask)
        MM.ctx.open = nil
        local w = MM.root and MM.root.win
        if not w then return end
        -- (DK19, MM2, Nov 27 2026: the power button and Quit to restart from a window with unsaved work ask its Back
        -- question first; the quit question follows a leave answer)
        if MM.view ~= "main" then
            if MM.leaveGuard(MM.act.askQuit, "main") then return end
            MM.showView("main")
            if MM.view ~= "main" then return end
        end
        w:setConfirm(true)
    end,
    quit      = function()
        if isQuitCooldown() then return end
        local m = ms(); if m then m:quitToDesktop() end
    end,
    -- in game
    resume    = function() fire("returnOption") end,
    -- Players and Invite: pages of the pause window (ZeD_MainMenuPlayers.lua), on the game's data and calls; the game's
    -- own screens only when that file is missing
    players   = function() if not (MM.openPage and MM.openPage("players")) then fire("scoreOption") end end,
    invite    = function() if not (MM.openPage and MM.openPage("invite")) then fire("inviteOption") end end,
    -- the pause window's MODS: its own Mods page (vanilla's was a small unstyled list in the
    -- screen's corner, ISPauseModListUI), on vanilla's data
    modList   = function() local w = MM.pause; if w then w.page = "mods"; w.focusId = nil; clickSound() end end,
    saveQuit  = function() fire("exitOption") end,
}

--- An error card's Open in Mods, in a game (ZeD_Messages.openInMods): the pause window opens on its
--- Mods page with a line saying the Mods screen opens at that file at the main menu (a mod's files
--- change only before a save loads). The pause menu opens the way Escape opens it, then the page
--- is set a few ticks later, once the menu has built its window (as ZeD_SandboxInGame does).
function MM.openPauseMods(name, file)
    MM.pauseJump = { name = tostring(name or ""), file = tostring(file or "") }
    local function show()
        local w = MM.pause
        if w then w.page = "mods"; w.focusId = nil end
    end
    local m = MainScreen and MainScreen.instance
    if m and m:isVisible() then show(); return true end
    local ok = pcall(function() ZeD.openPauseScreen() end)   -- (punch list 241: past the Escape takers)
    if not ok then return false end
    -- (OnTickEvenPaused: the pause screen pauses the game, and OnTick doesn't fire while it is paused)
    local ev = Events.OnTickEvenPaused or Events.OnTick
    local n = 0
    local function tick()
        n = n + 1
        if n < 3 then return end
        ev.Remove(tick)
        show()
    end
    ev.Add(tick)
    return true
end

-- ---------------------------------------------------------------------------
-- THE MENU BAR'S MENUS
-- ---------------------------------------------------------------------------
-- the menu bar's titles, left to right (Debug only while the game runs in debug mode)
function MM.menus()
    -- back at the desk after a death: only the ZeD menu's About block (nothing here leaves the game)
    if MM.respawn then return { { key = "zed", logo = true } } end
    local t = {
        { key = "zed", logo = true },
        { key = "file", title = ZeD.tr("UI_ZeD_MainMenu_MenuFile") },
        { key = "mp", title = getText("IGUI_Gametime_Multiplayer") },
        { key = "settings", title = ZeD.tr("UI_ZeD_MainMenu_MenuSettings") },
    }
    if getDebug() then t[#t + 1] = { key = "debug", title = "Debug" } end
    return t
end

--- A menu's rows: { text, fn, disabled, check } each, "-" for a line, { about = true } for the About block.
--- ZeD_MainMenuNotes.lua wraps this to add its own rows.
function MM.menuItems(key)
    local A, m = MM.act, ms()
    if MM.respawn then return key == "zed" and { { about = true } } or {} end
    if key == "zed" then
        return { { about = true }, "-",
                 { text = ZeD.btnCase(getText("UI_mainscreen_credits")), fn = A.credits },
                 { text = ZeD.tr("UI_ZeD_MainMenu_TermsOfService"), fn = A.tos },
                 { text = ZeD.tr("UI_ZeD_MainMenu_ReportBug"), fn = A.reportBug } }
    elseif key == "file" then
        return { { text = ZeD.btnCase(getText("UI_mainscreen_continue")), fn = A.continue, disabled = not MM.continueInfo() },
                 { text = ZeD.btnCase(getText("UI_NewGameScreen_title")), fn = A.newGame },
                 { text = ZeD.tr("UI_ZeD_MainMenu_LoadGame"), fn = A.load, disabled = not MM.hasSaves() },
                 -- (the game's Tutorial loads no mods: labeled as the game's own)
                 { text = ZeD.tr("UI_ZeD_MainMenu_TutorialVanilla"), fn = A.tutorial },
                 "-",
                 { text = getText("IGUI_Exit"), fn = A.askQuit } }
    elseif key == "mp" then
        return { { text = ZeD.tr("UI_ZeD_MainMenu_JoinServer"), fn = A.join }, { text = ZeD.tr("UI_ZeD_MainMenu_HostGame"), fn = A.host } }
    elseif key == "settings" then
        local t = { { text = ZeD.btnCase(getText("UI_mainscreen_option")), fn = A.options }, { text = ZeD.tr("UI_ZeD_MainMenu_ModsOn", MM.modCount()), fn = A.mods } }
        if m and m.workshopOption then t[#t + 1] = { text = ZeD.btnCase(getText("UI_mainscreen_workshop")), fn = A.workshop } end
        -- (beta 21: the first-launch setup again, to pick, save or load a setup; ZeD_MainMenuWelcome.lua)
        if MM.openWelcome and not (m and m.inGame) then t[#t + 1] = { text = ZeD.tr("UI_ZeD_Welcome_MenuItem"), fn = function() MM.openWelcome() end } end
        -- (Desktops, Nov 22 2026: one row, Desktop..., opens the Desktop window, ZeD_MainMenuDesktopPick.lua; it took the
        -- place of the two wallpaper rows, Original wallpaper and New wallpaper)
        t[#t + 1] = "-"
        t[#t + 1] = { text = ZeD.tr("UI_ZeD_MainMenu_Desktop"), disabled = not MM.openDesktopPick, fn = function() if MM.openDesktopPick then MM.openDesktopPick() end end }
        return t
    elseif key == "debug" then
        local t = { { text = "Reset Lua", fn = A.resetLua } }
        if DebugScenarios and DebugScenarios.instance then t[#t + 1] = { text = "Scenarios", fn = A.scenarios } end
        -- the Lua console: only while the game's console exists (in game, as the game's)
        local DCon = ZeD.DebugConsole
        if DCon and DCon.exists and DCon.exists() then
            t[#t + 1] = { text = ZeD.tr("UI_ZeD_Console_Title"), fn = function() MM.ctx.open = nil; DCon.open() end }
        end
        return t
    end
    return {}
end

-- ---------------------------------------------------------------------------
-- POINTER: hover, press, release over the hit boxes the panels registered
-- (panels top-first). A hit: { id, x, y, w, h (screen px), fn, disabled,
-- menu = key (a menu title), inDrop (a dropdown row), sound (hover sound) }.
-- ---------------------------------------------------------------------------
local function hitAt(panels, mx, my)
    for _, p in ipairs(panels) do
        if p and p:isVisible() and p._hits then
            for i = #p._hits, 1, -1 do
                local h = p._hits[i]
                if mx >= h.x and mx < h.x + h.w and my >= h.y and my < h.y + h.h then return h end
            end
        end
        -- a window is solid: what lies under it (the desktop's icons) does not answer through it
        if p and p.blocksBelow and p:isVisible() then
            local ax, ay = p:getAbsoluteX(), p:getAbsoluteY()
            if mx >= ax and mx < ax + p.width and my >= ay and my < ay + p.height then return nil end
        end
    end
    return nil
end

-- True while a window menu (the window box's list, ZeD_WindowMenu.lua) is the mouse's. It covers the screen and
-- answers its own clicks, and MM.pointer, which looks only at places, pressed the button under the row too, Save and
-- quit among them (QA's hunt N2, Dec 22 2026). A click closes the menu before the next update sees it, so the pointer
-- also waits, after a menu was seen open, for one update with the button up.
local function underMenu(ctx, down)
    local wm = ZeD.WindowMenu and ZeD.WindowMenu.current
    -- (isReallyVisible: a server that drops the player empties the game's list, and the menu is gone with it. QA's menu2-7)
    local open = (wm and wm._ctx and wm._ctx.open and wm:isReallyVisible()) and true or false
    if not open and not ctx.underMenu then return false end
    ctx.underMenu = (open or down) and true or nil
    ctx.hot, ctx.press, ctx.pressMenu, ctx.dragHit, ctx.wasDown = nil, nil, nil, nil, down
    return true
end

--- Run the pointer for one update: hover, press and release over the hit boxes of panels (top first), kept
--- in ctx (MM.ctx on the desk; the pause window and ZeD_LeftScreen.lua's window keep their own).
function MM.pointer(ctx, panels)
    -- (called from update(), which runs every 100 ms: a click between two updates still counts)
    local down = ZeD.MouseTick.down()
    -- (Dec 22 2026: nobody asks for the button in play, so the last click there still counted as down on this pointer's
    -- first update, and the pause page pressed whatever lay under the mouse as it opened; Options likewise, from the
    -- window menu's "ZeD setup...". A pointer that has not run for a second takes no press on its first update.)
    local t = now()
    if t - (ctx.ranAt or 0) > 1000 then ctx.press, ctx.pressMenu, ctx.dragHit, ctx.wasDown = nil, nil, nil, true end
    ctx.ranAt = t
    if underMenu(ctx, down) then return end
    if blocked() then ctx.hot = nil; ctx.press = nil; ctx.dragHit = nil; ctx.wasDown = down; return end
    local h = hitAt(panels, getMouseX(), getMouseY())
    if h and h.disabled then h = nil end
    local id = h and h.id or nil
    if id ~= ctx.hot then
        ctx.hot = id
        if h and h.sound then hoverSound() end
    end
    -- a menu is open: pointing at another title switches to it
    if ctx.open and h and h.menu and h.menu ~= ctx.open then ctx.open = h.menu end
    -- a held press on a draggable box (a slider, a scroll thumb) follows the mouse until release
    if down and ctx.dragHit then ctx.dragHit.drag(getMouseX(), getMouseY()) end
    if not down and ctx.dragHit then ctx.dragHit = nil end
    if down and not ctx.wasDown then
        ctx.press, ctx.pressMenu = id, h and h.menu or nil
        if h and h.drag then ctx.dragHit = h; h.drag(getMouseX(), getMouseY()) end
        if h and h.menu then
            if ctx.open == h.menu then ctx.open = nil else ctx.open = h.menu end   -- the open menu's title closes it
        elseif ctx.open and not (h and h.inDrop) then
            ctx.open = nil          -- a click outside the open menu only closes it
            ctx.press = nil
        end
    elseif not down and ctx.wasDown then
        -- act on release over the press's own box; a menu row also takes a press-drag from its title
        if h and h.fn and (ctx.press == id or (h.inDrop and ctx.pressMenu)) then
            if MM.debugFire then print("[ZeD.MM] fire " .. tostring(id) .. " press=" .. tostring(ctx.press) .. " t=" .. now()) end
            if h.inDrop then ctx.open = nil end   -- a picked row closes its menu (pop-ups too)
            h.fn()
        end
        ctx.press, ctx.pressMenu = nil, nil
    end
    ctx.wasDown = down
end

-- ---------------------------------------------------------------------------
-- THE SCROLL BAR. The menus' lists draw ZeD's own bar, ZeD_ScrollbarState: the arrows, the track, the thumb with
-- its grip, their hover and press states.
-- p: the panel; key: the bar's id, one per list; x, y, w, h: the bar in the panel; scroll: px scrolled; total: the
-- content's height; set(v): takes a new scroll (px). The panel's p._hits gets one hit over the bar: a press goes to the
-- bar (an arrow steps and repeats while held, the track pages, the thumb drags). The wheel and the controller keep
-- moving the list's own scroll; the bar reads it each frame. A list too short for two arrows and a thumb has no
-- arrows (MM.qaNoArrows shows that on any list). opts: step (the list's row height: what an arrow moves), noHit (draw
-- only), inDrop (a pull-down's bar).
-- ---------------------------------------------------------------------------
local BAR_REPEAT_MS = 300   -- an arrow held this long starts repeating
--- Draw a list's scroll bar and lay its hit (the arguments are above). Returns the bar's state.
function MM.scrollBar(p, key, x, y, w, h, scroll, total, set, opts)
    local T = ZeD.T
    local bars = p._zedBars
    if not bars then bars = {}; p._zedBars = bars end
    local sb = bars[key]
    if not sb then
        sb = ZeD_ScrollbarState:new()
        bars[key] = sb
        sb.onScroll = function(pos) if sb._set then sb._set(math.floor(pos * sb._max + 0.5)) end end
        local hit = { id = key }
        hit.drag = function(_, my)
            local ly = my - sb._top
            if not sb._held then
                sb._held, sb._heldAt = true, getTimestampMs()
                sb:handleMouseDown(ly)
            else
                sb:handleMouseMove(ly)
                -- a row every 40 ms, as the game's own lists keep it, not one a frame (Dec 22 2026, QA's hunt c14-S1)
                local now = getTimestampMs()
                if (sb.upPressed or sb.downPressed) and now - sb._heldAt > BAR_REPEAT_MS and now - (sb._repAt or 0) >= 40 then
                    sb._repAt = now
                    sb:setScrollPos(sb.scrollPos + (sb.upPressed and -sb:lineStep() or sb:lineStep()))
                end
            end
        end
        sb._hit = hit
    end
    local maxS = math.max(1, total - h)
    sb.x, sb.y, sb.width, sb.height = x, y, w, h
    sb.arrowH = (h >= w * 2 + T.px(24) and not MM.qaNoArrows) and w or 0
    sb.lineH = opts and opts.step or (ZeD.TM:getFontHeight(T.fontF2) + T.px(10))
    sb.visible = true
    sb._set, sb._max, sb._top = set, maxS, p:getAbsoluteY() + y
    sb:setBarSize(h / math.max(1, total))
    if sb._held and not isMouseButtonDown(0) then
        sb._held = false
        sb:handleMouseUp()
    end
    if not sb.dragging then sb.scrollPos = math.max(0, math.min(1, scroll / maxS)) end
    if not MM.gamepad() and not sb.dragging then
        local mx, my = p:getMouseX(), p:getMouseY()
        if mx >= x and mx < x + w and my >= y and my < y + h then sb:handleMouseMove(my - y) end
    end
    sb:draw(p)
    if opts and opts.noHit then return sb end
    local hit = sb._hit
    hit.x, hit.y, hit.w, hit.h = p:getAbsoluteX() + x, sb._top, w, h
    hit.inDrop = opts and opts.inDrop or nil
    p._hits[#p._hits + 1] = hit
    return sb
end

-- ---------------------------------------------------------------------------
-- THE PAD SCROLL OF A PANE (Nov 16 2026, punch list 258). A pane that scrolls as one unit (a mod's details, a
-- letter, a form) is read to its ends by pad, by the in-game rule (FocusManager.lua's PAD SCROLL, which
-- ZeD_MMWindow:joyDir runs): Up or Down on a control in the pane with more of it that way scrolls it a step until
-- the next control is in sight, and the move leaves the pane only once its end shows. A pane with no control of its
-- own gets one stop over it to read with, which A does nothing on.
-- ---------------------------------------------------------------------------

--- The pane's view for its controls (nil when it fits or the focus code is not there): key names it; vy / vh its
--- shown part in the window; off the scroll now; contentH the whole of it; set(newOff) scrolls it.
function MM.paneView(key, vy, vh, off, contentH, set)
    local Fo = ZeD.Input and ZeD.Input.Focus
    if not (Fo and Fo.scrollView) then return nil end
    return Fo.scrollView(key, vy, vh, off or 0, math.max(0, (contentH or 0) - (vh or 0)), set)
end

-- a read stop's mark: a ring (or the chosen style's hand / corners) around the pane, never a wash over its words
local function _drawReadStop(win, b, hot, focus)
    if focus and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(win, b.x, b.y, b.w, b.h, MM.focusOpts(win, true)) end
end

--- After a pane is drawn: the specs win added from index i0 on that are its controls (pred(spec), nil: every one)
--- take the view v; with none, a read stop over the pane (rect { x, y, w, h }) is added. With v nil (the pane fits)
--- the controls let go of a view they still hold: a control kept from frame to frame kept the last long pane's, and
--- Down on it did nothing in a pane that fits (QA's hunt, Dec 22 2026).
function MM.panePad(win, i0, v, rect, pred, id)
    if not (win and win._specs) then return end
    local n = 0
    for i = i0 or 1, #win._specs do
        local s = win._specs[i]
        if s and not s.band and (not pred or pred(s)) then
            s.scrollView = v
            n = n + 1
        end
    end
    if v and n == 0 and rect then
        win._specs[#win._specs + 1] = { id = id or ((v.key or "pane") .. ":read"), x = rect.x, y = rect.y, w = rect.w, h = rect.h,
                                        scrollView = v, readStop = true, draw = _drawReadStop }
    end
end

-- ---------------------------------------------------------------------------
-- CONTROLS ON THE LIBRARY (ZeD's shared drawing parts). The menu has no FocusManager:
-- a window of the menu says for itself which element holds the controller's focus, and that a
-- controller is driving (MM.gamepad). Everything below hands the library those two facts.
-- ---------------------------------------------------------------------------
local _focusO = { focused = true }
--- the ZeD.Focus.mark opts of the menu's focused element (win: the window, when the panel
--- drawing is not itself inside it; solid: the element is already solid accent)
--- (Nov 14 2026, punch list 213: while the controller is on the menu bar or the desktop's icons, MM.deskAt, the
--- window under them shows no mark of its own; only the bar, its pull-down and the icons, deskOwn, draw theirs)
function MM.focusOpts(win, solid)
    local away = MM.deskAt ~= nil and not (win and win.deskOwn)
    _focusO.win, _focusO.pad, _focusO.solid = win, MM.gamepad() and not away, solid
    return _focusO
end

--- A row, card or cell's wash: the selected one at T.selectionA, a hovered one at T.hover,
--- never both. Drawn under the words.
function MM.rowWash(p, x, y, w, h, selected, hot)
    local T = ZeD.T
    if selected then
        local ac = T.accent
        p:drawRect(x, y, w, h, T.selectionA, ac.r, ac.g, ac.b)
    elseif hot then
        local hv = T.hover
        p:drawRect(x, y, w, h, hv.a or 1, hv.r, hv.g, hv.b)
    end
end

--- A row's whole look: the wash, then the controller's mark when it has the focus. Returns
--- true when the row's words must switch to T.textOnFocus (the "wash" style).
function MM.rowLook(p, x, y, w, h, selected, hot, focused, win)
    MM.rowWash(p, x, y, w, h, selected, hot)
    if focused then return ZeD.Focus.mark(p, x, y, w, h, MM.focusOpts(win)) end
    return false
end

--- The closed box of a pop-up menu, in the library dropdown's look (ZeD_Dropdown): surface 2,
--- a 1u frame, the value in F2, the 5u triangle at the right. hot = the T.hover wash; focused =
--- the controller's mark. Returns true when the words are T.textOnFocus.
function MM.drawDropBox(p, x, y, w, h, text, hot, disabled, focused, win)
    local T = ZeD.T
    local A = ZeD.Atoms
    local alpha = disabled and T.disabledAlpha or 1
    local s2 = T.surf2
    p:drawRect(x, y, w, h, (s2.a or 1) * alpha, s2.r, s2.g, s2.b)
    if hot and not disabled then
        local hv = T.hover
        p:drawRect(x, y, w, h, hv.a or 1, hv.r, hv.g, hv.b)
    end
    local onFocus = false
    if focused then onFocus = ZeD.Focus.mark(p, x, y, w, h, MM.focusOpts(win)) end
    local bs = T.borderS
    A.frame(p, x, y, w, h, bs, alpha)
    local f2 = T.fontF2
    local padX = T.sp.inputPadX
    local tri = T.px(5)
    local tc = onFocus and T.textOnFocus or T.text
    p:drawText(A.truncateText(text or "", f2, w - padX * 2 - tri - T.px(4)), x + padX, y + math.floor((h - fontH(f2)) / 2),
        tc.r, tc.g, tc.b, (tc.a or 1) * alpha, f2)
    A.drawTriangleDown(p, x + w - padX - tri, y + math.floor((h - tri) / 2), tri, ZeD.colorAlpha(T.textDim, alpha))
    return onFocus
end

-- a left / right triangle for an icon button (turn the figure, step a value)
local function glyphTri(name)
    return function(p, x, y, s, c)
        local t = math.max(ZeD.T.px(6), math.floor(s * 0.6))
        ZeD.Atoms[name](p, x + math.floor((s - t) / 2), y + math.floor((s - t) / 2), t, c)
    end
end
MM.glyphLeft = glyphTri("drawTriangleLeft")
MM.glyphRight = glyphTri("drawTriangleRight")

-- ---------------------------------------------------------------------------
-- BUTTON DRAWING: the library's push button and icon button (Molecules.drawButton /
-- drawIconButton): hover is T.hover, the controller's mark is ZeD.Focus.mark, a disabled
-- button is the whole control at T.disabledAlpha. b = { x, y, w, h, text | icon, variant,
-- disabled, keepCase, on, hint, help }
-- ---------------------------------------------------------------------------
local _btnOpts, _keepCase = {}, { keepCase = true }
local function drawBtn(p, b, hot, focus, pressed)
    local T = ZeD.T
    local M = ZeD.Molecules
    local fo = focus and MM.focusOpts() or nil
    if b.radio or b.check then   -- a radio button (one of a few) or a checkbox (on or off) with its words after it; b.on = chosen / ticked
        local A = ZeD.Atoms
        local sz = b.radio and A.radioSize() or T.checkboxSz
        if hot and not b.disabled then
            local hv = T.hover
            p:drawRect(b.x, b.y, b.w, b.h, hv.a or 1, hv.r, hv.g, hv.b)
        end
        local onFocus = focus and ZeD.Focus.mark(p, b.x, b.y, b.w, b.h, MM.focusOpts()) or false
        local sy = b.y + math.floor((b.h - sz) / 2)
        if b.radio then A.drawRadio(p, b.x + T.px(3), sy, b.on, { hover = hot, disabled = b.disabled })
        else A.drawCheckbox(p, b.x + T.px(3), sy, b.on, hot, b.disabled) end
        local f3 = T.fontF3
        local tc = onFocus and T.textOnFocus or T.text
        p:drawText(b.text, b.x + T.px(3) + sz + T.px(6), b.y + math.floor((b.h - fontH(f3)) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * (b.disabled and T.disabledAlpha or 1), f3)
        if hot and b.help then ZeD.Help.set(p, b.help) end
        return
    end
    if b.dropBox then   -- a pop-up menu: the dropdown's closed box with the value in it
        MM.drawDropBox(p, b.x, b.y, b.w, b.h, b.text, hot, b.disabled, focus)
        if hot and b.help then ZeD.Help.set(p, b.help) end
        return
    end
    if b.icon or b.iconFn then   -- an icon button (its name shows as a hint after the shared delay)
        -- (an icon without a folder is a ZeD pixel icon's id, drawn pixel for pixel)
        local pic = b.iconFn or (type(b.icon) == "string" and not b.icon:find("/") and b.icon) or tex(b.icon, true)
        M.drawIconButton(p, b.x, b.y, math.min(b.w, b.h), pic, { hover = hot, active = b.on, disabled = b.disabled,
            pressed = pressed, focus = fo, hint = b.hint, id = b.id, help = b.help or b.hint, tint = (b.variant == "danger") and T.danger or nil })
        return
    end
    local o = _btnOpts
    o.hover, o.disabled, o.focus, o.help, o.win, o.compact = hot, b.disabled, fo, b.help, nil, b.compact
    -- (a spec with keepCase draws its text as given: a key's name)
    M.drawButton(p, b.x, b.y, b.w, b.h, b.text, b.variant, pressed, b.keepCase and _keepCase or nil, o)
end

-- ---------------------------------------------------------------------------
-- THE BAND AT A WINDOW'S FOOT: every screen's own actions, and the question that
-- swaps them out. The library draws it (Molecules.drawBand); this sets it up for the menu:
-- hover and press from the menu's pointer, the focus mark from the window's focusId, and the
-- specs the controller walks (row, col left to right). It is drawn in the window's prerender,
-- so a field standing in the band (a rename, a password) is a child that draws over it.
-- buttons = { { id, text, fn, variant, disabled, help, minW }, ... } the main one last.
-- ask: the left line; a question (red square) unless plain (a label or a status: a square only
-- when a status colour is given).
-- ---------------------------------------------------------------------------
local _bandSpec = {}
--- Draw win's band at y, w wide, and add its buttons to the window's specs on controller row `row`.
--- Returns the band's height.
function MM.band(win, y, w, row, buttons, ask, plain, statusColor)
    local M = ZeD.Molecules
    local ctx = (win.pctx and win:pctx()) or MM.ctx
    local gp = MM.gamepad()
    local list = {}
    for i, b in ipairs(buttons) do
        local hid = win.kind .. ":" .. b.id
        local hot = (not gp) and ctx.hot == hid
        list[i] = { label = b.text, variant = b.variant, disabled = b.disabled, hover = hot and true or false,
                    pressed = hot and ctx.press == hid, id = b.id, minW = b.minW, help = b.help,
                    focus = (gp and win.focusId == b.id) and MM.focusOpts() or nil }
    end
    local sp = _bandSpec
    sp.buttons, sp.win, sp.question, sp.status = list, win, nil, nil
    if ask and ask ~= "" then
        if plain then sp.status = { text = ask, color = statusColor } else sp.question = ask end
    end
    local H, out = M.drawBand(win, 0, y, w, sp)
    for i, b in ipairs(buttons) do
        local r = out.buttons[i]
        win._specs[#win._specs + 1] = { id = b.id, text = b.text, fn = b.fn, variant = b.variant, disabled = b.disabled, help = b.help,
                                        row = row, col = i, x = r.x, y = r.y, w = r.w, h = r.h, band = true }
    end
    win._bandY, win._bandH = y, H
    win._bandAsk = (ask ~= "" and ask) or nil      -- the band's left line as drawn (QA reads it)
    return H
end

--- the band's height
function MM.bandH() return ZeD.Molecules.bandH() end

-- The footer line's plain words for the band's usual buttons, by id (a screen's own help, the sixth
-- field of its spec, wins). What it is and what a press does; a translation key each.
local BAND_HELP = {
    back = "UI_ZeD_MMHelp_Back", close = "UI_ZeD_MMHelp_Close", ["confirm:no"] = "UI_ZeD_MMHelp_Cancel",
    delete = "UI_ZeD_MMHelp_Delete", more = "UI_ZeD_MMHelp_More", play = "UI_ZeD_MMHelp_Play",
    next = "UI_ZeD_MMHelp_Next", mods = "UI_ZeD_MMHelp_ChooseMods", apply = "UI_ZeD_MMHelp_Apply",
    discard = "UI_ZeD_MMHelp_DiscardChanges", defaults = "UI_ZeD_MMHelp_Defaults", start = "UI_ZeD_MMHelp_Start",
    abort = "UI_ZeD_MMHelp_Abort", connect = "UI_ZeD_MMHelp_Connect", refresh = "UI_ZeD_MMHelp_Refresh",
    save = "UI_ZeD_MMHelp_Save", rename = "UI_ZeD_MMHelp_Rename", rewind = "UI_ZeD_MMHelp_Rewind",
    fast = "UI_ZeD_MMHelp_Fast", play_pause = "UI_ZeD_MMHelp_PlayPause", empty = "UI_ZeD_MMHelp_EmptyTrash",
}
--- The footer line's words for a band button's id, or nil when it has none.
function MM.helpFor(id)
    local k = BAND_HELP[id]
    return k and ZeD.tr(k) or nil
end

--- The room a band leaves its left line (a question's text) beside these buttons, in px: the band's
--- width less its edges, the buttons and their gaps, and the line's own mark.
function MM.bandRoom(w, labels)
    local T, M = ZeD.T, ZeD.Molecules
    local used = T.px(8) * 2 + T.px(12)
    for i, l in ipairs(labels) do used = used + M.buttonW(l) + T.px(8) end
    return w - used
end

--- Where a field standing in the band starts: after the band's label (its status line) and a gap.
function MM.bandFieldX(label)
    local T = ZeD.T
    return T.px(8) + textW(T.fontF2, label or "") + T.px(10)
end

--- Lay hit boxes over a window's band buttons, so the pointer can press them.
function MM.bandHits(win)
    local ax, ay = win:getAbsoluteX(), win:getAbsoluteY()
    for _, b in ipairs(win._specs) do
        if b.band then
            win._hits[#win._hits + 1] = { id = win.kind .. ":" .. b.id, x = ax + b.x, y = ay + b.y, w = b.w, h = b.h, fn = b.fn, disabled = b.disabled, sound = true }
        end
    end
end

-- The ZeD mark: a square cut into a Z (top bar, bottom bar, the diagonal between).
local function drawMark(p, x, y, size, c)
    local bar = math.max(1, math.floor(size * 0.22 + 0.5))
    p:drawRect(x, y, size, bar, c.a or 1, c.r, c.g, c.b)
    p:drawRect(x, y + size - bar, size, bar, c.a or 1, c.r, c.g, c.b)
    local sw = math.max(1, math.floor(size * 0.32 + 0.5))
    for row = bar, size - bar - 1 do
        local f = (row + 0.5 - 0.22 * size) / (0.56 * size)
        local xl = math.floor((0.68 - 0.68 * f) * size + 0.5)
        p:drawRect(x + xl, y + row, sw, 1, c.a or 1, c.r, c.g, c.b)
    end
end

-- ============================================================================
-- THE DESK (full screen, a child of MainScreen; main menu only)
-- ============================================================================
ZeD_MMDesk = ISPanel:derive("ZeD_MMDesk")

function ZeD_MMDesk:new()
    local o = ISPanel:new(0, 0, getCore():getScreenWidth(), getCore():getScreenHeight())
    setmetatable(o, self)
    self.__index = self
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._hits = {}
    return o
end

function ZeD_MMDesk:createChildren()
    self.bar = ZeD_MMBar:new()
    self.bar:initialise()
    self:addChild(self.bar)
    -- the desktop's icons (ZeD_MainMenuDesktop.lua), under every window
    if ZeD_MMIcons then
        self.icons = ZeD_MMIcons:new()
        self.icons:initialise()
        self:addChild(self.icons)
    end
    -- the Pasties' fields, one a slot, on the desktop under every window (ZeD_MainMenuNotes.lua; the icon layer draws
    -- their paper and places the fields of the notes on the desk)
    if ZeD_MMSticky then
        self.pasties = {}
        for id = 1, (ZeD.DeskNotes and ZeD.DeskNotes.PASTIES_MAX or 8) do
            local f = ZeD_MMSticky:new(id)
            f:initialise()
            self:addChild(f)
            self.pasties[id] = f
        end
    end
    self.win = ZeD_MMWindow:new("main")
    self.win:initialise()
    self:addChild(self.win)
    -- Load Game and New Game on the monitor (ZeD_MainMenuSaves.lua); one window shows at a time
    self.loadWin = ZeD_MMLoad:new()
    self.loadWin:initialise()
    self:addChild(self.loadWin)
    self.newWin = ZeD_MMNewGame:new()
    self.newWin:initialise()
    self:addChild(self.newWin)
    self.modsWin = ZeD_MMMods:new()
    self.modsWin:initialise()
    self:addChild(self.modsWin)
    self.optsWin = ZeD_MMOptions:new(false)
    self.optsWin:initialise()
    self:addChild(self.optsWin)
    -- the later screens register themselves (MM.addView): map / spawn, ...
    for _, v in ipairs(MM.views) do
        local w = v.make()
        w:initialise()
        self:addChild(w)
        self[v.field] = w
    end
    self.drop = ZeD_MMDrop:new()
    self.drop:initialise()
    self:addChild(self.drop)
    self.drop:setVisible(false)
    self.glass = ZeD_MMGlass:new()   -- drawn over everything on the monitor's screen
    self.glass:initialise()
    self:addChild(self.glass)
    self.wake = ZeD_MMWake:new()     -- added last: dark over everything until the pictures are in
    self.wake:initialise()
    self:addChild(self.wake)
end

function ZeD_MMDesk:prerender()
    MM.framingTick(now())
    local L = MM.layout()
    if self.width ~= L.sw or self.height ~= L.sh then self:setWidth(L.sw); self:setHeight(L.sh) end
    -- the root scale follows the screen at the menu too (no OnTick here: checked every 30 frames)
    local S = ZeD.Scale
    if S and S.refresh then
        self._scaleTick = (self._scaleTick or 0) + 1
        if self._scaleTick >= 30 then
            self._scaleTick = 0
            local r = S.refresh()
            if S._appliedRoot and math.abs(S._appliedRoot - r) > 0.001 then ZeD.applyTheme() end
        end
    end
    local t = now()
    MM.drawDesk(self, L, t)
    MM.drawWallpaper(self, L, t)
    -- the power button: Quit
    self._hits = {}
    local px, py, pw, ph = nat(L, POWER)
    self._hits[1] = { id = "power", x = px, y = py, w = pw, h = ph, fn = MM.act.askQuit }
end

function ZeD_MMDesk:update()
    ISPanel.update(self)
    -- the view's window shows (hidden panels get no update of their own, so this lives here)
    local v = MM.view or "main"
    if self.win:isVisible() ~= (v == "main") then self.win:setVisible(v == "main") end
    if self.loadWin:isVisible() ~= (v == "load") then self.loadWin:setVisible(v == "load") end
    if self.newWin:isVisible() ~= (v == "newgame") then self.newWin:setVisible(v == "newgame") end
    if self.modsWin:isVisible() ~= (v == "mods") then self.modsWin:setVisible(v == "mods") end
    if self.optsWin:isVisible() ~= (v == "options") then self.optsWin:setVisible(v == "options") end
    for _, rv in ipairs(MM.views) do
        local w = self[rv.field]
        if w and w:isVisible() ~= (v == rv.view) then w:setVisible(v == rv.view) end
    end
    if MM.powerOff then
        MM.powerOffTick()   -- a game starting: nothing answers until the engine takes over
    else
        if not MM.waking and not MM.poweringOn() then MM.pointer(MM.ctx, { self.drop, MM.activeWindow(), self.bar, self.icons, self }) end   -- nothing answers in the dark
    end
    -- the pull-down shows while a menu is open
    local open = MM.ctx.open ~= nil
    if self.drop and self.drop:isVisible() ~= open then self.drop:setVisible(open) end
end

-- ============================================================================
-- THE MENU BAR (top of the screen)
-- ============================================================================
ZeD_MMBar = ISPanel:derive("ZeD_MMBar")

function ZeD_MMBar:new()
    local o = ISPanel:new(0, 0, 100, 24)
    setmetatable(o, self)
    self.__index = self
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._hits = {}
    o.pos = {}
    o.deskOwn = true   -- (its focus mark shows while the controller is on it: MM.focusOpts)
    return o
end

function ZeD_MMBar:prerender()
    local T, L = ZeD.T, MM.layout()
    local h = T.px(BAR_H)
    if self.x ~= L.tx or self.y ~= L.ty then self:setX(L.tx); self:setY(L.ty) end
    if self.width ~= L.tw or self.height ~= h then self:setWidth(L.tw); self:setHeight(h) end
    local w = self.width
    local s2, bs = T.surf2, T.borderS
    self:drawRect(0, 0, w, h, 1, s2.r, s2.g, s2.b)
    self:drawRect(0, h - T.px(1), w, T.px(1), bs.a, bs.r, bs.g, bs.b)

    self._hits = {}
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local x = T.px(BAR_PAD)
    local font, logoFont = T.fontF2, T.fontF1
    local markSz = T.px(12)
    -- (Nov 14 2026, punch list 213: the controller's title, MM.ctx.barFocus, carries the mark a window's focused button does)
    local gp = MM.gamepad()
    local padOn = gp and MM.deskAt == "bar" and not MM.ctx.open
    for i, m in ipairs(MM.menus()) do
        local tw = m.logo and markSz or textW(font, m.title)   -- (punch list 280, the director: the big Z alone, no word)
        local iw = tw + T.px(BAR_ITEM_PAD) * 2
        local open = MM.ctx.open == m.key
        if open then self:drawRect(x, 0, iw, h - T.px(1), 1, T.accent.r, T.accent.g, T.accent.b) end
        local onFocus = false
        if padOn and i == (MM.ctx.barFocus or 1) then onFocus = ZeD.Focus.mark(self, x, 0, iw, h - T.px(1), MM.focusOpts(self)) end
        local tx = x + T.px(BAR_ITEM_PAD)
        if m.logo then
            local c = open and T.textOnAccent or (onFocus and T.textOnFocus or T.accentText)
            drawMark(self, tx, math.floor((h - markSz) / 2), markSz, c)
        else
            local c = open and T.textOnAccent or (onFocus and T.textOnFocus or T.text)
            self:drawText(m.title, tx, math.floor((h - fontH(font)) / 2), c.r, c.g, c.b, c.a or 1, font)
        end
        self.pos[m.key] = { x = x, w = iw }
        self._hits[#self._hits + 1] = { id = "menu:" .. m.key, x = ax + x, y = ay, w = iw, h = h, menu = m.key }
        x = x + iw
    end
    -- right: the clock (the build is in the ZeD menu's About block, its one place)
    local right = MM.clock()
    local f3 = T.fontF3
    local d = T.textDim
    self:drawText(right, w - T.px(12) - textW(f3, right), math.floor((h - fontH(f3)) / 2), d.r, d.g, d.b, d.a or 1, f3)
    -- (the bar is a panel of the desk, not a window: it draws its own mark pass, as the pull-down does)
    if padOn then ZeD.Focus.drawOverlay(self, self) end
end

-- ============================================================================
-- THE OPEN MENU (a pull-down under its title)
-- ============================================================================
ZeD_MMDrop = ISPanel:derive("ZeD_MMDrop")

function ZeD_MMDrop:new()
    local o = ISPanel:new(0, 0, 10, 10)
    setmetatable(o, self)
    self.__index = self
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._hits = {}
    o.deskOwn = true   -- (a pull-down opened from the menu bar keeps its mark: MM.focusOpts)
    return o
end

-- The ZeD menu's About block. The boilerplate is about the fictional Zero Day OS
-- kernel the owner of this desk and computer built — half crazy idealist, half
-- prepper, never a feature list. Their words, then a few live facts the way an
-- About This Macintosh box gives them. The game's build shows here and nowhere
-- else on the menu.
local ABOUT_W = 340   -- design units: the block's text width
-- The owner's words, typed by the owner. Kept rough on purpose — it should sound
-- disorganized: the spelling, the missing apostrophes, the run-on, the asides.
-- Do not tidy it.
-- (the draft lives in Translate/EN/UI.json as UI_ZeD_MainMenu_AboutPara; a translator keeps it rough too)
local ABOUT_PARAS = { "UI_ZeD_MainMenu_AboutPara" }
local function aboutRows()
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3
    local hf = ZeD.Font.sdf.head
    local z = 22 * (T.scale or 1) / (hf.face or 64)
    local rows = { { "title", "Zero Day OS", nil, math.floor(ZeD.Text.height(hf, z)) + T.px(2), z } }
    rows[#rows + 1] = { "sub", ZeD.tr("UI_ZeD_MainMenu_AboutSub"), nil, fontH(f3) + T.px(8) }
    for i, p in ipairs(ABOUT_PARAS) do
        if i > 1 then rows[#rows + 1] = { "gap", nil, nil, T.px(6) } end
        local kind = "para"
        for _, l in ipairs(ZeD.Atoms.wrapText(ZeD.tr(p), f2, T.px(ABOUT_W))) do rows[#rows + 1] = { kind, l, nil, fontH(f2) + T.px(2) } end
    end
    rows[#rows + 1] = { "gap", nil, nil, T.px(8) }
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local up = math.floor((now() - (MM._bootMs or now())) / 60000)
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutEncryption"), ZeD.tr("UI_ZeD_MainMenu_AboutEncryptionValue"), T.px(18) }
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutPhoneTaps"), ZeD.tr("UI_ZeD_MainMenu_AboutPhoneTapsValue"), T.px(18) }
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutUptime"), (up >= 60) and ZeD.tr("UI_ZeD_MainMenu_UptimeHours", math.floor(up / 60), string.format("%02d", up % 60)) or ZeD.tr("UI_ZeD_MainMenu_UptimeMinutes", up), T.px(18) }
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutDisplay"), sw .. " x " .. sh .. DOT .. string.format("%.2fx", T.scale or 1), T.px(18) }
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutZeD"), MM.zedVersion(), T.px(18) }
    rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutGame"), ZeD.tr("UI_ZeD_MainMenu_BuildVersion", MM.version()), T.px(18) }
    return rows
end
local function aboutHeight(rows)
    local h = 0
    for _, r in ipairs(rows) do h = h + r[4] end
    return h
end

-- The items of the open menu: a menu-bar title's, or a pop-up a window opened at a button
-- (MM.openPopup: MORE, PLAYING AS). Returns items plus the bar position or the pop-up.
function MM.openItems()
    local key = MM.ctx.open
    if not key then return nil end
    local bar = MM.root and MM.root.bar
    local pos = bar and bar.pos[key]
    if pos then return MM.menuItems(key), pos, nil end
    local pop = MM.popup
    if pop and pop.key == key then return pop.items, nil, pop end
    return nil
end

--- Opens a pop-up menu at a button: anchor = { x, y, w, h } in screen px; up = above it, right-aligned.
--- An item is "-" (a line) or { text, fn, check, disabled }, and may carry header = true (a dim title row, never
--- picked; give it disabled = true too), pad = { roles } (button pictures before the words, ZeD_PadGlyphs) and
--- right = "..." (dim words at the row's right end). MM.popup.back, when set, is what the controller's B opens
--- instead of only closing (a pull-down opened from another goes back to it).
function MM.openPopup(key, items, anchor, up)
    MM.popup = { key = key, items = items, anchor = anchor, up = up }
    MM.ctx.open = key
    MM.ctx.openSeq = (MM.ctx.openSeq or 0) + 1
    MM.ctx.dropFocus = 1
    MM.ctx.dropScroll = 0
end

-- A pop-up's room (top, bottom, left, right): the monitor's screen on the desk (at the menu, and back
-- at the desk after a death, where the game is loaded but the desk is up: Overrides/Respawn.lua; at
-- Deck size the desk leans in and the room past the monitor is the desk's wood), the game screen in game.
function MM.popRoom()
    local T = ZeD.T
    local m = ms()
    if m and m.inGame and not MM.respawn then
        return T.px(8), getCore():getScreenHeight() - T.px(8), 0, getCore():getScreenWidth()
    end
    local L = MM.layout()
    return L.ty + T.px(4), L.ty + L.th - T.px(4), L.tx + T.px(4), L.tx + L.tw - T.px(4)
end

-- The live rows of the open menu (the controller walks these).
function MM.dropLive()
    local items = MM.openItems()
    local live = {}
    for _, it in ipairs(items or {}) do
        if type(it) == "table" and it.text and not it.disabled then live[#live + 1] = it end
    end
    return live
end

-- ZeD.Popups' hooks for the open menu or pop-up (ZeD_Popups.lua, the director, Nov 23 2026): no player (rule c
-- off), and MM.pointer already shuts it on a press outside (that press only shuts it, as before: noPress). What
-- ZeD.Popups adds is the shut when the menu is not drawn (its window hid).
function MM.popIsOpen() return MM.ctx.open ~= nil end
function MM.popClose() MM.ctx.open = nil end
MM._popOpts = { noPlayer = true, noPress = true, isOpen = MM.popIsOpen }

-- The colour palettes (Options, Looks, Mods: w._palette) the same way: their windows shut them on a press
-- outside already (noPress); ZeD.Popups adds the shut when the palette is not drawn. slot names the window.
function MM.palIsOpen(w) return w._palette ~= nil end
function MM.palClose(w) w._palette = nil end
function MM.palShown(w, slot)
    local Pp, r = ZeD.Popups, w._paletteRect
    if not (Pp and r) then return end
    local po = Pp.opts(w, slot, MM.palIsOpen, nil)
    po.noPlayer, po.noPress = true, true
    Pp.shownAt(po.key, nil, MM.palClose, po, r.x, r.y, r.w, r.h)
end

function ZeD_MMDrop:prerender()
    self._hits = {}
    local key = MM.ctx.open
    local items, pos, pop = MM.openItems()
    if not items then return end
    if ZeD.Popups then ZeD.Popups.shown("mm:menu", nil, MM.popClose, MM._popOpts) end
    local bar = MM.root and MM.root.bar
    local T = ZeD.T
    local font, f1, f3 = T.fontF2, T.fontF1, T.fontF3
    local rowH, padX, padY, sepH = T.px(DROP_ROW_H), T.px(DROP_PAD_X), T.px(DROP_PAD_Y), T.px(DROP_SEP_H)
    -- size
    local w, h = T.px(DROP_MIN_W), padY * 2
    local PG = ZeD.PadGlyphs
    local gset = PG and (PG.set() or "xbox")
    local gk = PG and PG.k(T.px(DROP_PIC_U)) or 1
    for _, it in ipairs(items) do
        if it == "-" then h = h + sepH
        elseif it.about then
            w = math.max(w, T.px(ABOUT_W) + padX * 2)
            h = h + T.px(10) * 2 + aboutHeight(aboutRows())
        else
            local iw = textW(it.header and f1 or font, it.text) + padX * 2
            if it.pad and PG then iw = iw + PG.width(it.pad, gk, gset) + T.px(6) end
            if it.right then iw = iw + T.px(20) + math.min(textW(f3, it.right), T.px(DROP_RIGHT_U)) end
            w = math.max(w, iw)
            h = h + rowH
        end
    end
    local step = T.hair   -- (System 7's hard shadow: 1u right and down)
    local x, y
    if pos then
        x, y = bar.x + pos.x, bar.y + bar.height
    else
        local an = pop.anchor
        w = math.max(w, an.w)
        if pop.up then x, y = an.x + an.w - w, an.y - h - T.px(2)   -- above the button, right edges lined up
        else x, y = an.x, an.y + an.h + T.px(2) end                  -- below it
    end
    -- room: the monitor's screen at the menu, the game screen in game. A list that does not
    -- fit below its box opens above it when there is more room there, else it is cut and scrolls.
    local full = h
    local limL, limR = 0, getCore():getScreenWidth()
    if not pos then
        local limTop, limBot
        limTop, limBot, limL, limR = MM.popRoom()
        local an = pop.anchor
        if not pop.up and y + h > limBot then
            local below, above = limBot - y, an.y - T.px(2) - limTop
            if above >= h then y = an.y - h - T.px(2)
            elseif above > below then h = above; y = limTop
            else h = math.max(rowH * 3, below) end
        elseif pop.up and y < limTop then
            h = math.max(rowH * 3, an.y - T.px(2) - limTop); y = limTop
        end
    else
        -- (DK21, Nov 27 2026: a menu bar pull-down is cut to the same room and scrolls, the ZeD menu's About block
        -- at 1280 x 800 or with Large text ran past the tube's foot)
        local _, limBot
        _, limBot, limL, limR = MM.popRoom()
        if y + h > limBot then h = math.max(rowH * 3, limBot - y) end
    end
    local scrollMax = math.max(0, full - h)
    local dropBarW = T.sp.scrollbarW
    if scrollMax > 0 then
        -- (wider by the bar, so it covers no words; kept on the screen)
        w = w + dropBarW
        x = math.max(0, math.min(x, getCore():getScreenWidth() - w))
    end
    if not pos then x = math.max(limL, math.min(x, limR - w))   -- (a pop-up stays on its room side to side too)
    else x = math.max(0, math.min(x, limR - w)) end              -- (a pull-down, DK21: kept off the tube's right edge)
    MM.ctx.dropScrollMax = scrollMax
    MM.ctx.dropScroll = math.max(0, math.min(MM.ctx.dropScroll or 0, scrollMax))
    local off = MM.ctx.dropScroll
    if self.x ~= x or self.y ~= y then self:setX(x); self:setY(y) end
    if self.width ~= w + step or self.height ~= h + step then self:setWidth(w + step); self:setHeight(h + step) end
    -- where the open list is on the screen (the Looks screen's hair pictures hide only under it)
    local at = MM.ctx.dropAt or {}
    MM.ctx.dropAt = at
    at.key, at.seq, at.x, at.y, at.w, at.h = key, MM.ctx.openSeq, self:getAbsoluteX(), self:getAbsoluteY(), w + step, h + step

    local s1, bs = T.surf1, T.borderS
    ZeD.Atoms.drawHardShadow(self, 0, 0, w, h)
    self:drawRect(0, 0, w, h, 1, s1.r, s1.g, s1.b)
    ZeD.Atoms.frame(self, 0, 0, w, h, bs)

    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local gp = MM.gamepad()
    local cy = padY - off
    local live = 0
    if scrollMax > 0 then self:setStencilRect(T.px(1), T.px(1), w - T.px(2), h - T.px(2)) end
    for i, it in ipairs(items) do
        if it == "-" then
            self:drawRect(0, cy + math.floor((sepH - T.px(1)) / 2), w, T.px(1), bs.a, bs.r, bs.g, bs.b)
            cy = cy + sepH
        elseif it.about then
            local rows = aboutRows()
            local ly = cy + T.px(10)
            local f2 = T.fontF2
            local kvX = padX + T.px(96)   -- room for the longest label (ENCRYPTION, PHONE TAPS)
            for _, r in ipairs(rows) do
                local kind = r[1]
                if kind == "title" then
                    local a = T.accent
                    ZeD.Text.draw(self, ZeD.Font.sdf.head, r[2], padX, ly, r[5], a.r, a.g, a.b, a.a or 1, "l")
                elseif kind == "sub" then
                    local d = T.textDim
                    self:drawText(r[2], padX, ly, d.r, d.g, d.b, d.a or 1, f3)
                elseif kind == "para" or kind == "shout" then
                    local c = (kind == "shout") and T.accent or T.text
                    self:drawText(r[2], padX, ly, c.r, c.g, c.b, c.a or 1, f2)
                elseif kind == "kv" then
                    local a, c = T.accent, T.text
                    self:drawText(r[2], padX, ly + math.floor((r[4] - fontH(f1)) / 2), a.r, a.g, a.b, a.a or 1, f1)
                    self:drawText(r[3], kvX, ly + math.floor((r[4] - fontH(f3)) / 2), c.r, c.g, c.b, c.a or 1, f3)
                end
                ly = ly + r[4]
            end
            cy = cy + T.px(10) * 2 + aboutHeight(rows)
        elseif it.header then
            -- a title row: the words in the chrome face, dim, never picked
            local d = T.textDim
            self:drawText(it.text, padX, cy + math.floor((rowH - fontH(f1)) / 2), d.r, d.g, d.b, d.a or 1, f1)
            cy = cy + rowH
        else
            local id = "drop:" .. key .. ":" .. i
            if not it.disabled then live = live + 1 end
            -- the pointer's row (T.hover) or the controller's (its mark; MM.ctx.dropFocus counts live rows)
            local hov, foc = false, false
            if not it.disabled then
                if gp then foc = (live == (MM.ctx.dropFocus or 1)) else hov = (MM.ctx.hot == id) end
            end
            local onFocus = false
            if hov then MM.rowWash(self, 0, cy, w, rowH, false, true)
            elseif foc then
                -- (a pull-down is a panel of the desk, not a window: it draws its own mark pass below)
                local fo = MM.focusOpts(self)
                fo.win = self
                onFocus = ZeD.Focus.mark(self, 0, cy, w, rowH, fo)
            end
            -- the controller's row stays in view
            if foc and scrollMax > 0 then
                if cy < padY then MM.ctx.dropScroll = off - (padY - cy)
                elseif cy + rowH > h - padY then MM.ctx.dropScroll = off + (cy + rowH - (h - padY)) end
            end
            local c = onFocus and T.textOnFocus or T.text
            local a = (c.a or 1) * (it.disabled and T.disabledAlpha or 1)
            local tx = padX
            if it.pad and PG then tx = tx + PG.draw(self, it.pad, padX, cy, rowH, gk, gset) + T.px(6) end
            if it.right then
                local dc = onFocus and T.textOnFocus or T.textDim
                local rw = math.min(textW(f3, it.right), T.px(DROP_RIGHT_U))
                local rx = w - padX - rw - ((scrollMax > 0) and dropBarW or 0)
                self:drawText(ZeD.Atoms.truncateText(it.right, f3, rw), rx, cy + math.floor((rowH - fontH(f3)) / 2), dc.r, dc.g, dc.b, (dc.a or 1) * a, f3)
            end
            self:drawText(it.text, tx, cy + math.floor((rowH - fontH(font)) / 2), c.r, c.g, c.b, a, font)
            if it.check then   -- (the chosen one of a set: a lit square in the margin, as System 7 ticks it)
                local sq = T.px(6)
                self:drawRect(math.floor((padX - sq) / 2), cy + math.floor((rowH - sq) / 2), sq, sq, a, c.r, c.g, c.b)
            end
            local top, bot = math.max(cy, 0), math.min(cy + rowH, h)
            if bot > top then
                self._hits[#self._hits + 1] = { id = id, x = ax, y = ay + top, w = w, h = bot - top, fn = it.fn, disabled = it.disabled, inDrop = true }
            end
            cy = cy + rowH
        end
    end
    if scrollMax > 0 then
        self:clearStencilRect()
        MM.scrollBar(self, "drop:track", w - dropBarW - T.px(1), T.px(1), dropBarW, h - T.px(2), off, full, function(v) MM.ctx.dropScroll = v end, { inDrop = true, step = rowH })
    end
    -- the controller's mark over the rows (the hand, the corners, the ants), after the list
    if gp then ZeD.Focus.drawOverlay(self, self) end
end

--- the wheel over an open pull-down scrolls it
function MM.dropWheel(del)
    if not MM.ctx.open or (MM.ctx.dropScrollMax or 0) <= 0 then return false end
    MM.ctx.dropScroll = (MM.ctx.dropScroll or 0) + del * ZeD.T.px(DROP_ROW_H) * 2
    return true
end

-- ============================================================================
-- THE WAKE-UP. At boot the engine is still streaming loose textures when the menu
-- first draws: without this panel the menu bar and the windows would show for about
-- 2.6 s over the bare margin colours before the desk and the wallpaper arrive. This
-- panel, the desk's last child, keeps the whole screen dark until those pictures are
-- ready (or WAKE_GIVE_UP_MS has passed), then fades the room up. Back from a game they
-- are already loaded, and it steps aside at once.
-- ============================================================================
local WAKE_FADE_MS, WAKE_GIVE_UP_MS = 450, 10000
local function texReady(path, smooth)
    local t = tex(path, smooth)
    if not t then return true end   -- a missing picture: nothing to wait for
    local ok, r = pcall(function() return t:isReady() end)
    if ok then return r and true or false end
    return true
end
-- (other files add pictures to wait for: MM.readyChecks, functions that return false while not in)
MM.readyChecks = MM.readyChecks or {}
function MM.assetsReady()
    if not (texReady(TEX .. "desk.png") and texReady(TEX .. "desk_lampdim.png")) then return false end
    for i = 1, 4 do
        if not (texReady(WALL_TILES[i], true) and texReady(WALL_ZAP_TILES[i], true)) then return false end
    end
    for _, fn in pairs(MM.readyChecks) do
        local ok, r = pcall(fn)
        if ok and r == false then return false end
    end
    return true
end

ZeD_MMWake = ISPanel:derive("ZeD_MMWake")

function ZeD_MMWake:new()
    local o = ISPanel:new(0, 0, getCore():getScreenWidth(), getCore():getScreenHeight())
    setmetatable(o, self)
    self.__index = self
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    return o
end

function ZeD_MMWake:prerender()
    local t = now()
    if not self._t0 then self._t0 = t; MM.waking = true end
    if not self._readyAt and (MM.assetsReady() or t - self._t0 > WAKE_GIVE_UP_MS) then
        self._readyAt = t
        MM.waking = false
        if t - self._t0 < 50 then self._done = true end   -- ready on the first frame: no fade
        -- the monitor switches on as the room comes up (at once when there was no fade)
        -- (back to the desk after a death, Overrides/Respawn.lua: the monitor switches on there too)
        local m = ms()
        if not (m and m.inGame) or MM.respawn then MM.powerOn = { t0 = t + (self._done and ON_DELAY_QUICK or ON_DELAY_FADE) } end
    end
    local a = self._readyAt and (1 - (t - self._readyAt) / WAKE_FADE_MS) or 1
    if self._done or a <= 0 then
        self._done = true
        MM.waking = false
        self:setVisible(false)
        return
    end
    local L = MM.layout()
    if self.width ~= L.sw or self.height ~= L.sh then self:setWidth(L.sw); self:setHeight(L.sh) end
    self:drawRect(0, 0, self.width, self.height, a, 0, 0, 0)
end
function ZeD_MMWake:render() end

-- ============================================================================
-- THE GLASS (the tube's edge) and the power button's label
-- ============================================================================
ZeD_MMGlass = ISPanel:derive("ZeD_MMGlass")

function ZeD_MMGlass:new()
    local o = ISPanel:new(0, 0, getCore():getScreenWidth(), getCore():getScreenHeight())
    setmetatable(o, self)
    self.__index = self
    o.background = false
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    return o
end

-- A press on a text field goes through the glass to the field itself. The glass sits over every
-- window and takes every press, so otherwise a field would take the keys only where its window
-- laid a hit box that focuses it (the description editor and the Workshop form lay none). The
-- field answers the press the way the game's own fields do: it takes the keys, puts the caret
-- where it was pressed and selects with a drag. Everything else stays on the glass for ZeD's hit
-- boxes, and so does a press on a field that some other box covers (a pop-up drawn over it, an
-- open menu).
local function isEntry(c)
    return c.javaObject ~= nil and c.getInternalText ~= nil and c.setMultipleLine ~= nil
end
-- (only a field that is drawn: visible all the way up, inside its window, and inside every
-- parent it sits in; a field parked off a scrolled pane or under a hidden parent never answers)
local function entryAt(p, mx, my)
    if not (p and p.children) then return nil end
    for _, c in pairs(p.children) do
        if c and c.javaObject and c:isVisible() then
            local cx, cy = c:getAbsoluteX(), c:getAbsoluteY()
            if mx >= cx and mx < cx + c.width and my >= cy and my < cy + c.height then
                if isEntry(c) then
                    if c:isReallyVisible() then return c end
                    return nil
                end
                local inner = entryAt(c, mx, my)
                if inner then return inner end
            end
        end
    end
    return nil
end
--- The text field the glass hands a press at (mx, my) to, or nil. ZeD_MainMenuNotes.lua wraps this for the
--- sticky note's field.
function MM.entryUnder(mx, my)
    if MM.ctx.open or MM.waking or MM.powerOff or MM.poweringOn() or blocked() then return nil end
    local w = MM.activeWindow()
    if not (w and w:isVisible()) then return nil end
    local e = entryAt(w, mx, my)
    if not e then return nil end
    local h = hitAt({ w }, mx, my)
    if h then   -- (a box of the field's own, one that focuses it, lets the press through)
        if h.disabled then return nil end   -- (not while its window has it off: Host's account under a question, Dec 24 2026)
        local ex, ey = e:getAbsoluteX(), e:getAbsoluteY()
        if h.x < ex - 1 or h.y < ey - 1 or h.x + h.w > ex + e.width + 1 or h.y + h.h > ey + e.height + 1 then return nil end
    end
    return e
end
function ZeD_MMGlass:onMouseDown(x, y)
    if MM.entryUnder(self:getAbsoluteX() + x, self:getAbsoluteY() + y) then return false end
    return true
end
-- a right-click goes to the window under it when it has a use for one (the load order's row menu)
function ZeD_MMGlass:onRightMouseDown(x, y) return true end
function ZeD_MMGlass:onRightMouseUp(x, y)
    if MM.ctx.open or blocked() then return true end
    local w = MM.activeWindow()
    if w and w:isVisible() and w.rightClick then w:rightClick(self:getAbsoluteX() + x, self:getAbsoluteY() + y) end
    return true
end

--- Leaving a window lets go of its fields: a field stays focused while hidden, and the next window's
--- keys would type into it (the Workshop's title behind the description editor).
function MM.unfocusEntries(p)
    if not (p and p.children) then return end
    for _, c in pairs(p.children) do
        if c and c.javaObject then
            if isEntry(c) then
                if c:isFocused() then c:unfocus() end
            else
                MM.unfocusEntries(c)
            end
        end
    end
end

--- QA: MM.debugHits = true outlines every click area of the
--- desk, the menu bar, the pull-down and the view's window (magenta; disabled ones grey)
--- and each window's close box (cyan), so a screenshot shows what answers where.
function MM.drawHitOverlay(p, panels)
    local ax, ay = p:getAbsoluteX(), p:getAbsoluteY()
    for _, q in ipairs(panels) do
        if q and q:isVisible() then
            for _, h in ipairs(q._hits or {}) do
                if h.disabled then p:drawRectBorder(h.x - ax, h.y - ay, h.w, h.h, 0.6, 0.6, 0.6, 0.6)
                else p:drawRectBorder(h.x - ax, h.y - ay, h.w, h.h, 0.9, 1, 0, 1) end
            end
            local cb = q.closeRect and q:closeRect()
            if cb then p:drawRectBorder(q:getAbsoluteX() + cb.x - ax, q:getAbsoluteY() + cb.y - ay, cb.w, cb.h, 1, 0, 1, 1) end
        end
    end
end

function ZeD_MMGlass:prerender()
    local L = MM.layout()
    if self.width ~= L.sw or self.height ~= L.sh then self:setWidth(L.sw); self:setHeight(L.sh) end
    MM.drawGlass(self, L)
    local da = MM.dipAlpha(now())
    if da > 0 then self:drawRect(0, 0, self.width, self.height, da, 0, 0, 0) end
    if MM.debugHits and MM.root then
        local r = MM.root
        MM.drawHitOverlay(self, { r, r.bar, r.drop, MM.activeWindow() })
    end
    -- the power button's name: the library hint, after the shared delay, its balloon pointing at the button
    local A = ZeD.Atoms
    self._powerHint = self._powerHint or {}
    if A.hoverReady(self._powerHint, MM.ctx.hot == "power" and "power" or nil) then
        -- (DK18, Nov 27 2026: the power button's hit is the desk's (MM.root), not the glass's, and on the screen:
        -- moved into the glass's space so the balloon points at the button)
        local desk = MM.root
        local dh = desk and desk._hits and desk._hits[1]
        local pr = nil
        if dh and dh.id == "power" then
            pr = self._powerRect or {}
            self._powerRect = pr
            pr.id, pr.w, pr.h = "power", dh.w, dh.h
            pr.x, pr.y = dh.x - self:getAbsoluteX(), dh.y - self:getAbsoluteY()
        end
        if pr then
            A.drawHintBox(self, getText("IGUI_Exit"), 0, 0, pr, "above", "power")
        else
            A.drawHintBox(self, getText("IGUI_Exit"), getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY())
        end
    end
end

-- ============================================================================
-- THE WINDOWS: "main" (the Project Zomboid window on the monitor) and "pause"
-- (in game). A ZeD window frame (title bar, close box, window box, help line) that
-- does not move or resize; the body, the band at the foot and the questions
-- are drawn here.
-- ============================================================================
ZeD_MMWindow = ZeD_Window:derive("ZeD_MMWindow")

function ZeD_MMWindow:new(kind)
    local o = ZeD_Window.new(self, 0, 0, 400, 300, "Project Zomboid")
    o.kind = kind
    o.resizable = false
    o.noResetControl = (kind == "main")   -- "Reset this window" is for the pause window in game only
    o.confirm = false
    o.focusId = nil
    o._specs = {}
    o._hits = {}
    o.ctx = { hot = nil, press = nil, wasDown = false }   -- the pause window's own pointer
    o.blocksBelow = true   -- (hitAt: the desktop's icons do not answer through a window)
    return o
end

-- On the monitor the desk's glass lies over every window and holds the pointer, so the
-- engine never reports it over a window, and the frame's own boxes (the close box, the
-- window box) would never answer. A window on the desk says for itself: it is the one in
-- view, the pointer is inside it, and no pull-down lies over it. In game (no glass) the
-- engine's test stands.
function ZeD_MMWindow:pointerOn()
    local desk = self.parent
    if not (desk and desk.glass and desk.glass:isVisible()) then return self:isMouseOver() end
    if MM.activeWindow() ~= self then return false end
    local mx, my = getMouseX(), getMouseY()
    local function inside(p)
        local ax, ay = p:getAbsoluteX(), p:getAbsoluteY()
        return mx >= ax and my >= ay and mx < ax + p.width and my < ay + p.height
    end
    local drop = desk.drop
    if drop and drop:isVisible() and inside(drop) then return false end
    return inside(self)
end

-- On the monitor a desk window draws solid. See-through is for seeing the game world past a
-- window; on the desk there is no world behind it, only the main window still drawn under
-- whichever view holds the screen (Mods, Options, Load), whose icons would show through the
-- moment the pointer left the window. In game (no glass: the pause window) See-through
-- works as everywhere else.
function ZeD_MMWindow:_surfaceAlpha(T)
    local desk = self.parent
    if not (desk and desk.glass and desk.glass:isVisible()) then return ZeD_Window._surfaceAlpha(self, T) end
    local base = (T.surf1 and T.surf1.a) or 1
    if base >= 0.999 then return nil end   -- (solid already)
    return 1
end

-- the pointer context this window reads hover from
function ZeD_MMWindow:pctx() if self.kind == "pause" then return self.ctx end; return MM.ctx end   -- the desk's windows share the menu bar's pointer

function ZeD_MMWindow:setConfirm(on)
    if self.confirm == on then return end
    self.confirm = on
    clickSound()
    -- the controller lands on Cancel, and back on the button that asked (DK13, Nov 27 2026: a quit question
    -- lands on the safe answer, as the notepad, Documents and Mail do; A then A no longer quits)
    if on then self.focusId = "confirm:no" else self.focusId = (self.kind == "main") and "quit" or "quitDesktop" end
end

-- The plain words the footer line shows for the menu's big buttons (a translation key each)
local BIG_HELP = { continue = "UI_ZeD_MMHelp_Continue", newgame = "UI_ZeD_MMHelp_NewGame", load = "UI_ZeD_MMHelp_LoadGame",
                   join = "UI_ZeD_MMHelp_JoinServer", host = "UI_ZeD_MMHelp_HostGame", tutorial = "UI_ZeD_MMHelp_TutorialVanilla",
                   resume = "UI_ZeD_MMHelp_Resume", options = "UI_ZeD_MMHelp_Options", mods = "UI_ZeD_MMHelp_PauseMods",
                   sandbox = "UI_ZeD_MMHelp_SandboxIG", players = "UI_ZeD_MMHelp_Players", invite = "UI_ZeD_MMHelp_Invite" }
local function bigHelp(id) return BIG_HELP[id] and ZeD.tr(BIG_HELP[id]) or nil end

-- Builds this frame's buttons and the window's size. Each spec:
-- { id, text, variant, x, y, w, h (window px), fn, row, col, disabled }
function ZeD_MMWindow:build()
    local T = ZeD.T
    local specs = {}
    local function add(s) specs[#specs + 1] = s; return s end
    local f3 = T.fontF3
    local pad, gap = T.px(STACK_PAD), T.px(STACK_GAP)
    local tb = T.titleBarH
    local w
    local L = (self.kind == "main") and MM.layout() or nil
    if self.kind == "main" then
        w = math.min(T.px(MAIN_W), L.tw - T.px(24))
        -- the small layout (a monitor that does not hold the 1080p menu): the window takes the room left of
        -- the desktop's icon block and sits at the monitor's left edge
        local blk = (not MM.roomHolds(L)) and MM.iconBlock and MM.iconBlock(L) or nil
        self._small = blk
        if blk then w = math.max(T.px(200), L.tw - blk.edge * 2 - blk.w - blk.gap) end
    else
        w = T.px((MM.pageOf(self) and MM.pageOf(self).W) or PAUSE_W)
    end
    local y = tb
    local row = 0
    local A = MM.act
    local m = ms()
    self._card, self._head = nil, nil

    if self.kind == "main" then
        local cont = MM.continueInfo()
        y = y + pad
        if cont then
            local cardH = T.px(THUMB) + T.px(CARD_PAD) * 2
            self._card = { x = pad, y = y, w = w - pad * 2, h = cardH, info = cont }
            local bw = textW(f3, getText("UI_mainscreen_continue")) + T.px(BIG_PAD_X) * 2
            row = row + 1
            add({ id = "continue", text = getText("UI_mainscreen_continue"), variant = "primary", fn = A.continue, row = row, col = 1, help = bigHelp("continue"), wide = true,
                  x = pad + T.px(CARD_PAD) + T.px(THUMB) + T.px(CARD_GAP), y = y + T.px(CARD_PAD) + T.px(THUMB) - T.px(WIDE_H),
                  w = bw, h = T.px(WIDE_H) })
            y = y + cardH + gap
        end
        local list = {
            { "newgame",  getText("UI_NewGameScreen_title"),   A.newGame },
            { "load",     ZeD.tr("UI_ZeD_MainMenu_LoadGame"),   A.load, not MM.hasSaves() },
            { "join",     ZeD.tr("UI_ZeD_MainMenu_JoinServer"), A.join },
            { "host",     ZeD.tr("UI_ZeD_MainMenu_HostGame"),   A.host },
            { "tutorial", ZeD.tr("UI_ZeD_MainMenu_TutorialVanilla"), A.tutorial },
        }
        for i, r in ipairs(list) do
            row = row + 1
            add({ id = r[1], text = r[2], variant = (not cont and i == 1) and "primary" or "default", fn = r[3], disabled = r[4], help = bigHelp(r[1]),
                  row = row, col = 1, x = pad, y = y, w = w - pad * 2, h = T.px(WIDE_H) })
            y = y + T.px(WIDE_H) + gap
        end
        y = y - gap + pad
    else
        local info = MM.pauseInfo()
        self.title = ZeD.tr("UI_ZeD_MainMenu_PausedTitle", info.name)
        self.titleStats = { { text = info.save, color = T.positive } }
        self._head = { y = y, h = T.px(HEAD_H), when = info.when }
        y = y + T.px(HEAD_H) + pad
        self._mods = nil
        local pg = MM.pageOf(self)
        if self.page ~= "mods" then self._modItems = nil end
        if pg then
            -- a page of its own (ZeD_MainMenuPlayers.lua: Players, Invite): its rows are specs like the buttons
            self._head.label = pg.label(self)
            y, row = pg.build(self, add, y, w, pad, row)
        elseif self.page == "mods" then
            -- the game's mods, each with vanilla's word on it (ISPauseModListUI's checks)
            self._head.label = getText("UI_NewGame_Mods")
            local rh = T.px(MOD_ROW_H)
            local items = MM.pauseModsKept(self)
            local room = math.floor((getCore():getScreenHeight() * 0.8 - y - T.px(120)) / rh)
            local shown = math.max(1, math.min(#items, room))
            self._mods = { y = y, rh = rh, items = items, shown = shown }
            y = y + shown * rh + ((#items > shown) and rh or 0) + pad
            -- an error card's Open in Mods (ZeD_Messages): where the Mods screen opens next, at the menu
            local jp = MM.pauseJump
            if jp then
                local lines = ZeD.Atoms.wrapText(ZeD.tr("UI_ZeD_MainMenu_ModsJumpNote", jp.file, jp.name), T.fontF2, w - pad * 2 - T.px(14))
                self._mods.note = { y = y, lines = lines }
                y = y + #lines * (fontH(T.fontF2) + T.px(2)) + pad
            end
        else
            local list = { { "resume", getText("UI_mainscreen_return"), A.resume, "primary" }, { "options", getText("UI_mainscreen_option"), A.options },
                           { "mods", ZeD.tr("UI_ZeD_MainMenu_ModsCount", MM.modCount()), A.modList } }
            -- this save's sandbox settings, under Options (ZeD_SandboxInGame.lua: the switch on, single player)
            if MM.sandboxIGShown and MM.sandboxIGShown() then
                table.insert(list, 3, { "sandbox", ZeD.btnCase(getText("UI_optionscreen_SandboxOptions")), function() MM.openSandboxIG() end })
            end
            if m and m.scoreOption then list[#list + 1] = { "players", getText("UI_mainscreen_scoreboard"), A.players } end
            if m and m.inviteOption then list[#list + 1] = { "invite", getText("UI_mainscreen_invite"), A.invite } end
            -- what mods add to the game's pause menu (ZeD_MenuItems.lua)
            if MM.modPauseItems then
                local okMod, more = pcall(MM.modPauseItems, list)
                for _, r in ipairs(okMod and more or {}) do list[#list + 1] = r end
            end
            for _, r in ipairs(list) do
                row = row + 1
                add({ id = r[1], text = r[2], variant = r[4] or "default", fn = r[3], row = row, col = 1, help = bigHelp(r[1]),
                      x = pad, y = y, w = w - pad * 2, h = T.px(WIDE_H) })
                y = y + T.px(WIDE_H) + gap
            end
            y = y - gap + pad
        end
    end

    -- the band at the foot: this screen's own buttons, or the question in their place;
    -- drawn in prerender (MM.band), the buttons' places are known once it has
    self._strip = { y = y, h = MM.bandH() }
    local cooling = isQuitCooldown and isQuitCooldown()
    local btns
    if self.confirm then
        self._ask = ZeD.tr((self.kind == "main") and "UI_ZeD_MainMenu_AskQuitGame" or "IGUI_ConfirmQuitToDesktop")
        btns = { { id = "confirm:no", text = getText("UI_btn_cancel"), fn = function() self:setConfirm(false) end, help = ZeD.tr("UI_ZeD_MMHelp_Cancel") },
                 { id = "confirm:yes", text = getText("UI_mainscreen_exit"), fn = A.quit, variant = "danger", help = ZeD.tr("UI_ZeD_MMHelp_QuitGame") } }
    else
        self._ask = nil
        if self.kind == "main" then
            btns = { { id = "options", text = getText("UI_mainscreen_option"), fn = A.options, help = ZeD.tr("UI_ZeD_MMHelp_Options") },
                     { id = "mods", text = ZeD.tr("UI_ZeD_MainMenu_ModsCount", MM.modCount()), fn = A.mods, help = ZeD.tr("UI_ZeD_MMHelp_Mods") } }
            if m and m.workshopOption then btns[#btns + 1] = { id = "workshop", text = getText("UI_mainscreen_workshop"), fn = A.workshop, help = ZeD.tr("UI_ZeD_MMHelp_Workshop") } end
            btns[#btns + 1] = { id = "credits", text = getText("UI_mainscreen_credits"), fn = A.credits, help = ZeD.tr("UI_ZeD_MMHelp_Credits") }
            btns[#btns + 1] = { id = "quit", text = getText("UI_mainscreen_exit"), fn = A.askQuit, disabled = cooling, help = ZeD.tr("UI_ZeD_MMHelp_Quit") }
        elseif MM.pageOf(self) then
            btns, self._ask = MM.pageOf(self).band(self)
        elseif self.page == "mods" then
            btns = { { id = "back", text = getText("UI_btn_back"), fn = function() self.page = nil; self.focusId = nil; clickSound() end, help = ZeD.tr("UI_ZeD_MMHelp_BackPause") } }
        else
            btns = { { id = "quitDesktop", text = getText("IGUI_PostDeath_Quit"), fn = function() self:setConfirm(true) end, disabled = cooling, help = ZeD.tr("UI_ZeD_MMHelp_QuitDesktop") },
                     { id = "saveQuit", text = ZeD.tr("UI_ZeD_MainMenu_SaveAndQuit"), fn = A.saveQuit, disabled = cooling, help = ZeD.tr("UI_ZeD_MMHelp_SaveQuit") } }
        end
    end
    self._bandBtns = btns
    self._bandRow = row + 1
    y = y + self._strip.h

    local h = y + self:footerHeight()
    -- place
    local x, wy
    if self.kind == "main" then
        local barH = T.px(BAR_H)
        x = self._small and (L.tx + self._small.edge) or (L.tx + math.floor((L.tw - w) / 2))
        wy = L.ty + barH + T.px(MM.continueInfo() and WIN_TOP or WIN_TOP_FIRST)
        if wy + h > L.ty + L.th then wy = math.max(L.ty + barH, L.ty + L.th - h) end
        self.title = ZeD.tr("UI_ZeD_MainMenu_MainTitle")
        self.titleStats = nil   -- the build lives in the ZeD menu's About block only
    else
        x = math.floor((getCore():getScreenWidth() - w) / 2)
        wy = math.floor((getCore():getScreenHeight() - h) / 2)
    end
    if self.x ~= x or self.y ~= wy then self:setX(x); self:setY(wy) end
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    self._specs = specs
    return specs
end

-- the controller's focus: rows of live buttons (named focusRows, not rows: the Mods screen's
-- rows() is its list of mods, and would shadow a rows() here, leaving its D-pad dead)
function ZeD_MMWindow:focusRows()
    local rows, byRow = {}, {}
    for _, s in ipairs(self._specs) do
        if not s.disabled then
            local k = s.row or "none"
            local r = byRow[k]
            if not r then r = {}; byRow[k] = r; rows[#rows + 1] = r; r.n = s.row end
            r[#r + 1] = s
        end
    end
    -- (a stop with no row or column sorts last, never throws: one bad spec must not leave A dead)
    local function lt(x, y)
        if type(x) ~= "number" then return false end
        if type(y) ~= "number" then return true end
        return x < y
    end
    table.sort(rows, function(a, b) return lt(a.n, b.n) end)
    for _, r in ipairs(rows) do table.sort(r, function(a, b) return lt(a.col, b.col) end) end
    return rows
end

function ZeD_MMWindow:focusPos()
    local rows = self:focusRows()
    for ri, r in ipairs(rows) do
        for ci, s in ipairs(r) do
            if s.id == self.focusId then return rows, ri, ci end
        end
    end
    if rows[1] then self.focusId = rows[1][1].id; return rows, 1, 1 end
    return rows, nil, nil
end

-- The scrolled list (or scrolled pane) a control sits in, if any: the window's
-- main list (rows with `ry`), a named pick list (`listId` + `clip`), a pane's
-- buttons (`clipTop` / `clipBot`).
function ZeD_MMWindow:listOf(s)
    if s.listId then return s.listId end
    if s.ry then return "list" end
    if s.clipTop then return "pane" end
    return nil
end

-- A control's rectangle in the window: its own, or for a row of the main list
-- its place in the list. A control scrolled out of sight only counts when the
-- move starts inside the same list (the list scrolls to follow); nothing out
-- of sight is jumped to from outside.
function ZeD_MMWindow:specRect(s, from)
    local r, top, bot
    if s.x and s.y and s.w and s.h then
        r = { x = s.x, y = s.y, w = s.w, h = s.h }
        if s.clip then top, bot = s.clip.y, s.clip.y + s.clip.h
        elseif s.clipTop then top, bot = s.clipTop, s.clipBot end
    else
        local L = self._list
        if s.ry and s.rh and L and L.x and L.y and L.w and L.h then
            r = { x = L.x, y = L.y + s.ry - (self.scroll or 0), w = L.w, h = s.rh }
            top, bot = L.y, L.y + L.h
        end
    end
    if not r then return nil end
    if top and not (r.y + r.h > top and r.y < bot) then
        local lid = self:listOf(s)
        if not (from and lid and self:listOf(from) == lid) then return nil end
    end
    return r
end

-- a list's chosen row (the one its details show), when it is in sight (any = out of sight too)
function ZeD_MMWindow:chosenRow(lid, any)
    for _, s in ipairs(self._specs or {}) do
        if not s.disabled and self:listOf(s) == lid then
            local chosen = s.chosen == true or (s.key ~= nil and s.key == self.sel) or (s.index ~= nil and (s.index == self.sel or s.index == self.oSel))
                or (s.rowRef ~= nil and type(s.rowRef) == "table" and s.rowRef.key ~= nil and s.rowRef.key == self.sel)
                or (s.pname ~= nil and s.pname == (self.psel or false))
            if chosen and (any or self:specRect(s)) then return s end
        end
    end
    return nil
end

-- D-pad: spatial (ZeD.SpatialNav: the nearest control lined up that way, else
-- the nearest that way at all); the old row grid only where controls have no
-- rectangles (the New Game icon grid, the server pick lists).
-- (Nov 14 2026, punch list 213: a press that finds nothing that way leaves self._edge = dir: on the desk MM.joyDir
-- takes it off the window's edge, Up to the menu bar, Left or Right to the desktop's icons)
function ZeD_MMWindow:joyDir(dir)
    local pg = MM.pageOf(self)
    if pg and pg.joyDir and pg.joyDir(self, dir) then return end
    local rows, ri, ci = self:focusPos()
    if not ri then self._edge = dir; return end
    local cur = rows[ri][ci]
    local fr = self:specRect(cur)
    -- (Dec 23 2026, punch 353, B7: a question open in the band keeps the hand on its own stops. Left at its first answer
    -- went to the nearest row behind it, and A loaded that save with the question still open)
    -- (field:rename: Rename's own field, in Load game, Documents and Notepad)
    local function askStop(id) return id == "field:band" or id == "field:rename" or string.find(tostring(id or ""), "^confirm:") ~= nil end
    local asked = self.confirm and askStop(cur.id)
    -- (Nov 14 2026, punch list 213, the design lead's "Straight to the icons": on a desk window Left or Right from a
    -- button as wide as the window's content, New Game to Tutorial, or the Continue card's button, leaves the window at
    -- once for the icons that side; the band at the foot is Down. Not a list's row, a pane's control or a slider.)
    if (dir == "left" or dir == "right") and fr and self.kind ~= "pause" and not self:listOf(cur) and not cur.band
        and (cur.wide or fr.w >= self.width - ZeD.T.px(STACK_PAD) * 2 - ZeD.T.px(4)) then
        self._edge = dir
        return
    end
    if fr and ZeD.SpatialNav then
        local cands = {}
        for _, s in ipairs(self._specs or {}) do
            if s ~= cur and not s.disabled and (not asked or askStop(s.id)) then
                local r = self:specRect(s, cur)
                if r then cands[#cands + 1] = { spec = s, rect = r } end
            end
        end
        local best = ZeD.SpatialNav.pick(fr, cands, dir, function(e) return e.rect end)
        -- (Nov 16 2026, punch list 258: the pad scroll, the in-game rule (FocusManager.lua's PAD SCROLL): a control in a
        -- scrolled pane (spec.scrollView, made by MM.paneView) with more of the pane that way scrolls it a step unless
        -- the move lands on a control of the same pane in sight or a step away; the move leaves once the end shows)
        local Fo = ZeD.Input and ZeD.Input.Focus
        if cur.scrollView and Fo and Fo.padScroll
           and Fo.padScroll(cur.scrollView, dir, best and best.spec.scrollView, best and best.rect) then
            return
        end
        if best then
            local spec = best.spec
            -- coming into a list from outside it: its chosen row, not just the nearest one
            local lid = self:listOf(spec)
            if lid and lid ~= "pane" and lid ~= self:listOf(cur) then spec = self:chosenRow(lid) or spec end
            if spec.id ~= self.focusId then self.focusId = spec.id; hoverSound() end
            return
        end
    end
    if asked then return end   -- (nothing of the question's that way)
    if dir == "up" or dir == "down" then
        local nr = ri + (dir == "up" and -1 or 1)
        if nr < 1 or nr > #rows then self._edge = dir; return end
        -- landing in the band from above starts at its first button; leaving it goes to the row's only button
        local nc = math.min(ci, #rows[nr])
        self.focusId = rows[nr][nc].id
    else
        local nc = ci + (dir == "left" and -1 or 1)
        if nc < 1 or nc > #rows[ri] then self._edge = dir; return end
        self.focusId = rows[ri][nc].id
    end
    hoverSound()
end

function ZeD_MMWindow:joyA()
    local rows, ri, ci = self:focusPos()
    if ri then
        local s = rows[ri][ci]
        if s.fn then s.fn() end
    end
end

-- B: answer No to a question; in game, otherwise resume.
-- (Nov 14 2026, punch list 213: on the desk, a window with nothing left to back out of closes on B, as its close box
-- does; every desk window's own joyB already ends in its close or Back, this is the rule for one that has none. The
-- main window, Continue to Quit, never closes on B.)
function ZeD_MMWindow:joyB()
    if self.confirm then self:setConfirm(false); return end
    local pg = MM.pageOf(self)
    if pg and pg.cancel and pg.cancel(self) then clickSound(); return end   -- (a page's own question: B is its Cancel)
    if self.page then MM.leavePage(self); clickSound(); return end   -- (the pause window's own pages)
    if self.kind == "pause" then MM.act.resume(); return end
    if self.kind ~= "main" and self.close ~= ZeD_MMWindow.close then self:close() end
end

function ZeD_MMWindow:getFooterPrompts()
    if not MM.gamepad() then return nil end
    -- (DK14, Nov 27 2026: A names the answer the controller is on: Cancel once it has moved there)
    if self.confirm then return { { glyph = "A", label = getText(self.focusId == "confirm:no" and "UI_Cancel" or "IGUI_Exit") }, { glyph = "B", label = getText("UI_Cancel") } } end
    if self.page then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = ZeD.btnCase(getText("UI_btn_back")) } } end
    if self.kind == "pause" then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Resume") } } end
    return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "Y", label = ZeD.tr("UI_ZeD_MainMenu_PromptLegal") } }
end

function ZeD_MMWindow:prerender()
    self:build()
    ZeD_Window.prerender(self)
    local T = ZeD.T
    local w = self.width
    local s2, bs = T.surf2, T.borderS
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()

    -- in game: the Paused header with the day and time (the tab head: surface 2 without stacking)
    if self._head then
        local hd = self._head
        ZeD.Surface.fill(self, 0, hd.y, w, hd.h, "surf2")
        ZeD.Molecules.drawTabHeader(self, 0, hd.y, w, hd.label or getText("EC_CraftLogicTooltip_Paused"), true, false)
        local f3, d = T.fontF3, T.textDim
        self:drawText(hd.when, w - T.px(10) - textW(f3, hd.when), hd.y + math.floor((hd.h - fontH(f3)) / 2), d.r, d.g, d.b, d.a or 1, f3)
    end

    -- the Mods page: each mod by name, its ID or vanilla's word on it (a red status square)
    local md = self._mods
    if md then
        local pad = T.px(STACK_PAD)
        local f2, f3 = T.fontF2, T.fontF3
        local c, d = T.text, T.textDim
        local y = md.y
        for i = 1, md.shown do
            local e = md.items[i]
            local mid = y + math.floor(md.rh / 2)
            local right = e.status or e.id
            local rw = math.min(textW(f3, right), math.floor((w - pad * 2) * 0.5))
            local rx = w - pad - rw
            if e.bad then
                local dsz = T.px(7)
                ZeD.Atoms.drawStatusDot(self, rx - dsz - T.px(6), mid - math.floor(dsz / 2), T.danger, dsz)
            end
            local rc = e.bad and c or d
            self:drawText(ZeD.Atoms.truncateText(right, f3, rw), rx, mid - math.floor(fontH(f3) / 2), rc.r, rc.g, rc.b, rc.a or 1, f3)
            self:drawText(ZeD.Atoms.truncateText(e.name, f2, rx - pad - T.px(20)), pad, mid - math.floor(fontH(f2) / 2), c.r, c.g, c.b, c.a or 1, f2)
            if i < md.shown then self:drawRect(pad, y + md.rh - T.px(1), w - pad * 2, T.px(1), T.border.a, T.border.r, T.border.g, T.border.b) end
            y = y + md.rh
        end
        if #md.items > md.shown then
            local more = ZeD.tr("UI_ZeD_MainMenu_AndMore", #md.items - md.shown)
            self:drawText(more, pad, y + math.floor((md.rh - fontH(f3)) / 2), d.r, d.g, d.b, d.a or 1, f3)
        end
        if md.note then
            local dsz = T.px(7)
            local ny = md.note.y
            ZeD.Atoms.drawStatusDot(self, pad, ny + math.floor((fontH(f2) - dsz) / 2), T.accent, dsz)
            for _, l in ipairs(md.note.lines) do
                self:drawText(l, pad + T.px(14), ny, c.r, c.g, c.b, c.a or 1, f2)
                ny = ny + fontH(f2) + T.px(2)
            end
        end
    end

    -- the Continue card: the last save's picture, name, character, mode and map, when it was played
    local cd = self._card
    if cd then
        local c = cd.info
        ZeD.Surface.fill(self, cd.x, cd.y, cd.w, cd.h, "surf2")
        ZeD.Atoms.frame(self, cd.x, cd.y, cd.w, cd.h, bs)
        local th = T.px(THUMB)
        local tx, ty = cd.x + T.px(CARD_PAD), cd.y + T.px(CARD_PAD)
        if c.thumb then
            self:drawTextureScaledAspect(c.thumb, tx, ty, th, th, 1, 1, 1, 1)
        else
            local s3 = T.surf3
            self:drawRect(tx, ty, th, th, 1, s3.r, s3.g, s3.b)
        end
        ZeD.Atoms.frame(self, tx, ty, th, th, bs)
        -- the character leads, large; the save's name is a medium
        -- heading under it; then mode and map, and when it was played
        local ix = tx + th + T.px(CARD_GAP)
        local maxW = cd.x + cd.w - T.px(CARD_PAD) - ix
        local tc = T.textHead
        local y = ty + T.px(2)
        -- large: the character (a red status square before a dead one), or the save when it has none
        local hf = ZeD.Font.sdf.head
        local z = 20 * (T.scale or 1) / (hf.face or 64)
        local bigH = math.floor(ZeD.Text.height(hf, z))
        local lx = ix
        if c.who and c.dead then
            local dsz = T.px(9)
            ZeD.Atoms.drawStatusDot(self, lx, y + math.floor((bigH - dsz) / 2), T.danger, dsz)
            lx = lx + dsz + T.px(6)
        end
        local big = c.who or c.title
        local room = maxW - (lx - ix)
        if ZeD.Text.width(hf, big, z) > room then
            while #big > 1 and ZeD.Text.width(hf, big .. "...", z) > room do big = big:sub(1, #big - 1) end
            big = big .. "..."
        end
        ZeD.Text.draw(self, hf, big, lx, y, z, tc.r, tc.g, tc.b, tc.a or 1, "l")
        y = y + bigH + T.px(2)
        -- medium: the save
        if c.who then
            local f4 = T.fontF4
            self:drawText(ZeD.Atoms.truncateText(c.title, f4, maxW), ix, y, tc.r, tc.g, tc.b, tc.a or 1, f4)
            y = y + math.floor(fontH(f4)) + T.px(6)
        else
            y = y + T.px(4)
        end
        -- small: mode and map, last played
        local f3, d = T.fontF3, T.textDim
        local lineH = T.px(17)
        local lines = { c.where }
        if c.played then lines[#lines + 1] = c.played end
        for _, l in ipairs(lines) do
            self:drawText(ZeD.Atoms.truncateText(l, f3, maxW), ix, y + math.floor((lineH - fontH(f3)) / 2), d.r, d.g, d.b, d.a or 1, f3)
            y = y + lineH
        end
    end

    -- the band at the foot: the screen's buttons, or the question; then the big buttons and their answers
    local ctx = self:pctx()
    local gp = MM.gamepad()
    self._hits = {}
    MM.band(self, self._strip.y, w, self._bandRow, self._bandBtns, self._ask)
    local pg = MM.pageOf(self)
    if pg and pg.draw then pg.draw(self) end
    MM.bandHits(self)
    if gp then self:focusPos() end
    for _, b in ipairs(self._specs) do
        if not b.band then
            local hid = self.kind .. ":" .. b.id
            local hot = not gp and ctx.hot == hid
            local focus = gp and self.focusId == b.id
            -- (the Continue button is the card's own main action: solid accent when it has the focus; a page's row draws itself)
            if b.draw then b.draw(self, b, hot, focus) else drawBtn(self, b, hot, focus, hot and ctx.press == hid) end
            -- (a pane's read stop, MM.panePad, is the controller's only: no box for the pointer over the pane's words)
            if not b.readStop then
                self._hits[#self._hits + 1] = { id = hid, x = ax + b.x, y = ay + b.y, w = b.w, h = b.h, fn = b.fn, disabled = b.disabled, sound = true }
            end
        end
    end
end

-- in game there is no desk glass: the pause window outlines its own click areas (QA)
function ZeD_MMWindow:render()
    ZeD_Window.render(self)
    if MM.debugHits and self.kind == "pause" then MM.drawHitOverlay(self, { self }) end
end

-- no dragging, no WindowShade: the window sits where the menu puts it
function ZeD_MMWindow:onMouseDown(x, y) return true end

-- the wheel over a page's list scrolls it (ZeD_MainMenuPlayers.lua)
function ZeD_MMWindow:onMouseWheel(del)
    local pg = MM.pageOf(self)
    if not (pg and pg.wheel) then return false end
    pg.wheel(self, del)
    return true
end

-- The pause window's pages beyond Mods (MM.pages[name] = { W, label, build, band, draw, joyDir, wheel, leave,
-- cancel }; ZeD_MainMenuPlayers.lua opens them with MM.openPage): the page this window shows, if it is one of them
function MM.pageOf(win)
    local p = win and win.page
    return p and MM.pages and MM.pages[p] or nil
end
--- leaving any page (Back, B, the menu shut and opened again): the page's own leave first (Invite keeps its list)
function MM.leavePage(win)
    if not win then return end
    local pg = MM.pageOf(win)
    if pg and pg.leave then
        local ok, err = pcall(pg.leave, win)
        if not ok and ZeD.logOnce then ZeD.logOnce("pause page leave", err) end
    end
    -- (the controller lands back on the pause window's button that opened the page: its id is the page's name)
    local back = (win.kind == "pause" and (pg or win.page == "mods")) and win.page or nil
    win.page = nil
    win.focusId = back
    win._ask = nil
end

-- Escape opened the pause menu (vanilla's ToggleEscapeMenu calls onEnterFromGame on
-- MainScreen's children): no question pending, the controller on Resume.
function ZeD_MMWindow:onEnterFromGame()
    self.confirm = false
    MM.leavePage(self)
    self.focusId = "resume"
    self.ctx.hot, self.ctx.press = nil, nil
end

-- the close box: on the monitor it closes the window and leaves the desktop (its icons
-- open everything again; Quit is in File and on the power button); in game, Resume
function ZeD_MMWindow:close()
    if self.kind == "main" then
        if self.confirm then self:setConfirm(false) end
        MM.clickSound()
        MM.showView("desktop")
    else
        MM.act.resume()
    end
end

function ZeD_MMWindow:update()
    -- (QA's hunt c30-S3, Dec 22 2026: until the first pause the game keeps this window's hidden screen in its list and
    -- updates it all through play. Its own isVisible is still true then, so the screen is asked too.)
    if self.kind == "pause" and self.isReallyVisible and not self:isReallyVisible() then return end
    -- the frame's own boxes (the close box, the window box) wait while a menu is open over them; a theme,
    -- accent or text size that changes during the frame's update is saved with the mod's options
    local base, accent, size = ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize
    if not (self.kind ~= "pause" and MM.ctx.open) and not blocked() then ZeD_Window.update(self) end
    if (base ~= ZeD.currentBase or accent ~= ZeD.currentAccent or size ~= ZeD.currentSize) and PZAPI and PZAPI.ModOptions then pcall(PZAPI.ModOptions.save, PZAPI.ModOptions) end
    if self.kind == "pause" then MM.pointer(self.ctx, { self }) end
end

-- ============================================================================
-- ATTACHING TO VANILLA'S MainScreen (called from Overrides/MainMenu.lua)
-- ============================================================================
--- Build ZeD's menu on vanilla's MainScreen m as it is made: in game the pause window, the in-game Options
--- (and Sandbox) windows and their pull-down; at the main menu the desk, with vanilla's screens redirected.
function MM.attach(m)
    if m.inGame then
        local w = ZeD_MMWindow:new("pause")
        w:initialise()
        m:addChild(w)
        MM.pause = w
        -- Options in game: its own window over the world, and a pull-down for its list boxes (added last: on top)
        MM.pauseView = "pause"
        local ow = ZeD_MMOptions:new(true)
        ow:initialise()
        m:addChild(ow)
        ow:setVisible(false)
        MM.pauseOpts = ow
        -- Sandbox options in game, the same kind of window (ZeD_SandboxInGame.lua)
        if ZeD_MMSandboxIG then
            local sw = ZeD_MMSandboxIG:new()
            sw:initialise()
            m:addChild(sw)
            sw:setVisible(false)
            MM.pauseSandbox = sw
        end
        local dr = ZeD_MMDrop:new()
        dr:initialise()
        m:addChild(dr)
        dr:setVisible(false)
        MM.igDrop = dr
        MM.hookOptions(m)
    else
        MM.ctx.open, MM.ctx.hot, MM.ctx.press = nil, nil, nil
        MM.view = "main"
        local root = ZeD_MMDesk:new()
        root:initialise()
        m:addChild(root)
        MM.root = root
        MM._framing, MM._dip = nil, nil
        -- the menu's scale (Scale.lua, S.compute: at least 1.0 while the desk is up), applied before the first frame
        local S = ZeD.Scale
        if S and S.refresh then
            local r = S.refresh()
            if S._appliedRoot and math.abs(S._appliedRoot - r) > 0.001 then ZeD.applyTheme() end
        end
        MM.refresh()
        -- vanilla's debug scenario list would sit over the logo; it opens from the Debug menu instead
        local ds = DebugScenarios and DebugScenarios.instance
        if ds then ds:setVisible(false) end
        -- Every vanilla way back to New Game or Load (map / spawn's BACK, character creation's
        -- BACK, the mod list's return, a challenge's BACK) shows vanilla's screen with
        -- setVisible(true): those land on the monitor instead.
        MM.redirect(m.soloScreen, "newgame")
        MM.redirect(m.loadScreen, "load")
        MM.redirect(m.modSelect, "mods")
        for _, v in ipairs(MM.views) do
            if v.screen then if v.mirror then MM.mirror(m[v.screen], v.view, v.mirror) else MM.redirect(m[v.screen], v.view) end end
        end
        MM.hookOptions(m)
    end
end

--- Reroutes a vanilla screen: its setVisible(true) opens the given view on the monitor instead.
function MM.redirect(screen, view)
    if not screen or screen._zedRedirect then return end
    screen._zedRedirect = true
    local orig = screen.setVisible
    screen.setVisible = function(self, visible, joypadData)
        if not visible then self._zedLeft = true end   -- (the game left this screen: MM.handOver)
        -- (MM.redirectPass: a mod's own screen may run instead, e.g. This Is Your Life's poster stories fill in
        -- the occupation and the looks themselves; ModSupport/ThisIsYourLife.lua)
        if visible and MM.root and not (MM.redirectPass and MM.redirectPass(self)) then
            orig(self, false, joypadData)
            MM.showView(view, joypadData)
            return
        end
        return orig(self, visible, joypadData)
    end
end

-- ---------------------------------------------------------------------------
-- LEAVING A WINDOW WITH UNSAVED WORK (DK19, DK59, MM2, Nov 27 2026). Every way off a view (the menu bar, a desktop
-- icon, the power button, File > Continue) asks the question the window's own Back asks, and goes on only on an
-- answer that leaves. A window opts in with w:askLeave(go, view): true when it has opened its question and kept go
-- (the way out to run once answered: MM.leaveRun); false lets the move through as before. view is where the move
-- goes (nil for a move that is not a view: Continue, Quit).
-- ---------------------------------------------------------------------------
--- True when the active window holds the move back to ask first (go runs once its leave answer is picked).
function MM.leaveGuard(go, view)
    if MM._leaveOk then return false end
    -- (Dec 22 2026: the game is joining a server, a Steam invite taken: its window comes up over any question)
    if view == "connect" then return false end
    local w = MM.activeWindow()
    if not (w and w.askLeave) then return false end
    local ok, asked = pcall(w.askLeave, w, go, view)
    if not (ok and asked == true) then return false end
    MM.deskAt, MM.deskBack = nil, nil   -- (asked from an icon or the bar: the controller comes to the question)
    return true
end

--- Escape (or a controller's Start) with Options or Sandbox options up on the pause screen: true when it has changes not applied. Back's
--- question comes up and go, back to the game, waits for its answer. The game puts them back without a word. With a
--- question up already, the key keeps editing, as Escape does at the main menu. (Docs found it, Dec 22 2026)
--- pad: it is Start (Overrides/Prompts.lua, hookStart).
function MM.pauseHolds(go, pad)
    local m = ms()
    if not (m and m.inGame and m:isVisible()) or m.respawn then return false end
    local w = MM.pauseView == "options" and MM.pauseOpts or MM.pauseView == "sandbox" and MM.pauseSandbox or nil
    if not (w and w.askLeave) or (w.confirm == "key" and not pad) then return false end   -- (a key being set takes Escape itself)
    if w._palette or (w.confirm and w.confirm ~= "text") then return w:keyEscape() end
    local ok, asked = pcall(w.askLeave, w, go)
    return ok and asked == true
end

--- A window's leave answer (Discard, Save, Keep): the move it held back goes on, past every window's question
--- (the answer was the question); with none held, fallback's view ("main" when nil), as its Back always went.
function MM.leaveRun(go, fallback)
    MM._leaveOk = true
    local ok, err = pcall(go or function() MM.showView(fallback or "main") end)
    MM._leaveOk = nil
    if not ok then print("ZeD: leaving a view failed: " .. tostring(err)) end
end

--- Puts a view on the monitor: "main", "load", "desktop", any view MM.addView registered. The menu
--- comes back up (vanilla's bottom panel) and the controller focus returns to MainScreen.
function MM.showView(view, joypadData)
    local m = ms()
    if not m then return end
    -- (DK19, DK59, MM2, Nov 27 2026: a window with unsaved work asks its Back question first; MM.leaveGuard)
    if view ~= MM.view and MM.leaveGuard(function() if MM.view ~= view then MM.showView(view, joypadData) end end, view) then return end
    local was = MM.activeWindow()
    MM.view = view
    MM.ctx.open, MM.ctx.hot, MM.ctx.press = nil, nil, nil
    MM.deskAt, MM.deskBack = nil, nil   -- (a view put up takes the controller: off the menu bar and the icons)
    local w = MM.activeWindow()
    if was and was ~= w then MM.unfocusEntries(was) end
    -- NG23, NG62 (Nov 27 2026): a window holding vanilla's parts (Spawn's map, Looks' figure) gives them back as it goes
    if was and was ~= w and was.returnParts then pcall(was.returnParts, was) end
    if was and was ~= w and was.onViewLeft then pcall(was.onViewLeft, was) end   -- (LJ2, Nov 27 2026: Host puts vanilla's idle screen away)
    -- (the Mods screen left: the Files tab's open file is shut, or it stays open for the whole session)
    if was ~= w and ZeD.ModFiles and ZeD.ModFiles.pause then ZeD.ModFiles.pause() end
    if w and w.onShow then w:onShow() end
    -- back at the desk after a death (Overrides/Respawn.lua): the desk over the world, not the pause
    -- menu's MainScreen; the respawning player's controller (if any) on the desk
    local r = MM.respawn
    if r then
        local root = MM.root
        if root then
            if not root:isVisible() then root:setVisible(true) end
            root:bringToTop()
        end
        local rj = r.joypadData
        if rj and root then rj.focus = root; updateJoypadFocus(rj) end
        return
    end
    if not m.bottomPanel:isVisible() then m.bottomPanel:setVisible(true) end
    local jd = joypadData or (JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad())
    if jd then jd.focus = m; updateJoypadFocus(jd) end
end

--- A vanilla screen takes over (a ZeD window handing on to the game's next step, or to one of the game's own
--- pages): vanilla's bottom panel hides, and the desk steps aside with it.
function MM.toVanilla()
    MM.ctx.open = nil
    if MM.respawn then return end   -- (in game the bottom panel is the pause menu's: it stays as it is)
    local m = ms()
    if m and m.bottomPanel:isVisible() then m.bottomPanel:setVisible(false) end
end

--- A ZeD window's Next or Play: the desk steps aside and the game's own step runs, fn(screen, button with fields).
--- A mod may refuse the step and leave the game's screen up with its reason on it (Mattnetic's One Eyed Trait, with no
--- eye picked). That screen is ZeD's window here, so the desk comes back instead of an empty screen with no way out
--- (Dec 12 2026). Refused = the game's screen was never told to hide.
function MM.handOver(screen, fn, fields)
    local view = MM.view
    MM.toVanilla()
    screen._zedLeft = nil
    ZeD.GameCall.call(screen, fn, nil, { fields = fields, done = function()   -- (42.23 RC3: run by the game, ZeD_GameCall.lua)
        if MM.respawn or MM.view ~= view or not screen._zedRedirect or screen._zedLeft then return end
        local m = ms()
        if m and not m.bottomPanel:isVisible() then m.bottomPanel:setVisible(true) end
    end })
end

--- The window the current view shows.
function MM.activeWindow()
    local r = MM.root
    if not r then return nil end
    if MM.view == "desktop" then return r.icons end   -- every window closed: the desktop's icons take the keys and the pad
    if MM.view == "load" then return r.loadWin end
    if MM.view == "newgame" then return r.newWin end
    if MM.view == "mods" then return r.modsWin end
    if MM.view == "options" then return r.optsWin end
    for _, rv in ipairs(MM.views) do
        if MM.view == rv.view and r[rv.field] then return r[rv.field] end
    end
    return r.win
end

MM.views = MM.views or {}
--- Is this view registered, and has the desk built its window?
function MM.hasView(view)
    for _, v in ipairs(MM.views) do if v.view == view then return MM.root ~= nil and MM.root[v.field] ~= nil end end
    return false
end
--- Put a screen file's window on the monitor: its view name, the desk's field for it, a maker (called when
--- the desk builds, after every file has loaded), and optionally the MainScreen field of the vanilla screen
--- it stands in for: that screen's setVisible(true) lands on the view (MM.redirect), or with mirror the view
--- follows it (MM.mirror; mirror is true, or the keep function MM.mirror describes).
function MM.addView(view, field, make, screen, mirror)
    for _, v in ipairs(MM.views) do
        if v.view == view then v.field, v.make, v.screen, v.mirror = field, make, screen, mirror; return end   -- a Lua reload replaces it
    end
    MM.views[#MM.views + 1] = { view = view, field = field, make = make, screen = screen, mirror = mirror }
end

--- A vanilla screen that must stay "visible" to keep working (it only follows events while
--- shown): it shows as vanilla wants but off the screen, and the view mirrors it; hiding
--- it brings it back and leaves the view (whatever vanilla shows next takes over).
--- keep (the view's mirror field, when a function): asked as vanilla hides the screen; true
--- keeps the view up (the server's Workshop items, once installed, while the join goes on).
function MM.mirror(screen, view, keep)
    if not screen or screen._zedRedirect then return end
    screen._zedRedirect = true
    local orig = screen.setVisible
    screen.setVisible = function(self, visible, joypadData)
        orig(self, visible, joypadData)
        if not MM.root then return end
        if visible then
            if self:getX() > -10000 then self._zedX = self:getX() end
            self:setX(-20000)
            MM.showView(view, joypadData)
        else
            if self:getX() <= -10000 then self:setX(self._zedX or 0) end
            if MM.view == view and not (type(keep) == "function" and keep(self)) then MM.showView("main") end
        end
    end
end

--- Is our menu showing (vanilla's bottom panel visible = no other screen is up)?
function MM.isUp(m)
    -- explicit ifs: Kahlua can return the table from "A and B and (C or D) and true or false"
    if not (m and m.bottomPanel and m.bottomPanel:isVisible()) then return false end
    if m.inGame then return MM.pause ~= nil end
    return MM.root ~= nil
end

--- Vanilla's own extras on the main screen move into the menu; hide them while it shows.
local EXTRAS = { "versionBtn", "reportBug", "termsOfService", "resetLua", "modListDetail", "seedLabel" }
function MM.hideExtras(m)
    for _, k in ipairs(EXTRAS) do
        local e = m[k]
        if e and e.isVisible and e:isVisible() then e:setVisible(false) end
    end
end

--- Runs after MainScreen's prerender every frame.
function MM.afterPrerender(m)
    local up = MM.isUp(m)
    if m.inGame then
        local pv = MM.pauseView or "pause"
        local w = MM.pause
        if w and w:isVisible() ~= (up and pv == "pause") then w:setVisible(up and pv == "pause") end
        local ow = MM.pauseOpts
        if ow and ow:isVisible() ~= (up and pv == "options") then ow:setVisible(up and pv == "options") end
        local sb = MM.pauseSandbox
        if sb and sb:isVisible() ~= (up and pv == "sandbox") then sb:setVisible(up and pv == "sandbox") end
        if MM.igDrop and not (up and (pv == "options" or pv == "sandbox")) and MM.igDrop:isVisible() then MM.igDrop:setVisible(false); MM.ctx.open = nil end
    else
        local root = MM.root
        local show = up or MM.powerOff ~= nil   -- (a game starting: the desk stays while the monitor switches off)
        if root and root:isVisible() ~= show then
            root:setVisible(show)
            if up then
                MM.refresh()
                MM.ctx.open, MM.ctx.press = nil, nil
                if root.win then root.win.confirm = false end
            end
        end
    end
    if up then
        m.bottomPanel:setX(-20000)   -- vanilla's labels stay alive (fire runs their items; they say which items exist) but out of sight
        MM.hideExtras(m)
    end
end

-- ---------------------------------------------------------------------------
-- CONTROLLER + KEYS (MainScreen hands them in while our menu shows). An open
-- pull-down takes the D-pad, A and B first; otherwise the view's window does
-- (joyA / joyB / joyX / joyY / joyDir).
-- ---------------------------------------------------------------------------
--- The window the controller and keys go to: the pause window or its Options / Sandbox in game, else the
--- view's window. m is MainScreen, or Overrides/Respawn.lua's stand-in for the desk after a death.
function MM.window(m)
    if m.respawn then return MM.activeWindow() end   -- (the desk after a death: Overrides/Respawn.lua)
    if m.inGame then
        if MM.pauseView == "options" and MM.pauseOpts then return MM.pauseOpts end
        if MM.pauseView == "sandbox" and MM.pauseSandbox then return MM.pauseSandbox end
        return MM.pause
    end
    return MM.activeWindow()
end

-- ---------------------------------------------------------------------------
-- THE DESK AS ONE SCREEN (Nov 14 2026, punch list 213: the design lead's "D-pad off the edge"). The controller
-- is not shut in the window on the monitor: Up past the top of its controls goes to the menu bar, Left or Right
-- past its side to the desktop's icons on that side. MM.deskAt says where it is ("bar", "icons", or nil: the
-- window); MM.ctx.barFocus is the bar's title (its index in MM.menus()); MM.deskBack = "icons" when the bar was
-- reached from the icons. On the bar Left and Right walk the titles, A opens the pull-down (as a click on the
-- title does), Down or B goes back. On the icons the D-pad moves between them, A opens one (as a double-click
-- does), and pushing back toward the window, or B, returns to it. Not in game (the pause window has no desk).
-- ---------------------------------------------------------------------------
--- Is the desk's menu bar up for this controller (the main menu, or the desk after a death)?
function MM.deskOn(m)
    return (not m.inGame) and MM.root ~= nil and MM.root.bar ~= nil
end

--- The controller onto the menu bar (back: "icons" when it came from the icons).
function MM.toBar(back)
    local n = #MM.menus()
    local i = MM.ctx.barFocus or 1
    if i > n then i = n end
    if i < 1 then i = 1 end
    MM.ctx.barFocus = i
    MM.deskAt, MM.deskBack = "bar", back
    hoverSound()
end

--- The controller back where it came from: off the bar to the icons it left, else to the view's window.
function MM.deskReturn()
    local icons = MM.root and MM.root.icons
    if MM.deskAt == "bar" and MM.deskBack == "icons" and icons and MM.activeWindow() ~= icons then
        MM.deskAt, MM.deskBack = "icons", nil
    else
        MM.deskAt, MM.deskBack = nil, nil
    end
    hoverSound()
end

--- A window's focused control in screen px (else the whole window): where a move onto the icons starts.
local function focusRect(w)
    local ax, ay = w:getAbsoluteX(), w:getAbsoluteY()
    if w.focusPos and w.specRect then
        local rows, ri, ci = w:focusPos()
        local s = ri and rows[ri][ci]
        local r = s and w:specRect(s)
        if r then return { x = ax + r.x, y = ay + r.y, w = r.w, h = r.h } end
    end
    return { x = ax, y = ay, w = w.width, h = w.height }
end

--- The window's D-pad found nothing that way: off its edge (Up: the menu bar; Left / Right: the icons that side).
function MM.offEdge(m, w, dir)
    local icons = MM.root.icons
    if dir == "up" then MM.toBar(nil); return end
    if (dir == "left" or dir == "right") and icons and w ~= icons and icons.enterFrom then
        local wr = { x = w:getAbsoluteX(), y = w:getAbsoluteY(), w = w.width, h = w.height }
        if icons:enterFrom(focusRect(w), wr, dir) then
            MM.deskAt, MM.deskBack = "icons", nil
            hoverSound()
        end
    end
end

--- The D-pad while the controller is on the bar or the icons.
function MM.deskDir(m, dir)
    local icons = MM.root.icons
    if MM.deskAt == "bar" then
        if dir == "down" then MM.deskReturn(); return end
        if dir == "left" or dir == "right" then
            local i = (MM.ctx.barFocus or 1) + (dir == "left" and -1 or 1)
            if i >= 1 and i <= #MM.menus() then MM.ctx.barFocus = i; hoverSound() end
        end
        return
    end
    -- on the icons (the window gone from under them: they are the view's own now)
    if not icons or MM.activeWindow() == icons then MM.deskAt, MM.deskBack = nil, nil; return end
    icons._edge = nil
    icons:joyDir(dir)   -- (moves between them; back toward the window it calls MM.deskReturn)
    if icons._edge == "up" and MM.deskAt == "icons" then MM.toBar("icons") end
end

--- A button while the controller is on the bar or the icons.
function MM.deskButton(m, button)
    if MM.deskAt == "bar" then
        if button == Joypad.AButton then
            local t = MM.menus()[MM.ctx.barFocus or 1]
            if t then
                -- (as a click on the title: MM.pointer's ctx.open; the controller on its first row)
                MM.ctx.open = t.key
                MM.ctx.dropFocus, MM.ctx.dropScroll = 1, 0
                clickSound()
            end
        elseif button == Joypad.BButton then
            MM.deskReturn()
        end
        return
    end
    local icons = MM.root.icons
    if not icons or MM.activeWindow() == icons then MM.deskAt, MM.deskBack = nil, nil; return end
    if button == Joypad.AButton then icons:joyA()
    elseif button == Joypad.BButton then
        -- (a note carried or asking keeps its own B; else back to the window)
        local q = icons:movable()
        if icons._carry or (q and q.item.asking and q.item.asking()) then icons:joyB() else MM.deskReturn() end
    elseif button == Joypad.XButton then icons:joyX()
    elseif button == Joypad.YButton then icons:joyY() end
end

--- A controller button: an open pull-down takes A and B, else MM.window(m)'s joy handlers do.
function MM.joyDown(m, button)
    if MM.poweringOn() then return end   -- (DK2, Nov 27 2026: nothing answers while the monitor switches on, as the pointer)
    if MM.ctx.open then
        local live = MM.dropLive()
        if button == Joypad.AButton then
            local it = live[MM.ctx.dropFocus or 1]
            MM.ctx.open = nil
            -- (a pick from a menu bar title hands the controller back to the window, as a Mac menu does)
            if it and MM.deskAt == "bar" then MM.deskAt, MM.deskBack = nil, nil end
            if it and it.fn then it.fn() end
        elseif button == Joypad.BButton then
            -- (a pull-down opened from another goes back to that one: MM.popup.back)
            local pop = MM.popup
            local back = pop and pop.key == MM.ctx.open and pop.back or nil
            MM.ctx.open = nil
            if back then back() end
        end
        return
    end
    if MM.deskAt and MM.deskOn(m) then MM.deskButton(m, button); return end
    local w = MM.window(m)
    if not w then return end
    w._handWaits = nil   -- (QA's F7: a press ends the hand's wait for a list's rows, MM.ui.landHand)
    if button == Joypad.AButton then w:joyA()
    elseif button == Joypad.BButton then w:joyB()
    elseif button == Joypad.XButton then if w.joyX then w:joyX() end
    elseif button == Joypad.LBumper then if w.joyBumper then w:joyBumper(-1) end
    elseif button == Joypad.RBumper then if w.joyBumper then w:joyBumper(1) end
    elseif button == Joypad.YButton then
        if w.joyY then w:joyY()
        -- (the main window's Y: Legal, its footer says so; another view without a Y of its own, Connecting or a
        -- New Game step, must not lose its place to the terms)
        elseif not m.inGame and not m.respawn and not w.confirm and MM.view == "main" then MM.act.tos() end
    end
end

--- A D-pad press ("up" / "down" / "left" / "right"): an open pull-down takes up and down (its rows wrap
--- round; a menu bar title's takes left and right to the next title's), else the window moves its focus, and
--- on the desk a press past its edge leaves it (MM.offEdge).
function MM.joyDir(m, dir)
    if MM.poweringOn() then return end   -- (DK2, Nov 27 2026: nothing answers while the monitor switches on, as the pointer)
    if MM.ctx.open then
        local n = #MM.dropLive()
        if n > 0 and (dir == "up" or dir == "down") then
            local f = (MM.ctx.dropFocus or 1) + (dir == "up" and -1 or 1)
            if f < 1 then f = n elseif f > n then f = 1 end
            MM.ctx.dropFocus = f
            hoverSound()
        elseif (dir == "left" or dir == "right") and MM.deskOn(m) then
            local menus = MM.menus()
            for i, t in ipairs(menus) do
                if t.key == MM.ctx.open then
                    local ni = i + (dir == "left" and -1 or 1)
                    if ni >= 1 and ni <= #menus then
                        MM.ctx.open, MM.ctx.barFocus = menus[ni].key, ni
                        MM.ctx.dropFocus, MM.ctx.dropScroll = 1, 0
                        hoverSound()
                    end
                    break
                end
            end
        end
        return
    end
    if MM.deskAt and MM.deskOn(m) then MM.deskDir(m, dir); return end
    local w = MM.window(m)
    if not w then return end
    w._edge, w._handWaits = nil, nil
    w:joyDir(dir)
    if w._edge == dir and MM.deskOn(m) then MM.offEdge(m, w, dir) end
    w._edge = nil
end

--- the controller starts on the window's first button
function MM.joyFocus(m)
    MM.deskAt, MM.deskBack = nil, nil
    local w = MM.window(m)
    if w then w.focusId = nil end
end

--- Keys at the main menu. Escape closes an open menu, then a question, then leaves Load
--- Game / New Game; Return plays / goes on. True = handled.
function MM.keyRelease(m, key)
    if m.inGame or not MM.isUp(m) then return false end
    local w = MM.window(m)
    if key == Keyboard.KEY_ESCAPE then
        if MM.ctx.open then MM.ctx.open = nil; return true end
        if w and w.keyEscape and w:keyEscape() then return true end
        if w and w.confirm then w:setConfirm(false); return true end
        return false
    end
    if w and w.keyOther then return w:keyOther(key) end
    return false
end

-- shared with the rest of the menu's files (buttons, sounds, text measuring, units)
MM.drawBtn, MM.drawMark = drawBtn, drawMark
MM.hoverSound, MM.clickSound = hoverSound, clickSound
MM.textW, MM.fontH, MM.blocked, MM.now, MM.tex = textW, fontH, blocked, now, tex
MM.DOT, MM.MONTHS = DOT, MONTHS
MM.U = { BAR_H = BAR_H, STACK_PAD = STACK_PAD, STACK_GAP = STACK_GAP, WIDE_H = WIDE_H }

-- the wheel over an open pull-down scrolls it (the drop is its own panel)
function ZeD_MMDrop:onMouseWheel(del) return MM.dropWheel(del) end
