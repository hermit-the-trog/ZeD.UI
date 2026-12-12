-- ZeD-UI/42/media/lua/client/ZeD/MechModPicture.lua
-- ============================================================================
-- A VEHICLE MOD'S OWN SERVICE PICTURE ON THE MECHANICS TAB (client; Dec 11 2026, 1.2)
-- ZeD draws its own pixel figure for the game's vehicles (MechFigs). A modded
-- vehicle that ZeD has no figure for showed an empty space where the game's
-- mechanics window shows the vehicle's picture: the mod's own overlay images
-- (ISCarMechanicsOverlay.CarList, most vehicle packs) or a picture the mod
-- draws itself (a wrapped ISVehicleMechanics.renderCarOverlay: Bonneville
-- Bobber's service diagram). Here the game's renderCarOverlay is run on a
-- stand-in for the game's window, its drawing moved and scaled into ZeD's box:
--   - the game's window draws in about OW x OH; one scale k keeps its shape
--   - condition colors are ZeD's (Atoms.statusColor), the game's blink on a
--     missing part is held steady, and there are no tooltips or hover
--   - words only where they stay readable (k >= TEXT_K), in ZeD's data font and
--     body text; words the mod colors by condition get a status pixel before
--     them; a dark backing the mod puts behind them is ZeD's raised surface
-- Shown once the vehicle is inspected, as ZeD's own figure's conditions are.
-- A vehicle whose picture draws nothing keeps the empty space as before (told
-- once per vehicle script). A mod's error is caught and said once; after FAILS
-- the pictures are left alone.
-- Test: ZeDUI/tools/qa/mech_mod_picture_sim.lua
-- ============================================================================

require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.MechModPicture = ZeD.MechModPicture or {}
local MP = ZeD.MechModPicture

local OW, OH = 290, 600     -- the game's window's picture area (CarList x 10, its images 263 x 600)
local WANT_H = 420          -- design px: the box's height for a picture, so k is 0.7 where the width allows
local TEXT_K = 0.7
local FAILS = 3

local fails, said = 0, false
local drewFor = {}          -- [overlay name or script name] = true (draws) / false (draws nothing)
local modded = nil          -- is renderCarOverlay a mod's? (asked once a game)

local function modOverlay()
    if modded == nil then
        local ok, m = pcall(function()
            local fn = ISVehicleMechanics and ISVehicleMechanics.renderCarOverlay
            return type(fn) == "function" and ZeD.StepAside.ownerOfFn(fn) and true or false
        end)
        modded = ok and m or false
    end
    return modded
end

local function nameOf(v)
    local name = v:getScriptName()
    local sc = v:getScript()
    if sc and sc:getCarMechanicsOverlay() then name = sc:getCarMechanicsOverlay() end
    return name
end

-- the stand-in: the game's window's draw calls, moved by (ox, oy) and scaled by k into ZeD's panel
local P = { drew = false }
local function noop() end
local Stand = {}
Stand.__index = function(_, k) return Stand[k] or noop end
function Stand:getWidth() return OW end
function Stand:getHeight() return OH end
function Stand:getMouseX() return -1 end
function Stand:getMouseY() return -1 end
function Stand:isMouseOver() return false end
function Stand:isMouseOverPart() return false end
function Stand:renderCarOverlayTooltip() return false end
function Stand:getConditionRGB(cond)
    local c = ZeD.Atoms.statusColor((tonumber(cond) or 0) / 100)
    return { r = c.r, g = c.g, b = c.b }
end
local function X(x) return P.ox + (x or 0) * P.k end
local function Y(y) return P.oy + (y or 0) * P.k end
function Stand:drawTextureScaledUniform(t, x, y, scale, a, r, g, b)
    if not t then return end
    P.drew = true
    local s = (scale or 1) * P.k
    -- (the game's untinted base in ZeD's figure's dim; a part at ZeD's part strength, its missing blink held)
    if r == 1 and g == 1 and b == 1 then
        local d = ZeD.T.textDim
        P.panel:drawTextureScaled(t, X(x), Y(y), t:getWidth() * s, t:getHeight() * s, 0.7, d.r, d.g, d.b)
    else
        P.panel:drawTextureScaled(t, X(x), Y(y), t:getWidth() * s, t:getHeight() * s, 0.85, r, g, b)
    end
end
function Stand:drawTextureScaled(t, x, y, w, h, a, r, g, b)
    if not t then return end
    P.drew = true
    P.panel:drawTextureScaled(t, X(x), Y(y), w * P.k, h * P.k, a or 1, r or 1, g or 1, b or 1)
end
function Stand:drawTextureScaledAspect(t, x, y, w, h, a, r, g, b)
    if not t then return end
    P.drew = true
    P.panel:drawTextureScaledAspect(t, X(x), Y(y), w * P.k, h * P.k, a or 1, r or 1, g or 1, b or 1)
end
function Stand:drawTexture(t, x, y, a, r, g, b)
    if not t then return end
    P.drew = true
    P.panel:drawTextureScaled(t, X(x), Y(y), t:getWidth() * P.k, t:getHeight() * P.k, a or 1, r or 1, g or 1, b or 1)
end
function Stand:drawRect(x, y, w, h, a, r, g, b)
    P.drew = true
    local hi, lo = math.max(r or 0, g or 0, b or 0), math.min(r or 0, g or 0, b or 0)
    if hi <= 0.2 and hi - lo < 0.05 then   -- (a dark gray backing: ZeD's raised surface, which its text reads on)
        local s2 = ZeD.T.surf2
        a, r, g, b = s2.a or 1, s2.r, s2.g, s2.b
    end
    P.panel:drawRect(X(x), Y(y), w * P.k, h * P.k, a, r, g, b)
end
function Stand:drawRectBorder(x, y, w, h, a, r, g, b)
    P.drew = true
    P.panel:drawRectBorder(X(x), Y(y), w * P.k, h * P.k, a, r, g, b)
end
-- the condition color (ZeD's, from getConditionRGB) the mod drew words in, or nil
local STATUS = { "positive", "warning", "danger" }
local function statusOf(r, g, b)
    local T = ZeD.T
    for _, key in ipairs(STATUS) do
        local c = T[key]
        if c and math.abs(c.r - (r or 0)) + math.abs(c.g - (g or 0)) + math.abs(c.b - (b or 0)) < 0.01 then return c end
    end
    return nil
end
-- words in ZeD's body text; a condition's words with a status pixel before them, as ZeD's own rows
local function text(s, x, y, r, g, b, a, centre)
    if P.k < TEXT_K or s == nil then return end
    local T = ZeD.T
    local f, str, tc = T.fontF3, tostring(s), T.text
    local st = statusOf(r, g, b)
    local d = T.px(7)
    local lead = st and d + T.px(4) or 0
    local tx = X(x)
    if centre then tx = tx - math.floor((ZeD.TM:MeasureStringX(f, str) + lead) / 2) end
    if st then ZeD.Atoms.drawStatusDot(P.panel, tx, Y(y) + math.floor((ZeD.TM:getFontHeight(f) - d) / 2), st, d) end
    P.panel:drawText(str, tx + lead, Y(y), tc.r, tc.g, tc.b, tc.a or 1, f)
end
function Stand:drawText(s, x, y, r, g, b, a) text(s, x, y, r, g, b, a, false) end
function Stand:drawTextCentre(s, x, y, r, g, b, a) text(s, x, y, r, g, b, a, true) end

local stand = setmetatable({}, Stand)

--- Draw the vehicle's own picture into (fx, fy, fw, fh max); the height it used, or nil (none: keep the empty space).
function MP.draw(panel, fx, fy, fw, fh, v, chr)
    if fails >= FAILS or not v or not ISVehicleMechanics or not ISVehicleMechanics.renderCarOverlay then return nil end
    local key = nameOf(v)
    if drewFor[key] == false then return nil end
    local OV = ISCarMechanicsOverlay
    if not (OV and OV.CarList and OV.CarList[key]) and not modOverlay() then return nil end
    local T = ZeD.T
    local k = math.min(fw / OW, math.max(fh, T.px(WANT_H)) / OH)
    local w, h = math.floor(OW * k), math.floor(OH * k)
    P.panel, P.k, P.ox, P.oy, P.drew = panel, k, fx + math.floor((fw - w) / 2), fy, false
    stand.vehicle, stand.chr, stand.playerNum = v, chr, chr and chr:getPlayerNum() or 0
    stand.tooltip, stand.context, stand.hidetooltip = false, false, true
    local ok, err = pcall(ISVehicleMechanics.renderCarOverlay, stand)
    P.panel = nil
    if not ok then
        fails = fails + 1
        if not said then said = true; print("[ZeD] MechModPicture: " .. tostring(key) .. ": " .. tostring(err)) end
        return nil
    end
    if drewFor[key] == nil then drewFor[key] = P.drew end
    return P.drew and h or nil
end

if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function() modded, drewFor = nil, {} end)
end
