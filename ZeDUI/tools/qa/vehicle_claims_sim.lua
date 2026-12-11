-- ZeDUI/tools/qa/vehicle_claims_sim.lua  (1.2, Dec 11 2026): Lemon's Vehicle Claims' time left on ZeD's dash
-- (ModSupport/VehicleClaims.lua through ZeD.Dashboard.addExtra), no game running. Stand-ins for the mod's
-- VehicleClaims.Dashboard and the game's parked dash.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/vehicle_claims_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local CLOCK, EXTRA, REFRESHES, VD
local car = {}
local chr = { getPlayerNum = function() return 0 end }
local function fresh(active, withMod)
    CLOCK, EXTRA, REFRESHES = 10000, nil, 0
    VD = { vehicle = car }
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getTimestampMs = function() return CLOCK end
    getPlayerVehicleDashboard = function() return VD end
    ZeD = { Dashboard = { addExtra = function(id, spec) EXTRA = spec end } }
    VehicleClaims = nil
    if withMod then
        VehicleClaims = { Dashboard = { LABEL = "Claim Remaining",
            refreshState = function(vd)
                REFRESHES = REFRESHES + 1
                if vd._claimed and not vd.vcDashboardClaimed then   -- (bound once, as the mod binds a claim's row)
                    vd.vcCountdownBaseMs, vd.vcCountdownAnchorMs = 3600000, CLOCK
                end
                vd.vcDashboardClaimed = vd._claimed
                vd.vcCountdownFrozen = vd._frozen
            end,
            formatRemainingMs = function(ms)
                if ms == nil then return "--:--:--" end
                local m = math.ceil(ms / 60000)
                return string.format("%02d:%02d:%02d", math.floor(m / 1440), math.floor((m % 1440) / 60), m % 60)
            end } }
    end
    assert(loadfile(ROOT .. "ModSupport/VehicleClaims.lua"))()
    return ZeD.ModSupport and ZeD.ModSupport.VehicleClaims
end

fresh({ "ZeD_UI" })
ok(EXTRA == nil, "no mod: nothing on the dash")

local S = fresh({ "ZeD_UI", "VehicleClaims4220MP" }, true)
ok(EXTRA and EXTRA.state and EXTRA.cell and EXTRA.mark, "the mod on: a dash extra with a readout and a mark")
ok(EXTRA.state(chr, car) == nil, "an unclaimed car: nothing")
VD._claimed = true
CLOCK = CLOCK + 1000
local st = EXTRA.state(chr, car)
ok(st and st.text == "00:01:00", "a claimed car: the time left", st and st.text)
local name, text = EXTRA.cell(st)
ok(name == "Claim Remaining" and text == "00:01:00", "the simple dash's readout in the mod's words", name)
CLOCK = CLOCK + 600
st = EXTRA.state(chr, car)
ok(REFRESHES == 2, "the mod asked once a second, not every frame", REFRESHES)
CLOCK = CLOCK + 300 + 59 * 60000 - 900
st = EXTRA.state(chr, car)
ok(st.text == "00:00:01", "counted down between reads", st.text)
ok(EXTRA.state(chr, {}) == nil, "another car than the dash's: nothing")

-- the mark draws a padlock and the time, and says how wide it is
ZeD.Px = { color = function(c) return c end, rects = function() end,
    text = function(_, t) return #t * 4 - 1 end }
ok(EXTRA.mark({}, 0, 0, "ink", "#101010", { text = "02:13:45" }) == 10 + 31, "the mark: padlock then the time")

-- the mod's errors: said once, left alone after three
VehicleClaims.Dashboard.refreshState = function() error("boom") end
for _ = 1, 5 do CLOCK = CLOCK + 2000; EXTRA.state(chr, car) end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("[ZeD] VehicleClaims: ", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)
VehicleClaims.Dashboard.refreshState = function() REFRESHES = REFRESHES + 100 end
local n = REFRESHES
CLOCK = CLOCK + 5000
EXTRA.state(chr, car)
ok(REFRESHES == n, "after three errors nothing is asked")

print = realPrint
print(string.format("vehicle_claims_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
