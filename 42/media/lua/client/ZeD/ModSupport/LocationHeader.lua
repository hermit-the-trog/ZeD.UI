-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LocationHeader.lua
-- ============================================================================
-- SUPPORT FOR LOCATION HEADER (mod id LocationHeader, Workshop 3788782975). Client.
--
-- The mod names the area the character stands in ("Rosewood, KY") in a header on
-- the game's map; a press on it moves the map to that place. ZeD's Maps tab is
-- its own map, so the same name goes at the right of the tab's heading, through
-- the Maps tab's general hook (MapsTabExt.lua, place); in the unfolded map, which
-- has no heading, it is written over the top of the map. (Hermit's pick, Dec 13 2026)
--
-- The name is the mod's own (LocationHeader.getDisplayName: its settings for
-- nearby places, capitals and the ", KY", and its on and off), read from the
-- labels of the world map's store. A press centers ZeD's map on the place, or on
-- the character where the mod knows no point for it (Wilderness, Farmland).
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "LocationHeader"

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
require "ZeD/MapNotes"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.LocationHeader = S

--- The mod's name for where this player stands, or nil (the mod is off in its settings, or it has no name).
function S.name(playerObj)
    local L = LocationHeader
    if not (playerObj and L and L.getDisplayName and L.Config and L.Config.ENABLED) then return nil end
    -- (the mod reads the map's labels again only when their number changed)
    local api = ZeD.MapNotes.api()
    if api and L.refreshLabels then L.refreshLabels(api, playerObj) end
    local name = L.getDisplayName(playerObj)
    if type(name) ~= "string" or name == "" then return nil end
    return name
end

--- Centers the Maps tab's map on the place, as the mod's own header does on the game's map.
function S.center(win)
    local mp, p = win and win._worldMapPanel, win and win._playerObj
    if not (mp and mp.mapAPI and p) then return end
    local pt = LocationHeader.getDisplayPoint and LocationHeader.getDisplayPoint()
    if pt then mp.mapAPI:centerOn(pt.x, pt.y) else mp.mapAPI:centerOn(p:getX(), p:getY()) end
end

local X = { order = 55 }
function X.place(win)
    local name = S.name(win._playerObj)
    if not name then return nil end
    return { id = "place", text = name, help = getText("IGUI_LH_Header"), activate = S.center }
end

S.X = X   -- (exposed so the QA scripts can reach the extension)
ZeD.MapsTab.addExtension(MOD_ID, X)
