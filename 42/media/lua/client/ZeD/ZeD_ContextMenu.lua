-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ContextMenu.lua
-- ============================================================================
-- ZeD_ContextMenu — the right-click menu as one horizontal icon strip. Client
-- organism. Serves mouse RMB AND gamepad, identically; the other look, the
-- list, is ZeD_ContextList (the ZeD option "Context menu" picks). This file
-- owns render + input routing + open/close lifecycle + settle-timer
-- management.
--
-- Assembly stack (top → bottom; flipped when the click is near the top edge):
--   info bubble (action name headline, body and state rows; downward pointer)
--     ▼
--   [bumper] [chev?] [strip] [chev?] [bumper]      — strip row, flow
--     ▲
--   the click target itself (the cursor rests just under the strip)
--
-- The organism delegates all pixel work to molecules (drawContextStrip,
-- drawContextBumpers, drawContextBalloon). This file is pure state + routing
-- + layout math.
-- ============================================================================

require "ISUI/ISPanel"
require "ZeD/ZeD_Panel"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
require "ZeD/ContextMenuRegistry"

ZeD_ContextMenu = ZeD_Panel:derive("ZeD_ContextMenu")

-- ============================================================================
-- CONSTRUCTION
-- ============================================================================
--   player:       0-3 for split-screen
--   anchorMode:   "cursor" (mouse RMB — use explicit x,y) or "dock" (gamepad —
--                 compute bottom-center of player screen)
--   anchorX/Y:    only used when anchorMode == "cursor"
--   target:       the world object(s) or inventory item(s) the menu acts on
--                 (passed through to ActionDef callbacks)
--   actionTree:   array of ActionDefs from ContextMenuRegistry.buildActionsFromVanilla
--   vanillaMenu:  reference to the hidden vanilla ISContextMenu (for bookkeeping)
-- ============================================================================
function ZeD_ContextMenu:new(player, anchorMode, anchorX, anchorY, target, actionTree, vanillaMenu)
    local T = ZeD.T
    -- Seed with generous size; we recompute in _layout every frame
    local o = ZeD_Panel:new(0, 0, T.px(400), T.px(240))
    setmetatable(o, self)
    self.__index = self

    o.player      = player or 0
    o.anchorMode  = anchorMode or "cursor"
    o._anchorX    = anchorX or 0
    o._anchorY    = anchorY or 0
    o.vanillaMenu = vanillaMenu

    -- Core state
    o._ctx = {
        open        = false,
        target      = target,
        actions     = actionTree or {},   -- top-level ActionDef array
        path        = {},                  -- parent raw indices; empty = top level
        selected    = 1,                   -- 1-based index into currentItems()
        pos         = 1,                   -- 1-based index into trackItems (truncating)
        truncating  = false,
        items       = nil,                 -- current visible items (cached each _layout)
        trackItems  = nil,                 -- 1 or 3 copies; ref-shared with items
        trackOriginX = 0,                  -- animated pixel offset
        pinnedIds   = ZeD.ContextMenu.Registry.getPinnedIds() or {},
        currentDef  = nil,                 -- resolved selected ActionDef (for balloon etc.)
        parentDef   = nil,                 -- parent ActionDef when in submenu
    }

    -- Animation state — eased over time as the drawers are, but on timestamps
    -- (getTimestampMs progress), not the drawers' per-frame dt accumulator.
    -- All these must start as numbers; _layout uses them in arithmetic on the
    -- very first frame before any target-change detection can initialize them.
    o._animFromOriginX = 0
    o._animToOriginX   = 0
    o._animStartMs     = 0
    o._animFromLabelX  = 0
    o._animToLabelX    = 0
    o._animFromStripW  = 0
    o._animToStripW    = 0
    o._currentOriginX  = 0
    o._currentLabelX   = 0
    o._currentStripW   = 0

    -- Settle timer for the triple-render carousel
    o._settleAt        = nil   -- timestamp or nil
    o._suppressFrames  = 0     -- int; skip animation interpolation for N frames

    -- Vertical flip flag — when the click is too close to the top of the
    -- screen for the bubble to fit above the strip, we flip: strip below
    -- cursor, bubble below strip with an upward pointer. Set in
    -- _positionAssembly based on cursor Y vs bubble max height.
    o._flipped = false

    -- The game's menu whose option is lit (Registry.highlight)
    o._hlMenu = nil

    -- Input state
    o._hoveredId     = nil    -- for visual hover (currently tracks last moved-over zone)
    o._pressedId     = nil    -- which bumper/chev is currently mouse-pressed (for visual depress)
    o._joyfocus      = false  -- gamepad controlling the menu

    -- Cached layout rectangles — updated each prerender, read by input routing
    o._layoutCache = {
        stripX = 0, stripY = 0, stripW = 0, stripH = 0,
        cardX = 0, cardY = 0, cardW = 0, cardH = 0,
        balloonX = 0, balloonY = 0, balloonW = 0, balloonH = 0,
        assemblyLeft = 0, assemblyRight = 0,
    }

    return o
end

-- ============================================================================
-- LIFECYCLE
-- ============================================================================

function ZeD_ContextMenu:initialise()
    ZeD_Panel.initialise(self)
end

