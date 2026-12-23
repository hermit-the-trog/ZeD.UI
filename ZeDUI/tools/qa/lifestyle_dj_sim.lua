-- ZeDUI/tools/qa/lifestyle_dj_sim.lua  (Dec 3 2026, Build; punch list 284 piece 6, Lifestyle: Hobbies; the booth Dec 4)
-- The mod's DJ deck in ZeD: ZeD's own booth plate, kept clear of the character and whole on a controller.
-- With no game running, the real ModSupport/LifestyleHobbies_DJ.lua runs on stubs, with its generated plate data
-- (LifestyleHobbies_DJBoothPx.lua), over the mod's own deck (ISUI/DJSoundboardOverlay.lua) when the Workshop copy is
-- on disk. It checks:
--   without the mod on the file does nothing; ZeD's words are in its English file;
--   the plate data: 41 controls, each with a mod control behind it, every state picture the booth asks for is in
--   the data and on disk;
--   the place: under the feet when it fits, over the head when it does not, the screen's foot when neither fits,
--   across the middle of the screen; it follows the camera; the size: a whole multiple, smaller on a small screen;
--   the mod's art hidden; the plate drawn with the records turning, both arms down, ZeD's close box;
--   the mouse: each kind of control calls the mod's own (a pad's sound, a disc's scratch, the song, a loop mode
--   and its loop keys, the lights), the plate shows the mod's state (lamps, LCD, REC, MEMORY, tempo, MISS);
--   a right click on a pad records; the close box closes;
--   a pad player: the pad lands on Kick, the strip names it, the D-pad walks the plate, A presses, X records, B
--   closes; the deck going gives the pad back;
--   in safe mode the deck is the mod's; wrapping twice wraps once; the strip at a small screen.
-- (Dec 22 2026: Lifestyle 0.4.1.1 scales its own windows through ISUI/LSUIScale.lua when the game's Medium letters are
-- 1.1 times 23 px or taller, so the sim loads that file over measured stand-ins. In safe mode the mod's deck is the
-- mod's own size, 860x320 times its scale, with Close inside it.)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_dj_sim.lua [the Medium font's height, 33; 23 is no scaling]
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
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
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
local CLOSES = 0
ZeD.Atoms = { truncateText = function(s) return s end, popCloseLid = function() return 16 end,
    popCloseDraw = function(p, x, y) p._popClose = { x = x, y = y, w = 13, h = 13 }; CLOSES = CLOSES + 1 end,
    popCloseDown = function(p, x, y) local r = p._popClose; if r and x >= r.x and x <= r.x + 13 and y >= r.y and y <= r.y + 13 then p._held = true; return true end return false end,
    popCloseUp = function(p, x, y) local h = p._held; p._held = nil; if not h then return false, false end
        local r = p._popClose; return (x >= r.x and x <= r.x + 13 and y >= r.y and y <= r.y + 13), true end }
