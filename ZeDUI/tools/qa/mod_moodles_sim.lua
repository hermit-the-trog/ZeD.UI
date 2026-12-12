-- ZeDUI/tools/qa/mod_moodles_sim.lua  (1.2, Dec 10 2026): the mods that draw moodles with code of their own, in ZeD's
-- moodles, checked without the game running. The REAL ZeD_Moodles.lua, ZeD_MoodleFrameworks.lua and ZeD_ModMoodles.lua
-- on Lua 5.1 stubs, with a small stand-in for each mod written here:
--   NONE    none of them on: no look at the screen's elements, the game's column as it was
--   DOGS    Companion Dogs' icons join ZeD's list after the game's, in every place, with their picture, plate color and
--           words; its own element draws nothing and has no size; none lit: none
--   PSYCHO  The Psychopath Trait's icon while its frenzy runs, its step by the streak; its option off: none
--   PLAIN   Plain Moodles Redone: ZeD draws its plate, icon and bar in every place, its own drawing waits; its option
--           off: the game's column, and its drawing runs
--   HIDE    CH Status HUD's hide choice, and DayZ Health HUD's: no moodles, the game's column out of sight; off again, back
--   BACK    safe mode: each draws its own
--   BREAK   a mod that fails three times is left to itself, said once, the others stay
-- What it can't show: how it looks, and the real mods (see FEATURE_MAP for QA).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mod_moodles_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mod_moodles_sim%.lua$", "")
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
local MODS = {}
require = function(n) return MODS[n] end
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
local had = io.open(Z .. "ZeD_ModMoodles.lua")
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
if had then had:close(); dofile(Z .. "ZeD_ModMoodles.lua") end
local M = ZeD.Moodles
getText = function(k, a) return a and (k .. " " .. a) or k end

