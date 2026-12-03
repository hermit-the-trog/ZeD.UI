-- ZeDUI/tools/qa/roadworthy_sim.lua  (Dec 2 2026): Roadworthy's tips and Mechanics names with ZeD, no game running.
-- ModSupport/RealisticDrivingOverhaul.lua runs against stubs: the mod's RDO.Explain (its checks, options, wait),
-- RDO.MaintUI.plugsName, RDO.FuelClient.engineFuel, ZeD.Messages.notice and ZeD.Safe.
--   a tip becomes ZeD's balloon (the mod's words, its name as the heading, its time), not the mod's box;
--   the mod's rules still hold (ticked off, the 30 s wait, not the local driver); right-click unticks it;
--   safe mode runs the mod's own box; the plugs row and the tank take the mod's names; the tank's card gets
--   Engine: Gasoline; a diesel; a car the mod leaves alone; without the mod nothing loads.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/roadworthy_sim.lua
-- It prints FAIL lines and a last line "roadworthy_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]roadworthy_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/RealisticDrivingOverhaul.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local WORDS = {
    IGUI_RDO_Fuel_Type_gas = "Gasoline", IGUI_RDO_Fuel_Type_diesel = "Diesel", IGUI_VehiclePartEngine = "Engine",
    IGUI_RDO_Part_SparkPlugs = "Spark plugs", IGUI_RDO_Part_GlowPlugs = "Glow plugs",
    IGUI_RDO_Explain_NeutralGas = "The engine revs but the car doesn't move: it's in neutral.",
    IGUI_RDO_Explain_NeutralGas_Fix = "Press %1 to shift into first.",
    IGUI_RDO_Explain_WrongGear = "You're in third, which isn't driving the wheels",
    IGUI_RDO_Explain_WrongGear_Fix = "Shift into 1st with %1",
}
function getText(k, a1) local s = WORDS[k] or k; if a1 then s = string.gsub(s, "%%1", a1) end; return s end
local clock = 100000
function getTimestampMs() return clock end
function getModInfoByID(id) return { getName = function() return "Roadworthy" end } end

local MODS
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local starts
local function fresh(mods)
    MODS = mods
    starts = {}
    Events = { OnGameStart = { Add = function(f) table.insert(starts, f) end } }
end

-- the mod
local boxShown, ticks
local function defineMod()
    boxShown, ticks = 0, { NeutralGas = true }
    RDO = {}
    local E = { SHOW_MS = 7000, COOLDOWN_MS = 30000, last = {} }
    function E.enabled(id) return ticks[id] == true end
    function E.setEnabled(id, on) ticks[id] = on == true; return true end
    function E.text(id, gear) return getText("IGUI_RDO_Explain_" .. id), getText("IGUI_RDO_Explain_" .. id .. "_Fix", "E") end
    function E.notify(ctx, id) boxShown = boxShown + 1; return true end   -- (the mod's box, docked to the game's dash)
    RDO.Explain = E
    RDO.MaintUI = { plugsName = function(v) return getText(v.diesel and "IGUI_RDO_Part_GlowPlugs" or "IGUI_RDO_Part_SparkPlugs") end }
    RDO.FuelClient = { engineFuel = function(v) return v.fuel end }
end