local ROOTS = 1
ZeD.Scale = { root = function() return ROOTS end }
local DRAWN = {}
ZeD.Px = { k = function(s) return math.max(1, math.floor(s + 0.5)) end, tex = function(p) return { path = p, isReady = function() return true end } end }
local NOW = 1000
getTimestampMs = function() return NOW end
ZombRand = function(n) return n - 1 end
local MARKS, PROMPTS, TEXTS = {}, nil, {}
local OVERLAYS = 0
ZeD.Focus = { mark = function(p, x, y, w, h) MARKS[#MARKS + 1] = { x = x, y = y, w = w, h = h }; return false end,
    drawOverlay = function(ov, win) if ov == win then OVERLAYS = OVERLAYS + 1 end end }
ZeD.Molecules = { drawGlyphPrompts = function(_, x, y, h, pr) PROMPTS = pr; return x end }
ZeD.Safe = { on = function(k) return SAFE and k == "windows" end }

MODS = { "\\LifestyleHobbies" }
local PXF = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJBoothPx.lua"
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(PXF)
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local DJ = ZeD.ModSupport and ZeD.ModSupport.LifestyleDJ
check("with the mod on the file loads", DJ ~= nil)
if not DJ then print(checks .. " checks, " .. failed .. " failed"); os.exit(1) end

-- the place ----------------------------------------------------------------------------------------
local chr = { getX = function() return 10 end, getY = function() return 10 end, getZ = function() return 0 end }
local x, y, atFoot = DJ.place(0, chr, 860, 320)
check("across, the middle of the screen", x == math.floor((1920 - 860) / 2))
check("under the feet when it fits", y == FEET + 16 and not atFoot, y)
FEET, HEAD = 900, 800
x, y = DJ.place(0, chr, 860, 320)
check("over the head when it does not fit under", y == HEAD - 16 - 320, y)
SW, SH, FEET, HEAD = 1280, 800, 480, 330
x, y, atFoot = DJ.place(0, chr, 860, 344)
check("the screen's foot when neither fits", y == 800 - 344 and atFoot == true, y)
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
    function o:getChildren() return self.children end
    function o:setX(v) self.x = v end
    function o:setY(v) self.y = v end
    function o:setHeight(v) self.height = v end
    function o:setWidth(v) self.width = v end
    function o:setVisible(v) self.visible = v end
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
    o.children = {}
    function o:addChild(c) self.kids[#self.kids + 1] = c; c.parent = self; self.children[#self.kids] = c; c.visible = true end
    function o:drawTextureScaled(t) DRAWN[#DRAWN + 1] = t.path end
    function o:isMouseOver() return self.mouseIn == true end
    function o:getMouseX() return self.mx or -1 end
    function o:getMouseY() return self.my or -1 end
    function o:insertNewLineOfButtons(b) self.joypadButtonsY[#self.joypadButtonsY + 1] = { b } end
    function o:removeFromUIManager() self.inUI = false end
    function o:addToUIManager() self.inUI = true; self.added = (self.added or 0) + 1 end
    function o:setAlwaysOnTop(v) self.alwaysOnTop = v end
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
-- (an ISImage inherits the game's empty onRightMouseUp, ISUIElement's: QA Dec 4 2026)
local ISUIElementStub = { onRightMouseUp = function() end }
ISImage.__index = ISImage; setmetatable(ISImage, { __index = ISUIElementStub })
ISImage.prerender = function() end
function ISImage:new(x, y, w, h, tex)
    return setmetatable(elem({ x = x, y = y, width = w, height = h, texture = tex }), ISImage)
end
ISButton = {}
ISButton.__index = ISButton
function ISButton:new(x, y, w, h, title, target, onclick)
    w = math.max(w, getTextManager():MeasureStringX(UIFont.Small, title) + 10)   -- (the game's button is as wide as its words)
    local b = setmetatable(elem({ x = x, y = y, width = w, height = h, title = title, target = target, onclick = onclick }), ISButton)
    function b:setJoypadFocused(v) self.joyFocused = v end
    function b:onMouseUp() if self.onclick then self.onclick(self.target, self) end end
    return b
end
getTexture = function(p)
    local function w() return 40 end
    local function h() return 50 end
    return { path = p, getWidth = w, getHeight = h, getWidthOrig = w, getHeightOrig = h }
end
Perks = { Music = "Music" }
sendClientCommand = function() end
getCell = function() return { getGridSquare = function() return nil end } end
UIManager = { getSpeedControls = function() return nil end }
local KEYS = {}
LS_DJBooth = { keyPress = function(n) KEYS[#KEYS + 1] = n end }
-- the mod's scaling (its deck's file asks for it; here require does nothing): letters of a set height, the game's classes
do
    local BASE = { Small = { 7, 16 }, Medium = { 10, 23 }, Large = { 12, 26 } }   -- width, height at the smallest text
    local k = (tonumber(arg and arg[1]) or 33) / 23
    UIFont = { Small = "Small", Medium = "Medium", Large = "Large" }
    local tm = {}
    function tm:getFontHeight(f) return math.floor(BASE[f][2] * k + 0.5) end
    function tm:MeasureStringX(f, t) return #tostring(t) * BASE[f][1] * k end
    function tm:MeasureStringY(f) return self:getFontHeight(f) end
    function tm:getFontFromEnum(f) return { getLineHeight = function() return tm:getFontHeight(f) end } end
    getTextManager = function() return tm end
    getCore = function() return { getScreenWidth = function() return SW end, getScreenHeight = function() return SH end } end
    ISUIElement = { drawTextZoomed = function() end, drawTextureScaled = function() end }
    ISTextEntryBox, ISLabel, ISRichTextPanel, ISScrollingListBox, ISComboBox = {}, {}, {}, {}, {}
    local file = string.gsub(DECK_FILE, "DJSoundboardOverlay", "LSUIScale")
    local f = io.open(file, "rb")
    if f then f:close(); dofile(file) end   -- (an older Lifestyle has no such file, and no scale)
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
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

-- the plate data ---------------------------------------------------------------------------------------
local X = ZeD.ModSupport.LifestyleDJPx
check("the plate is 776 x 358 with 41 controls", X.w == 776 and X.h == 358 and #X.hits == 41, #X.hits)
do
    local want = { "arm_0", "arm_1", "fail", "rec", "nofloor", "lcd_REC", "lcd_CUSTOM" }
    for s = 0, 1 do for f = 1, 7 do want[#want + 1] = "label_" .. s .. "_" .. f end end
    for n = 1, 4 do want[#want + 1] = "speed_" .. n end
    for i = 0, 1 do for tk = 2, 9 do want[#want + 1] = "track_" .. i .. "_" .. tk end end
    for n = 1, 12 do want[#want + 1] = "meterL_" .. n; want[#want + 1] = "meterR_" .. n end
    for i = 0, 3 do want[#want + 1] = "mode_" .. i end
    for m = 1, 3 do want[#want + 1] = "mem_" .. m end
    for i = 0, 5 do want[#want + 1] = "light_" .. i end
    for n = 0, 7 do want[#want + 1] = "pad_drum_" .. n; want[#want + 1] = "pad_fx_" .. n end
    for i, md in ipairs(X.modes) do
        want[#want + 1] = "lcd_" .. md .. ":-"
        for j = 1, #X.keys[i] do want[#want + 1] = "lcd_" .. md .. ":" .. X.keys[i]:sub(j, j) end
    end
    local miss, nofile = {}, {}
    for _, n in ipairs(want) do
        local s = X.sprites[n]
        if not s then miss[#miss + 1] = n
        else
            local f = io.open(ROOT .. "42/" .. X.texdir .. s.file .. ".png", "rb")
            if f then f:close() else nofile[#nofile + 1] = s.file end
        end
    end
    local bf = io.open(ROOT .. "42/" .. X.texdir .. X.base .. ".png", "rb")
    if bf then bf:close() end
    check("every state picture the booth draws is in the data (" .. #want .. ")", #miss == 0, table.concat(miss, " "))
    check("and on disk, with the base", #nofile == 0 and bf ~= nil, table.concat(nofile, " "))
end

local function stopOf(deck, id) for i, s in ipairs(DJ.stops(deck)) do if s.id == id then return s, i end end end
local function click(deck, id, right)
    local s = stopOf(deck, id)
    local cx, cy = s.x + math.floor(s.w / 2), s.y + math.floor(s.h / 2)
    if right then return deck:onRightMouseUp(cx, cy) end
    deck:onMouseDown(cx, cy)
    return deck:onMouseUp(cx, cy)
end
local function has(list, n) for _, v in ipairs(list) do if v == n then return true end end return false end
local function shows(deck, n) return has(DJ.sprites(deck, NOW, {}), n) end

-- a mouse player
local deck = newDeck(0)
deck:update()
check("every control has a mod control behind it (the loop keys once a mode is on)", (function()
    for _, h in ipairs(X.hits) do if not h.id:find("^bank_") and not DJ.target(deck, h.id) then return false end end
    return true end)())
check("a mouse player's booth: the plate at 1x with the close box's lid, no strip", deck.width == 776 and deck.height == 16 + 358 and deck._zedFoc == nil, deck.width .. "x" .. deck.height)
check("it sits under the character, across the middle", deck.y == FEET + 16 and deck.x == math.floor((1920 - 776) / 2), deck.y)
FEET = 600
deck:update()
check("it follows the camera", deck.y == 616)
check("clear of the HUD it is an ordinary window", not deck.alwaysOnTop and deck.added == 1)
SW, SH, FEET, HEAD = 1280, 800, 480, 330
deck:update()
check("at the screen's foot it stays over the HUD's bottom row: on top, put back at the list's end once",
    deck.y == 800 - 374 and deck.alwaysOnTop == true and deck.added == 2, tostring(deck.y) .. " " .. tostring(deck.added))
deck:update()
check("once only", deck.added == 2)
SW, SH, FEET, HEAD = 1920, 1080, 560, 470
deck:update()
check("clear of the HUD again: an ordinary window", deck.alwaysOnTop == false and deck.added == 2)
check("the mod's own pictures and buttons are hidden", (function() for _, c in ipairs(deck.kids) do if c.visible then return false end end return #deck.kids > 50 end)())
check("its 41 controls, Kick's box under the lid", #DJ.stops(deck) == 41 and stopOf(deck, "drum_0").x == 18 and stopOf(deck, "drum_0").y == 16 + 274)
DRAWN = {}
deck:prerender()
check("the plate is drawn: the base first, the close box", DRAWN[1] == X.texdir .. "booth.png" and CLOSES >= 1, DRAWN[1])
check("playing: both arms down on their records", shows(deck, "arm_0") and shows(deck, "arm_1"))
check("no mod art is drawn", (function() for _, p in ipairs(DRAWN) do if p:find("DJBooth_") then return false end end return true end)())
local fr = DJ.anim(deck).frame[1]
NOW = NOW + 230
deck:prerender()
local fr2 = DJ.anim(deck).frame[1]
check("the records turn while it plays (an eighth a turn)", fr2 == fr + 1 and shows(deck, "label_0_" .. fr2) and shows(deck, "label_1_" .. fr2), fr .. " " .. fr2)
check("the meters move", DJ.anim(deck).meter[1] > 0)
deck:render()
check("no mark and no strip for the mouse", #MARKS == 0 and PROMPTS == nil)

-- the mouse on each kind of control
KEYS = {}
click(deck, "drum_0")
check("a click on Kick plays the mod's Kick", KEYS[#KEYS] == 45 and shows(deck, "pad_drum_0"))
NOW = NOW + 200
check("the pad comes back up", not shows(deck, "pad_drum_0"))
click(deck, "drum_1")
check("Electric Kick is the mod's Electric Kick", KEYS[#KEYS] == 44)
click(deck, "fx_0")
check("Rewind is the mod's Rewind", KEYS[#KEYS] == 80 and deck.buttons.bBR[1].active)
click(deck, "disc_B")
check("a click on deck B's record scratches (the mod's right disc)", KEYS[#KEYS] == 79 and deck.buttons.vynils[2].phase == "2" and DJ.anim(deck).scr[2] == 7)
local f0 = DJ.anim(deck).frame[2]
NOW = NOW + 61; DJ.advance(deck, NOW)
check("the scratch rocks the record", DJ.anim(deck).frame[2] ~= f0)
LS_DJBooth.keyLEFTRIGHT = nil
click(deck, "track_0_next")
check("TRACK forward changes the song, and the CD half counts it", LS_DJBooth.keyLEFTRIGHT == true and shows(deck, "track_0_2"))
click(deck, "track_1_prev")
check("TRACK back on the other half wraps to 9", shows(deck, "track_1_9"))
LS_DJBooth.keyLEFTRIGHT, LS_DJBooth.keyDOWN = nil, nil
click(deck, "speed_down")
check("TEMPO down is the mod's slow down", LS_DJBooth.keyDOWN == true)
LS_DJBooth.speed = 3
check("the tempo digit shows the mod's speed", shows(deck, "speed_3"))
LS_DJBooth.speed = 0
local nS = #SOUNDS
click(deck, "bank_A")
check("a loop key with no mode on: the mod's error sound", SOUNDS[#SOUNDS] == "UI_DJBooth_ERROR" and #SOUNDS == nS + 1)
click(deck, "mode_2")
check("key 3 switches Electrobeats on: its lamp, the LCD", deck.buttons.switch[3].active and shows(deck, "mode_2") and shows(deck, "lcd_ELECTRO:-"))
KEYS = {}
click(deck, "bank_B")
check("BANK B plays Electrobeats B (the mod's key 10), the LCD reads ELECTRO:B", KEYS[1] == 10 and shows(deck, "lcd_ELECTRO:B"))
check("its name is the mod's", DJ.nameOf(deck, "bank_B") == "UI_DJBooth_Loop3B")
click(deck, "mode_0")
check("key 1 switches to Drumbeats (the other off)", deck.buttons.switch[1].active and not deck.buttons.switch[3].active and shows(deck, "mode_0") and not shows(deck, "mode_2"))
nS = #SOUNDS
click(deck, "bank_D")
check("Drumbeats has no D: the error sound", SOUNDS[#SOUNDS] == "UI_DJBooth_ERROR")
nS = #SOUNDS
click(deck, "fx_1", true)
check("a right click on an effects pad does nothing, as in the mod's deck: no sound, no REC", not deck.buttons.switch[5].active and #SOUNDS == nS and not shows(deck, "rec"))
check("Record Loop is on the drum pads only", (function()
    for _, s in ipairs(DJ.stops(deck)) do if (s.record == true) ~= (s.id:find("^drum_") ~= nil) then return false end end
    return true end)())
click(deck, "drum_5", true)
check("a right click on a drum pad records a loop: REC lit, the LCD reads REC", deck.buttons.switch[5].active and shows(deck, "rec") and shows(deck, "lcd_REC"))
click(deck, "rec_loop")
check("REC again stops recording", not deck.buttons.switch[5].active and not shows(deck, "rec"))
check("recording lit the mod's memory lamp 1: MEMORY 1", shows(deck, "mem_1"))
click(deck, "stop_loop")
check("STOP puts the MEMORY lamps out, as the mod's own go", not shows(deck, "mem_1") and not shows(deck, "lcd_ELECTRO:B"))
check("without a Disco Floor every light lamp is red", shows(deck, "nofloor"))
nS = #SOUNDS
click(deck, "light_1")
check("and a rocker gives the mod's error", SOUNDS[#SOUNDS] == "UI_DJBooth_ERROR")
deck.switchLightInteract = true
click(deck, "light_1")
check("with a floor, rocker 2 is the mod's disco scheme, lit", deck.switchLight.b.active and booth.md.LightStyle == "disco" and shows(deck, "light_1") and not shows(deck, "nofloor"))
LS_DJBooth.failstate = true
check("a miss: the MISS lamp, the arms up", shows(deck, "fail") and not shows(deck, "arm_0"))
LS_DJBooth.failstate = nil
deck.mouseIn, deck.mx, deck.my = true, stopOf(deck, "fx_2").x + 2, stopOf(deck, "fx_2").y + 2
deck:prerender()
deck.mouseIn = nil
deck:onMouseDown(3, 3)
deck:onMouseUp(3, 3)
check("the close box closes the booth", deck.inUI == false)

-- a pad player
local JD = { player = 0 }
JoypadState.players[1] = JD
deck = newDeck(0)
deck:update()
check("the pad goes to the deck on its first frame", JD.focus == deck)
check("the strip makes it taller", deck.height == 16 + 358 + DJ.stripH(), deck.height)
check("it still sits under the character", deck.y == FEET + 16)
local st = DJ.focused(deck)
check("it lands on Kick", st and st.id == "drum_0" and DJ.nameOf(deck, st.id) == "Kick")
TEXTS = {}
deck:prerender()
deck:render()
check("the mark is on Kick", #MARKS == 1 and MARKS[1].x == st.x - 2 and MARKS[1].w == st.w + 4)
check("the strip names it", TEXTS[#TEXTS] == "Kick")
check("the hand is drawn in the deck's overlay pass", OVERLAYS >= 1)
check("the prompts: A Press, X Record Loop, B Close", PROMPTS and PROMPTS[1].label == "Press" and PROMPTS[2].glyph == "X"
    and PROMPTS[2].label == "Record Loop" and PROMPTS[3].label == "Close")
deck:onJoypadDirRight(JD)
check("Right from Kick: Electric Kick", DJ.focused(deck).id == "drum_1" and not deck.modUp)
deck:onJoypadDirLeft(JD)
deck:onJoypadDirDown(JD)
check("Down from Kick: Electric Snare", DJ.focused(deck).id == "drum_4")
deck:onJoypadDirUp(JD)
deck:onJoypadDirUp(JD)
check("Up from Kick: deck A's record", DJ.focused(deck).id == "disc_A" and DJ.nameOf(deck, "disc_A") == "Disc Scratch")
MARKS = {}
deck:render()
local dk = DJ.focused(deck)
check("the mark stays on the plate, clear of the strip", #MARKS == 1 and MARKS[1].y + MARKS[1].h <= 16 + 358 - 3 - 1)
deck:onJoypadDirDown(JD)
check("Down from the record: the pad under its middle, Safari Kick", DJ.focused(deck).id == "drum_2", DJ.focused(deck).id)
deck:onJoypadDown(Joypad.XButton, JD)
check("X on a pad records a loop (the mod's right click)", deck.loop == true and deck.buttons.switch[5].active)
KEYS = {}
deck:onJoypadDown(Joypad.AButton, JD)
check("A on a pad plays its sound, as a click does", KEYS[#KEYS] == 46 and deck.loopKey == 3, tostring(KEYS[#KEYS]) .. " " .. tostring(deck.loopKey))
local _, mi = stopOf(deck, "mode_0")
deck._zedFoc = mi
deck:onJoypadDown(Joypad.AButton, JD)
check("A on loop key 1 switches Drumbeats", deck.buttons.switch[1].active == true)
deck:render()
check("no X on a key", #PROMPTS == 2 and PROMPTS[2].glyph == "B")
check("X there does nothing", not DJ.press(deck, true))
check("the arrows' names are ZeD's", DJ.nameOf(deck, "track_0_next") == "Change the song" and DJ.nameOf(deck, "speed_up") == "Speed up")
deck:onJoypadDown(Joypad.BButton, JD)
check("B closes the deck and the pad goes back", deck.inUI == false and JD.focus == nil)
deck = newDeck(0)
deck:update()
check("a new deck takes the pad", JD.focus == deck)
deck:destroy()
check("when the playing stops the pad goes back", JD.focus == nil)
JoypadState.players[1] = nil

-- the size at 4K and on a small screen
ROOTS, SW, SH = 2, 3840, 2160
deck = newDeck(0)
deck:update()
check("at 4K the plate is drawn at 2x", deck.width == 1552 and deck.height == 16 + 716, deck.width .. "x" .. deck.height)
SW, SH = 1280, 800
deck:update()
check("a screen too narrow for 2x: 1x", deck.width == 776, deck.width)
ROOTS, SW, SH = 1, 1920, 1080
deck:destroy()

-- safe mode: the mod's deck
SAFE = true
deck = newDeck(0)
deck.y0 = deck.y
deck:update()
-- the mod's own size: 860x320 times its scale, and every button of it inside the window (one past the edge gets no click)
local function ownSize(d) local k = d.lsS or 1; return math.abs(d.width - 860 * k) <= 1 and math.abs(d.height - 320 * k) <= 1 end
local function outside(d)
    local out = {}
    for _, c in ipairs(d.kids) do
        if c.internal and (c.x + c.width / 2 >= d.width or c.y + c.height / 2 >= d.height) then out[#out + 1] = c.internal end
    end
    return table.concat(out, " ")
end
check("in safe mode it is not placed, takes no pad and keeps the mod's art", deck.y == deck.y0 and JD.focus == nil and ownSize(deck)
    and deck.kids[2].visible ~= false, deck.width .. "x" .. deck.height .. " at the mod's scale " .. tostring(deck.lsS))
SAFE = false
local d2 = newDeck(0)
d2:update()
SAFE = true
d2:update()
check("safe mode turned on with the booth up: the mod's deck at its own size, its art shown", ownSize(d2) and d2.kids[2].visible == true,
    d2.width .. "x" .. d2.height .. " at the mod's scale " .. tostring(d2.lsS))
check("safe mode turned on with the booth up: every button of the mod's deck is inside its window", outside(d2) == "", outside(d2))
d2:destroy()
local JD = { player = 0 }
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
check("QA's stand-in pad makes room for the strip", deck.height == 16 + 358 + sh0, tostring(deck.height))
check("the booth and its strip end on the screen", deck.y + deck.height <= SH, deck.y .. "+" .. deck.height)
local gfh = ZeD.TM.getFontHeight
ZeD.TM.getFontHeight = function() return 30 end
deck:update()
check("large text makes the strip taller", DJ.stripH() == 36 and deck.height == 16 + 358 + 36 and deck.y + deck.height <= SH,
    DJ.stripH() .. " " .. deck.height .. " " .. deck.y)
ZeD.TM.getFontHeight = gfh
check("small text keeps the 24u strip", DJ.stripH() == 24, tostring(DJ.stripH()))
DJ.qaPad = nil
SW, SH = 1920, 1080

print(checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
