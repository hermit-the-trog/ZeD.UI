-- ZeD-UI/42/media/lua/client/ZeD/ZeD_GameMap.lua
-- ============================================================================
-- THE GAME'S OWN MAP, FOR MODS THAT BUILD ON IT. Client.
--
-- ZeD's map is its own (MapsTab.lua), so what a mod hangs on the game's world
-- map (a legend, buttons, tools, layers, right-click choices) never shows on
-- it. While such a mod is on, the Map card's band has one more button, the
-- game's own map: it opens the game's full map with everything mods put on it,
-- found with the mouse and the controller. Putting that map away (Escape, the
-- Map key, B, its own Close) comes back to ZeD's map. ZeD's map stays the one
-- the Map key opens, and with no such mod on there is no button.
--
-- Which mods: told by the functions themselves. A function of the game's map
-- (G.CLASSES) that was written in a mod's file, not the game's and not ZeD's
-- (ZeD.StepAside.ownerOfFn), means that mod works on the game's map. The ones
-- that only say whether a map may be opened at all do not count (G.SKIP), nor
-- does a mod ZeD's map already supports. Looked at twice after the game
-- starts, once mods have put their hooks in; nothing runs after that.
--
--   ZeD.GameMap.find()      { [mod id] = its name }, the mods that work on it
--   ZeD.GameMap.open(win)   the game's map for that World window's player
-- ============================================================================

require "ZeD/Tr"
require "ZeD/SafeMode"
require "ZeD/ZeD_StepAside"
require "ZeD/ZeD_GameCall"
require "ZeD/MapsTab"
require "ZeD/MapsTabExt"
require "ZeD/ZeD_MapLayers"

ZeD = ZeD or {}
ZeD.GameMap = ZeD.GameMap or {}
local G = ZeD.GameMap

-- the game's map and the parts of it
G.CLASSES = { "ISWorldMap", "ISWorldMapSymbols", "ISWorldMapSymbolsTabPanel", "ISWorldMapKey", "ISWorldMapButtonPanel",
              "WorldMapOptions", "ISWorldMapSharing", "AnnotatedMapOverlay", "ISWorldMapSymbolTool",
              "ISWorldMapSymbolTool_AddSymbol", "ISWorldMapSymbolTool_AddNote",
              "ISWorldMapSymbolTool_EditAnnotation", "ISWorldMapSymbolTool_MoveAnnotation",
              "ISWorldMapSymbolTool_RotateAnnotation", "ISWorldMapSymbolTool_RemoveAnnotation",
              "ISWorldMapSymbolTool_Sharing" }

-- these say only whether and when a map opens, for ZeD's map as for the game's: nothing to see on it
G.SKIP = {
    ToggleWorldMap = true, HideWorldMap = true, IsAllowed = true, NeedsLight = true, shouldPause = true,
    checkKey = true, onKeyStartPressed = true, onKeyKeepPressed = true, onKeyReleased = true, OnPlayerDeath = true,
    _zedOrigToggle = true, _zedOrigHide = true, _zedOrigCheckKey = true,
}
-- (supported on ZeD's map, and not in ZeD.StepAside.SUPPORTED; or nothing of theirs for a player on the game's: Map Legend
-- UI shows the game's key, ZeD's Key button, and Spawn Selector marks spawn points in debug only)
G.SUPPORTED = { YouAreHere1993 = true, MapLegendUI = true, SpawnSelector = true }

--- The mods that work on the game's map.
function G.find()
    local SA = ZeD.StepAside
    local out = {}
    local mods = SA.mods()
    for _, cls in ipairs(G.CLASSES) do
        local c = _G[cls]
        if type(c) == "table" then
            for name, fn in pairs(c) do
                if type(fn) == "function" and not G.SKIP[name] then
                    local m = SA.ownerOfFn(fn, mods)
                    if m and not SA.SUPPORTED[m.id] and not G.SUPPORTED[m.id] then out[m.id] = m.name end
                end
            end
        end
    end
    return out
end

--- The game's map is on screen.
function G.up()
    local m = ISWorldMap_instance
    return m ~= nil and m:isVisible() == true
end

-- ---------------------------------------------------------------------------
-- open it, and come back
-- ---------------------------------------------------------------------------
-- The game's Show is reached through ISWorldMap.ShowWorldMap, so every mod that wraps it has its turn; ZeD's own in
-- the middle of them (Overrides/WorldMap.lua) sends this one call on to the game's.
ZeD.WorldMapHook = ZeD.WorldMapHook or {}
ZeD.WorldMapHook.vanillaWhen = ZeD.WorldMapHook.vanillaWhen or {}
table.insert(ZeD.WorldMapHook.vanillaWhen, { id = "gameMap", fn = function() return G._asking == true end })

