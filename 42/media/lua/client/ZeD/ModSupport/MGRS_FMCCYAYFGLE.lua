-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/MGRS_FMCCYAYFGLE.lua
-- ============================================================================
-- SUPPORT FOR MILITARY GRID REFERENCE SYSTEM (mod id MGRS_FMCCYAYFGLE, Workshop 2928660831). Client.
--
-- The mod names each cell of the game's map (C4) at the pointer while the map's cell grid is on. The name is the mod's
-- own drawing, carried onto ZeD's map by ZeD_MapLayers.lua; here is the grid: a button on the Map card's band, kept in
-- the mod's own file (Zomboid/Lua/MGRS.ini), as its box in the game's map options is.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "MGRS_FMCCYAYFGLE"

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

require "ZeD/Tr"
require "ZeD/MapsTab"
require "ZeD/MapsTabExt"

local FILE = "MGRS.ini"
local grid = nil   -- read from the mod's file on first need

local function gridOn()
    if grid == nil then
        grid = false
        local r = getFileReader(FILE, true)
        local line = r and r:readLine()
        while line do
            if line:find("CellGrid=true", 1, true) then grid = true end
            line = r:readLine()
        end
        if r then r:close() end
    end
    return grid
end

local function flip()
    grid = not gridOn()
    local w = getFileWriter(FILE, true, false)
    if not w then return end
    w:write("CellGrid=" .. tostring(grid) .. ",\n")
    w:close()
end

ZeD.MapsTab.addExtension(MOD_ID, {
    order = 30,
    button = function()
        local text = ZeD.tr("UI_ZeD_Map_CellGrid")
        return { id = "mgrs", icon = "view_grid", text = text, help = text, on = gridOn(), activate = flip }
    end,
    drawMap = function(mp)
        local want = gridOn() or mp._adminCellGrid == true   -- (an admin has a grid of their own)
        if mp.mapAPI:getBoolean("CellGrid") ~= want then mp.mapAPI:setBoolean("CellGrid", want) end
    end,
})
