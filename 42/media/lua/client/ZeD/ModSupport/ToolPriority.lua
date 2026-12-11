-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ToolPriority.lua
-- ============================================================================
-- SUPPORT FOR TWISTONFIRE - TOOL PRIORITY (mod id twisttool, Workshop 3715296334). Client.
-- The mod picks which tool a craft uses, in an order the player sets; its hooks are on the craft itself, so they
-- work for ZeD's crafts. Its window opened only from a button on the game's crafting window: that button is on ZeD's
-- recipe card (ZeD.CraftExtras), for a recipe with tools.
-- ============================================================================

local MOD_ID = "twisttool"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ZeD_CraftExtras"

local function open(recipe, playerObj)
    local CC, CT, ST = ZeD.CraftingCore, ZeD.CraftingTab, ZeD.Stations
    local bench = ST and ST.validate(playerObj) or nil
    if bench and bench.kind ~= "bench" then bench = nil end
    local needSurface = false
    pcall(function() needSurface = recipe:isAnySurfaceCraft() == true end)
    local surface = CC.craftSurface(playerObj, { recipe = recipe, needSurface = needSurface }, bench)
    local _, _, logic = CT.startCheck(playerObj, bench, CC.craftContainers(playerObj), recipe, false, surface)
    if logic then TWF_ToolPriorityWindow.open(playerObj, logic) end
end

ZeD.CraftExtras.add(MOD_ID, function(recipe, playerObj, prefix)
    local P = TWF_ToolPriority
    if prefix ~= "craft" or type(P) ~= "table" or type(TWF_ToolPriorityWindow) ~= "table" then return nil end
    if P.IsExcludedRecipe(recipe) or #P.GetToolInputs(recipe) == 0 then return nil end
    local label = getText("UI_TWF_TP_Button")
    return { label = label, hint = label, press = function() open(recipe, playerObj) end }
end)