local function ask(pn)
    G._asking = true
    local ok, err = pcall(ISWorldMap.ShowWorldMap, pn)
    G._asking = false
    if not ok then print("[ZeD] The game's map did not open: " .. tostring(err)) end
end

local function show(pn)
    local GC = ZeD.GameCall
    if GC.needed() and not ISWorldMap_instance and ISWorldMap._zedOrigShow then
        -- (42.23: making the game's map loads its labels, refused when a mod's function is under it: the game makes
        -- it. Wrapped by a mod, Show is then called again for the mod's own part.)
        GC.call(pn, ISWorldMap._zedOrigShow, nil, { done = function()
            if ISWorldMap.ShowWorldMap ~= ZeD.WorldMapHook.show then ask(pn) end
        end })
        return
    end
    ask(pn)
end

local WAIT_MS = 1000   -- how long the game's map may take to come up (about 0.1 s, when the game makes it)

-- the map put away again: ZeD's map unfolded as it was, when it was
local function comeBack(b)
    if not b.unfold or ZeD.Safe.on() then return end
    local W = ZeD_WorldWindow
    local win = W and W.getWindow and W.getWindow(b.pn)
    local pl = getSpecificPlayer(b.pn)
    if not pl or pl:isDead() then return end
    if not win or win ~= b.win or not W.isOpen(b.pn) or win._mapPopout or win._activeTab ~= "maps" then return end
    ZeD.MapsTab.openPopout(win)
    win._mapOwnsWindow = b.owns
end

local ticking = false
local tickEvent = Events and (Events.OnTickEvenPaused or Events.OnTick)
local function watch()
    local b = G._back
    if b then
        if G.up() then b.seen = true; return end
        if not b.seen and getTimestampMs() < b.till then return end
        G._back = nil
        local ok, err = pcall(comeBack, b)
        if not ok then print("[ZeD] The game's map: " .. tostring(err)) end
    end
    ticking = false
    tickEvent.Remove(watch)
end

function G.open(win)
    if not win or G._back or G.up() or ZeD.Safe.on() or not ZeD.MapsTab.isAllowed() then return end
    local pn = win.playerNum or 0
    local pl = getSpecificPlayer(pn)
    if not pl or pl:isDead() then return end
    local b = { win = win, pn = pn, owns = win._mapOwnsWindow, till = getTimestampMs() + WAIT_MS }
    if win._mapPopout and not win._mapPaperItem then
        b.unfold = true
        ZeD.MapsTab.closePopout(win, true)   -- (so the Map key and Escape are the game's map's while it is up)
    end
    G._back = b
    show(pn)
    if G.up() then b.seen = true
    elseif not ZeD.GameCall.needed() then b.till = 0 end   -- (a mod kept it shut: straight back)
    if tickEvent and not ticking then
        ticking = true
        tickEvent.Add(watch)
    end
end

-- ---------------------------------------------------------------------------
-- the button on the Map card's band
-- ---------------------------------------------------------------------------
local BTN = { id = "gamemap", icon = "map", activate = function(win) G.open(win) end }
local X = { order = 90 }
function X.button()
    BTN.text = ZeD.tr("UI_ZeD_Map_GameMap")
    return BTN
end

--- Looks for the mods; the button is there once one is found.
function G.check()
    local found = G.find()
    local names = {}
    for _, name in pairs(found) do names[#names + 1] = tostring(name) end
    G.found = found
    if #names == 0 or G.on then return G.on == true end
    G.on = true
    print("[ZeD] The game's map is offered on ZeD's, for " .. table.concat(names, ", "))
    ZeD.MapsTab.addExtension("gamemap", X)
    return true
end

-- a second after the game starts and ten seconds in (a mod may put its hooks in late)
local n = 0
local function early()
    n = n + 1
    if n ~= 60 and n ~= 600 then return end
    local ok, err = pcall(G.check)
    if not ok then print("[ZeD] The game's map: " .. tostring(err)) end
    pcall(ZeD.MapLayers.check)   -- (what they draw on it, on ZeD's: ZeD_MapLayers.lua)
    if n >= 600 then Events.OnTick.Remove(early) end
end
if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function()
        n = 0
        G._back = nil
        ZeD.MapLayers.reset()
        Events.OnTick.Remove(early)
        Events.OnTick.Add(early)
    end)
end

return G
