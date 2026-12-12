-- ZeDUI/tools/qa/drying_rack_mod_sim.lua  (Dec 9 2026, punch 307, Build): B42 Comfortable Drying Rack Handling gets its
-- racks. Loads the real ZeD/Stations.lua and ModSupport/ComfortableDryingRack.lua over a faked game and checks:
--   OFF   without the mod a drying rack is ZeD's machine, the support file does nothing
--   ON    with the mod on, a rack it names is nothing to ZeD (not listed, not opened); a rack it does not name, a
--         bench and an oven stay ZeD's; a capacity call that throws leaves the rack ZeD's
--   HOOK  ZeD's open hook asks classify, so a nil kind hands the open on (Overrides/Stations.lua's source)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/drying_rack_mod_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\]tools[/\]qa[/\]drying_rack_mod_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function readFile(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end

function require() end
function instanceof(o, cls) return type(o) == "table" and o._cls == cls end
function getTimestampMs() return 1000 end
function getText(k) return k end
Events = setmetatable({}, { __index = function(t, k) local e = { Add = function() end, Remove = function() end }; rawset(t, k, e); return e end })
ComponentType = { CraftBench = "CraftBench", DryingCraftLogic = "DryingCraftLogic", CraftLogic = "CraftLogic" }
ZeD = { tr = function(k) return k end, T = {}, Atoms = {} }
local mods = {}
function getActivatedMods()
    return { size = function() return #mods end, get = function(_, i) return mods[i + 1] end }
end

-- a world object with components and an entity script name
local function obj(comps, script, cls)
    local o = { _cls = cls, comps = comps or {} }
    function o:getComponent(ct) return self.comps[ct] end
    function o:getEntityScript() return script and { getFullName = function() return script end } or nil end
    function o:hasComponents() return next(self.comps) ~= nil end
    return o
end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(Z .. "Stations.lua"))()
local ST = ZeD.Stations
local rack  = obj({ DryingCraftLogic = {} }, "Base.Herb_Drying_Rack")
local hide  = obj({ DryingCraftLogic = {} }, "Base.DryingRackLarge")
local other = obj({ DryingCraftLogic = {} }, "SomeMod.Odd_Rack")
local bench = obj({ CraftBench = {} }, "Base.Kiln")
local stove = obj({}, nil, "IsoStove")
function stove:isMicrowave() return false end

-- OFF
mods = {}
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(Z .. "ModSupport/ComfortableDryingRack.lua"))()
check("OFF no hands-off without the mod", ST.handsOff == nil)
check("OFF a rack is ZeD's machine", (ST.classify(rack)) == "machine")

-- ON
mods = { "\B42CDRH" }
B42CDRH = { racks = { ["Base.Herb_Drying_Rack"] = 20, ["Base.DryingRackLarge"] = 1 } }
function B42CDRH.capacity(e) local s = e and e:getEntityScript(); return s and B42CDRH.racks[s:getFullName()] end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
assert(loadfile(Z .. "ModSupport/ComfortableDryingRack.lua"))()
check("ON hands-off set", type(ST.handsOff) == "function")
check("ON a plant rack the mod names is nothing to ZeD", ST.classify(rack) == nil)
check("ON a leather rack the mod names is nothing to ZeD", ST.classify(hide) == nil)
check("ON a rack the mod does not name stays ZeD's", (ST.classify(other)) == "machine")
check("ON a bench stays ZeD's", (ST.classify(bench)) == "bench")
check("ON an oven stays ZeD's", (ST.classify(stove)) == "oven")
local real = B42CDRH.capacity
B42CDRH.capacity = function() error("boom") end
check("ON a capacity that throws leaves the rack ZeD's", (ST.classify(rack)) == "machine")
B42CDRH.capacity = real
B42CDRH = nil
check("ON the mod's table gone leaves the rack ZeD's", (ST.classify(rack)) == "machine")

-- HOOK
local hook = readFile(Z .. "Overrides/Stations.lua")
check("HOOK the open asks classify and hands a non-station on",
    hook:find("local kind = ST.classify%(") ~= nil and hook:find("if not ST.isEntityKind%(kind%) then return false end") ~= nil
    and hook:find("return origOpenWindow%(player, entity%)") ~= nil)
local sts = readFile(Z .. "Stations.lua")
check("HOOK the scan and entryFor go through classify", select(2, sts:gsub("ST%.classify%(m", "")) >= 2)

print("drying_rack_mod_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
