-- ZeD-UI/42/media/lua/client/ZeD/Overrides/ContextMenu.lua
-- ============================================================================
-- CONTEXT MENU OVERRIDE (client)
--
-- Swaps vanilla ISContextMenu rendering for the ZeD_ContextMenu organism
-- without touching the vanilla data model — the OnFill* events still fire
-- exactly as vanilla expects, so third-party mods keep populating options.
--
-- The one thing to know: the top-level ISContextMenu is a per-player
-- SINGLETON cached via getPlayerContextMenu(player). It's added to UIManager
-- ONCE at first use and then reused across right-clicks — setVisible is the
-- show/hide signal, NOT addToUIManager. So the hooks live in clear() (the
-- per-right-click reset) and prerender() (first populated frame spawns the
-- ZeD menu and parks vanilla offscreen).
-- ============================================================================

require "ISUI/ISContextMenu"
require "ISUI/ISWorldObjectContextMenu"
require "ISUI/ISInventoryPaneContextMenu"
require "ZeD/ContextMenuRegistry"
require "ZeD/ZeD_ContextMenu"
require "ZeD/ZeD_ContextList"
require "ZeD/SafeMode"
require "ZeD/ZeD_MenuGuess"
require "ZeD/ZeD_StepAside"

-- In safe mode (SafeMode.lua) every hook below hands straight to vanilla's own
-- function, so the game's menu opens and draws as it would without ZeD.

-- The functions these hooks wrap, kept once: a Lua reload runs this file again,
-- and without the stash each hook would wrap the one before it.
local V = ISContextMenu._zedVanilla
if not V then
    V = {
        get = ISContextMenu.get, clear = ISContextMenu.clear,
        prerender = ISContextMenu.prerender, render = ISContextMenu.render,
        worldCreateMenu = ISWorldObjectContextMenu.createMenu,
        invCreateMenu = ISInventoryPaneContextMenu.createMenu,
    }
    ISContextMenu._zedVanilla = V
end
if V.calcWidth == nil then V.calcWidth = ISContextMenu.calcWidth end

-- Is the user actively driving with a gamepad RIGHT NOW?
--
-- Do NOT use `JoypadState.players[player+1]` for this — it's truthy whenever
-- a controller is merely *connected*, even if the user is right-clicking
-- with the mouse. That mis-detection routed mouse RMB through the gamepad
-- anchor path (focused-row / player-iso), which silently failed to resolve
-- and dropped the menu to dock-bottom (mid-screen) instead of at the cursor.
--
-- ZeD.Input.Detector tracks the last-active input device (mouse CLICKS count
-- as KBM, mouse MOVES don't), so it's the authoritative answer to "which
-- device just triggered this menu?". Defensive nil-chain in case Detector
-- hasn't loaded yet on some early frame.
-- pn: the menu's player (players 2-4 are always on a pad; the mouse is player 1's)
local function _isGamepadActive(pn)
    local D = ZeD and ZeD.Input and ZeD.Input.Detector
    -- a mouse button went down a moment ago: this menu is the mouse's (a
    -- right-click on a window used to land at the item's inventory row or
    -- the bottom of the screen when the last input was the controller)
    if (pn == nil or pn == 0) and D and D.msSinceMouseClick and D.msSinceMouseClick() < 1500 then return false end
    return (D and D.getMode and D.getMode(pn) == "gamepad") or false
end

-- Resolve a player's on-screen position (iso → screen coords). Used as the
-- gamepad-world anchor so the menu opens near the character instead of
-- docked at the bottom-center of the viewport.
local function _playerScreenAnchor(player)
    local pl = getSpecificPlayer(player)
    if not pl then return nil, nil end
    local ok1, sx = pcall(function()
        return isoToScreenX(player, pl:getX(), pl:getY(), pl:getZ())
    end)
    local ok2, sy = pcall(function()
        return isoToScreenY(player, pl:getX(), pl:getY(), pl:getZ())
    end)
    if ok1 and ok2 and sx and sy then return sx, sy end
    return nil, nil
end

