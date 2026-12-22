-- ZeDUI/tools/qa/v12_eight_mods_sim.lua  (Dec 12 2026, Build; 1.2: eight more mods from the left list)
--   WEIGH    Immersive Weighing: the license's weight blanks (IdentityTab.hideWeight)
--   HUNGER   Restore Hunger Moodles: the well-fed moodle from its first level (Moodles.foodEatenFrom)
--   SHARE    Remember Map Sharing: ZeD's Sharing card keeps the choice in the mod's form; a new mark takes it
--            (MapNotes.addPlaced / placed, MapsTab asks after a mark or note is put down)
--   REACH    Within Arm's Reach: the mod's fill runs on ZeD's Floor after the scan (ZeD_WorldWindow.addFloorFill)
--   HEATER   Mechanic Sound: the knob's click and the fan from ZeD's heater (Dashboard.addHeaterHook)
--   BEAMS    Advanced Headlights: the dash's lamp follows its high beams and flashes (DashExtras ihHigh)
--   SKILLS   Kaoe's Mod Patches: the Skills tab takes a mod's groups from ISCharacterInfo.loadPerk
--   VOIP     Better VoIP: the set the Radio tab shows is the mod's open set, let go when it is not
-- Run from the repo root:  lua51 ZeDUI/tools/qa/v12_eight_mods_sim.lua
-- It prints FAIL lines and a last line "v12_eight_mods_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]v12_eight_mods_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src and string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a, true)
    if not b then return nil end
    return string.sub(src, a, b + #to - 1) .. "\n"
end
local function has(src, s) return src ~= nil and string.find(src, s, 1, true) ~= nil end
local function modList(ids)
    return function() return { size = function() return #ids end, get = function(_, i) return ids[i + 1] end } end
end
local realPrint = print
local function quiet(f) local n = 0; print = function() n = n + 1 end; local ok, e = pcall(f); print = realPrint; return n, ok, e end
local events
local function freshEvents()
    events = {}
    Events = setmetatable({}, { __index = function(t, k)
        local e = { Add = function(fn) events[k] = events[k] or {}; table.insert(events[k], fn) end }
        rawset(t, k, e); return e end })
end
local function run(name, ...) for _, fn in ipairs(events[name] or {}) do fn(...) end end
local function support(file, id, setup)
    freshEvents()
    getActivatedMods = modList({ "\\" .. id })
    if setup then setup() end
    local f, e = loadstring(readFile(Z .. "ModSupport/" .. file) or "", file)
    check(file .. ": loads", f ~= nil, e)
    if f then f() end
    return f
end
getTimestampMs = function() return NOW end
NOW = 10000
isServer = function() return false end

-- ---------------------------------------------------------------------------
realPrint("-- WEIGH")
local ID = readFile(Z .. "IdentityTab.lua") or ""
check("WEIGH: the license asks the hook after the weight", has(ID, "local hide = ZeD.IdentityTab.hideWeight")
    and has(ID, 'data.weightStr = ZeD.tr("UI_ZeD_Identity_WeightKg", "--")') and has(ID, 'data.trend = ""'))
ZeD = {}
support("ImmersiveWeighing.lua", "ImmersiveWeighing")
check("WEIGH: on, the weight hidden", ZeD.IdentityTab and ZeD.IdentityTab.hideWeight and ZeD.IdentityTab.hideWeight({}) == true)
ZeD = {}
getActivatedMods = modList({ "Other" }); loadstring(readFile(Z .. "ModSupport/ImmersiveWeighing.lua"))()
check("WEIGH: off, nothing", ZeD.IdentityTab == nil)

-- ---------------------------------------------------------------------------
realPrint("-- HUNGER")
local MO = readFile(Z .. "ZeD_Moodles.lua") or ""
check("HUNGER: the moodle rule reads the mod's level", has(MO, 'if e[1] == "FOOD_EATEN" and lvl < (M.foodEatenFrom or 3) then lvl = 0 end'))
ZeD = {}
support("RestoreHungerMoodles.lua", "RestoreHungerMoodles")
check("HUNGER: on, from the first level", ZeD.Moodles and ZeD.Moodles.foodEatenFrom == 1)

-- ---------------------------------------------------------------------------
realPrint("-- SHARE")
local MN = readFile(Z .. "MapNotes.lua") or ""
local MT = readFile(Z .. "MapsTab.lua") or ""
local pf = loadstring("local M = ...\n" .. (cut(MN, "M.placedHooks = M.placedHooks or {}", "\n    end\nend\n") or ""), "placed")
check("SHARE: the hook found", pf ~= nil)
local N = {}
if pf then
    pf(N)
    local got = {}
    N.addPlaced("a", function(s, p) got[#got + 1] = "a" end)
    N.addPlaced("b", function() error("x") end)
    N.addPlaced("c", function(s, p) got[#got + 1] = "c" end)
    local n = quiet(function() N.placed({}, {}) end)
    check("SHARE: each hook in order, a failing one said and passed", table.concat(got, ",") == "a,c" and n == 1)
end
check("SHARE: the map asks it after a note and a mark", select(2, MT:gsub("if sym and N.placed then N.placed%(sym, mp.playerObj, api%) end", "")) == 2)
ZeD = { MapNotes = { addPlaced = function(id, fn) ZeD._placed = fn end }, MpLeftovers = {} }
local applied = {}
ZeD.MpLeftovers.shareApply = function(sym, s) applied[#applied + 1] = s.mode end
local CLIENT = true
isClient = function() return CLIENT end
local md, sent = {}, 0
local PL = { getModData = function() return md end, transmitModData = function() sent = sent + 1 end }
getPlayer = function() return PL end
support("RememberMapSharing.lua", "RememberMapSharing")
run("OnGameStart")
local S = ZeD.ModSupport.RememberMapSharing
check("SHARE: wrapped once, the new mark's hook in", ZeD._placed == S.onPlaced and ZeD.MpLeftovers._zedRememberWrapped)
run("OnGameStart")
local function sym(can) local s = { shared = nil }
    s.canClientModify = function() return can end
    s.setSharing = function(_, v) s.shared = v end
    return s end
ZeD.MpLeftovers.shareApply(sym(true), { mode = "other", faction = true, safehouse = false, players = { bob = true, al = true, cy = false } })
check("SHARE: the card's choice still applies, once", #applied == 1 and applied[1] == "other")
check("SHARE: kept in the mod's form", md.RememberMapSharing and md.RememberMapSharing.mode == "other"
    and md.RememberMapSharing.faction == true and table.concat(md.RememberMapSharing.players, ",") == "al,bob" and sent == 1)
local m1 = sym(true); S.onPlaced(m1, PL)
check("SHARE: a new mark takes it", m1.shared and m1.shared.everyone == false and m1.shared.faction == true
    and table.concat(m1.shared.players, ",") == "al,bob")
local m2 = sym(false); S.onPlaced(m2, PL)
check("SHARE: a mark this player can't change, untouched", m2.shared == nil)
md.RememberMapSharing = { mode = "private", players = {} }
local m3 = sym(true); S.onPlaced(m3, PL)
check("SHARE: private, untouched", m3.shared == nil)
md.RememberMapSharing = { mode = "all" }
local m4 = sym(true); S.onPlaced(m4, PL)
check("SHARE: everyone", m4.shared and m4.shared.everyone == true)
CLIENT = false
local m5 = sym(true); S.onPlaced(m5, PL)
ZeD.MpLeftovers.shareApply(sym(true), { mode = "private" })
check("SHARE: off a server, nothing", m5.shared == nil and md.RememberMapSharing.mode == "all")
CLIENT = true

-- ---------------------------------------------------------------------------
realPrint("-- REACH")
local WW = readFile(Z .. "ZeD_WorldWindow.lua") or ""
local fpos, cpos = string.find(WW, "local okF, errF = pcall(h.fn, playerObj, floorC)", 1, true), string.find(WW, "inventory = floorC,", 1, true)
local scan = string.find(WW, "floorC:AddItem(item)", 1, true)
check("REACH: the fills run after the scan, before the Floor is listed", fpos and cpos and scan and scan < fpos and fpos < cpos)
local ff = loadstring((cut(WW, "ZeD_WorldWindow.floorFills = ZeD_WorldWindow.floorFills or {}", "\n    ZeD_WorldWindow.floorFills[#ZeD_WorldWindow.floorFills + 1] = { id = id, fn = fn }\nend\n") or ""), "fills")
check("REACH: the hook found", ff ~= nil)
ZeD_WorldWindow = {}
if ff then ff() end
ZeD = {}
local asked
WithinArmsReach = { injectReachableItems = function(page) asked = page end }
support("WithinArmsReach.lua", "WithinArmsReach")
run("OnGameStart")
check("REACH: registered", #ZeD_WorldWindow.floorFills == 1)
ZeD_WorldWindow.floorFills[1].fn({ getPlayerNum = function() return 2 end }, {})
check("REACH: the mod's fill on the player's Floor, the loot side", asked and asked.player == 2 and asked.onCharacter == false)
run("OnGameStart")
check("REACH: once per id", #ZeD_WorldWindow.floorFills == 1)

-- ---------------------------------------------------------------------------
realPrint("-- HEATER")
local DB = readFile(Z .. "ZeD_Dashboard.lua") or ""
local hsrc = "local D = ...\n" .. (cut(DB, "local function _safe(", " end\n") or "") .. (cut(DB, "D.heaterHooks = D.heaterHooks or {}", "\n    end\nend\n") or "")
local hf = loadstring(hsrc, "heater")
check("HEATER: the hook found", hf ~= nil)
local D = {}
local cmd
sendClientCommand = function(_, mod, c, a) cmd = a end
if hf then
    local send = hf(D)   -- (returns nothing: the hook and _sendHeater are local; ask it through the table)
end
-- _sendHeater is local: run the cut chunk again returning it
local sf = loadstring(hsrc:gsub("\n$", "") .. "\nreturn _sendHeater", "heater2")
local sendHeater = sf and sf(D)
check("HEATER: the send found", type(sendHeater) == "function")
ZeD = { Dashboard = D }
ZombRand = function(n) return 2 end
local snd = {}
local running, batt = true, 0.5
local heaterMd = { active = false, temperature = 0 }
local V = { getPartById = function() return { getModData = function() return heaterMd end } end,
    playSound = function(_, s) snd[#snd + 1] = s end, isEngineRunning = function() return running end,
    isKeysInIgnition = function() return true end,   -- (turning it on asks for the engine or the key: c27-B3)
    getBatteryCharge = function() return batt end,
    getEmitter = function() return { playSound = function(_, s) snd[#snd + 1] = s; return 7 end,
        stopSound = function(_, h) snd[#snd + 1] = "stop" .. h end } end }
support("AuDmodMechanicSoundB42.lua", "AuDmodMechanicSoundB42")
check("HEATER: registered", #D.heaterHooks == 1)
if sendHeater then
    sendHeater({}, V, true, 8)
    check("HEATER: on: the knob's click and the fan", table.concat(snd, ",") == "HeatSelect3,HeaterVentil" and cmd.on == true and cmd.temp == 8)
    heaterMd.active, heaterMd.temperature, snd = true, 8, {}
    sendHeater({}, V, false, 8)
    check("HEATER: off, same knob: the fan stops", table.concat(snd, ",") == "stop7,HeaterVentilStop")
    heaterMd.active, snd = true, {}
    sendHeater({}, V, true, 16)
    check("HEATER: the knob alone", table.concat(snd, ",") == "HeatSelect3")
    heaterMd.active, heaterMd.temperature, snd, running = false, 16, {}, false
    sendHeater({}, V, true, 16)
    check("HEATER: engine off, no fan", #snd == 0)
end

-- ---------------------------------------------------------------------------
realPrint("-- BEAMS")
local DX = readFile(Z .. "ZeD_DashExtras.lua") or ""
local bsrc = cut(DX, "local function ihHigh(vehicle)", "\nend\n")
local bf = bsrc and loadstring(bsrc .. "return ihHigh", "beams")
check("BEAMS: the test found", bf ~= nil)
check("BEAMS: on with the mod, read each frame", has(DX, 'X.ihOn = type(ImmersiveHeadlights) == "table"') and has(DX, "if ok then st.lowBeam = not hi"))
if bf then
    local ih = bf()
    local car = { getId = function() return 5 end }
    local high = false
    ImmersiveHeadlights = { isHigh = function() return high end, cl = { flashUntil = {}, cars = {} } }
    check("BEAMS: low", ih(car) == false)
    high = true
    check("BEAMS: high", ih(car) == true)
    high = false
    ImmersiveHeadlights.cl.flashUntil[5] = NOW + 300
    check("BEAMS: a flash", ih(car) == true)
    ImmersiveHeadlights.cl.flashUntil[5] = NOW - 1
    check("BEAMS: the flash over", ih(car) == false)
    ImmersiveHeadlights.cl.cars[5] = { nepHigh = true }
    check("BEAMS: Nepenthe's high beams under its care", ih(car) == true)
end

-- ---------------------------------------------------------------------------
realPrint("-- SKILLS")
local SK = readFile(Z .. "SkillsTab.lua") or ""
local gsrc = cut(SK, "local _mg, _mgFn = nil, nil", "\n    _mg = by\n    return by\nend\n")
local gf = gsrc and loadstring(gsrc .. "return modGroups, function() _mg, _mgFn = nil, nil end", "groups")
check("SKILLS: found", gf ~= nil)
check("SKILLS: gatherData files each skill by it", has(SK, "if mg then parentType = mg[tostring(perk:getId())] end")
    and has(SK, "if parentType and parentType ~= Perks.None and not hiddenPerk(perk) then"))
if gf then
    local function perk(id) return { getId = function() return id end } end
    local CRAFT, TECH, INTEG = { n = "Crafting" }, { n = "Technology" }, { n = "Integrity" }
    local owner = nil
    ZeD = { StepAside = { ownerOfFn = function(fn) return owner end } }
    ISCharacterInfo = { loadPerk = function(self) return { [CRAFT] = { perk("Woodwork"), perk("Science") }, [INTEG] = { perk("Insanity") } } end }
    local mg, reset = gf()
    check("SKILLS: the game's own, nothing", mg() == nil)
    reset()
    owner = { id = "ScienceSkillCategory" }
    local g = mg()
    check("SKILLS: a mod's: its groups", g and g.Science == CRAFT and g.Woodwork == CRAFT and g.Insanity == INTEG and g.Side_L == nil)
    check("SKILLS: asked once", mg() == g)
    reset()
    ISCharacterInfo.loadPerk = function(self) return self.char:getPerks() end
    local n = quiet(function() check("SKILLS: a mod's that fails on the stand-in: ZeD's own", mg() == nil) end)
    check("SKILLS: and says so", n == 1)
end

-- ---------------------------------------------------------------------------
realPrint("-- VOIP")
local RT = readFile(Z .. "RadioTab.lua") or ""
check("VOIP: the Radio tab says what is on screen", has(RT, "ZeD.RadioTab.onScreen[win._playerObj or 0] = { entry = current, at = getTimestampMs() }"))
ZeD = { RadioTab = { onScreen = {} } }
BetterVoip = { openWorldRadioDD = nil }
local ME = {}
getPlayer = function() return ME end
support("BetterVoip.lua", "BetterVoip")
local function dd(on) return { getIsTurnedOn = function() return on end } end
local SET = dd(true)
ZeD.RadioTab.onScreen[ME] = { entry = { kind = "world", deviceData = SET }, at = NOW }
run("OnTick")
check("VOIP: the set in the room is the mod's", BetterVoip.openWorldRadioDD == SET)
NOW = NOW + 600
run("OnTick")
check("VOIP: off screen, let go", BetterVoip.openWorldRadioDD == nil)
local OTHER = dd(true)
BetterVoip.openWorldRadioDD = OTHER
run("OnTick")
check("VOIP: the game's own window's set is left alone", BetterVoip.openWorldRadioDD == OTHER)
ZeD.RadioTab.onScreen[ME] = { entry = { kind = "equipped", deviceData = dd(true) }, at = NOW }
BetterVoip.openWorldRadioDD = nil
run("OnTick")
check("VOIP: one in hand is the mod's own business", BetterVoip.openWorldRadioDD == nil)
ZeD.RadioTab.onScreen[ME] = { entry = { kind = "world", deviceData = dd(false) }, at = NOW }
run("OnTick")
check("VOIP: a set turned off, not", BetterVoip.openWorldRadioDD == nil)

-- ---------------------------------------------------------------------------
realPrint("-- TRUCK: Trucksmith's part names (the BRDM-2's)")
ZeD = {}
getText = function(k) return k == "IGUI_BRDM2SeatGunner" and "Gunner seat" or k end
local truckCfg = { mechanics = { partNames = { SeatRearLeft = "IGUI_BRDM2SeatGunner", Muffler = "IGUI_Missing_Key" } } }
Trucksmith = { feature = function(v, key) return v.brdm and truckCfg[key] or nil end }
support("Trucksmith.lua", "Trucksmith")
local nh = ZeD.MechanicsTab and ZeD.MechanicsTab.nameHooks and ZeD.MechanicsTab.nameHooks[1]
check("TRUCK: a name hook", type(nh) == "function")
if nh then
    check("TRUCK: the vehicle's own name", nh("SeatRearLeft", { brdm = true }, "Rear Left Seat") == "Gunner seat")
    check("TRUCK: a key with no words, the game's", nh("Muffler", { brdm = true }, "Muffler") == nil)
    check("TRUCK: another part, the game's", nh("Engine", { brdm = true }, "Engine") == nil)
    check("TRUCK: another vehicle, the game's", nh("SeatRearLeft", {}, "Rear Left Seat") == nil)
end

realPrint("v12_eight_mods_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
