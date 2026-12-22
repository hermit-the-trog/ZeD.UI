-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/YouAreHere.lua
-- ============================================================================
-- SUPPORT FOR YOU ARE HERE: THE 1993 ATLAS (mod id YouAreHere1993, Workshop
-- 3833987918, by JGUAR; read at 0.3.5, Dec 7 2026). Client, single player.
--
-- The mod makes the map one you draw yourself. While you carry paper and
-- something to write with, the ground around you fills in on the map as you
-- walk or drive (the game's explored areas, WorldMapVisited). The game's world
-- map shows it as a pencil sketch: the mod's sketch picture, its pencil
-- lettering and no colors, drawn in its wrapper round MapUtils.overlayPaper for
-- the game's map (Type "ISWorldMap") and its own hand-drawn map. With the world
-- map off in the sandbox, the mod's map key opens the hand-drawn map item, or
-- draws one from blank paper (its timed action), and the same key puts the
-- open one away (DrawnMap.window.wrap:close()). Areas read from printed maps
-- show printed over the sketch (its child map panels, YAH_Printed.lua).
--
-- What this file does, through ZeD's general hooks (nothing of the mod is
-- changed or copied):
--   * the Maps tab (MapsTab.lua's pencil hook): while the mod runs, ZeD's map
--     is the mod's pencil sketch. The game's map setup runs on ZeD's map as on
--     the game's own (ZeD's map stands in for "ISWorldMap" for the length of
--     that setup only), so the mod draws its sketch there itself. Survey's
--     colors, its printed marks and the Color and Paper styles stay off (they
--     would show ground not yet explored); the map key says what the map is.
--     Street names show from zoom 15, as on the mod's own map.
--   * its colored buildings (its December 2026 version, once the character has
--     colored with something): the mod lays them over its sketch as the game's
--     own maps draw, so ZeD's map asks for them as it draws (both maps here).
--   * the hand-drawn map (a map item, so ZeD's paper map window reads it): the
--     mod's own setup draws it already (LootMaps.Init). Here it opens on the
--     character at zoom 18 as the mod's window does, with its street names from
--     zoom 15, and the mod's map key puts it away (a .wrap with close() on ZeD's
--     map); when ZeD's window puts it away the mod lets go of it, so its key
--     opens the map again.
-- Left out: the printed areas over the sketch. Each is a whole extra map panel
-- on top of the map (the engine would draw ZeD's own marks under them); read
-- maps' areas show in pencil on ZeD's map.
-- ============================================================================

local MOD_ID = "YouAreHere1993"

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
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
local Y = {}
ZeD.ModSupport.YouAreHere = Y

local START_ZOOM  = 18.0   -- the hand-drawn map opens here, on the character (the mod's START_ZOOM)
local STREET_ZOOM = 15.0   -- street names from here in (the mod's STREET_NAME_ZOOM)

-- the mod's table (looked up when needed: its files may load after this one)
local function yah()
    local t = YouAreHere
    if type(t) ~= "table" then return nil end
    return t
end

--- The mod draws the map: single player, Knox County, not the Tutorial, the whole map not known from the start
--- (the mod's own test, made when the game starts).
function Y.running()
    local t = yah()
    if not (t and t.isRunning) then return false end
    local ok, on = pcall(t.isRunning)
    return ok and on == true
end

--- The hand-drawn map item's map (the mod's test: the map item's map id).
function Y.isOwnMap(mp)
    local t = yah()
    local D = t and t.DrawnMap
    if not (D and D.isOwnMap and mp) then return false end
    local ok, own = pcall(D.isOwnMap, mp)
    return ok and own == true
end

-- ---------------------------------------------------------------------------
-- THE PENCIL MAP IN THE MAPS TAB (MapsTab.lua: ZeD.MapsTab.pencil)
-- ---------------------------------------------------------------------------
-- The game's map setup on ZeD's map, with ZeD's map taken for the game's own by the mod's paper hook (it draws
-- its sketch on a map whose Type is "ISWorldMap"). The Type is ZeD's again straight after, even on an error.
function Y.around(mp, setup)
    local had = rawget(mp, "Type")
    mp.Type = "ISWorldMap"
    local ok, err = pcall(setup)
    mp.Type = had
    if not ok then error(err, 0) end
end

ZeD.MapsTab.pencil = { active = Y.running, around = Y.around }

-- ---------------------------------------------------------------------------
-- THE HAND-DRAWN MAP IN ZED'S PAPER MAP WINDOW (a map extension, on paper maps)
-- ---------------------------------------------------------------------------
local X = { id = "youarehere", paper = true }

-- the map is made: the mod's key puts it away through .wrap:close(), as it does its own window
function X.mapMade(mp, win)
    if not Y.isOwnMap(mp) then return end
    mp.wrap = {
        close = function()
            local D = yah() and YouAreHere.DrawnMap
            if win._worldMapPanel == mp and win._mapPopout then
                ZeD.MapsTab.closePopout(win)
            elseif D and D.window == mp then
                D.window = nil   -- (not shown any more: let go, so the key opens it again)
            end
        end,
    }
end

-- each frame: once on the character at zoom 18 (after ZeD's whole-paper view), street names close up
function X.drawMap(mp, win)
    local K = yah() and YouAreHere.Sketch
    if K and K.keepColour and mp.yahSketched and mp.mapAPI and Y.running() then K.keepColour(mp) end   -- (it sets things on a change only)
    if not (mp._paperItem and Y.isOwnMap(mp)) then return end
    local api = mp.mapAPI
    if not mp._yahCentered and mp.playerObj then
        -- (setZoom throws until the map's world has loaded: tried again next frame)
        if pcall(function()
            api:centerOn(mp.playerObj:getX(), mp.playerObj:getY())
            api:setZoom(START_ZOOM)
        end) then mp._yahCentered = true end
    end
    local near = api:getZoomF() >= STREET_ZOOM
    if near ~= mp._yahStreets then
        mp._yahStreets = near
        pcall(function() api:setBoolean("ShowStreetNames", near) end)
    end
end

-- the map is put away: the mod lets go of it
function X.mapGone(mp, win)
    local D = yah() and YouAreHere.DrawnMap
    if D and D.window == mp then D.window = nil end
end

Y.ext = X
ZeD.MapsTab.addExtension(X.id, X)
