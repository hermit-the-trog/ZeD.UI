-- ZeDUI/tools/qa/radio_frequency_manager_sim.lua  (1.2, Dec 11 2026): Radio Frequency Manager's Open RFM as a row in
-- ZeD's Radio tab (ZeD_RadioExtras.lua's RX.addRow / RX.modRows, ModSupport/RadioFrequencyManager.lua, RadioTab.lua),
-- no game running. A stand-in for the mod's KaldoRFM_UI.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/radio_frequency_manager_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local TOGGLES
local function fresh(active, withMod)
    PRINTED, TOGGLES = {}, 0
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getFilenameOfClosure = function() return nil end
    getTimestampMs = function() return 0 end
    getText = function(k) return k == "UI_KRFM_OpenRfm" and "Open RFM" or k end
    Events = { OnGameStart = { Add = function() end } }
    ZeD = {}
    KaldoRFM_UI = nil
    if withMod then KaldoRFM_UI = { toggle = function() TOGGLES = TOGGLES + 1 end } end
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_RadioExtras.lua", "ModSupport/RadioFrequencyManager.lua" }) do
        assert(loadfile(ROOT .. f))()
    end
    return ZeD.RadioExtras
end
local function set(tv, noTx)
    return {}, { getIsTelevision = function() return tv == true end, isNoTransmit = function() return noTx == true end }
end

local RX = fresh({ "ZeD_UI" })
ok(type(RX.addRow) == "function" and type(RX.modRows) == "function", "RX.addRow and RX.modRows exist")
ok(RX.rows and #RX.rows == 0, "no mod: no row registered")
ok(RX.modRows(set()) == nil, "no mod: no rows")

RX = fresh({ "ZeD_UI", "Kaldo_RadioFrequencyManagerB42" }, true)
local rows = RX.modRows(set())
ok(rows and #rows == 1 and rows[1].label == "Open RFM", "a radio: the mod's row in its own words", rows and rows[1] and rows[1].label)
rows[1].press()
ok(TOGGLES == 1, "a press opens the mod's window")
ok(RX.modRows(set(true)) == nil, "a TV: none (as the mod's box)")
ok(RX.modRows(set(false, true)) == nil, "a set that cannot transmit, the CD player: none")

-- the mod's error on a press: caught, said once
KaldoRFM_UI.toggle = function() error("boom") end
rows = RX.modRows(set())
for _ = 1, 2 do rows[1].press() end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("RadioExtras: row Kaldo", 1, true) then said = said + 1 end end
ok(said == 1, "a press that fails is said once", said)
ok(RX.modRows(set()) ~= nil, "... and the row is there till the third")
rows[1].press()
ok(RX.modRows(set()) == nil, "after three, left alone")

-- the wiring: the Radio tab's Channels block takes the rows, its count stays the channels'
local rt = slurp(ROOT .. "RadioTab.lua")
ok(rt:find("RX.modRows(dev, dd, win._playerObj)", 1, true) and rt:find("d.presetsN or #d.presets", 1, true),
   "the Radio tab adds the rows after the channels")

print = realPrint
print(string.format("radio_frequency_manager_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
