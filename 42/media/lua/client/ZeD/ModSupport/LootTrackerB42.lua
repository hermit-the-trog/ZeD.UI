-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LootTrackerB42.lua
-- ============================================================================
-- SUPPORT FOR LOOT TRACKER (mod id LootTrackerB42, Workshop 3823828778). Client.
--
-- The mod keeps which containers of each building the player has searched and
-- shows it on the map: each building colored by how far it is searched, a
-- "7/10" count, its tags, cars and items; a right-click on a building gives
-- its Loot Tracker menu (mark cleared, reset, town progress). It reads all of
-- this from the game's own screens: a container counts once it has stayed
-- picked in the game's loot window for the mod's misclick time (sandbox
-- MisclickSeconds, 1.5 s), and it draws and adds its menu by wrapping the
-- game's world map (ISWorldMap prerender and onRightMouseUp). ZeD replaces
-- both screens, so with ZeD on a container opened in the World window never
-- counted (taking an item out did: that is the game's transfer action) and the
-- map showed none of it. A player's report (Lark, a hosted server, Dec 5 2026;
-- the director: "Add support").
--
--   * Searched: a container the player picked (the strip, a click on it in the
--     world, the pad) and kept shown in the World window's lists for the mod's
--     misclick time counts, through the mod's own LootTracker.markOpened (its
--     rules: no bags, no floor, no cars or bodies, inside a building), and
--     LootTracker.updateSeen keeps its item count when it leaves the list, as
--     the mod does when the player moves off a container. One the window shows
--     on its own (on opening, on a turn, as one comes into reach) does not
--     count until he picks it, as the game's loot page shows one on its own and
--     the mod counts only his picks (QA's look, Dec 5 2026).
--   * The map: ZeD's map runs the mod's own drawing and its own right-click
--     menu, so they look and work as the mod made them, its add-ons' layers and
--     menu lines included. How: under the mod's wrappers on ISWorldMap (it
--     wraps at game start) sits ZeD's stand-in, put there as this file loads.
--     Called on ZeD's map with the pass flag set, the stand-in does nothing, so
--     the call runs only the mod's part; on the game's own map (safe mode) it is
--     the game's own.
--   * The band gets the mod's Loot: On / Off button; the side list a Loot
--     Tracker section with the mod's windows (Tags, Towns and its add-ons'),
--     the ones the game's map had as buttons. The Items window is left out: it
--     shuts unless the game's own map is open, and moves that map.
-- The mini-map: ZeD has none (Overrides/MiniMap.lua), so the mod's mini-map
-- drawing has nowhere to go.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "LootTrackerB42"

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
require "ZeD/ContainerGates"
require "ZeD/MapsTab"
require "ZeD/MapsTabExt"
require "ISUI/Maps/ISWorldMap"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.LootTracker = S

local PASS = "_zedLootPass"

-- the mod's table (it loads in its own order; read when used)
local function LT() return LootTracker end

-- ----------------------------------------------------------------------------
-- THE STAND-IN under the mod's map wrappers (before game start, when it wraps)
-- ----------------------------------------------------------------------------
if ISWorldMap and not ISWorldMap._zedLootStub then
    local gamePrerender, gameRightUp = ISWorldMap.prerender, ISWorldMap.onRightMouseUp
    ISWorldMap.prerender = function(self, ...)
        if rawget(self, PASS) then return end
        return gamePrerender(self, ...)
    end
    ISWorldMap.onRightMouseUp = function(self, ...)
        if rawget(self, PASS) then return false end
        return gameRightUp(self, ...)
    end
    ISWorldMap._zedLootStub = true
end

-- One of ISWorldMap's methods on ZeD's map with the pass flag up: only the mod's part runs.
-- (Dec 22 2026: three errors and the mod's part is left alone for the game, as the other map extensions do: a mod that
-- throws did so on every frame the map was up)
local FAILS = 3
function S.through(mp, method, ...)
    if (S._fails or 0) >= FAILS then return nil end
    local fn = ISWorldMap and ISWorldMap[method]
    if not fn then return nil end
    if mp.playerNum == nil then
        local p = mp.playerObj
        mp.playerNum = p and p:getPlayerNum() or 0
    end
    rawset(mp, PASS, true)
    local ok, r = pcall(fn, mp, ...)
    rawset(mp, PASS, nil)
    if ok then return r end
    S._fails = (S._fails or 0) + 1
    if not S._errOnce then
        S._errOnce = true
        print("[ZeD] Loot Tracker on ZeD's map failed: " .. tostring(r))
    end
    return nil
end

