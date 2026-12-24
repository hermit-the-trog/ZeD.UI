-- ZeD-UI/42/media/lua/client/ZeD/Organisms.lua
-- ============================================================================
-- ORGANISM COMPONENTS (client)
-- Complete UI assemblies built from atoms and molecules. One organism here:
-- the Window (O1, with its overlay). O6, the context menu, lives in its own
-- file (ZeD_ContextMenu.lua); the unused ScrollList (O2), TabPanel (O3),
-- ItemGrid (O4), Modal (O5) and ScrollPanel (O7) were removed (punch list 269).
--
-- These are the rooms of the building. Every game panel is composed from
-- one or more of these organisms. They read from ZeD.T (the active palette)
-- and use ZeD.Atoms / ZeD.Molecules for consistent drawing.
--
-- Design anchor: System 7.1.2. Cherry-pick from 6, 7.5, OS 9 — dress in 7.1.2 clothes.
-- Structural containers: 0px corners. Pressable elements: 3px radius.
-- Groove dividers. Proportional scrollbar. Disclosure triangles.
-- Fonts: Fira Mono (chrome), Fira Sans (content).
-- Fill bars: 13px tall. Title bar: 26px with breathing room.
-- ============================================================================

require "ISUI/ISPanel"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
require "ZeD/SafeMode"
require "ZeD/ZeD_Surface"
require "ZeD/DrawTape"

ZeD = ZeD or {}
local DT = ZeD.DrawTape   -- (nil in the sims that stub the drawing)


-- ============================================================================
-- O1: WINDOW FRAME
-- ============================================================================
-- The universal shell. Every panel in the mod lives inside one of these.
-- System 6 striped title bar: the close box at the left, the title, the
-- stats, and the window box at the right end (its pull-down: theme, accent,
-- text size, see-through, controller highlight, reset, ZeD setup;
-- ZeD_WindowMenu.lua). At the foot, the help line: the plain words for what
-- the pointer is over, or the controller's prompts, ending in the grow box on
-- a resizable window. WindowShade collapse on title bar double-click (System 7.1).
--
-- The frame is one rectangle around the whole window, drawn after everything
-- inside it: a click-through child (ZeD_WindowOverlay) kept as the window's
-- last child draws the help line, the resize handles, the frame and then the
-- controller's focus mark (ZeD.Focus.drawOverlay), so no drawer, card, strip
-- or scrollbar can cover the frame or leave a gap in it. Two line weights:
-- the frame (1u, 2u on High contrast: T.borderW) and the structure lines under
-- the title bar and over the help line (1u), which run to the frame's inner edge.
--
-- A resizable window resizes from its bottom edge (height), either bottom
-- corner (both; the bottom-left one moves the left edge) and either side edge
-- (width). A handle shows once the pointer rests on an edge.
--
-- Derives from ISPanel. All chrome, drag, WindowShade, and resize are
-- implemented from scratch using ZeD atomics — no vanilla window baggage.
-- ============================================================================

-- design units
local HELP_H   = 22    -- the help line, and the grow box at its right end
local EDGE_B   = 6     -- the bottom edge's grab zone
local EDGE_S   = 4     -- the side edges' grab zones
local GRIP_LEN = 40    -- a resize handle's ridged grip
-- milliseconds
local REST_MS  = 350   -- the pointer rests this long on an edge before its handle shows
local SOLID_MS = 200   -- solid while in use: the fade to solid and back

local SURF_KEYS = { "base", "surf1", "surf2", "surf3", "surf4" }

-- the frame's thickness: 1u, 2u on High contrast, in whole pixels
local function frameW(T) return T.line(T.borderW or 1) end

ZeD_Window = ISPanel:derive("ZeD_Window")

