-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/StowInHands.lua
-- ============================================================================
-- SUPPORT FOR HANDS: STOW, EQUIP, PLACE (mod id StowInHands, Workshop 3786918614). Client.
--
-- The mod puts the thing pointed at in a hand: two keys, and Alt with a left or right click on a row. It asks the
-- game's inventory lists what is pointed at, and those are hidden. Here its two keys are bound again (its own
-- Hands.bind) to what the pointer is on in ZeD's lists (ZeD.InvTip), and its Alt-click is asked by ZeD's rows
-- (ZeD.InventoryRenderer.addRowClick). The hand, the options and the equipping are the mod's own. In safe mode the
-- keys read the game's lists, as the mod's do.
--
-- Test: ZeDUI/tools/qa/rows_mods_sim.lua
-- ============================================================================

local MOD_ID = "StowInHands"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/InventoryRenderer"
require "ZeD/ZeD_InvTip"

-- what the pointer is on in ZeD's lists, for the mod's player
local function pointed(pn)
    local IT = ZeD.InvTip
    local w = IT and IT._want
    if not (w and w.item and not w.pad and w.frame >= IT._frame - 1) then return nil end
    local o = w.owner
    local p = o._playerObj and o._playerObj:getPlayerNum() or o.playerNum or 0
    return p == pn and w.item or nil
end

-- and in the game's own (safe mode)
local function gamePointed(pn)
    for _, page in ipairs({ getPlayerInventory(pn), getPlayerLoot(pn) }) do
        local pane = page.inventoryPane
        local at = page:getIsVisible() and pane.mouseOverOption or 0
        local e = at ~= 0 and pane.items and pane.items[at]
        if e then return ISInventoryPane.getActualItems({ e })[1] end
    end
    return nil
end

local function equip(H, item, primary)
    local player = item and H.player()
    if not player or item == H.handItem(player, primary) then return false end
    H.equip(player, item, primary)
    return true
end

local function bindKeys()
    local H = StowInHands
    if type(H) ~= "table" or type(H.bind) ~= "function" then return end
    local function press(primary)
        equip(H, ZeD.Safe.on() and gamePointed(H.PLAYER) or pointed(H.PLAYER), primary)
    end
    H.bind("Equip Hovered To Primary", function() press(true) end)
    H.bind("Equip Hovered To Secondary", function() press(false) end)
end
Events.OnGameStart.Add(bindKeys)

ZeD.InventoryRenderer.addRowClick(function(item, pn, right)
    local H = StowInHands
    if type(H) ~= "table" or pn ~= H.PLAYER or not (H.useAltClick() and H.isAltDown()) then return false end
    return equip(H, item, H.handForButton(not right))
end)

print("[ZeD] ModSupport: Hands: Stow, Equip, Place (its keys and Alt-click on ZeD's rows)")
