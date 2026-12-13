-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/EquipmentPanels.lua
-- ============================================================================
-- SUPPORT FOR THE EQUIPMENT PANELS: Equipment UI (EQUIPMENT_UI, Workshop
-- 2950902979), its two forks (EQUIPMENT_UI_B42, 3682936016; EquipmentUI_B42,
-- 3780682550) and NeatUI Equipment (NeatUI_Equipment, 3790656296). Client.
--
-- Each is a panel docked to the game's inventory window, opened by a key (comma).
-- ZeD keeps that window out of sight, so a docked panel can't show and the key
-- did nothing. It opens ZeD's Equipment tab now, where the same things are worn,
-- and a second press closes it. A panel the player has popped out is a window of
-- its own: the key is the mod's then, and so it is in safe mode.
-- ============================================================================

local function modOn(want)
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if want[id] then return true end
    end
    return false
end

local NOTLOC = { EQUIPMENT_UI = true, EQUIPMENT_UI_B42 = true, EquipmentUI_B42 = true }
local hasNotloc, hasNeat = modOn(NOTLOC), modOn({ NeatUI_Equipment = true })
if not (hasNotloc or hasNeat) then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.EquipmentPanels = S

--- True when the pressed key is one of the panels' and its panel is docked out of sight (player 0: the key is the
--- keyboard's).
function S.mine(key)
    local page = getPlayerInventory and getPlayerInventory(0)
    if not page or not key or key == 0 then return false end
    if hasNotloc then
        local m = page.notlocSidePanelManager
        for _, d in ipairs(m and m.sidePanelData or {}) do
            if d.keybind and key == getCore():getKey(d.keybind) and d.sidePanel and d.sidePanel.isDocked then return true end
        end
    end
    if hasNeat and key == getCore():getKey("neq_toggle_equipment") then
        local p = page.neqEquipmentPanel
        return p ~= nil and p.docked == true
    end
    return false
end

Events.OnKeyPressed.Add(function(key)
    if not getSpecificPlayer(0) or ZeD.Safe.on("windows") then return end
    local ok, mine = pcall(S.mine, key)
    if ok and mine then ZeD_CharacterWindow.openTab(0, "equip", true) end
end)

print("[ZeD] ModSupport: equipment panels (their key opens ZeD's Equipment tab while the panel is docked)")
