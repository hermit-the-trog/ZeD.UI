-- ZeDUI/tools/qa/mech_spread_sim.lua  (Dec 2 2026): the car figure's columns spread across the box, no game running.
-- MechanicsTab.lua's MT.figGroup, MT.figGroups and MT.figSpread run against the installed MechFigs.lua (Hermit: "Space
-- the columns out so they fill the horizontal space"):
--   at 4K (box 357 wide, zoom 2) a car with Roadworthy's parts sets four groups (its column, the left column, the car,
--   the right column), the first flush left, the last flush right, the gaps equal (about 25 px); without the mod three,
--   further apart; every part sorts to its group; a box too narrow for the baked gaps keeps the baked layout; a trailer
--   keeps the game's layout.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mech_spread_sim.lua
-- It prints FAIL lines and a last line "mech_spread_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mech_spread_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

ZeD = {}
dofile(ROOT .. "42/media/lua/client/ZeD/MechFigs.lua")
local F = ZeD.MechFigs
-- the spread's functions, cut out of the tab (it needs the game to load whole)
local src = assert(io.open(ROOT .. "42/media/lua/client/ZeD/MechanicsTab.lua", "rb")):read("*a")
local chunk = string.match(src, "(local FIG_ORDER.-)\r?\nlocal function drawFigure")
check("the spread's code is in the tab", chunk ~= nil)
MT = {}
assert(loadstring("local MT = MT\n" .. (chunk or "")))()

-- every part sorts to its group
local want = { rdo_radiator = "rdo", rdo_oilfilter = "rdo", engine = "left", battery = "left",
    suspension_front_left = "left", brake_rear_left = "left", gastank = "right", muffler = "right",
    suspension_rear_right = "right", brake_front_right = "right", base = "car", hood = "car",
    door_front_left = "car", wheel_front_left = "car", window_front_right = "car", headlight_left = "car",
    seat_front_left = "car", seat_rear_right = "car", taillight_left = "car", trunkdoor = "car", radio = "car" }
for n, g in pairs(want) do check(n .. " is in the " .. g .. " group", MT.figGroup(n) == g, MT.figGroup(n)) end

local fx, fw, sc = 100, 357, 2
for _, b in ipairs({ "4door_", "suv_", "van_", "truck_", "sportscar_", "racecar_", "offroad_", "smallcar_", "stationwagon_" }) do
    local G = MT.figGroups(F, b)
    check(b .. ": four groups", G and G.rdo and G.left and G.car and G.right)
    for _, rdo in ipairs({ true, false }) do
        local tag = b .. (rdo and " with Roadworthy" or " without")
        local sp = MT.figSpread(F, b, sc, fx, fw, rdo)
        check(tag .. ": spread at 4K", sp ~= nil)
        if sp and G then
            local order = rdo and { "rdo", "left", "car", "right" } or { "left", "car", "right" }
            check(tag .. ": the Roadworthy column only with the mod", (sp.rdo ~= nil) == rdo)
            check(tag .. ": first flush left", sp[order[1]] == fx, sp[order[1]])
            local last = order[#order]
            local r = sp[last] + (G[last].x1 - G[last].x0) * sc
            check(tag .. ": last flush right", math.abs(r - (fx + fw)) <= 1, r)
            local gaps = {}
            for i = 2, #order do
                local a, c = order[i - 1], order[i]
                gaps[#gaps + 1] = sp[c] - (sp[a] + (G[a].x1 - G[a].x0) * sc)
            end
            local lo, hi = math.huge, -math.huge
            for _, g in ipairs(gaps) do lo = math.min(lo, g); hi = math.max(hi, g) end
            check(tag .. ": equal gaps", hi - lo <= 2, table.concat(gaps, " "))
            if rdo then check(tag .. ": gaps about 25 px", lo >= 20 and hi <= 32, table.concat(gaps, " ")) end
        end
    end
end
-- too narrow: the baked layout
local U = F.unions["4door_"]
check("a box just the figure's width keeps the baked layout", MT.figSpread(F, "4door_", sc, fx, U.w * sc, true) == nil)
check("at 1x in a 1080p box it spreads", MT.figSpread(F, "4door_", 1, fx, 200, true) ~= nil)
-- a trailer
check("a trailer keeps the game's layout", MT.figSpread(F, "utilitytrailer_", sc, fx, fw, false) == nil)

print("mech_spread_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
