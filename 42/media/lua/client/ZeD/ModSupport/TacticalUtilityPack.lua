-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TacticalUtilityPack.lua
-- ============================================================================
-- SUPPORT FOR BBG RIFLE PACK AND AMMO POUCH (mod id TacticalUtilityPack,
-- Workshop 3850741092). Client.
--
-- A carried BBG pack is zipped: the mod hides its inside (and its clipped-on
-- pouch's) from the game's inventory pages and refuses moves in or out until
-- it is set down and unzipped in the mod's own window. ZeD's windows list
-- containers themselves, so its guns still listed. Through ZeD's container
-- gate (ContainerGates.lua) a carried pack, or one in a crate, now lists
-- nothing, with the mod's own line ("Set the bag down to unzip it"), has no
-- moves on its band and takes nothing dropped on it. The mod tells which
-- (BBGOpenSwap.lockedBagFor). A pack on the floor is the mod's window's, as
-- before.
-- ============================================================================

local MOD_ID = "TacticalUtilityPack"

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

require "ZeD/ContainerGates"

-- one gate for every zipped pack (nothing shows, so nothing in it changes with the container)
local ZIPPED = { keep = nil, sig = "zipped", noMoves = true, refuse = true, mode = "zipped" }

local function gate(inv)
    local S = BBGOpenSwap
    if type(S) ~= "table" or type(S.lockedBagFor) ~= "function" then return nil end
    if S.lockedBagFor(inv) == nil then return nil end
    if not ZIPPED.empty then ZIPPED.empty = getText("IGUI_BBG_SetDown") end
    return ZIPPED
end

ZeD.ContainerGates.add(MOD_ID, gate)
print("[ZeD] ModSupport: BBG packs stay zipped in ZeD's windows while carried")
