-- ZeD-UI/42/media/lua/client/ZeD/Overrides/CharacterInfo.lua
-- ============================================================================
-- THE GAME'S CHARACTER WINDOW HOOK (override, client)
-- Everything that shows one of the pages of the game's own Character window
-- goes through ISCharacterInfoWindow:toggleView(viewName) on the window
-- getPlayerInfoPanel(n) returns: the game's keys (Skills, Health, Info,
-- Protection: xpUpdate.displayCharacterInfo), its HUD Health button
-- (ISEquippedItem), its health page's own buttons, and other mods that open
-- the page they care about (Mini Health Panel's click on its body figure,
-- `self.infopanel:toggleView(getText("IGUI_XP_Health"))`). Each of those now
-- lands on ZeD's Character window on the matching tab; the game's window never
-- shows. The same page asked for again closes the windows when that key opened
-- them, else folds the tab's drawer, as the game's toggle closes its window
-- (KISS #25).
--   Health -> Health | Skills -> Skills | Info -> Identity
--   Protection -> Equipment (its protection list) | ClothingIns -> Thermal
--   a page another mod added to the game's window -> ZeD's tab of that name
--   (ModSupport tabs), when there is one
-- Vanilla runs when ZeD declines (no such tab, the windows cannot open: a dead
-- character, the Tutorial) and always while safe mode is on. While the game is
-- paused the Character window opens alone and is for looking until it plays
-- again (ZeD_PausedLook.lua). The hooks keep the vanilla functions once
-- (_zedOrig*), so a Lua reload never wraps the wrapper.
-- ============================================================================

require "ZeD/SafeMode"
require "ZeD/ZeD_CharacterWindow"
require "XpSystem/ISUI/ISCharacterInfoWindow"

if not ISCharacterInfoWindow then return end

ZeD = ZeD or {}
ZeD.CharInfoRoute = ZeD.CharInfoRoute or { count = 0 }
local Route = ZeD.CharInfoRoute

-- the game's page names (its own words, the language's) -> ZeD's Character window tabs
local function tabFor(viewName)
    if type(viewName) ~= "string" then return nil end
    local map = {
        { "IGUI_XP_Health", "health" },
        { "IGUI_XP_Skills", "skills" },
        { "IGUI_XP_Info", "identity" },
        { "IGUI_XP_Protection", "equip" },
        { "IGUI_XP_ClothingIns", "thermal" },
    }
    for _, m in ipairs(map) do
        if viewName == getText(m[1]) then return m[2] end
    end
    -- a page a mod added to the game's window, with a ZeD tab of the same name
    local ext = ZeD_CharacterWindow and ZeD_CharacterWindow._extTabs or {}
    for id, def in pairs(ext) do
        local ok, label = pcall(function() return def.label and def.label() end)
        if ok and label == viewName then return id end
    end
    return nil
end