function ZeD_Window:new(x, y, width, height, title)
    local o = ISPanel:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self

    o.title = title or ""
    o.titleStats = {}
    o.backgroundColor = {r = 0, g = 0, b = 0, a = 0}
    o.borderColor     = {r = 0, g = 0, b = 0, a = 0}
    o.drawFrame     = false
    o.resizable     = true
    o.pin           = true
    o.clearStentil  = true
    o.windowShaded     = false
    o._lastTitleClick  = nil   -- timestamp for WindowShade double-click detection
    o.isZeDWindow   = true     -- (ZeD.Surface and ZeD.Help find a panel's window by it)

    return o
end

function ZeD_Window:createChildren()
    local T = ZeD.T
    local cbSz = T.closeBoxSz

    -- Close box: draw-based hit rect (no ISButton child).
    -- Geometry stored for hit-testing in update(); drawn in prerender().
    self._closeBtnRect = {
        x = T.sp.sm,
        y = math.floor((T.titleBarH - cbSz) / 2),
        w = cbSz, h = cbSz
    }
    self._closeHover = false
    self._closeWasDown = false

    -- Stub so any code that checks self.closeButton doesn't crash
    self.closeButton = {}

    -- No vanilla pin/collapse — stubs only
    self.pinButton = {}
    self.collapseButton = {}

    -- Resize state (managed by update / onMouseDown / onMouseMove on the edges)
    self._resizing = false
    self.minimumWidth = T.minWinW
    self.minimumHeight = T.minWinH
end

function ZeD_Window:titleBarHeight()
    return ZeD.T.titleBarH
end

-- The close box's rect from the current scale and text size (a window built before the
-- root scale settled, the menu's at 4K, kept a 1x box in the corner of a 2x title bar)
function ZeD_Window:closeRect()
    local cb = self._closeBtnRect
    if not cb then return nil end
    local T = ZeD.T
    return ZeD.Atoms.closeBoxRect(T.sp.sm, math.floor((self:titleBarHeight() - T.closeBoxSz) / 2), cb)
end

-- The window box at the right end of the title bar: the close box's size and look, three
-- lines inside. Every ZeD window has one (noWindowBox = true leaves it out).
-- THE PIN. Vanilla's inventory pages hide when not in use; ZeD dropped that from
-- its first version, and autoCollapse brings it back. A window with autoCollapse behaves as the game's
-- inventory pages do with a mouse (ISInventoryPage, ISPlayerDataObject): unpinned at first, it rolls up to its title
-- bar a moment after the pointer leaves it (at once while aiming) and rolls down when the pointer is over its title
-- bar; the pin box beside the window box keeps it open. With a controller it is always open (the game pins its
-- pages for a controller). The roll-up is ZeD's window shade.
-- The Character and World windows pin and roll each half on its own (WindowHalves.lua, self._halves):
-- their pinRect is the pin at the bar's right end, and the halves answer for the rest.
local COLLAPSE_MS = 2000
function ZeD_Window:pinRect()
    if not self.autoCollapse then return nil end
    if self._halves and ZeD.Halves then return ZeD.Halves.pinRect(self, "right") end
    local box = self:windowBoxRect()
    if not box then return nil end
    local T = ZeD.T
    local r = self._pinRect
    if not r then r = {}; self._pinRect = r end
    r.x, r.y, r.w, r.h = box.x - T.sp.sm - box.w, box.y, box.w, box.h
    return r
end
-- (a window with halves: both halves at once)
function ZeD_Window:setPinned(on)
    if self._halves and ZeD.Halves then ZeD.Halves.setPin(self, nil, on); return end
    self.pinned = on and true or false
    if self.onPinChange then pcall(self.onPinChange, self, self.pinned) end
    if self.pinned and self._autoShaded and self.windowShaded then
        self._autoShaded = false
        self:setWindowShaded(false)
    end
end
-- Every local player's Character and World windows, open ones only, the first player's pair first (split view: up to
-- four pairs, one a player; with one player this is the first player's pair alone, as before)
local function pairWindows()
    local out = {}
    local CWm, WWm = ZeD_CharacterWindow, ZeD_WorldWindow
    for pn = 0, 3 do
        local cw = CWm and CWm.getWindow and CWm.getWindow(pn)
        local ww = WWm and WWm.getWindow and WWm.getWindow(pn)
        if cw then out[#out + 1] = cw end
        if ww then out[#out + 1] = ww end
    end
    return out
end

-- each update: roll up or down as the game's inventory does
function ZeD_Window:_autoCollapse()
    if not self.autoCollapse or not self:getIsVisible() then return end
    if self._halves and ZeD.Halves then return ZeD.Halves.update(self) end
    local pn = self.playerNum or 0
    local pad = JoypadState and JoypadState.players and JoypadState.players[pn + 1] ~= nil
    local now = getTimestampMs()
    -- (an item dragged in either window: the windows stay as they are until it is dropped, but for one —
    -- a rolled window took no drop, its lists hidden, and the hover below never ran with the button held.
    -- An item held over a rolled window's title bar rolls that window down, once, so its list shows (the bar itself takes the
    -- drop as that list, rolled or not: InventoryRenderer.handleDrop). The game rolls every page down at any drag, ISInventoryPage:update; here only the window aimed at: a window that opens at
    -- every drag covers the world a floor drop was aimed at, and a release over a window never drops to the floor.)
    local itemDrag = false
    for _, w in ipairs(pairWindows()) do
        local c = w and w._mainContent
        if c and c._drag and c._drag:isActive() then itemDrag = true end
        if w and w._equipDrag and w._equipDrag:isActive() then itemDrag = true end   -- an Equip row's drag
    end
    if itemDrag and self.windowShaded and not (pad or self.pinned) then
        local dx, dy = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
        if dx >= 0 and dx <= self:getWidth() and dy >= 0 and dy < self:titleBarHeight() then
            self._autoShaded = false
            self:setWindowShaded(false)
        end
    end
    if pad or self.pinned or itemDrag or self.moving or isMouseButtonDown(0) or isMouseButtonDown(1) then
        self._outSince = nil
        return
    end
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local inside = mx >= 0 and my >= 0 and mx <= self:getWidth() and my <= self:shownHeight()
    if inside then
        self._outSince = nil
        if self.windowShaded and my < self:titleBarHeight() then
            self._autoShaded = false
            self:setWindowShaded(false)
        end
        return
    end
    if self.windowShaded then self._outSince = nil; return end
    local p = getSpecificPlayer(pn)
    local aiming = false
    pcall(function() aiming = p and p:isAiming() end)
    self._outSince = self._outSince or now
    if aiming or now - self._outSince > COLLAPSE_MS then
        self._outSince = nil
        self._autoShaded = true
        self:setWindowShaded(true)
    end
end

function ZeD_Window:windowBoxRect()
    if self.noWindowBox then return nil end
    local T = ZeD.T
    local sz = T.closeBoxSz
    local r = self._wboxRect
    if not r then r = {}; self._wboxRect = r end
    r.x, r.y, r.w, r.h = self:getWidth() - T.sp.sm - sz, math.floor((self:titleBarHeight() - sz) / 2), sz, sz
    return r
end

-- Public WindowShade toggle. Collapses to title bar on true; expands to prior
-- height on false. Idempotent (no-op if already in target state). Shared by
-- the title-bar double-click path AND FocusManager's windowshade-on-stick
-- trigger. Children are hidden/restored so content doesn't render
-- underneath the collapsed title bar; the overlay that draws the frame stays.
-- The height the window shows and takes the pointer in: its title bar while shaded or collapsed
function ZeD_Window:shownHeight()
    if self.windowShaded or self.isCollapsed then return math.min(self:getHeight(), self:titleBarHeight()) end
    return self:getHeight()
end

function ZeD_Window:setWindowShaded(shaded)
    local T = ZeD.T
    if self.windowShaded == shaded then return end
    self.windowShaded = shaded
    local tbH = self:titleBarHeight()
    local ov = self._zedOverlay
    if shaded then
        self.preShadeHeight = self.height
        -- (the game's onResize lifts a window to its minimum height after every setHeight: a shaded
        -- window's minimum is its title bar, or the roll-up would keep the full frame)
        self.minimumHeight = tbH
        self:setHeight(tbH)
        -- (and as the game's inventory does when it rolls up, ISInventoryPage: the engine draws and takes the
        -- pointer for the title bar only, whatever the height; the full height still read back after
        -- the line above, so this holds whatever sets it back)
        self:setMaxDrawHeight(tbH)
        local children = self:getChildren()
        if children then
            for _, child in pairs(children) do
                if child ~= ov then
                    child._wasVisible = child:isVisible()
                    child:setVisible(false)
                end
            end
        end
    else
        self.minimumHeight = T.minWinH
        -- (and its width too: a rolled window's least width is the library's, and the Character or World window made
        -- narrower than that came down wider, and kept it. Each sets its own least width again as it draws)
        self.minimumWidth = math.min(self.minimumWidth or T.minWinW, self:getWidth())
        self:clearMaxDrawHeight()
        self:setHeight(self.preShadeHeight or T.px(300))
        -- (a rolled window draws no strip, so its container list is as old as the roll-up. The
        -- first frame down reads it afresh, not the next count of 30: no rows of a container left behind, no drop into one.)
        self._containerTimer = 30
        local children = self:getChildren()
        if children then
            for _, child in pairs(children) do
                if child._wasVisible ~= nil then
                    child:setVisible(child._wasVisible)
                    child._wasVisible = nil
                end
            end
        end
    end
end

-- The grow box: as tall as the help line it ends (the same square marks the bottom-left
-- corner while that corner's handle shows)
function ZeD_Window:resizeWidgetHeight()
    return ZeD.T.px(HELP_H)
end

-- The help line's height. Every ZeD window has it; a small window that still draws its
-- own footer strip says themeFooter = false and goes without until it moves onto the line.
function ZeD_Window:footerHeight()
    if self.themeFooter == false then return 0 end
    if self.footerWhenUsed and self._footIdle then return 0 end
    return ZeD.T.px(HELP_H)
end

-- A window with footerWhenUsed (the Character and World windows) folds its help line away while it has nothing to
-- say: not in use (ZeD_Window:_inUse, the pointer on it or the pad's focus), no status line of its own (the picked
-- line), no resize under way. Worked out once a frame, in the frame's draw, so every footerHeight of the frame
-- agrees (QA's visual noise audit 9, Nov 20 2026: a blank strip at the foot of the window most of the time).
function ZeD_Window:_footerIdleNow()
    if self._rzLit or self.resizing or self.moving then return false end
    if self:_inUse() then return false end
    if self.getStatusLine then
        local ok, s = pcall(self.getStatusLine, self)
        if ok and s and s ~= "" then return false end
    end
    return true
end

-- A window of player 2 to 4 draws in that player's own theme in split view (PlayerTheme.lua): the switch goes
-- on as the window goes up, around everything the window draws. Read from self.playerNum each frame (the
-- Character and World windows set it just after this); the first player's windows draw in the shared table.
function ZeD_Window:addToUIManager()
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(self, nil, true) end
    return ISPanel.addToUIManager(self)
end

-- The frame draws under pcall (SafeMode.lua): a failure counts towards safe
-- mode's watchdog and is logged once, rather than throwing every frame
function ZeD_Window:prerender()
    ZeD.Safe.guard(self, ZeD_Window._drawFrame)
end

-- The window's own render runs after its children, the overlay among them, which has
-- drawn the help line and the frame by now: only the palette goes back here
function ZeD_Window:render()
    self:_restoreSurfaces()
    self:_restoreAccent()
end

-- Stencils counted per window, as on ZeD_Panel (ZeD.Safe.guard clears the ones a failed draw left)
function ZeD_Window:setStencilRect(x, y, w, h)
    self._zedStencilN = (self._zedStencilN or 0) + 1
    return ISPanel.setStencilRect(self, x, y, w, h)
end

function ZeD_Window:clearStencilRect()
    local n = self._zedStencilN
    if n and n > 0 then self._zedStencilN = n - 1 end
    return ISPanel.clearStencilRect(self)
end

-- The palette a window with its own accent draws in, built once per base theme, accent, status set
-- and see-through value (the tables are fixed) rather than blended again every frame. The base, status and
-- alpha come from the table the window draws in (a split view player's own, PlayerTheme.lua, or the shared one).
local accentPalettes = {}
local function windowAccentPalette(baseKey, accentKey, statusKey, sa)
    local ck = baseKey .. "|" .. accentKey .. "|" .. tostring(statusKey) .. "|" .. tostring(sa)
    local p = accentPalettes[ck]
    if p then return p end
    local accentSet = ZeD.AccentColors[accentKey]
    local variant = baseKey == "light" and accentSet.light or accentSet.dark
    p = {
        accent       = variant.accent,
        accentBright = variant.bright,
        hover        = variant.hover,
    }
    -- Re-tint surfaces with this window's accent (none: the base theme's own)
    local base = ZeD.BaseThemes[baseKey]
    if accentKey ~= "mono" then
        local TINT = 0.03
        local ac = baseKey == "light" and variant.bright or variant.accent
        local blend = ZeD.colorBlend
        p.base    = blend(base.base, ac, TINT)
        p.surf1   = blend(base.surf1, ac, TINT)
        p.surf2   = blend(base.surf2, ac, TINT)
        p.surf3   = blend(base.surf3, ac, TINT)
        p.surf4   = blend(base.surf4, ac, TINT)
        p.border  = blend(base.border, ac, TINT)
        p.borderS = blend(base.borderS, ac, TINT)
        p.text     = blend(base.text, ac, TINT * 0.5)
        p.textHead = blend(base.textHead, ac, TINT * 0.5)
    else
        p.base = base.base;  p.surf1 = base.surf1; p.surf2 = base.surf2
        p.surf3 = base.surf3; p.surf4 = base.surf4
        p.border = base.border; p.borderS = base.borderS
        p.text = base.text; p.textHead = base.textHead
    end
    -- the see-through setting: the same surface alpha as the global palette (Tokens.lua applyTheme),
    -- before the readable colours are solved against these surfaces
    if type(sa) == "number" then
        local ca = ZeD.colorAlpha
        p.base, p.surf1, p.surf2 = ca(p.base, sa), ca(p.surf1, sa), ca(p.surf2, sa)
        p.surf3, p.surf4 = ca(p.surf3, sa), ca(p.surf4, sa)
    end
    -- the readable text colours (accentText, toneHi/Lo, textSec, textDim, textOnAccent, textOnFocus,
    -- the status *Text variants) are solved against THIS palette's surfaces and accent
    p.statusKey = statusKey
    ZeD.deriveReadable(p, baseKey, statusKey)
    accentPalettes[ck] = p
    return p
end

-- A new see-through value (Settings.lua): the windows' own palettes are built again
function ZeD_Window.clearPaletteCache()
    accentPalettes = {}   -- (a new table, not keys cleared while pairs walks them)
end

-- ----------------------------------------------------------------------------
-- See-through: solid while in use
-- ----------------------------------------------------------------------------
-- In use: the pointer over the window (no other window above it), or the controller in it
function ZeD_Window:_inUse()
    if self:pointerOn() then return true end
    local I = ZeD.Input
    local F, Det = I and I.Focus, I and I.Detector
    if F and F.getFocusedWindow and F.getFocusedWindow(self.playerNum) == self
       and Det and Det.getMode and Det.getMode(self.playerNum) == "gamepad" then
        return true
    end
    -- (the main menu's windows keep their own controller focus)
    local MM = ZeD.MainMenu
    if MM and MM.gamepad and MM.activeWindow and MM.gamepad() and MM.activeWindow() == self then return true end
    return false
end

-- This window's surface alpha this frame when it differs from the palette's (nil: the
-- palette's own). With "Solid while in use" on, it eases to 1 while the window is in use
-- and back over SOLID_MS when it is not, per window.
function ZeD_Window:_surfaceAlpha(T)
    local S = ZeD.Settings
    local base = (T.surf1 and T.surf1.a) or 1
    if base >= 0.999 or not (S and S.solidInUse and S.solidInUse()) then
        self._seeA, self._seeAt = nil, nil
        return nil
    end
    local now = getTimestampMs()
    local cur = self._seeA or base
    if cur < base then cur = base elseif cur > 1 then cur = 1 end
    local dt = now - (self._seeAt or now)
    self._seeAt = now
    local target = self:_inUse() and 1 or base
    if cur ~= target then
        local step = (1 - base) * dt / SOLID_MS
        if cur < target then cur = math.min(target, cur + step) else cur = math.max(target, cur - step) end
    end
    self._seeA = cur
    if cur - base < 0.004 then return nil end
    return cur
end

-- The surfaces at this window's alpha for its render cycle (put back in render): every fill
-- inside the window that reads T.surfN follows it. The window's own colour tables are reused.
function ZeD_Window:_swapSurfaces()
    local T = ZeD.T
    local a = self:_surfaceAlpha(T)
    if not a then return end
    local saved = self._surfSaved
    if not saved then saved = {}; self._surfSaved = saved end
    local mine = self._surfMine
    if not mine then mine = {}; self._surfMine = mine end
    for i = 1, #SURF_KEYS do
        local k = SURF_KEYS[i]
        local c = T[k]
        saved[k] = c
        local m = mine[k]
        if not m then m = {}; mine[k] = m end
        m.r, m.g, m.b, m.a = c.r, c.g, c.b, a
        T[k] = m
    end
    self._surfT = T
end

function ZeD_Window:_restoreSurfaces()
    local T = self._surfT
    if not T then return end
    local saved = self._surfSaved
    for i = 1, #SURF_KEYS do
        local k = SURF_KEYS[i]
        T[k] = saved[k]
    end
    self._surfT = nil
end

-- ----------------------------------------------------------------------------
-- The overlay: the window's last child, which draws over everything inside it
-- ----------------------------------------------------------------------------
ZeD_WindowOverlay = ISPanel:derive("ZeD_WindowOverlay")
ZeD_WindowOverlay.zedScaled = true   -- (its borders T.px(1) thick, as the window's own: Overrides/TextScale.lua)

function ZeD_WindowOverlay:new(win)
    local o = ISPanel:new(0, 0, win:getWidth(), win:getHeight())
    setmetatable(o, self)
    self.__index = self
    o.win = win
    o.background = false
    return o
end

function ZeD_WindowOverlay:prerender() end

function ZeD_WindowOverlay:render()
    local win = self.win
    if win then ZeD.Safe.guard(win, ZeD_Window._drawTop, "ZeD_Window frame") end
end

-- Click-through, except a press that starts a resize: that one is the window's alone, so
-- a tab strip or a scrollbar under a side edge does not take it as well
function ZeD_WindowOverlay:onMouseDown(x, y)
    local win = self.win
    if win and win:_resizeStartZone(x, y) then return true end
    return false
end
function ZeD_WindowOverlay:onMouseUp() return false end
function ZeD_WindowOverlay:onMouseUpOutside() return false end
function ZeD_WindowOverlay:onRightMouseDown() return false end
function ZeD_WindowOverlay:onRightMouseUp() return false end
function ZeD_WindowOverlay:onMouseWheel() return false end
function ZeD_WindowOverlay:onMouseMove() return false end
function ZeD_WindowOverlay:onMouseMoveOutside() return false end

-- The overlay made on the first frame, sized to the window, and kept last: a child added
-- later (a drawer, a hover layer, a figure) is moved under it here, before the children draw
-- (one added while they draw sits over it for that one frame)
function ZeD_Window:_keepOverlayLast()
    if not self.javaObject then return end
    local ov = self._zedOverlay
    if not ov then
        ov = ZeD_WindowOverlay:new(self)
        ov:initialise()
        ov:instantiate()
        ov.javaObject:setConsumeMouseEvents(false)
        self._zedOverlay = ov
        ISUIElement.addChild(self, ov)
    end
    local w, h = self:getWidth(), self:shownHeight()
    if ov:getWidth() ~= w then ov:setWidth(w) end
    if ov:getHeight() ~= h then ov:setHeight(h) end
    if not ov:isVisible() then ov:setVisible(true) end
    -- (also back after a clearChildren took it out)
    local ctrls = self.javaObject:getControls()
    local n = ctrls and ctrls:size() or 0
    if n == 0 or ctrls:get(n - 1) ~= ov.javaObject then
        if self.children then ISUIElement.removeChild(self, ov) end
        ISUIElement.addChild(self, ov)
    end
end

-- ----------------------------------------------------------------------------
-- Drawing: the title bar and the body (prerender, under the children)
-- ----------------------------------------------------------------------------
-- the window box: the close box's look with three lines across it
local function drawWindowBox(p, x, y, sz, lit)
    local T = ZeD.T
    local bg = lit and T.hover or T.surf2
    p:drawRect(x, y, sz, sz, 1, bg.r, bg.g, bg.b)
    local bs = T.borderS
    p:drawRectBorder(x, y, sz, sz, bs.a, bs.r, bs.g, bs.b)
    local ins = T.px(3)
    local lh = T.hair
    local inner = sz - 2 * ins
    local step = math.floor((inner - lh) / 2)
    local y0 = y + ins + math.floor((inner - (2 * step + lh)) / 2)
    local c = T.textDim
    for i = 0, 2 do
        p:drawRect(x + ins, y0 + i * step, sz - 2 * ins, lh, c.a or 1, c.r, c.g, c.b)
    end
end

--- The pin box: the close box's look with the pin icon, lit in the accent while
--- pinned. p is the panel it draws on (a window, or a curtain's rod), r its rect.
function ZeD_Window.drawPinBox(p, r, on, hover)
    local T = ZeD.T
    local bg = hover and T.hover or T.surf2
    p:drawRect(r.x, r.y, r.w, r.h, 1, bg.r, bg.g, bg.b)
    local bs = T.borderS
    p:drawRectBorder(r.x, r.y, r.w, r.h, bs.a, bs.r, bs.g, bs.b)
    local ins = T.px(2)
    if ZeD.Atoms.drawPxIcon then
        ZeD.Atoms.drawPxIcon(p, "pin", r.x + ins, r.y + ins, r.w - ins * 2, on and 1 or 0.55, on and T.accent or T.textDim)
    end
end

-- The status pixel's blink: on half a second, off half a second, one flash a second, well under the three a second
-- that the photosensitivity guidelines warn about. Timed on the game's clock in ms, not by frames drawn, so it
-- keeps the same pace at any frame rate. Two things hold the pixel solid: ZeD_Window.PIXEL_BLINK false (a code
-- switch) and the setup option "Blink the low-health pixel" off (ZeD.Settings.healthBlink, read each call).
local BLINK_MS = 500
ZeD_Window.PIXEL_BLINK = true

-- (a clock in ms over a step: which of m steps it is on, 0 .. m-1. Not `math.floor(t / ms) % m`: the game's Lua gets
-- % wrong once the left side passes 2^31, and a clock in ms divided by a few hundred is far past it)
local function clockStep(t, ms, m)
    local n = math.floor(t / ms)
    return n - math.floor(n / m) * m
end

--- Whether a blinking status pixel shows at this moment (ms: the game's clock, getTimestampMs()).
function ZeD_Window.pixelLit(blink, ms)
    if not blink or not ZeD_Window.PIXEL_BLINK then return true end
    local S = ZeD.Settings
    if S and S.healthBlink and not S.healthBlink() then return true end
    return clockStep(ms or getTimestampMs(), BLINK_MS, 2) == 0
end

--- The health status pixel beside the Character window's name: its color and whether it blinks, from the overall
--- body health in whole percent (the director, Nov 11 2026). 80 and over: good. 40 to 79: warning. 21 to 39: danger.
--- 20 and under: danger, blinking. Each boundary value sits on the healthier side except 20, which blinks. The colors
--- are read from ZeD.T each call, so a theme or a colorblind set takes over at once.
function ZeD_Window.healthPixel(hp)
    local T = ZeD.T
    if hp >= 80 then return T.positive, false end
    if hp >= 40 then return T.warning, false end
    return T.danger, hp <= 20
end

-- The title stats' forms and which of them show, fitted as one row between right and the title (right-aligned, gap
-- apart, a mark's room markRoom before each that has one). A stat's forms are its text, then st.alts, shorter in
-- turn (the Character window's pins); one with no alts keeps its text. In order: every stat takes its shortest form;
-- the most stats from the right that fit beside the title cut to its least (edgeLeast) show, the rest drop from the
-- left; and while the whole title fits too (edgeFull) the newest stats take back their longest forms that fit. So
-- the title is cut only once every stat is at its shortest, and a stat drops only once the title is at its least.
-- (Fitted one stat at a time, the newest pin took its whole words and left the next one no room: the title was cut,
-- or a pin dropped, where shorter forms let everything show.) The chosen texts and widths go in self._tsText and
-- self._tsW, a mark's room in self._tsMark (kept on the window: a frame makes no table). Returns the first stat
-- shown (#stats + 1: none).
local function fitStats(self, stats, right, edgeFull, edgeLeast, markRoom, gap, tm, f3)
    local tx, tw, mw = self._tsText, self._tsW, self._tsMark
    if not tx then
        tx, tw, mw = {}, {}, {}
        self._tsText, self._tsW, self._tsMark = tx, tw, mw
    end
    local dim = ZeD.T.textDim
    local n = #stats
    for i = 1, n do
        local st = stats[i]
        local t = tostring(st.text or "")
        local w = tm:MeasureStringX(f3, t)
        local alts = st.alts
        for k = 1, (alts and #alts or 0) do
            local a = tostring(alts[k])
            local aw = tm:MeasureStringX(f3, a)
            if aw < w then t, w = a, aw end
        end
        -- (a color at alpha 0 was the old way to say "no mark")
        local dc = st.color or dim
        mw[i] = (not st.noMark and (dc.a == nil or dc.a > 0)) and markRoom or 0
        tx[i], tw[i] = t, w
    end
    local first, total = n + 1, 0
    for i = n, 1, -1 do
        local add = tw[i] + mw[i] + ((i < n) and gap or 0)
        if right - (total + add) < edgeLeast then break end
        total, first = total + add, i
    end
    if right - total >= edgeFull then
        for i = n, first, -1 do
            local st = stats[i]
            local alts = st.alts
            local t, k = tostring(st.text or ""), 0
            while t ~= tx[i] do
                local w = tm:MeasureStringX(f3, t)
                if right - (total - tw[i] + w) >= edgeFull then
                    total = total - tw[i] + w
                    tx[i], tw[i] = t, w
                    break
                end
                k = k + 1
                if not (alts and alts[k]) then break end
                t = tostring(alts[k])
            end
        end
    end
    return first
end

-- The title bar: surface 2 (one layer: ZeD.Surface), stripes broken behind the title and the
-- stats (System 7's knockout, without a second fill), the close box, the title, the stats
-- right-aligned left of the window box, the window box, and the structure line under it all.
-- A stat: { text, color = its mark's colour (default textDim), noMark = true for none }.
-- A window may put a status pixel before its title (self._titleMark: a color; _titleMarkBlink: it blinks; the
-- Character window's health) and may let its title give way to its stats (self._titleYields): when the bar is short,
-- the stats first take their shorter forms, then the title is cut short with "...", and only then do stats drop.
function ZeD_Window:_drawTitleBar(w, tbH)
    local T = ZeD.T
    local sp = T.sp
    local tm = ZeD.TM
    local f3 = T.fontF3
    local tbp = sp.titleBoxPad

    ZeD.Surface.fill(self, 0, 0, w, tbH, "surf2")

    local box = self:windowBoxRect()
    local pinR = self:pinRect()
    local right = (pinR and (pinR.x - sp.md)) or (box and (box.x - sp.md)) or (w - sp.sm)
    -- (a window with halves has a pin after its close box: the title moves along)
    local titleX = sp.sm + T.closeBoxSz + sp.md + ((self._halves and ZeD.Halves) and ZeD.Halves.titleShift(self) or 0)
    local textY = math.floor((tbH - (T.fontF3H or tm:getFontHeight(f3))) / 2)
    local mk, mkGap = T.px(6), T.px(4)
    local my = math.floor((tbH - mk) / 2)
    -- the status pixel before the title: the same square as a stat's mark, its room kept in the blink's dark half
    local pix = self._titleMark
    local pixW = pix and (mk + mkGap) or 0
    local nameX = titleX + pixW
    local reserve = self._titleReserve or 0
    local shown, tW = nil, 0
    -- (a window may hide its title to give its stats the bar)
    local title = (not self._hideTitle) and self.title or nil
    if title == "" then title = nil end
    local yields = title and self._titleYields
    -- the title's right edge for the stats: as drawn, or, for a title that gives way, its whole width (kept while
    -- everything fits) and the least it is cut to (four letters and the dots)
    local fullW, leastW
    if yields then
        title = tostring(title)
        fullW = tm:MeasureStringX(f3, title)
        leastW = math.min(fullW, tm:MeasureStringX(f3, "Mmmm..."))
    elseif title then
        -- (self._titleReserve: room kept after the title for a box drawn there, the curtain's roll
        -- box: the title is cut short and the stats stop before it)
        shown = ZeD.Atoms.truncateText(tostring(title), f3, math.max(0, right - nameX - tbp - reserve))
        tW = tm:MeasureStringX(f3, shown)
        fullW, leastW = tW, tW
    else
        fullW, leastW = 0, 0
    end

    -- stats right to left from the window box, in the forms fitStats picked; the ones it dropped are left out
    local statL = nil
    local stats = self.titleStats
    if stats and #stats > 0 then
        local pad = tbp * 2 + sp.md + reserve
        local first = fitStats(self, stats, right, nameX + fullW + pad, nameX + leastW + pad, mk + mkGap, sp.md, tm, f3)
        local tx, tw, mw = self._tsText, self._tsW, self._tsMark
        local sx = right
        local tc = T.text
        for i = #stats, first, -1 do
            local dc = stats[i].color or T.textDim
            sx = sx - tw[i]
            self:drawText(tx[i], sx, textY, tc.r, tc.g, tc.b, tc.a or 1, f3)
            if mw[i] > 0 then
                sx = sx - mkGap - mk
                self:drawRect(sx, my, mk, mk, dc.a or 1, dc.r, dc.g, dc.b)
            end
            statL = sx
            sx = sx - sp.md
        end
    end
    -- a title that gives way takes what the stats left it
    if yields then
        local stop = statL and (statL - tbp * 2 - sp.md) or (right - tbp)
        shown = ZeD.Atoms.truncateText(title, f3, math.max(0, stop - nameX - reserve))
        tW = tm:MeasureStringX(f3, shown)
    end
    -- (the title as drawn, its status pixel too: the roll box goes right after it)
    self._titleShownW = pixW + tW
    -- the pointer's reach for the title's hover help (_watchBoxes)
    self._titleHitL, self._titleHitR = titleX, nameX + tW

    -- the stripes, with a gap behind the title and behind the stats
    local st = T.stripe
    if st and st.a > 0 then
        local head = shown or pix
        local k1L, k1R = head and (titleX - tbp) or nil, head and (nameX + tW + tbp) or nil
        local k2L, k2R = statL and (statL - tbp) or nil, statL and (right + tbp) or nil
        -- (the runs between the gaps are the same on every row: each run's rows as one draw, ZeD.Atoms.hStripes;
        -- Dec 6 2026, punch 292: fifteen rects a title bar were three draws)
        local sh, sy0, sy1, pitch = T.px(1), T.px(2), tbH - T.px(2), T.px(4)
        local HS = ZeD.Atoms.hStripes or function(p, sx, sw, a0, a1, pt, h1, a, r, g, b)
            for sy = a0, a1, pt do p:drawRect(sx, sy, sw, h1, a, r, g, b) end
        end
        local x0 = 0
        if k1L then
            if k1L > x0 then HS(self, x0, k1L - x0, sy0, sy1, pitch, sh, st.a, st.r, st.g, st.b) end
            x0 = k1R
        end
        if k2L then
            if k2L > x0 then HS(self, x0, k2L - x0, sy0, sy1, pitch, sh, st.a, st.r, st.g, st.b) end
            if k2R > x0 then x0 = k2R end
        end
        if w > x0 then HS(self, x0, w - x0, sy0, sy1, pitch, sh, st.a, st.r, st.g, st.b) end
    end

    if pix and ZeD_Window.pixelLit(self._titleMarkBlink) then
        self:drawRect(titleX, my, mk, mk, pix.a or 1, pix.r, pix.g, pix.b)
    end
    if shown then
        local th = T.textHead
        self:drawText(shown, nameX, textY, th.r, th.g, th.b, th.a or 1, f3)
    end
    -- Close box (a rolled-up side: the close box is on its rod, WindowCurtain)
    if self._closeBtnRect and not self._closeOnRod then
        local cb = self:closeRect()
        ZeD.Atoms.drawCloseBox(self, cb.x, cb.y, cb.w, self._closeHover)
    end
    if box then
        drawWindowBox(self, box.x, box.y, box.w, self._wboxHover or self._wboxOpen)
        -- (Nov 14 2026, punch list 214: the window box is a pad stop (WindowHalves padElements); its focus mark, as the pins')
        local F = ZeD.Input and ZeD.Input.Focus
        if F and F.isFocused and F.isFocused(self, nil, "windowbox") and ZeD.Focus and ZeD.Focus.mark then
            ZeD.Focus.mark(self, box.x, box.y, box.w, box.h, { win = self })
        end
    end
    if self._halves and ZeD.Halves then
        ZeD.Halves.drawTitlePins(self)
    elseif pinR then
        ZeD_Window.drawPinBox(self, pinR, self.pinned, self._pinHover)
    end

    -- the structure line under the bar, to the frame's inner edges (a shaded window's frame closes it)
    if not (self.isCollapsed or self.windowShaded) then
        local fw = frameW(T)
        local bs = T.borderS
        self:drawRect(fw, tbH - T.hair, w - 2 * fw, T.hair, bs.a, bs.r, bs.g, bs.b)
    end
end

-- The title bar and the help line at rest play their last draw back (DrawTape.lua): QA's count, Dec 14 2026, about
-- 0.3 ms of a 4K frame for the two windows' bars, worked out again each frame to the same words and stripes. At rest:
-- the pointer off the bar, none of its boxes lit, the controller on another window, the window's own title bar (the
-- chat's draws its roll box). The tape goes when what it was drawn from changes and after a quarter second.
local function titleSheet(self, w, tbH)
    if not DT or DT.off or self._drawTitleBar ~= ZeD_Window._drawTitleBar then return nil end
    if self._closeHover or self._wboxHover or self._pinHover or self._wboxOpen then return nil end
    local my = self:getMouseY()
    if my >= 0 and my < tbH then
        local mx = self:getMouseX()
        if mx >= 0 and mx < w then return nil end
    end
    local hv = self._halves
    if hv and ((hv.inv and hv.inv.hover) or (hv.drawer and hv.drawer.hover) or (hv.both and hv.both.hover)) then return nil end
    -- (the controller's marks show: the window has its player's focus and the controller is in use)
    local Focus = ZeD.Input and ZeD.Input.Focus
    if Focus and Focus.liveZone and Focus.liveZone(self) then return nil end
    local H, pins = hv and ZeD.Halves, 0
    if H then
        pins = (H.isPinned(self, "inv") and 1 or 0) + (H.isPinned(self, "drawer") and 2 or 0) + (H.joined(self) and 4 or 0)
            + (self._rolled and 8 or 0)
    end
    return DT.sheet(self, "title", self.title, ZeD.T, w, tbH, self._hideTitle, self._titleYields, self._titleReserve,
        self._titleMark, self._titleMark ~= nil and ZeD_Window.pixelLit(self._titleMarkBlink) or false, self.pinned, pins,
        self.isCollapsed, self.windowShaded, self._closeBtnRect ~= nil, self._closeOnRod)
end
-- the stats a title bar tape was drawn from: each one's words, color, mark and short forms, four to a stat
local function keepStats(stats)
    local k = { n = stats and #stats or 0 }
    for i = 1, k.n do
        local st, b = stats[i], (i - 1) * 4
        k[b + 1], k[b + 2], k[b + 3], k[b + 4] = st.text, st.color, st.noMark, st.alts
    end
    return k
end
local function sameStats(k, stats)
    local n = stats and #stats or 0
    if not k or k.n ~= n then return false end
    for i = 1, n do
        local st, b = stats[i], (i - 1) * 4
        if k[b + 1] ~= st.text or k[b + 2] ~= st.color or k[b + 3] ~= st.noMark or k[b + 4] ~= st.alts then return false end
    end
    return true
end

-- the title bar: from its tape at rest, else drawn (and written down when at rest)
function ZeD_Window:_titleBarTaped(w, tbH)
    local ts = titleSheet(self, w, tbH)
    local tp = ts and DT.get(ts, "bar")
    if tp and sameStats(tp.stats, self.titleStats) then
        DT.play(self, tp, 0)
        return
    end
    if ts then DT.start(self, 0) end
    self:_drawTitleBar(w, tbH)
    tp = ts and DT.stop(ts, "bar")
    if tp then tp.stats = keepStats(self.titleStats) end
end

function ZeD_Window:_drawFrame()
    local T = ZeD.T

    -- Per-window accent override: swap ZeD.T accent + tinted surface fields for this render cycle.
    -- (ZeD.T is the table this window draws in: its player's own in split view, PlayerTheme.lua, which switched
    -- it before this ran; the swap is made on that table and undone on it, self._accentT)
    local bk = T.baseKey or ZeD.currentBase
    if self._accentKey and ZeD.AccentColors[self._accentKey] and ZeD.BaseThemes[bk] then
        local sa = T.surfaceAlpha
        if T.baseKey == nil then sa = ZeD.surfaceAlpha end
        local pal = windowAccentPalette(bk, self._accentKey, T.statusKey or ZeD.currentStatus, sa)
        -- the global values are kept in a table this window reuses (restored in _restoreAccent)
        local s = self._accentStore
        if not s then s = {}; self._accentStore = s end
        s.accent       = T.accent
        s.accentBright = T.accentBright
        s.hover        = T.hover
        local rk = ZeD.READABLE_KEYS
        for i = 1, #rk do s[rk[i]] = T[rk[i]] end
        s.base = T.base; s.surf1 = T.surf1; s.surf2 = T.surf2
        s.surf3 = T.surf3; s.surf4 = T.surf4
        s.border = T.border; s.borderS = T.borderS
        s.text = T.text; s.textHead = T.textHead
        self._savedAccent = s
        self._accentT = T
        T.accent       = pal.accent
        T.accentBright = pal.accentBright
        T.hover        = pal.hover
        for i = 1, #rk do T[rk[i]] = pal[rk[i]] end
        T.base = pal.base; T.surf1 = pal.surf1; T.surf2 = pal.surf2
        T.surf3 = pal.surf3; T.surf4 = pal.surf4
        T.border = pal.border; T.borderS = pal.borderS
        T.text = pal.text; T.textHead = pal.textHead
    end
    -- this window's own see-through (solid while in use), after the accent's surfaces
    self:_swapSurfaces()
    -- the help line folded away while there is nothing to say (footerWhenUsed: footerHeight)
    if self.footerWhenUsed then self._footIdle = self:_footerIdleNow() end

    self:_keepOverlayLast()
    ZeD.Surface.beginFrame(self)

    local w = self:getWidth()
    local h = self:getHeight()
    local tbH = self:titleBarHeight()
    -- where and how big it first opened ("Reset this window" on a window outside the pair)
    if not self._zedHome then self._zedHome = { x = self:getX(), y = self:getY(), w = w, h = h } end

    -- Reactive minimums — follow text size changes (a shaded window's height is its title bar)
    -- (and its width no more than it has: nothing in it draws to set its own least width, and one narrower than the
    -- library's was stretched to that by the game's next resize when a controller's aiming rolled it up)
    local rolled = self.windowShaded or self.isCollapsed
    self.minimumWidth = rolled and math.min(T.minWinW, w) or T.minWinW
    self.minimumHeight = rolled and tbH or T.minWinH

    self:_titleBarTaped(w, tbH)

    -- Body: between the title bar and the help line, minus what bands, headers and cards drawn
    -- over it claimed last frame (ZeD.Surface), so every spot of the window carries one surface.
    -- No inset: the frame is drawn over it, last (the overlay).
    if not self.isCollapsed and not self.windowShaded then
        ZeD.Surface.drawBody(self, 0, tbH, w, h - tbH - self:footerHeight(), "surf1")
    end
end

-- ============================================================================
-- CAPABILITY-DRIVEN BUTTON PROMPTS
-- The help line's prompts are derived from the focused element's callbacks,
-- never hand-authored: A if onActivate, hold-A if onHoldActivate, X if
-- onContextMenu (or onReset), B if onCancel, Y always (window pair). Labels
-- come from the element (promptA / promptHold / promptX / promptB) or from
-- the id-prefix table below, else generic verbs. Elements that gain a new
-- callback automatically gain a prompt; stale prompts are impossible.
-- ============================================================================
local PROMPT_LABELS = {
    -- (the values are translation keys, read through ZeD.tr when the legend is built)
    -- (UI_ZeD_Open, for a press: the game's IGUI_Open is what its mechanics window writes of a door, "is open" in many
    -- languages. QA's F21, Dec 24 2026)
    ["invrow"]          = { a = "UI_ZeD_Prompt_Card",   hold = "UI_ZeD_Prompt_Use", x = "UI_ZeD_Prompt_Menu" },
    ["tab"]             = { a = "UI_ZeD_Open" },
    ["jsub"]            = { a = "UI_ZeD_Prompt_Switch" },
    ["animals:submode"] = { a = "UI_ZeD_Prompt_Switch" },
    ["container"]       = { a = "UI_ZeD_Open" },
    ["cnt"]             = { a = "UI_ZeD_Open" },
    ["map:canvas"]      = { a = "IGUI_Place",  x = "UI_ZeD_Prompt_Edit" },
    ["map:fold"]        = { a = "UI_ZeD_Prompt_Fold" },
    ["map:popout"]      = { a = "UI_ZeD_Prompt_Unfold" },
    ["map:tool"]        = { a = "UI_ZeD_Prompt_Tool" },
    ["map:gridtool"]    = { a = "UI_ZeD_Prompt_Tool",   x = "UI_ZeD_Prompt_Pin" },
    ["map:color"]       = { a = "IGUI_Color" },
    ["craft:row"]       = { a = "UI_ZeD_Prompt_Recipe" },
    ["jrecipe:row"]     = { a = "UI_ZeD_Prompt_Recipe" },
    ["build:row"]       = { a = "UI_ZeD_Prompt_Recipe" },
    ["health:start"]    = { a = "UI_ZeD_Prompt_Start" },   -- the Health band's Start (the exercise buttons went)
    ["skill:"]          = { a = "UI_ZeD_Prompt_Pin" },
    ["equipslot"]       = { a = "UI_ZeD_Prompt_Card" },
    ["equippart"]       = { a = "UI_ZeD_Prompt_Card" },
    ["cancel_band"]     = { a = "UI_Cancel" },
}

-- L3 / R3 lead the prompts while the pad is on an item list: the
-- leftmost go first when the help line is narrow, so A, X and Y outlast them
local function _addListPrompts(win, prompts)
    local z = win._focusRing and win._focusIdx and win._focusRing[win._focusIdx]
    local zn = z and tostring(z.zone) or ""
    if not (zn:find("MainInv$") or zn:find("MC%d+$")) then return end
    local R = ZeD.InventoryRenderer
    local extra = R and R.padPrompts and R.padPrompts(win)
    for i = #(extra or {}), 1, -1 do table.insert(prompts, 1, extra[i]) end
end

-- a prompt word may be a function of (win, el), read each frame: false hides the prompt, nil is the default word
local function _pv(v, win, el)
    if type(v) == "function" then
        local ok, r = pcall(v, win, el)
        if ok then return r end
        return nil
    end
    return v
end

local function _promptsFor(el, win)
    local out = {}
    if not el then
        out[#out + 1] = { glyph = "Y", label = ZeD.tr("UI_ZeD_Prompt_Windows") }
        return out
    end
    local id = tostring(el.id or "")
    local labels, bestLen = nil, 0
    for prefix, def in pairs(PROMPT_LABELS) do
        if id:sub(1, #prefix) == prefix and #prefix > bestLen then labels = def; bestLen = #prefix end
    end
    labels = labels or {}
    local pA, pH, pX, pB = _pv(el.promptA, win, el), _pv(el.promptHold, win, el), _pv(el.promptX, win, el), _pv(el.promptB, win, el)
    -- (QA's visual noise audit, Words: "(A) Card  (A) Smoke (hold)" showed A twice; with both, one prompt reads
    -- "(A) Card, hold: Smoke")
    local aTap = (el.onActivate and pA ~= false) and (pA or ZeD.tr(labels.a or "UI_ZeD_Prompt_Select")) or nil
    local aHold = (el.onHoldActivate and pH ~= false) and (pH or ZeD.tr(labels.hold or "UI_ZeD_Prompt_Use")) or nil
    if aTap and aHold then out[#out + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Prompt_TapHold", aTap, aHold) }
    elseif aTap then out[#out + 1] = { glyph = "A", label = aTap }
    elseif aHold then out[#out + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Prompt_Hold", aHold) } end
    if el.onContextMenu  then if pX ~= false then out[#out + 1] = { glyph = "X", label = pX or ZeD.tr(labels.x or "UI_ZeD_Prompt_Menu") } end
    elseif el.onReset    then out[#out + 1] = { glyph = "X", label = ZeD.tr("UI_ZeD_Prompt_Reset") } end
    if el.onCancel       and pB ~= false then out[#out + 1] = { glyph = "B", label = pB or ZeD.tr(labels.b or "UI_ZeD_Prompt_Back") } end
    -- (punch list 232: nothing to back out of, an action running: B cancels it, as the game's B does)
    if not (el.onCancel and pB ~= false) then
        local F = ZeD.Input and ZeD.Input.Focus
        if F and F.actionToCancel and F.actionToCancel(win and win.playerNum or 0) then out[#out + 1] = { glyph = "B", label = getText("UI_Cancel") } end
    end
    -- controls the element answers to beyond the face buttons (the map: the triggers zoom, the stick moves)
    -- (a function of (win, el), read each frame: a grabbed knob's D-pad Turn, A / B Let go, punch list 228k)
    local ex = _pv(el.extraPrompts, win, el)
    if type(ex) == "table" then for _, p in ipairs(ex) do out[#out + 1] = p end end
    out[#out + 1] = { glyph = "Y", label = ZeD.tr("UI_ZeD_Prompt_Windows") }
    return out
end

-- True while this window has the controller and it is in use.
function ZeD_Window:_padInside()
    local I = ZeD.Input
    local Focus, Det = I and I.Focus, I and I.Detector
    if not (Det and Det.getMode and Det.getMode(self.playerNum) == "gamepad") then return false end
    return Focus ~= nil and Focus.getFocusedWindow ~= nil and Focus.getFocusedWindow(self.playerNum) == self
end

-- The prompts the help line shows, or nil for the help words: a window outside FocusManager
-- (the main menu's) hands its own in (getFooterPrompts: the list, or nil in mouse mode);
-- otherwise the focused element's, in gamepad mode, while this window has the controller.
function ZeD_Window:_footerPrompts()
    if self.getFooterPrompts then
        local own = self:getFooterPrompts()
        if own then return own end
    end
    if not self:_padInside() then return nil end
    local Focus = ZeD.Input.Focus
    -- (Nov 15 2026, add-on hooks: while X holds a thing in place mode, GridLayout.lua, the line reads its own buttons:
    -- D-pad Move, A Turn, X Place (let go), B Cancel)
    local placing = ZeD.GridLayout and ZeD.GridLayout.padPrompts(self.playerNum)
    if placing then return placing end
    local el = Focus.getFocusedElement and Focus.getFocusedElement(self)
    local prompts = _promptsFor(el, self)
    pcall(_addListPrompts, self, prompts)
    -- the Y hold's lock, while it is on: a "Locked" prompt in place of Y's
    if Focus.isLocked and Focus.isLocked() then
        for i = #prompts, 1, -1 do
            if prompts[i].glyph == "Y" then table.remove(prompts, i) end
        end
        prompts[#prompts + 1] = { glyph = "Y", label = ZeD.tr("UI_ZeD_Prompt_Locked") }
    end
    return prompts
end

-- ----------------------------------------------------------------------------
-- Drawing: the help line, the resize handles and the frame (the overlay, last)
-- ----------------------------------------------------------------------------
-- The prompts left-aligned from x: each button's picture (ZeD_PadGlyphs) 14u tall, or its
-- name in a box with the glyph setting on Keyboard/mouse or Off, then its label in F2.
-- Too long for the line: the leftmost go first (an item list's L3 / R3 lead the list).
local _pw, _pr, _pg = {}, {}, {}
-- each prompt's width as the line draws it (into _pw / _pr / _pg), and the whole line's
local function measurePrompts(prompts, pn)
    local T = ZeD.T
    local tm = ZeD.TM
    local f2, f5 = T.fontF2, T.fontF5
    local pic = T.px(14)
    local gap, between = T.px(4), T.px(8)
    local PG = ZeD.PadGlyphs
    local set = PG and PG.set(pn)
    local k = PG and PG.k(pic) or 1
    local total = 0
    for i = 1, #prompts do
        local pr = prompts[i]
        local label, gw, roles = nil, 0, false
        if type(pr) == "string" then
            label = pr
        else
            label = tostring(pr.label or "")
            roles = (set and (pr.pad or PG.roles(pr.glyph))) or false
            if roles then gw = PG.width(roles, k, set)
            else gw = math.max(pic, tm:MeasureStringX(f5, tostring(pr.glyph or "")) + T.px(4)) end
        end
        local wi = ((gw > 0) and (gw + gap) or 0) + ((label ~= "") and tm:MeasureStringX(f2, label) or 0)
        _pw[i], _pr[i], _pg[i] = wi, roles, gw
        total = total + wi + ((i > 1) and between or 0)
    end
    return total, k, set
end

-- For a window that hands in its own prompts with a note in front (getFooterPrompts; the Lifestyle workbench and
-- playlists put the reason A does nothing there): the room the note has, measured as the line measures, so a note cut
-- to it is never one the line drops. win's help line as drawn below (x0 .. maxX, no grow box hovered).
function ZeD.footerNoteRoom(win, prompts)
    local T = ZeD.T
    local grow = win.resizable and win.resizeWidgetHeight and win:resizeWidgetHeight() or 0
    local line = (win.width - grow - T.px(10)) - T.px(10)
    local used = (prompts and #prompts > 0) and (measurePrompts(prompts, win.playerNum) + T.px(8)) or 0
    return line - used
end

-- pn: the window's player, so a split-screen player's own pad names the pictures
local function drawPrompts(p, prompts, x, y, h, maxX, pn)
    local T = ZeD.T
    local tm = ZeD.TM
    local f2, f5 = T.fontF2, T.fontF5
    local pic = T.px(14)
    local gap, between = T.px(4), T.px(8)
    local n = #prompts
    local total, k, set = measurePrompts(prompts, pn)
    local PG = ZeD.PadGlyphs
    local first = 1
    while first < n and x + total > maxX do
        total = total - _pw[first] - between
        first = first + 1
    end
    if x + total > maxX then return end
    local fh2 = T.fontF2H or tm:getFontHeight(f2)
    local textY = y + math.floor((h - fh2) / 2)
    local bs, tc, td = T.borderS, T.text, T.textDim
    for i = first, n do
        local pr = prompts[i]
        local gw = _pg[i]
        if type(pr) == "string" then
            p:drawText(pr, x, textY, td.r, td.g, td.b, td.a or 1, f2)
        else
            if _pr[i] then
                PG.draw(p, _pr[i], x, y, h, k, set)
            else
                local g = tostring(pr.glyph or "")
                local gy = y + math.floor((h - pic) / 2)
                local fh5 = T.fontF5H or tm:getFontHeight(f5)
                p:drawRectBorder(x, gy, gw, pic, bs.a, bs.r, bs.g, bs.b)
                p:drawText(g, x + math.floor((gw - tm:MeasureStringX(f5, g)) / 2), gy + math.floor((pic - fh5) / 2), tc.r, tc.g, tc.b, tc.a or 1, f5)
            end
            local label = tostring(pr.label or "")
            if label ~= "" then p:drawText(label, x + gw + gap, textY, tc.r, tc.g, tc.b, tc.a or 1, f2) end
        end
        x = x + _pw[i] + between
    end
end

-- a grow box's three ridges (as ZeD.Atoms.drawResizeRidges) in a colour of their own;
-- mirror = the bottom-left corner's, the ridges running towards that corner
local function drawRidges(p, x, y, size, lt, la, mirror)
    local T = ZeD.T
    local dk = T.base
    local da = T.ridgeDarkA or 0.5
    local u = T.px(1)
    for i = 0, 2 do
        local off = T.px(i * 4)
        local x1 = x + size - T.px(4) - off
        local y1 = y + size - T.px(2)
        local x2 = x + size - T.px(2)
        local y2 = y + size - T.px(4) - off
        local steps = math.floor(math.max(math.abs(x2 - x1), math.abs(y2 - y1)) / u)
        -- (each line as one textured draw where it can, ZeD.Atoms.stairDots: the light dots, then the shadow's, the
        -- run of them inside the box; the two share a pixel only where a mirrored shadow dot lies on the light dot
        -- before it, and there the light was drawn first either way. Dec 6 2026, punch 292)
        local D = x2 - x1
        local lo, hi, run = nil, nil, true
        if steps > 0 and D == y1 - y2 then
            for s = 0, steps do
                local px = x1 + math.floor((x2 - x1) * s / steps)
                if mirror then px = 2 * x + size - px - u end
                local sx, sy = px + u, y1 + math.floor((y2 - y1) * s / steps) + u
                if sx > x and sx < x + size - u and sy < y + size - u then
                    if hi and hi < s - 1 then run = false end
                    lo = lo or s
                    hi = s
                end
            end
            local ox = mirror and (2 * x + size - x1 - u - D) or x1
            local A = ZeD.Atoms
            if run and A.stairDots and A.stairDots(p, ox, y1 - D, u, D, mirror, 0, steps, la, lt.r, lt.g, lt.b) then
                if lo then A.stairDots(p, ox + u, y1 - D + u, u, D, mirror, lo, hi, da, dk.r, dk.g, dk.b) end
                steps = 0   -- (drawn)
            end
        end
        if steps > 0 then
            for s = 0, steps do
                local px = x1 + math.floor((x2 - x1) * s / steps)
                local py = y1 + math.floor((y2 - y1) * s / steps)
                if mirror then px = 2 * x + size - px - u end
                p:drawRect(px, py, u, u, la, lt.r, lt.g, lt.b)
                local sx, sy = px + u, py + u
                if sx > x and sx < x + size - u and sy < y + size - u then
                    p:drawRect(sx, sy, u, u, da, dk.r, dk.g, dk.b)
                end
            end
        end
    end
end

-- the grow box (lit: its ridges in the accent, while its handle shows or it is dragged)
local function drawGrow(p, x, y, sz, lit, mirror)
    if not lit and not mirror then ZeD.Atoms.drawGrowBox(p, x, y, sz); return end
    local T = ZeD.T
    local bg, bs = T.surf2, T.borderS
    p:drawRect(x, y, sz, sz, bg.a or 1, bg.r, bg.g, bg.b)
    p:drawRectBorder(x, y, sz, sz, bs.a, bs.r, bs.g, bs.b)
    if lit then drawRidges(p, x, y, sz, T.accent, 1, mirror)
    else drawRidges(p, x, y, sz, T.textDim, T.ridgeLightA or 0.6, mirror) end
end

-- The help line: surface 2 with the structure line on top, then the controller's prompts
-- (gamepad) or the help words in F2 textDim (mouse), and the grow box at the right end
function ZeD_Window:_drawHelpLine(p, w, h, lit)
    -- The engine runs update() only every 100 ms, apart from drawing: a stamp made there was gone
    -- by the next frame drawn, and the line blinked between the window box's words and the status
    -- line. The boxes' hover (watched each frame, _watchBoxes) and what update() found
    -- (_updHelp, the Reader's) are stamped here instead.
    if not self._helpText then
        local uh = (self._wboxHover and ZeD.tr("UI_ZeD_WinMenu_Help"))
            or (self._closeHover and ZeD.tr("UI_ZeD_WinMenu_CloseHelp")) or self._updHelp
        if uh then ZeD.Help.set(self, uh) end
    end
    local text = ZeD.Help.take(self)   -- (taken every frame, so a stamp never outlives its frame)
    local T = ZeD.T
    local fH = self:footerHeight()
    local grow = self.resizable and self:resizeWidgetHeight() or 0
    -- with the controller in this window: the prompts, their words and their widths, as the last draw had them while the
    -- pad rests (DrawTape.lua's DT.still, for real at every press; Dec 22 2026: 0.6 to 0.75 ms of every redraw)
    if fH > 0 and not lit and not self.getFooterPrompts and DT and DT.still and self:_padInside() then
        local Fo = ZeD.Input.Focus
        local el = Fo.getFocusedElement and Fo.getFocusedElement(self)
        self._hlText = text
        DT.still(p, "prompts", ZeD_Window._drawPadLine, nil, false, true, text or "", el and (el.id or el) or "", fH, grow, self._bandY, self._bandH, self.footerWhenUsed)
        return
    end
    local prompts = (fH > 0) and self:_footerPrompts() or nil
    -- at rest (words or none, no prompts, no handle lit), last frame's draw played back, the grow box with it
    local hs = (DT and not DT.off and not lit and not (prompts and #prompts > 0))
        and DT.sheet(p, "help", text, T, w, h, fH, grow, self._bandY, self._bandH, self.footerWhenUsed) or nil
    local tp = hs and DT.get(hs, "help")
    if tp then DT.play(p, tp, 0); return end
    if hs then DT.start(p, 0) end
    self:_drawHelpStrip(p, w, h, lit, text, prompts, fH, grow)
    if hs then DT.stop(hs, "help") end
end

-- the help line while the controller is in the window, drawn for real (_drawHelpLine's DT.still; p: the overlay)
function ZeD_Window._drawPadLine(p)
    local win = p.win
    win:_drawHelpStrip(p, win:getWidth(), win:shownHeight(), nil, win._hlText, win:_footerPrompts(), win:footerHeight(),
        win.resizable and win:resizeWidgetHeight() or 0)
end

-- the help line's strip, its words or prompts, and the grow box (_drawHelpLine)
function ZeD_Window:_drawHelpStrip(p, w, h, lit, text, prompts, fH, grow)
    local T = ZeD.T
    if fH > 0 then
        local fY = h - fH
        local fw = frameW(T)
        local says = (prompts and #prompts > 0) or (text and text ~= "") or lit
        -- (QA's visual noise audit 9, Nov 20 2026: a strip with nothing to say is not drawn. It keeps its room, so
        -- nothing moves under the pointer, and wears the body's surface; a help line, the controller's prompts or
        -- a resize handle bring the strip back.)
        if not says then
            -- (under a button band, the main menu's, the band's own surface: the band runs to the foot)
            local bandEnd = self._bandY and self._bandH and (self._bandY + self._bandH)
            local under = bandEnd and math.abs(bandEnd - fY) <= T.px(2)
            -- (the director, Nov 22 2026: "It's not drawing the border lines in the footer when there is no hint":
            -- an empty strip is drawn as the strip, with its line, just without words; under a button band it stays
            -- the band's own surface, which already ends in its line)
            if under then
                ZeD.Surface.fill(p, 0, fY, w - grow, fH, "surf2")
            else
                ZeD.Surface.fill(p, 0, fY, w - grow, fH, "surf2")
                local bs0 = T.borderS
                p:drawRect(fw, fY, w - 2 * fw, T.hair, bs0.a, bs0.r, bs0.g, bs0.b)
            end
            if grow > 0 then drawGrow(p, w - grow, h - grow, grow, false, false) end
            return
        end
        ZeD.Surface.fill(p, 0, fY, w - grow, fH, "surf2")
        local bs = T.borderS
        p:drawRect(fw, fY, w - 2 * fw, T.hair, bs.a, bs.r, bs.g, bs.b)
        local x0 = (lit == "sw") and (grow + T.px(6)) or T.px(10)
        local maxX = w - grow - T.px(10)
        if prompts and #prompts > 0 then
            drawPrompts(p, prompts, x0, fY, fH, maxX, self.playerNum)
        else
            if lit then text = ZeD.tr("UI_ZeD_Window_ResizeHelp") end
            if text and maxX > x0 then
                local f2 = T.fontF2
                local d = T.textDim
                local fh2 = T.fontF2H or ZeD.TM:getFontHeight(f2)
                p:drawText(ZeD.Atoms.truncateText(text, f2, maxX - x0), x0, fY + math.floor((fH - fh2) / 2), d.r, d.g, d.b, d.a or 1, f2)
            end
        end
    end
    -- (the grow box goes with a folded help line: the pointer on the window brings both back)
    if grow > 0 and not (fH == 0 and self.footerWhenUsed) then drawGrow(p, w - grow, h - grow, grow, lit == "se", false) end
end

-- the handle of the edge the pointer rests on (or drags): a ridged grip in the accent at the
-- middle of the bottom edge or of a side, or the bottom-left corner's box (the bottom-right's
-- is the grow box, lit in _drawHelpLine); the frame's line on that edge is lit in drawFrameRect
local function drawHandle(win, p, w, h, lit)
    local T = ZeD.T
    local fw = frameW(T)
    local ac, dk, s2 = T.accent, T.base, T.surf2
    local da = T.ridgeDarkA or 0.5
    local hair = T.hair
    local len = T.px(GRIP_LEN)
    local sg, pad = T.px(3), T.px(2)
    if lit == "s" then
        local gx = math.floor((w - len) / 2)
        local yA = h - fw - T.px(2) - 2 * hair
        local yB = yA - sg
        p:drawRect(gx - pad, yB - pad, len + 2 * pad, h - fw - (yB - pad), 1, s2.r, s2.g, s2.b)
        p:drawRect(gx, yB, len, hair, 1, ac.r, ac.g, ac.b)
        p:drawRect(gx, yB + hair, len, hair, da, dk.r, dk.g, dk.b)
        p:drawRect(gx, yA, len, hair, 1, ac.r, ac.g, ac.b)
        p:drawRect(gx, yA + hair, len, hair, da, dk.r, dk.g, dk.b)
    elseif lit == "w" or lit == "e" then
        local top = win:titleBarHeight()
        local gy = top + math.floor((h - top - win:footerHeight() - len) / 2)
        local xA, xB
        if lit == "w" then xA = fw + T.px(1); xB = xA + sg
        else xB = w - fw - T.px(1) - 2 * hair; xA = xB - sg end
        p:drawRect(xA - pad + T.px(1), gy - pad, xB + 2 * hair - xA + 2 * pad - T.px(1), len + 2 * pad, 1, s2.r, s2.g, s2.b)
        p:drawRect(xA, gy, hair, len, 1, ac.r, ac.g, ac.b)
        p:drawRect(xA + hair, gy, hair, len, da, dk.r, dk.g, dk.b)
        p:drawRect(xB, gy, hair, len, 1, ac.r, ac.g, ac.b)
        p:drawRect(xB + hair, gy, hair, len, da, dk.r, dk.g, dk.b)
    elseif lit == "sw" then
        local sz = win:resizeWidgetHeight()
        drawGrow(p, 0, h - sz, sz, true, true)
    end
end

-- the frame: one rectangle around the whole window, its edge lit in the accent while that
-- edge's resize handle shows
local function drawFrameRect(p, w, h, lit)
    local T = ZeD.T
    local t = frameW(T)
    local bs, ac = T.borderS, T.accent
    p:drawRect(0, 0, w, t, bs.a, bs.r, bs.g, bs.b)
    local c = (lit == "s") and ac or bs
    p:drawRect(0, h - t, w, t, c.a or 1, c.r, c.g, c.b)
    c = (lit == "w") and ac or bs
    p:drawRect(0, t, t, h - 2 * t, c.a or 1, c.r, c.g, c.b)
    c = (lit == "e") and ac or bs
    p:drawRect(w - t, t, t, h - 2 * t, c.a or 1, c.r, c.g, c.b)
end

-- The overlay's draw (ZeD_WindowOverlay:render), after every other child of the window: the
-- help line, a resize handle, the frame, then the controller's focus mark from ZeD.Focus
-- (which may reach past the window's edge: nothing here clips it)
-- Windows whose close box was released in the last frame drawn: closed at the start of the next frame
-- (OnPreUIDraw), outside any window's render (_drawTop queues them)
ZeD_Window._closeSoon = ZeD_Window._closeSoon or {}
function ZeD_Window._closeQueued()
    local q = ZeD_Window._closeSoon
    if #q == 0 then return end
    ZeD_Window._closeSoon = {}
    for _, w in ipairs(q) do
        -- (a window whose close means something of its own, a prompt's close its No, says so in closeAction)
        local ok, err = pcall(function()
            if w:isVisible() then
                if w.closeAction then w:closeAction() else w:close() end
            end
        end)
        if not ok then ZeD.logOnce("ZeD_Window close box", err) end
    end
end
if Events and Events.OnPreUIDraw and not ZeD_Window._closeHooked then
    ZeD_Window._closeHooked = true
    Events.OnPreUIDraw.Add(function() ZeD_Window._closeQueued() end)
end

function ZeD_Window._drawTop(win)
    local p = win._zedOverlay
    if not p then return end
    local w, h = win:getWidth(), win:shownHeight()
    local shaded = win.isCollapsed or win.windowShaded
    local lit = (not shaded) and win._rzLit or nil
    win:_watchBoxes()   -- (every frame drawn: update() runs only every 100 ms)
    -- a pin's click acts on the frame it lands, the close box's at the start of the next frame (closed before the
    -- draw, not in it): in update() they waited up to 100 ms (pins 33 to 82 ms, the close box 0 to 110 ms, where
    -- the game's own closes the same frame: QA's 4K checks, Dec 7 2026). The window box still acts in update()
    local act = win._boxDo
    if act == "pin" or act == "pin:inv" or act == "pin:drawer" or act == "pin:both" then
        win._boxDo = nil
        if act == "pin" then win:setPinned(not win.pinned)
        elseif ZeD.Halves then ZeD.Halves.togglePin(win, act:sub(5)) end
    elseif act == "close" then
        win._boxDo = nil
        ZeD_Window._closeSoon[#ZeD_Window._closeSoon + 1] = win
    end
    if win._halves and ZeD.Halves and ZeD.Halves.frameRest then ZeD.Halves.frameRest(win) end   -- (a rolled half's rest and click, the same reason)
    if not shaded then
        win:_drawHelpLine(p, w, h, lit)
        if lit then drawHandle(win, p, w, h, lit) end
    end
    drawFrameRect(p, w, h, lit)
    local F = ZeD.Focus
    if F and F.drawOverlay then
        local ok, err = pcall(F.drawOverlay, p, win)
        if not ok then ZeD.logOnce("ZeD.Focus.drawOverlay", err) end
    end
end

-- The global accent back after this window's render cycle (also when the draw failed)
function ZeD_Window:_restoreAccent()
    -- (onto the table the swap was made on: a theme applied during the draw leaves ZeD.T a new table, which must
    -- not take this window's old values)
    local T = self._accentT or ZeD.T
    self._accentT = nil
    if self._savedAccent then
        local s = self._savedAccent
        T.accent       = s.accent
        T.accentBright = s.accentBright
        T.hover        = s.hover
        local rk = ZeD.READABLE_KEYS
        for i = 1, #rk do T[rk[i]] = s[rk[i]] end
        T.base = s.base; T.surf1 = s.surf1; T.surf2 = s.surf2
        T.surf3 = s.surf3; T.surf4 = s.surf4
        T.border = s.border; T.borderS = s.borderS
        T.text = s.text; T.textHead = s.textHead
        self._savedAccent = nil
    end
end

-- ----------------------------------------------------------------------------
-- Resizing: the bottom edge (height), the bottom corners (both; the bottom-left
-- moves the left edge and keeps the right one), the side edges (width). The
-- engine only reports a press inside the panel, so the zones lie inside the
-- window: the bottom 6u, the 22u corner squares (the bottom-right one is the
-- grow box), the outer 4u of each side below the title bar. The bottom edge
-- and the corners start a drag at once (nothing else there takes a press); a
-- side edge, where the tab strips, the container strips and the scrollbars
-- live, only once its handle shows, after the pointer has rested on it.
-- ----------------------------------------------------------------------------
-- the zone at (mx, my) in window coordinates: "s", "se", "sw", "w", "e" or nil
function ZeD_Window:_resizeZoneAt(mx, my)
    if not self.resizable or self.windowShaded or self.isCollapsed then return nil end
    local T = ZeD.T
    local w, h = self:getWidth(), self:getHeight()
    if mx < 0 or my < 0 or mx >= w or my >= h then return nil end
    local cz = self:resizeWidgetHeight()
    if my >= h - cz then
        if mx >= w - cz then return "se" end
        if mx < cz then return "sw" end
    end
    if my >= h - T.px(EDGE_B) then return "s" end
    if my >= self:titleBarHeight() then
        local e = T.px(EDGE_S)
        if mx < e then return "w" end
        if mx >= w - e then return "e" end
    end
    return nil
end

-- the zone a press at (mx, my) starts a resize from (a side edge only while its handle shows)
function ZeD_Window:_resizeStartZone(mx, my)
    local z = self:_resizeZoneAt(mx, my)
    if (z == "w" or z == "e") and self._rzLit ~= z then return nil end
    return z
end

function ZeD_Window:_startResize(mode)
    self._resizing = true
    self._resizeMode = mode
    self._resizeYOnly = (mode == "s")
    self._resizeRight = self:getX() + self:getWidth()   -- (the left edge moves; this one stays)
    -- (the Character and World windows keep a dragged width: ZeD.Halves.keepDrag)
    self._dragFromW, self._dragFromLost = self:getWidth(), self._drawerCapLost
    self._growBoxWasDown = true
    self.moving = false   -- kill any drag that started in onMouseDown
    self:setCapture(true)
    self:bringToTop()
end

--- Release resize state and capture. Called from multiple exit points.
function ZeD_Window:_stopResize()
    local mode = self._resizeMode
    self._resizing = false
    self._resizeYOnly = false
    self._resizeMode = nil
    self._growBoxWasDown = false
    self:setCapture(false)
    -- the handle stays lit while the pointer is still on that edge, and goes when it leaves
    if mode then self._rzZone = mode; self._rzSince = getTimestampMs() - REST_MS end
end

-- one step of the drag, from where the pointer is now; the minimums hold (Java's setWidth
-- clamps to minimumWidth too, and onResize runs after update and clamps again)
function ZeD_Window:_resizeStep()
    local T = ZeD.T
    local mode = self._resizeMode or "se"
    local ax, ay = self:getAbsoluteX(), self:getAbsoluteY()
    local mx, my = getMouseX(), getMouseY()
    local minW = self.minimumWidth or T.px(200)
    local minH = self.minimumHeight or T.px(120)
    if mode == "s" or mode == "se" or mode == "sw" then
        -- (the screen's edge first, the minimum last: a window parked within its minimum of the bottom)
        local _, screenH, _, screenT = ZeD.screenOf(self)
        local newH = math.min(my - ay, screenT + screenH - self:getY())
        newH = math.max(newH, minH)
        if newH ~= self:getHeight() then self:setHeight(newH) end
    end
    if mode == "se" or mode == "e" then
        local newW = math.max(mx - ax, minW)
        if newW ~= self:getWidth() then self:setWidth(newW) end
    elseif mode == "sw" or mode == "w" then
        local right = self._resizeRight or (self:getX() + self:getWidth())
        local mxp = mx - (ax - self:getX())   -- (the pointer in the coordinates the window's x is in)
        local newW = math.min(math.max(right - mxp, minW), right)
        if newW ~= self:getWidth() then self:setWidth(newW) end
        local nx = right - self:getWidth()
        if nx ~= self:getX() then self:setX(nx) end
    end
    -- Java anchor system propagates to children automatically.
end

-- the zone under the pointer, the rest before its handle shows, and a press that starts a drag
function ZeD_Window:_updateResize(down, fresh, mx, my)
    if not self.resizable or self.windowShaded or self.isCollapsed then
        if self._resizing then self:_stopResize() end
        self._rzLit, self._rzZone = nil, nil
        return
    end
    if self._resizing then
        -- Safety release: PZ's capture system can miss onMouseUp
        if down then
            self:_resizeStep()
            self._rzLit = self._resizeMode
            return
        end
        self:_stopResize()
    end
    local zone = self:pointerOn() and self:_resizeZoneAt(mx, my) or nil
    -- a fresh press (a button already held when the pointer arrived never starts one)
    if fresh and zone then
        local start = self:_resizeStartZone(mx, my)   -- (a side edge: lit last frame, before the press)
        if start then
            self:_startResize(start)
            self._rzLit = start
            return
        end
    end
    local now = getTimestampMs()
    if zone ~= self._rzZone then self._rzZone = zone; self._rzSince = now end
    if down then self._rzSince = now end   -- (only a rest with no button down shows a handle)
    self._rzLit = (zone and now - (self._rzSince or now) >= REST_MS) and zone or nil
end

function ZeD_Window:onMouseDown(x, y)
    if not self:getIsVisible() then return end

    -- If update() already claimed this click for resize, don't also start a drag
    if self._resizing then return true end

    -- An edge or a corner: start the resize here too (belt-and-suspenders with update(),
    -- since some child panels eat events)
    local start = self:_resizeStartZone(x, y)
    if start then
        self:_startResize(start)
        return true
    end

    -- the window box answers on release (update): a press on it neither drags the window
    -- nor counts towards a double-click
    local box = self:windowBoxRect()
    if box and x >= box.x and x < box.x + box.w and y >= box.y and y < box.y + box.h then return true end
    local pr = self:pinRect()
    if pr and x >= pr.x and x < pr.x + pr.w and y >= pr.y and y < pr.y + pr.h then return true end
    local lp = self._halves and ZeD.Halves and ZeD.Halves.pinRect(self, "left")
    if lp and x >= lp.x and x < lp.x + lp.w and y >= lp.y and y < lp.y + lp.h then return true end

    local tbH = self:titleBarHeight()
    if y < tbH and y > 0 then
        -- WindowShade: double-click title bar to collapse/expand.
        -- getTimestampMs() is available everywhere in PZ.
        local now = getTimestampMs()
        if self._lastTitleClick and (now - self._lastTitleClick) < 500 then
            -- Double-click detected — toggle WindowShade via the public method
            -- (shared with FocusManager's windowshade-on-stick path).
            self:setWindowShaded(not self.windowShaded)
            self._lastTitleClick = nil  -- reset so triple-click doesn't re-trigger
            self.moving = false
            return true
        end
        self._lastTitleClick = now
    end

    self.downX = x
    self.downY = y
    self.moving = true
    self:bringToTop()
    return true
end

function ZeD_Window:onMouseMove(dx, dy)
    if self._resizing then
        -- Safety: if mouse button released but we missed onMouseUp
        if not isMouseButtonDown(0) then
            self:_stopResize()
            return
        end
        self:_resizeStep()
        return
    end
    -- Inline drag (replaces ISCollapsableWindow super-call)
    if self.moving then
        self:setX(self.x + dx)
        self:setY(self.y + dy)
        self:bringToTop()
    end
end

function ZeD_Window:onMouseMoveOutside(dx, dy)
    if self._resizing then
        self:onMouseMove(dx, dy)
        return
    end
    if self.moving then
        self:setX(self.x + dx)
        self:setY(self.y + dy)
        self:bringToTop()
    end
end

function ZeD_Window:onMouseUp(x, y)
    if self._resizing then
        self:_stopResize()
        return true
    end
    self.moving = false
end

function ZeD_Window:onMouseUpOutside(x, y)
    if self._resizing then
        self:_stopResize()
        return true
    end
    self.moving = false
end

--- The screen a ZeD window opens, fits, drags and slides its drawers on: width, height, left, top (screen px; the
--- size comes first, since most callers want only that). w: the window, or a player number while the window is still
--- being built. One player: the whole screen. With split view on (ZeD.splitWindows), a window with a player number
--- (the Character and World windows set win.playerNum when built) has its player's part (ZeD.playerRect): player 1's
--- part shrinks when another player joins. Windows without one (the main menu's) keep the whole screen.
function ZeD.screenOf(w)
    if ZeD.splitWindows == true then
        local pn = (type(w) == "number") and w or (type(w) == "table" and w.playerNum) or nil
        if type(pn) == "number" then
            local x, y, pw, ph = ZeD.playerRect(pn)
            return pw, ph, x, y
        end
    end
    local core = getCore()
    return core:getScreenWidth(), core:getScreenHeight(), 0, 0
end

--- The left edge of a window's screen (ZeD.screenOf): where a window pushed left stops. 0 but in split view.
function ZeD.screenLeftOf(w)
    local _, _, x = ZeD.screenOf(w)
    return x
end

-- ---------------------------------------------------------------------------
-- Reset the windows to the default page-spread layout: "Reset this window"
-- and "Reset both windows" in the window menu, the Select wheel's Reset
-- windows (and the QA scripts). which: "char", "world", or nil for both. A
-- rolled side (WindowCurtain) comes back down first, so the reset starts
-- from the whole window. The spread sits in the middle of the screen the
-- windows live on (ZeD.screenOf: screenL, screenT its left and top).
-- ---------------------------------------------------------------------------
local function resetChar(charWin, defW, defH, gap, screenW, screenL, screenT)
    -- (columns side by side are closed first: their states stayed, and every press asked them. QA's lists-3)
    if ZeD_CharacterWindow.closeColumns then ZeD_CharacterWindow.closeColumns(charWin) end
    local S = ZeD.Settings
    local T = ZeD.T
    charWin.minimumWidth = defW  -- reset before setWidth (stale min from open drawer)
    charWin:setWidth(defW)
    charWin:setHeight(defH)
    charWin:setX(screenL + math.floor(screenW / 2) - defW - gap)
    charWin:setY(screenT)
    charWin._anchorRightEdge = charWin:getX() + defW
    -- (what the half-screen cap pushed or took before the reset is not owed to the reset's place: punch list 125)
    charWin._drawerCapPush = 0
    charWin._drawerCapLost = 0
    charWin._lastSetX = charWin:getX()
    charWin._preDrawerW = nil
    -- Reset saved settings: tab, drawer, accent
    charWin._activeTab = "loot"
    charWin._drawerOpen = false
    charWin._drawerEffW = 0
    charWin._prevEffW   = 0
    charWin._drawerMode = nil
    charWin._accentKey = nil
    if S then S.syncWindowAccent(charWin) end   -- the option, the next open and the saved copy follow
    -- Reset inventory drawer state (the two-drawer layout)
    charWin._invDrawerOpen    = true
    charWin._invDrawerEffW    = defW - T.px(36) - T.px(36)  -- invW = defW minus strips
    charWin._invDrawerTargetW = defW - T.px(36) - T.px(36)
    charWin._prevDesiredW     = nil
    charWin._baseInvW         = (defW - T.px(36) - T.px(36)) / (T.scale or 1)  -- _baseInvW is stored in design units (the window files T.px it at use)
    -- Clear MC
    charWin._mcSelected = {}
    charWin._mcColStates = {}
    charWin._mainVisible = true
    -- Clear persisted state so defaults apply on next load
    if charWin._playerObj then
        local md = charWin._playerObj:getModData()
        if md.ZeD_WinState then md.ZeD_WinState.char = nil end
    end
end

local function resetWorld(worldWin, defW, defH, gap, screenW, screenL, screenT)
    local S = ZeD.Settings
    local T = ZeD.T
    worldWin.minimumWidth = defW  -- reset before setWidth (stale min from open drawer)
    worldWin:setWidth(defW)
    worldWin:setHeight(defH)
    worldWin:setX(screenL + math.floor(screenW / 2) + gap)
    worldWin:setY(screenT)
    -- (no _anchorRightEdge: that is the Character window's, which keeps its right edge. This one keeps its left, and
    -- with an anchor from here its grid slid the window right as it hugged its cells)
    -- (what the half-screen cap pushed or took before the reset is not owed to the reset's place: a push kept from
    -- before was saved on top of the new x and given back when the next drawer closed, 4 px right at Deck size,
    -- punch list 125)
    worldWin._drawerCapPush = 0
    worldWin._drawerCapLost = 0
    worldWin._lastSetX = worldWin:getX()
    worldWin._preDrawerW = nil
    -- Back to Loot, as the Character window above and as a press on Loot does (the strip lights Loot and the
    -- Loot-only code, a container click opening Loot columns, runs again); the size is the reset's own, below,
    -- not the Loot press's snap width (QA B5-4)
    worldWin._activeTab = "loot"
    worldWin._tabUnder = nil
    worldWin._drawerOpen = false
    worldWin._drawerEffW = 0
    worldWin._prevEffW   = 0
    worldWin._drawerMode = nil
    worldWin._accentKey = nil
    if S then S.syncWindowAccent(worldWin) end
    -- Reset inventory drawer state (the two-drawer layout)
    worldWin._invDrawerOpen    = true
    worldWin._invDrawerEffW    = defW - T.px(36) - T.px(36)  -- invW = defW minus strips
    worldWin._invDrawerTargetW = defW - T.px(36) - T.px(36)
    worldWin._prevDesiredW     = nil
    worldWin._baseInvW         = (defW - T.px(36) - T.px(36)) / (T.scale or 1)  -- design units, as above
    -- Clear MC
    worldWin._mcSelected = {}
    worldWin._mainVisible = true
    -- Clear persisted state
    if worldWin._playerObj then
        local md = worldWin._playerObj:getModData()
        if md.ZeD_WinState then md.ZeD_WinState.world = nil end
    end
end

--- which: "char", "world" or nil for both; pn: whose pair (nil: the first player's).
function ZeD_Window.resetLayout(which, pn)
    local T = ZeD.T
    local screenW, screenH, screenL, screenT = ZeD.screenOf(pn or 0)
    local defW = math.min(T.px(444), math.floor(screenW * 0.5))   -- 36 + 372 + 36 design units, as a fresh open
    -- (narrower where a full card would shift the windows, as a fresh open: ZeD.Scale.fitInvW; the smaller of the
    -- two sides' room, so both fit)
    local gap0 = T.px(5)
    local fitU = ZeD.Scale and ZeD.Scale.fitInvW and ZeD.Scale.fitInvW(T,
        math.min(math.floor(screenW * 0.5), math.floor(screenW / 2) - gap0, screenW - math.floor(screenW / 2) - gap0), 72)
    if type(fitU) == "number" then defW = math.min(defW, T.px(36) + T.px(fitU) + T.px(36)) end
    local defH = math.min(T.px(420), screenH - T.px(80))
    local gap = T.px(5)  -- 5px each side = 10px total gap

    -- Position as page spread: character left, world right
    local charWin = (which ~= "world") and ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(pn) or nil
    local worldWin = (which ~= "char") and ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn) or nil
    for _, w in ipairs({ charWin or false, worldWin or false }) do
        if w and w._rolled and ZeD.Curtain and ZeD.Curtain.finishUnroll then ZeD.Curtain.finishUnroll(w) end
        -- (a drawer its half folded is forgotten: the reset's Loot is what gets saved, WindowHalves)
        if w and w._halves and ZeD.Halves then ZeD.Halves.forgetFold(w) end
        -- (a window rolled up by the hover comes down first, as goPair does, so the new height is not undone by the
        -- old preShadeHeight on the next hover) (beast W6)
        if w and w.windowShaded then w:setWindowShaded(false) end
    end
    if charWin then resetChar(charWin, defW, defH, gap, screenW, screenL, screenT) end
    if worldWin then resetWorld(worldWin, defW, defH, gap, screenW, screenL, screenT) end
    -- (a width the fit narrowed is saved as the usual 372 until the player resizes, as a fresh open: #150)
    local fitted = defW < T.px(444) and (defW - T.px(36) - T.px(36)) / (T.scale or 1) or nil
    for _, w in ipairs({ charWin or false, worldWin or false }) do
        if w then w._fitInvW, w._fitFromInvW = fitted, fitted and 372 or nil end
    end
    -- the controller's stops follow the reset to Loot (the stops of the tab that was
    -- showing stayed registered, and a Right from the strip landed on one not drawn)
    if charWin and ZeD_CharacterWindow.syncRing then ZeD_CharacterWindow.syncRing(charWin) end
    if worldWin and ZeD_WorldWindow.syncRing then ZeD_WorldWindow.syncRing(worldWin) end
end

-- "char" or "world" for the Character / World pair, nil for any other window (asked of this window's own player's
-- pair: another player's Character window is a pair window too; a window with no player number asks the first player's)
function ZeD_Window:pairKey()
    local cw = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(self.playerNum)
    if cw == self then return "char" end
    local ww = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(self.playerNum)
    if ww == self then return "world" end
    return nil
end

--- For a window that places itself every frame (the survival guide, the Messages window: the middle of
--- the player's screen): puts it at x, y until something else moves it (the player's drag, Go to saved
--- position); from then on it stays where it was put, kept wholly on the player's screen (l, t, sw, sh).
--- Centering every frame outright would take the window back to the middle the frame after any move.
--- Reset this window gives the window its own place again.
function ZeD_Window:placeSelf(x, y, l, t, sw, sh)
    local last = self._selfPlace
    local nx, ny = self:getX(), self:getY()
    if last and (nx ~= last.x or ny ~= last.y) then self._placeKept = true end
    if self._placeKept then
        x = math.max(l, math.min(nx, l + sw - self:getWidth()))
        y = math.max(t, math.min(ny, t + sh - self:getHeight()))
    end
    if nx ~= x then self:setX(x) end
    if ny ~= y then self:setY(y) end
    if not last then last = {}; self._selfPlace = last end
    last.x, last.y = self:getX(), self:getY()
end

-- "Reset this window": the Character or World window to its place in the default spread;
-- any other window back to where it first opened, at the size it opened at
function ZeD_Window:resetWindow()
    local k = self:pairKey()
    if k then ZeD_Window.resetLayout(k, self.playerNum); return end   -- (this window's player's spread)
    if self.windowShaded then self:setWindowShaded(false) end
    -- a window that places itself (placeSelf) takes its own place again
    self._selfPlace, self._placeKept = nil, nil
    local home = self._zedHome
    if not home then return end
    if self.resizable then
        self:setWidth(home.w)
        self:setHeight(home.h)
    end
    self:setX(home.x)
    self:setY(home.y)
end

-- the window menu under the window box (ZeD_WindowMenu.lua)
function ZeD_Window:openWindowMenu()
    local WM = ZeD.WindowMenu
    if not (WM and WM.open) then return end
    local ok, err = pcall(WM.open, self)
    if not ok then ZeD.logOnce("ZeD window menu", err) end
end

-- ---------------------------------------------------------------------------
-- The close box, the window box and the resize edges answer the raw mouse in
-- update(), with absolute coordinates: child panels can't eat these clicks,
-- and the engine's own mouse events are unreliable for nested children.
-- ---------------------------------------------------------------------------
-- No window above this one holds the pointer: the engine's own picking, as for a click.
-- (The main menu's windows answer for themselves: the desk's glass lies over them, ZeD_MMWindow)
-- That picking says no under anything that stands there, a see-through layer over the whole screen too: the first tour's,
-- whose steps ask for clicks on these windows, or a mod's overlay. The engine hands a click on past those, so they are
-- passed over here: the close box, the window box, the pins, the edges and the cards were dead under one. (Dec 22 2026,
-- c10-B3 and what its second reader found)
function ZeD_Window:pointerOn()
    if self:isMouseOver() then return true end
    local mx, my = getMouseX(), getMouseY()
    local x, y = self.x, self.y
    if self.parent or not (x and mx >= x and my >= y and mx < x + self.width and my < y + self.height) then return false end
    local me, ui = self.javaObject, UIManager.getUI()
    for i = ui:size() - 1, 0, -1 do   -- (the last is drawn on top)
        local el = ui:get(i)
        if el == me then return me:isVisible() end   -- (hidden with the whole interface, it is still in the list: QA's click-1)
        if el:isVisible() then
            local ex, ey = mx - el:getX(), my - el:getY()
            local h, most = el:getHeight(), el:getMaxDrawHeight()   -- (-1: drawn whole)
            if most >= 0 and most < h then h = most end
            -- (one with parts of its own may take the click with them: it counts as standing there)
            if ex >= 0 and ey >= 0 and ex < el:getWidth() and ey < h
                and not (el.isConsumeMouseEvents and not el:isConsumeMouseEvents() and el:getControls():size() == 0) then
                return false
            end
        end
    end
    return false
end

-- The close box and the window box. These controls poll the raw mouse, so each one has to
-- tell a press that began on it from a button that was already down when the pointer
-- arrived (a drag released over the close box) and from a press that landed on another
-- window drawn above this one: they arm on the frame the button went down only, while
-- pointerOn says no window above holds the pointer. The engine runs update() only every
-- 100 ms (its UI tick, 42.22), so a quick click could fall between two updates and the box
-- missed it: the boxes are watched on every frame
-- drawn too (_drawTop), and what a release on them asks for waits in _boxDo for update(),
-- so a window never closes and a menu never opens in the middle of a draw.
function ZeD_Window:_watchBoxes()
    local down = isMouseButtonDown(0)
    local mx = getMouseX() - self:getAbsoluteX()
    local my = getMouseY() - self:getAbsoluteY()
    -- (Dec 21 2026, the steady frame: every box here is in the title bar. With no button held and the pointer off
    -- the bar, one pass puts every hover and waiting press out; after it there is nothing to watch until the pointer
    -- comes back or a button goes down. It ran whole about three times a drawn frame for each window.)
    local idle = not down and (my < 0 or my > self:titleBarHeight() or mx < 0 or mx > self:getWidth())
    if idle and self._boxIdle then return end
    self._boxIdle = idle
    local fresh = down and not self._boxPrevDown
    self._boxPrevDown = down

    -- Close box hit-testing (absolute coords, same pattern as grow box)
    if self._closeBtnRect and not self._closeOnRod then
        local cb = self:closeRect()
        local inside = ZeD.Atoms.inCloseBox(cb, mx, my)   -- (the pop-outs' close boxes test the same way: AtomExtensions)
        if inside and not self:pointerOn() then inside = false end
        self._closeHover = inside
        if down then
            if fresh and inside then self._closeWasDown = true end
        elseif self._closeWasDown then
            self._closeWasDown = false
            if inside then self._boxDo = "close" end
        end
    end

    -- The window box: a press and release on it pulls its menu down
    local box = self:windowBoxRect()
    if box then
        local inside = mx >= box.x and mx < box.x + box.w and my >= box.y and my < box.y + box.h
        if inside and not self:pointerOn() then inside = false end
        self._wboxHover = inside
        if down then
            if fresh and inside then self._wboxWasDown = true end
        elseif self._wboxWasDown then
            self._wboxWasDown = false
            if inside then self._boxDo = "menu" end
        end
    else
        self._wboxHover = false
    end
    local pr = self:pinRect()
    if self._halves and ZeD.Halves then
        ZeD.Halves.watch(self, mx, my, down, fresh)   -- (both halves' pins)
    elseif pr then
        local inside = mx >= pr.x and mx < pr.x + pr.w and my >= pr.y and my < pr.y + pr.h
        if inside and not self:pointerOn() then inside = false end
        self._pinHover = inside
        if inside then self._updHelp = ZeD.tr(self.pinned and "UI_ZeD_Win_HelpUnpin" or "UI_ZeD_Win_HelpPin") end
        if down then
            if fresh and inside then self._pinWasDown = true end
        elseif self._pinWasDown then
            self._pinWasDown = false
            if inside then self._boxDo = "pin" end
        end
    else
        self._pinHover = false
    end
    -- the title's own words in the help line while the pointer rests on it or its status pixel
    -- (self._titleHelp: the Character window's "Health: 63%")
    local th = self._titleHelp
    if th and self._titleHitR and my >= 0 and my < self:titleBarHeight() and mx >= self._titleHitL
        and mx < self._titleHitR and self:pointerOn() then
        self._updHelp = th
    end
end

function ZeD_Window:update()
    ISPanel.update(self)
    self._updHelp = nil   -- (the help line stamps it on each frame drawn: _drawHelpLine)

    self:_watchBoxes()
    local act = self._boxDo
    self._boxDo = nil
    if act == "close" then
        -- a window whose close means something of its own (a prompt's close is its No)
        -- says so in closeAction; any other window just closes
        if self.closeAction then self:closeAction() else self:close() end
        return
    elseif act == "menu" then
        self:openWindowMenu()
    elseif act == "pin" then
        self:setPinned(not self.pinned)
    elseif (act == "pin:inv" or act == "pin:drawer" or act == "pin:both") and ZeD.Halves then
        ZeD.Halves.togglePin(self, act:sub(5))
    end
    self:_autoCollapse()

    -- The resize edges and corners (resizable windows only): `fresh` is the update the
    -- button went down, as for the boxes
    local down = isMouseButtonDown(0)
    local fresh = down and not self._uiPrevDown
    self._uiPrevDown = down
    local mx = getMouseX() - self:getAbsoluteX()
    local my = getMouseY() - self:getAbsoluteY()
    self:_updateResize(down, fresh, mx, my)
end

function ZeD_Window:setTitleStats(stats)
    self.titleStats = stats or {}
end

function ZeD_Window:getBodyY()
    return self:titleBarHeight()
end

function ZeD_Window:getBodyHeight()
    return self.height - self:titleBarHeight() - self:footerHeight()
end

function ZeD_Window:close()
    self:setVisible(false)
end

-- ============================================================================
-- JOYPAD DISPATCH
-- ============================================================================
-- ZeD_Window derives from ISPanel directly (NOT from ZeD_Panel), so it needs
-- its own copy of the joypad stubs — inheritance from ZeD_Panel's stubs
-- doesn't reach here. The engine duck-types joypad dispatch: it calls these
-- method names on whatever joypadData.focus points at, without requiring
-- ISPanelJoypad inheritance.
--
-- Each stub gates on "is this window the focused one per FocusManager?"
-- and hands the press to the central dispatcher (Input/FocusManager.lua),
-- which turns buttons into actions and routes them to the focused element.
-- ============================================================================

function ZeD_Window:onJoypadDown(button, joypadData)
    -- (Nov 14 2026, punch list 187: Start pauses with a ZeD window holding the pad, as the game's own windows do;
    -- the game routes every button to the focused window, and ZeD's dispatcher has no action for Start)
    -- (the one helper every pad holder calls: ZeD.padStart, ZeD_Panel.lua, punch list 263)
    if ZeD.padStart and ZeD.padStart(button, joypadData, self.playerNum) then return end
    -- (Nov 14 2026, punch list 184: a game cursor up (Place item, a build) while this window holds the pad: the
    -- press is the cursor's, and the windows roll up as the game's inventory does)
    local F = ZeD and ZeD.Input and ZeD.Input.Focus
    local pn = joypadData and joypadData.player
    if F and F.passToCursor and type(pn) == "number" and F.passToCursor(pn, button, joypadData) then return end
    -- (punch list 212: a press left on this window while the pair's other window holds the pad is that window's)
    local to = F and F.padTarget and F.padTarget(self, joypadData)
    if to then F.dispatchJoypadDown(to, button, joypadData) end
end

function ZeD_Window:onJoypadDirUp(joypadData)
    local F = ZeD and ZeD.Input and ZeD.Input.Focus
    local to = F and F.padTarget and F.padTarget(self, joypadData)
    if to then F.dispatchJoypadDir(to, "up", joypadData) end
end

function ZeD_Window:onJoypadDirDown(joypadData)
    local F = ZeD and ZeD.Input and ZeD.Input.Focus
    local to = F and F.padTarget and F.padTarget(self, joypadData)
    if to then F.dispatchJoypadDir(to, "down", joypadData) end
end

function ZeD_Window:onJoypadDirLeft(joypadData)
    local F = ZeD and ZeD.Input and ZeD.Input.Focus
    local to = F and F.padTarget and F.padTarget(self, joypadData)
    if to then F.dispatchJoypadDir(to, "left", joypadData) end
end

function ZeD_Window:onJoypadDirRight(joypadData)
    local F = ZeD and ZeD.Input and ZeD.Input.Focus
    local to = F and F.padTarget and F.padTarget(self, joypadData)
    if to then F.dispatchJoypadDir(to, "right", joypadData) end
end


-- ============================================================================
-- O6: CONTEXT MENU — MOVED TO ITS OWN FILE
-- ============================================================================
-- The original O6 was a small vertical dropdown used briefly for internal
-- ZeD menus (the theme picker and the like); when nothing called it any more
-- it was removed. The ZeD_ContextMenu class name now belongs to the unified
-- strip menu organism in its own file:
-- 42/media/lua/client/ZeD/ZeD_ContextMenu.lua.
