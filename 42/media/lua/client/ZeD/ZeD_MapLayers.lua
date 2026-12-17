-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MapLayers.lua
-- ============================================================================
-- WHAT MODS DRAW ON THE GAME'S MAP, ON ZeD'S (client; Dec 10 2026, 1.2)
-- ZeD's map is its own (MapsTab.lua). Most map mods draw by wrapping one of the game's map's functions: the game's
-- part runs, then theirs, with the map it is given. Here that function is run once more for ZeD's map, on a stand-in
-- that draws on it, reads its place and zoom, and leaves the game's own part nothing to do:
--
--   render, prerender   marks, routes, zones and labels, drawn over ZeD's map each frame
--   onMouseMove         what a mod reads at the pointer (the controller's cursor too)
--   onRightMouseUp      a mod's choices on the map's ground
--
-- Only a function that is a mod's now (ZeD.StepAside.ownerOfFn), asked when ZeD_GameMap.lua looks for such mods: with
-- none, nothing is added and nothing runs. Buttons and tools a mod puts on the game's map stay there (ZeD_GameMap.lua).
-- A mod's error is caught and said once; after FAILS of them that function is left alone.
--
-- Test: ZeDUI/tools/qa/map_layers_sim.lua
-- ============================================================================

require "ZeD/ZeD_StepAside"
require "ZeD/MapsTab"
require "ZeD/MapsTabExt"

ZeD = ZeD or {}
ZeD.MapLayers = ZeD.MapLayers or {}
local L = ZeD.MapLayers

local FAILS = 3
L.HOOKS = { "prerender", "onMouseMove", "render", "onRightMouseUp" }

-- mods whose part must not run on ZeD's map
L.NOT = {
    -- (Loot Tracker's support runs it; Better World Map sets a style of its own there)
    prerender = { LootTrackerB42 = true, BetterWorldMap = true },
    -- (Players On Map's support draws them; Immersive Held Map draws the held paper's own look)
    render = { POM = true, ImmersiveHeldMap = true },
    onRightMouseUp = { LootTrackerB42 = true, SandboxControl = true },   -- (its support; a cheat)
    -- (Aegis draws buttons only the game's map presses; Project Writing restyles the map and moves it)
    all = { AP = true, ProjectWriting = true },
}

local on, fails, said = {}, {}, {}
local function noop() end

-- ---------------------------------------------------------------------------
-- the stand-in for the game's map
-- ---------------------------------------------------------------------------
local quietApi = {   -- (what the game's prerender asks before it draws: its labels are loaded, its style is right)
    getSymbolsAPIv2 = function() return { initDefaultAnnotations = noop } end,
    getBoolean = function() return getCore():getOptionColorblindPatterns() end,
}

local function standIn(mp, win)
    local s = mp._zedLayers
    if not s then
        s = setmetatable({}, { __index = ISWorldMap })
        mp._zedLayers = s
        for _, name in ipairs({ "updateJoypad", "renderPrintMedia", "renderStashMaps", "positionStashMap", "checkTerrainImage",
                                "closePrintMedia", "closeStashMap", "renderJoypadPrompt", "setStencilRect", "clearStencilRect",
                                "setX", "setY", "setWidth", "setHeight", "setVisible", "addChild", "removeChild",
                                "bringToTop", "addToUIManager", "removeFromUIManager" }) do
            s[name] = noop   -- (no stencil of its own: they do not nest, and the map's is on)
        end
        s.zedMap = mp
        s.background = false
        s.perspectiveBtn = { setImage = noop }
        s.keyUI = { setIso = noop }
        s.symbolsUI = {
            prerenderMap = noop, canWrite = noop, canErase = noop, isVisible = noop, getJoypadAButtonText = noop,
            onMouseMoveMap = noop,
            -- (no mark under the pointer: ZeD's map asks only on empty ground. It said "done" for an admin, so the game's
            -- admin rows stayed off, but a mod that asks first itself (Wess Admin Tools) then added nothing: now the
            -- game's rows go on and come off again (GAME_ROWS), and ZeD's own admin rows follow, MapsTab.lua)
            onRightMouseUpMap = noop,
        }
        -- the last the game's prerender does, then the mods': the map itself from here on
        function s.pickMouseOverStreet(t) t.mapAPI = mp.mapAPI end
        function s.getMouseX() return (ZeD.MapsTabExt.pointer(mp)) end
        function s.getMouseY() local _, y = ZeD.MapsTabExt.pointer(mp); return y end
        function s.drawTexture(t, tex, ...)
            if tex then return ISUIElement.drawTexture(t, tex, ...) end   -- (the game's cross: there is none)
        end
        function s.close()
            local w = mp._parentWin
            if w and w._mapPopout then ZeD.MapsTab.closePopout(w) end
        end
    end
    s.javaObject, s.mapAPI = mp.javaObject, mp.mapAPI
    s.x, s.y, s.width, s.height = mp:getX(), mp:getY(), mp:getWidth(), mp:getHeight()
    s.playerNum = win and win.playerNum or 0
    s.character = getSpecificPlayer(s.playerNum)
    return s
end

--- One of the map's functions, with the mods on it, on ZeD's map; what it returned.
function L.run(name, mp, win, ...)
    if not on[name] or (fails[name] or 0) >= FAILS then return nil end
    local s = standIn(mp, win)
    if name == "prerender" then s.mapAPI = quietApi end
    -- what the game's part would change besides the map, put back after
    local inst, inst2, dark = ISWorldMap_instance, ISWorldMap.instance, MapUtils and MapUtils.renderDarkModeOverlay
    if dark then MapUtils.renderDarkModeOverlay = noop end
    local chat = ISChat and ISChat.chat   -- (on a server the game's render brings the chat to the front)
    if chat then ISChat.chat = nil end
    -- (a right-click: every part adds to the one menu of this click; the game's own get would empty it each time, and
    -- the mods that open their own menu with it would drop each other's rows, and ZeD's extensions')
    local get = nil
    if name == "onRightMouseUp" and ISContextMenu then
        get = ISContextMenu.get
        local pn = s.playerNum
        ISContextMenu.get = function(p, ...)
            local m = (p == pn) and getPlayerContextMenu(p) or nil
            if m and m:getIsVisible() and (m.numOptions or 1) > 1 then return m end
            return get(p, ...)
        end
    end
    local ok, r = pcall(ISWorldMap[name], s, ...)
    if get then ISContextMenu.get = get end
    if chat then ISChat.chat = chat end
    if dark then MapUtils.renderDarkModeOverlay = dark end
    ISWorldMap_instance, ISWorldMap.instance = inst, inst2
    if name == "render" then getWorld():setDrawWorld(true) end
    if ok then return r end
    fails[name] = (fails[name] or 0) + 1
    if not said[name] then said[name] = true; print("[ZeD] MapLayers: " .. name .. ": " .. tostring(r)) end
    return nil
end

local X = { order = 95 }
function X.drawMap(mp, win)
    if not mp.mapAPI or not mp.javaObject or ZeD.GameMap.up() then return end
    L.run("prerender", mp, win)
    if not mp.dragging then L.run("onMouseMove", mp, win, 0, 0) end
    L.run("render", mp, win)
end
-- the game's own rows on its map's menu for an admin (ISWorldMap:onRightMouseUp): ZeD's map has its own, so they come off
local GAME_ROWS = { "Show Cell Grid", "Show Tile Grid", "Hide Unvisited Areas", "Isometric", "Reapply Style",
                    "IGUI_ZombiePopulation_TeleportHere", "Virtual Animals", "Add Tracks" }
local function gameRow(name)
    for _, row in ipairs(GAME_ROWS) do
        if name == (row:find("_", 1, true) and getText(row) or row) then return true end
    end
    return false
end
function X.groundMenu(mp, win, x, y)
    if not on.onRightMouseUp or not mp.mapAPI then return false end
    local pn = win and win.playerNum or 0
    local menu = getPlayerContextMenu(pn)
    local before = (menu and menu:getIsVisible() and menu.options) and #menu.options or 0
    local said = L.run("onRightMouseUp", mp, win, x, y) == true
    menu = getPlayerContextMenu(pn)
    if menu and menu:getIsVisible() and menu.options and ZeD.MapsTab.isMapAdmin() and menu.removeOptionByName then
        -- (the game's rows come straight after what was on the menu: its part runs under the mods'. Only those are
        -- taken off, one by one from there, so a mod's own row of the same words stays)
        local o = menu.options[before + 1]
        while o and gameRow(o.name) do
            menu:removeOptionByName(o.name)
            o = menu.options[before + 1]
        end
    end
    -- (some add to the menu and say nothing)
    local any = menu ~= nil and menu:getIsVisible() and (menu.numOptions or 1) > 1
    if said and not any and menu and menu:getIsVisible() then menu:setVisible(false) end   -- (only the game's rows were on it)
    return any
end

--- Which of the map's functions are a mod's now (ZeD_GameMap.lua asks when it looks for such mods).
function L.check()
    local mods = ZeD.StepAside.mods()
    local ids = {}
    for _, m in ipairs(mods) do ids[m.id] = true end
    local function barred(t)
        for id in pairs(t or {}) do if ids[id] then return true end end
        return false
    end
    local any = false
    for _, name in ipairs(L.HOOKS) do
        local fn = ISWorldMap and ISWorldMap[name]
        on[name] = type(fn) == "function" and not barred(L.NOT.all) and not barred(L.NOT[name])
            and ZeD.StepAside.ownerOfFn(fn, mods) ~= nil
        any = any or on[name]
    end
    if any then ZeD.MapsTab.addExtension("maplayers", X) end
    return any
end

function L.reset() on, fails = {}, {} end

return L
