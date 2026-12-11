-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/RadioFrequencyManager.lua
-- ============================================================================
-- SUPPORT FOR RADIO FREQUENCY MANAGER (mod id Kaldo_RadioFrequencyManagerB42,
-- Workshop 3659543622). Client.
--
-- The mod's saved-frequencies window opens from a button it adds to the game's
-- radio window (its RWMFrequencyManager box, "Open RFM"), on a set that can
-- transmit and is not a TV. ZeD draws its own radios, so the button was gone.
-- Here it is a row at the foot of the Radio tab's Channels, in the mod's own
-- words, on the same sets; a press (or the controller's A) opens or closes the
-- mod's window, as its button does (KaldoRFM_UI.toggle).
-- ============================================================================

local MOD_ID = "Kaldo_RadioFrequencyManagerB42"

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

require "ZeD/ZeD_RadioExtras"

local function row(dev, dd)
    if type(KaldoRFM_UI) ~= "table" or type(KaldoRFM_UI.toggle) ~= "function" or not dd then return nil end
    if dd:getIsTelevision() or dd:isNoTransmit() then return nil end   -- (the mod's readFromObject)
    return { label = getText("UI_KRFM_OpenRfm"), press = KaldoRFM_UI.toggle }
end

ZeD.RadioExtras.addRow(MOD_ID, row)
print("[ZeD] ModSupport: Radio Frequency Manager's Open RFM in ZeD's Radio tab")
