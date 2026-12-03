-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/RealisticDrivingOverhaul.lua
-- ============================================================================
-- SUPPORT FOR ROADWORTHY (mod id RealisticDrivingOverhaul, Workshop 3828608843, on Vehicle Kit Library). Client.
--
-- ZeD's dashes already read Roadworthy (ModSupport/VSKDash.lua: its lamps, needles, gear and odometer). QA's side by
-- side (Dec 2 2026, rw_look_run.ps1) found the rest matching the game alone but for three things, done here:
--   * The driving tips. When the mod's rules stop something (gas in neutral, pulling away in third...) it shows a box
--     docked above the game's dashboard (RDO.Explain.notify). ZeD parks that dashboard, so the box had nowhere to go
--     and never showed. While ZeD's dash is up the tip comes out the way every other mod's pop-up does under ZeD
--     (ZeD.Messages.notice): a balloon out of the Messages note, for the mod's own time, and a line kept in Messages
--     under the mod's name. The words are the mod's (what happened, then what to do, with the player's keys). The
--     mod's "Don't show again" tick is a right-click on the balloon, as the Survival Guide's balloon is dismissed:
--     it unticks that tip in the mod's own options (RDO.Explain.setEnabled), where every tip can be ticked back. The
--     mod's own rules still decide when a tip shows: its options, its 30 s wait before the same tip again, the
--     driver only. In safe mode (the game's dashboard back) the mod's own box runs untouched.
--   * ZeD's Mechanics list names two parts as the mod does in the game's list (after ISVehicleMechanics.initParts,
--     which ZeD's list doesn't run): its plugs row per engine ("Spark plugs", or "Glow plugs" on a diesel:
--     RDO.MaintUI.plugsName) and the tank with its fuel ("Gas Tank (Gasoline)", RDO.FuelClient.engineFuel). Through
--     ZeD.MechanicsTab.nameHooks.
--   * The tank's card gets the engine's fuel, the line the mod adds to the game's tooltip over the car
--     ("Gasoline engine"), as a row: Engine, Gasoline. Through ZeD.MechanicsTab.cardRowHooks.
-- The radiator needs nothing: ZeD's card shows its level, under the coolant's own name (MechanicsTab, Fluid_Name_).
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "RealisticDrivingOverhaul"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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
local R = {}
ZeD.ModSupport.Roadworthy = R

R.PLUGS = "RDO_Ignition"
R.TANK = "GasTank"

-- The mod's name, as the Mods screen shows it (the Messages heading its tips are kept under).
function R.head()
    if R._head then return R._head end
    local ok, name = pcall(function() return getModInfoByID(MOD_ID):getName() end)
    R._head = (ok and type(name) == "string" and name ~= "") and name or "Roadworthy"
    return R._head
end

-- ---------------------------------------------------------------------------
-- The driving tips
-- ---------------------------------------------------------------------------
-- ZeD's dash stands in for the game's (not safe mode), and ZeD's notices are there.
function R.tipsOurs()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("dashboard") then return false end
    return ZeD.Messages ~= nil and ZeD.Messages.notice ~= nil
end

-- The mod's notify, with the balloon in place of its box. The mod's checks, in its order (RDO_Explain.lua E.notify).
function R.notify(ctx, id, gear)
    local E = RDO and RDO.Explain
    if not E then return false end
    local player = ctx and ctx.player
    if not (player and player.isLocalPlayer and player:isLocalPlayer()) then return false end
    if not E.enabled(id) then return false end
    local pn = player:getPlayerNum()
    local t = getTimestampMs()
    local key = pn .. id
    E.last = E.last or {}
    if E.last[key] and t - E.last[key] < (E.COOLDOWN_MS or 30000) then return false end
    local what, fix = E.text(id, gear)
    local text = tostring(what or "")
    if fix and fix ~= "" then
        -- (QA, Dec 2 2026: the mod's "what" has no closing stop in its box, where the two sit on their own lines; on one
        -- line they ran together) a full stop between them unless it has one
        if text ~= "" and not string.match(text, "[%.!%?:;]%s*$") then text = text .. "." end
        text = text .. " " .. tostring(fix)
    end
    local ok = pcall(ZeD.Messages.notice, R.head(), text, {
        key = "rdo explain " .. tostring(id),
        ms = E.SHOW_MS or 7000,
        long = true,
        pn = pn,
        force = true,   -- (the mod's own options decide, as for This Is Your Life's milestones)
        dismiss = function() pcall(E.setEnabled, id, false) end,   -- the mod's "Don't show again"
    })
    if not ok then return false end
    E.last[key] = t
    return true
end

-- RDO.Explain.notify is looked up on the table at each call (RDO_Gearbox, RDO_PhysicsCompat), so one wrap covers it.
function R.install()
    local E = RDO and RDO.Explain
    if not (E and type(E.notify) == "function") then return false end
    if E.notify == R._wrapper then return true end
    local orig = E.notify
    R._wrapper = function(ctx, id, gear)
        if R.tipsOurs() then return R.notify(ctx, id, gear) end
        return orig(ctx, id, gear)
    end
    E.notify = R._wrapper
    return true
end

-- ---------------------------------------------------------------------------
-- ZeD's Mechanics: the names and the tank's engine row
-- ---------------------------------------------------------------------------
function R.engineFuel(v)
    local C = RDO and RDO.FuelClient
    if not (C and C.engineFuel and v) then return nil end
    local ok, t = pcall(C.engineFuel, v)
    return ok and t or nil
end

function R.partName(id, v, name)
    if id == R.PLUGS then
        local U = RDO and RDO.MaintUI
        if U and U.plugsName then return U.plugsName(v) end
    elseif id == R.TANK then
        local t = R.engineFuel(v)
        if t then return name .. " (" .. getText("IGUI_RDO_Fuel_Type_" .. t) .. ")" end
    end
    return nil
end

function R.cardRows(part, v, add)
    if not (part and part:getId() == R.TANK) then return end
    local t = R.engineFuel(v)
    if t then add(getText("IGUI_VehiclePartEngine"), getText("IGUI_RDO_Fuel_Type_" .. t)) end
end

ZeD.MechanicsTab = ZeD.MechanicsTab or {}
ZeD.MechanicsTab.nameHooks = ZeD.MechanicsTab.nameHooks or {}
ZeD.MechanicsTab.cardRowHooks = ZeD.MechanicsTab.cardRowHooks or {}
table.insert(ZeD.MechanicsTab.nameHooks, R.partName)
table.insert(ZeD.MechanicsTab.cardRowHooks, R.cardRows)

-- ---------------------------------------------------------------------------
-- The action bar's words for the mod's own actions
-- ---------------------------------------------------------------------------
-- (Hermit, Dec 2 2026: "Finish support for Roadworthy so pumps and the other parts are all working") ZeD's action bar
-- names an action by its class, and the mod's read WORKING. Its take-diesel at a pump is the game's take-fuel action
-- under its own name, so the bar finds the game's words for it by itself (ZeD_ActionBar: up the class chain). The
-- rest are named here: draining the tank and draining or filling the engine in the mod's own words where it has
-- them (its "Draining"), ZeD's POURING for oil or coolant poured in, and the seat belt in English, as the bar names
-- any mod's action that has no words of its own.
local function up(s) return ZeD.upper and ZeD.upper(s) or string.upper(s) end
local function modWords(key, fallback)
    local ok, s = pcall(getText, key)
    if ok and type(s) == "string" and s ~= "" and s ~= key then return up(s) end
    return fallback
end
function R.drainLabel() return modWords("IGUI_RDO_Job_Drain", "DRAINING") end
function R.fluidLabel(a)
    if a and a.mode == "add" then return ZeD.tr("UI_ZeD_Act_ISFluidTransferAction") end
    return R.drainLabel()
end
function R.beltLabel(a) return (a and a.on == false) and "UNBUCKLING" or "BUCKLING UP" end

ZeD.ActionBar = ZeD.ActionBar or {}
ZeD.ActionBar.modLabelKeys = ZeD.ActionBar.modLabelKeys or {}
ZeD.ActionBar.modLabelKeys.RDO_ISDrainFuelTank = R.drainLabel
ZeD.ActionBar.modLabelKeys.ISRDOEngineFluid = R.fluidLabel
ZeD.ActionBar.modLabelKeys.ISRDOSeatbelt = R.beltLabel

-- Now if the mod's files have loaded, and at game start in any case (before any tip can show).
R.install()
if Events and Events.OnGameStart then Events.OnGameStart.Add(R.install) end
