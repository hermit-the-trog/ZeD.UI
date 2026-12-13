-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/SpiffophonicSoundB42.lua
-- ============================================================================
-- SUPPORT FOR SPIFFOPHONIC SOUND (mod id SpiffophonicSoundB42, Workshop
-- 3796779454). Client.
--
-- The mod gives a radio's buttons their own sounds (the switch, play and stop,
-- mute, a disc, tape, battery or headphones in and out), from the buttons of
-- the game's radio window. ZeD's radios work without that window, so they were
-- silent. Each press on a ZeD radio (ZeD_RadioOps.lua, O.listen) now calls the
-- mod's own button function with a stand-in for the window: it picks and plays
-- its sound for that set, and the game's half of it stops at the stand-in, as
-- ZeD has done the work already. The mod's sandbox switches count: turned off,
-- its functions are not there and the game's do nothing here.
--
-- Test: ZeDUI/tools/qa/spiffophonic_sim.lua
-- ============================================================================

local MOD_ID = "SpiffophonicSoundB42"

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

require "ZeD/ZeD_RadioOps"
require "RadioCom/RadioWindowModules/RWMPower"
require "RadioCom/RadioWindowModules/RWMMedia"
require "RadioCom/RadioWindowModules/RWMVolume"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.SpiffophonicSoundB42 = S

local function no() return false end
local BAR = { setEnableControls = no }
local DISC = { getWorldItem = no }

-- the press, as the mod's functions take it (looked up now: the mod puts them in as the game starts)
local CALLS = {
    ToggleOnOff     = function(w) RWMPower.toggleOnOff(w) end,
    TogglePlayMedia = function(w) RWMMedia.togglePlayMedia(w) end,
    MuteVolume      = function(w) RWMVolume.onSpeakerButton(w, true) end,
    UnMuteVolume    = function(w) RWMVolume.onSpeakerButton(w, false) end,
    mediaIn         = function(w) RWMMedia.addMediaAux(w, DISC) end,
    mediaOut        = function(w) RWMMedia.removeMedia(w) end,
    batteryIn       = function(w) RWMPower.addBattery(w, {}) end,
    batteryOut      = function(w) RWMPower.removeBattery(w) end,
    phonesIn        = function(w) RWMVolume.addHeadphone(w, {}) end,
    phonesOut       = function(w) RWMVolume.removeHeadphone(w) end,
}

local function typeOf(dev)
    for _, k in ipairs({ "VehiclePart", "InventoryItem" }) do
        if instanceof(dev, k) then return k end
    end
    return "IsoObject"
end

function S.press(what, chr, dev, dd)
    local call = CALLS[what]
    if not (call and chr and dd) then return end
    -- the window's stand-in: it reads the set, never walks to it and has no remote, so nothing is queued twice
    local w = {
        player = chr, device = dev, deviceType = typeOf(dev), volume = 1, volumeBar = BAR, doWalkTo = no,
        deviceData = {
            getDeviceName = function() return dd:getDeviceName() end,
            getIsTurnedOn = function() return dd:getIsTurnedOn() end,
            isPlayingMedia = function() return dd:isPlayingMedia() end,
            getMediaType = function() return dd:getMediaType() end,
            canPlayerRemoteInteract = no,
        },
    }
    -- (the game's half of a disc going in first fetches it: ZeD has)
    local fetch = ISInventoryPaneContextMenu.transferIfNeeded
    ISInventoryPaneContextMenu.transferIfNeeded = no
    local ok, err = pcall(call, w)
    ISInventoryPaneContextMenu.transferIfNeeded = fetch
    if not ok then error(err) end   -- (O.heard says it once)
end

ZeD.RadioOps.listen(MOD_ID, S.press)

print("[ZeD] Spiffophonic Sound support loaded")
return S
