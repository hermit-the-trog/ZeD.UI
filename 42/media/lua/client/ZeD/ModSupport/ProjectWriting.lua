-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ProjectWriting.lua
-- ============================================================================
-- SUPPORT FOR PROJECT WRITING (mod id ProjectWriting, Workshop 3796402502).
-- Client.
--
-- The mod's writing tools live on the game's own map (the Map card's button to
-- it opens them). Its notes and symbols are the game's map marks, so ZeD's map
-- shows them already; its freehand ink is the mod's own, drawn only on the
-- game's map. Here ZeD's map draws it too, through the Maps tab's general hook
-- (MapsTabExt.lua, drawMap): the strokes the mod keeps (the world map's in the
-- player's mod data, a paper map's on the item; NW_MapDoc.strokes on a
-- stand-in), and in multiplayer the strokes others share on the world map
-- (NW_NetClient.strokes), each drawn by the mod's own brush (NW_Brush.render)
-- at the pen width it gives for the map's zoom. Read again every READ_MS, so
-- ink added on the game's map shows. Drawing stays on the game's map.
-- ============================================================================

local MOD_ID = "ProjectWriting"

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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.ProjectWriting = S

local READ_MS = 1000
local FAILS = 3
local fails, said = 0, false

-- The stand-in the mod reads its strokes for: a paper map's item, or none (the world map). Kept on the panel itself
-- as { at, item, stand, list } (Dec 22 2026: a table of the panels held every map ever opened, for good).
local function standFor(mp, player)
    local item = mp._paperItem
    local k = mp._zedPW
    local now = getTimestampMs()
    if not k or k.item ~= item or now - k.at >= READ_MS or now < k.at then
        k = { at = now, item = item, stand = { mapObj = item, playerNum = player and player:getPlayerNum() or 0 } }
        k.list = NW_MapDoc.strokes(k.stand, player)
        mp._zedPW = k
    end
    return k
end

function S.drawMap(mp, win)
    if fails >= FAILS then return end
    if type(NW_MapDoc) ~= "table" or type(NW_Brush) ~= "table" or not mp.mapAPI then return end
    local ok, err = pcall(function()
        local player = win and win._playerObj or getSpecificPlayer(0)
        local k = standFor(mp, player)
        local net = (not mp._paperItem and type(NW_NetClient) == "table" and NW_NetClient.strokes) and NW_NetClient.strokes() or nil
        if #k.list == 0 and not (net and #net > 0) then return end
        local a = mp.mapAPI
        local ref = NW_Brush.ZOOM_REF
        if mp._paperItem then ref = a:getBaseZoom() or ref end
        local pen = NW_Brush.penScale(a:getZoomF(), ref)
        local toX = function(wx, wy) return a:worldToUIX(wx, wy) end
        local toY = function(wx, wy) return a:worldToUIY(wx, wy) end
        if net then for _, s in ipairs(net) do NW_Brush.render(mp, s, toX, toY, pen) end end
        for _, s in ipairs(k.list) do NW_Brush.render(mp, s, toX, toY, pen) end
    end)
    if not ok then
        fails = fails + 1
        if not said then said = true; print("[ZeD] ProjectWriting: " .. tostring(err)) end
    end
end

ZeD.MapsTab.addExtension(MOD_ID, { order = 60, paper = true, drawMap = S.drawMap })
print("[ZeD] ModSupport: Project Writing's ink on ZeD's map")
