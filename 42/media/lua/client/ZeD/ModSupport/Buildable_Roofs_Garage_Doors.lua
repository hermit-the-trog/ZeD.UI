-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/Buildable_Roofs_Garage_Doors.lua
-- ============================================================================
-- SUPPORT FOR BUILDABLE ROOFS & GARAGE DOORS (mod id Buildable_Roofs_Garage_Doors, Workshop 3805628478). Client.
-- Its roofs and doors are not recipes: they are rows it draws in the game's Build window, which ZeD's Build tab
-- replaces, so nothing started them. They are on the right-click menu, under the mod's name; the building itself is
-- the mod's own.
-- ============================================================================

local MOD_ID = "Buildable_Roofs_Garage_Doors"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

-- the mod's own checks, as its Build window makes them
local function start(entry, player)
    local M = CFBE.LuaOnlyBuildMenu
    if not CFBE.hasRequiredBuildSkill(player, entry.skillGroup) or not CFBE.hasEnoughLightToBuild(player) then return end
    local pn = player:getPlayerNum()
    if entry.kind == "automatic" then M.beginAutomaticRoof(pn, entry.arg1)
    elseif entry.kind == "single" then M.beginSingleTile(pn, entry.arg1, entry.arg2)
    elseif entry.kind == "door" then M.beginGarageDoor(pn, entry.arg1) end
end

local function fill(playerNum, context)
    local M = CFBE and CFBE.LuaOnlyBuildMenu
    local player = getSpecificPlayer(playerNum)
    if not (M and M.neatEntries and M.canBuildEntryMinimum and player) or player:getVehicle() then return end
    local rows = {}
    for _, cat in ipairs({ "roofs", "doors" }) do
        for _, entry in ipairs(M.neatEntries(cat)) do rows[#rows + 1] = entry end
    end
    if #rows == 0 then return end
    local info = getModInfoByID(MOD_ID)
    local top = context:addOption(info and info:getName() or MOD_ID)
    local sub = ISContextMenu:getNew(context)
    context:addSubMenu(top, sub)
    for _, entry in ipairs(rows) do
        local opt = sub:addOption(entry.name, entry, start, player)
        opt.iconTexture = entry.texture
        opt.notAvailable = not M.canBuildEntryMinimum(player, entry)
        local tip = ISWorldObjectContextMenu.addToolTip()
        tip:setName(entry.name)
        tip.description = (entry.descriptionKey and getText(entry.descriptionKey) or "") .. " <LINE> " .. M.entrySkillText(entry)
        for _, m in ipairs(entry.minimumMaterials or {}) do
            tip.description = tip.description .. " <LINE> " .. getItemNameFromFullType(m.fullType) .. " "
                .. tostring(M.availableMaterialCount(player, m)) .. "/" .. tostring(m.amount)
        end
        opt.toolTip = tip
    end
end

local strikes = 0
Events.OnFillWorldObjectContextMenu.Add(function(playerNum, context, worldobjects, test)
    if test or strikes >= 3 then return end
    local ok, err = pcall(fill, playerNum, context)
    if not ok then
        strikes = strikes + 1
        if strikes == 1 then print("[ZeD] " .. MOD_ID .. ": " .. tostring(err)) end
    end
end)