-- the screen's elements
local ELS, looked = {}, 0
UIManager.getUI = function()
    looked = looked + 1
    return { size = function() return #ELS end, get = function(_, i) return { getTable = function() return ELS[i + 1].el end } end }
end
Events.drawElements.Add(function()
    for _, e in ipairs(ELS) do
        if e.el then
            if e.el.prerender then e.el:prerender() end
            e.el:render()
        end
    end
end)
local function add(el) ELS[#ELS + 1] = { el = el } end

local function frame(ms)
    clock = clock + (ms or 200)
    DRAWN = {}
    fire("OnPreUIDraw")
    fire("drawElements")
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
for _ = 1, 5 do frame(3000) end
check("NONE the game's column is on the screen", MUI[0].y > -100, MUI[0].y)
check("NONE nothing drawn by ZeD, no element looked at", #DRAWN == 0 and looked == 0, #DRAWN)

-- DOGS
local drew = {}
CompanionDogs = { speciesTextFromKey = function(breed, key) return key .. "/" .. tostring(breed) end }
local dogItems = {}
local Dogs = setmetatable({ Type = "ISCDMoodleStack" }, { __index = B })
Dogs.__index = Dogs
function Dogs:prerender() self.draw = #dogItems > 0; self.items = dogItems; if self.draw then self:setWidth(32); self:setHeight(32) end end
function Dogs:render() if self.draw then drew.dogs = (drew.dogs or 0) + 1 end end
add(setmetatable({ playerNum = 0, width = 32, height = 32, x = 0, y = 0 }, Dogs))
add(nil)
fire("OnGameStart")
M.install(0)
frame(); frame()
check("DOGS none lit: none", #M.getLayer(0)._list == 1)
dogItems = {
    { def = { id = "sick", nameKey = "Sick", descKey = "Sick_desc", icon = "baked", fg = "sickFG", tintR = 0.5, tintG = 0.6, tintB = 0.3 }, level = 1, breed = "husky" },
    { def = { id = "grief", nameKey = "Grief", descKey = "Grief_desc", icon = "griefBaked", descText = function() return "Line one<br>line two" end }, level = 1 },
}
for place, pname in ipairs({ "right", "left", "bottom" }) do
    PLACE = place
    frame(); frame(); frame()
    drew = {}
    frame()
    local x, y, i = slot(0, "CD:0:sick")
    local d = drawnOf("media/textures/sickFG_32.png")
    check("DOGS " .. pname .. ": one picture, in ZeD's slot after the game's", #d == 1 and d[1].x == x and d[1].y == y and i == 2, #d)
    check("DOGS " .. pname .. ": its own draws nothing and has no size", drew.dogs == nil and ELS[1].el.width == 0)
end
PLACE = 1
frame()
local L = M.getLayer(0)
check("DOGS its words", L._list[2].name == "Sick" and L._list[2].desc == "Sick_desc/husky" and L._list[3].desc == "Line one line two", L._list[3] and L._list[3].desc)
local plates = drawnOf("media/ui/Moodles/32/_Moodles_BGsolid.png")
check("DOGS one plate, in its color", #plates == 1 and plates[1].r == 0.5 and plates[1].g == 0.6 and plates[1].b == 0.3, #plates)
check("DOGS a picture with its plate in it gets no other", #drawnOf("media/textures/griefBaked_32.png") == 1 and #drawnOf("media/ui/Moodles/32/_Moodles_BGoutline.png") == 1)
local seen0 = looked
for _ = 1, 100 do frame(16) end
check("DOGS the screen is looked at every two seconds", looked - seen0 <= 1, looked - seen0)

-- PSYCHO
local on, streak, opt = false, 0, true
MODS["Utils/PK42SharedUtils"] = { IsFrenzyActive = function() return on end, GetStreak = function() return streak end }
PK42Options = { isMoodleEnabled = function() return opt end }
local Psy = setmetatable({ Type = "PK42FrenzyMoodleUI" }, { __index = B })
Psy.__index = Psy
function Psy:render() drew.psy = (drew.psy or 0) + 1; self:setWidth(32) end
local psy = setmetatable({ playerNum = 0, width = 1, height = 1, x = 0, y = 0, tex = { [32] = {} } }, Psy)
for l = 1, 4 do psy.tex[32][l] = getTexture("psy" .. l) end
ELS[2] = { el = psy }
frame(3000)
check("PSYCHO no frenzy: none", slot(0, "PK42:0") == nil)
on, streak = true, 45
frame(); drew = {}; frame()
check("PSYCHO its picture by the streak", #drawnOf("psy3") == 1, #drawnOf("psy3"))
check("PSYCHO its words", (function() local _, _, i = slot(0, "PK42:0"); return i and M.getLayer(0)._list[i].name == "Moodles_pk42_adrenalinefrenzy_lvl3" end)())
check("PSYCHO its own draws nothing", drew.psy == nil)
opt = false
frame()
check("PSYCHO its option off: none", slot(0, "PK42:0") == nil)
opt = true

-- BACK
SAFE = true
SAFE_FNS.leave()
drew = {}
fire("drawElements")
check("BACK safe mode: they draw their own", drew.dogs == 1 and drew.psy == 1)
SAFE = false
SAFE_FNS.enter()
frame()

-- BREAK
printed = {}
PK42Options.isMoodleEnabled = function() error("their bug") end
for _ = 1, 8 do frame() end
drew = {}
frame()
check("BREAK left to itself, the dogs stay", drew.psy == 1 and drew.dogs == nil and slot(0, "CD:0:sick") ~= nil)
local said = 0
for _, s in ipairs(printed) do if s:find("their bug", 1, true) then said = said + 1 end end
check("BREAK said once", said == 1, said)
dogItems = {}

-- HIDE
CHStatusHUD = { config = { hideMoodles = false }, instance = {} }
fire("OnGameStart")
M.install(0)
frame(); frame()
check("HIDE off: the game's column is there", MUI[0].y > -100, MUI[0].y)
CHStatusHUD.config.hideMoodles = true
frame()
check("HIDE on: out of sight, no moodle of ZeD's", MUI[0].y < -4000 and M.rect(0) == nil)
PLACE = 3
frame(); frame()
check("HIDE on, in the row: nothing drawn", #DRAWN == 0, #DRAWN)
PLACE = 1
CHStatusHUD.config.hideMoodles = false
frame(); frame()
check("HIDE off again: back", MUI[0].y > -100 and M.rect(0) ~= nil)
CHStatusHUD = nil
DayZHealthHUD = { Config = { ModEnabled = true, HideMoodles = true } }
fire("OnGameStart")
frame(); frame()
check("HIDE the DayZ one's: out of sight", MUI[0].y < -4000 and M.rect(0) == nil)
DayZHealthHUD.Config.HideMoodles = false
frame(); frame()
check("HIDE the DayZ one's off: back", MUI[0].y > -100 and M.rect(0) ~= nil)
DayZHealthHUD = nil
CHStatusHUD = { config = { hideMoodles = false }, instance = {} }

-- PLAIN
local own, plainDrew, barsBeside = true, 0, true
PlainMoodlesLevels = {
    opt = function(id, default) if id == "ownStack" then return own end return default end,
    canOwnRender = function() return true end, pickSet = function(px) return px end,
    getUiTexture = function(set, name) return getTexture("pm/" .. set .. "/" .. name) end,
    getPlateColour = function(gbn, level) return 0.1 * level, 0.2, 0.3 end, barsMode = function() return 3 end,
    getBarsLayout = function(set, size, good, level) if barsBeside then return getTexture("strip" .. level), 4, 1 end return nil, 0, 0 end,
    getBarsTexture = function(set, good, level) return getTexture("bars" .. level) end,
    claimMoodleRenderer = function() end,
    render = function() plainDrew = plainDrew + 1 end,
}
fire("OnGameStart")
M.install(0)
for place, pname in ipairs({ "right", "left", "bottom" }) do
    PLACE = place
    frame(); frame()
    plainDrew = 0
    PlainMoodlesLevels.render()
    local x, y = slot(0, "HUNGRY")
    local p, i, s = drawnOf("pm/32/_Moodles_BGsolidWhite"), drawnOf("pm/32/Status_Hunger"), drawnOf("strip2")
    check("PLAIN " .. pname .. ": its plate in its color, in ZeD's slot", #p == 1 and p[1].x == x and p[1].y == y and p[1].r == 0.2, #p)
    check("PLAIN " .. pname .. ": its icon and its bar beside it", #i == 1 and #s == 1 and s[1].x == x + 31 and s[1].w == 4, #s)
    check("PLAIN " .. pname .. ": once: its own waits, the game's is out of sight", plainDrew == 0 and MUI[0].y < -4000)
end
PLACE, barsBeside = 1, false
frame()
check("PLAIN bars on the plate", #drawnOf("bars2") == 1 and #drawnOf("strip2") == 0)
own = false
frame(); frame()
PlainMoodlesLevels.render()
check("PLAIN its option off: the game's column, its own runs", MUI[0].y > -100 and plainDrew == 1 and #drawnOf("pm/32/Status_Hunger") == 0)
own = true
frame()
SAFE = true
SAFE_FNS.leave()
plainDrew = 0
PlainMoodlesLevels.render()
check("BACK safe mode: Plain Moodles draws its own", plainDrew == 1)
SAFE = false
SAFE_FNS.enter()
PlainMoodlesLevels.barsMode = function() error("their other bug") end
printed = {}
for _ = 1, 6 do frame() end
check("BREAK Plain Moodles is left to itself", MUI[0].y > -100 and ZeD.ModMoodles.fails["Plain Moodles Redone"] == 3, MUI[0].y)
plainDrew = 0
PlainMoodlesLevels.render()
check("BREAK and draws its own", plainDrew == 1)

realPrint("mod_moodles_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