-- ZeD's Character window on a tab (the pair opens as the inventory key opens it). toggle:
-- the tab already showing folds its drawer, as a second press of the tab does. Returns
-- true when ZeD has it (the click may land a few ticks later, when the strip has drawn).
function ZeD_CharacterWindow.openTab(playerNum, tabId, toggle)
    playerNum = playerNum or 0
    -- (split-screen: another player's page is the game's own window, which toggleView below falls back to)
    if not ZeD.windowsFor(playerNum) then return false end
    if not getSpecificPlayer(playerNum) then return false end
    -- (KISS #25: what this key press opened, so the same key again closes it)
    local byKey, opened = toggle == true, nil
    if not ZeD_CharacterWindow.isOpen(playerNum) then
        local worldWas = ZeD_WorldWindow and ZeD_WorldWindow.isOpen and ZeD_WorldWindow.isOpen(playerNum)
        ZeD_CharacterWindow.toggleBothPaired(playerNum)
        if not ZeD_CharacterWindow.isOpen(playerNum) then return false end
        toggle = false
        opened = { tab = tabId, world = not worldWas }
    end
    local win = ZeD_CharacterWindow.getWindow(playerNum)   -- (the asking player's window)
    if not win then return false end
    -- The same key again closes what it opened, as the game's second press closes its page: the windows this
    -- key opened on this tab close again (the World window only if it came with them); windows that were up
    -- already only fold the tab, as before. (KISS #25)
    local mine = win._keyOpened
    if toggle and mine and mine.tab == tabId and win._activeTab == tabId and win._drawerOpen and win._drawerMode == "tab" then
        win._keyOpened = nil
        if mine.world and ZeD_WorldWindow and ZeD_WorldWindow.close then pcall(ZeD_WorldWindow.close, playerNum) end
        if ZeD_CharacterWindow.isOpen(playerNum) then ZeD_CharacterWindow.toggle(playerNum) end
        return true
    end
    win._keyOpened = byKey and opened or nil
    -- (rolled up by the hover roll-up: down first, its roll-up counted again from now)
    if win.windowShaded then
        win._autoShaded = false
        win:setWindowShaded(false)
        win._outSince = getTimestampMs() + 500
    end
    local showing = win._activeTab == tabId and win._drawerOpen and win._drawerMode == "tab"
    if showing and not toggle then return true end
    local pending = true
    local function attempt()
        if not pending then return true end
        local strip = win._tabStripPanel
        for _, z in ipairs(strip and strip._hitZones or {}) do
            if z.id == "tab:" .. tabId then
                pending, win._tabWant = false, nil
                strip:onMouseDown(z.x + 2, z.y + 2)
                return true
            end
        end
        return false
    end
    if not attempt() then
        -- (the drawn frames, not the game's ticks: a paused game has no ticks, and the window opens while
        -- paused now)
        local ev = Events.OnRenderTick or Events.OnTick
        win._tabWant = tabId   -- (out of the strip's sight: it scrolls there on its next draw)
        local tries = 0
        local function tick()
            tries = tries + 1
            if attempt() or tries >= 20 then win._tabWant = nil; ev.Remove(tick) end
        end
        ev.Add(tick)
    end
    return true
end

-- the original, kept once (a Lua reload of this file must not wrap the wrapper)
ISCharacterInfoWindow._zedOrigToggleView = ISCharacterInfoWindow._zedOrigToggleView or ISCharacterInfoWindow.toggleView
local _origToggleView = ISCharacterInfoWindow._zedOrigToggleView

function ISCharacterInfoWindow:toggleView(viewName)
    if ZeD.Safe.on("charinfo") then return _origToggleView(self, viewName) end
    local ok, handled = pcall(function()
        local tab = tabFor(viewName)
        if not tab then return false end
        local playerNum = self.playerNum or 0
        if not ZeD_CharacterWindow.openTab(playerNum, tab, true) then return false end
        -- the game's window stays away (it may have been shown some other way)
        if self:getIsVisible() then self:setVisible(false); self:removeFromUIManager() end
        Route.count = Route.count + 1
        Route.last = { view = viewName, tab = tab, player = playerNum, ms = getTimestampMs() }
        return true
    end)
    if ok and handled then return end
    if not ok then print("[ZeD] CharacterInfo: toggleView route failed: " .. tostring(handled)) end
    return _origToggleView(self, viewName)
end

-- The game's window never shows at a game's start while ZeD is on.
-- The game decides its start visibility from layout.ini, which is
-- kept per screen size: on a screen size the player has not used before there is no
-- entry, and the window keeps its default, visible (the game's own first-run look); on
-- one they have, it comes back the way their last game without ZeD left it. Either way
-- ISPlayerDataObject.createUI shows it when `visibleOnStartup` is true after initialise
-- (where the game sets it from the restored state). So the flag is cleared after the
-- game's initialise while ZeD is on; in safe mode the game's rule stands. Without this,
-- on a 1280x800 screen the game's Info page sat under ZeD's windows a whole run.
-- The rule: the game's Character Info panel stays hidden while ZeD is on, whatever
-- opened it — and clearing the flag in initialise alone was too early.
-- The game sets it in createChildren (run by addToUIManager, after initialise), where it
-- restores the saved layout first; layout.ini's "[1280x800] charinfowindow ... visible=true"
-- shows the window there (ISLayoutManager.DefaultRestoreWindow) and the flag follows
-- (`self.visibleOnStartup = self:getIsVisible()`), so ISPlayerDataObject.createUI showed it.
-- Now, while ZeD is on: the window is hidden and the flag cleared after createChildren;
-- a watch over the first ticks of a game hides it again if anything shows it; and its
-- SaveLayout writes visible=false, so the next game does not restore it shown. The
-- player's layout.ini is never edited; in safe mode all three stand aside (the game's
-- own rules), and ZeD coming back hides a window the game left open.
ISCharacterInfoWindow._zedOrigInitialise = ISCharacterInfoWindow._zedOrigInitialise or ISCharacterInfoWindow.initialise
local _origInitialise = ISCharacterInfoWindow._zedOrigInitialise
function ISCharacterInfoWindow:initialise(...)
    _origInitialise(self, ...)
    if not ZeD.Safe.on("charinfo") then self.visibleOnStartup = false end
end

-- the game's window out of sight (left in the UI manager, as the game keeps it)
local function hideGameWindow(w)
    if w and w.getIsVisible and w:getIsVisible() then w:setVisible(false) end
end

ISCharacterInfoWindow._zedOrigCreateChildren = ISCharacterInfoWindow._zedOrigCreateChildren or ISCharacterInfoWindow.createChildren
local _origCreateChildren = ISCharacterInfoWindow._zedOrigCreateChildren
function ISCharacterInfoWindow:createChildren(...)
    _origCreateChildren(self, ...)
    if ZeD.Safe.on("charinfo") then return end
    self.visibleOnStartup = false
    hideGameWindow(self)
end

ISCharacterInfoWindow._zedOrigSaveLayout = ISCharacterInfoWindow._zedOrigSaveLayout or ISCharacterInfoWindow.SaveLayout
local _origSaveLayout = ISCharacterInfoWindow._zedOrigSaveLayout
function ISCharacterInfoWindow:SaveLayout(name, layout)
    _origSaveLayout(self, name, layout)
    if not ZeD.Safe.on("charinfo") and layout and layout.visible ~= nil then layout.visible = "false" end
end

-- the first ticks of a game: whatever shows the game's window as the game starts (its own
-- start-up rule, a saved layout, another mod's start-up) is answered by hiding it again
local WATCH_TICKS = 120
local watchLeft = 0
local function watchTick()
    watchLeft = watchLeft - 1
    if not ZeD.Safe.on("charinfo") then
        for n = 0, 3 do
            local ok, w = pcall(getPlayerInfoPanel, n)
            if ok and w then hideGameWindow(w) end
        end
    end
    if watchLeft <= 0 then Events.OnTick.Remove(watchTick) end
end
local function startWatch()
    if watchLeft <= 0 then Events.OnTick.Add(watchTick) end
    watchLeft = WATCH_TICKS
end
if Events then
    if Events.OnCreatePlayer then Events.OnCreatePlayer.Add(function() startWatch() end) end
    if Events.OnGameStart then Events.OnGameStart.Add(startWatch) end
end

-- The page keys while paused (QA S3, Nov 27 2026): the game's own handler (xpUpdate.displayCharacterInfo,
-- XpUpdate.lua:128) returns at game speed 0, so the Skills, Health, Info and Protection keys did nothing
-- while paused, where ZeD_PausedLook says they open the Character window. This listener answers them only
-- at speed 0 (in play the game's handler goes, and lands on ZeD's window through toggleView above), on the
-- first player's page as the game's does, by the same toggleView, so the same key again closes it.
local PAUSED_KEYS = {
    { "TOGGLE_SKILL_PANEL", "IGUI_XP_Skills" },
    { "TOGGLE_HEALTH_PANEL", "IGUI_XP_Health" },
    { "TOGGLE_INFO_PANEL", "IGUI_XP_Info" },
    { "TOGGLE_CLOTHING_PROTECTION_PANEL", "IGUI_XP_Protection" },
}
function Route.pausedKey(key)
    if ZeD.Safe.on("charinfo") then return end
    local okSp, sp = pcall(getGameSpeed)
    if not (okSp and sp == 0) then return end
    local playerObj = getSpecificPlayer(0)
    if not playerObj or playerObj:isDead() or not getPlayerData(0) then return end
    for _, k in ipairs(PAUSED_KEYS) do
        local id = KeybindId and KeybindId[k[1]]
        if id and getCore():isKey(id, key) then
            local ok, err = pcall(function() getPlayerInfoPanel(0):toggleView(getText(k[2])) end)
            if not ok then print("[ZeD] CharacterInfo: paused key: " .. tostring(err)) end
        end
    end
end
-- (added once: a Lua reload replaces Route.pausedKey, and the one listener calls the new one)
if Events and Events.OnKeyPressed and not Route._pausedKeyOn then
    Route._pausedKeyOn = true
    Events.OnKeyPressed.Add(function(key) return Route.pausedKey(key) end)
end

-- ZeD coming back from safe mode: the game's window, if the game left it showing, goes
-- (leave: nothing to hand back, the wrappers above ask ZeD.Safe.on() at each call)
if ZeD.Safe.register then
    ZeD.Safe.register("charinfo", {
        enter = function()
            for n = 0, 3 do
                local ok, w = pcall(getPlayerInfoPanel, n)
                if ok and w then hideGameWindow(w) end
            end
        end,
    })
end

print("[ZeD] Overrides/CharacterInfo: the game's Character window pages routed to ZeD's Character window tabs")
