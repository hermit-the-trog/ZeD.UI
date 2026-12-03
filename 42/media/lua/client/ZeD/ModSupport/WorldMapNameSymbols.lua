-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/WorldMapNameSymbols.lua
-- ============================================================================
-- SUPPORT FOR WORLDMAP NAME SYMBOLS (mod id WorldMapNameSymbols, Workshop
-- 3342110208). Client.
--
-- The mod writes place names into the map's symbols. It works through the
-- game's map object: ten seconds into the game (and again from its pen and
-- eraser rows) it opens the game's map (ISWorldMap.ShowWorldMap(0)), closes it
-- at once and uses the object that leaves behind (ISWorldMap_instance). ZeD
-- opens its own map for ShowWorldMap, so no game map object was made: ZeD's map
-- unfolded by itself, the mod stopped at its line 454 with an error and wrote
-- no names (QA's side by side, Dec 2 2026).
--   * Each of the mod's calls that needs the game's map object first makes it
--     the way the mod itself does: the game's own Show (the hook in
--     Overrides/WorldMap.lua: ZeD.WorldMapHook.vanillaWhen says yes while this
--     file asks), then the game's close. In a game the object stays after close
--     (the game clears it only in the main menu), so this happens once; the
--     mod's own "if not ISWorldMap_instance" check then finds it and goes on.
--     Custom Map Labels' start window is not enough here: the mod asks ten
--     seconds after the start, and again whenever a menu row runs.
--   * The calls: GameStart (the start-up and the pen's Add row), the two
--     erasers (Remove_All_Symbols, Remove_Mod_Symbols2), Save_Symbols (the pen's
--     Save row) and WriteSymbols2 (the WriteRealTime sandbox option, every
--     player update). The last two read the object with no check of their own.
--     The mod looks each one up on its table when it runs (its menu rows read
--     the table when the menu opens), so replacing them on the table covers
--     every way in.
--   * The names go into the game's one store of map symbols, which ZeD's map
--     draws (MapNotes.lua binds it), so they show on ZeD's map with nothing
--     more. A name's text takes its see-through level from the map's
--     "text-water-nofade" style layer (the engine's WorldMapTextSymbol: the
--     symbol's own colour, the layer's alpha): Survey and Color keep that
--     layer, Paper makes the map's label layers clear (MapsTab hideLabels).
--     With the mod on, Paper keeps that one layer (ZeD.MapsTab.paperKeep), so
--     the names show on Paper too (the director's call, Dec 2 2026). The
--     map's own labels in that layer (the Ohio and Salt River names) still
--     don't draw on Paper (QA's rerun, wmnsz_04-06), so nothing doubles.
--   * ZeD has no mini-map (Overrides/MiniMap.lua hides the game's), so the
--     mod's mini-map option has nothing to show on while ZeD is on.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "WorldMapNameSymbols"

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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = { asking = false, wrappers = {} }
ZeD.ModSupport.WorldMapNameSymbols = S

-- The mod's calls that need the game's map object (see the header).
S.NEEDS_MAP = { "GameStart", "Remove_All_Symbols", "Remove_Mod_Symbols2", "Save_Symbols", "WriteSymbols2" }

-- The game's map is asked for only while ensure() below asks and none exists yet.
function S.wantsGameMap()
    return S.asking == true and not ISWorldMap_instance
end

-- The game's map object, made and put away as the mod does it itself (Show, then close). True once it exists.
function S.ensure()
    if ISWorldMap_instance then return true end
    if not (ISWorldMap and ISWorldMap.ShowWorldMap) then return false end
    S.asking = true
    pcall(ISWorldMap.ShowWorldMap, 0)   -- (to the game's Show: wantsGameMap; it makes nothing where the map is not allowed)
    S.asking = false
    local inst = ISWorldMap_instance
    if inst and inst.close then pcall(function() inst:close() end) end
    return ISWorldMap_instance ~= nil
end

-- Each call on the mod's table makes sure of the map first. Run again safely: a call already wrapped is left alone,
-- and one the mod defined anew gets wrapped again.
function S.wrap()
    local W = WorldMapNameSymbols
    if type(W) ~= "table" then return false end
    for _, name in ipairs(S.NEEDS_MAP) do
        local f = W[name]
        if type(f) == "function" and f ~= S.wrappers[name] then
            local orig = f
            local w = function(...)
                S.ensure()
                return orig(...)
            end
            S.wrappers[name] = w
            W[name] = w
        end
    end
    return true
end

-- Now if the mod's file has loaded, and at game start in any case (before its ten-second start-up and before any
-- menu row can be built).
S.wrap()
if Events and Events.OnGameStart then Events.OnGameStart.Add(S.wrap) end

-- Paper keeps the layer the mod writes its names in (MapsTab hideLabels).
S.LAYER = "text-water-nofade"
ZeD.MapsTab = ZeD.MapsTab or {}
ZeD.MapsTab.paperKeep = ZeD.MapsTab.paperKeep or {}
ZeD.MapsTab.paperKeep[S.LAYER] = true

ZeD.WorldMapHook = ZeD.WorldMapHook or {}
ZeD.WorldMapHook.vanillaWhen = ZeD.WorldMapHook.vanillaWhen or {}
table.insert(ZeD.WorldMapHook.vanillaWhen, { id = MOD_ID, fn = S.wantsGameMap })
