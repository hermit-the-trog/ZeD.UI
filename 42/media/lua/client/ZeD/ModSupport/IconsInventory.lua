-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/IconsInventory.lua
-- ============================================================================
-- SUPPORT FOR ICONS INVENTORY (mod id IconsInventory, Workshop 3718412967). Client.
--
-- The mod draws the game's inventory as a grid of icons. ZeD keeps the game's
-- inventory out of sight, so the grid does not show; its welcome window, about
-- that grid, came up over ZeD's windows at the first start (a player who turns on
-- a whole collection has both, Dec 13 2026). It waits while ZeD has the windows:
-- it is not marked as seen, so it comes the first time the grid can show.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "IconsInventory"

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

-- (at the game's boot: every mod's files have run, and no inventory is built yet)
Events.OnGameBoot.Add(function()
    local ok, O = pcall(require, "IconsInventory/Onboarding")
    if not ok or type(O) ~= "table" or type(O.showIfShould) ~= "function" or O._zedWrapped then return end
    O._zedWrapped = true
    local show = O.showIfShould
    O.showIfShould = function(...)
        if ZeD.Safe and not ZeD.Safe.on("windows") then return end
        return show(...)
    end
end)

print("[ZeD] ModSupport: Icons Inventory (its welcome window waits while ZeD has the windows)")
