-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/NitroBooster.lua
-- ============================================================================
-- SUPPORT FOR NITRO BOOSTER & GAS THRUSTERS (mod id NitroBooster, Workshop
-- 3822785865). Client.
--
-- The mod puts a nitro button on the game's car dash (NitroDashButton, on
-- ISVehicleDashboard): it glows when the nitro is ready, lights while it fires
-- and darkens from the top while it recharges; a click fires it, as W pressed
-- twice does. Under ZeD the game's dash is hidden under ZeD's, so the button
-- never shows. This file puts its state on ZeD's dash, through the dash's
-- general hook ZeD.Dashboard.addExtra, for the driver (only the driver can fire):
--   * the pixel dashes: a mark on the plate's top edge, left end: the mod's word
--     NITRO and ten blocks, green while it is ready, blue while it fires (the
--     word too), and while it recharges the blocks fill back up in the edge's
--     ink, the empty ones faint;
--   * the simple dash: one item in its Readouts row, "Nitro: Ready", "Nitro:
--     Firing" or how far it has filled back ("Nitro: 40%").
-- Firing stays the mod's own: W twice. Where the mod cannot fire at all (its
-- Lua-only mode turned off and its Java part not loaded) nothing is shown.
-- The numbers are the mod's own, read through its public functions
-- (NitroBooster.available, isActive, getCooldownRatio) every frame; ZeD stores
-- nothing. (The mockup: ZeDUI/mockups/v12_nitro_mark.png, Hermit, Dec 12 2026:
-- "Build both".)
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "NitroBooster"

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

require "ZeD/Tr"
pcall(require, "ZeD/ZeD_Dashboard")      -- (the dash's hook; the file loads without it)

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.NitroBooster = S

local WORD = "NITRO"                      -- (the mod's own word for it, as its button's label)
local NAME = "Nitro"
local GREEN, BLUE = "#58d858", "#5ab0ff"  -- (the dash's own green lamp; the blue of the mod's button's glow)
S.WORD, S.GREEN, S.BLUE = WORD, GREEN, BLUE

-- this frame's state for the driver: { what = "ready" | "fire" | "cool", back = 0..1 (how far it has filled back) },
-- or nil (a passenger, the mod unable to fire, or the mod's functions missing)
function S.state(chr, vehicle, driver)
    if not driver or not vehicle then return nil end
    local N = NitroBooster
    if type(N) ~= "table" or type(N.available) ~= "function" or type(N.getCooldownRatio) ~= "function" then return nil end
    if not N.available() then return nil end
    if type(N.isActive) == "function" and N.isActive(vehicle) then return { what = "fire", back = 0 } end
    local left = tonumber(N.getCooldownRatio(vehicle)) or 0
    if left > 0 then return { what = "cool", back = math.max(0, math.min(1, 1 - left)) } end
    return { what = "ready", back = 1 }
end

-- the simple dash's readout: "Nitro: Ready"
function S.cell(st)
    if st.what == "ready" then return NAME, ZeD.tr("UI_ZeD_Nitro_Ready") end
    if st.what == "fire" then return NAME, ZeD.tr("UI_ZeD_Nitro_Firing") end
    return NAME, tostring(math.floor(st.back * 100)) .. "%"
end

-- the blocks lit: all ten ready or firing; while it recharges, those filled back (rounded down: full only when ready)
function S.lit(st)
    if st.what == "cool" then return math.min(9, math.floor(st.back * 10)) end
    return 10
end

-- the plate's mark, in plate pixels, 5 tall as the edge's words: the word, then ten blocks of 2 with a gap of 1
function S.mark(cv, x, y, ink, shadow, st)
    local P = ZeD.Px
    if not P then return 0 end
    local sh = shadow and P.color(shadow) or nil
    local word = (st.what == "fire") and P.color(BLUE) or ink
    local w = P.text(cv, WORD, x, y, word, "35", 1, "l", nil, shadow) or 0
    local bar = ink
    if st.what == "ready" then bar = P.color(GREEN) elseif st.what == "fire" then bar = P.color(BLUE) end
    local lit = S.lit(st)
    local bx = x + w + 3
    for i = 0, 9 do
        if i < lit then
            if sh then P.rect(cv, bx + i * 3 + 1, y + 1, 2, 5, sh) end
            P.rect(cv, bx + i * 3, y, 2, 5, bar)
        else
            P.rect(cv, bx + i * 3, y, 2, 5, ink, 0.3)
        end
    end
    return w + 3 + 29
end

local Dash = ZeD.Dashboard
if Dash and Dash.addExtra then
    Dash.addExtra(MOD_ID, { state = S.state, cell = S.cell, mark = S.mark })
end
