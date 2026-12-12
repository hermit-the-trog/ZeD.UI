-- ZeDUI/tools/qa/moodle_frameworks_sim.lua  (1.2, Dec 10 2026): Moodle Framework's and Moodles in Lua's moodles in
-- ZeD's moodles, checked without the game running. The REAL ZeD_Moodles.lua and ZeD_MoodleFrameworks.lua on Lua 5.1
-- stubs, with a small stand-in for each framework written here:
--   NONE    neither mod on: no source, no look, the game's column as it was
--   LIST    a framework moodle that is lit joins ZeD's list after the game's, with its picture, words and level; one
--           not lit, suspended or hidden does not
--   PLACE   in the column, the left column, the row and wrapped columns it is drawn in ZeD's slot; its own element
--           draws nothing and waits off the screen
--   LOOK1   its own plate, its plate and outline options, its chevrons, its wiggle, the moodle size
--   SEATS   player 2's moodles are in player 2's stack
--   BACK    safe mode, and a mod that draws the moodles itself: the framework draws its own again
--   BREAK   a moodle whose mod fails three times is left to its mod, the others stay; said once
--   MIL     Moodles in Lua: the game's column goes out of sight, ZeD draws its plate and icon in every place, its own
--           column draws nothing; a level or option change changes them; an icon it has none for is the game's;
--           stopped, hidden or quieted by another mod, the game's column is back; safe mode: the mod draws
--   COST    a steady frame asks the mods nothing more than ten times a second
-- What it can't show: how it looks, and the real mods (see FEATURE_MAP for QA).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/moodle_frameworks_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]moodle_frameworks_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local realPrint = print
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        realPrint("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local printed = {}
print = function(s) printed[#printed + 1] = tostring(s) end
local function noop() end

-- the game, as stubs
require = noop
local clock = 0
getTimestampMs = function() return clock end
local HOOKS = {}
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(f) HOOKS[k] = HOOKS[k] or {}; HOOKS[k][#HOOKS[k] + 1] = f end, Remove = noop }
    rawset(t, k, e)
    return e
end })
local function fire(k, ...) for _, f in ipairs(HOOKS[k] or {}) do f(...) end end
local NAMES = { "HUNGRY", "TIRED", "THIRST", "PANIC", "WET", "FOOD_EATEN" }
MoodleType = {}
for i, n in ipairs(NAMES) do
    MoodleType[n] = { name = n, hashCode = function() return i end, getTranslationName = function() return (n:sub(1, 1) .. n:sub(2):lower()) end }
end
local LV = { [0] = {}, [1] = {} }
local function col(r, g, b) return { getR = function() return r end, getG = function() return g end, getB = function() return b end } end
local GOOD, BAD = col(0, 1, 0), col(1, 0, 0)
local CORE = { getOptionMoodleSize = function() return 1 end, getGoodHighlitedColor = function() return GOOD end,
    getBadHighlitedColor = function() return BAD end, getOptionFontSizeReal = function() return 1 end }
getCore = function() return CORE end
local players = {}
for pn = 0, 1 do
    local md = { getMoodleLevel = function(_, t) return LV[pn][t.name] or 0 end, getGoodBadNeutral = function() return 2 end,
        getMoodleDisplayString = function(_, t) return t.name end, getMoodleDescriptionString = function() return "" end }
    players[pn] = { getMoodles = function() return md end, getPlayerNum = function() return pn end }
end
getSpecificPlayer = function(pn) return players[pn] end
local MUI = {}
for pn = 0, 1 do
    local m = { x = 1900, y = 120 }
    function m:getX() return self.x end
    function m:getY() return self.y end
    function m:setX(v) self.x = v end
    function m:setY(v) self.y = v end
    function m:getWidth() return 32 end
    function m:isVisible() return true end
    MUI[pn] = m
end
UIManager = { getMoodleUI = function(pn) return MUI[pn] end, getMillisSinceLastRender = function() return 16 end }
getPlayerScreenTop = function(pn) return pn == 0 and 0 or 600 end
getPlayerScreenLeft = function() return 0 end
getPlayerScreenWidth = function() return 1920 end
getPlayerScreenHeight = function() return 600 end
ISUIHandler = { allUIVisible = true }
local TEXW, TEXH = {}, {}
local texOf = {}
getTexture = function(path)
    if path:find("none", 1, true) then return nil end
    local t = texOf[path]
    if not t then
        t = { path = path, getWidth = function() return TEXW[path] or 32 end, getHeight = function() return TEXH[path] or 32 end }
        texOf[path] = t
    end
    return t
end
local DRAWN = {}
local B = {}
B.__index = B
for k, f in pairs({ getX = "x", getY = "y", getWidth = "width", getHeight = "height", getAbsoluteX = "x", getAbsoluteY = "y" }) do
    B[k] = function(self) return self[f] end
end
for k, f in pairs({ setX = "x", setY = "y", setWidth = "width", setHeight = "height" }) do
    B[k] = function(self, v) self[f] = v end
end
function B:initialise() end
function B:addToUIManager() self.onList = true end
function B:removeFromUIManager() self.onList = false end
function B:setVisible(v) self.vis = v end
function B:isVisible() return self.vis ~= false end
function B:isMouseOver() return false end
function B:getMouseX() return -1 end
function B:getMouseY() return -1 end
function B:drawTexture(t, x, y, a, r, g, b) DRAWN[#DRAWN + 1] = { el = self, t = t.path, x = self.x + x, y = self.y + y, r = r, g = g, b = b } end
function B:drawTextureScaled(t, x, y, w, h, a, r, g, b)
    DRAWN[#DRAWN + 1] = { el = self, t = t.path, x = self.x + x, y = self.y + y, w = w, h = h, a = a, r = r, g = g, b = b }
end
ZeD_Panel = { derive = function() return setmetatable({}, { __index = B }) end,
    new = function(_, x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h }, B) end }
local SAFE, SAFE_FNS, PLACE, HUDY = false, nil, 1, 500
ZeD = {
    T = { px = function(v) return v end }, logOnce = function(w, e) realPrint("logOnce " .. tostring(w) .. " " .. tostring(e)) end,
    Safe = { on = function() return SAFE end, register = function(_, t) SAFE_FNS = t end },
    Settings = { moodlePlaceOption = { getValue = function() return PLACE end }, moodleNoticesOn = function() return false end },
    Belt = { getHUD = function() return { _drawn = true, getIsVisible = function() return HUDY ~= nil end, getY = function() return HUDY end } end },
}

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "ZeD_Moodles.lua")
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "ZeD_MoodleFrameworks.lua")
local M, F = ZeD.Moodles, ZeD.MoodleFrameworks

