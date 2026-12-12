-- ZeDUI/tools/qa/watch_card_sim.lua
-- (the director, Dec 6 2026, punch 297) A watch's item card shows its own face at the top, large, and its keys work
-- THAT watch: the alarm on or off (off stops a ringing found watch), the setting and its hour keys, the light.
--   FACE   any watch, worn or carried, gets the face (the plate drawn once, centred, whole art pixels, at most twice
--          the worn watch's size); anything else gets nothing and no keys
--   KEYS   the plate's keys become the card's press spots (screen rects), a "look" area is none, the setting's hour
--          keys only while the setting is open
--   PRESS  Alarm off stops the ring and is sent to the server; Set opens the card's own setting (the worn watch's
--          stays shut); the hour keys step the alarm; another watch on the card starts fresh
--   WIRE   the card draws the face first and the body under it; the pointer's release and the controller's A press
--          the key (read from ItemCardOrganism.lua and ItemCard.lua)
-- Runs the real ZeD_Watch.lua against stubs. Run from the repo root: lua51 ZeDUI/tools/qa/watch_card_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]watch_card_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local DIR = "42/media/lua/client/ZeD/"

-- ---------------------------------------------------------------------------
-- the game
-- ---------------------------------------------------------------------------
JoypadState = { players = {} }
local clock = 1000
function getTimestampMs() return clock end
function isClient() return false end
function require() end
function instanceof(o, cls) return type(o) == "table" and o.__class == cls end
function getSpecificPlayer() return { getModData = function() return {} end } end
function getCore() return { getOptionClock24Hour = function() return true end,
    getOptionTemperatureDisplayCelsius = function() return true end } end
UIManager = { getSpeedControls = function() return { getCurrentGameSpeed = function() return 1 end } end }
function getGameTime() return { getHour = function() return 14 end, getMinutes = function() return 30 end,
    getTimeOfDay = function() return 14.5 end, getDay = function() return 3 end, getMonth = function() return 6 end,
    getYear = function() return 1993 end } end
function getText(k) return k end
local noop = { Add = function() end, Remove = function() end }
Events = { OnPreUIDraw = noop, OnPostUIDraw = noop, OnGameStart = noop, OnTick = noop }
ISPanel = { derive = function(self, name) local t = {}; t.__index = t; return setmetatable(t, { __index = self }) end }
ZeD_Panel = ISPanel

