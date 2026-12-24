-- ZeD-UI/42/media/lua/client/ZeD/Overrides/WorldMap.lua
-- ============================================================================
-- WORLD MAP HOOK (override, client) — the "Map" key, the mini-map click, the
-- D-pad wheel slice and the equipped-item HUD button all funnel through
-- ISWorldMap.ToggleWorldMap / ShowWorldMap / HideWorldMap. Every one of
-- those now opens ZeD's unfolded map (World window → Maps tab → pop-out)
-- instead of the vanilla full-screen map. Vanilla is only reached when ZeD
-- cannot serve the request (no player, world not loaded, pop-out failed),
-- and always while ZeD's safe mode is on.
--
-- Vanilla's rules still decide whether there is a map to read. Show refuses
-- when the server or sandbox turns the world map off (and in the Tutorial),
-- as vanilla's does. Toggle opens through vanilla's own Toggle, which
-- checks the light ("Too dark to read."), refuses after a splitscreen death,
-- and queues the short map-reading action whose end calls Show, so ZeD's map
-- costs what vanilla's costs. Only closing an open pop-out skips all of that,
-- so the map can always be put away in the dark.
-- ============================================================================

require "ZeD/SafeMode"

if not ISWorldMap then return end

-- the originals, kept once (a Lua reload of this file must not wrap the wrappers)
ISWorldMap._zedOrigShow   = ISWorldMap._zedOrigShow   or ISWorldMap.ShowWorldMap
ISWorldMap._zedOrigHide   = ISWorldMap._zedOrigHide   or ISWorldMap.HideWorldMap
ISWorldMap._zedOrigToggle = ISWorldMap._zedOrigToggle or ISWorldMap.ToggleWorldMap
local _origShow   = ISWorldMap._zedOrigShow
local _origHide   = ISWorldMap._zedOrigHide
local _origToggle = ISWorldMap._zedOrigToggle

