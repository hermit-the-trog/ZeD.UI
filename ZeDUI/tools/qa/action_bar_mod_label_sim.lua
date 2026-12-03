-- ZeDUI/tools/qa/action_bar_mod_label_sim.lua  (Dec 2 2026, Build; punch list 281, Roadworthy)
-- Hermit, Dec 2 2026: "Finish support for Roadworthy so pumps and the other parts are all working." ZeD's action bar
-- names an action by its class, and Roadworthy's own actions read WORKING: draining the tank, taking diesel at a pump,
-- pouring into or draining the engine, the seat belt. With no game running, AB.label (cut out of the real
-- ZeD_ActionBar.lua, with its LABELS and autoLabel) and the real ModSupport/RealisticDrivingOverhaul.lua run on stub
-- actions built the way the game derives timed actions. It checks:
--   the game's own actions keep their words; a mod's action made from one of the game's (Roadworthy's take-diesel,
--   from ISTakeFuel) takes that action's words; a mod action from the base class alone still reads WORKING;
--   Roadworthy's drain, engine pour and drain, and seat belt on and off each have their words; without the mod's
--   text the drain still reads DRAINING; TIYL's plain key entries still work.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/action_bar_mod_label_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]action_bar_mod_label_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s
end

-- the game's text and ZeD's translations, as stubs
local TEXT = { IGUI_RDO_Job_Drain = "Draining", UI_TIYL_DesignBrief_Drafting = "Drafting" }
getText = function(k) return TEXT[k] or k end
ZeD = { tr = function(k) return "TR:" .. k end, upper = function(s) return string.upper(s) end, trDefault = function() end }
ZeD.ActionBar = {}
local AB = ZeD.ActionBar

-- the pieces of ZeD_ActionBar.lua: LABELS, the verbs and autoLabel, the food verbs and AB.label
local src = read("42/media/lua/client/ZeD/ZeD_ActionBar.lua")
local la = src:find("\nAB.LABELS = {", 1, true)
local lb = src:find("\n}\n", la, true)
local sa = src:find("\nlocal SMALL = ", 1, true)
local sb = src:find("\nfunction AB.label(action)", sa, true)
local nb = src:find("\nend\n", sb + 1, true)
check("the pieces are found", la and lb and sa and sb and nb)
if not (la and lb and sa and sb and nb) then print("action_bar_mod_label_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
local chunk = "local AB = ...\n" .. src:sub(la + 1, lb + 2) .. src:sub(sa + 1, nb + 4)
assert(loadstring(chunk))(AB)

-- timed actions the way the game makes them (ISBaseTimedAction:derive and :new)
local Base = { Type = "ISBaseTimedAction" }
Base.__index = Base
function Base:derive(t) local o = {}; setmetatable(o, self); self.__index = self; o.Type = t; return o end
function Base.new(cls, extra)
    local o = {}; setmetatable(o, cls); cls.__index = cls
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
end
local ISTakeFuel = Base:derive("ISTakeFuel")
local RDO_ISTakeDiesel = ISTakeFuel:derive("RDO_ISTakeDiesel")
local RDO_ISDrainFuelTank = Base:derive("RDO_ISDrainFuelTank")
local ISRDOEngineFluid = Base:derive("ISRDOEngineFluid")
local ISRDOSeatbelt = Base:derive("ISRDOSeatbelt")
local SomeModThing = Base:derive("ZZFrobnicate")

-- without the support file: the class chain alone
check("take diesel, by the class chain alone, reads the game's take-fuel words", AB.label(Base.new(RDO_ISTakeDiesel)) == "TR:UI_ZeD_Act_ISTakeFuel",
    AB.label(Base.new(RDO_ISTakeDiesel)))
check("the drain, before the support file, reads WORKING", AB.label(Base.new(RDO_ISDrainFuelTank)) == "TR:UI_ZeD_ActionBar_Working",
    AB.label(Base.new(RDO_ISDrainFuelTank)))

-- Roadworthy's support file, with the mod on
getActivatedMods = function()
    local l = { "\\RealisticDrivingOverhaul" }
    return { size = function() return #l end, get = function(_, i) return l[i + 1] end }
end
Events = { OnGameStart = { Add = function() end } }
local rf = assert(loadstring(read("42/media/lua/client/ZeD/ModSupport/RealisticDrivingOverhaul.lua")))
rf()
ZeD.ActionBar.modLabelKeys.TIYLDesignBriefAction = "UI_TIYL_DesignBrief_Drafting"

check("the game's own take fuel keeps its words", AB.label(Base.new(ISTakeFuel)) == "TR:UI_ZeD_Act_ISTakeFuel", AB.label(Base.new(ISTakeFuel)))
check("Roadworthy's take diesel: the game's take-fuel words", AB.label(Base.new(RDO_ISTakeDiesel)) == "TR:UI_ZeD_Act_ISTakeFuel")
check("Roadworthy's tank drain: the mod's Draining", AB.label(Base.new(RDO_ISDrainFuelTank)) == "DRAINING",
    AB.label(Base.new(RDO_ISDrainFuelTank)))
check("oil or coolant poured in: ZeD's POURING", AB.label(Base.new(ISRDOEngineFluid, { mode = "add" })) == "TR:UI_ZeD_Act_ISFluidTransferAction",
    AB.label(Base.new(ISRDOEngineFluid, { mode = "add" })))
check("oil drained from the engine: Draining", AB.label(Base.new(ISRDOEngineFluid, { mode = "drain" })) == "DRAINING")
check("the seat belt on", AB.label(Base.new(ISRDOSeatbelt, { on = true })) == "BUCKLING UP", AB.label(Base.new(ISRDOSeatbelt, { on = true })))
check("the seat belt off", AB.label(Base.new(ISRDOSeatbelt, { on = false })) == "UNBUCKLING")
check("every label fits the bar (14 letters)", #AB.label(Base.new(ISRDOSeatbelt, { on = true })) <= 14 and #"UNBUCKLING" <= 14)
check("a mod action from the base class alone still reads WORKING", AB.label(Base.new(SomeModThing)) == "TR:UI_ZeD_ActionBar_Working",
    AB.label(Base.new(SomeModThing)))
check("a plain key entry (TIYL) still gives the mod's words", AB.label(Base.new(Base:derive("TIYLDesignBriefAction"))) == "Drafting")
TEXT.IGUI_RDO_Job_Drain = nil
check("without the mod's text the drain still reads DRAINING", AB.label(Base.new(RDO_ISDrainFuelTank)) == "DRAINING")

print("action_bar_mod_label_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
