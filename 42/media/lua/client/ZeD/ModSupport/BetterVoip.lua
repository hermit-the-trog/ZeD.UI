-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/BetterVoip.lua
-- ============================================================================
-- SUPPORT FOR BETTER VOIP (mod id BetterVoip, Workshop 3777731571). Client.
--
-- The mod sends a player's voice over a radio: the one in hand, or a set
-- standing in the room while the game's radio window for it is open (its wrap
-- of ISRadioWindow.update keeps that set in BetterVoip.openWorldRadioDD, and
-- its talk key reads it, with the set no further than its own reach). ZeD's
-- Radio tab stands in for the game's window, so a set in the room was never
-- the one talked through.
--   * While ZeD's Radio tab shows a set that is not in the character's hands
--     (one in the room, a car's radio), and the set is on, it is the mod's
--     open set, as the game's window would make it; the mod's own distance
--     check still applies. When the tab stops showing it (shut, another
--     radio), it is let go, as the game's window lets it go.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "BetterVoip"
local FRESH_MS = 500   -- the tab drew it this recently: it is on screen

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
if isServer and isServer() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = { set = nil }
ZeD.ModSupport.BetterVoip = S

--- The set in the room ZeD's Radio tab shows for player now, turned on; nil when none.
function S.shown(player)
    local R = ZeD.RadioTab
    local on = R and R.onScreen and R.onScreen[player]
    if not (on and on.entry) then return nil end
    if (getTimestampMs() - (on.at or 0)) > FRESH_MS then return nil end
    if on.entry.kind == "equipped" then return nil end   -- (in hand: the mod finds it itself)
    local dd = on.entry.deviceData
    if not dd then return nil end
    local ok, isOn = pcall(dd.getIsTurnedOn, dd)
    return (ok and isOn) and dd or nil
end

-- every tick, as the game's window does on its update
function S.tick()
    local B = BetterVoip
    if type(B) ~= "table" then return end
    local player = getPlayer and getPlayer()
    local dd = player and S.shown(player) or nil
    if dd then
        B.openWorldRadioDD = dd
        S.set = dd
    elseif S.set ~= nil then
        -- let go of the set ZeD gave it (and only that: the game's own window may have given another)
        if B.openWorldRadioDD == S.set then B.openWorldRadioDD = nil end
        S.set = nil
    end
end
if Events and Events.OnTick then Events.OnTick.Add(S.tick) end