-- ZeD
local notices, safe
local function defineZeD()
    notices, safe = {}, false
    ZeD = {
        Safe = { on = function(screen) return safe and screen == "dashboard" end },
        Messages = { notice = function(head, text, opts) notices[#notices + 1] = { head = head, text = text, opts = opts } end },
    }
end

local function load() assert(loadfile(FILE))() end
local function driver(pn, isLocal)
    return { isLocalPlayer = function() return isLocal ~= false end, getPlayerNum = function() return pn or 0 end }
end

-- the tips
fresh({ "\\VehicleSwissKnife", "\\RealisticDrivingOverhaul", "ZeD_UI" }); defineZeD(); defineMod(); load()
for _, f in ipairs(starts) do f() end
local R = ZeD.ModSupport and ZeD.ModSupport.Roadworthy
check("the support loads with the mod on", R ~= nil)
local shown = RDO.Explain.notify({ player = driver(0) }, "NeutralGas", 1)
check("a tip: shown", shown == true)
check("a tip: ZeD's balloon, not the mod's box", #notices == 1 and boxShown == 0, #notices .. "/" .. boxShown)
local n = notices[1] or { opts = {} }
check("a tip: under the mod's name", n.head == "Roadworthy", n.head)
check("a tip: the mod's words, what then what to do, with the key",
    n.text == "The engine revs but the car doesn't move: it's in neutral. Press E to shift into first.", n.text)
check("a tip: the mod's time, a long balloon, shown whatever ZeD's balloon setting", n.opts.ms == 7000 and n.opts.long and n.opts.force)
check("a tip: again inside 30 s shows nothing", RDO.Explain.notify({ player = driver(0) }, "NeutralGas") == false and #notices == 1)
clock = clock + 30001
check("a tip: again after 30 s shows", RDO.Explain.notify({ player = driver(0) }, "NeutralGas") == true and #notices == 2)
check("a tip: not the local driver, nothing", RDO.Explain.notify({ player = driver(0, false) }, "NeutralGas") == false and #notices == 2)
n.opts.dismiss()
check("right-click: unticks the tip in the mod's options", ticks.NeutralGas == false)
clock = clock + 30001
check("an unticked tip shows nothing", RDO.Explain.notify({ player = driver(0) }, "NeutralGas") == false and #notices == 2)
ticks.NeutralGas = true
safe = true
check("safe mode: the mod's own box", RDO.Explain.notify({ player = driver(0) }, "NeutralGas") == true and boxShown == 1 and #notices == 2)
safe = false
local w = RDO.Explain.notify
R.install(); R.install()
check("installing again wraps once", RDO.Explain.notify == w)

-- (QA, Dec 2 2026) a "what" with no closing stop gets one before the fix
ticks.WrongGear = true
RDO.Explain.notify({ player = driver(0) }, "WrongGear")
local wg = notices[#notices] or {}
check("a tip whose first sentence has no stop: one put between them",
    wg.text == "You're in third, which isn't driving the wheels. Shift into 1st with E", wg.text)

-- Mechanics
local MT = ZeD.MechanicsTab
check("one name hook and one card hook", MT and #MT.nameHooks == 1 and #MT.cardRowHooks == 1)
local gasCar, dieselCar, leftAlone = { fuel = "gas" }, { fuel = "diesel", diesel = true }, {}
check("plugs row: Spark plugs", MT.nameHooks[1]("RDO_Ignition", gasCar, "Spark or glow plugs") == "Spark plugs")
check("plugs row on a diesel: Glow plugs", MT.nameHooks[1]("RDO_Ignition", dieselCar, "Spark or glow plugs") == "Glow plugs")
check("tank row: Gas Tank (Gasoline)", MT.nameHooks[1]("GasTank", gasCar, "Gas Tank") == "Gas Tank (Gasoline)")
check("tank row on a diesel: Gas Tank (Diesel)", MT.nameHooks[1]("GasTank", dieselCar, "Gas Tank") == "Gas Tank (Diesel)")
check("tank row on a car the mod leaves alone: unchanged", MT.nameHooks[1]("GasTank", leftAlone, "Gas Tank") == nil)
check("other parts: unchanged", MT.nameHooks[1]("Engine", gasCar, "Engine") == nil)
local rows = {}
local function add(l, v) rows[#rows + 1] = { l, v } end
MT.cardRowHooks[1]({ getId = function() return "GasTank" end }, gasCar, add)
check("tank card: Engine, Gasoline", #rows == 1 and rows[1][1] == "Engine" and rows[1][2] == "Gasoline")
rows = {}
MT.cardRowHooks[1]({ getId = function() return "Engine" end }, gasCar, add)
check("other cards: no row", #rows == 0)

-- without the mod
fresh({ "\\VehicleSwissKnife", "ZeD_UI" }); defineZeD(); defineMod(); local orig = RDO.Explain.notify; load()
check("mod off: nothing loads", ZeD.ModSupport == nil and ZeD.MechanicsTab == nil and RDO.Explain.notify == orig)

print("roadworthy_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
