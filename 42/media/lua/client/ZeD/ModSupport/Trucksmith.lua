-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/Trucksmith.lua
-- ============================================================================
-- SUPPORT FOR TRUCKSMITH (mod id Trucksmith, Workshop 3812497744), the vehicle
-- library a number of vehicle mods build on (the BRDM-2, Workshop 3840098692,
-- among them). Client.
--
-- A vehicle registered with Trucksmith can give some of its parts names of its
-- own (Trucksmith.register(script, { mechanics = { partNames = { [part id] =
-- translation key } } }): the BRDM-2's engine cover, gunner's seat and
-- exhaust). Trucksmith renames them in the game's mechanics window
-- (ISVehicleMechanics, its renameList); ZeD's Mechanics tab showed the game's
-- names.
--   * ZeD's Mechanics tab names those parts as the vehicle gives them
--     (ZeD.MechanicsTab.nameHooks, as Realistic Driving Overhaul's names).
-- (Its switches on the dash are ZeD_DashExtras.lua's.)
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "Trucksmith"

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.Trucksmith = S

--- The vehicle's own name for a part, or nil (looked up when used: Trucksmith's files can load after ours).
function S.partName(id, v)
    local TS = Trucksmith
    if not (TS and type(TS.feature) == "function") then return nil end
    local c = TS.feature(v, "mechanics")
    local key = type(c) == "table" and type(c.partNames) == "table" and c.partNames[id] or nil
    if type(key) ~= "string" then return nil end
    local name = getText(key)
    if name == nil or name == "" or name == key then return nil end
    return name
end

ZeD.MechanicsTab = ZeD.MechanicsTab or {}
ZeD.MechanicsTab.nameHooks = ZeD.MechanicsTab.nameHooks or {}
table.insert(ZeD.MechanicsTab.nameHooks, S.partName)
