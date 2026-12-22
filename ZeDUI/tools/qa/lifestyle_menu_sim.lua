-- ZeDUI/tools/qa/lifestyle_menu_sim.lua  (Dec 3 2026, Build; punch list 284 piece 5, Lifestyle: Hobbies)
-- The mod's main menu bubbles in a Lifestyle folder on ZeD's desk. With no game running, the real
-- ModSupport/LifestyleHobbies_Menu.lua runs on a stub desk, a stub sound manager and the mod's bubbles as stubs.
-- It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file; the icon's picture is there;
--   the desktop's left column gets the Lifestyle app after In Memoriam, and the ZeD menu's name; the view is
--   registered; the player: a theme starts the mod's way (the highlight sound, the music's volume to nothing, its
--   song, a picture of that theme), a new picture after the mod's delay and never one of the last three, Home and Art
--   go on to another piece when one ends, stopping gives the volume back; the folder: the four in a row with their
--   names, the pointer on one plays it and off it stops, the controller's focus plays the one it is on and on Close
--   nothing; the mod's own ball plays: the folder keeps quiet; Art's click is the mod's counting; Disco's throws the
--   mod's ball from the folder at ZeD's size without its hover label, again kicks it up toward the middle; leaving the view stops the music;
--   the controller's prompts; Escape closes.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_menu_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_menu_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = { UI_mainscreen_ls = "Lifestyle: Hobbies", UI_mainscreen_ls_music = "Music Update", UI_mainscreen_ls_disco = "Disco Update",
             UI_mainscreen_ls_home = "Homestead Update", UI_mainscreen_ls_art = "Art Update", UI_btn_close = "Close" }
