-- ZeDUI/tools/qa/rows_mods_sim.lua  (Dec 10 2026, Build; 1.2, the mods on the inventory windows and the hotbar)
-- The small ModSupport files of that list, on stand-ins of the game, ZeD and each mod:
--   PROX   Proximity Inventory: its key switches ZeD's Nearby loot; its own in safe mode
--   COND   Item Condition Overlay: its number on the belt, but a weapon's and what it has nothing for
-- Run from the repo root:  lua51 ZeDUI/tools/qa/rows_mods_sim.lua
-- It prints FAIL lines and a last line "rows_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]rows_mods_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local MS = ROOT .. "42/media/lua/client/ZeD/ModSupport/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local say = print
print = function(s) if not tostring(s):find("^%[ZeD%]") then say(s) end end
local FILES = {}
function require(p) return FILES[p] end
local function load(id, on)
    getActivatedMods = function()
        return { size = function() return on and 1 or 0 end, get = function() return "\\" .. id end }
    end
    local f = loadfile(MS .. id .. ".lua")
    if not f then return false end
    return pcall(f)
end

-- PROX
local flips, own, safe = 0, 0, false
ZeD = { Safe = { on = function() return safe end }, Settings = { flipNearbyLoot = function() flips = flips + 1 end } }
local function ownKey() own = own + 1 end
local P = { OnToggleForceSelected = ownKey }
FILES["ProximityInventory/ProximityInventory"] = P
check("PROX the file runs without the mod", load("ProximityInventory", false) and P.OnToggleForceSelected == ownKey)
check("PROX and with it", load("ProximityInventory", true) and P.OnToggleForceSelected ~= ownKey)
P.OnToggleForceSelected()
check("PROX the key is Nearby loot's", flips == 1 and own == 0)
safe = true
P.OnToggleForceSelected()
check("PROX the mod's own in safe mode", flips == 1 and own == 1)
local f = io.open(ROOT .. "42/media/lua/client/ZeD/Settings.lua", "rb")
local src = f:read("*a"); f:close()
check("PROX Settings has the switch, and its own key uses it", src:find("function ZeD.Settings.flipNearbyLoot", 1, true) ~= nil
    and select(2, src:gsub("flipNearbyLoot%(%)", "")) >= 2)
FILES["ProximityInventory/ProximityInventory"] = nil
check("PROX a mod without the function", load("ProximityInventory", true))

-- COND
local meter = nil
ZeD.Belt = { addMeter = function(_, fn) meter = fn end }
check("COND nothing without the mod", load("ItemCondition_KingEJ", false) and meter == nil)
check("COND a meter with it", load("ItemCondition_KingEJ", true) and meter ~= nil)
check("COND the mod not there yet", meter and meter({}) == nil)
local D, asked = nil, nil
ItemConditionOverlay = { getItemRenderData = function(_, hotbar) asked = hotbar; return D end }
local v, k
local function ask(d) D = d; v, k = nil, nil; if meter then v, k = meter({}) end end
ask({ percent = 30, tintR = 0.1, tintG = 0.2, tintB = 1 })
check("COND a bottle: how full, as a liquid", v == 0.3 and k == "fluid" and asked == true)
ask({ percent = 40, isBattery = true })
check("COND a light: its charge, one color", v == 0.4 and k == "flat")
ask({ percent = 50 })
check("COND the rest: by how much is left", v == 0.5 and k == nil)
ask({ percent = 90, weaponCond = { handle = 90 } })
check("COND a weapon keeps ZeD's", v == nil)
ask(nil)
check("COND nothing from the mod", v == nil)
ask({ percent = 250 })
check("COND never past full", v == 1)

say(string.format("rows_mods_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
