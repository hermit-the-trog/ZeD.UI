-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/manageContainers.lua
-- ============================================================================
-- SUPPORT FOR MANAGE CONTAINERS (mod id manageContainers, Workshop 2650547917).
-- Client.
--
-- The mod lets a player say what kinds of things each container nearby takes,
-- then puts things away for them. What already works under ZeD, untouched:
--   * Its right-click row on your things, "Put in assigned containers", comes
--     through the game's context menu event into ZeD's item menu.
--   * Its button on your inventory (a handler in the game's container-control
--     list) shows in the Character window's button row as words, with the
--     other mods' buttons; it puts away everything you carry.
--   * Its Configure container row on a container's right-click.
-- What this file adds:
--   * Shift held on Transfer all (the controller's right trigger held) sends
--     the things in the container on show to the containers they are assigned
--     to, not across; Alt with it (the left trigger) does every bag you carry.
--     The mod puts that rule on the game's own Transfer all
--     (ISInventoryPage:transferAll), which ZeD's button never calls (the
--     game's page is parked), so here it is put on ZeD's, through
--     ZeD.ContainerControls.addTransferAllHook. The move is the mod's own,
--     ISInventoryPaneContextMenu.TransferItemsByMode, handed the container on
--     show where the game would hand its page's list.
--   (Configure container on a controller reads the game's parked loot page's
--   pick; ZeD keeps that pick on the World window's container when the world
--   menu opens on a pad: ZeD_WorldWindow.syncLootPage, Overrides/ContextMenu.)
-- With no assigned container nearby the mod's rule does nothing, and ZeD's
-- Transfer all runs as always. ZeD stores nothing.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "manageContainers"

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

require "ZeD/ContainerControls"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.manageContainers = S

-- The mod's functions, looked up when used (its files can load after ours).
local function modMenu()
    local M = ISInventoryPaneContextMenu
    if type(M) ~= "table" then return nil end
    if type(M.TransferItemsByMode) ~= "function" or type(M.ValidNearbyContainers) ~= "function" then return nil end
    return M
end

-- The mod's keys, as its ISInventoryPage:transferAll reads them: Shift (or the
-- pad's right trigger) for its rule, Alt (or the left trigger) for every bag.
local function held(pn)
    local pad = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    local padOn = pad and pad.isActive
    local put = isShiftKeyDown() or (padOn and isJoypadRTPressed(pad.id)) or false
    local all = isAltKeyDown() or (padOn and isJoypadLTPressed(pad.id)) or false
    return put, all
end
S._held = held   -- (the sim's way in)

-- The things in a container, as a Lua list (the mod takes items one by one or
-- in the game's grouped rows; single items are the simple form).
local function itemsOf(inv)
    local out = {}
    local list = inv and inv:getItems()
    if not list then return out end
    for i = 0, list:size() - 1 do out[#out + 1] = list:get(i) end
    return out
end

--- Transfer all with Shift: the mod's put-away, true when it ran.
function S.transferAll(content, playerObj, inv)
    local M = modMenu()
    if not (M and playerObj and inv) then return false end
    local pn = playerObj:getPlayerNum()
    local put, all = held(pn)
    if not put then return false end
    if not M.ValidNearbyContainers(playerObj) then return false end   -- (none assigned nearby: ZeD's own move)
    if all then
        M.TransferItemsByMode(pn, "all")
    else
        M.TransferItemsByMode(pn, "current", itemsOf(inv))
    end
    return true
end

ZeD.ContainerControls.addTransferAllHook(MOD_ID, S.transferAll)
