-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/VehicleClaims.lua
-- ============================================================================
-- SUPPORT FOR LEMON'S VEHICLE CLAIMS (mod id VehicleClaims4220MP, Workshop
-- 3775276785). Client.
--
-- The mod widens the game's dash with a claim button and the claim's time left
-- (days:hours:minutes). ZeD's dash stands in for the game's, so the time left
-- was gone. Here it is a mark on ZeD's plate (a padlock and the time, on the
-- top edge) and, on the simple dash, a "Claim Remaining" readout (the mod's own
-- words). The mod's state is the game's parked dash's: the mod works it out in
-- that dash's prerender, which does not run while it is parked, so ZeD asks
-- the mod's own Dashboard.refreshState for it once every READ_MS and counts
-- down between. Claim and unclaim stay on the vehicle wheel, as the mod has them.
-- ============================================================================

local MOD_ID = "VehicleClaims4220MP"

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

require "ZeD/ZeD_Dashboard"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.VehicleClaims = S

local READ_MS = 1000
local FAILS = 3
local fails, said = 0, false
local readAt = setmetatable({}, { __mode = "k" })   -- [the game's dash] = when last asked

local function modDash()
    local VC = VehicleClaims
    return type(VC) == "table" and type(VC.Dashboard) == "table" and VC.Dashboard or nil
end

-- { text = "02:13:45" } while the player's car is claimed, else nil
function S.state(chr, vehicle)
    if fails >= FAILS or not chr or not vehicle then return nil end
    local MD = modDash()
    if not MD or not MD.refreshState or not getPlayerVehicleDashboard then return nil end
    local ok, r = pcall(function()
        local vd = getPlayerVehicleDashboard(chr:getPlayerNum())
        if not vd or vd.vehicle ~= vehicle then return nil end
        local now = getTimestampMs()
        local at = readAt[vd]
        if not at or now - at >= READ_MS or now < at then
            readAt[vd] = now
            MD.refreshState(vd)
        end
        if vd.vcDashboardClaimed ~= true then return nil end
        local base = vd.vcCountdownBaseMs
        local left = nil
        if base then
            left = base
            if vd.vcCountdownFrozen ~= true then
                left = math.max(0, base - math.max(0, now - (vd.vcCountdownAnchorMs or now)))
            end
        end
        return { text = MD.formatRemainingMs(left) }
    end)
    if ok then return r end
    fails = fails + 1
    if not said then said = true; print("[ZeD] VehicleClaims: " .. tostring(r)) end
    return nil
end

function S.cell(st)
    local MD = modDash()
    return (MD and MD.LABEL) or "Claim Remaining", st.text
end

-- the plate's mark, in plate pixels, 5 tall as the edge's words: a padlock (7 wide), then the time
local LOCK = { 1, 0, 5, 1,  1, 1, 1, 1,  5, 1, 1, 1,  0, 2, 7, 1,  0, 3, 3, 1,  4, 3, 3, 1,  0, 4, 7, 1 }
S.LOCK = LOCK
function S.mark(cv, x, y, ink, shadow, st)
    local P = ZeD.Px
    if not P then return 0 end
    if shadow then P.rects(cv, LOCK, P.color(shadow), 1, x + 1, y + 1) end
    P.rects(cv, LOCK, ink, 1, x, y)
    return 10 + (P.text(cv, st.text, x + 10, y, ink, "35", 1, "l", nil, shadow) or 0)
end

local Dash = ZeD.Dashboard
if Dash and Dash.addExtra then
    Dash.addExtra(MOD_ID, { state = S.state, cell = S.cell, mark = S.mark })
    print("[ZeD] ModSupport: Vehicle Claims' time left on ZeD's dash")
end