getText = function(k) return EN[k] or k end
local defaults = {}
ZeD = { tr = function(k, a)
    local v = defaults[k] or k
    if a ~= nil then v = v:gsub("%%1", tostring(a)) end
    return v
end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
require = function() end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

-- the game's pieces
local DRAWS = {}
Events = { OnPreUIDraw = { Add = function(fn) DRAWS[#DRAWS + 1] = fn end } }
local function frame() for _, fn in ipairs(DRAWS) do fn() end end
local SND = { ui = {}, vol = 0.8, playing = nil, played = {}, stopped = {} }
local SM = {}
function SM:playUISound(n) SND.ui[#SND.ui + 1] = n; return n end
function SM:getMusicVolume() return SND.vol end
function SM:setMusicVolume(v) SND.vol = v end
function SM:playMusic(n) SND.playing = n; SND.played[#SND.played + 1] = n end
function SM:stopMusic(n) SND.stopped[#SND.stopped + 1] = n; if SND.playing == n then SND.playing = nil end end
function SM:isPlayingMusic() return SND.playing ~= nil end
function SM:getCurrentMusicName() return SND.playing end
getSoundManager = function() return SM end
getTexture = function(p) return { path = p } end
Texture = { getSharedTexture = function(p) return { path = p } end }
local RAND = 0
ZombRand = function(n) RAND = RAND + 1; return RAND % n end
-- (each look at the clock is a second later: a song that ended is followed by the next at the very next tick)
local CLOCK = 0
getTimestampMs = function() CLOCK = CLOCK + 1000; return CLOCK end
LSUtil = nil
Keyboard = { KEY_RETURN = 28, KEY_ESCAPE = 1 }

-- ZeD's desk, as much of it as the file uses
local T = { px = function(v) return v end, fontF2 = "F2", titleBarH = 20, disabledAlpha = 0.4,
            accent = { r = 1, g = 0.5, b = 0 }, textOnAccent = { r = 0, g = 0, b = 0 }, text = { r = 1, g = 1, b = 1 },
            textDim = { r = 0.5, g = 0.5, b = 0.5 }, textOnFocus = { r = 0, g = 0, b = 0 } }
ZeD.T = T
ZeD.Atoms = { truncateText = function(s) return s end }
local HELP
ZeD.Help = { set = function(_, t) HELP = t end }
local FOCUSMARK = 0
ZeD.Focus = { mark = function() FOCUSMARK = FOCUSMARK + 1; return true end }
local VIEWS, SHOWN = {}, {}
local GP = false
local BAND
local MM = { leftApps = { { id = "mail" }, { id = "memoriam" } }, ctx = {}, view = "desktop", U = { BAR_H = 22, STACK_PAD = 12 } }
ZeD.MainMenu = MM
function MM.addView(view, field, make) VIEWS[view] = { field = field, make = make } end
function MM.showView(v) SHOWN[#SHOWN + 1] = v; MM.view = v end
function MM.gamepad() return GP end
function MM.layout() return { tx = 0, ty = 0, tw = 1920, th = 1080 } end
function MM.fontH() return 16 end
function MM.textW(_, s) return #tostring(s) * 8 end
function MM.bandH() return 34 end
function MM.clickSound() end
function MM.focusOpts() return {} end
function MM.isUp(m) return m ~= nil end
MM.ui = { insetBox = function() end,
          stripSpecs = function(win, y, w, row, l, r) BAND = r end,
          drawStripAndButtons = function() end }
ZeD_Window = { prerender = function() end, render = function() end }
ZeD_MMWindow = {}
ZeD_MMWindow.__index = ZeD_MMWindow
function ZeD_MMWindow:derive(name)
    local c = {}
    for k, v in pairs(self) do if k ~= "__index" then c[k] = v end end
    c.__index = c
    c.Type = name
    return c
end
function ZeD_MMWindow.new(cls, kind)
    local o = setmetatable({ kind = kind, x = 0, y = 0, width = 400, height = 300, vis = true, _specs = {}, _hits = {} }, cls)
    return o
end
function ZeD_MMWindow:setX(v) self.x = v end
function ZeD_MMWindow:setY(v) self.y = v end
function ZeD_MMWindow:setWidth(v) self.width = v end
function ZeD_MMWindow:setHeight(v) self.height = v end
function ZeD_MMWindow:getAbsoluteX() return self.x end
function ZeD_MMWindow:getAbsoluteY() return self.y end
function ZeD_MMWindow:isVisible() return self.vis end
function ZeD_MMWindow:footerHeight() return 0 end
function ZeD_MMWindow:drawTextureScaledAspect(tex, x, y, w, h, a) self._tex = self._tex or {}; self._tex[#self._tex + 1] = { tex = tex, x = x, y = y, w = w, h = h, a = a } end
function ZeD_MMWindow:drawText(s) self._txt = self._txt or {}; self._txt[#self._txt + 1] = s end
function ZeD_MMWindow:drawRect() end

-- the mod's bubbles on the menu screen (its MainScreenHook.lua's parts, as stubs)
local function bubble(k)
    local b = { k = k, mouseovertext = "Lifestyle: Hobbies - " .. k, texture = { path = "media/ui/bubbles/bubble_" .. k .. ".png" }, x = 1800, y = 1000, w = 30, h = 30, vis = false }
    function b:setX(v) self.x = v end; function b:setY(v) self.y = v end
    function b:getX() return self.x end; function b:getY() return self.y end
    function b:setWidth(v) self.w = v end; function b:setHeight(v) self.h = v end
    function b:getWidth() return self.w end
    function b:setVisible(v) self.vis = v end
    return b
end
local m = { inGame = false, width = 1920, height = 1080, bubbleData = { menuPlay = 0 } }
function m:getAbsoluteX() return 0 end
function m:getAbsoluteY() return 0 end
function m:getWidth() return self.width end
for _, k in ipairs({ "music", "disco", "home", "art" }) do m["bubble_" .. k] = bubble(k) end
m.bubble_art.target = m
m.bubble_art.onclick = function(self, b)
    b.clickNum = (b.clickNum and b.clickNum + 1) or 0
    if b.clickNum > 10 then b.texture = { path = "media/ui/bubbles/bubble_ee.png" } end
end
function m.bubble_disco:onclick() self.gravityActive = true; self.vx = 0; self.vy = 0.5; getSoundManager():playUISound("UI_WOOSH") end
MainScreen = { instance = m }

MODS = { "\\LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local LM = ZeD.ModSupport and ZeD.ModSupport.LifestyleMenu
check("with the mod on the file loads", LM ~= nil)
if not LM then print("lifestyle_menu_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end

-- the words in ZeD's English file, the icon's picture on disk
local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")
local en = f and f:read("*a") or ""
if f then f:close() end
for k, v in pairs(defaults) do check("English file has " .. k, en:find('"' .. k .. '": "' .. v:gsub("%p", "%%%0") .. '"') ~= nil) end
local icon = io.open(ROOT .. "42/media/textures/ZeD/mainmenu/icons/lifestyle.png", "rb")
check("the icon's picture is there", icon ~= nil)
if icon then icon:close() end

-- the desktop and the ZeD menu
local last = MM.leftApps[#MM.leftApps]
check("the left column: Lifestyle after In Memoriam", last.id == "lifestyle" and MM.leftApps[#MM.leftApps - 1].id == "memoriam")
check("the left column: its name", last.labelFn() == "Lifestyle")
check("the ZeD menu: its name", defaults[last.menu] == "Lifestyle")
check("the view is registered", VIEWS.lifestyle and VIEWS.lifestyle.field == "lifestyleWin")
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local n = 0
for _, a in ipairs(MM.leftApps) do if a.id == "lifestyle" then n = n + 1 end end
check("loaded again it is still one icon", n == 1, n)
LM = ZeD.ModSupport.LifestyleMenu
last.open()
check("the icon opens the folder", MM.view == "lifestyle")

-- the player (its pictures go by the clock, the mod's 32 updates of 100 ms, whatever the frames: QA's hunt c46-B1)
local running, now = getTimestampMs, 1000000
getTimestampMs = function() return now end
LM.start("music")
check("start: the highlight sound", SND.ui[#SND.ui] == "UIHighlightMainMenuItem")
check("start: the menu's music to nothing", SND.vol == 0)
check("start: Music's loop", SND.playing == "GuitarAcoustic06MyOldKentuckyHomeLOOP")
check("start: a Music picture", LM.P and LM.P.tex.path:find("^media/ui/screenshots/music%d+%.png$") ~= nil, LM.P and LM.P.tex.path)
local first = LM.P.tex.path
for _ = 1, 300 do now = now + 10; LM.tick() end
check("tick: the same picture before the delay", LM.P.tex.path == first)
for _ = 1, 21 do now = now + 10; LM.tick() end
check("tick: a new picture after the mod's delay", LM.P.tex.path ~= first, LM.P.tex.path)
local seen, rep = {}, false
for _ = 1, 40 do
    for _ = 1, 32 do now = now + 100; LM.tick() end
    local d = LM.P.digits
    if d[1] == d[2] or d[2] == d[3] or d[1] == d[3] then rep = true end
end
check("tick: never one of the last three", not rep)
getTimestampMs = running
LM.stop()
check("stop: the song stopped", SND.stopped[#SND.stopped] == "GuitarAcoustic06MyOldKentuckyHomeLOOP")
check("stop: the volume back", SND.vol == 0.8, SND.vol)
check("stop: nothing plays", LM.P == nil)
LM.start("home")
local p1 = SND.playing
local okHome = false
for _, s in ipairs(LM.PIECES.home) do if s == p1 then okHome = true end end
check("Home: a piano piece", okHome, p1)
SND.playing = nil
LM.tick()
check("Home: another piece once one ends", SND.playing ~= nil and SND.playing ~= p1, tostring(SND.playing))
LM.stop()
LM.start("art")
local okArt = false
for _, s in ipairs(LM.PIECES.art) do if s == SND.playing then okArt = true end end
check("Art: one of its pieces", okArt, SND.playing)
LM.stop()
check("after them all the volume is the menu's", SND.vol == 0.8)

-- the folder window
local win = VIEWS.lifestyle.make()
win:onShow()
check("the folder: the controller starts on Music", win.focusId == "ls:music")
MM.view = "lifestyle"
win._tex, win._txt = nil, nil
win:prerender()
check("the folder: four icons", #win._hits == 4 and win._hits[1].id == "lifestyle:ls:music" and win._hits[4].id == "lifestyle:ls:art")
local nd = 0
for _, s in ipairs(win._specs) do if s.noDraw and s.row == 1 then nd = nd + 1 end end
check("the folder: four stops the controller reaches, drawn by the folder", nd == 4, nd)
local names = table.concat(win._txt or {}, "|")
check("the folder: the mod's names", names:find("Music Update", 1, true) and names:find("Homestead Update", 1, true) ~= nil)
check("the folder: the bubbles' pictures", win._tex and win._tex[1].tex.path == "media/ui/bubbles/bubble_music.png")
check("the folder: nothing plays with the pointer away", LM.P == nil)
check("the folder: the line while nothing plays", names:find(defaults.UI_ZeD_LS_Point, 1, true) ~= nil)
check("the folder: the band's Close", BAND and BAND[1][1] == "close" and BAND[1][4] == "primary")
check("the folder: its title", win.title == "Lifestyle: Hobbies")
MM.ctx.hot = "lifestyle:ls:home"
win:prerender()
check("the pointer on Home plays it", LM.P and LM.P.k == "home")
check("the help line: the mod's words", HELP == "Lifestyle: Hobbies - Homestead Update", HELP)
win._tex = nil
win:prerender()
local pic = false
for _, t in ipairs(win._tex or {}) do if t.tex.path:find("screenshots/home") then pic = true end end
check("the picture box shows Home's pictures", pic)
MM.ctx.hot = "lifestyle:ls:art"
win:prerender()
check("the pointer on Art: Art plays instead", LM.P and LM.P.k == "art")
MM.ctx.hot = nil
win:prerender()
check("the pointer off: it stops", LM.P == nil and SND.vol == 0.8)
-- the controller
GP = true
win.focusId = "ls:disco"
win:prerender()
check("the controller on Disco plays it", LM.P and LM.P.k == "disco" and SND.playing == "slow4LOOP")
check("the controller's mark on it", FOCUSMARK > 0)
local pr = win:getFooterPrompts()
check("the prompts on Disco: A throws, B closes", pr[1].glyph == "A" and pr[1].label == "Throw" and pr[2].glyph == "B")
win.focusId = "close"
win:prerender()
check("the controller on Close: nothing plays", LM.P == nil)
check("the prompts on Close: A, B", win:getFooterPrompts()[1].glyph == "A")
win.focusId = "ls:music"
check("the prompts on Music: B only", #win:getFooterPrompts() == 1)
-- the mod's own ball has the music
win.focusId = "ls:home"
m.bubbleData.menuPlay = "slow4LOOP"
win:prerender()
check("the mod's ball plays: the folder keeps quiet", LM.P == nil)
-- the mod's own player takes over while the folder has the volume down (QA's sighting c): the real volume goes to it
m.bubbleData.menuPlay = 0
win:prerender()
check("Home plays again, the volume at nothing", LM.P and LM.P.k == "home" and SND.vol == 0)
local ours = SND.playing
m.bubbleData.menuPlay, m.bubbleData.menuOV = "slow4LOOP", 0
SND.vol = 0; SND.playing = "slow4LOOP"
local nStop = #SND.stopped
win:prerender()
check("the mod takes over: the folder stops", LM.P == nil)
check("the mod takes over: it gives back the real volume", m.bubbleData.menuOV == 0.8, m.bubbleData.menuOV)
check("the mod takes over: the volume stays where the mod put it", SND.vol == 0, SND.vol)
check("the mod takes over: ours stopped, not the mod's", SND.stopped[#SND.stopped] == ours and SND.playing == "slow4LOOP")
m.bubbleData.menuPlay = 0; SND.vol = m.bubbleData.menuOV   -- (the mod stops: its disableImgMenu gives that back)
check("once the mod stops the menu's volume is back", SND.vol == 0.8)
win.focusId = "ls:disco"
win:prerender()
check("Disco plays", LM.P and LM.P.k == "disco")
m.bubbleData.menuPlay, m.bubbleData.menuOV = "slow4LOOP", 0
nStop = #SND.stopped
win:prerender()
check("the mod takes over with the same song: it is not stopped", #SND.stopped == nStop and m.bubbleData.menuOV == 0.8)
SND.vol = 0.8; SND.playing = nil
m.bubbleData.menuPlay = 0
GP = false

-- Art's click, the mod's counting
for _ = 1, 12 do win:press("art") end
check("Art: the mod counted the clicks", m.bubble_art.clickNum == 11, m.bubble_art.clickNum)
win._tex = nil
win:prerender()
check("Art: the secret picture in the folder", win._tex[4].tex.path == "media/ui/bubbles/bubble_ee.png", win._tex[4].tex.path)

-- Disco throws the ball
local c = win._cellAt.disco
check("the ball: in the folder before", not LM.ballOut())
win:press("disco")
local b = m.bubble_disco
check("the ball: out", LM.ballOut() and b.vis)
check("the ball: from the folder's Disco", b.x == win.x + c.ix and b.y == win.y + c.iy, b.x .. "," .. b.y)
check("the ball: at ZeD's size", b.w == 30 and b.h == 30)
check("the ball: no hover label (ZeD has no tooltips)", b.mouseovertext == nil)
check("the ball: falling, the mod's way", b.gravityActive and b.vy == 0.5 and SND.ui[#SND.ui] == "UI_WOOSH")
check("the ball: where it starts is the mod's", b.fx == b.x and b.fy == b.y)
win._tex = nil
win:prerender()
check("the folder: Disco dims while its ball is out", win._tex[2].a == 0.4, win._tex[2].a)
b.x = 100; b.grounded = true; b.vy = 0
win:press("disco")
check("again: kicked up", b.vy < 0 and not b.grounded, b.vy)
check("again: toward the middle", b.vx > 0, b.vx)
b.x = 1800
win:press("disco")
check("again from the right: toward the middle", b.vx < 0, b.vx)

-- leaving
MM.ctx.hot = "lifestyle:ls:music"
win:prerender()
check("playing before leaving", LM.P ~= nil)
win:onViewLeft()
check("leaving the view stops it", LM.P == nil and SND.vol == 0.8)
win:prerender()
MM.view = "desktop"
frame()
check("the guard stops it once the view is gone", LM.P == nil)
MM.view = "lifestyle"
win:prerender()
check("the Escape key closes", win:keyEscape() == true and MM.view == "desktop" and LM.P == nil)
m.inGame = true
frame()
check("in a game the ball goes back to the mod", not LM.ballOut())

print("lifestyle_menu_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
