-- ZeDUI/tools/qa/mod_treat_wheel_sim.lua  (Dec 10 2026, 1.2): the controller's First aid wheel and a mod that adds
-- treatments to a body part's menu after the game has built it, through getPlayerContextMenu (as The Only Cure's
-- Amputate and Auto All's Treat all do). The real ZeD_DpadWheels.lua runs over a small stand-in health panel and a
-- stand-in mod written for this check; no game running:
--   * the mod's treatment is a slice, after the game's; it runs the mod's own function
--   * the game's own menu is never shown, moved or added to while the wheel gathers, and is the game's again after
--   * a mod's error in the middle leaves both put back
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mod_treat_wheel_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mod_treat_wheel_sim%.lua$", "")
local pass, fail = 0, 0
local function check(name, ok, detail)
    if ok then pass = pass + 1 return end
    fail = fail + 1
    print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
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
unpack = unpack or table.unpack
function require() return true end
function getText(k) return k end
ZeD = setmetatable({}, { __index = function() return auto() end })
ZeD.DpadWheels = {}
ZeD.Safe = { on = function() return false end, register = function() end }
function ZeD.tr(k) return k end
local f = assert(loadfile(ROOT .. "42/media/lua/client/ZeD/ZeD_DpadWheels.lua"))
local okL, errL = pcall(f)
check("ZeD_DpadWheels.lua loads", okL, errL)
local H = ZeD.DpadWheels.H

-- the game's menu, and what is done to it
local touched = {}
local real = { options = {} }
for _, k in ipairs({ "addOption", "setVisible", "bringToTop", "addSubMenu", "clear" }) do real[k] = function() touched[#touched + 1] = k end end
ISContextMenu = { get = function() touched[#touched + 1] = "get"; return real end }
function getPlayerContextMenu() return real end
local gameGet, gameMenu = ISContextMenu.get, getPlayerContextMenu

-- a hurt hand
local hand = setmetatable({ HasInjury = function() return true end, getType = function() return "Hand_L" end }, { __index = function()
    return function() return 0 end end })
BodyPartType = { getDisplayName = function(t) return t end }
local P = { getBodyDamage = function() return { getBodyParts = function()
    return { size = function() return 1 end, get = function() return hand end } end } end,
    getPerkLevel = function() return 0 end, getPlayerNum = function() return 0 end }

-- the game's health panel, then the mod's function over it
local ran, patient = {}, nil
ISHealthPanel = { checkItems = function() end, checkContainerItems = function() end }
function ISHealthPanel.doBodyPartContextMenu(self, bp, x, y)
    local ctx = ISContextMenu.get(0, x, y)
    ctx:addOption("Bandage", { Type = "HApplyBandage" }, function() ran[#ran + 1] = "bandage" end)
end
local orig = ISHealthPanel.doBodyPartContextMenu
local breaks = false
function ISHealthPanel.doBodyPartContextMenu(self, bp, x, y)
    orig(self, bp, x, y)
    local ctx = getPlayerContextMenu(self.character:getPlayerNum())
    ctx:bringToTop()
    ctx:setVisible(true)
    patient = self:getPatient()
    if breaks then error("a mod's error") end
    ctx:addOption("Amputate", self, function() ran[#ran + 1] = "amputate" end)
end

local out = H.treatments(P, 0)
check("both treatments are slices", #out == 2 and out[1].name == "Bandage" and out[2].name == "Amputate", #out)
check("the game's menu was left alone", #touched == 0, table.concat(touched, ","))
check("the mod can ask for the patient", patient == P)
check("a mod's treatment is never the quick chord's pick", out[2] and out[2].pickable == false)
if out[2] then out[2].run() end
check("picking it runs the mod's", ran[1] == "amputate", ran[1])
check("both put back", ISContextMenu.get == gameGet and getPlayerContextMenu == gameMenu)
breaks = true
out = H.treatments(P, 0)
check("a mod's error: the game's treatment stays", #out == 1 and out[1].name == "Bandage", #out)
check("and both put back", ISContextMenu.get == gameGet and getPlayerContextMenu == gameMenu)

print(string.format("mod_treat_wheel_sim: %d pass, %d fail", pass, fail))
if fail > 0 then os.exit(1) end
