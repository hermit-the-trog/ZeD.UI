-- ZeDUI/tools/qa/studio_sim.lua  (Nov 10 2026, Build; punch list 145, the portrait studio's room)
-- With no game running, the real ZeD_Studio.lua runs on stubs (a panel class, the 3D figure, the game's speed, its
-- paused box, the screenshot). It checks:
--   OPEN     single player only (in multiplayer it doesn't open); opening pauses the game and hides the paused box;
--            the figure is the character's, idle, facing south, at full body
--   FRAME    the framings: full body (zoom 0, y 0), the bust (19, -0.875, the ID photo's), three-quarter between;
--            the wheel frames by steps, never past either end
--   TURN     the turn buttons step the figure's direction
--   PHOTO    Take photo: the controls go for the clean frames, the game's screenshot is taken after the second, one
--            more clean frame, then the flash, the file's name, and the controls back
--   LEAVE    leaving puts the speed back as it was (paused stays paused) and the paused box as it was; Escape leaves
--   CAMERA   the ID photo's camera button opens the studio; in multiplayer it says why it can't
--   WIRED    the Character window adds the camera button over the figure and places it in the photo's corner
-- Run from the repo root:  lua51 ZeDUI/tools/qa/studio_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]studio_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- ---------------------------------------------------------------------------
-- STUBS
-- ---------------------------------------------------------------------------
local W = { client = false, speed = 1, pausedBox = true, shots = {}, now = 1000, ui = {}, help = nil }
isClient = function() return W.client end
getGameSpeed = function() return W.speed end
setGameSpeed = function(v) W.speed = v end
UIManager = { isShowPausedMessage = function() return W.pausedBox end, setShowPausedMessage = function(v) W.pausedBox = v end }
getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end,
                               TakeFullScreenshot = function(_, n) W.shots[#W.shots + 1] = n end } end
getTimestampMs = function() return W.now end
getSoundManager = function() return { playUISound = function() end } end
Keyboard = { KEY_ESCAPE = 1 }
GameKeyboard = { eatKeyPress = function() end }
Joypad = { AButton = 0, BButton = 1, LBumper = 4, RBumper = 5, YButton = 3 }
JoypadState = { players = {} }
updateJoypadFocus = function() end
require = function() end
local postUI = {}
Events = { OnPostUIDraw = { Add = function(fn) postUI[#postUI + 1] = fn end } }
local function afterDraw() for _, fn in ipairs(postUI) do fn() end end
-- the figure's directions: 8 steps
local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local function dir(i)
    local d = { i = i, name = DIRS[i] }
    function d:RotLeft() return dir((self.i + 6) % 8 + 1) end
    function d:RotRight() return dir(self.i % 8 + 1) end
    return d
end
IsoDirections = { S = dir(5) }
-- a panel class enough for ZeD_Panel's derive
local Panel = {}
Panel.__index = Panel
function Panel:derive(name) local c = setmetatable({}, { __index = self }); c.__index = c; c.Type = name; return c end
W.subs = {}
function Panel:new(x, y, w, h)
    local o = setmetatable({ x = x, y = y, width = w, height = h, visible = true, children = {}, _hitZones = {}, draws = 0 }, self)
    o.javaObject = { DrawSubTextureRGBA = function(_, tex, sx, sy, sw, sh, dx, dy, dw, dh)
        W.subs[#W.subs + 1] = { tex = tex, sx = sx, sy = sy, sw = sw, sh = sh, dx = dx, dy = dy, dw = dw, dh = dh }
    end }
    return o
end
-- the backdrops' textures, as make_backdrops.py paints them: the paper 480 x 270 (the art pixels themselves, loaded
-- with nearest filtering), the tray's swatch 256 x 144 (smooth); W.texLoads records how each was asked for
W.texLoads = {}
local function stubTex(path)
    local sw = path:find("_sw%.png$") ~= nil
    return { path = path, getWidth = function() return sw and 256 or 480 end, getHeight = function() return sw and 144 or 270 end }
end
getTexture = function(path) W.texLoads[#W.texLoads + 1] = { path = path, how = "smooth" }; return stubTex(path) end
Texture = { getSharedTexture = function(path, flags)
    W.texLoads[#W.texLoads + 1] = { path = path, how = (flags == 3) and "nearest" or ("flags " .. tostring(flags)) }
    return stubTex(path)
end }
function Panel:initialise() end
function Panel:instantiate() if self.createChildren then self:createChildren() end end
function Panel:addToUIManager() W.ui[self] = true end
function Panel:removeFromUIManager() W.ui[self] = nil end
function Panel:setAlwaysOnTop(v) self.onTop = v end
function Panel:bringToTop() end
function Panel:setVisible(v) self.visible = v end
function Panel:isVisible() return self.visible end
function Panel:addChild(c) self.children[#self.children + 1] = c end
function Panel:setWantKeyEvents(v) self.keys = v end
function Panel:setX(v) self.x = v end
function Panel:setY(v) self.y = v end
function Panel:setWidth(v) self.width = v end
function Panel:setHeight(v) self.height = v end
function Panel:getMouseX() return W.mx or 0 end
function Panel:getMouseY() return W.my or 0 end
function Panel:isMouseOver() return W.over == self end
function Panel:drawRect() self.draws = self.draws + 1 end
function Panel:drawRectBorder() self.draws = self.draws + 1 end
function Panel:drawText() self.draws = self.draws + 1 end
function Panel:clearHitZones() self._hitZones = {} end
function Panel:addHitZone(id, x, y, w, h) self._hitZones[#self._hitZones + 1] = { id = id, x = x, y = y, w = w, h = h } end
function Panel:hitZoneAt(mx, my)
    for _, z in ipairs(self._hitZones) do if mx >= z.x and mx < z.x + z.w and my >= z.y and my < z.y + z.h then return z end end
end
ZeD_Panel = Panel
ISUI3DModel = {}
ISUI3DModel.__index = ISUI3DModel
function ISUI3DModel:new(x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h }, ISUI3DModel) end
function ISUI3DModel:initialise() end
function ISUI3DModel:instantiate() end
function ISUI3DModel:setCharacter(c) self.chr = c end
function ISUI3DModel:setState(s) self.state = s end
function ISUI3DModel:setDirection(d) self.dir = d end
function ISUI3DModel:getDirection() return self.dir end
function ISUI3DModel:setIsometric(v) self.iso = v end
function ISUI3DModel:setDoRandomExtAnimations(v) self.ext = v end
function ISUI3DModel:setZoom(z) self.zoom = z end
function ISUI3DModel:setYOffset(y) self.yoff = y end
function ISUI3DModel:setX(v) self.x = v end
function ISUI3DModel:setY(v) self.y = v end
function ISUI3DModel:setWidth(v) self.width = v end
function ISUI3DModel:setHeight(v) self.height = v end
ZeD = { tr = function(k, a) return a and (k .. "(" .. a .. ")") or k end,
        T = { px = function(v) return v end, base = { r = 0, g = 0, b = 0 }, surf2 = { r = 0.1, g = 0.1, b = 0.1 },
              borderS = { r = 0.3, g = 0.3, b = 0.3 }, text = { r = 1, g = 1, b = 1 }, textDim = { r = 0.5, g = 0.5, b = 0.5 },
              textSec = { r = 0.6, g = 0.6, b = 0.6 }, hover = { r = 1, g = 1, b = 1, a = 0.2 }, fontF2 = "F2" },
        TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 7 end, getFontHeight = function() return 15 end },
        Molecules = { drawButton = function(p) p.draws = p.draws + 1 end },
        Atoms = { truncateText = function(s) return s end },
        Help = { set = function(_, t) W.help = t end } }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local f, err = loadfile(ROOT .. "42/media/lua/client/ZeD/ZeD_Studio.lua")
if not f then print("studio_sim: " .. tostring(err)); os.exit(1) end
f()
local ST = ZeD.Studio
local CHR = { getPlayerNum = function() return 0 end }

-- ---------------------------------------------------------------------------
-- OPEN
-- ---------------------------------------------------------------------------
W.client = true
check("OPEN: not in multiplayer", ST.available() == false and ST.open(CHR) == false and not ST.isOpen())
W.client = false
W.speed = 2
check("OPEN: in single player it opens", ST.open(CHR) == true and ST.isOpen())
local room = ST.room
check("OPEN: the game paused", W.speed == 0, W.speed)
check("OPEN: the game's paused box hidden", W.pausedBox == false)
check("OPEN: on top of everything", W.ui[room] and room.onTop == true)
local fig = room.fig
check("OPEN: the character's figure, idle, facing south", fig and fig.chr == CHR and fig.state == "idle" and fig.dir.name == "S")
check("OPEN: at full body (zoom 0, the figure's own 0)", fig.zoom == 0 and fig.yoff == 0)

-- ---------------------------------------------------------------------------
-- FRAME, TURN
-- ---------------------------------------------------------------------------
room:frameTo(1)
check("FRAME: the bust is the ID photo's", fig.zoom == 19 and math.abs(fig.yoff + 0.875) < 1e-9, fig.zoom)
room:frameTo(ST.FRAMES[2].t)
check("FRAME: three-quarter is zoom 11 at -0.70 (QA's pick)", math.abs(fig.zoom - 11) < 1e-9 and math.abs(fig.yoff + 0.70) < 1e-9, fig.zoom .. " " .. fig.yoff)
check("FRAME: QA's picks at zoom 6 and 15", math.abs(ST.yAt(6) + 0.6) < 1e-9 and math.abs(ST.yAt(15) + 0.79) < 1e-9)
check("FRAME: just past full body the curve starts at -0.5 (y 0 sits there)", math.abs(ST.yAt(0.01) + 0.5) < 0.001, ST.yAt(0.01))
local mono = true
for i = 1, 190 do if ST.yAt(i / 10) > ST.yAt((i - 1) / 10) + 1e-12 and i > 1 then mono = false end end
check("FRAME: between them the y only goes down as the zoom goes up", mono)
room:frameTo(0)
for _ = 1, 30 do room:onMouseWheel(-1) end
check("FRAME: the wheel stops at full body", room.t == 0, room.t)
for _ = 1, 30 do room:onMouseWheel(1) end
check("FRAME: and at the bust", room.t == 1, room.t)
room:frameTo(0)
room:turn(1)
check("TURN: a step right", fig.dir.name == "SW", fig.dir.name)
room:turn(-1); room:turn(-1)
check("TURN: two steps left", fig.dir.name == "SE", fig.dir.name)

-- ---------------------------------------------------------------------------
-- PHOTO
-- ---------------------------------------------------------------------------
room:prerender()
local zones0 = #room._hitZones
check("PHOTO: the controls are there before", zones0 >= 7, zones0)
-- the photo button's place: press it
local photoZ
for _, z in ipairs(room._hitZones) do if z.id == "photo" then photoZ = z end end
check("PHOTO: a Take photo button", photoZ ~= nil)
room:onMouseUp(photoZ.x + 2, photoZ.y + 2)
room:prerender()
check("PHOTO: the first frame after the press is clean", #room._hitZones == 0, #room._hitZones)
afterDraw()
check("PHOTO: no shot yet", #W.shots == 0)
room:prerender()
check("PHOTO: the second frame clean too", #room._hitZones == 0)
afterDraw()
check("PHOTO: the shot after it", #W.shots == 1 and W.shots[1]:match("^zed_portrait_%d+%.png$"), W.shots[1])
room:prerender()
check("PHOTO: one more clean frame", #room._hitZones == 0)
afterDraw()
check("PHOTO: then the flash and the file's name", room.flashAt ~= nil and room.saved == W.shots[1])
room:prerender()
check("PHOTO: the controls back", #room._hitZones == zones0, #room._hitZones)
afterDraw()
check("PHOTO: one shot a press", #W.shots == 1)

-- ---------------------------------------------------------------------------
-- BACKDROPS (step 2, the painted canvases): eighteen, the grey drawn here, seventeen painted; a tray; a pick rolls the
-- old up and the new down; the backdrop zooms with the framing
-- ---------------------------------------------------------------------------
check("BACKDROPS: eighteen, the grey first and drawn here", #ST.BACKDROPS == 18 and ST.BACKDROPS[1].id == "grey" and ST.BACKDROPS[1].tex == nil)
local ids = {}
for i, b in ipairs(ST.BACKDROPS) do ids[#ids + 1] = b.id end
check("BACKDROPS: the canvases, the plasters, the sets, then Knox, Lasers and the flag",
      table.concat(ids, " ") == "grey slate sage tan cream spotlight dusk drape rust stucco orange lavender goldviolet brick plaster knox lasers flag",
      table.concat(ids, " "))
local gone = true
for _, b in ipairs(ST.BACKDROPS) do if b.id == "mottled" or b.id == "sky" or b.id == "autumn" then gone = false end end
check("BACKDROPS: Mottled blue, Sky and Autumn gone", gone)
-- every name in every language
local named, missing = true, ""
local LANGS = { "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT", "JP",
                "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }
for _, L in ipairs(LANGS) do
    local fh = io.open(ROOT .. "42/media/lua/shared/Translate/" .. L .. "/UI.json", "rb")
    local txt = fh and fh:read("*a") or ""
    if fh then fh:close() end
    for _, b in ipairs(ST.BACKDROPS) do
        if not txt:find('"' .. b.key .. '"', 1, true) then named = false; missing = missing .. L .. ":" .. b.key .. " " end
    end
    for _, k in ipairs({ "BdMottled", "BdSky", "BdAutumn" }) do
        if txt:find('"UI_ZeD_Studio_' .. k .. '"', 1, true) then named = false; missing = missing .. L .. ":" .. k .. "(left) " end
    end
end
check("BACKDROPS: every name in all 28 languages, the dropped ones gone", named, missing)
-- every name fits its swatch, measured in the face the tray draws it in (ZeD's body face, 13 px at 1x: the .fnt's
-- advances and kerning) against the swatch's 128 px less a little room; QA's Mac run on test 12, Nov 11 2026, found
-- "Bandera estadouni..." cut short. (Chinese, Japanese, Korean and Thai draw in the game's own fonts: not measured.)
do
    local adv, kern = {}, {}
    for line in io.lines(ROOT .. "42/media/fonts/body.fnt") do
        if line:find("^char ") then
            local id, xa = line:match("id=(%d+)"), line:match("xadvance=(%-?%d+)")
            if id and xa then adv[tonumber(id)] = tonumber(xa) end
        elseif line:find("^kerning ") then
            local a, b, n = line:match("first=(%d+)"), line:match("second=(%d+)"), line:match("amount=(%-?%d+)")
            if a and b and n then kern[tonumber(a) * 65536 + tonumber(b)] = tonumber(n) end
        end
    end
    local function codes(str)   -- UTF-8 to code points
        local out, i = {}, 1
        while i <= #str do
            local c = str:byte(i)
            local n = (c < 0x80 and 1) or (c < 0xE0 and 2) or (c < 0xF0 and 3) or 4
            local cp = (n == 1) and c or (c % (2 ^ (8 - n - 1)))
            for j = 2, n do cp = cp * 64 + (str:byte(i + j - 1) % 64) end
            out[#out + 1] = cp
            i = i + n
        end
        return out
    end
    local function width(str)
        local w, prev = 0, nil
        for _, cp in ipairs(codes(str)) do
            w = w + (adv[cp] or 0)
            if prev then w = w + (kern[prev * 65536 + cp] or 0) end
            prev = cp
        end
        return w
    end
    local over = ""
    for _, L in ipairs(LANGS) do
        if L ~= "CN" and L ~= "CH" and L ~= "JP" and L ~= "KO" and L ~= "TH" then
            local fh = io.open(ROOT .. "42/media/lua/shared/Translate/" .. L .. "/UI.json", "rb")
            local txt = fh and fh:read("*a") or ""
            if fh then fh:close() end
            for key, val in txt:gmatch('"(UI_ZeD_Studio_Bd%w+)": "([^"]*)"') do
                local w = width(val)
                if w > 124 then over = over .. L .. ":" .. key:sub(17) .. " " .. w .. "px; " end
            end
        end
    end
    check("BACKDROPS: every name fits its swatch (measured in the tray's face, Latin and Cyrillic)", over == "", over)
end
local allTex = true
for i = 2, #ST.BACKDROPS do
    local fh = io.open(ROOT .. "42/media/textures/ZeD/studio/backdrop_" .. ST.BACKDROPS[i].id .. ".png", "rb")
    if fh then fh:close() else allTex = false end
end
check("BACKDROPS: the painted ones are in the mod", allTex)
local function zone(id) for _, z in ipairs(room._hitZones) do if z.id == id then return z end end end
room.saved = nil
room:prerender()
check("BACKDROPS: a Backdrop button", zone("tray") ~= nil)
local tz = zone("tray")
room:onMouseUp(tz.x + 2, tz.y + 2)
room:prerender()
check("BACKDROPS: it opens the tray, a swatch each", room.tray == true and zone("bd:1") and zone("bd:18"))
local xs, nx = {}, 0
for i = 1, #ST.BACKDROPS do local z = zone("bd:" .. i); if z and not xs[z.x] then xs[z.x] = true; nx = nx + 1 end end
check("BACKDROPS: at 1080 the tray holds them in two columns", nx == 2, nx)
-- clear of the figure: every swatch left of its panel (the panel takes the pointer over what it covers)
local clear = true
for i = 1, #ST.BACKDROPS do local z = zone("bd:" .. i); if not z or z.x + z.w > room.fig.x then clear = false end end
check("BACKDROPS: every swatch clear of the figure, so each can be picked (QA: the last two were under it)", clear)
local sz = zone("bd:2")
room:onMouseUp(sz.x + 4, sz.y + 4)
check("BACKDROPS: a swatch picks: the roll begins, the tray stays open for the next", room.tray == true and room.bd == 2 and room.roll ~= nil and room.roll.from == 1)
W.now = W.now + 190
W.subs = {}
room:prerender()
local full = 0
for _, sb in ipairs(W.subs) do if sb.dw == room.width then full = full + 1 end end
check("BACKDROPS: first the old paper rolls up (the grey, half up: no painted paper across the screen yet)", full == 0, full)
local sh0 = #W.shots
room:photo()
check("BACKDROPS: no photo while a paper moves", room.shoot == nil)
room:onMouseUp(room.width / 2, room.height / 3)   -- (a press on the paper, no zone there)
check("BACKDROPS: a press on the paper shuts the tray", room.tray == false)
W.now = W.now + 380
W.subs = {}
room:prerender()
local sub = W.subs[1]
check("BACKDROPS: then the new one rolls down (half its height, its top half)", sub and math.abs(sub.dh - 540) <= 1 and math.abs(sub.sh - 135) <= 1,
      sub and (sub.dh .. " / " .. sub.sh))
W.now = W.now + 400
room:prerender()
check("BACKDROPS: and hangs", room.roll == nil and W.subs[#W.subs].dh == 1080)
check("BACKDROPS: the whole texture on a 16:9 screen at Full body", W.subs[#W.subs].sx == 0 and W.subs[#W.subs].sy == 0 and W.subs[#W.subs].sw == 480)
-- the pixels stay square (QA's Mac run on bb67bff: the game smoothed the paper): the paper by nearest filtering, at
-- its own 480 x 270; the swatches their own smooth copies
local paperHow, swHow = {}, {}
for _, l in ipairs(W.texLoads) do
    if l.path:find("_sw%.png$") then swHow[l.how] = true else paperHow[l.how] = true end
end
check("BACKDROPS PIXELS: every paper asked for with nearest filtering, never smoothed", paperHow.nearest and not paperHow.smooth,
      (paperHow.smooth and "smooth " or "") .. (paperHow.nearest and "nearest" or ""))
check("BACKDROPS PIXELS: the hanging paper is the full-size texture", W.subs[#W.subs].tex and not W.subs[#W.subs].tex.path:find("_sw"))
local filesOk = true
for i = 2, #ST.BACKDROPS do
    local fh = io.open(ROOT .. "42/media/textures/ZeD/studio/backdrop_" .. ST.BACKDROPS[i].id .. "_sw.png", "rb")
    if fh then fh:close() else filesOk = false end
end
check("BACKDROPS PIXELS: every swatch's small copy in the mod", filesOk)
-- the zoom with the framing: the floor (from 0.80 of the painting's height) under the feet at Full body, out of the
-- frame by Three-quarter, the cloth behind the head at Bust; the tray's swatches never zoomed
local function hung() W.subs = {}; room:prerender(); return W.subs[1] end
local s0 = hung()
check("BACKDROPS ZOOM: Full body, the floor in", s0 and (s0.sy + s0.sh) / 270 > 0.95)
room:frameTo(ST.FRAMES[2].t)
local s1 = hung()
check("BACKDROPS ZOOM: Three-quarter, the floor out of the frame", s1 and s1.sw < 480 and (s1.sy + s1.sh) / 270 < 0.79,
      s1 and ((s1.sy + s1.sh) / 270))
check("BACKDROPS ZOOM: centred across", s1 and math.abs(s1.sx + s1.sw / 2 - 240) < 0.5)
room:frameTo(1)
room.tray = true
local s2 = hung()
check("BACKDROPS ZOOM: Bust, 1.6 times, the top still near the top", s2 and math.abs(s2.sw - 300) < 0.5 and s2.sy < 20,
      s2 and (s2.sw .. " " .. s2.sy))
local swz = true
local nsw = 0
for i = 2, #W.subs do
    if W.subs[i].dw == 128 then
        nsw = nsw + 1
        if W.subs[i].sw ~= 256 or not W.subs[i].tex.path:find("_sw%.png$") then swz = false end
    end
end
check("BACKDROPS ZOOM: the tray's swatches whole, from their small smooth copies", swz and nsw == 17, nsw)
room.tray = false
room:frameTo(0)
-- a taller screen (16:10): the sides cropped, the height whole
W.subs = {}
ST._drawBackdrop(room, ST.BACKDROPS[2], 0, 0, 1920, 1200, 1)
local c = W.subs[1]
check("BACKDROPS: on 16:10 the sides cropped, the height whole", c and c.sy == 0 and c.sh == 270 and c.sx > 0 and math.abs(c.sw - 480 * (1920 / 1200) / (480 / 270)) < 1, c and (c.sx .. "," .. c.sw))
room:onJoypadDown(Joypad.YButton)
check("BACKDROPS: Y on the pad, the next", room.bd == 3 and room.roll ~= nil)
W.now = W.now + 1000
room:prerender()
check("BACKDROPS: remembered for the session", ST.backdrop == 3)

-- ---------------------------------------------------------------------------
-- LEAVE
-- ---------------------------------------------------------------------------
check("LEAVE: Escape is the studio's", room:isKeyConsumed(Keyboard.KEY_ESCAPE) == true)
room:onKeyPress(Keyboard.KEY_ESCAPE)
check("LEAVE: Escape leaves", not ST.isOpen() and not W.ui[room])
check("LEAVE: the speed as it was (2)", W.speed == 2, W.speed)
check("LEAVE: the paused box as it was", W.pausedBox == true)
W.speed = 0
ST.open(CHR)
check("BACKDROPS: the next visit opens on it", ST.room.bd == 3)
ST.close()
check("LEAVE: a game paused before stays paused", W.speed == 0, W.speed)
W.speed = 1

-- ---------------------------------------------------------------------------
-- CAMERA
-- ---------------------------------------------------------------------------
local win = { _playerObj = CHR }
local cam = ST.newCamButton(win)
check("CAMERA: hidden until the ID photo shows", cam.visible == false)
W.over = cam
W.client = true
cam:prerender()
check("CAMERA: in multiplayer it says why it can't", W.help == "UI_ZeD_Studio_OnlySP", W.help)
cam:onMouseUp(1, 1)
check("CAMERA: and doesn't open", not ST.isOpen())
W.client = false
cam:prerender()
check("CAMERA: in single player it names the studio", W.help == "UI_ZeD_Studio_Title", W.help)
cam:onMouseUp(1, 1)
check("CAMERA: a press opens the studio", ST.isOpen())
ST.close()

-- ---------------------------------------------------------------------------
-- WIRED
-- ---------------------------------------------------------------------------
local fh = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_CharacterWindow.lua", "rb"); local cw = fh:read("*a"); fh:close()
local addModel = cw:find("win:addChild(identityModel)", 1, true)
local addCam = cw:find("win:addChild(cam)", 1, true)
check("WIRED: the camera button added after the figure (over it)", addModel and addCam and addCam > addModel)
check("WIRED: placed in the photo's corner", cw:find("cam:setX(identityModel.x + identityModel.width - s - T.px(6))", 1, true) ~= nil)   -- (4 before punch 351: clear of the photo's frame)
check("WIRED: shown with the ID photo only", cw:find('local camOn = showAvatar and win._activeTab == "identity" or false', 1, true) ~= nil)

local fp = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_PausedLook.lua", "rb"); local pl = fp:read("*a"); fp:close()
check("WIRED: paused, the glass leaves the camera button bright", pl:find("local cx, cy, cw, ch = camRect(self)", 1, true) ~= nil)
check("WIRED: paused, a press on the camera button reaches it", pl:find("if cam.onMouseUp then cam:onMouseUp(x - cx, y - cy) end", 1, true) ~= nil)

print("studio_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