-- ----------------------------------------------------------------------------
-- SEARCHED: a container the World window shows for the mod's misclick time
-- ----------------------------------------------------------------------------
local watch = {}      -- inv -> { t = ms it began showing, counted = bool }
local tickN = 0

function S.misclickMs()
    local L = LT()
    local s = 1.5
    if L and L.sandbox then s = tonumber(L.sandbox("MisclickSeconds", 1.5)) or 1.5 end
    if s < 0 then s = 0 end
    return s * 1000
end

-- One look (every 5 ticks): new containers on the World window's lists start a watch; one shown long enough counts;
-- one that has left the lists has its item count kept and its watch ends. now: ms.
function S.poll(now)
    local L = LT()
    if not (L and L.markOpened) then return end
    local G = ZeD.ContainerGates
    local shown = G.shownList("world")
    local on = {}
    for _, inv in ipairs(shown) do
        on[inv] = true
        local w = watch[inv]
        if not w then
            local okC, counts = pcall(L.shouldCount, inv)
            w = { t = now, counted = false, skip = not (okC and counts) }
            watch[inv] = w
        end
        -- (the window's own pick: its clock starts when he picks it)
        if not w.skip and not w.counted and S.byWindow(inv) then w.t = now end
        if not w.skip and not w.counted and now - w.t >= S.misclickMs() then
            w.counted = true
            pcall(L.markOpened, inv)
        end
    end
    for inv, w in pairs(watch) do
        if not on[inv] then
            if w.counted and L.updateSeen then pcall(L.updateSeen, inv) end
            watch[inv] = nil
        end
    end
end

-- on show only because the World window chose it itself
function S.byWindow(inv)
    local W = ZeD_WorldWindow
    if not (W and W.chosenByWindow) then return false end
    local ok, r = pcall(W.chosenByWindow, inv)
    return ok and r == true
end

function S.tick()
    tickN = tickN + 1
    if tickN % 5 ~= 0 then return end
    S.poll(getTimestampMs())
end

ZeD.ContainerGates.trackShown()
local tickEvent = Events.OnTickEvenPaused or Events.OnTick
tickEvent.Add(S.tick)

-- ----------------------------------------------------------------------------
-- THE MAP: the mod's drawing, its menu, its button and its windows
-- ----------------------------------------------------------------------------
local function overlayOn()
    local L = LT()
    local d = L and L.data and L.data()
    if not d then return false end
    return not (d.settings and d.settings.overlay == false)
end

-- the mod's own label for an add-on's button (its text, or what its text function says)
local function labelOf(b)
    local t = b.text
    if type(t) == "function" then
        local ok, s = pcall(t)
        return ok and s ~= nil and tostring(s) or nil
    end
    return t ~= nil and tostring(t) or nil
end

local SKIP_BUTTONS = { LT_Items = true }   -- (shuts unless the game's own map is open)

ZeD.MapsTab.addExtension(MOD_ID, {
    order = 40,
    drawMap = function(mp, win)
        if mp._paperItem then return end
        S.through(mp, "prerender")
    end,
    groundMenu = function(mp, win, x, y, absX, absY)
        if mp._paperItem then return false end
        return S.through(mp, "onRightMouseUp", x, y) == true
    end,
    button = function(win)
        local L = LT()
        if not (L and L.data) then return nil end
        local on = overlayOn()
        local text = on and L.text("IGUI_LootTracker_LootOn", "Loot: On") or L.text("IGUI_LootTracker_LootOff", "Loot: Off")
        local hint = L.text("IGUI_LootTracker_LootTooltip",
            "Show or hide building colours and 7/10 counts on the map (tag markers stay)")
        return { id = "lt_overlay", text = text, hint = text, help = hint, on = on, activate = function()
            local d = L.data()
            if not d then return end
            d.settings = d.settings or {}
            d.settings.overlay = (d.settings.overlay == false)
        end }
    end,
    side = function(win)
        local L = LT()
        local list = L and L.MapButtons
        if not list or #list == 0 then return nil end
        local rows = {}
        for _, b in ipairs(list) do
            if type(b) == "table" and not SKIP_BUTTONS[b.id] and type(b.onClick) == "function" then
                local title = labelOf(b)
                if title then
                    rows[#rows + 1] = { key = "lt:" .. tostring(b.id or #rows), title = title,
                        activate = function(w) pcall(b.onClick, w and w._worldMapPanel) end }
                end
            end
        end
        if #rows == 0 then return nil end
        return { key = "loottracker", title = L.text("IGUI_LootTracker_MenuTitle", "Loot Tracker"), count = #rows,
                 rows = rows }
    end,
})
