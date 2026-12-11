-- ZeDUI/tools/qa/mod_wheel_slices_sim.lua  (1.2, Dec 10 2026): what mods add to the game's emote wheel and Select wheel,
-- on ZeD's Social and Select wheels (the pad), no game running. The real ZeD_DpadWheels.lua over the game's two fillers
-- in small and stand-in mods written here:
--   NONE    no such mod: the Social wheel is ZeD's eight slices and the Select wheel gets none
--   GROUP   a mod's emote group (put there as the wheel fills) is the last slice and opens on the game's wheel
--   QUICK   a mod's one-press emote slice runs the mod's own emote
--   SELECT  a mod's Select wheel slice is there, after ZeD's, and runs; the game's own are not
--   ERROR   a mod's error is said once and ZeD's slices stay; the game's wheel is never touched
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mod_wheel_slices_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mod_wheel_slices_sim%.lua$", "")
local checks, failed = 0, 0
local out = print
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; out("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
end

-- a forgiving world: any global or field nobody set takes any call
local autoMT = {}
local function auto() return setmetatable({}, autoMT) end
autoMT.__index = function() return auto() end
autoMT.__call = function() return auto() end
autoMT.__concat = function() return "" end
setmetatable(_G, { __index = function(t, k)
    if k == "arg" then return nil end
    local s = auto(); rawset(t, k, s); return s
end })
function require() return true end
function getText(k) return k end
function getTexture(p) return p end
function isClient() return false end
ZeD = setmetatable({}, { __index = function() return auto() end })
ZeD.DpadWheels = {}
ZeD.Wheel = setmetatable({ isBack = function(s) return tostring(s.texture):find("emotes/back", 1, true) ~= nil end },
    { __index = function() return auto() end })
ZeD.Safe = { on = function() return false end, register = function() end }
function ZeD.tr(k) return k end
ZeD.windowsFor = function() return true end

-- the game's two fillers, in small
ISRadialMenu = { undisplay = function() end }
ISSearchWindow = { toggleWindow = function() end }
local touched = 0
local shared = setmetatable({ clear = function() touched = touched + 1 end, addSlice = function() touched = touched + 1 end },
    { __index = ISRadialMenu })
function getPlayerRadialMenu() return shared end
ISEmoteRadialMenu = { icons = {} }
function ISEmoteRadialMenu:init() self.menu = { friendly = { name = "Friendly", subMenu = {} }, shout = { name = "Shout" } } end
local made
function ISEmoteRadialMenu:new(p) made = setmetatable({ character = p, playerNum = 0 }, { __index = ISEmoteRadialMenu }); return made end
local displayed = 0
function ISEmoteRadialMenu:display() displayed = displayed + 1 end
function ISEmoteRadialMenu:fillMenu(sub)
    local m = getPlayerRadialMenu(self.playerNum)
    m:clear()
    if not sub then
        for i, v in pairs(ISEmoteRadialMenu.menu) do
            m:addSlice(v.name, nil, v.subMenu and self.fillMenu or self.emote, self, i)
        end
    else
        ISEmoteRadialMenu.opened = sub
    end
    self:display()
end
function ISEmoteRadialMenu:emote(e) ISEmoteRadialMenu.did = e end
ISBackButtonWheel = setmetatable({ onCommand = function() end }, { __index = ISRadialMenu })
function ISBackButtonWheel:addCommands()
    self:center(); self:clear()
    self:addSlice(nil, nil, nil)
    self:addSlice("Player Info", "t", self.onCommand, self, "PlayerInfo")
    self:addSlice("Search", "t", ISSearchWindow.toggleWindow, "p")
end
ISDPadWheels = {}

-- a mod that loaded before ZeD: its Select wheel slice
local opened, modsSelect = nil, true
local gameAdd = ISBackButtonWheel.addCommands
function ISBackButtonWheel:addCommands()
    gameAdd(self)
    if modsSelect == "bad" then error("mod broke") end
    if modsSelect then self:addSlice("Dogs", "paw", function(p) opened = p end, "me") end
end

assert(loadfile(ROOT .. "42/media/lua/client/ZeD/ZeD_DpadWheels.lua"))()
local D = ZeD.DpadWheels
local P = {}

modsSelect = false
ok(#D.B.social(P, 0) == 8, "NONE the Social wheel is ZeD's eight", #D.B.social(P, 0))
ok(#D.modSelect({}, P, 0) == 0, "NONE nothing on the Select wheel")

-- a mod's group, put in the game's list as the wheel fills, and one pressed at once
local fill = ISEmoteRadialMenu.fillMenu
function ISEmoteRadialMenu:fillMenu(sub)
    if not sub then
        ISEmoteRadialMenu.menu.dog = { name = "Dog", subMenu = { come = "Come" } }
    end
    return fill(self, sub)
end
local w = D.B.social(P, 0)
ok(#w == 9 and w[9].name == "Dog" and w[9].fill ~= nil and w[9].run == nil, "GROUP the mod's group is the last slice", #w)
ok(displayed == 0 and touched == 0, "GROUP the game's wheel is not shown or touched as ZeD's is made")
w[9].fill(P, 0)
ok(ISEmoteRadialMenu.opened == "dog" and displayed == 1, "GROUP it opens on the game's wheel")
ISEmoteRadialMenu.menu.amb = { name = "Ambitions" }
w = D.B.social(P, 0)
local e
for _, x in ipairs(w) do if x.name == "Ambitions" then e = x end end
ok(e ~= nil and e.run ~= nil, "QUICK the mod's one-press slice is there")
if e then e.run(P, 0) end
ok(ISEmoteRadialMenu.did == "amb", "QUICK it runs the mod's emote")

modsSelect = true
local sel = D.modSelect({ { name = "ZeD's" } }, P, 0)
ok(#sel == 2 and sel[2].name == "Dogs" and sel[2].tex == "paw", "SELECT the mod's slice, after ZeD's, none of the game's", #sel)
if sel[2] then sel[2].run(P, 0) end
ok(opened == "me", "SELECT it runs")

local lines = {}
print = function(s) lines[#lines + 1] = tostring(s) end
modsSelect = "bad"
sel = D.modSelect({ { name = "ZeD's" } }, P, 0); D.modSelect({}, P, 0)
ISEmoteRadialMenu.fillMenu = function() error("mod broke") end
w = D.B.social(P, 0); D.B.social(P, 0)
print = out
ok(#sel == 1 and #w == 8, "ERROR ZeD's slices stay", #sel .. " / " .. #w)
ok(#lines == 2, "ERROR each said once", #lines)
ok(getPlayerRadialMenu() == shared, "ERROR the game's wheel is the game's again")
out(string.format("mod_wheel_slices_sim: %d checks, %d failed", checks, failed))
os.exit(failed > 0 and 1 or 0)