-- Compute the screen anchor for a gamepad-opened inventory context menu.
-- Prefers the ring's live focused element over yMap lookup. The yMap path
-- was fragile — an item could be in items[] but NOT in yMap (off-screen,
-- collapsed-category, or stamp-timing edge cases in non-Loot tabs) which
-- silently dropped the menu to dock-bottom. Reading the focused element's
-- bounds from FocusManager is the authoritative "where is the gamepad
-- cursor right now" and works regardless of render timing.
--
-- Order of preference:
--   1. Focused window's focused zone is charMainInv / worldMainInv → use
--      the focused element's panel-local bounds.
--   2. Fall back to yMap lookup on items[1] (mouse RMB with coincidentally
--      matching item, or legacy callers).
--   3. Nil → caller uses dock-bottom.
-- pn: the menu's player (their own focused window and their own pair of windows)
local function _invRowScreenAnchor(items, pn)
    -- Try focused-element anchor first (works for gamepad where focus is live).
    local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
    local focWin = Focus and Focus.getFocusedWindow and Focus.getFocusedWindow(pn) or nil
    if focWin and focWin._mainContent and Focus.getFocusedZone and Focus.getFocusedElement then
        local zone = Focus.getFocusedZone(focWin)
        local zid  = zone and zone.zone
        if zid == "charMainInv" or zid == "worldMainInv" then
            local el  = Focus.getFocusedElement(focWin)
            local cnt = focWin._mainContent
            if el and cnt then
                local rowH = (ZeD.T and ZeD.T.rowH) or 26  -- T.rowH is pre-scaled; the bare 26 only runs before ZeD.T exists
                -- el.x may be 0 (invrow focusables zero X). Use panel width
                -- center for the X anchor so the bubble centers on the panel.
                local ax = cnt:getAbsoluteX() + math.floor(cnt:getWidth() / 2)
                local ay = cnt:getAbsoluteY() + (el.y or 0) + math.floor(rowH / 2)
                return ax, ay
            end
        end
        -- Multi-column zones: elements carry real x + w per column (cs.renderX
        -- + cs.renderW), so center on the column, not the panel. y is the
        -- per-row stamp (or rowH fallback) from the multi-column builder.
        if zid == "charLootMCColumns" or zid == "worldLootMCColumns" then
            local el  = Focus.getFocusedElement(focWin)
            local cnt = focWin._mainContent
            if el and cnt then
                local rowH = (ZeD.T and ZeD.T.rowH) or 26
                local ax = cnt:getAbsoluteX() + (el.x or 0) + math.floor((el.w or rowH) / 2)
                local ay = cnt:getAbsoluteY() + (el.y or 0) + math.floor(rowH / 2)
                return ax, ay
            end
        end
    end
    -- Fallback: lookup items[1] in either window's yMap. Build the candidate
    -- list without nil holes so `#` / iteration remain well-defined when only
    -- one window is open.
    if not items or #items == 0 then return nil, nil end
    local firstItem = items[1]
    if not firstItem then return nil, nil end
    local candidates = {}
    if ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow then
        local cw = ZeD_CharacterWindow.getWindow(pn)
        if cw then candidates[#candidates + 1] = cw end
    end
    if ZeD_WorldWindow and ZeD_WorldWindow.getWindow then
        local ww = ZeD_WorldWindow.getWindow(pn)
        if ww then candidates[#candidates + 1] = ww end
    end
    for i = 1, #candidates do
        local w = candidates[i]
        if w._mainContent then
            local cnt = w._mainContent
            local yMap = cnt._itemRenderYMap
            local rowY = yMap and yMap[firstItem]
            if rowY then
                local ax = cnt:getAbsoluteX() + math.floor(cnt:getWidth() / 2)
                local ay = cnt:getAbsoluteY() + rowY
                return ax, ay
            end
        end
    end
    return nil, nil
end

-- ---------------------------------------------------------------------------
-- EVERY FRESH MENU — ISContextMenu.get(player, x, y) hands back the player's
-- one reused menu. Its anchor starts as the point asked for; the createMenu
-- wrappers below then set their own. Without this a menu built straight on
-- ISContextMenu.get (vanilla's hotbar slot menu, the belt's lists, other
-- mods) kept the LAST menu's anchor and target, and opened wherever the
-- previous menu had been.
-- ---------------------------------------------------------------------------
local origGet = V.get
ISContextMenu.get = function(player, x, y)
    -- No menu for this player (the game drops a player's UI data when the character
    -- dies): vanilla's get would throw at its first line (hideAndChildren of nil),
    -- so nothing is asked of it; the caller gets nil (seen with Wounds Overhaul).
    local okM, have = pcall(function()
        if not getPlayerContextMenu then return true end   -- (the game's player data is not defined yet: vanilla decides)
        return player ~= nil and getPlayerContextMenu(player)
    end)
    if not (okM and have) then return nil end
    if ZeD.Safe.on() then return origGet(player, x, y) end
    local context = origGet(player, x, y)
    if context then
        context._zedTarget = nil
        context._zedAnchorMode = "cursor"
        context._zedAnchorX = x
        context._zedAnchorY = y
        -- (the menu is reused: a kept order (Registry.keepsOrder) is for the one menu that asked, set after this
        -- get) (QA belt row run, Nov 22 2026)
        context.zedKeepOrder = nil
        -- (the items an item menu is for, set by its createMenu below: only those menus guess; smart menu, the
        -- director, Nov 24 2026)
        context._zedGuessItems, context._zedByPad, context._zedGuessIdx, context._zedGuessRule = nil, nil, nil, nil
    end
    return context
end

-- ---------------------------------------------------------------------------
-- WORLD RMB + GAMEPAD X PATH — stamp the target on the returned menu.
-- ISWorldObjectContextMenu.createMenu is the B42.16+ convergence point for
-- both mouse RMB and the gamepad X button.
-- ---------------------------------------------------------------------------
-- A right press that cancelled a list's drag only cancels it (punch list 290, the director, Dec 5 2026): the menu its
-- release would open, the world's or an item panel's, is shut straight away. The press's mark is
-- ZeD._dragCancelRight (ZeD_CharacterWindow.eatRightRelease); the first mouse menu within 1.5 s takes it.
local function _dragCancelEats(player, menu)
    local t = ZeD._dragCancelRight
    if not t then return false end
    ZeD._dragCancelRight = nil
    if getTimestampMs() - t >= 1500 or _isGamepadActive(player) then return false end
    if menu then
        if menu.hideAndChildren then menu:hideAndChildren() else menu:setVisible(false) end
        -- and held shut till the next tick: the game's caller of the world menu shows what it was given at once
        -- (ISMenuContextWorld.createMenu: "createMenu(...) or ISContextMenu.get(...); context:setVisible(true)"),
        -- so the hide alone lasted no frame (QA's look at punch 290 on the grass, Dec 5 2026). The menu is the
        -- player's one shared ISContextMenu: its own setVisible comes back on the next tick, whatever happens.
        local show = menu.setVisible
        menu.setVisible = function(self, v)
            if v then return end
            return show(self, v)
        end
        local function reopen()
            Events.OnTick.Remove(reopen)
            if rawget(menu, "setVisible") then menu.setVisible = nil end
        end
        Events.OnTick.Add(reopen)
    end
    return true
end

-- (the ones under ZeD's, the first at the bottom: a mod that wraps the usual way holds ZeD's function, so its wrapper
-- comes back here, and each time round the one below answers. Without it the two called each other until the game's
-- stack ran out, and no right-click opened a menu: Neat Building, ZeD and SaucedCarts. Dec 22 2026)
local worldUnder, worldDepth = { V.worldCreateMenu }, 0
local function origWorldCreateMenu(player, worldobjects, x, y, test)
    local f = worldUnder[math.max(1, #worldUnder - worldDepth)]
    worldDepth = worldDepth + 1
    local ok, menu = pcall(f, player, worldobjects, x, y, test)
    worldDepth = worldDepth - 1
    if not ok then error(menu, 0) end
    return menu
end
function ISWorldObjectContextMenu.createMenu(player, worldobjects, x, y, test)
    if worldDepth > 0 or ZeD.Safe.on() then return origWorldCreateMenu(player, worldobjects, x, y, test) end
    -- (on a controller the game's world rows that read its hidden loot page's pick, backpackChoice, follow the World
    -- window's container, as the item menu's do below: Manage Containers' Configure container. Dec 12 2026)
    local W = ZeD_WorldWindow
    local lootOld = _isGamepadActive(player) and W and W.syncLootPage and W.syncLootPage(player) or nil
    -- (a trade waiting behind a shut World window holds the game's menu: its card comes back first, also where a mod's
    -- wrapper has ours under its own. QA's hunt c50-B5, Dec 22 2026)
    local TR = ZeD.Trade
    if TR and TR.bringBack and not test and type(player) == "number" then TR.bringBack(getSpecificPlayer(player)) end
    local menu = origWorldCreateMenu(player, worldobjects, x, y, test)
    if lootOld and not lootOld.open then W.restoreLootPage(player, lootOld) end
    if menu and not test and _dragCancelEats(player, menu) then return menu end
    if menu and not test then
        menu._zedTarget = worldobjects
        -- Gamepad anchors at the PLAYER's screen position for world objects
        -- (instead of dock-bottom). Falls back to dock if we can't resolve
        -- the player's screen coords.
        if _isGamepadActive(player) then
            local px, py = _playerScreenAnchor(player)
            if px and py then
                menu._zedAnchorMode = "cursor"
                menu._zedAnchorX = px
                menu._zedAnchorY = py
            else
                menu._zedAnchorMode = "dock"
                menu._zedAnchorX = x
                menu._zedAnchorY = y
            end
        else
            -- Mouse RMB: anchor at the cursor like vanilla. Use getMouseX/Y
            -- directly rather than the passed (x, y) — third-party callers
            -- may pass panel-local or stale coords; the live cursor position
            -- is what the user expects the menu to open next to.
            menu._zedAnchorMode = "cursor"
            menu._zedAnchorX = getMouseX() or x
            menu._zedAnchorY = getMouseY() or y
        end
    end
    return menu
end

-- Neat Building loaded before ZeD sets the world menu to its own wrapper, over the one it kept at load, when its options
-- are applied (the game's boot, or changed in game), and ZeD's anchoring and drag cancel went with it. ZeD goes back on
-- top and calls the mod's. Only with that mod loaded first: loaded after, its wrapper calls ZeD's. (Dec 13 2026)
local zedWorldCreateMenu = ISWorldObjectContextMenu.createMenu
local neatOld = ISWorldObjectContextMenu._NB_old_createMenu
if neatOld and neatOld ~= zedWorldCreateMenu then
    local function backOnTop()
        local W = ISWorldObjectContextMenu
        if W.createMenu == zedWorldCreateMenu or W._NB_old_createMenu ~= neatOld then return end
        local f = W.createMenu
        for i = #worldUnder, 1, -1 do
            if worldUnder[i] == f then for k = #worldUnder, i + 1, -1 do worldUnder[k] = nil end; f = nil; break end
        end
        if f then worldUnder[#worldUnder + 1] = f end
        W.createMenu = zedWorldCreateMenu
    end
    Events.OnGameStart.Add(backOnTop)
    Events.EveryOneMinute.Add(backOnTop)
end

-- ---------------------------------------------------------------------------
-- INVENTORY RMB PATH — same pattern. Gamepad anchors at the selected item's
-- screen row (instead of dock-bottom). Falls back to dock if we can't
-- resolve the row position.
-- ---------------------------------------------------------------------------
local origInvCreateMenu = V.invCreateMenu
function ISInventoryPaneContextMenu.createMenu(player, isInInv, items, x, y, origin)
    -- (origin: vanilla's sixth argument, passed through as it came)
    if ZeD.Safe.on() then return origInvCreateMenu(player, isInInv, items, x, y, origin) end
    -- (the game's rows that read its hidden loot page, Put in Container and Move to's loot entry, follow the World
    -- window's container; with the window shut they drop, and the page gets back what it held. QA's loot KISS test)
    local W = ZeD_WorldWindow
    local lootOld = W and W.syncLootPage and W.syncLootPage(player)
    local menu = origInvCreateMenu(player, isInInv, items, x, y, origin)
    if lootOld and not lootOld.open then W.restoreLootPage(player, lootOld) end
    if menu and _dragCancelEats(player, menu) then return menu end
    if menu then
        menu._zedTarget = items
        -- (the menu's best guess reads these: the items, and whether the pad opened it, which keeps the menu where
        -- it is and only starts the focus on the guess; smart menu, the director, Nov 24 2026)
        menu._zedGuessItems = items
        menu._zedByPad = _isGamepadActive(player)
        if menu._zedByPad then
            -- a caller that names the spot (X on an Equip row, a belt row or
            -- a belt box) gets it; 0, 0 asks for the focused inventory row
            local ix, iy
            if x and y and (x > 0 or y > 0) then ix, iy = x, y
            else ix, iy = _invRowScreenAnchor(items, player) end
            if ix and iy then
                menu._zedAnchorMode = "cursor"
                menu._zedAnchorX = ix
                menu._zedAnchorY = iy
            else
                menu._zedAnchorMode = "dock"
                menu._zedAnchorX = x
                menu._zedAnchorY = y
            end
        else
            -- Mouse RMB: anchor at the live cursor like vanilla
            -- ISInventoryPage.createMenu(..., getMouseX(), getMouseY()).
            menu._zedAnchorMode = "cursor"
            menu._zedAnchorX = getMouseX() or x
            menu._zedAnchorY = getMouseY() or y
        end
    end
    return menu
end

-- ---------------------------------------------------------------------------
-- clear() is called per-RMB inside ISContextMenu.get before events fire.
-- This is our signal to forget any previously-spawned ZeD menu and let the
-- next prerender frame build a fresh one.
-- ---------------------------------------------------------------------------
-- Put in Container's own run reads the page again on the click: the container on show then, as the row named it.
-- (With the window shut since the menu opened, the page keeps the container the row named.)
local origPutItems = ISInventoryPaneContextMenu.onPutItems
ISInventoryPaneContextMenu.onPutItems = function(items, player)
    local W = ZeD_WorldWindow
    if origPutItems and not ZeD.Safe.on() and W and W.syncLootPage then
        local old = W.syncLootPage(player)
        if old and not old.open then W.restoreLootPage(player, old) end
    end
    -- (the container the page shows is where these go: the next item menu may start on moving there; smart menu,
    -- the director, Nov 24 2026)
    if origPutItems and not ZeD.Safe.on() and ZeD.MenuGuess then
        pcall(function() ZeD.MenuGuess.noteMove(getSpecificPlayer(player), getPlayerLoot(player).inventory) end)
    end
    if origPutItems then return origPutItems(items, player) end
end

local origClear = V.clear
function ISContextMenu:clear()
    origClear(self)
    -- A supported mod that rebuilds the open menu in place (ModSupport/ResponsiveUI.lua) keeps ZeD's menu up
    -- through the rebuild: the new options go to it (ZeD.ContextMenu.refreshInPlace), no new menu opens.
    local hold = ZeD.ContextMenu and ZeD.ContextMenu.holdOnClear
    if hold and self._zedMenu and self._zedMenu._ctx and self._zedMenu._ctx.open and hold(self) then return end
    self._zedSpawned = false
    self._zedFailed = false
    -- If the previous RMB's ZeD organism is still alive (user re-clicked
    -- before dismissing), reap it. Guard against double-close by checking
    -- the organism's own open flag.
    if self._zedMenu and self._zedMenu._ctx and self._zedMenu._ctx.open then
        pcall(function() self._zedMenu:close() end)
    end
    self._zedMenu = nil
end

-- The game's menu was rebuilt while ZeD's menu, held through the clear above, stays open: the rebuilt options go
-- to that menu (refreshTree keeps its place, its open submenus and its selection). Nothing left to show closes it,
-- as a fresh right-click with nothing to show opens none. Returns true when the menu took the new options.
ZeD.ContextMenu = ZeD.ContextMenu or {}
function ZeD.ContextMenu.refreshInPlace(context, held)
    if not (context and held and held._ctx and held._ctx.open and held.refreshTree) then return false end
    local Registry = ZeD.ContextMenu.Registry
    if context.addDefaultOptions then pcall(context.addDefaultOptions, context) end
    local okT, tree = pcall(function()
        local t = Registry.buildActionsFromVanilla(context.options, context._zedTarget, context)
        Registry.applyPins(t, context._zedTarget, context.player)
        return t
    end)
    if not okT or type(tree) ~= "table" or #tree == 0 or context:isEmpty() then
        pcall(held.close, held)
        return false
    end
    held.vanillaMenu = context
    local okR, err = pcall(held.refreshTree, held, tree, context._zedTarget)
    if not okR then
        ZeD.logOnce("ContextMenu refresh failed", err)
        pcall(held.close, held)
        return false
    end
    context._zedMenu, context._zedSpawned, context._zedFailed = held, true, false
    context:setX(-100000)
    context:setY(-100000)
    return true
end

-- A mod's own press on a menu's row (Picking Meister ticks the row under a right-click, or the pad's Y, to grab the
-- ticked ones together). The mod's function runs on the game's menu with that row under its pointer; true when it
-- ticked or unticked the row, and ZeD's menu stays up with the new marks. name: the game's function a mod wraps.
function ZeD.ContextMenu.modPress(held, def, name, ...)
    local SA, menu, opt = ZeD.StepAside, def and def._vanillaMenu, def and def.vanillaRef
    local fn = ISContextMenu[name]
    if not (menu and opt and SA and SA.ownerOfFn(fn)) then return false end
    local was, over = opt.checkMark, menu.mouseOver
    for i, o in ipairs(menu.options) do if o == opt then menu.mouseOver = i end end
    local ok, err = pcall(fn, menu, ...)
    menu.mouseOver = over
    if not ok then ZeD.logOnce("a mod's press on a menu row failed", err) end
    if opt.checkMark == was then return false end
    ZeD.ContextMenu.refreshInPlace(held.vanillaMenu, held)
    return true
end

-- ---------------------------------------------------------------------------
-- A MENU'S WIDTH WHILE IT FILLS (the hitch hunt, Dec 21 2026). The game works a menu's width out again after every
-- row it adds, and measures all the rows each time (addOption, addOptionOnTop, insertOptionAfter: calcWidth): the
-- 1,200 recipe rows many mods give a blow torch are hundreds of thousands of measures, 0.6 s in the game alone and
-- 1.7 s through ZeD's text manager (Scale.lua). Here a row is measured once: the menu keeps its widest row so far,
-- a call measures only the rows added at the end since, and the game's own calcWidth (a mod's, if one changed it)
-- then runs on a view of the menu that holds that one row, so the width is the one it gives for the whole menu.
-- Anything but rows added at the end (a row put on top or in the middle, one taken out, another font, another
-- options table, the kept measures starting over) measures every row again, as the game does. Its own prerender
-- works the width out afresh each frame it shows, so a row renamed after it was added costs nothing there.
-- ---------------------------------------------------------------------------
local function widestView(menu, c)
    local view = c.view
    if not view then
        view = setmetatable({ options = {} }, { __index = menu })
        c.view = view
    end
    view.options[1] = c.widest
    return view
end
if V.calcWidth then
    function ISContextMenu:calcWidth()
        local T = ZeD.Text
        local epoch = T and T.measureEpoch and T.measureEpoch()
        local opts, font = self.options, self.font
        if ZeD.Safe.on() or epoch == nil or type(opts) ~= "table" then return V.calcWidth(self) end
        local c = self._zedCW
        if not c then
            c = {}
            self._zedCW = c
        end
        local from, max, widest = 1, -1, nil
        -- (the first and last rows as they were, by name too: the game hands a row taken out by name back to the
        -- next one added, so the same row table can come back at the end under another name)
        if c.epoch == epoch and c.font == font and c.opts == opts and (c.n or 0) > 0 then
            local a, z = opts[1], opts[c.n]
            if a == c.first and z == c.last and a.name == c.firstName and z.name == c.lastName then
                from, max, widest = c.n + 1, c.max, c.widest
            end
        end
        local tm, i = getTextManager(), from
        while true do
            local k = opts[i]
            if k == nil then break end
            local w = tm:MeasureStringX(font, k.name)
            if w > max then max, widest = w, k end
            i = i + 1
        end
        local n = i - 1
        c.epoch, c.font, c.opts, c.n, c.max, c.widest, c.first, c.last = epoch, font, opts, n, max, widest, opts[1], opts[n]
        c.firstName, c.lastName = n > 0 and opts[1].name or nil, n > 0 and opts[n].name or nil
        local ok, w = pcall(V.calcWidth, widestView(self, c))
        if ok and type(w) == "number" then return w end
        self._zedCW = nil
        return V.calcWidth(self)
    end
end

-- ---------------------------------------------------------------------------
-- THE HOOK: override prerender. First frame with populated options spawns
-- the ZeD organism and hides the vanilla menu offscreen. Subsequent frames
-- are a no-op — vanilla stays offscreen, ZeD menu handles all input.
-- ---------------------------------------------------------------------------
local origPrerender = V.prerender

-- MODS THAT TIDY A MENU AS IT IS DRAWN (Context Menu Cleanup: rows hidden, moved or renamed): each wraps prerender, and
-- tidies each menu as that menu shows. One that loaded before ZeD is inside V.prerender, which ZeD's menu never calls;
-- one after it is around ZeD's own and gets the top menu alone, as the game's submenus never show. So with such a mod
-- on, V.prerender runs on the menu once, and prerender once on each submenu, before ZeD reads the rows.
local tidy = { strikes = 0 }
local zedPrerender = nil   -- (below)
local function tidyInside()
    if tidy.inside == nil then
        local SA = ZeD.StepAside
        tidy.inside = SA ~= nil and SA.ownerOfFn(origPrerender) ~= nil
    end
    return tidy.inside and tidy.strikes < 3
end
local function tidied(fn, menu)
    local cursor = displayCursorReminder
    if cursor == nil then displayCursorReminder = false end   -- (the game's part turns the mouse pointer on otherwise)
    local ok, err = pcall(fn, menu)
    displayCursorReminder = cursor
    if not ok then
        tidy.strikes = tidy.strikes + 1
        ZeD.logOnce("a mod's change to the menus failed", err)
    end
end
local function tidySubs(menu, depth)
    for _, o in ipairs(menu.options) do
        local sub = o.subOption and menu:getSubMenu(o.subOption)
        if sub and depth < 8 and tidy.strikes < 3 then
            sub.addedDefaultOptions = true   -- (the game's "back" rows: ZeD's menu has its own way back)
            tidied(sub.prerender, sub)
            tidySubs(sub, depth + 1)
        end
    end
end

-- True when ZeD's menu could not be made for this right-click: the game's menu shows in its place, its submenus with it
-- (they were kept off the screen, so a row that opens one left no menu at all. Dec 22 2026)
local function rootFailed(m)
    while type(m.parent) == "table" and m.parent.options do m = m.parent end
    return m._zedFailed
end

function ISContextMenu:prerender()
    if ZeD.Safe.on() then return origPrerender(self) end
    -- Submenu instances — these are the child ISContextMenu objects vanilla
    -- creates via getNew() for drill-down. Our ActionDef tree handles
    -- submenus entirely in the ZeD organism (via the path/drillInto state),
    -- so vanilla submenus are pure noise here. Keep them offscreen.
    if self.parent and type(self.parent) == "table" and self.parent.options then
        if rootFailed(self) then return origPrerender(self) end
        if tidyInside() then tidied(origPrerender, self) end
        self:setX(-100000)
        self:setY(-100000)
        return
    end

    -- ZeD's menu could not be made for this right-click: vanilla's menu
    -- shows, as it is, until the next right-click clears the flag.
    if self._zedFailed then return origPrerender(self) end

    if self._zedSpawned then
        -- Already handled — just keep it offscreen this frame.
        self:setX(-100000)
        return
    end

    -- We need default options (Cancel, Properties, etc.) to be in the tree.
    -- Vanilla adds them inside its prerender via addDefaultOptions(); run
    -- that once ourselves so our tree is complete.
    if self.addDefaultOptions then
        pcall(function() self:addDefaultOptions() end)
    end
    if not self:isEmpty() and (tidyInside() or ISContextMenu.prerender ~= zedPrerender) then
        if tidyInside() then tidied(origPrerender, self) end
        local ok, err = pcall(tidySubs, self, 1)
        if not ok then ZeD.logOnce("the menus' submenus could not be tidied", err) end
    end

    -- Empty menu — let vanilla handle (it'll hide itself at x=100000 per
    -- vanilla's own cheap-hack logic). Nothing to spawn.
    if self:isEmpty() then
        self._zedSpawned = true
        return origPrerender(self)
    end

    -- Build ActionDef tree and spawn the organism.
    self._zedSpawned = true
    -- A menu with options really opened (once a menu): it brings a faded HUD back and holds it while open
    -- (ZeD_HudFade.lua; a slot list opened by holding a hotbar key comes with no right press, so it does not count)
    local HF = ZeD.HudFade
    if type(HF) == "table" and type(HF.menuOpened) == "function" then
        pcall(HF.menuOpened, self.player, _isGamepadActive(self.player))
    end
    local Registry = ZeD.ContextMenu.Registry
    if not Registry then
        self._zedFailed = true
        return origPrerender(self)
    end
    local target = self._zedTarget
    -- The translation runs under pcall: if it throws, the right-click falls back to
    -- vanilla's own menu instead of leaving the player with no menu at all.
    local okT, tree = pcall(function()
        local t = Registry.buildActionsFromVanilla(self.options, target, self)
        Registry.applyPins(t, target, self.player)   -- (the menu's own player's pins)
        return t
    end)
    if not okT then
        ZeD.logOnce("ContextMenu translation failed", tree)
        self._zedFailed = true
        return origPrerender(self)
    end

    -- If tree is empty after translation (all options filtered?), bail to vanilla.
    -- (marked failed so the next frame shows vanilla's menu instead of parking it offscreen)
    if type(tree) ~= "table" or #tree == 0 then
        self._zedFailed = true
        return origPrerender(self)
    end

    local anchorMode = self._zedAnchorMode or "cursor"
    local anchorX    = self._zedAnchorX or self:getX()
    local anchorY    = self._zedAnchorY or self:getY()

    -- The ZeD setting "Context menu" picks the shape: the icon strip or the list.
    local styleOpt = ZeD.Settings and ZeD.Settings.contextStyleOption
    local okS, style = pcall(function() return styleOpt and styleOpt:getValue() end)
    local Cls = (okS and style == 2 and ZeD_ContextList) or ZeD_ContextMenu
    -- The menu's best guess (ZeD_MenuGuess.lua): an item menu opens with its selection on the row the player most
    -- likely wants. The mouse's menu opens with that row under the pointer; the pad's stays where it is and starts
    -- its focus there. (smart menu, the director, Nov 24 2026)
    local gIdx, gRule, gType = nil, nil, nil
    if self._zedGuessItems and ZeD.MenuGuess then
        local okG, i, r = pcall(ZeD.MenuGuess.pick, tree, self.player, self._zedGuessItems)
        if okG and i then gIdx, gRule = i, r end
        local okT2, t = pcall(ZeD.MenuGuess.typeOf, self._zedGuessItems)
        if okT2 then gType = t end
    end
    self._zedGuessIdx, self._zedGuessRule = gIdx, gRule
    local ok, menuOrErr = pcall(function()
        local m = Cls:new(self.player, anchorMode, anchorX, anchorY,
                                       target, tree, self)
        m._zedGuessIdx, m._zedGuessRule, m._zedGuessType = gIdx, gRule, gType
        m._zedGuessUnder = gIdx ~= nil and not self._zedByPad and anchorMode == "cursor"
        m:initialise()
        m:open()   -- open() internally calls addToUIManager + bringToTop
        return m
    end)
    if ok and menuOrErr then
        self._zedMenu = menuOrErr
        -- Park vanilla offscreen so it never draws while our menu is up
        self:setX(-100000)
        self:setY(-100000)
    else
        -- If the ZeD organism failed to construct, fall back to vanilla so
        -- the player at least has a functioning context menu. Log the error
        -- once so a recurring failure leaves a trace in the console.
        ZeD.logOnce("ContextMenu organism spawn failed", menuOrErr)
        self._zedFailed = true
        return origPrerender(self)
    end
end
zedPrerender = ISContextMenu.prerender

-- ---------------------------------------------------------------------------
-- Suppress vanilla render too — with the menu at x = -100000 it's already
-- off-screen, but short-circuiting render saves a bunch of wasted work on
-- the blink animation + slide update + tooltip sub-lifecycle.
-- ---------------------------------------------------------------------------
local origRender = V.render
function ISContextMenu:render()
    if ZeD.Safe.on() then return origRender(self) end
    if self._zedSpawned and not self._zedFailed and not self:isEmpty() then
        return   -- handled by ZeD organism
    end
    if self.parent and type(self.parent) == "table" and self.parent.options then
        if rootFailed(self) then return origRender(self) end
        return   -- submenu — ZeD organism drives submenus internally
    end
    return origRender(self)
end