local logged = {}
ZeD = {
    tr = function(k, a) return k .. (a and ("(" .. tostring(a) .. ")") or "") end,
    trDefaults = function() end,
    trPlain = function(k) return k end,
    uiSound = function() end,
    logOnce = function(k, e) logged[#logged + 1] = tostring(k) .. ": " .. tostring(e) end,
    Safe = { register = function() end, on = function() return false end },
    Settings = {},
    T = { px = function(n) return n end },
    Scale = { root = function() return 1 end },
}
-- the pixel canvas and the plate: the real ones are drawing code; here the draw is counted
ZeD.Px = { k = function(s) return math.max(1, math.floor(s + 0.5)) end,
    canvas = function(el, ox, oy, k) return { el = el, ox = ox, oy = oy, k = k } end,
    tex = function() return nil end }
local draws = {}
ZeD.Plate = { draw = function(cv, des, st) draws[#draws + 1] = { ox = cv.ox, oy = cv.oy, k = cv.k, des = des, setOpen = st.setOpen } end }
ZeD.PhysPx = { texdir = "", plates = {
    digital_black = { w = 124, h = 176, hits = {
        { id = "light", x = 0, y = 38, w = 14, h = 16 },
        { id = "face", x = 20, y = 49, w = 84, h = 38, kind = "look" },
        { id = "setdn", x = 20, y = 49, w = 42, h = 38, needs = "setOpen" },
        { id = "setup", x = 62, y = 49, w = 42, h = 38, needs = "setOpen" },
        { id = "alarm", x = 22, y = 103, w = 36, h = 9 },
        { id = "set", x = 66, y = 103, w = 36, h = 9 },
    } },
    classic_black = { w = 150, h = 176, hits = { { id = "crown", x = 140, y = 80, w = 10, h = 16 } } },
} }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. DIR .. "ZeD_Watch.lua")
local W = ZeD.Watch
check("the file loads with W.drawCard and W.cardPress", type(W.drawCard) == "function" and type(W.cardPress) == "function")

-- the card: a panel at (500, 300) on the screen
local card = { playerNum = 0 }
function card:getAbsoluteX() return 500 end
function card:getAbsoluteY() return 300 end

-- a found digital watch, ringing
local function watch(digital)
    local w = { __class = "AlarmClockClothing", on = true, hour = 6, ringing = true, synced = 0 }
    function w:getFullType() return "Base.WristWatch_Left_Digital" .. (digital and "Black" or "Classic") end
    function w:isDigital() return digital end
    function w:isAlarmSet() return self.on end
    function w:setAlarmSet(v) self.on = v; self.ringing = false end   -- (the game's: setAlarmSet stops the ring first)
    function w:getHour() return self.hour end
    function w:setHour(h) self.hour = h end
    function w:setMinute() end
    function w:isRinging() return self.ringing end
    function w:syncAlarmClock() self.synced = self.synced + 1 end
    return w
end

-- ===========================================================================
-- FACE
-- ===========================================================================
local plain = { __class = "Clothing" }
check("FACE: a shirt: nothing", W.drawCard(card, plain, 10, 20, 200) == 0 and card._watchRects == nil and #draws == 0)
local found = watch(true)
local h = W.drawCard(card, found, 10, 20, 200)
check("FACE: a watch at 200 px: drawn once", #draws == 1)
check("FACE: ... at one art pixel each (124 fits 200 once)", draws[1] and draws[1].k == 1, draws[1] and draws[1].k)
check("FACE: ... centred in the width", draws[1] and draws[1].ox == 10 + math.floor((200 - 124) / 2), draws[1] and draws[1].ox)
check("FACE: ... its height is the plate and a gap", h == 176 + 6, h)
draws = {}
W.drawCard(card, found, 10, 20, 400)
check("FACE: at 400 px: two art pixels each (twice the worn watch at 1080p, no more)", draws[1] and draws[1].k == 2, draws[1] and draws[1].k)
draws = {}
W.drawCard(card, found, 10, 20, 900)
check("FACE: at 900 px: still two (at most twice the worn watch)", draws[1] and draws[1].k == 2, draws[1] and draws[1].k)
draws = {}
local classic = watch(false)
check("FACE: a watch with hands gets its own plate", W.drawCard(card, classic, 0, 0, 200) == 176 + 6 and draws[1] and draws[1].des.w == 150)
draws = {}

-- ===========================================================================
-- KEYS
-- ===========================================================================
W.drawCard(card, found, 10, 20, 200)
local function ids()
    local t = {}
    for _, r in ipairs(card._watchRects or {}) do t[r.key] = r end
    return t
end
local r = ids()
check("KEYS: light, alarm and set are press spots", r.light and r.alarm and r.set)
check("KEYS: the face (a look area) is none", r.face == nil)
check("KEYS: the hour keys wait for the setting", r.setup == nil and r.setdn == nil)
local fx = 10 + math.floor((200 - 124) / 2)
check("KEYS: a spot is in screen pixels (the card's corner, the face's place, the key's)",
    r.alarm and r.alarm.x == 500 + fx + 22 and r.alarm.y == 300 + 20 + 103 and r.alarm.w == 36, r.alarm and (r.alarm.x .. "," .. r.alarm.y))
check("KEYS: each has the controller's stop id", r.alarm and r.alarm.id == "watch_alarm")
W.drawCard(card, found, 10, 20, 200, 0, 100)
r = ids()
check("KEYS: a key scrolled out of the body's view is no controller stop", r.alarm and r.alarm.inView == false and r.light and r.light.inView == true)

-- ===========================================================================
-- PRESS
-- ===========================================================================
local worn = setmetatable({ _setOpen = false }, { __index = ZeD_Watch })
W._instance = worn
W.cardPress(card, "alarm")
check("PRESS: Alarm on a ringing found watch: the alarm off", found.on == false)
check("PRESS: ... and the ring stops", found.ringing == false)
check("PRESS: ... sent to the server", found.synced == 1, found.synced)
W.cardPress(card, "set")
check("PRESS: Set opens the card's own setting", card._watchCard._setOpen == true)
check("PRESS: ... the worn watch's stays shut", worn._setOpen == false)
draws = {}
W.drawCard(card, found, 10, 20, 200)
r = ids()
check("PRESS: the setting open: the face draws it", draws[1] and draws[1].setOpen == true)
check("PRESS: ... and the hour keys are press spots", r.setup and r.setdn)
W.cardPress(card, "setup")
check("PRESS: the hour key up from off: the alarm on at 0", found.on == true and found.hour == 0, tostring(found.on) .. " " .. found.hour)
W.cardPress(card, "setup")
check("PRESS: ... and on: 1", found.hour == 1 and found.synced == 3, found.synced)
W.cardPress(card, "set")
check("PRESS: Set again shuts the setting", card._watchCard._setOpen == false)
clock = 5000
W.cardPress(card, "light")
check("PRESS: the light lights the card's watch for a moment", (card._watchCard._litUntil or 0) > clock)
local other = watch(true)
W.drawCard(card, other, 10, 20, 200)
check("PRESS: another watch on the card starts fresh (no setting, no light)",
    card._watchCard._item == other and card._watchCard._setOpen == false and card._watchCard._litUntil == 0)
W.drawCard(card, plain, 10, 20, 200)
check("PRESS: a shirt after a watch: no keys, the watch forgotten", card._watchRects == nil and card._watchCard == nil)
W.cardPress(card, "alarm")
check("PRESS: a press with no watch on the card does nothing", other.on == true)
check("nothing logged an error", #logged == 0, logged[1])

-- ===========================================================================
-- WIRE (read from the source)
-- ===========================================================================
local org = read(DIR .. "ItemCardOrganism.lua")
check("WIRE: the card draws the face first in its body", org:find("WT.drawCard(self, item, bodyX, bodyY - scrollOff, innerW,", 1, true) ~= nil)
check("WIRE: ... the clothing facts under it", org:find("bodyX, bodyY - scrollOff + faceH, innerW, compact, scrollOff,", 1, true) ~= nil)
check("WIRE: ... and its height counts in the scroll", org:find("contentH = (contentH or 0) + faceH", 1, true) ~= nil)
local ic = read(DIR .. "ItemCard.lua")
check("WIRE: a release on a key presses it", ic:find("if self._watchWasDown and not down and hit and ZeD.Watch and ZeD.Watch.cardPress then", 1, true) ~= nil)
check("WIRE: the controller's A presses it", ic:find("onActivate = function() if ZeD.Watch and ZeD.Watch.cardPress then ZeD.Watch.cardPress(card, key) end end,", 1, true) ~= nil)

print("watch_card_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
