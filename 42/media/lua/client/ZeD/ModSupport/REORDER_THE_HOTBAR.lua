-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/REORDER_THE_HOTBAR.lua
-- ============================================================================
-- SUPPORT FOR REORDER THE HOTBAR (mod id REORDER_THE_HOTBAR; Workshop
-- 3663625294, and 2903771337 which it continues). Client.
--
-- The mod keeps the hotbar's slots in the order the player dragged them into.
-- ZeD's belt already shows its order (the game's hotbar is the belt's data);
-- the drag itself was lost with the game's bar off the screen. This file moves
-- a slot by running the mod's own release of a drag, so its swap or insert,
-- what it saves and what it tells a server are all its own.
--   ZeD.Belt.setReorder(fn): the belt's drag and the controller's Y call fn.
-- The mod's padlock (no dragging) is not asked: its button is on the hidden bar.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "REORDER_THE_HOTBAR"
local MAX_STRIKES = 3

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

local strikes = 0
local function noClick() return false end

--- Slot from moves to slot to's place. True when the mod took it.
local function move(pn, from, to)
    local hb = ZeD.Belt.hotbar(pn)
    if not (hb and hb.reorderTheHotbar and hb.onMouseUp and hb.availableSlot) then return false end
    if from == to or not (hb.availableSlot[from] and hb.availableSlot[to]) then return false end
    if ISMouseDrag and ISMouseDrag.dragging then return false end   -- (its release would be that drag's)
    -- (the older mod moves what each slot held at its last refresh: what it holds now)
    for i, s in ipairs(hb.availableSlot) do s.item = hb.attachedItems and hb.attachedItems[i] or nil end
    -- the pointer on slot to, a drag of slot from, and no click on slot to (the game's own release draws its item)
    hb.getSlotIndexAt = function() return to end
    hb.isAllowedToActivateSlot = noClick
    hb.draggingSlotIndex, hb.isDraggingASlot = from, true
    local ok, err = pcall(hb.onMouseUp, hb, 0, 0)
    hb.getSlotIndexAt, hb.isAllowedToActivateSlot = nil, nil
    hb.draggingSlotIndex, hb.isDraggingASlot = nil, false
    if not ok then
        strikes = strikes + 1
        if ZeD.logOnce then ZeD.logOnce("Reorder The Hotbar: moving a slot failed", err) end
        if strikes >= MAX_STRIKES then ZeD.Belt.setReorder(nil) end
    end
    return ok
end

ZeD.Belt.setReorder(move)

print("[ZeD] ModSupport: Reorder The Hotbar (a belt slot dragged onto another moves there)")
