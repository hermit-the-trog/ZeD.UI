-- ZeDUI/tools/qa/survival_hud_sim.lua  (1.2, Dec 11 2026): [B42] Survival HUD's needs stay off ZeD's moodles
-- (ZeD_Moodles.lua's M.leaveOut, ModSupport/SurvivalHUD.lua), no game running. The stubs are mod_moodles_sim.lua's;
-- a stand-in for the mod's needs panel (NeedsUI.instance) is written here.
--   NONE  the mod off: every lit moodle in ZeD's list
--   ON    its needs panel up: hunger, thirst, tiredness and the rest left out for player 1, kept for player 2
--   OFF   its panel hidden: back; a mod's error is said once and counts nothing
-- Run from the repo root:  lua51 ZeDUI/tools/qa/survival_hud_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]survival_hud_sim%.lua$", "")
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


local ACTIVE = { "ZeD_UI" }
getActivatedMods = function() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
local function keys(pn)
    local t = {}
    for _, m in ipairs(M.getLayer(pn)._list or {}) do t[m.key] = true end
    return t
end

-- NONE
fire("OnGameStart")
M.install(0); M.install(1)
LV[0] = { HUNGRY = 2, THIRST = 1, PANIC = 1 }
LV[1] = { HUNGRY = 2 }
frame(); frame()
local k = keys(0)
check("NONE hunger, thirst and panic in ZeD's list", k.HUNGRY and k.THIRST and k.PANIC)

-- ON
ACTIVE = { "ZeD_UI", "SurvivalHUD" }
NeedsUI = { instance = { vis = true, isVisible = function(s) return s.vis end } }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "ModSupport/SurvivalHUD.lua")
frame(); frame()
k = keys(0)
check("ON hunger and thirst left to the mod's icons", not k.HUNGRY and not k.THIRST, tostring(k.HUNGRY))
check("ON panic, not the mod's, stays", k.PANIC == true)
check("ON player 2 keeps every moodle (the icons are player 1's)", keys(1).HUNGRY == true)

-- OFF
NeedsUI.instance.vis = false
frame(); frame()
check("OFF its panel hidden: hunger back", keys(0).HUNGRY == true)
local n0 = #printed
M.leaveOut({ id = "Broken", keys = { PANIC = true }, on = function() error("boom") end })
frame(); frame(); frame(); frame()
local said = 0
for i = n0 + 1, #printed do if printed[i]:find("Moodles left out: Broken", 1, true) then said = said + 1 end end
check("OFF a mod's error is said once", said == 1, said)
check("OFF ... and its moodle stays", keys(0).PANIC == true)

print = realPrint
print(string.format("survival_hud_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
