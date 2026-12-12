-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AuDmodMechanicSoundB42.lua
-- ============================================================================
-- SUPPORT FOR MECHANIC SOUND (mod id AuDmodMechanicSoundB42, Workshop 3782604022). Client.
--
-- The mod gives the car's heater sounds in the game's heater window
-- (ISVehicleACUI): a click as the knob turns (HeatSelect1..4) and the fan
-- starting or stopping on OK (HeaterVentil, HeaterVentilStop) while the engine
-- runs and the battery has charge. ZeD's dash works the heater itself, so its
-- buttons made no sound. (Its other sounds, on the repair and part actions,
-- come from the game's actions and play under ZeD as they are.)
--   * ZeD's heater buttons make the same sounds, from the car, on the same
--     rules (ZeD.Dashboard.addHeaterHook): the knob's click when the
--     temperature moves, the fan when the heater goes on or off. The fan's
--     sound is the mod's own handle (ADDsoundMecanic_Heater), so the game's
--     window and ZeD's dash stop each other's.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "AuDmodMechanicSoundB42"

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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.AuDmodMechanicSoundB42 = S

--- The sounds for one change of the heater, as the mod plays them in the game's window.
function S.onHeater(chr, v, wasOn, on, oldTemp, temp)
    if not v then return end
    -- the knob: its click (the mod's changeKnob)
    if temp ~= oldTemp then v:playSound("HeatSelect" .. (ZombRand(4) + 1)) end
    -- the fan: on or off with the engine running and the battery charged (the mod's onClick, OK)
    if on == wasOn then return end
    if not (v:isEngineRunning() and v:getBatteryCharge() > 0) then return end
    local em = v:getEmitter()
    if on then
        ADDsoundMecanic_Heater = em:playSound("HeaterVentil")
    else
        if ADDsoundMecanic_Heater and ADDsoundMecanic_Heater ~= 0 then em:stopSound(ADDsoundMecanic_Heater) end
        ADDsoundMecanic_Heater = em:playSound("HeaterVentilStop")
    end
end

if ZeD.Dashboard and ZeD.Dashboard.addHeaterHook then
    ZeD.Dashboard.addHeaterHook(MOD_ID, S.onHeater)
elseif Events and Events.OnGameStart then
    Events.OnGameStart.Add(function()
        if ZeD.Dashboard and ZeD.Dashboard.addHeaterHook then ZeD.Dashboard.addHeaterHook(MOD_ID, S.onHeater) end
    end)
end
