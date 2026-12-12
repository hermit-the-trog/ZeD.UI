-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/twistdwimc.lua
-- ============================================================================
-- SUPPORT FOR TWISTONFIRE - DUDE, WHERE IS MY CAR? (mod id twistdwimc,
-- Workshop 3576268735). Client.
--
-- The mod draws a car's mark on the map where you got out of a favorite car.
-- Its rows and its car wheel slice work under ZeD as they are. Its marks did
-- not land: on 42.23 the mod may no longer make a hidden map of its own, so it
-- writes into a map someone else has made, the mini-map or the game's world
-- map once the player has opened it. ZeD hides the mini-map and opens its own
-- map in place of the game's, so neither was there: the mod kept each mark in
-- a waiting list (in the player's mod data) that never emptied.
--   * The mod empties that list every game minute through
--     DWIMC.flushPendingMapOps, looked up on its table each time, so this file
--     wraps it: while it runs, the game's world map object the mod looks for
--     (ISWorldMap_instance) is stood in for by one whose map gives the game's
--     one store of map symbols (ZeD.MapNotes.api(), the store ZeD's map draws).
--     The stand-in is there only during that call, and only when the game's
--     own map object does not exist; it is taken away at once after.
--   * So a mark lands within a game minute of getting out, and ZeD's map
--     shows it (the store is the same).
--   * The mod's older copies (42.12 to 42.20) make their own hidden map and
--     have no waiting list: nothing here touches them.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "twistdwimc"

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

require "ZeD/MapNotes"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.twistdwimc = S

-- The stand-in for the game's map object: only its map's symbols, ZeD's store.
local function standIn()
    local api = ZeD.MapNotes and ZeD.MapNotes.api and ZeD.MapNotes.api()
    if not api then return nil end
    return { _zedStandIn = true, mapAPI = { getSymbolsAPIv2 = function() return api end } }
end
S._standIn = standIn   -- (the sim's way in)

--- The mod's flush with ZeD's store in reach. fn: the mod's own flush.
function S.flushWith(fn, ...)
    if ISWorldMap_instance ~= nil then return fn(...) end   -- (the game's map exists: the mod's own way)
    local stand = standIn()
    if not stand then return fn(...) end
    ISWorldMap_instance = stand
    local ok, err = pcall(fn, ...)
    if ISWorldMap_instance == stand then ISWorldMap_instance = nil end   -- (no rawset: 42.23 RC3 refused it to mods)
    if not ok then print("[ZeD] twistdwimc: the mod's map flush failed: " .. tostring(err)) end
end

-- Wraps the mod's flush once its table is there (its files can load after ours).
local function wrap()
    local D = DWIMC
    if type(D) ~= "table" or type(D.flushPendingMapOps) ~= "function" or D._zedWrapped then return end
    local flush = D.flushPendingMapOps
    D.flushPendingMapOps = function(...) return S.flushWith(flush, ...) end
    D._zedWrapped = true
end
S._wrap = wrap

wrap()
if Events and Events.OnGameBoot then Events.OnGameBoot.Add(wrap) end
if Events and Events.OnGameStart then Events.OnGameStart.Add(wrap) end