-- Returns true when ZeD handled the request.
local function _zedOpenUnfolded(playerNum)
    playerNum = playerNum or 0
    if not ZeD.windowsFor(playerNum) then return false end   -- (split-screen: the game's own map, ZeD.windowsFor)
    if not (ZeD and ZeD.MapsTab and ZeD.MapsTab.openPopout) then return false end
    if not (ZeD_WorldWindow and ZeD_WorldWindow.open and ZeD_WorldWindow.getWindow) then return false end
    if not getSpecificPlayer(playerNum) then return false end

    local opened = false   -- (the World window opened here, only for the map: KISS #25)
    if not ZeD_WorldWindow.isOpen(playerNum) then
        local ok = pcall(ZeD_WorldWindow.open, playerNum)
        if not ok then return false end
        opened = true
    end
    local win = ZeD_WorldWindow.getWindow(playerNum)
    if not win then return false end
    -- the map put away by the Map key again, B or Escape closes a World window it opened with it
    -- (MapsTab.closePopout); one that was up already stays (KISS #25)
    if opened then win._mapOwnsWindow = true
    elseif not win._mapPopout then win._mapOwnsWindow = nil end
    -- a paper map in the unfolded window (PaperMap.lua) is put away for the world map
    -- (the World window stays: the world map opens in it)
    if win._mapPopout and win._mapPaperItem then ZeD.MapsTab.closePopout(win, true) end

    -- The tab strip stamps its hit zones during render, so a freshly opened
    -- window has none yet. Try now, then retry for a handful of ticks.
    local tries = 0
    local function attempt()
        tries = tries + 1
        local strip = win._actionTabStrip
        if strip and strip._hitZones then
            for _, z in ipairs(strip._hitZones) do
                if z.id == "tab:maps" then
                    if win._activeTab ~= "maps" then strip:onMouseDown(z.x + 2, z.y + 2) end
                    ZeD.MapsTab.openPopout(win)
                    return true
                end
            end
        end
        return false
    end
    if attempt() then return true end
    -- (one that fails is not tried again: it failed on every tick until the game closed. QA's hunt c51-B3, Dec 22 2026)
    local function tick()
        local ok, done = pcall(attempt)
        if not ok then print("[ZeD] WorldMap: the map did not unfold: " .. tostring(done)) end
        if not ok or done or tries >= 15 then Events.OnTick.Remove(tick) end
    end
    Events.OnTick.Add(tick)
    return true
end

-- The map looks where it was asked to (vanilla's reveal-on-map for print media, a map
-- item's Read): once the World window's map widget exists (it is built on the Maps
-- tab's first draw), it is centred and zoomed there.
local function _centerWhenReady(playerNum, centerX, centerY, zoom)
    if not (centerX and centerY) then return end
    local tries = 0
    local function tick()
        tries = tries + 1
        local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerNum)
        local mp = win and win._worldMapPanel
        if mp and mp.mapAPI then
            Events.OnTick.Remove(tick)   -- (first: a place that is no number fails once, as in the game's own map. c51-B3)
            mp.mapAPI:centerOn(centerX, centerY)
            if zoom then mp.mapAPI:setZoom(zoom) end
            if ZeD.FlyerMap and ZeD.FlyerMap.flash then ZeD.FlyerMap.flash(centerX, centerY) end   -- (the place pulses)
        elseif tries > 60 then
            Events.OnTick.Remove(tick)
        end
    end
    Events.OnTick.Add(tick)
end

-- Mods that open the game's map to read or write its marks (Custom Map Labels does, at game start) need the game's
-- map object to exist. A ModSupport file adds a { id, fn } to ZeD.WorldMapHook.vanillaWhen (this file may load
-- before or after it, so both make the table); while any fn(playerNum) says yes the call goes to the game's own
-- Show, whose map the mod then closes itself.
ZeD = ZeD or {}
ZeD.WorldMapHook = ZeD.WorldMapHook or {}
ZeD.WorldMapHook.vanillaWhen = ZeD.WorldMapHook.vanillaWhen or {}
local function _vanillaAsked(playerNum)
    for _, e in ipairs(ZeD.WorldMapHook.vanillaWhen) do
        local ok, yes = pcall(e.fn, playerNum)
        if ok and yes then return true end
    end
    return false
end

function ISWorldMap.ShowWorldMap(playerNum, centerX, centerY, zoom)
    if ZeD.Safe.on() then return _origShow(playerNum, centerX, centerY, zoom) end   -- safe mode: vanilla's map
    if _vanillaAsked(playerNum) then return _origShow(playerNum, centerX, centerY, zoom) end
    if not ZeD.MapsTab.isAllowed() then return end   -- no world map on this server / sandbox, or the Tutorial (vanilla's first check)
    if _zedOpenUnfolded(playerNum) then _centerWhenReady(playerNum, centerX, centerY, zoom); return end
    return _origShow(playerNum, centerX, centerY, zoom)
end
ZeD.WorldMapHook.show = ISWorldMap.ShowWorldMap   -- (ZeD's own: ZeD_GameMap.lua asks whether a mod wraps it)

-- The game's own map is up (ZeD_GameMap.lua opened it, or it was wanted above): it is the one the key and the calls
-- put away. Its close saves the options, which 42.23's release candidates refused to anything a mod's function is under, so
-- on 42.23 the game runs it (ZeD_GameCall.lua).
local function _gameMapUp()
    return ISWorldMap_instance ~= nil and ISWorldMap_instance:isVisible() == true
end
local function _closeGameMap(playerNum)
    local GC = ZeD.GameCall
    if GC and GC.needed() then GC.call(ISWorldMap_instance, ISWorldMap_instance.close); return end
    return _origHide(playerNum)
end

function ISWorldMap.HideWorldMap(playerNum)
    -- (split-screen: another player's map is the game's own, ZeD.windowsFor)
    if ZeD.Safe.on() or not ZeD.windowsFor(playerNum or 0) then return _origHide(playerNum) end
    local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerNum)
    if win and win._mapPopout and not win._mapPaperItem and ZeD.MapsTab and ZeD.MapsTab.closePopout then
        ZeD.MapsTab.closePopout(win)
        return
    end
    if _gameMapUp() then return _closeGameMap(playerNum) end
    -- (the game's own Hide counts on its Show having made the game's map; under ZeD's there may be none: a mod's call
    -- to put the map away threw. QA's hunt c51-S3, Dec 23 2026)
    if not ISWorldMap_instance then return end
    return _origHide(playerNum)
end

function ISWorldMap.ToggleWorldMap(playerNum)
    if ZeD.Safe.on() or not ZeD.windowsFor(playerNum or 0) then return _origToggle(playerNum) end
    local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerNum)
    if win and win._mapPopout and not win._mapPaperItem then   -- (closing never waits on the light, as in vanilla)
        ZeD.MapsTab.closePopout(win)
        return
    end
    if _gameMapUp() then return _closeGameMap(playerNum) end
    -- (a paper map open: the Map key reads the world map, as in vanilla, where it opens over
    -- the paper; ZeD's puts the paper away when the world map opens: _zedOpenUnfolded)
    -- Opening is vanilla's: its Allow / light / post-death checks, then the
    -- map-reading action, which ends in ShowWorldMap above and so in ZeD's map.
    return _origToggle(playerNum)
end

-- The Map key while paused (QA B11, Nov 27 2026). The game's key check lets a paused key through only while its
-- own map is up (ISWorldMap.checkKey), and ZeD's never is, so M could not fold ZeD's map at game speed 0 (Escape
-- could). With ZeD's world map unfolded the paused key goes through on the game's other rules, so its release
-- reaches Toggle above and folds it. Anything else (the game's own map, a paper map, the game running) is the
-- game's answer, untouched.
ISWorldMap._zedOrigCheckKey = ISWorldMap._zedOrigCheckKey or ISWorldMap.checkKey
local _origCheckKey = ISWorldMap._zedOrigCheckKey

local function _zedMapUnfolded(playerNum)
    local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerNum)
    return win ~= nil and win._mapPopout ~= nil and not win._mapPaperItem
end

if _origCheckKey then
    function ISWorldMap.checkKey(key)
        if _origCheckKey(key) then return true end
        if getGameSpeed() ~= 0 then return false end
        if ZeD.Safe.on() or not ZeD.windowsFor(0) or not _zedMapUnfolded(0) then return false end
        -- the game's own checks, the pause aside
        if not getCore():isKey(KeybindId.MAP, key) then return false end
        if not ZeD.MapsTab.isAllowed() or getCore():isTutorial() then return false end
        if MainScreen.instance and not MainScreen.instance.inGame then return false end
        local playerObj = getSpecificPlayer(0)
        return playerObj ~= nil and not playerObj:isDead()
    end
end

print("[ZeD] Overrides/WorldMap: ISWorldMap Show/Hide/Toggle routed to the ZeD map pop-out")
