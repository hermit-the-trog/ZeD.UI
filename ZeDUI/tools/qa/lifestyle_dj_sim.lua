-- ZeDUI/tools/qa/lifestyle_dj_sim.lua  (Dec 3 2026, Build; punch list 284 piece 6, Lifestyle: Hobbies)
-- The mod's DJ deck in ZeD: kept clear of the character and whole on a controller.
-- With no game running, the real ModSupport/LifestyleHobbies_DJ.lua runs on stubs, over the mod's own deck
-- (ISUI/DJSoundboardOverlay.lua) when the Workshop copy is on disk. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   the place: under the feet when it fits, over the head when it does not, the screen's foot when neither fits,
--   across the middle of the screen; it follows the camera;
--   the deck's 51 controls; a pad player: the pad goes to the deck on its first frame and lands on Kick, the strip
--   under it (the deck taller by it), the mark on the control, its name in the mod's words (ZeD's for the arrows);
--   the D-pad walks to the control beside it (Left from Kick: the left disc; Up: Snare; Right: Electric Kick);
--   A presses as a click (a pad plays its sound, a switch switches, an arrow changes the song), X on a pad records a
--   loop (the prompts say so; not on a switch), B closes and the pad goes back; the deck going when the playing
--   stops gives the pad back too; a mouse player's deck is only placed (no pad, no strip);
--   in safe mode the deck is the mod's; wrapping twice wraps once.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_dj_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_dj_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = { UI_DJBooth_Kickdrum = "Kick", UI_DJBooth_Snare = "Snare", UI_DJBooth_ElecKickdrum = "Electric Kick",
    UI_DJBooth_LoopRecord = "Record Loop", UI_DJBooth_Close = "Close", UI_DJBooth_Scratch = "Disc Scratch" }
getText = function(k, a) local v = EN[k] or k; if a ~= nil then v = v:gsub("%%1", tostring(a)) end; return v end
local defaults = { UI_ZeD_Prompt_Press = "Press" }
ZeD = { tr = function(k) return defaults[k] or k end }
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end
require = function() end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

do
    local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")
    local en = f and f:read("*a") or ""
    if f then f:close() end
    local src = io.open(supp, "rb"):read("*a")
    local n, missing = 0, nil
    for k in src:gmatch("(UI_ZeD_DJ_[%w_]+) = \"") do
        n = n + 1
        if not en:find("\"" .. k .. "\"", 1, true) then missing = k end
    end
    check("ZeD's words are in the English file", n == 3 and missing == nil, tostring(n) .. " " .. tostring(missing))
end