function ZeD_ContextMenu:open()
    self._ctx.open = true
    -- The menu's best guess is the selection it opens on (Overrides/ContextMenu.lua sets _zedGuessIdx; smart menu,
    -- the director, Nov 24 2026)
    local g = self._zedGuessIdx
    if g and g >= 1 and g <= #self._ctx.actions then self._ctx.selected = g end
    -- Initial track build + layout seeding
    self:_rebuildTrack()
    -- Position the panel based on anchor mode
    self:_positionAssembly()
    -- Gamepad prep (all wrapped — these globals may not exist in every build)
    if JoypadState and JoypadState.players and JoypadState.players[self.player + 1] then
        self._joyfocus = true
        pcall(function()
            if setJoypadIgnoreAimUntilCentered then
                setJoypadIgnoreAimUntilCentered(self.player, true)
            end
        end)
        pcall(function()
            if setJoypadFocus then setJoypadFocus(self.player, self) end
        end)
    end
    -- where the player stood when it opened (update: walking away closes it, punch list 220)
    local p = getSpecificPlayer and getSpecificPlayer(self.player)
    local okAt, at = pcall(function() return { x = p:getX(), y = p:getY(), z = p:getZ(), veh = p:getVehicle() } end)   -- (veh: the car it sits in, or nil; beast W12)
    self._openAt = (p and okAt) and at or nil
    -- the pointer's place at open: hover only takes the selection once it moves from here (beast W14)
    local okMx, mx0, my0 = pcall(function() return self:getMouseX(), self:getMouseY() end)
    if okMx then self._lastMx, self._lastMy = mx0, my0 end
    self:setWantKeyEvents(true)
    -- (split view: the menu of player 2 to 4 draws in that player's own theme, PlayerTheme.lua)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(self) end
    self:addToUIManager()
    -- setAlwaysOnTop doesn't exist on ISPanel; bringToTop is the right call.
    pcall(function() self:bringToTop() end)
end

function ZeD_ContextMenu:close()
    self._ctx.open = false
    ZeD.ContextMenu.Registry.highlight(self, nil)   -- the outline goes with the menu
    -- Hand the pad back: to what opened the menu (its origin: the belt, the car radio's CD list ...), else to
    -- FocusManager's tracked window so gamepad dispatch resumes after the menu. Without this, engine focus stays
    -- nil and D-pad goes nowhere until a new window is opened. An option that gave the pad to something new (a
    -- prompt, the keyboard) keeps it there. (Nov 14 2026, punch list 228c: Focus.menuClosed; the menu used to
    -- clear the pad and hand it only to the window.)
    -- Defensive nil-check chain: context menu loads before FocusManager in
    -- alphabetical order, so ZeD.Input.Focus may not exist yet on first load.
    local Fo = ZeD and ZeD.Input and ZeD.Input.Focus
    if Fo and Fo.menuClosed then
        Fo.menuClosed(self, self.player)   -- (the menu's own player's pad)
    else
        if self._joyfocus and setJoypadFocus then pcall(setJoypadFocus, self.player, nil) end
        if Fo and Fo.reclaimEngineFocus then Fo.reclaimEngineFocus(self.player) end
    end
    self._joyfocus = false

    -- CRITICAL: do NOT removeFromUIManager on the vanilla menu. It's a cached
    -- per-player singleton (getPlayerContextMenu); removing it breaks the
    -- clear() + prerender re-capture pipeline on every subsequent RMB. We
    -- hide it and clear our spawn marker so the next clear() cycle
    -- will trigger a fresh ZeD organism on the next prerender frame.
    if self.vanillaMenu then
        pcall(function() self.vanillaMenu:setVisible(false) end)
        self.vanillaMenu._zedSpawned = false
        self.vanillaMenu._zedMenu    = nil
    end
    self:removeFromUIManager()
end

-- ============================================================================
-- LAYOUT — computes assembly anchor, strip rect, bumper rects, card, balloon.
-- Runs each prerender so it tracks anchor changes (player screen moves in
-- split-screen, etc.) and picks up fresh T.ctx every frame.
-- ============================================================================

-- Assemble the current visible list, including synthetic Back cell at pos 0
-- when we're inside a submenu.
function ZeD_ContextMenu:_currentItems()
    if #self._ctx.path == 0 then
        return self._ctx.actions
    end
    local node = self._ctx.actions
    for _, p in ipairs(self._ctx.path) do
        node = node[p].children
    end
    local list = { {
        id = "__back", name = ZeD.tr("UI_ZeD_CtxMenu_Back"), isBack = true,
        category = "NAV",
        body = ZeD.tr("UI_ZeD_CtxMenu_BackBody"),
        disabled = function() return false end,
        stateKind = function() return "ok" end,
        state = function() return "" end,
    } }
    for _, def in ipairs(node) do list[#list + 1] = def end
    return list
end

function ZeD_ContextMenu:_currentParent()
    if #self._ctx.path == 0 then return nil end
    local node = self._ctx.actions
    for i = 1, #self._ctx.path - 1 do node = node[self._ctx.path[i]].children end
    return node[self._ctx.path[#self._ctx.path]]
end

function ZeD_ContextMenu:_parentChain()
    local chain = {}
    if #self._ctx.path == 0 then return chain end
    local node = self._ctx.actions
    for i, p in ipairs(self._ctx.path) do
        chain[#chain + 1] = node[p].name
        if i < #self._ctx.path then node = node[p].children end
    end
    return chain
end

-- Rebuild the triple-concat track when items change (open, drill, pop).
-- Items are ref-shared, not deep-copied — cheap.
function ZeD_ContextMenu:_rebuildTrack()
    local items = self:_currentItems()
    self._ctx.items = items
    local N = #items
    local ctx = ZeD.T.ctx
    self._ctx.truncating = N > ctx.maxVisible
    if self._ctx.truncating then
        local track = {}
        for copy = 1, 3 do
            for _, def in ipairs(items) do track[#track + 1] = def end
        end
        self._ctx.trackItems = track
        -- Start selection in the middle copy
        self._ctx.pos = N + self._ctx.selected
    else
        self._ctx.trackItems = items
        self._ctx.pos = self._ctx.selected
    end
    -- Reset animation anchors so we don't slide from a stale position
    self._suppressFrames = 1   -- (the field _layout reads; the old _animSuppressFrames was never read, beast W15)
end

-- Compute the animated strip origin, label X, strip width. Writes results
-- into _layoutCache and advances the lerp.
function ZeD_ContextMenu:_layout(T)
    local ctx = T.ctx
    local items = self._ctx.items
    local N = #items
    local visibleCount = math.min(N, ctx.maxVisible)
    local innerW = visibleCount * ctx.cellW + math.max(0, visibleCount - 1) * ctx.gap
    local drilled = #self._ctx.path > 0
    local topBorder = drilled and ctx.drilledBorderTop or T.px(1)
    local housingW = innerW + T.px(1) * 2   -- 1px left + right border, same as drawContextStrip
    local housingH = ctx.cellH + topBorder + T.px(1)

    -- Target values for interpolation
    local targetOriginX
    local step = ctx.cellW + ctx.gap
    local slot = self:_anchorSlot(visibleCount)
    if self._ctx.truncating then
        -- The window holds whole cells (punch list 133: it used to centre the anchor cell, which with an even count
        -- left half a cell at each end): the anchor (pos) sits in slot `slot`, the cells before it fill the left
        self._ctx.firstVisible = self._ctx.pos - slot
        targetOriginX = -((self._ctx.firstVisible - 1) * step)
    else
        targetOriginX = 0
    end

    -- Label X (panel-local), from the strip interior's left edge: the anchor's slot in truncating mode, the cell
    -- itself otherwise
    local labelTargetX = T.px(1) + (self._ctx.truncating and slot or (self._ctx.selected - 1)) * step + ctx.cellW / 2

    -- Kick a new animation if targets changed
    if self._animToOriginX ~= targetOriginX then
        self._animFromOriginX = self._currentOriginX or targetOriginX
        -- A step on every frame restarts the slide from where it is drawn, so the picture falls ever further
        -- behind its target and runs off the three copies (empty cells). Keep it within a few cells of the
        -- target; the slide then starts at most that far away (QA B7-2)
        local maxGap = 3 * step
        if self._animFromOriginX < targetOriginX - maxGap then
            self._animFromOriginX = targetOriginX - maxGap
        elseif self._animFromOriginX > targetOriginX + maxGap then
            self._animFromOriginX = targetOriginX + maxGap
        end
        self._animToOriginX   = targetOriginX
        self._animStartMs     = getTimestampMs()
    end
    if self._animToStripW ~= innerW then
        self._animFromStripW = self._currentStripW or innerW
        self._animToStripW   = innerW
        self._animStartMs    = getTimestampMs()
    end

    -- Interpolate (ZeD drawer style — timestamp-based progress)
    local progress
    local justSuppressed = false
    if self._suppressFrames and self._suppressFrames > 0 then
        -- Skip animation for one frame after a silent settle teleport
        progress = 1.0
        self._suppressFrames = self._suppressFrames - 1
        justSuppressed = true
    else
        local elapsed = getTimestampMs() - self._animStartMs
        progress = math.min(1.0, elapsed / ctx.animMs)
    end
    -- Cubic ease-out
    local p = 1 - (1 - progress) * (1 - progress) * (1 - progress)
    self._currentOriginX = self._animFromOriginX + (self._animToOriginX - self._animFromOriginX) * p
    self._currentStripW  = self._animFromStripW  + (self._animToStripW  - self._animFromStripW)  * p
    self._ctx.trackOriginX = math.floor(self._currentOriginX + 0.5)

    -- When suppress just fired (silent carousel teleport), collapse the
    -- from/to ranges so subsequent frames — which use timestamp-based progress
    -- restart at ~0 immediately after the kick — don't interpolate BACK toward
    -- the pre-teleport anchor. Without this, a LEFT press at the first item
    -- slides one cell, snaps to the middle copy, then visibly shuffles back
    -- ~92% of the way on the next frame as the easing restarts from `from`.
    if justSuppressed then
        self._animFromOriginX = self._animToOriginX
        self._animFromStripW  = self._animToStripW
    end

    -- Now that strip width is settled, compute assembly positions.
    -- Assembly is centered horizontally inside our panel.
    -- Total row width includes bumpers + gutters + optional chevrons.
    local gutter = ctx.gutter
    local totalRowW = housingW + gutter * 2 + ctx.bumperMinW * 2
    if self._ctx.truncating then
        totalRowW = totalRowW + (ctx.chevW + gutter) * 2
    end

    local panelCenterX = math.floor(self.width / 2)
    -- Strip Y in panel-local space is set by _positionAssembly (varies by
    -- flip direction). Default to 160 if positioning hasn't run yet.
    local stripY = self._stripYLocal or T.px(160)
    local stripX = panelCenterX - math.floor(housingW / 2)

    -- Now resolve labelX properly
    labelTargetX = stripX + labelTargetX
    if self._animToLabelX ~= labelTargetX then
        self._animFromLabelX = self._currentLabelX or labelTargetX
        self._animToLabelX   = labelTargetX
        self._animStartMs    = getTimestampMs()
    end
    self._currentLabelX = self._animFromLabelX + (self._animToLabelX - self._animFromLabelX) * p
    if justSuppressed then
        self._animFromLabelX = self._animToLabelX
    end

    -- Target card + balloon positions (static-centered, flow below strip)
    local cardY = stripY + housingH + ctx.targetCardMarginV

    -- Populate the layout cache for input routing
    local cache = self._layoutCache
    cache.stripX = stripX
    cache.stripY = stripY
    cache.stripW = housingW
    cache.stripH = housingH
    cache.innerW = innerW
    cache.innerX = stripX + T.px(1)
    cache.innerY = stripY + topBorder
    cache.labelX = math.floor(self._currentLabelX + 0.5)
    cache.labelY = stripY - ctx.labelMarginV + T.px(4)  -- rough label top (molecule computes exact)
    cache.cardY  = cardY
    cache.assemblyLeft  = panelCenterX - math.floor(totalRowW / 2)
    cache.assemblyRight = panelCenterX + math.floor(totalRowW / 2)

    -- Resolve currentDef from selection for balloon rendering downstream
    local idx = self._ctx.selected
    if idx >= 1 and idx <= #items then
        self._ctx.currentDef = items[idx]
    else
        self._ctx.currentDef = nil
    end
    self._ctx.parentDef = self:_currentParent()
end

-- ============================================================================
-- RENDER — sequence: strip → bumpers → label → target card → balloon
-- ============================================================================

function ZeD_ContextMenu:prerender()
    if not self._ctx.open then return end
    local T = ZeD.T
    local M = ZeD.Molecules

    -- Refresh visible items in case child lists changed (unusual but possible)
    -- (inside a submenu that is a new list of every cell; while the same rows are open and their count is the same the
    -- list on hand is kept. Dec 22 2026: a recipe submenu holds 1,000)
    local node = self._ctx.actions
    for _, p in ipairs(self._ctx.path) do node = node[p].children end
    if #self._ctx.path == 0 or self._itemsOf ~= node or self._itemsN ~= #node or self._itemsCur ~= self._ctx.items then
        self._ctx.items = self:_currentItems()
        self._itemsOf, self._itemsN, self._itemsCur = node, #node, self._ctx.items
    end

    -- Clear + rebuild hit zones from scratch this frame (ZeD convention)
    self:clearHitZones()

    -- Compute layout
    self:_layout(T)

    -- DRAW ORDER — strip first so bumpers can overlap edge decoration cleanly
    local cache = self._layoutCache
    M.drawContextStrip(self, cache.stripX, cache.stripY, self._ctx, T)

    -- Bumpers + chevrons (conditional)
    M.drawContextBumpers(self, cache.stripX, cache.stripY, cache.stripW, cache.stripH,
                          self._ctx.truncating, self._pressedId, T)

    -- The info bubble above the strip: one piece of chrome with a downward
    -- pointer — the action name is the headline, body and state rows append
    -- below it when they have content.
    --
    -- No target card between strip and bubble: right-clicking already shows
    -- you what you clicked on (the cursor sits below the strip on the click
    -- target).
    local def = self._ctx.currentDef
    local target = self._ctx.target

    local labelText = (def and def.name) or ""
    local rawBody   = def and def.body
    local rawState  = (def and def.state) and def.state(target) or nil
    local stateKind = (def and def.stateKind) and def.stateKind(target) or "ok"
    local parentChain = self:_parentChain()

    -- The balloon points at the selected cell: above the strip, its tail at the
    -- cell; with no room above (the strip flipped near the screen's top), under
    -- the strip with the tail up. It never covers the strip.
    local bubbleCenterX = cache.stripX + math.floor(cache.stripW / 2)
    local cell = self:_selectedCellRect(cache)
    local bs = self._bubbleState
    if not bs then bs = { anchor = {} }; self._bubbleState = bs end
    bs.labelText   = labelText
    bs.parentChain = parentChain
    bs.bodyText    = rawBody or ""
    bs.bodyRich    = def and def.bodyRich or nil
    bs.pic         = def and def.bodyRich and def.tipTex or nil
    bs.stateText   = rawState or ""
    bs.stateKind   = stateKind
    bs.isSubmenu   = #self._ctx.path > 0
    bs.pointerDir  = self._flipped and "up" or "down"
    bs.anchor.x, bs.anchor.y, bs.anchor.w, bs.anchor.h = cell.x, cell.y, cell.w, cell.h
    bs.below       = cache.stripY + cache.stripH
    bs.key         = def and ("ctx:" .. tostring(def)) or "ctx:none"
    local balW, balH, balX, balY = 0, 0, 0, 0
    if labelText ~= "" then balW, balH, balX, balY = M.drawContextBalloon(self, bubbleCenterX, cache.stripY, bs, T) end
    cache.balloonX = balX
    cache.balloonY = balY
    cache.balloonW = balW
    cache.balloonH = balH
    cache.cardX, cache.cardW, cache.cardH = 0, 0, 0   -- card removed

    -- The selected option, told to the game's menu every frame, as its render does
    ZeD.ContextMenu.Registry.highlight(self, def)
end

-- The selected cell's place in panel space: its hit zone from this frame's strip
-- (the carousel draws a cell up to three times; the one inside the strip's box),
-- else the strip's middle cell.
local _cellR = { x = 0, y = 0, w = 0, h = 0 }
function ZeD_ContextMenu:_selectedCellRect(cache)
    local T = ZeD.T
    local N = #(self._ctx.items or {})
    local sel = self._ctx.selected
    local x0, x1 = cache.stripX, cache.stripX + cache.stripW
    local best, bestIn = nil, -1
    if N > 0 then
        for _, z in ipairs(self._hitZones or {}) do
            local id = z.id
            if type(id) == "string" and id:sub(1, 8) == "ctxcell_" then
                local k = tonumber(id:sub(9))
                if k and ((k - 1) % N) + 1 == sel and z.x + z.w > x0 and z.x < x1 then
                    -- (the copy most inside the strip)
                    local inside = math.min(z.x + z.w, x1) - math.max(z.x, x0)
                    if inside > bestIn then best, bestIn = z, inside end
                end
            end
        end
    end
    if best then
        local z = best
        _cellR.x = math.max(z.x, x0)
        _cellR.w = math.min(z.x + z.w, x1) - _cellR.x
        _cellR.y, _cellR.h = z.y, z.h
    else
        local cw = T.ctx.cellW
        _cellR.x, _cellR.y, _cellR.w, _cellR.h = cache.stripX + math.floor((cache.stripW - cw) / 2), cache.innerY or cache.stripY, cw, T.ctx.cellH
    end
    return _cellR
end

-- ============================================================================
-- NAVIGATION — selection transitions
-- ============================================================================

-- One step along the carousel's track. Every step puts the settle off, so a wheel rolled without a 0.2 s rest
-- could walk pos out of the three copies and leave the strip with no cells. When the step would leave the middle
-- copy, pos moves one copy back first, the slide in flight with it (the copies are the same cells, so nothing
-- moves on screen), as page() does (QA B5-6)
function ZeD_ContextMenu:_stepPos(dir)
    local N = #self._ctx.items
    local ctx = ZeD.T.ctx
    local newPos = self._ctx.pos + dir
    if newPos < N + 1 or newPos > 2 * N then
        local shift = (newPos > 2 * N) and -N or N
        local px = shift * (ctx.cellW + ctx.gap)
        self._ctx.pos = self._ctx.pos + shift
        self._currentOriginX = (self._currentOriginX or 0) - px
        self._animFromOriginX = (self._animFromOriginX or 0) - px
        self._animToOriginX = (self._animToOriginX or 0) - px
    end
    self._ctx.pos = self._ctx.pos + dir
end

function ZeD_ContextMenu:next()
    local items = self._ctx.items
    local N = #items
    if N == 0 then return end
    self._ctx.selected = (self._ctx.selected % N) + 1
    if self._ctx.truncating then
        self:_stepPos(1)
        self:_scheduleSettle()
    end
end

function ZeD_ContextMenu:prev()
    local items = self._ctx.items
    local N = #items
    if N == 0 then return end
    self._ctx.selected = ((self._ctx.selected - 2 + N) % N) + 1
    if self._ctx.truncating then
        self:_stepPos(-1)
        self:_scheduleSettle()
    end
end

-- The slot (0-based) the carousel's anchor cell sits in: the middle, the left one of the two when the count is even.
function ZeD_ContextMenu:_anchorSlot(visibleCount)
    return math.floor(((visibleCount or math.min(#self._ctx.items, ZeD.T.ctx.maxVisible)) - 1) / 2)
end

-- A page of whole cells (the strip's arrows, punch list 133): the window moves by as many cells as it shows, and
-- the selection goes to the cell in the anchor's slot. A strip that doesn't overflow steps one cell, as before.
function ZeD_ContextMenu:page(dir)
    local N = #self._ctx.items
    if N == 0 then return end
    if not self._ctx.truncating then
        if dir > 0 then self:next() else self:prev() end
        return
    end
    local ctx = ZeD.T.ctx
    local V = math.min(N, ctx.maxVisible)
    local slot = self:_anchorSlot(V)
    -- (a second click before the last slide settled can page past the three copies the track holds: first move the
    -- view one copy back, the slide in flight with it. The copies are the same cells, so nothing moves on screen.)
    local first = self._ctx.pos + dir * V - slot
    if first < 1 or first + V - 1 > 3 * N then
        local shift = -dir * N
        local px = shift * (ctx.cellW + ctx.gap)
        self._ctx.pos = self._ctx.pos + shift
        self._currentOriginX = (self._currentOriginX or 0) - px
        self._animFromOriginX = (self._animFromOriginX or 0) - px
        self._animToOriginX = (self._animToOriginX or 0) - px
    end
    self._ctx.pos = self._ctx.pos + dir * V
    -- (pos can sit below 1 here after a fast run of steps left, before the settle; Kahlua's % keeps a
    -- negative dividend's sign, so the remainder is floored by hand)
    self._ctx.selected = (((self._ctx.pos - 1) % N + N) % N) + 1
    self:_scheduleSettle()
end
function ZeD_ContextMenu:nextPage() self:page(1) end
function ZeD_ContextMenu:prevPage() self:page(-1) end

-- Moves pos back to the track's middle copy, the slide in flight with it, after a jump of any length (_stepPos and page
-- do it for theirs): a second LB on a long menu left the strip's first cells empty until it settled. (Dec 22 2026)
function ZeD_ContextMenu:_foldPos()
    local N, pos = #self._ctx.items, self._ctx.pos
    local np = (((pos - 1) % N + N) % N) + N + 1
    if np == pos then return end
    local px = (np - pos) * (ZeD.T.ctx.cellW + ZeD.T.ctx.gap)
    self._ctx.pos = np
    self._currentOriginX = (self._currentOriginX or 0) - px
    self._animFromOriginX = (self._animFromOriginX or 0) - px
    self._animToOriginX = (self._animToOriginX or 0) - px
end

-- Group jump — skip to first item of next category. Wraps.
function ZeD_ContextMenu:nextGroup()
    local items = self._ctx.items
    local N = #items
    if N == 0 then return end
    local curCat = items[self._ctx.selected].category or "ACTION"
    for step = 1, N do
        local i = ((self._ctx.selected - 1 + step) % N) + 1
        if items[i].category ~= curCat and not items[i].isBack then
            if self._ctx.truncating then
                self._ctx.pos = self._ctx.pos + step
                self:_foldPos()
            end
            self._ctx.selected = i
            if self._ctx.truncating then self:_scheduleSettle() end
            return
        end
    end
end

-- Group jump backward — walk back to the FIRST item of the PREVIOUS category.
-- If we're already at the start of the current category, step into the
-- previous category and walk to its start.
function ZeD_ContextMenu:prevGroup()
    local items = self._ctx.items
    local N = #items
    if N == 0 then return end
    local curCat = items[self._ctx.selected].category or "ACTION"
    local start = self._ctx.selected
    while start > 1 and (items[start - 1].category == curCat) do
        start = start - 1
    end
    local target
    if start == self._ctx.selected then
        -- Already at category start — hop to previous category's first item
        local pI = ((self._ctx.selected - 2 + N) % N) + 1
        if items[pI].isBack then
            target = pI
        else
            local pC = items[pI].category
            local first = pI
            while first > 1 and items[first - 1].category == pC and not items[first - 1].isBack do
                first = first - 1
            end
            target = first
        end
    else
        target = start
    end
    if self._ctx.truncating then
        -- Short-way wrap: if target is ahead of us numerically but logically
        -- behind us, step backward through clones to get there
        local delta = target - self._ctx.selected
        local wrap = delta > 0 and (delta - N) or delta
        self._ctx.pos = self._ctx.pos + wrap
        self:_foldPos()
    end
    self._ctx.selected = target
    if self._ctx.truncating then self:_scheduleSettle() end
end

function ZeD_ContextMenu:confirm()
    local items = self._ctx.items
    local def = items[self._ctx.selected]
    if not def then return end
    if def.isBack then self:_pop(); return end
    if def.disabled and def.disabled(self._ctx.target) then return end

    -- Lazy-populate children for options with a vanilla `subOption` that
    -- wasn't populated at build time (some mods add submenu options only on
    -- hover via onSubMenu; gamepad users never hover). Fire onSubMenu, then
    -- re-read the vanilla submenu's options and rebuild children.
    if def.subOption and def._vanillaMenu and (not def.children or #def.children == 0) then
        local vm = def._vanillaMenu
        local vanillaOpt = def.vanillaRef
        if vanillaOpt and vanillaOpt.onSubMenu then
            pcall(function()
                vanillaOpt:onSubMenu(vm, vanillaOpt)
            end)
        end
        if vm.getSubMenu then
            local ok, sub = pcall(function() return vm:getSubMenu(def.subOption) end)
            if ok and sub and sub.options and #sub.options > 0 then
                local mk = ZeD.ContextMenu.Registry._makeActionDef
                if mk then
                    def.children = {}
                    for j, subOpt in ipairs(sub.options) do
                        def.children[#def.children + 1] = mk(subOpt, j, sub, self._ctx.target)
                    end
                end
            end
        end
    end

    if def.children and #def.children > 0 then
        -- Push raw index (top-level = selected; in submenu subtract 1 for back cell)
        local rawIdx = (#self._ctx.path == 0) and self._ctx.selected or (self._ctx.selected - 1)
        self:_push(rawIdx)
        return
    end
    -- Leaf action → fire + close
    -- (an item menu remembers the pick for its kind of item: the next one starts there; smart menu, the director,
    -- Nov 24 2026)
    if self._zedGuessType and ZeD.MenuGuess then
        local names, parents = self:_parentChain(), {}
        names[#names + 1] = def.name
        local node = self._ctx.actions
        for _, p in ipairs(self._ctx.path) do parents[#parents + 1] = node[p]; node = node[p].children or {} end
        pcall(ZeD.MenuGuess.notePick, self.player, self._zedGuessType, names, def, parents)
    end
    if def.onFire then
        pcall(def.onFire, self._ctx.target)
    end
    -- (an option that asks to stay: the menu is rebuilt in place, ModSupport/ResponsiveUI.lua)
    if def.keepOpen and self._ctx.open then return end
    self:close()
end

-- A mod rebuilt the game's menu while this strip is open (ModSupport/ResponsiveUI.lua): the new actions go in
-- where the old ones were. The strip stays where it is; the submenu path and the selected action are found again
-- by name (and which one of that name). A submenu whose row is gone goes back up to the level that is left; a
-- selected action that is gone leaves the selection at the same place, or the last.
function ZeD_ContextMenu:refreshTree(tree, target)
    local R = ZeD.ContextMenu.Registry
    local ctx = self._ctx
    local oldItems = ctx.items or self:_currentItems()
    local oldSel, oldIdx, oldN, oldPos, oldDepth = oldItems[ctx.selected], ctx.selected, #oldItems, ctx.pos, #ctx.path
    local path, node, newNode, whole = {}, ctx.actions, tree, true
    for _, p in ipairs(ctx.path) do
        local d = node[p]
        local i, nd = R.findByKey(newNode, R.keyOf(node, d))
        local kids = nd and R.childrenOf(nd, target)
        if not (kids and #kids > 0) then whole = false; break end
        path[#path + 1] = i
        node, newNode = d.children or {}, kids
    end
    ctx.actions, ctx.target, ctx.path = tree, target, path
    local items = self:_currentItems()
    local sel = whole and oldSel and R.findByKey(items, R.keyOf(oldItems, oldSel)) or nil
    if not sel then sel = whole and oldIdx or (#path > 0 and 2 or 1) end
    ctx.selected = math.max(1, math.min(sel, #items))
    self:_rebuildTrack()
    if ctx.truncating and #items == oldN and #path == oldDepth and ctx.selected == oldIdx then ctx.pos = oldPos end
    -- (anything moved: snap to it, no slide)
    if ctx.pos ~= oldPos or #items ~= oldN then self._suppressFrames = 1 end
    self._relightDef = items[ctx.selected]
end

function ZeD_ContextMenu:cancel()
    if #self._ctx.path == 0 then self:close(); return end
    self:_pop()
end

function ZeD_ContextMenu:_push(rawIdx)
    table.insert(self._ctx.path, rawIdx)
    self._ctx.selected = 2   -- skip back cell at position 1
    self:_rebuildTrack()
end

function ZeD_ContextMenu:_pop()
    local exiting = table.remove(self._ctx.path)
    -- If we're back at top level, restore selection to the exiting parent's
    -- top-level index. In submenus, put selection at exiting + 1 (post-back).
    if #self._ctx.path == 0 then
        self._ctx.selected = exiting
    else
        self._ctx.selected = exiting + 1
    end
    self:_rebuildTrack()
end

-- ============================================================================
-- SETTLE TIMER — the silent teleport that keeps the triple-render carousel
-- anchored in the middle copy after an edge-crossing scroll.
-- ============================================================================

function ZeD_ContextMenu:_scheduleSettle()
    if not self._ctx.truncating then return end
    self._settleAt = getTimestampMs() + ZeD.T.ctx.animMs + 20
end

function ZeD_ContextMenu:_settleCarousel()
    local N = #self._ctx.items
    if N == 0 then return end
    if self._ctx.pos < N + 1 or self._ctx.pos > 2 * N then
        -- Normalize pos into the middle copy. A fast run of steps left (the wheel spun, a key held) puts off
        -- the settle and can take pos below 1; Kahlua's % keeps a negative dividend's sign, so the remainder
        -- is floored by hand (else pos lands in the first copy, with blank cells before it)
        self._ctx.pos = (((self._ctx.pos - 1) % N + N) % N) + N + 1
        -- Skip animation for one frame so the teleport is silent. _layout
        -- recomputes targetOriginX from the normalized pos and snaps
        -- currentOriginX to it immediately (progress = 1 during suppress).
        self._suppressFrames = 1
    end
end

-- ============================================================================
-- UPDATE — runs about every 100 ms (the engine's update tick). Handles settle timer + outside-click detection.
-- ============================================================================

-- (Nov 14 2026, punch list 220, the director: the menu was "too easy for it to get stuck open". It closes once the
-- player has walked more than this many tiles from where it opened (or changed floor), as the game's own menu goes
-- when you walk off; and a pad player's menu left with no pad focus takes the pad back, so B always reaches it.)
local WALK_OFF_TILES = 2

function ZeD_ContextMenu:update()
    ZeD_Panel.update(self)
    if not self._ctx.open then return end
    local p = getSpecificPlayer and getSpecificPlayer(self.player)
    local at = self._openAt
    -- (punch 306c, Ache Dec 9 2026: a mouse menu stays up while the player walks, as the game's own; a click elsewhere
    -- or Escape shuts it. Walking off closes only a menu the pad is working, punch list 220's rule for the pad.)
    if p and at and self._joyfocus then
        local okOff, off = pcall(function()
            -- (beast W12: in a car the player moves with it; only getting in, out or changing vehicle closes the menu)
            local veh = p:getVehicle()
            if veh ~= at.veh then return true end
            if veh then return false end
            local dx, dy = p:getX() - at.x, p:getY() - at.y
            return dx * dx + dy * dy > WALK_OFF_TILES * WALK_OFF_TILES or math.floor(p:getZ()) ~= math.floor(at.z)
        end)
        if okOff and off then
            self:close()
            return
        end
    end
    if self._joyfocus and getJoypadFocus and getJoypadFocus(self.player) == nil and self:isReallyVisible() then
        pcall(setJoypadFocus, self.player, self)
    end

    -- Settle timer (truncating mode only)
    if self._settleAt and getTimestampMs() >= self._settleAt then
        self._settleAt = nil
        self:_settleCarousel()
    end

    -- Mouse hover tracking — update _hoveredId so cells / bumpers can use it
    -- (we already re-register hit zones each prerender; here we only probe)
    local mx = self:getMouseX()
    local my = self:getMouseY()
    local zone = self:hitZoneAt(mx, my)
    self._hoveredId = zone and zone.id or nil
    -- Take the hovered cell only when the pointer moved since the last update
    -- (a resting pointer would undo D-pad, arrow key and wheel steps; beast W14; a pad no longer blocks it, QA B6-5)
    local moved = (mx ~= self._lastMx or my ~= self._lastMy)
    self._lastMx, self._lastMy = mx, my
    if not moved then zone = nil end

    -- If mouse-hover over a cell, update selection (mouse-track selection
    -- mirrors vanilla ISContextMenu).
    -- In truncating mode, hover updates `selected` ONLY — never `pos` (the
    -- carousel scroll offset). If every cell the cursor entered also kicked
    -- a recentering animation, a simple left-or-right cursor drag would
    -- scroll the list at cursor speed (one cell per ~22px of pointer
    -- motion). Hover = selection; scroll = chev / bumper / keyboard /
    -- gamepad. Matches vanilla's behavior where cursor motion highlights
    -- the hovered option but doesn't pan the menu.
    if zone and type(zone.id) == "string" and zone.id:sub(1, 8) == "ctxcell_" then
        local trackIdx = tonumber(zone.id:sub(9))
        if trackIdx then
            local items = self._ctx.items
            local N = #items
            self._ctx.selected = ((trackIdx - 1) % N) + 1
        end
    end
end

-- ============================================================================
-- MOUSE INPUT
-- ============================================================================

-- What the pointer is on (punch list 133; QA's Mac run, Nov 11 2026, on test 4: "a click on the right arrow opened
-- the Move to submenu, and a click on the left arrow equipped the hammer"). The carousel registers a zone for every
-- copy of every cell it lays out, the copies scrolled past the strip's edges too, before the arrows and bumpers
-- register theirs; the panel's own lookup takes the first zone that holds the point, so a cell hidden under an arrow
-- took the arrow's click (and its hover chose that hidden cell). Here the arrows and bumpers win, and a cell counts
-- only inside the strip's box, where it shows.
function ZeD_ContextMenu:hitZoneAt(mx, my)
    local cache = self._layoutCache
    local x0 = cache and cache.stripX
    local x1 = x0 and cache.stripW and (x0 + cache.stripW) or nil
    local cell = nil
    for _, zone in ipairs(self._hitZones or {}) do
        if self:hitTest(mx, my, zone.x, zone.y, zone.w, zone.h) then
            local id = zone.id
            if type(id) == "string" and id:sub(1, 8) == "ctxcell_" then
                if not cell and (not x1 or (mx >= x0 and mx < x1)) then cell = zone end
            else
                return zone
            end
        end
    end
    return cell
end

function ZeD_ContextMenu:onMouseDown(x, y)
    local zone = self:hitZoneAt(x, y)
    if not zone then return end
    if zone.id == "ctxbump_l" or zone.id == "ctxchev_l" then
        self._pressedId = zone.id
    elseif zone.id == "ctxbump_r" or zone.id == "ctxchev_r" then
        self._pressedId = zone.id
    end
end

function ZeD_ContextMenu:onMouseUp(x, y)
    local zone = self:hitZoneAt(x, y)
    self._pressedId = nil
    if not zone then
        -- LMB inside our panel but outside any action target (bubble area,
        -- inter-element gaps, etc.) → dismiss. The panel's bounding box is
        -- larger than the visible chrome to make room for the bubble; without
        -- this, clicks on the bubble do nothing and the user can't easily
        -- get out via mouse without finding the strip.
        self:close()
        return
    end
    if zone.id == "ctxbump_l" then
        self:prevGroup()
    elseif zone.id == "ctxbump_r" then
        self:nextGroup()
    elseif zone.id == "ctxchev_l" then
        self:prevPage()
    elseif zone.id == "ctxchev_r" then
        self:nextPage()
    elseif type(zone.id) == "string" and zone.id:sub(1, 8) == "ctxcell_" then
        -- Cell click → confirm. Update() runs only every 100 ms, so the selection may lag the pointer: set it from the
        -- clicked cell here (track index is 1 or more, so % is safe; beast W13)
        local trackIdx = tonumber(zone.id:sub(9))
        local n = #self._ctx.items
        if trackIdx and n > 0 then self._ctx.selected = ((trackIdx - 1) % n) + 1 end
        self:confirm()
    end
end

-- Right-click while the menu is open: dismiss this menu so the user can
-- re-RMB at a new spot. Our panel's bounding box extends well above the
-- strip to make room for the info bubble, so RMBs that land in that
-- bubble area would otherwise be trapped here without this handler.
--
-- This is a TWO-click flow (first RMB dismisses, second RMB opens the new
-- menu). Synthesizing a redirected world RMB from Lua isn't portable
-- across PZ versions — close-only is predictable, and the player
-- re-clicks.
function ZeD_ContextMenu:onRightMouseDown(x, y)
    -- Right-click always fully dismisses (does NOT pop a submenu level —
    -- intent is "abort and try elsewhere"). Keyboard Esc / gamepad B still
    -- pop submenus one level at a time.
    -- (a row a mod ticks on a right-click keeps the menu up)
    local zone = self:hitZoneAt(x, y)
    local i = zone and tonumber(tostring(zone.id):match("^ctxcell_(%d+)$"))
    local n = #self._ctx.items
    if i and n > 0 and ZeD.ContextMenu.modPress(self, self._ctx.items[((i - 1) % n) + 1], "onRightMouseUp", x, y) then return true end
    self:close()
end

function ZeD_ContextMenu:onRightMouseUp(x, y)
    -- Defensive: PZ sometimes routes UP without a matching DOWN (capture loss)
end

function ZeD_ContextMenu:onRightMouseDownOutside(x, y)
    self:close()
end

function ZeD_ContextMenu:onMouseUpOutside(x, y)
    -- Click outside the menu closes it outright, from any submenu depth
    -- (Esc and gamepad B still step back one level through cancel)
    self:close()
end

-- The press outside closes it too, as vanilla's ISContextMenu does: the release outside
-- reaches the menu only when nothing under the pointer takes it, so with the release
-- alone a click on a window left the menu open over the inventory
function ZeD_ContextMenu:onMouseDownOutside(x, y)
    self:close()
end

-- Scroll wheel inside the menu advances the selection (bonus mouse affordance)
function ZeD_ContextMenu:onMouseWheel(del)
    -- del > 0 scrolls down in PZ — we remap to next/prev
    if del > 0 then self:next() else self:prev() end
    return true
end

-- ============================================================================
-- GAMEPAD INPUT
-- ============================================================================
--   A (Cross)   = confirm
--   B (Circle)  = cancel / pop
--   LB          = prevGroup
--   RB          = nextGroup
--   D-pad L/R   = prev/next
-- ============================================================================

function ZeD_ContextMenu:onJoypadDown(button)
    -- Directional nav (D-pad L/R) intentionally NOT handled here — PZ fires
    -- both onJoypadDown(Joypad.DPadLeft/Right) AND onJoypadDirLeft/Right for
    -- a single physical D-pad press. If we handle both, each press advances
    -- TWO cells instead of one and some items become unreachable. onJoypad-
    -- Dir* below is the named directional path; we own that one. This block
    -- is for discrete buttons only.
    if button == Joypad.AButton then
        self:confirm()
    elseif button == Joypad.BButton then
        self:cancel()
    elseif button == Joypad.LBumper then
        self:prevGroup()
    elseif button == Joypad.RBumper then
        self:nextGroup()
    elseif button == Joypad.YButton then
        ZeD.ContextMenu.modPress(self, self._ctx.items[self._ctx.selected], "onJoypadDown", button)
    end
end

-- Up and Down step the strip as Left and Right do: Up is back, Down is forward (QA K2-1)
function ZeD_ContextMenu:onJoypadDirUp(joypadData) self:prev() end
function ZeD_ContextMenu:onJoypadDirDown(joypadData) self:next() end

function ZeD_ContextMenu:onJoypadDirLeft(joypadData)  self:prev() end
function ZeD_ContextMenu:onJoypadDirRight(joypadData) self:next() end

-- ============================================================================
-- KEYBOARD INPUT
-- ============================================================================

-- The keys the strip takes, so the game does not also act on them (Escape
-- would otherwise open the pause menu over the strip). Built once at load.
local NAV = {}
if Keyboard then
    NAV = { [Keyboard.KEY_LEFT] = true, [Keyboard.KEY_RIGHT] = true, [Keyboard.KEY_RETURN] = true,
            [Keyboard.KEY_ESCAPE] = true, [Keyboard.KEY_BACK] = true, [Keyboard.KEY_TAB] = true }
end
function ZeD_ContextMenu:isKeyConsumed(key) return NAV[key] == true end

function ZeD_ContextMenu:onKeyPress(key)
    if     key == Keyboard.KEY_LEFT   then self:prev()
    elseif key == Keyboard.KEY_RIGHT  then self:next()
    elseif key == Keyboard.KEY_RETURN then self:confirm()
    elseif key == Keyboard.KEY_ESCAPE or key == Keyboard.KEY_BACK then
        if key == Keyboard.KEY_ESCAPE and ZeD.ContextList and ZeD.ContextList.escNow then ZeD.ContextList.escNow() end   -- (295c)
        self:cancel()
    elseif key == Keyboard.KEY_TAB    then
        -- Shift-Tab = prevGroup, Tab = nextGroup (group jumps, as the bumpers)
        if isKeyDown and isKeyDown(Keyboard.KEY_LSHIFT) then self:prevGroup()
        else self:nextGroup() end
    end
end

-- ============================================================================
-- POSITIONING — anchors the organism panel in screen space.
-- Called once on open() and again when the anchor mode demands it (split-
-- screen viewport changes, etc.)
-- ============================================================================

function ZeD_ContextMenu:_positionAssembly()
    local T = ZeD.T
    local ctx = T.ctx
    -- Panel sized to hold the bubble on EITHER side of the strip — worst
    -- case is the same in both orientations (bubble extends ~bubbleReserve
    -- past the strip, ~stripH for the strip itself, edge buffers either side).
    local estW = T.px(400)
    local bubbleReserve = T.px(160)        -- max bubble + pointer + padding
    local stripHLocal   = ctx.cellH + ctx.drilledBorderTop + T.px(1)
    local edgeBuffer    = T.px(8)
    local estH = bubbleReserve + stripHLocal + edgeBuffer
    self:setWidth(estW)
    self:setHeight(estH)

    -- Decide flip direction: when there's not enough room ABOVE the cursor
    -- for the bubble, flip and put the bubble BELOW the strip with an
    -- upward-pointing tail. If both sides fit, prefer normal (bubble above).
    local cursorGap = T.px(6)
    local screenW = getCore():getScreenWidth()
    local screenH = getCore():getScreenHeight()
    local pad = T.px(8)

    self._flipped = false
    if self.anchorMode ~= "dock" then
        local spaceAbove = self._anchorY - pad
        local spaceBelow = screenH - self._anchorY - pad
        local needed = bubbleReserve + stripHLocal + cursorGap
        if spaceAbove < needed and spaceBelow > spaceAbove then
            self._flipped = true
        end
    end

    -- Strip Y in panel-local depends on flip. _layout reads the same value
    -- via self._stripYLocal so layout math stays consistent.
    if self._flipped then
        self._stripYLocal = edgeBuffer            -- strip near top, bubble below
    else
        self._stripYLocal = bubbleReserve         -- strip near bottom, bubble above
    end
    local stripBottomLocal = self._stripYLocal + stripHLocal

    local sx, sy
    if self.anchorMode == "dock" then
        -- Gamepad docked anchor: bottom-center of player's viewport, lifted
        -- above the moodle area.
        local psL = getPlayerScreenLeft   and getPlayerScreenLeft(self.player)   or 0
        local psT = getPlayerScreenTop    and getPlayerScreenTop(self.player)    or 0
        local psW = getPlayerScreenWidth  and getPlayerScreenWidth(self.player)  or getCore():getScreenWidth()
        local psH = getPlayerScreenHeight and getPlayerScreenHeight(self.player) or getCore():getScreenHeight()
        sx = psL + math.floor((psW - estW) / 2)
        local moodleAllowance = ZeD.T.px(140)   -- clearance for the belt and the bottom moodle row, which are ZeD's own and scale with it
        sy = psT + psH - estH - moodleAllowance
    else
        -- Cursor anchor — center the strip horizontally on the click point,
        -- then anchor vertically depending on flip:
        --   normal:  strip BOTTOM at cursorY - cursorGap (cursor sits right
        --            below strip; bubble extends UP into space above)
        --   flipped: strip TOP at cursorY + cursorGap (cursor sits right
        --            above strip; bubble extends DOWN into space below)
        sx = self._anchorX - math.floor(estW / 2)
        if self._flipped then
            sy = self._anchorY + cursorGap - self._stripYLocal
        else
            sy = self._anchorY - cursorGap - stripBottomLocal
        end
        if sx < pad then sx = pad end
        if sx + estW > screenW - pad then sx = screenW - estW - pad end
        if sy < pad then sy = pad end
        if sy + estH > screenH - pad then sy = screenH - estH - pad end
        -- Opened by the mouse on a best guess: the guessed cell sits under the pointer instead (System 7's pop-up
        -- menus open on the current choice), clamped the same; the cell stays selected if the clamp moves it off
        -- the pointer. (smart menu, the director, Nov 24 2026)
        if self._zedGuessUnder and ZeD.MenuGuess then
            local N = #self._ctx.items
            local vc = math.min(N, ctx.maxVisible)
            local step = ctx.cellW + ctx.gap
            local housingW = vc * ctx.cellW + math.max(0, vc - 1) * ctx.gap + T.px(1) * 2
            local stripX = math.floor(estW / 2) - math.floor(housingW / 2)
            local slot = self._ctx.truncating and self:_anchorSlot(vc) or (self._ctx.selected - 1)
            local cx = stripX + T.px(1) + slot * step + math.floor(ctx.cellW / 2)
            local cy = self._stripYLocal + T.px(1) + math.floor(ctx.cellH / 2)
            sx, sy = ZeD.MenuGuess.place(self._anchorX, self._anchorY, cx, cy, ctx.cellW / 2, ctx.cellH / 2,
                estW, estH, screenW, screenH, pad)
        end
    end
    self:setX(sx)
    self:setY(sy)
end
