-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/BetterWalkieTalkies.lua
-- ============================================================================
-- SUPPORT FOR BETTER WALKIE TALKIES (mod id BetterWalkieTalkies, Workshop
-- 3779480293). Client.
--
-- The mod draws a small battery on each walkie-talkie in the game's hotbar
-- (ISHotbar.render): its charge in green, amber at 20% or less, red at 10% or
-- less, the outline brighter on the walkie that is on. Under ZeD the game's
-- hotbar is hidden under ZeD's belt, so the battery never shows. ZeD's belt
-- already shows a walkie's battery as the strip under it (ten cells, ZeD.ItemMeter's
-- "uses") and lights its lamp while it is on; this file gives that strip the
-- mod's colors by the mod's own limits, through the belt's general hook
-- ZeD.Belt.addMeter: ZeD's own status colors (ZeD.T.positive, warning, danger,
-- read fresh each frame, so they follow the theme), on a slot and in a hand.
-- The mod's option "Show battery indicator" off leaves the strip as ZeD draws
-- it. The mod's low battery beeps (its OnTick) play under ZeD as they are.
-- (The mockup: ZeDUI/mockups/v12_walkie_battery.png, Hermit, Dec 12 2026:
-- "Build both".)
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "BetterWalkieTalkies"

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

require "ZeD/ZeD_Belt"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.BetterWalkieTalkies = S

local LOW, CRITICAL = 0.20, 0.10          -- (the mod's own: DISPLAY_LOW_POWER, DISPLAY_CRITICAL_POWER)
local KEEP_MS = 250                       -- (a reading is kept a quarter second, as the belt's own meters are)
S.LOW, S.CRITICAL = LOW, CRITICAL

-- the mod's client options (its module, loaded by the game with its files; nil before)
local opts = nil
local function showing()
    if not opts then
        local ok, m = pcall(require, "BetterWalkieTalkies/ClientOptions")
        if ok and type(m) == "table" then opts = m end
    end
    local box = opts and opts.ShowBatteryIndicator
    if not box or not box.getValue then return true end
    local ok, v = pcall(box.getValue, box)
    return not ok or v == true
end

local function call(o, m)
    local f = o and o[m]
    if not f then return nil end
    local ok, v = pcall(f, o)
    if ok then return v end
    return nil
end

-- the charge of a walkie as the mod reads one (a portable two-way radio on batteries), or nil for anything else
function S.charge(item)
    if not item or not instanceof(item, "Radio") then return nil end
    local dd = call(item, "getDeviceData")
    if not dd or not call(dd, "getIsPortable") or not call(dd, "getIsTwoWay") or not call(dd, "getIsBatteryPowered") then return nil end
    local p = call(dd, "getHasBattery") and (tonumber(call(dd, "getPower")) or 0) or 0
    return math.max(0, math.min(1, p))
end

-- the strip's color for a charge, in the mod's three bands
function S.color(T, f)
    if f <= CRITICAL then return T.danger end
    if f <= LOW then return T.warning end
    return T.positive
end

-- [item] = { at, f }. The game's Lua ignores weak keys (__mode), so the table counts its entries and starts over past
-- 64 (the belt asks for at most its slots and two hands)
local kept, nKept = {}, 0
local MAX_KEPT = 64
function S.meter(item, where)
    if item == nil or not showing() then return nil end
    local now = getTimestampMs()
    local k = kept[item]
    if not k or now - k.at >= KEEP_MS then
        if not k then
            nKept = nKept + 1
            if nKept > MAX_KEPT then kept, nKept = {}, 1 end
        end
        k = { at = now, f = S.charge(item) }
        kept[item] = k
    end
    if k.f == nil then return nil end
    return k.f, S.color(ZeD.T, k.f)
end

if ZeD.Belt and ZeD.Belt.addMeter then
    ZeD.Belt.addMeter(MOD_ID, S.meter)
end
