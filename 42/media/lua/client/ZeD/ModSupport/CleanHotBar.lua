-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/CleanHotBar.lua
-- ============================================================================
-- SUPPORT FOR CLEAN HOTBAR (mod id CleanHotBar, Workshop 3461263912). Client.
--
-- The mod's hotbar waits while ZeD's belt is on (Overrides/Belt.lua) and is back
-- with the game's in safe mode. It also draws wear rings on the game's two hand
-- slots, at the left edge of the screen. The belt has the hands, so those slots
-- are hidden, and the rings stood there alone when the mod loaded after ZeD. They
-- are drawn only on a slot that shows.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "CleanHotBar"

local function modOn(want)
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if want[id] then return true end
    end
    return false
end
if not modOn({ [MOD_ID] = true }) then return end

-- fn(panel, item, x, y, w, h, isPrimary, state): the mod's drawing on one hand slot of ISEquippedItem
local function onShownSlot(t, name)
    if type(t) ~= "table" or type(t[name]) ~= "function" then return end
    local draw = t[name]
    t[name] = function(panel, item, x, y, w, h, isPrimary, ...)
        local slot = panel.offHand
        if isPrimary then slot = panel.mainHand end
        if slot and not slot:getIsVisible() then return end
        return draw(panel, item, x, y, w, h, isPrimary, ...)
    end
end

Events.OnGameBoot.Add(function()
    local S = CEEquippedItemState
    if type(S) ~= "table" or S._zedWrapped then return end
    S._zedWrapped = true
    onShownSlot(S, "renderItemState")
    onShownSlot(S, "renderStateIcon")
    onShownSlot(CEWeaponState, "renderWeaponState")
end)

print("[ZeD] ModSupport: Clean HotBar (its rings on the game's hand slots go with the slots)")