local function frame(ms)
    clock = clock + (ms or 200)
    DRAWN = {}
    fire("OnPreUIDraw")
    for _, pn in ipairs({ 0, 1 }) do
        local L = M.getLayer(pn)
        if L and L.vis ~= false then L:prerender() end
    end
end
local function drawnOf(path, el)
    local out = {}
    for _, d in ipairs(DRAWN) do if d.t == path and (not el or d.el == el) then out[#out + 1] = d end end
    return out
end
local function slot(pn, key)
    local L = M.getLayer(pn)
    for i, m in ipairs(L._list or {}) do
        if m.key == key then local x, y = L:_slotXY(i); return L:getX() + x, L:getY() + y, i end
    end
end

-- NONE
fire("OnGameStart")
LV[0].HUNGRY = 2
frame()
check("NONE the list is the game's", #M.getLayer(0)._list == 1)
check("NONE the game's column is on the screen", MUI[0].y > -100, MUI[0].y)
check("NONE nothing drawn by ZeD", #DRAWN == 0, #DRAWN)
check("NONE nothing said", #printed > 0 and not table.concat(printed, "|"):find("frameworks", 1, true))

-- a stand-in for Moodle Framework
local own = {}     -- what its elements drew themselves
MF = { MoodlesStorage = {}, opts = { bg = true, ring = true, tint = true } }
function MF.hasBackground() return MF.opts.bg end
function MF.hasBorder() return MF.opts.ring end
function MF.hasBGColor() return MF.opts.tint end
MF.ISMoodle = setmetatable({}, { __index = B })
MF.ISMoodle.__index = MF.ISMoodle
function MF.ISMoodle:render() own[self.name] = (own[self.name] or 0) + 1; if self.x ~= 1878 then self:setX(1878) end end
function MF.ISMoodle:getGoodBadNeutral() return self.gbn end
function MF.ISMoodle:getLevel() return self.level end
function MF.ISMoodle:getPicture(g, l) return getTexture(self.name .. g .. l) end
function MF.ISMoodle:getTitle(g, l) return self.name .. " title " .. g .. l end
function MF.ISMoodle:getDescription(g, l) return self.name .. " line " .. g .. l end
function MF.ISMoodle:updateTextures(size) self.sized = size end
local function moodle(pn, name, gbn, level)
    local o = setmetatable({ name = name, playerNum = pn, gbn = gbn, level = level, x = 1878, y = 162, width = 32, height = 32,
        bkg = { {}, {} }, chevronCount = 0, MoodleOscilationLevel = 0, addedToUIManager = gbn ~= 0 }, MF.ISMoodle)
    MF.MoodlesStorage[pn] = MF.MoodlesStorage[pn] or {}
    MF.MoodlesStorage[pn][name] = o
    return o
end
local zen, alco = moodle(0, "Zen", 1, 2), moodle(0, "Alco", 2, 3)
local off, gone, hid = moodle(0, "Off", 0, 0), moodle(0, "Gone", 2, 1), moodle(0, "Hid", 2, 1)
gone.disable = true
hid.vis = false
local function ownFrame()     -- the UI drawing the framework's elements
    own = {}
    for _, pm in pairs(MF.MoodlesStorage) do
        for _, o in pairs(pm) do if o.addedToUIManager and o.vis ~= false then o:render() end end
    end
end
fire("OnGameStart")
M.install(0)

-- LIST
frame(); ownFrame()
local L = M.getLayer(0)
local keys = {}
for i, m in ipairs(L._list) do keys[i] = m.key end
check("LIST after the game's, by name, only the lit ones", table.concat(keys, ",") == "HUNGRY,MF:Alco,MF:Zen", table.concat(keys, ","))
check("LIST its words and level", L._list[2].name == "Alco title 23" and L._list[2].desc == "Alco line 23" and L._list[2].level == 3 and L._list[2].gbn == 2)
check("LIST its words change with it", (function() alco.level = 1; frame(); local m = M.getLayer(0)._list[2]; alco.level = 3; return m.name == "Alco title 21" end)())

-- PLACE
for place, pname in ipairs({ "right", "left", "bottom" }) do
    PLACE = place
    frame(); frame(); ownFrame()
    local x, y, i = slot(0, "MF:Zen")
    local d = drawnOf("Zen12")
    check("PLACE " .. pname .. ": one picture, in ZeD's slot", #d == 1 and d[1].x == x and d[1].y == y and d[1].w == 32, #d .. " at " .. tostring(d[1] and d[1].x) .. " not " .. tostring(x))
    check("PLACE " .. pname .. ": third in line", i == 3, i)
    check("PLACE " .. pname .. ": its own element draws nothing", own.Zen == nil and own.Alco == nil)
    check("PLACE " .. pname .. ": and waits off the screen", zen.x < -4000, zen.x)
end
PLACE, HUDY = 1, 190
for _, n in ipairs({ "TIRED", "THIRST", "PANIC", "WET" }) do LV[0][n] = 1 end
MUI[0].y = 120
frame(); frame()
check("PLACE columns: wrapped", (M.getLayer(0)._cols or 1) > 1, M.getLayer(0)._cols)
do
    local x, y = slot(0, "MF:Zen")
    local d = drawnOf("Zen12")
    check("PLACE columns: in its column", #d == 1 and d[1].x == x and d[1].y == y)
end
for _, n in ipairs({ "TIRED", "THIRST", "PANIC", "WET" }) do LV[0][n] = nil end
HUDY = 500
frame(); frame()

-- LOOK1
check("LOOK1 the framework's plate, tinted", #drawnOf("media/ui/Moodles/32/_Moodles_BGsolid.png") == 2)
check("LOOK1 and outline", #drawnOf("media/ui/Moodles/32/_Moodles_BGoutline.png") == 2)
TEXW["plateA"], TEXH["plateA"] = 64, 128
alco.bkg[2][3] = getTexture("plateA")
frame()
local pl = drawnOf("plateA")
check("LOOK1 its own plate in place of it, tall", #pl == 1 and pl[1].w == 32 and pl[1].h == 64 and pl[1].r > 0.5, #pl)
check("LOOK1 only the other's plate is the framework's", #drawnOf("media/ui/Moodles/32/_Moodles_BGsolid.png") == 1)
MF.opts.tint = false
frame()
check("LOOK1 the tint off: the plate in its own colors", drawnOf("plateA")[1].g == 1)
MF.opts.bg, MF.opts.ring = false, false
frame()
check("LOOK1 plate and outline off", #drawnOf("plateA") == 0 and #drawnOf("media/ui/Moodles/32/_Moodles_BGsolid.png") == 0
    and #drawnOf("media/ui/Moodles/32/_Moodles_BGoutline.png") == 0)
MF.opts.bg, MF.opts.ring, MF.opts.tint = true, true, true
alco.bkg[2][3] = nil
zen.chevronCount, zen.chevronIsUp, zen.chevronUp, zen.chevronUpBorder = 2, true, getTexture("chevUp"), getTexture("chevUpB")
frame()
check("LOOK1 two chevrons", #drawnOf("chevUp") == 2 and #drawnOf("chevUpB") == 2)
zen.chevronCount = 0
frame()
check("LOOK1 no chevrons again", #drawnOf("chevUp") == 0)
zen.MoodleOscilationLevel = 1
frame()
check("LOOK1 a wiggle asked for", zen.MoodleOscilationLevel == 0 and (M.getLayer(0)._wig["MF:Zen"] or {}).osc > 0.5)
for _ = 1, 400 do frame(16) end
check("LOOK1 the wiggle wears off", M.getLayer(0)._wig["MF:Zen"].osc == 0, M.getLayer(0)._wig["MF:Zen"].osc)
zen.width = 48
frame()
check("LOOK1 sized as ZeD's", zen.width == 32 and zen.sized == 32, zen.width)

-- SEATS
M.install(1)
local calm = moodle(1, "Calm", 1, 1)
frame(); frame(); ownFrame()
check("SEATS player 2's is player 2's", slot(1, "MF:Calm") ~= nil and slot(0, "MF:Calm") == nil and slot(1, "MF:Zen") == nil)
local cd = drawnOf("Calm11")
check("SEATS drawn on player 2's half", #cd == 1 and cd[1].y >= 600, cd[1] and cd[1].y)
check("SEATS its own draws nothing", own.Calm == nil)

-- BACK
SAFE = true
SAFE_FNS.leave()
ownFrame()
check("BACK safe mode: the framework draws its own", own.Zen == 1 and own.Alco == 1 and zen.x == 1878)
check("BACK safe mode: the game's column is at its own spot", MUI[0].y == 120)
SAFE = false
SAFE_FNS.enter()
frame(); ownFrame()
check("BACK out of safe mode: ZeD's again", own.Zen == nil and #drawnOf("Zen12") == 1)
M.setStandIn({ id = "other", drawing = function() return true end })
frame(); ownFrame()
check("BACK a mod draws the moodles: the framework draws its own", own.Zen == 1 and #drawnOf("Zen12") == 0)
M.setStandIn(nil)
frame(); ownFrame()

-- BREAK
local bad = moodle(0, "Bad", 2, 2)
bad.getPicture = function() error("their bug") end
printed = {}
for _ = 1, 10 do frame() end
ownFrame()
check("BREAK the others stay", slot(0, "MF:Zen") ~= nil and #drawnOf("Zen12") == 1)
check("BREAK it is left to its mod", own.Bad == 1 and own.Zen == nil)
local n = 0
for _, s in ipairs(printed) do if s:find("Moodle Framework Bad", 1, true) then n = n + 1 end end
check("BREAK said once", n == 1, n)
MF.MoodlesStorage[0].Bad = nil

-- MIL: a stand-in for Moodles in Lua
local milDrew, asked = 0, 0
ISMoodlesInLua = setmetatable({}, { __index = B })
ISMoodlesInLua.__index = ISMoodlesInLua
function ISMoodlesInLua:render() milDrew = milDrew + 1 end
function ISMoodlesInLua:getBorderTexturePath(g, l) asked = asked + 1; return (self.currentMoodleBorderSet or "Def") .. "Plate" .. g .. l end
function ISMoodlesInLua:getIconTexturePath(nm) return (nm == "Thirst" and "none" or "Icon") .. nm end
function ISMoodlesInLua:getTexture(p) return getTexture(p) end
ISMoodlesInLuaHandle = setmetatable({ active = true, x = 0, y = 0, options = { iconOffsetX = -8, moodleAlpha = 0.5, moodleOffsetX = -10 } }, ISMoodlesInLua)
TEXW["DefPlate22"], TEXH["DefPlate22"] = 160, 128
fire("OnGameStart")
M.install(0)
for place, pname in ipairs({ "right", "left", "bottom" }) do
    PLACE = place
    frame(); frame()
    milDrew = 0
    ISMoodlesInLuaHandle:render()
    local x, y = slot(0, "HUNGRY")
    local p, i = drawnOf("DefPlate22"), drawnOf("IconHungry")
    check("MIL " .. pname .. ": its plate in ZeD's slot, wider as drawn", #p == 1 and p[1].x == x and p[1].y == y and p[1].w == 40 and p[1].h == 32 and p[1].a == 0.5, #p)
    check("MIL " .. pname .. ": its icon, moved as its pack says", #i == 1 and i[1].x == x - 2 and i[1].w == 32, #i)
    check("MIL " .. pname .. ": its own column draws nothing", milDrew == 0)
    check("MIL " .. pname .. ": the game's column is out of sight", MUI[0].y < -4000, MUI[0].y)
    check("MIL " .. pname .. ": the framework's moodles follow", #drawnOf("Zen12") == 1)
end
PLACE = 1
LV[0].HUNGRY = 4
frame(); frame()
check("MIL a level change: that level's plate", #drawnOf("DefPlate24") == 1 and #drawnOf("DefPlate22") == 0)
ISMoodlesInLuaHandle.currentMoodleBorderSet = "Neon"
frame()
check("MIL another pack picked", #drawnOf("NeonPlate24") == 1)
LV[0].THIRST = 1
frame(); frame()
check("MIL no icon of its own: the game's", #drawnOf("media/ui/Moodles/32/Status_Thirst.png") == 1 and #drawnOf("NeonPlate21") == 0)
LV[0].THIRST = nil
frame()
asked = 0
for _ = 1, 50 do frame(16) end
check("COST a steady frame asks the mod nothing", asked == 0, asked)
SAFE = true
SAFE_FNS.leave()
milDrew = 0
ISMoodlesInLuaHandle:render()
check("MIL safe mode: it draws its own", milDrew == 1)
check("MIL safe mode: the game's column stays out of sight", MUI[0].y < -4000, MUI[0].y)
SAFE = false
SAFE_FNS.enter()
rawset(ISMoodlesInLuaHandle, "render", noop)
frame(); frame()
check("MIL quieted by another mod: the game's column is back", MUI[0].y > -100 and #drawnOf("NeonPlate24") == 0, MUI[0].y)
rawset(ISMoodlesInLuaHandle, "render", nil)
ISMoodlesInLuaHandle.active = false
frame(); frame()
check("MIL stopped: the game's column is back", MUI[0].y > -100)
ISMoodlesInLuaHandle.active = true
ISMoodlesInLua.getBorderTexturePath = function() error("their bug") end
ISMoodlesInLuaHandle.currentMoodleBorderSet = "Broken"
LV[0].HUNGRY, LV[0].TIRED, LV[0].PANIC = 1, 1, 1
for _ = 1, 4 do frame() end
check("MIL its error: the game's column is back", MUI[0].y > -100, MUI[0].y)

realPrint("moodle_frameworks_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
