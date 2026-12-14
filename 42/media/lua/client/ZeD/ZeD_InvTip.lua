-- ============================================================================
-- ZeD_InvTip.lua: what the pointer shows over ZeD's inventory and loot lists (punch list 146)
-- ============================================================================
-- Since the director's "use our parts" (Nov 10 2026): the row under the pointer shows ZeD's loot card
-- (ZeD_LootCard.lua, ZeD's balloon by the pointer, at once); holding Alt shows the game's own tooltip below instead,
-- with every line mods add to it. This file also keeps the transfers waiting in the player's queue, for the rows
-- that show them (IT.queued). What follows is the game's tooltip, as first built:
--
-- The director, Nov 10 2026, after watching a fast vanilla player loot on a stream: "for looting stats need to show
-- quick, without a click". Rulings: the game's own item tooltip (ISToolTipInv, in ZeD's look: Overrides/Tooltip.lua),
-- shown at once as vanilla's inventory shows it, following the pointer from row to row; the item card stays a click
-- away for a thorough look. Being the game's tooltip, it carries every line other mods add to it (More Item
-- Information, Starlit Library and the rest wrap ISToolTipInv's render).
--
-- A list row or grid cell under the pointer asks for it while it draws (ZeD.InvTip.want); once a frame, before the UI
-- draws, the tooltip shows the item asked for in the frame before, or goes. It stays away while items are dragged,
-- while a right-click menu is open, while that same item's card is open in the drawer, and on a controller (the rows
-- keep their pointer hover off while the pad's cues show, so nothing asks).
-- ============================================================================

ZeD = ZeD or {}
ZeD.InvTip = ZeD.InvTip or {}
local IT = ZeD.InvTip

IT._frame = IT._frame or 0
IT._want = nil

-- Alt held (either one): the game's tooltip rather than ZeD's card
local function altDown()
    if not (isKeyDown and Keyboard) then return false end
    return isKeyDown(Keyboard.KEY_LMENU) or isKeyDown(Keyboard.KEY_RMENU)
end
IT.altDown = altDown

local blocked   -- (below)

--- The row or cell under the pointer, while it draws: item, hovered in owner (a list or grid panel); rect = the
--- row or cell in owner's space { x, y, w, h }; count = a stack's count; beside = true for a grid cell (the card
--- stands beside the cell rather than over it). ZeD's loot card is drawn this frame by the card's own layer, on top
--- of every window (ZeD_LootCard's layer, below), or with Alt held, the game's tooltip (shown before the next frame).
--- pref = "above": the card stands above rect, its tail on it, rather than by the pointer (the belt's boxes: the
--- belt keeps its own game box for Alt, so it asks only without Alt).
--- pad = true: asked for the controller's focused stop (InventoryRenderer's padTip, EquipmentTab.itemTip). Such a card
--- shows only in the frame it was asked for, never a frame late (below).
function IT.want(owner, item, rect, count, beside, pref, pad)
    if not (owner and item) then return end
    local w = IT._want
    if not w then w = {}; IT._want = w end
    -- (split view: one card on screen at a time; the first player to ask in a frame keeps it, so two players asking
    -- at once don't make it flicker between them. One player: always the same player, nothing changes)
    if w.frame == IT._frame and w.owner and w.owner ~= owner and ZeD.splitWindows == true and ZeD.Theme and ZeD.Theme.ownerPn
       and ZeD.Theme.ownerPn(w.owner) ~= ZeD.Theme.ownerPn(owner) then return end
    w.owner, w.item, w.frame, w.pad = owner, item, IT._frame, pad == true
    w.alt = altDown()
    w.content = nil
    if w.alt or not (rect and ZeD.LootCard) then return end
    local ok, no, chr = pcall(blocked, w)
    if not ok or no then return end
    local okC, c = pcall(ZeD.LootCard.content, item, chr, count)
    if not (okC and c) then return end
    -- by the pointer: the balloon's tail on the row where the pointer is, the card to its right; a row's name, once
    -- drawn, moves the tail past it (IT.nameEnd); a grid cell's card stands at the cell's right edge
    local ox, oy = owner:getAbsoluteX(), owner:getAbsoluteY()
    local mx = owner.getMouseX and owner:getMouseX() or rect.x
    local rw = rect.w or 1
    w.content, w.count = c, count
    w.rx, w.rw, w.ox, w.oy = rect.x, rw, ox, oy
    w.ax = beside and (rect.x + rw - 1) or math.max(rect.x, math.min(rect.x + rw - 1, mx))
    w.ay, w.ah, w.aw, w.pref = rect.y, rect.h or 1, 1, nil
    if pref == "above" then w.ax, w.aw, w.pref = rect.x, rw, "above" end
    IT.showLayer()
end

--- A hovered row's name ends at x (owner's space): the card's tail goes past it, so the name stays in sight (QA's
--- Mac run, Nov 10 2026: the card covered the row's own name).
function IT.nameEnd(owner, item, x)
    local w = IT._want
    if not (w and w.content and w.frame == IT._frame and w.owner == owner and w.item == item) then return end
    local T = ZeD.T
    local nx = x + T.px(4)
    if nx > w.ax then w.ax = math.min(w.rx + w.rw - 1, nx) end
end

-- THE CARD'S LAYER: a top-level panel, above every window, that draws the card asked for this frame (the windows'
-- own overlays clip at their edges: on the last rows the card lost its bottom lines, QA's Mac run, Nov 10 2026)
local Layer = nil
function IT.showLayer()
    if Layer then
        if not Layer:isVisible() then Layer:setVisible(true) end
        Layer:bringToTop()
        return
    end
    if not ISPanel then return end
    Layer = ISPanel:new(0, 0, 1, 1)
    Layer.background = false
    Layer.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    Layer.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    Layer:initialise()
    Layer:instantiate()
    pcall(function() Layer.javaObject:setConsumeMouseEvents(false) end)
    Layer.prerender = function() end
    Layer.render = function(self)
        local w = IT._want
        -- (this frame's, or the last frame's when the layer draws before the lists do. Not for the controller's card:
        -- its stops always ask before the layer draws, and the grace kept the previous stop's card up for one frame on
        -- a stop with no item, an Equipment group heading or an empty doll box: QA, Nov 17 2026.)
        if not (w and w.content and ZeD.Balloon) then return end
        if w.frame < IT._frame - 1 then return end
        -- (QA's second probe, Nov 17 2026: the stale card on an empty stop was the previous stop's ask, made the frame
        -- before and not marked pad, so the grace let it through. So the rule goes by the window, not by the ask:
        -- while the controller's mark shows in the asking window, the card draws only when asked this frame and only
        -- when the stop the pad is on now names this item.)
        local live, its = IT.padStop(w)
        if w.pad or live then
            if w.frame < IT._frame then return end
            if live ~= nil and its ~= w.item then return end
        end
        local a = IT._rect or {}
        IT._rect = a
        a.x, a.y, a.w, a.h, a.below, a.noFlip = w.ox + w.ax, w.oy + w.ay, w.aw or 1, w.ah, nil, nil
        ZeD.Balloon.draw(self, w.content, a, w.pref or "right", { key = w.item, owner = self })
    end
    -- (split view: the card draws in the theme of the player whose list asked for it, PlayerTheme.lua; one layer
    -- serves every player, so the player is read each frame from the owner)
    if ZeD.Theme and ZeD.Theme.adopt then
        ZeD.Theme.adopt(Layer, function() return ZeD.Theme.ownerPn(IT._want and IT._want.owner) end)
    end
    Layer:addToUIManager()
    Layer:setAlwaysOnTop(true)
    IT._layer = Layer
end

--- The controller in the asking window: live = true while its mark shows there (its = the item the stop it is on
--- names: a row's or cell's item, a slot's, or a belt row's, kept on its zone; nil for a stop with none), false while
--- it doesn't, nil where the window or the focus can't be read.
function IT.padStop(w)
    local F = ZeD.Input and ZeD.Input.Focus
    local A = ZeD.Atoms
    if not (F and F.liveZone and F.liveElement and A and A.windowOf) then return nil end
    local win = A.windowOf(w.owner)
    if not win then return nil end
    if not F.liveZone(win) then return false end
    local el = F.liveElement(win)
    return true, el and (el.item or (el.zone and el.zone.item)) or nil
end

--- True when owner asked for item's tooltip this frame (its own hover box then stays away: one box at the pointer).
function IT.wantedBy(owner, item)
    local w = IT._want
    return w ~= nil and w.frame == IT._frame and w.owner == owner and (item == nil or w.item == item)
end

-- the character the owner's window is for (the tooltip reads skills and traits from it)
local function characterOf(win)
    if win then
        if win._playerObj then return win._playerObj end
        if win.playerNum then return getSpecificPlayer(win.playerNum) end
        if win.player and type(win.player) == "number" then return getSpecificPlayer(win.player) end
    end
    return getSpecificPlayer(0)
end

-- the reasons not to show it now
local function held(owner)
    if owner._drag and owner._drag.isActive and owner._drag:isActive() then return true end
    if owner._box and owner._box.live then return true end   -- (a selection box being drawn: ZeD_BoxSelect.lua)
    local d = ISMouseDrag and ISMouseDrag.dragging
    if d ~= nil and (type(d) ~= "table" or #d > 0) then return true end
    return false
end
blocked = function(w)
    local owner, item = w.owner, w.item
    if not (owner.isReallyVisible and owner:isReallyVisible()) then return true end
    if held(owner) then return true end
    if ZeD.Atoms and ZeD.Atoms.covered and ZeD.Atoms.covered(owner) then return true end   -- (a window stands over it)
    local win = ZeD.Atoms and ZeD.Atoms.windowOf and ZeD.Atoms.windowOf(owner) or nil
    local chr = characterOf(win or owner)   -- (the belt is in no window: its own player)
    local pn = chr and chr.getPlayerNum and chr:getPlayerNum() or 0
    local ctx = getPlayerContextMenu and getPlayerContextMenu(pn) or nil
    if ctx and ctx.isAnyVisible and ctx:isAnyVisible() then return true end
    -- (its card is open: the card says all of it already)
    if win and win._drawerItem == item then return true end
    return false, chr
end

-- (whether the tooltip is on screen is kept here, not read from it: a new ISToolTipInv already reports itself
-- visible, so "add it when it isn't visible" never added it, and the first hover of a session drew nothing until the
-- pointer had left the lists once: QA's Mac run, Nov 10 2026)
local function hide()
    local tip = IT._tip
    if tip and tip._zedShown then
        tip:setVisible(false)
        tip:removeFromUIManager()
        tip._zedShown = false
    end
end
IT.hide = hide

-- once a frame, before the UI draws: the item asked for in the frame before, or nothing
local function frame()
    IT._frame = IT._frame + 1
    local w = IT._want
    if not (w and w.frame == IT._frame - 1 and w.item and w.alt) then hide(); return end
    local ok, no, chr = pcall(blocked, w)
    if not ok or no then hide(); return end
    local tip = IT._tip
    if not tip then
        tip = ISToolTipInv:new(w.item)
        tip:initialise()
        IT._tip = tip
        tip._zedItem = w.item
    elseif tip._zedItem ~= w.item then
        tip:setItem(w.item)
        tip._zedItem = w.item
    end
    if tip._zedOwner ~= w.owner then tip:setOwner(w.owner); tip._zedOwner = w.owner end
    if chr and tip._zedChr ~= chr then tip:setCharacter(chr); tip._zedChr = chr end
    -- (beside the pointer, as vanilla's inventory has it; never pinned where the belt's stands)
    tip.followMouse = true
    tip.anchorBottomLeft = nil
    if not tip._zedShown then
        tip:setVisible(true)
        tip:addToUIManager()
        tip._zedShown = true
    end
    tip:bringToTop()
end
IT._onFrame = frame

-- ---------------------------------------------------------------------------
-- THE QUEUE: the items waiting to move (ISInventoryTransferAction in the player's timed action queue), read once a
-- frame per player, for the rows that say so (InventoryRenderer's queueMark). 0..1: the one moving now, how far.
-- ---------------------------------------------------------------------------
local Q = { frame = -1, chr = nil, map = {}, any = false }
IT._queue = Q
local function readQueue(chr)
    Q.frame, Q.chr = IT._frame, chr
    if Q.any then Q.map = {}; Q.any = false end
    if not (chr and ISTimedActionQueue and ISTimedActionQueue.getTimedActionQueue) then return end
    local ok, q = pcall(ISTimedActionQueue.getTimedActionQueue, chr)
    local list = ok and q and q.queue
    if not list then return end
    for i, act in ipairs(list) do
        local it = act and act.item
        if it and (act.Type == "ISInventoryTransferAction" or (act.srcContainer and act.destContainer)) then
            local d = 0
            if i == 1 and act.action then
                local okD, v = pcall(function() return act.action:getJobDelta() end)
                if okD and type(v) == "number" then d = math.max(0, math.min(1, v)) end
            end
            Q.map[it] = d
            Q.any = true
            -- (Nov 18 2026: once a move starts, the game folds the moves queued after it into its queueList and takes
            -- them off the queue (ISInventoryTransferAction:checkQueueList), so the third and later waiting rows lost
            -- their mark. They wait too.)
            if type(act.queueList) == "table" then
                for _, e in ipairs(act.queueList) do
                    for _, x in ipairs(type(e) == "table" and e.items or {}) do
                        if Q.map[x] == nil then Q.map[x] = 0 end
                    end
                end
            end
        end
    end
end
--- Everything that waits to move this frame, item to how far along (IT.queued); nil when nothing does.
function IT.queueMap(owner)
    local win = ZeD.Atoms and ZeD.Atoms.windowOf and ZeD.Atoms.windowOf(owner) or nil
    local chr = characterOf(win)
    if Q.frame ~= IT._frame or Q.chr ~= chr then readQueue(chr) end
    if not Q.any then return nil end
    return Q.map
end

--- How far item, shown in owner's list, is in its move: nil (not waiting), 0 (waiting), to 1 (all but there).
function IT.queued(owner, item)
    local map = IT.queueMap(owner)
    return map and map[item]
end

if Events and Events.OnPreUIDraw and not IT._hooked then
    IT._hooked = true
    Events.OnPreUIDraw.Add(function() IT._onFrame() end)
end
