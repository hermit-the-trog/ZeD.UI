-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ProjectALifeNPCs.lua
-- ============================================================================
-- SUPPORT FOR PROJECT A-LIFE (mod id ProjectALifeNPCs, Workshop 3803984183). Client.
--
-- Its marks (tasks, outposts, the extraction zone, radio marks) are drawn by a wrap it puts on the game's map object
-- once that map has been up, which ZeD's never makes: its own drawing is run on ZeD's map here. So is its right-click (its
-- December 2026 version): take away the mark clicked on, choose which of its marks show.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- Test: ZeDUI/tools/qa/more_mods_sim.lua
-- ============================================================================

local MOD_ID = "ProjectALifeNPCs"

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

require "ZeD/MapsTab"
require "ZeD/MapsTabExt"

local X = { order = 94 }
local fails = 0
function X.drawMap(mp, _win)
    local M = ProjectALife and ProjectALife.MapLabels
    if not (M and M.draw) or fails >= 3 or not mp.mapAPI or ZeD.GameMap.up() then return end
    local on = mp._zedALife   -- (the map, its pointer the controller's cursor too)
    if not on then
        on = setmetatable({}, { __index = mp })
        function on.getMouseX() return (ZeD.MapsTabExt.pointer(mp)) end
        function on.getMouseY() local _, y = ZeD.MapsTabExt.pointer(mp); return y end
        mp._zedALife = on
    end
    local ok, err = pcall(M.draw, on, mp.mapAPI, mp:getWidth(), mp:getHeight())
    if ok then return end
    fails = fails + 1
    if fails == 1 then print("[ZeD] Project A-Life's map marks: " .. tostring(err)) end
end
-- A right-click (or the controller's menu button) on ground with no mark of the player's own: the mod's rows, in the menu that
-- is up there already if another mod opened one.
function X.groundMenu(mp, _win, x, y)
    local M = ProjectALife and ProjectALife.MapLabels
    local on = mp._zedALife
    if not (M and M.rightClick and on) then return false end
    local menu = getPlayerContextMenu(mp.playerNum or 0)
    local up = menu ~= nil and menu:getIsVisible() == true
    return M.rightClick(on, x, y, up) == true
end
ZeD.MapsTab.addExtension("projectalife", X)
