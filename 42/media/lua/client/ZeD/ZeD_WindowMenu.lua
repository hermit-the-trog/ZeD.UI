-- ZeD-UI/42/media/lua/client/ZeD/ZeD_WindowMenu.lua
-- ============================================================================
-- THE WINDOW BOX'S MENU - client organism: a ZeD_ContextList with checks
--
-- The box at the right end of every ZeD window's title bar pulls this menu
-- down: a System 7 pull-down in the context list's look (ZeD_ContextList),
-- right-aligned under the box, its choices in submenus with a check beside
-- the one in use.
--
--   Keyboard map, ZeD setup..., Show me around (the tour again)   (first: KISS #40)
--   ----
--   (a window's own choices: the chat window's Name color)
--   Theme > Dark, Light, High contrast
--   Accent > the nine (the Character and World windows: their own accent,
--            and "Same as Accent color")
--   Text size > Small, Large
--   See-through > 100% ... 60%
--   Style > Full, Lite
--   Controller highlight > Pointing hand, Corner marks, One wash, Marching ants (with a pad)
--   List columns > Category, Status, Weight (the Character and World windows: checks, each on its own)
--   ----
--   Reset this window (and Reset both windows on the Character / World pair)
--   Save position, Go to saved position (greyed while nothing is saved)
--   ----
--   Bug report (the Select wheel's: caught errors onto the clipboard)
--   Controller map (with a pad)
--
-- Before touching it: every choice calls what ZeD setup and the Select wheel
-- call, so the three always agree and the choice is saved with the other ZeD
-- settings.
-- ZeD_Window (Organisms.lua) opens it: ZeD.WindowMenu.open(win).
-- ============================================================================

require "ZeD/ZeD_ContextList"
require "ZeD/Tr"
require "ZeD/ZeD_WindowPlaces"

ZeD = ZeD or {}
ZeD.WindowMenu = ZeD.WindowMenu or {}
local WM = ZeD.WindowMenu

ZeD_WindowMenu = ZeD_ContextList:derive("ZeD_WindowMenu")

-- the context list's row metrics (ZeD_ContextList.lua), design units: the check sits in the icon's place
local ROW_H, PAD_X, ICON = 24, 12, 14

-- System 7's check mark, one cell = one hairline
local CHECK = { "......#", ".....##", "#...##.", "##.##..", ".###...", "..#...." }

local function tr(k, ...) return ZeD.tr(k, ...) end

-- a level's rows: the entries with a line between groups (as the context list)
local function rowsOf(items)
    local rows, last = {}, nil
    for _, def in ipairs(items) do
        if last and def.category ~= last then rows[#rows + 1] = { sep = true } end
        rows[#rows + 1] = { def = def }
        last = def.category
    end
    return rows
end

-- Pulled down from the window box: right-aligned to it, just under it
function ZeD_WindowMenu:open()
    self._ctx.open = true
    local top = { items = self._ctx.actions }
    top.rows = rowsOf(top.items)
    self:_measure(top, false)
    self:_place(top, self._anchorX - top.w, self._anchorY, nil)
    self._levels = { top }
    self:_notePress()
    self:_noteShown()   -- (punch 306c: a press off it shuts it, ZeD_ContextList.onAnyPress)
    if JoypadState and JoypadState.players and JoypadState.players[self.player + 1] then
        top.sel = self:_firstLive(top, 1, 1) or 1
        self._joyfocus = true
        pcall(function() if setJoypadIgnoreAimUntilCentered then setJoypadIgnoreAimUntilCentered(self.player, true) end end)
        pcall(function() if setJoypadFocus then setJoypadFocus(self.player, self) end end)
    end
    self:setWantKeyEvents(true)
    self:addToUIManager()
    -- a menu is above every window, the always-on-top ones too (the Lua console, the chat): one that was not drew beneath them
    pcall(function() self:setAlwaysOnTop(true) end)
    pcall(function() self:bringToTop() end)
end

-- A press on the window's own box is the menu's to answer (its release shuts it, as before): shut on the press, the
-- box would see a fresh press with nothing over it and pull the menu down again.
function ZeD_WindowMenu:keepsPress(x, y)
    local win = self.win
    local box = win and win.windowBoxRect and win:windowBoxRect()
    if not box then return false end
    local bx, by = win:getAbsoluteX() + box.x, win:getAbsoluteY() + box.y
    return x >= bx and x < bx + box.w and y >= by and y < by + box.h
end

function ZeD_WindowMenu:close()
    if self.win then self.win._wboxOpen = nil end
    ZeD_ContextList.close(self)
    if WM.current == self then WM.current = nil end
end

-- The menu belongs to its window: once the window is closed (the inventory key, a reset, a respawn) the menu
-- goes with it, or it would float on screen with nothing under it until a click or Escape. (QA B5-3)
function ZeD_WindowMenu:update()
    if self._ctx.open then
        local win = self.win
        local shown = false
        if win then pcall(function() shown = win:isReallyVisible() end) end
        if not shown then self:close(); return end
    end
    ZeD_ContextList.update(self)
end

local function drawCheck(p, x, y, k, c)
    for row = 1, #CHECK do
        local line = CHECK[row]
        local run0 = nil
        for col = 1, #line + 1 do
            local on = line:sub(col, col) == "#"
            if on and not run0 then run0 = col
            elseif not on and run0 then
                p:drawRect(x + (run0 - 1) * k, y + (row - 1) * k, (col - run0) * k, k, c.a or 1, c.r, c.g, c.b)
                run0 = nil
            end
        end
    end
end

-- the context list's drawing, then a check beside each choice in use
function ZeD_WindowMenu:prerender()
    ZeD_ContextList.prerender(self)
    if not self._ctx.open then return end
    local T = ZeD.T
    local k = T.hair
    local isz, rowH, padX = T.px(ICON), T.px(ROW_H), T.px(PAD_X)
    for _, lv in ipairs(self._levels) do
        for ri, r in ipairs(lv.rows) do
            local def = r.def
            if def and def.checked and r.y then
                local ok, on = pcall(def.checked)
                if ok and on then
                    -- the focus ink only on the row whose words are on it (the pad's mark; the
                    -- pointer's light hover wash keeps the plain ink)
                    local c = (lv.inkRow == ri) and T.textOnFocus or T.text
                    drawCheck(self, lv.x + padX + math.floor((isz - 7 * k) / 2), lv.y + r.y + math.floor((rowH - 6 * k) / 2), k, c)
                end
            end
        end
    end
end

-- ----------------------------------------------------------------------------
-- the choices
-- ----------------------------------------------------------------------------
-- the theme, the accent and the text size go through ZeD.applyTheme and back into the
-- mod options (as the Select wheel and ZeD setup). pn: the window's player. In split view a theme or accent
-- picked on a window of player 2 to 4 is that player's own (PlayerTheme.lua, saved with their character); the
-- text size stays one for the whole screen, and outside split view every pick is the whole interface's.
local function setTheme(base, accent, size, pn)
    if not size and type(pn) == "number" and pn > 0 and ZeD.splitWindows == true and ZeD.Theme and ZeD.Theme.set then
        ZeD.Theme.set(pn, base, accent)
        return
    end
    ZeD.applyTheme(base or ZeD.currentBase, accent or ZeD.currentAccent, size or ZeD.currentSize)
    local S = ZeD.Settings
    if S and S.syncToModOptions then S.syncToModOptions() end
end

local function leaf(name, fire, checked, category)
    return { name = name, onFire = fire, checked = checked, category = category or "pick" }
end

-- ZeD setup: the main menu's Options on its first page, or in game the pause screen's
function WM.openSetup(win)
    local MM = ZeD.MainMenu
    local m = MainScreen and MainScreen.instance
    if m and not m.inGame then
        if MM and MM.openOptions then MM.openOptions() end
        local ow = MM and MM.root and MM.root.optsWin
        if ow then ow.pageIdx = 1; ow.scroll = 0 end
        return
    end
    local D = ZeD.DpadWheels
    local pn = (ZeD.playerNumOf and ZeD.playerNumOf(win)) or win.playerNum or 0
    if D and D.H and D.H.openSetup then D.H.openSetup(getSpecificPlayer(pn), pn) end
end

function WM.build(win)
    local S = ZeD.Settings
    if not S then return {} end
    local items = {}
    local pair = win.pairKey and win:pairKey() or nil
    -- (the window's player: their own theme in split view, PlayerTheme.lua; the check marks read what they draw in)
    local pn = (ZeD.playerNumOf and ZeD.playerNumOf(win)) or win.playerNum or 0
    -- (a pad's rows show only with a pad: KISS #40)
    local pad = JoypadState and JoypadState.players and JoypadState.players[pn + 1] and true or false

    -- First, the two he wants mid-game: the Keyboard map ("Keyboard display and binding assistance", beta 21) and
    -- ZeD setup, then the tour again (ZeD_Tutorial). (KISS #40)
    local KMap = ZeD.KeyboardMap
    if KMap and KMap.open then
        items[#items + 1] = { name = tr("UI_ZeD_KMap_Title"), category = "first", onFire = function() KMap.open(pn) end }
    end
    items[#items + 1] = { name = tr("UI_ZeD_WinMenu_Setup"), category = "first", onFire = function() WM.openSetup(win) end }
    local TU = ZeD.Tutorial
    if TU and TU.restart then
        items[#items + 1] = { name = tr("UI_ZeD_Welcome_ShowMe"), category = "first", onFire = function() TU.restart(pn) end }
    end

    -- a window's own choices next (the chat window's Name color, ZeD_Chat.lua)
    if win.extraMenu then
        local ok, extra = pcall(win.extraMenu, win)
        if ok and type(extra) == "table" then for _, it in ipairs(extra) do items[#items + 1] = it end end
    end
    -- (the container on show's own menu, when a mod added to it; PageButtons.lua)
    if pair and ZeD.PageButtons then
        local ok, row = pcall(ZeD.PageButtons.menuRow, win)
        if ok and row then items[#items + 1] = row end
    end
    -- (the container on show's name, the game's own: ZeD_Names.lua)
    if pair and ZeD.Names and ZeD.Names.menuRow then
        local ok, row = pcall(ZeD.Names.menuRow, win)
        if ok and row then items[#items + 1] = row end
    end

    local function keys()
        if ZeD.Theme and ZeD.Theme.keysFor then return ZeD.Theme.keysFor(pn) end
        return ZeD.currentBase, ZeD.currentAccent
    end
    local theme = { name = tr("UI_ZeD_WinMenu_Theme"), category = "look", children = {} }
    for i, k in ipairs(S.baseKeys or {}) do
        theme.children[#theme.children + 1] = leaf(tr(S.baseLabels[i]), function() setTheme(k, nil, nil, pn) end,
            function() return (keys()) == k end)
    end
    items[#items + 1] = theme

    -- the Character and World windows each keep an accent of their own; any other window
    -- sets the whole interface's
    local accent = { name = tr("UI_ZeD_WinMenu_Accent"), category = "look", children = {} }
    for i, k in ipairs(S.accentKeys or {}) do
        local fire, chk
        if pair then
            fire = function() win._accentKey = k; S.syncWindowAccent(win) end
            chk = function() return win._accentKey == k end
        else
            fire = function() setTheme(nil, k, nil, pn) end
            chk = function() local _, a = keys(); return a == k end
        end
        accent.children[#accent.children + 1] = leaf(tr(S.accentLabels[i]), fire, chk)
    end
    if pair then
        accent.children[#accent.children + 1] = leaf(tr("UI_ZeD_Settings_SameAsAccent"),
            function() win._accentKey = nil; S.syncWindowAccent(win) end,
            function() return win._accentKey == nil end, "follow")
    end
    items[#items + 1] = accent

    local size = { name = tr("UI_ZeD_Settings_TextSize"), category = "look", children = {} }
    for i, k in ipairs(S.sizeKeys or {}) do
        size.children[#size.children + 1] = leaf(tr(S.sizeLabels[i]), function() setTheme(nil, nil, k) end,
            function() return ZeD.currentSize == k end)
    end
    items[#items + 1] = size

    if S.seeThroughKeys then
        -- Dark only: in Light and High Contrast the windows are solid whatever it says, so the row is
        -- dimmed there and says why (ZeD.seeThroughWorks)
        local see = { name = tr("UI_ZeD_Settings_SeeThrough"), category = "look", children = {},
                      disabled = function() return ZeD.seeThroughWorks ~= nil and not ZeD.seeThroughWorks((keys())) end,
                      state = function()
                          if ZeD.seeThroughWorks and not ZeD.seeThroughWorks((keys())) then return tr("UI_ZeD_Settings_SeeThroughDarkOnly") end
                          return ""
                      end }
        for i, v in ipairs(S.seeThroughKeys) do
            see.children[#see.children + 1] = leaf(tr("UI_ZeD_Settings_SeeThroughPct", v), function() S.setSeeThrough(i) end,
                function() return S.seeThroughIndex() == i end)
        end
        -- (QA's visual noise audit, ZeD setup: a window in use is always solid now, so "Solid while in use" is no choice)
        items[#items + 1] = see
    end

    -- Style, Full or Lite: the pad's wheel's choices (ZeD_DpadWheels' actionBarWheel, so Lite sets the additions
    -- as ZeD setup does), with a check beside the one in use. (KISS #40)
    local Z = ZeD.DpadWheels and ZeD.DpadWheels.Z
    if S.lookStyleOption and Z and Z.actionBarWheel then
        local okW, picks = pcall(Z.actionBarWheel)
        if okW and type(picks) == "table" then
            local style = { name = tr("UI_ZeD_Settings_LookStyle"), category = "look", children = {} }
            for i, e in ipairs(picks) do
                style.children[#style.children + 1] = leaf(e.name, function() if e.run then e.run() end end,
                    function() local ok, v = pcall(function() return S.lookStyleOption:getValue() end); return ok and v == i end)
            end
            items[#items + 1] = style
        end
    end

    -- (punch 298, the director, Dec 6 2026) the lists' columns, on the windows that have lists: three checks, each
    -- on or off by itself (ZeD.Settings.setListCol, as ZeD setup's row and the Z wheel)
    if pair and S.listColKeys and S.setListCol then
        local cols = { name = tr("UI_ZeD_Settings_ListCols"), category = "look", children = {} }
        for i, k in ipairs(S.listColKeys) do
            cols.children[#cols.children + 1] = leaf(tr(S.listColLabels[i]), function() S.setListCol(k, not S.listCol(k)) end,
                function() return S.listCol(k) end)
        end
        items[#items + 1] = cols
    end

    -- (1.1, the director, Dec 10 2026) Nearby loot, Columns or One list, on the windows that have lists (ZeD setup's
    -- row and its key do the same: ZeD.Settings.setNearbyLoot). Full only: Lite has no one list.
    if pair and S.setNearbyLoot and not (S.lite and S.lite()) then
        local near = { name = tr("UI_ZeD_Settings_NearbyLoot"), category = "look", children = {} }
        near.children[1] = leaf(tr("UI_ZeD_Settings_NearbyCols"), function() S.setNearbyLoot(false) end,
            function() return not S.nearbyLootList() end)
        near.children[2] = leaf(tr("UI_ZeD_Settings_NearbyList"), function() S.setNearbyLoot(true) end,
            function() return S.nearbyLootList() end)
        items[#items + 1] = near
    end

    -- (the controller's highlight only with a pad: KISS #40)
    if S.focusStyleKeys and pad then
        local fs = { name = tr("UI_ZeD_Settings_FocusStyle"), category = "look", children = {} }
        for i, k in ipairs(S.focusStyleKeys) do
            fs.children[#fs.children + 1] = leaf(tr(S.focusStyleLabels[i]), function() S.setFocusStyle(k) end,
                function() return S.focusStyle() == k end)
        end
        items[#items + 1] = fs
    end

    if not win.noResetControl then
        items[#items + 1] = { name = tr("UI_ZeD_WinMenu_ResetThis"), category = "reset", onFire = function() win:resetWindow() end }
        if pair then
            items[#items + 1] = { name = tr("UI_ZeD_WinMenu_ResetBoth"), category = "reset",
                                  onFire = function() if ZeD_Window and ZeD_Window.resetLayout then ZeD_Window.resetLayout() end end }
        end
        -- this window's own saved place, kept for every save on this computer (ZeD_WindowPlaces.lua); a window with
        -- no lasting name has no saved place, so it gets neither row
        local WP = ZeD.WindowPlaces
        if WP and WP.keyOf(win) then
            items[#items + 1] = { name = tr("UI_ZeD_WinMenu_SavePos"), category = "reset", onFire = function() WP.save(win) end }
            items[#items + 1] = { name = tr("UI_ZeD_WinMenu_GoSaved"), category = "reset",
                                  onFire = function() WP.goTo(win) end,
                                  disabled = function() return not WP.has(win) end,
                                  state = function() return WP.has(win) and "" or tr("UI_ZeD_WinMenu_NoSaved") end }
        end
    end
    -- the Select wheel's Bug report, for the mouse too: every caught error with ZeD's version and the mod list onto
    -- the clipboard (ZeD_Messages.lua), then a note saying so
    local MS = ZeD.Messages
    if MS and MS.copyBugReport then
        items[#items + 1] = { name = tr("UI_ZeD_Msg_BugReport"), category = "setup", onFire = function() MS.copyBugReport(pn) end }
    end
    -- (punch list 228p (beta 19, Nov 16 2026): the Select wheel's Controller map, here too: two ways
    -- to do everything. They call what the wheel calls. The map is a controller's, so it shows only with a pad.
    -- Hide interface stays on the pad's View wheel only: a mouse has no way back from it (QA K1-6).)
    local CM = ZeD.ControllerMap
    if CM and CM.open and pad then
        items[#items + 1] = { name = tr("UI_ZeD_Wheel_ControllerMap"), category = "setup", onFire = function() CM.open(pn) end }
    end
    -- (the Keyboard map, ZeD setup and the tour are first now: KISS #40)
    return items
end

--- Pull the menu down from win's window box (one menu at a time).
function WM.open(win)
    if WM.current and WM.current._ctx and WM.current._ctx.open then WM.current:close() end
    local box = win and win:windowBoxRect()
    if not box then return end
    local T = ZeD.T
    local ax = win:getAbsoluteX() + box.x + box.w
    local ay = win:getAbsoluteY() + box.y + box.h + T.px(1)
    local pn = (ZeD.playerNumOf and ZeD.playerNumOf(win)) or win.playerNum or 0
    local m = ZeD_WindowMenu:new(pn, "cursor", ax, ay, win, WM.build(win), nil)
    m.win = win
    m:initialise()
    m:open()
    win._wboxOpen = true
    WM.current = m
end

-- Escape and Resume: the game hides every visible panel and shows them again by name (ISUIHandler.setVisibleAllUI),
-- and the belt, watch and moodle layer do not all come back with it. After the game shows its UI, show ours again,
-- unless the interface was hidden on purpose with Toggle UI (allUIVisible false). (QA K1-6)
function WM.showHud()
    if ISUIHandler and ISUIHandler.allUIVisible == false then return end
    local B = ZeD.Belt
    for _, hud in pairs(B and B._huds or {}) do
        if hud.wanted and hud:wanted() then hud:setVisible(true) end
    end
    local W = ZeD.Watch
    local w = W and W.getInstance and W.getInstance()
    if w and not (ZeD.Safe and ZeD.Safe.on("watch")) then w:setVisible(true) end
    local M = ZeD.Moodles
    if M and not (ZeD.Safe and ZeD.Safe.on("moodles")) then
        for _, layer in pairs(M._layers or {}) do
            layer:setVisible(true)
            if layer._note then layer._note:setVisible(true) end
        end
    end
end

-- wrap the game's show/hide once; it runs the game's own code first
local function wrapShowAll()
    if not ISUIHandler or ISUIHandler._zedShowWrapped or not ISUIHandler.setVisibleAllUI then return end
    ISUIHandler._zedShowWrapped = true
    local orig = ISUIHandler.setVisibleAllUI
    ISUIHandler.setVisibleAllUI = function(visible, ...)
        local r = orig(visible, ...)
        if visible then
            -- Resume after Escape: the game just showed every panel it had hidden, even when the player had hidden the
            -- interface (Toggle UI sets allUIVisible false first, and toggleUI sets it true before it calls here). So a
            -- show that arrives while the flag is still false is a Resume: the interface is back, say so. (QA K1 review)
            if ISUIHandler.allUIVisible == false then ISUIHandler.allUIVisible = true end
            pcall(WM.showHud)
        end
        return r
    end
end
wrapShowAll()
if Events and Events.OnGameStart then Events.OnGameStart.Add(wrapShowAll) end