-- the game's pieces --------------------------------------------------------------------------
local STARTS = {}
Events = { OnGameStart = { Add = function(fn) STARTS[#STARTS + 1] = fn end }, OnCreatePlayer = { Add = function() end } }
Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3 }
JoypadState = { players = {} }
setJoypadFocus = function(pn, w) local jd = JoypadState.players[pn + 1]; if jd then jd.focus = w end end
local SW, SH = 1920, 1080
getPlayerScreenLeft = function() return 0 end
getPlayerScreenTop = function() return 0 end
getPlayerScreenWidth = function() return SW end
getPlayerScreenHeight = function() return SH end
local FEET, HEAD = 560, 470
isoToScreenY = function(pn, x, y, z) return (z > 0) and HEAD or FEET end
isoToScreenX = function() return SW / 2 end
local SOUNDS = {}
getSoundManager = function() return { playUISound = function(_, n) SOUNDS[#SOUNDS + 1] = n end } end
local SAFE = false
local C = { r = 1, g = 1, b = 1, a = 1 }
ZeD.T = { px = function(n) return n end, fontF2 = "f2", surf2 = C, borderS = C, textHead = C, text = C, hair = 1 }
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, _, s) return #tostring(s) * 7 end }
ZeD.Atoms = { truncateText = function(s) return s end }
local MARKS, PROMPTS, TEXTS = {}, nil, {}
local OVERLAYS = 0
ZeD.Focus = { mark = function(p, x, y, w, h) MARKS[#MARKS + 1] = { x = x, y = y, w = w, h = h }; return false end,
    drawOverlay = function(ov, win) if ov == win then OVERLAYS = OVERLAYS + 1 end end }
ZeD.Molecules = { drawGlyphPrompts = function(_, x, y, h, pr) PROMPTS = pr; return x end }
ZeD.Safe = { on = function(k) return SAFE and k == "windows" end }

MODS = { "\\LifestyleHobbies" }
dofile(supp)
local DJ = ZeD.ModSupport and ZeD.ModSupport.LifestyleDJ
check("with the mod on the file loads", DJ ~= nil)
if not DJ then print(checks .. " checks, " .. failed .. " failed"); os.exit(1) end

-- the place ----------------------------------------------------------------------------------------
local chr = { getX = function() return 10 end, getY = function() return 10 end, getZ = function() return 0 end }
local x, y = DJ.place(0, chr, 860, 320)
check("across, the middle of the screen", x == math.floor((1920 - 860) / 2))
check("under the feet when it fits", y == FEET + 16, y)
FEET, HEAD = 900, 800
x, y = DJ.place(0, chr, 860, 320)
check("over the head when it does not fit under", y == HEAD - 16 - 320, y)
SW, SH, FEET, HEAD = 1280, 800, 480, 330
x, y = DJ.place(0, chr, 860, 344)
check("the screen's foot when neither fits", y == 800 - 344, y)
x, y = DJ.place(0, nil, 860, 320)
check("no character: the screen's foot", y == 800 - 320)
SW, SH, FEET, HEAD = 1920, 1080, 560, 470

-- the mod's deck ---------------------------------------------------------------------------------------
local DECK_FILE = "E:/Project Zomboid/steamapps/workshop/content/108600/3403870858/mods/Lifestyle/common/media/lua/client/ISUI/DJSoundboardOverlay.lua"
local have = io.open(DECK_FILE, "rb")
if have then have:close() end
if not have then
    print("lifestyle_dj_sim: the mod's deck is not on disk; its checks are skipped")
    print(checks .. " checks, " .. failed .. " failed")
    if failed > 0 then os.exit(1) end
    return
end

-- the classes the mod's deck is built from
local function elem(o)
    function o:getX() return self.x end
    function o:getY() return self.y end
    function o:getWidth() return self.width end
    function o:getHeight() return self.height end
    function o:setX(v) self.x = v end
    function o:setY(v) self.y = v end
    function o:setHeight(v) self.height = v end
    function o:initialise() end
    function o:instantiate() end
    function o:setMouseOverText(t) self.mouseovertext = t end
    return o
end
ISPanel = { initialise = function() end }
ISPanelJoypad = {}
ISPanelJoypad.__index = ISPanelJoypad
function ISPanelJoypad:derive(name) local c = {}; c.__index = c; return setmetatable(c, { __index = self }) end
function ISPanelJoypad:new(x, y, w, h)
    local o = elem({ x = x, y = y, width = w, height = h, kids = {}, joypadButtonsY = {}, visible = true })
    o.initialise, o.instantiate = nil, nil   -- (the deck's own initialise is the mod's, on its class)
    function o:noBackground() end
    function o:addChild(c) self.kids[#self.kids + 1] = c; c.parent = self end
    function o:insertNewLineOfButtons(b) self.joypadButtonsY[#self.joypadButtonsY + 1] = { b } end
    function o:setVisible(v) self.visible = v end
    function o:removeFromUIManager() self.inUI = false end
    function o:addToUIManager() self.inUI = true end
    function o:drawRect() end
    function o:drawRectBorder() end
    function o:drawText(t) TEXTS[#TEXTS + 1] = t end
    return o
end
ISPanelJoypad.update = function() end
ISPanelJoypad.onGainJoypadFocus = function(self) self.gained = true end
ISPanelJoypad.onJoypadDown = function() end
ISPanelJoypad.onJoypadDirUp = function(self) self.modUp = true end
ISImage = {}
function ISImage:new(x, y, w, h, tex) return elem({ x = x, y = y, width = w, height = h, texture = tex }) end
ISButton = {}
function ISButton:new(x, y, w, h, title, target, onclick)
    local b = elem({ x = x, y = y, width = w, height = h, title = title, target = target, onclick = onclick })
    function b:setJoypadFocused(v) self.joyFocused = v end
    function b:onMouseUp() if self.onclick then self.onclick(self.target, self) end end
    return b
end
getTexture = function(p) return { path = p } end
Perks = { Music = "Music" }
sendClientCommand = function() end
getCell = function() return { getGridSquare = function() return nil end } end
UIManager = { getSpeedControls = function() return nil end }
local KEYS = {}
LS_DJBooth = { keyPress = function(n) KEYS[#KEYS + 1] = n end }
dofile(DECK_FILE)
for _, fn in ipairs(STARTS) do fn() end
check("the deck is wrapped", DJSoundboardOverlay._zedDJ == true)

local booth = { md = {}, getX = function() return 10 end, getY = function() return 11 end, getZ = function() return 0 end,
    getSprite = function() return { getName = function() return "booth" end } end }
booth.getModData = function() return booth.md end
local function newChar(pn)
    return { getPlayerNum = function() return pn end, getPerkLevel = function() return 10 end,
        getX = function() return 10 end, getY = function() return 10 end, getZ = function() return 0 end }
end
local function newDeck(pn)
    local d = DJSoundboardOverlay:new(newChar(pn), booth)
    d:initialise()
    d:addToUIManager()
    return d
end

-- a mouse player: only placed
local deck = newDeck(0)
deck:update()
check("a mouse player's deck takes no pad and no strip", deck.height == 320 and deck._zedFoc == nil)
check("it sits under the character", deck.y == FEET + 16 and deck.x == math.floor((1920 - 860) / 2), deck.y)
FEET = 600
deck:update()
check("it follows the camera", deck.y == 616)
FEET = 560
check("its 51 controls", #deck._zedStops == 51, #deck._zedStops)
deck:render()
check("no mark and no strip for the mouse", #MARKS == 0 and PROMPTS == nil)
deck:destroy()

-- a pad player
local JD = { player = 0 }
JoypadState.players[1] = JD
deck = newDeck(0)
deck:update()
check("the pad goes to the deck on its first frame", JD.focus == deck)
check("the strip makes it taller", deck.height == 344)
check("it still sits under the character", deck.y == FEET + 16)
local st = DJ.focused(deck)
check("it lands on Kick", st and st.el == deck.buttons.bBL[2] and DJ.nameOf(st.el) == "Kick")
TEXTS = {}
deck:render()
check("the mark is on Kick", #MARKS == 1 and MARKS[1].x == st.x - 2 and MARKS[1].w == st.w + 4)
check("the strip names it", TEXTS[#TEXTS] == "Kick")
check("the hand is drawn in the deck's overlay pass, after its controls (QA b, Dec 4 2026)", OVERLAYS == 1)
check("the prompts: A Press, X Record Loop, B Close", PROMPTS and PROMPTS[1].label == "Press" and PROMPTS[2].glyph == "X"
    and PROMPTS[2].label == "Record Loop" and PROMPTS[3].label == "Close")
deck:onJoypadDirUp(JD)
check("Up from Kick: Snare", DJ.focused(deck).el == deck.buttons.bBL[5] and not deck.modUp)
deck:onJoypadDirDown(JD)
deck:onJoypadDirRight(JD)
check("Right from Kick: Electric Kick", DJ.focused(deck).el == deck.buttons.bBL[1])
deck:onJoypadDirLeft(JD)
deck:onJoypadDirLeft(JD)
check("Left from Kick: the left disc", DJ.focused(deck).el == deck.buttons.vynils[1])
check("a disc's name is the mod's", DJ.nameOf(DJ.focused(deck).el) == "Disc Scratch")
MARKS = {}
deck:render()
local dk = DJ.focused(deck)
-- (the corners look draws 3 and a hair outside its box, the ants 2: the box ends 4 above the deck's foot, so no look
-- reaches the strip)
check("a platter's mark stops at the deck's foot, clear of the strip in every look (QA c)", dk.y + dk.h > DJ.DECK_H
    and #MARKS == 1 and MARKS[1].y + MARKS[1].h == DJ.DECK_H - 3 - 1 and MARKS[1].y == dk.y - 2,
    MARKS[1] and (MARKS[1].y + MARKS[1].h))
deck:onJoypadDirRight(JD)
deck:onJoypadDown(Joypad.XButton, JD)
check("X on a pad records a loop (the mod's right click)", deck.loop == true and deck.buttons.switch[5].active)
deck:onJoypadDown(Joypad.AButton, JD)
check("A on a pad plays its sound, as a click does", KEYS[#KEYS] == 45 and deck.buttons.bBL[2].active and deck.loopKey == 2)
-- a switch: A switches it, no X
local sw1
for i, s in ipairs(deck._zedStops) do if s.el == deck.buttons.switch[1] then sw1 = i end end
deck._zedFoc = sw1
local nk = #KEYS
deck:onJoypadDown(Joypad.AButton, JD)
check("A on a loop switch switches it", deck.buttons.switch[1].active == true and KEYS[#KEYS] == 41 and #KEYS == nk + 1)
deck:render()
check("no X on a switch", #PROMPTS == 2 and PROMPTS[2].glyph == "B")
check("X there does nothing", not DJ.press(deck, true))
-- an arrow: ZeD's word, A changes the song
local ar
for i, s in ipairs(deck._zedStops) do if s.el == deck.buttons.arrows[1] then ar = i end end
deck._zedFoc = ar
check("an arrow's name is ZeD's", DJ.nameOf(deck.buttons.arrows[1]) == "Change the song" and DJ.nameOf(deck.buttons.arrows[3]) == "Speed up")
deck:onJoypadDown(Joypad.AButton, JD)
check("A on the arrow changes the song", LS_DJBooth.keyLEFTRIGHT == true and SOUNDS[#SOUNDS] == "UIActivateButton")
deck:onJoypadDown(Joypad.BButton, JD)
check("B closes the deck and the pad goes back", deck.inUI == false and JD.focus == nil)

-- the playing stopped: the deck goes, the pad goes back
deck = newDeck(0)
deck:update()
check("a new deck takes the pad", JD.focus == deck)
deck:destroy()
check("when the playing stops the pad goes back", JD.focus == nil)

-- A on Close
deck = newDeck(0)
deck:update()
for i, s in ipairs(deck._zedStops) do if s.el == deck.ok then deck._zedFoc = i end end
TEXTS = {}
deck:render()
check("Close has its name in the strip, the mod's word (QA d)", DJ.nameOf(deck.ok) == "Close" and TEXTS[#TEXTS] == "Close")
deck:onJoypadDown(Joypad.AButton, JD)
check("A on Close closes it", deck.inUI == false and JD.focus == nil)

-- safe mode: the mod's deck
SAFE = true
deck = newDeck(0)
deck.y0 = deck.y
deck:update()
check("in safe mode it is not placed and takes no pad", deck.y == deck.y0 and JD.focus == nil and deck.height == 320)
deck:onJoypadDirUp(JD)
check("the D-pad is the mod's", deck.modUp == true)
SAFE = false
local u = DJSoundboardOverlay.update
DJ.wrap()
check("wrapping twice wraps once", DJSoundboardOverlay.update == u)


-- the strip at a small screen: QA's stand-in pad makes room too; the strip grows to fit large text
SW, SH = 1280, 800
DJ.qaPad = true
deck = newDeck(0)
deck:update()
local sh0 = DJ.stripH()
check("QA's stand-in pad makes room for the strip", deck.height == 320 + sh0, tostring(deck.height))
check("the deck and its strip end on the screen", deck.y + deck.height <= SH, deck.y .. "+" .. deck.height)
local gfh = ZeD.TM.getFontHeight
ZeD.TM.getFontHeight = function() return 30 end
deck:update()
check("large text makes the strip taller", DJ.stripH() == 36 and deck.height == 356 and deck.y + deck.height <= SH,
    DJ.stripH() .. " " .. deck.height .. " " .. deck.y)
ZeD.TM.getFontHeight = gfh
check("small text keeps the 24u strip", DJ.stripH() == 24, tostring(DJ.stripH()))
DJ.qaPad = nil
SW, SH = 1920, 1080

print(checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
