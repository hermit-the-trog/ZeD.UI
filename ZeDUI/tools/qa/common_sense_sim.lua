-- ZeDUI/tools/qa/common_sense_sim.lua  (1.2, Dec 10 2026): ModSupport/CommonSense.lua with no game running, with the
-- real ammo check (ZeD_Belt.lua) and column check (Overrides/Belt.lua), on stubs.
--   NONE   the mod off: nothing touched, the ammo tab by ZeD's own setting
--   TAB    its gun stats on: the belt's ammo tab is on for a gun; its option off: ZeD's own setting
--   COLUMN its picture and count draw nothing and do not keep the empty panel up; any other child does
--   BACK   safe mode: both draw again
--   VB     the rework (VB_CommonSense): its own panel stays hidden, the ammo tab is on; safe mode: its update runs
-- Run from the repo root:  lua51 ZeDUI/tools/qa/common_sense_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]common_sense_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local realPrint = print
print = function() end
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        realPrint("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

-- a function's own text out of a real file, from its first line to the first line that is only "end"
local function slice(file, from)
    local f = assert(io.open(Z .. file, "rb"))
    local s = string.gsub(f:read("*a"), "\r", "")
    f:close()
    local a = assert(string.find(s, from, 1, true), from)
    local _, b = assert(string.find(s, "\nend\n", a, true))
    return string.sub(s, a, b)
end

require = function() end
local SAFE, MODS, SETTING = false, {}, false
getActivatedMods = function() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
getTimestampMs = function() return 0 end
instanceof = function(o, c) return type(o) == "table" and o.cls == c end

local El = {}
El.__index = El
function El:getX() return self.x end
function El:getIsVisible() return true end
function El:prerender() self.drew = true end
function El:render() self.drew = true end
local function el(Type, x) return setmetatable({ Type = Type, x = x }, El) end

local column, hud, foreign, AMMO
local function start(stats)
    SandboxVars = { CommonSense = { GunStats = stats } }
    ZeD = { Safe = { on = function() return SAFE end }, Belt = { ammo = function() return "rounds" end },
        Settings = { ammoBoxOn = function() return SETTING end } }
    ISEquippedItem = { addChild = function(self, c) self.children[#self.children + 1] = c end }
    AMMO = ISEquippedItem.addChild
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    dofile(Z .. "ModSupport/CommonSense.lua")
    ZeD_BeltHUD = {}
    assert(loadstring("local B, AMMO_MS = ZeD.Belt, 250\n" .. slice("ZeD_Belt.lua", "function ZeD_BeltHUD:_ammoState(p)")))()
    hud = setmetatable({}, { __index = ZeD_BeltHUD })
    foreign = assert(loadstring('local COLUMN_OWN = { "mainHand" }\n' .. slice("Overrides/Belt.lua", "local function columnForeignVisible(panel)") .. "\nreturn columnForeignVisible"))()
    -- (the panel with the hand, then the mod's two where it puts them)
    column = setmetatable({ children = {} }, { __index = ISEquippedItem })
    column.mainHand = el("ISImage", 0)
    column:addChild(column.mainHand)
    column.pic, column.count = el("ISImage", 48), el("ISLabel", 88)
    column:addChild(column.pic)
    column:addChild(column.count)
end
local P = { getPrimaryHandItem = function() return { cls = "HandWeapon" } end }
local function paint() for _, c in ipairs({ column.pic, column.count }) do c.drew = nil; c:prerender(); c:render() end end

-- NONE
start(true)
check("NONE nothing touched", ISEquippedItem.addChild == AMMO and ZeD.Belt.ammoMod == nil)
check("NONE the ammo tab by the setting: off", hud:_ammoState(P) == nil)
SETTING = true
check("NONE the setting on", hud:_ammoState(P) == "rounds")
SETTING = false
check("NONE the panel stays up for another's", foreign(column) == true)

-- TAB
MODS = { "\\BB_CommonSense" }
start(true)
check("TAB on for a gun", hud:_ammoState(P) == "rounds")
check("TAB empty hands: none", hud:_ammoState({ getPrimaryHandItem = function() return nil end }) == nil)

-- COLUMN
paint()
check("COLUMN its two draw nothing", not column.pic.drew and not column.count.drew)
check("COLUMN the empty panel is not kept up", foreign(column) == false)
column:addChild(el("ISButton", 0))
check("COLUMN another's button keeps it up", foreign(column) == true)

-- BACK
SAFE = true
paint()
check("BACK both draw", column.pic.drew == true and column.count.drew == true and column.pic:getIsVisible() == true)
SAFE = false

-- its option off
start(false)
check("TAB its option off: the setting", hud:_ammoState(P) == nil)
paint()
check("COLUMN its option off: untouched", column.pic.drew == true)

-- VB
MODS = { "VB_CommonSense" }
local ran = 0
VB_CS_GunStatsPanel = { update = function(self) ran = ran + 1; self.vis = true end }
local inst = setmetatable({ vis = true, isVisible = function(self) return self.vis end, setVisible = function(self, v) self.vis = v end },
    { __index = VB_CS_GunStatsPanel })
VB_CS_GunStatsPanel.instance = inst
start(true)
check("VB its panel hidden at once", inst.vis == false and ran == 0)
inst:update()
check("VB its update does not run", inst.vis == false and ran == 0)
check("VB the ammo tab is on", hud:_ammoState(P) == "rounds")
SAFE = true
inst:update()
check("VB safe mode: its own update", ran == 1 and inst.vis == true)
SAFE = false
VB_CS_GunStatsPanel = nil

realPrint("common_sense_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
