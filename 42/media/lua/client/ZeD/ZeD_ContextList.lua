-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ContextList.lua
-- ============================================================================
-- THE CONTEXT MENU AS A LIST. Client organism (a ZeD_Panel): the other look
-- for the right-click menu, beside the icon strip (ZeD_ContextMenu), so the
-- most-used menus can be all lists or all grids, whichever a player reads
-- best.
--
-- A System 7 pull-down. One row per action (its icon, its
-- name, a triangle when it opens a submenu), the action groups split by a
-- rule, submenus cascading to the side, and the pointed row's vanilla
-- tooltip (what it needs, why it can't) in a balloon beside it. The ZeD
-- option "Context menu" picks the look (Settings.lua contextStyle).
--
-- Same actions, same order, same firing as the strip: the ActionDef tree from
-- ContextMenuRegistry.buildActionsFromVanilla (vanilla's options, mods'
-- included), the same lazy submenus, the same open / close lifecycle with
-- the hidden vanilla menu. Mouse: point and click, outside closes. Controller:
-- D-pad up / down, right or A opens a submenu, left or B goes back, A runs.
-- Keyboard: arrows, Return, Escape.
--
-- A pop-up over the game: solid surface 1, the 1u frame (drawn last on each
-- level) and System 7's hard shadow. A row has one cue at a time: the hover wash
-- under the pointer, the same wash for the keyboard's row, the controller's
-- focus mark (ZeD.Focus.mark) for the pad's; a row whose submenu is open wears
-- the selection wash.
-- ============================================================================

require "ISUI/ISPanel"
require "ZeD/ZeD_Panel"
require "ZeD/Atoms"
require "ZeD/ContextMenuRegistry"
require "ZeD/ZeD_Popups"

ZeD_ContextList = ZeD_Panel:derive("ZeD_ContextList")

-- design units (1 unit = 1 px at 1080p), the main menu's pull-down sizes
local ROW_H, PAD_X, PAD_Y, SEP_H, MIN_W, MAX_W = 24, 12, 4, 9, 200, 420
-- (ICON 16: the pixel icons' smallest drawing, drawn at its own size at 1x)
local ICON, HEAD_H = 16, 26

function ZeD_ContextList:new(player, anchorMode, anchorX, anchorY, target, actionTree, vanillaMenu)
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local o = ZeD_Panel:new(0, 0, sw, sh)   -- the whole screen: cascades go anywhere, a click outside closes
    setmetatable(o, self)
    self.__index = self
    o.player = player or 0
    o.anchorMode = anchorMode or "cursor"
    o._anchorX, o._anchorY = anchorX or 0, anchorY or 0
    o.vanillaMenu = vanillaMenu
    o.background = false
    o._ctx = { open = false, target = target, actions = actionTree or {} }
    o._levels = {}   -- { items, sel, x, y, w, h, rows = { {y, h, def} } }
    o._nav = "mouse" -- who moves the selection now: "mouse" | "key" | "pad"
    o._hv = {}       -- the balloon's hover delay (ZeD.Atoms.hoverReady)
    return o
end

function ZeD_ContextList:initialise() ZeD_Panel.initialise(self) end

-- ----------------------------------------------------------------------------
-- the levels
-- ----------------------------------------------------------------------------
local function disabled(def, target) return def.disabled and def.disabled(target) or false end

-- Rows a list of choices needs (the loadouts' menus use them all): def.check (a
-- function or a bool: a checkbox in the icon's place, live), def.heading (a small
-- dim label over a group: no selection, no press), def.note (dim words at the
-- row's right), def.keepOpen (the menu stays after the press: ticking boxes).
local function checked(def)
    local c = def.check
    if type(c) == "function" then
        local ok, v = pcall(c)
        return ok and v and true or false
    end
    return c and true or false
end
local function live(def) return def and not def.heading end

-- (QA's visual noise audit 44, Nov 20 2026: ten actions and five rules, "Eat", "Drop" and "Rename" each alone
-- between two. The list rules off four groups: use, move, mark, manage. The registry's seven categories fold into
-- them; a menu's own categories (the loadouts' menus) are their own groups, as before. The strip is unchanged.)
local LIST_GROUP = { USE = "use", ACTION = "use", CRAFT = "use", EQUIP = "move", TRANSFER = "move",
                     INFO = "mark", ADMIN = "manage" }
local function groupOf(def)
    local c = def.category
    return (c ~= nil and LIST_GROUP[c]) or c
end

-- a level's rows: the actions with a rule between groups
local function rowsOf(items)
    local rows, last = {}, nil
    for _, def in ipairs(items) do
      -- (the director, Dec 1 2026: blank rows: an option or heading with no words (a mod's spacer, an empty title)
      -- is left out; a row nobody can read is nothing to choose)
      local nm = def and def.name ~= nil and tostring(def.name):gsub("%s", "") or ""
      if nm ~= "" then
        local g = groupOf(def)
        if last and g ~= last then rows[#rows + 1] = { sep = true } end
        rows[#rows + 1] = { def = def }
        last = g
      end
    end
    return rows
end

function ZeD_ContextList:_measure(lv, withHead)
    local T, tm = ZeD.T, ZeD.TM
    local f2 = T.fontF2
    local w = T.px(MIN_W)
    for _, r in ipairs(lv.rows) do
        if r.def then
            local tw = tm:MeasureStringX(f2, tostring(r.def.name or "")) + T.px(PAD_X) * 2 + T.px(ICON) + T.px(8) + T.px(16)
            -- (a note that changes while the menu is open is measured at its longest: a place's words)
            if r.def.note then
                local ns = (type(r.def.note) == "function") and string.rep("n", 16) or tostring(r.def.note)
                tw = tw + tm:MeasureStringX(T.fontF1, ns) + T.px(12)
            end
            if tw > w then w = tw end
        end
    end
    lv.w = math.min(w, T.px(MAX_W))
    local h = T.px(PAD_Y) * 2 + (withHead and T.px(HEAD_H) or 0)
    for _, r in ipairs(lv.rows) do h = h + (r.sep and T.px(SEP_H) or T.px(ROW_H)) end
    lv.h = h
end

-- place a level at (x, y), kept on screen (a cascade that would run off the
-- right opens to the left of its parent instead)
function ZeD_ContextList:_place(lv, x, y, parent)
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local pad = ZeD.T.px(8)
    if x + lv.w > sw - pad then
        x = parent and (parent.x - lv.w + ZeD.T.px(2)) or (sw - pad - lv.w)
    end
    if y + lv.h > sh - pad then y = math.max(pad, sh - pad - lv.h) end
    lv.x, lv.y = math.max(pad, x), math.max(pad, y)
end

function ZeD_ContextList:_firstLive(lv, from, dir)
    local n = #lv.rows
    local i = from
    for _ = 1, n do
        local r = lv.rows[i]
        if r and live(r.def) then return i end
        i = i + dir
        if i < 1 then i = n elseif i > n then i = 1 end
    end
    return nil
end

-- (Nov 14 2026, punch list 228d: 220's rules, as the strip has them (ZeD_ContextMenu:update). The list closes once the
-- player has walked more than this many tiles from where it opened, or changed floor; and a pad player's list left
-- with no pad focus takes the pad back, so B always reaches it.)
local WALK_OFF_TILES = 2

-- where the player stands now: {x, y, z}, or nil
local function standAt(pn)
    local p = getSpecificPlayer and getSpecificPlayer(pn)
    if not p then return nil end
    local ok, at = pcall(function() return { x = p:getX(), y = p:getY(), z = p:getZ(), veh = p:getVehicle() } end)   -- (veh: the car it sits in, or nil; beast W12)
    return ok and at or nil
end

function ZeD_ContextList:open()
    self._ctx.open = true
    self:_noteShown()
    -- (the director, Dec 1 2026: some menus showed a blank heading row: a target with no name to give gets no heading)
    local headOn = not self.noHead
    self._headName, self._headTex = nil, nil
    if headOn and not self.headText then
        -- (kept for prerender, Dec 22 2026: on a world menu the name is found by a scan of every object near the
        -- target, too much to do again on every frame the list is up)
        local ok, name, tex = pcall(ZeD.ContextMenu.Registry.getTargetDisplay, self._ctx.target, self._ctx.actions)
        self._headName, self._headTex = ok and name or nil, ok and tex or nil
        name = ok and name and tostring(name):gsub("^%s+", ""):gsub("%s+$", "") or ""
        if name == "" then headOn = false end
    end
    local top = { items = self._ctx.actions, head = headOn }
    top.rows = rowsOf(top.items)
    self:_measure(top, top.head)
    local x, y = self._anchorX, self._anchorY
    if self.anchorMode == "dock" then
        local psL = getPlayerScreenLeft and getPlayerScreenLeft(self.player) or 0
        local psT = getPlayerScreenTop and getPlayerScreenTop(self.player) or 0
        local psW = getPlayerScreenWidth and getPlayerScreenWidth(self.player) or getCore():getScreenWidth()
        local psH = getPlayerScreenHeight and getPlayerScreenHeight(self.player) or getCore():getScreenHeight()
        x = psL + math.floor((psW - top.w) / 2)
        y = psT + psH - top.h - ZeD.T.px(140)
    end
    top.sel = self:_firstLive(top, 1, 1) or 1
    -- The menu's best guess is the row it opens on (Overrides/ContextMenu.lua sets _zedGuessIdx). Opened by the mouse,
    -- the list opens with that row under the pointer, clamped to the screen as before; a row the clamp moves off the
    -- pointer stays lit as the selection until the mouse moves (_guessHold). (smart menu, the director, Nov 24 2026)
    local gDef = self._zedGuessIdx and top.items[self._zedGuessIdx]
    local gRow = nil
    for ri, r in ipairs(top.rows) do
        if gDef and r.def == gDef then gRow = ri; break end
    end
    self._guessHold = false
    local ry = nil   -- (the guessed row's top, from the level's top, when it goes under the pointer)
    if gRow then
        top.sel = gRow
        if self._zedGuessUnder and self.anchorMode ~= "dock" and ZeD.MenuGuess then
            local T = ZeD.T
            ry = T.px(PAD_Y) + (top.head and T.px(HEAD_H) or 0)
            for ri = 1, gRow - 1 do ry = ry + (top.rows[ri].sep and T.px(SEP_H) or T.px(ROW_H)) end
            -- (the pointer a margin in from the row's left edge, at its middle height)
            x, y = ZeD.MenuGuess.place(self._anchorX, self._anchorY, T.px(PAD_X), ry + math.floor(T.px(ROW_H) / 2),
                top.w, T.px(ROW_H) / 2, top.w, top.h, getCore():getScreenWidth(), getCore():getScreenHeight(), T.px(8))
        end
    end
    self:_place(top, x, y, nil)
    if ry then
        -- the clamp moved the row off the pointer: it stays lit as the selection anyway
        local ax, ay = self._anchorX, self._anchorY
        local onRow = ax >= top.x and ax < top.x + top.w and ay >= top.y + ry and ay < top.y + ry + ZeD.T.px(ROW_H)
        self._guessHold = not onRow
    end
    self._levels = { top }
    -- opened by the pad, the first row is marked at once; with the mouse, only the row it is on
    -- (the list's own player's input: in split screen each player's is their own)
    local D = ZeD.Input and ZeD.Input.Detector
    self._nav = (D and D.getMode and D.getMode(self.player) == "gamepad") and "pad" or "mouse"
    self._lastMx, self._lastMy = getMouseX(), getMouseY()   -- (the panel covers the screen: its mouse is the screen's)
    self:_notePress()
    self._openAt = standAt(self.player)   -- (where the player stood when it opened: walking away closes it, punch list 228d)
    if JoypadState and JoypadState.players and JoypadState.players[self.player + 1] then
        self._joyfocus = true
        pcall(function() if setJoypadIgnoreAimUntilCentered then setJoypadIgnoreAimUntilCentered(self.player, true) end end)
        pcall(function() if setJoypadFocus then setJoypadFocus(self.player, self) end end)
    end
    self:setWantKeyEvents(true)
    -- (split view: the menu of player 2 to 4 draws in that player's own theme, PlayerTheme.lua)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(self) end
    self:addToUIManager()
    pcall(function() self:bringToTop() end)
end

function ZeD_ContextList:close()
    if not self._ctx.open then return end
    self._ctx.open = false
    ZeD.ContextMenu.Registry.highlight(self, nil)   -- the outline goes with the menu
    -- (Nov 14 2026, punch list 228c: the pad goes back to what opened the menu (its origin), else to the focused
    -- ZeD window; an option that gave it to something new keeps it there. Focus.menuClosed.)
    local Fo = ZeD and ZeD.Input and ZeD.Input.Focus
    if Fo and Fo.menuClosed then
        Fo.menuClosed(self, self.player)
    else
        if self._joyfocus and setJoypadFocus then pcall(setJoypadFocus, self.player, nil) end
        if Fo and Fo.reclaimEngineFocus then Fo.reclaimEngineFocus(self.player) end
    end
    self._joyfocus = false
    -- the vanilla menu is a cached per-player singleton: hide it, never remove it
    if self.vanillaMenu then
        pcall(function() self.vanillaMenu:setVisible(false) end)
        self.vanillaMenu._zedSpawned = false
        self.vanillaMenu._zedMenu = nil
    end
    self:removeFromUIManager()
end

-- ----------------------------------------------------------------------------
-- actions
-- ----------------------------------------------------------------------------
-- the children of a def, filled lazily when a mod adds them only on hover
local function childrenOf(self, def)
    if def.subOption and def._vanillaMenu and (not def.children or #def.children == 0) then
        local vm, opt = def._vanillaMenu, def.vanillaRef
        if opt and opt.onSubMenu then pcall(function() opt:onSubMenu(vm, opt) end) end
        if vm.getSubMenu then
            local ok, sub = pcall(function() return vm:getSubMenu(def.subOption) end)
            local mk = ZeD.ContextMenu.Registry._makeActionDef
            if ok and sub and sub.options and #sub.options > 0 and mk then
                def.children = {}
                for j, so in ipairs(sub.options) do def.children[#def.children + 1] = mk(so, j, sub, self._ctx.target) end
            end
        end
    end
    return def.children
end

-- open the submenu of level li's selected row (focus = select its first row)
function ZeD_ContextList:_openSub(li, focus)
    local lv = self._levels[li]
    local r = lv and lv.rows[lv.sel]
    if not (r and r.def) or disabled(r.def, self._ctx.target) then return false end
    local kids = childrenOf(self, r.def)
    if not (kids and #kids > 0) then return false end
    for i = #self._levels, li + 1, -1 do self._levels[i] = nil end
    local sub = { items = kids, parentRow = lv.sel }
    sub.rows = rowsOf(kids)
    self:_measure(sub, false)
    local ry = lv.y + (r.y or 0)
    self:_place(sub, lv.x + lv.w - ZeD.T.px(2), ry - ZeD.T.px(PAD_Y), lv)
    sub.sel = focus and (self:_firstLive(sub, 1, 1) or 1) or nil
    self._levels[li + 1] = sub
    return true
end

-- run (or open) the selected row of the deepest focused level
function ZeD_ContextList:confirm(li)
    li = li or #self._levels
    local lv = self._levels[li]
    local r = lv and lv.sel and lv.rows[lv.sel]
    if not (r and live(r.def)) then return end
    if disabled(r.def, self._ctx.target) then return end
    if self:_openSub(li, true) then return end
    -- (an item menu remembers the pick for its kind of item: the next one starts there; smart menu, the director,
    -- Nov 24 2026)
    if self._zedGuessType and ZeD.MenuGuess then
        local names, parents = self:_pathTo(li), {}
        names[#names + 1] = r.def.name
        for k = 1, li - 1 do
            local pr = self._levels[k] and self._levels[k + 1] and self._levels[k].rows[self._levels[k + 1].parentRow]
            if pr and pr.def then parents[#parents + 1] = pr.def end
        end
        pcall(ZeD.MenuGuess.notePick, self.player, self._zedGuessType, names, r.def, parents)
    end
    -- (fired through ZeD.Popups.firing: an action the row queues does not shut a list that stays open, keepOpen)
    if r.def.onFire then
        if ZeD.Popups then pcall(ZeD.Popups.firing, r.def.onFire, self._ctx.target)
        else pcall(r.def.onFire, self._ctx.target) end
    end
    if r.def.keepOpen and self._ctx.open then return end
    self:close()
end

function ZeD_ContextList:cancel()
    if #self._levels > 1 then self._levels[#self._levels] = nil else self:close() end
end

-- A mod rebuilt the game's menu while this list is open (ModSupport/ResponsiveUI.lua): the new actions go in where
-- the old ones were. Each level stays where it is; its open submenu and its selected row are found again by name
-- (and which one of that name). A level whose row is gone closes; a selected row that is gone leaves the selection
-- on the nearest choice at the same place.
local function rowOf(rows, def)
    for ri, r in ipairs(rows) do if r.def == def then return ri end end
    return nil
end
function ZeD_ContextList:refreshTree(tree, target)
    local R = ZeD.ContextMenu.Registry
    local old, lit = self._levels, self._hlDef
    self._ctx.actions, self._ctx.target = tree, target
    if not self.noHead and not self.headText then
        -- (the heading is worked out again only here and in :open, where its target and actions are set)
        local ok, name, tex = pcall(R.getTargetDisplay, target, tree)
        self._headName, self._headTex = ok and name or nil, ok and tex or nil
    end
    self._relightDef = nil
    local levels, items, parentRow = {}, tree, nil
    for li, lv in ipairs(old) do
        local nl = { items = items, head = lv.head, parentRow = parentRow }
        nl.rows = rowsOf(items)
        self:_measure(nl, nl.head)
        self:_place(nl, lv.x, lv.y, levels[li - 1])
        local was = lv.sel and lv.rows[lv.sel] and lv.rows[lv.sel].def
        local _, now = R.findByKey(items, R.keyOf(lv.items, was))
        if now then nl.sel = rowOf(nl.rows, now)
        elseif lv.sel then nl.sel = self:_firstLive(nl, math.min(lv.sel, #nl.rows), 1) end
        if li == 1 and not nl.sel then nl.sel = self:_firstLive(nl, 1, 1) or 1 end
        if was and was == lit then self._relightDef = nl.sel and nl.rows[nl.sel] and nl.rows[nl.sel].def end
        levels[li] = nl
        local nx = old[li + 1]
        local opened = nx and lv.rows[nx.parentRow] and lv.rows[nx.parentRow].def
        local _, pdef = R.findByKey(items, R.keyOf(lv.items, opened))
        local kids = pdef and R.childrenOf(pdef, target)
        if not (kids and #kids > 0) then break end
        items, parentRow = kids, rowOf(nl.rows, pdef)
    end
    self._levels = levels
    -- the pointer's resting row follows its level's selection (the rest still opens a submenu)
    local hl = self._hoverLi
    if hl and levels[hl] and levels[hl].sel then self._hoverRow = hl .. ":" .. levels[hl].sel
    else self._hoverLi, self._hoverRow = nil, nil end
end

function ZeD_ContextList:move(dir)
    local lv = self._levels[#self._levels]
    if not lv then return end
    local n = #lv.rows
    local i = (lv.sel or 0) + dir
    if i < 1 then i = n elseif i > n then i = 1 end
    lv.sel = self:_firstLive(lv, i, dir) or lv.sel
end

-- ----------------------------------------------------------------------------
-- drawing
-- ----------------------------------------------------------------------------
local _focus, _dim = { focused = true, pad = true }, {}

-- ZeD.Popups' hooks (ZeD_Popups.lua, the director, Nov 23 2026): the list shuts itself on a press outside, Esc / B
-- and walking away; ZeD.Popups adds the rest of rule c: an action queued, or a key meant for the game.
function ZeD_ContextList.popIsOpen(l) return l._ctx.open == true end
function ZeD_ContextList.popClose(l) l:close() end

function ZeD_ContextList:prerender()
    if not self._ctx.open then return end
    if ZeD.Popups then
        local po = ZeD.Popups.opts(self, "ctx", ZeD_ContextList.popIsOpen, self.player)
        po.selfClosing, po.noMove = true, true
        ZeD.Popups.shown(po.key, nil, ZeD_ContextList.popClose, po)
    end
    self:clearHitZones()
    local hl = nil   -- the row that lights the game's outline, found while the rows draw
    local A = ZeD.Atoms
    local T, tm = ZeD.T, ZeD.TM
    local f1, f2 = T.fontF1, T.fontF2
    local rowH, padX, padY, sepH = T.px(ROW_H), T.px(PAD_X), T.px(PAD_Y), T.px(SEP_H)
    local s1, bs, ac, hv = T.surf1, T.borderS, T.accent, T.hover
    local u = T.hair
    local mx, my = getMouseX(), getMouseY()
    local nav = self._nav
    local balloon = nil
    local topLi = self:_levelAt(mx, my)   -- the one level the pointer is on
    local below = self.height or getCore():getScreenHeight()   -- (the list covers the screen: a row from here down is not seen)
    for li, lv in ipairs(self._levels) do
        local x, y, w, h = lv.x, lv.y, lv.w, lv.h
        lv.inkRow = nil
        A.drawHardShadow(self, x, y, w, h)
        self:drawRect(x, y, w, h, 1, s1.r, s1.g, s1.b)
        local cy = y + padY
        -- the top level names what it acts on (the strip's target card, as a heading)
        if lv.head then
            local name, tex = self._headName, self._headTex
            -- a menu of its own may name itself (the mark strip's "Crowbar in lists", its icon)
            if self.headText then name, tex = self.headText, nil end
            local d = T.text   -- (the heading in the rows' own text color, every theme: the director, Nov 22 2026, "match the rows")
            local tx = x + padX
            if self.headPx then
                local isz = T.px(ICON)
                A.drawPxIcon(self, self.headPx, tx, cy + math.floor((T.px(HEAD_H) - isz) / 2), isz, 1, d)
                tx = tx + isz + T.px(6)
            elseif tex and tex.getWidth then
                local isz = T.px(ICON)
                self:drawTextureScaledAspect(tex, tx, cy + math.floor((T.px(HEAD_H) - isz) / 2), isz, isz, 1, 1, 1, 1)
                tx = tx + isz + T.px(6)
            end
            -- (the name as the game writes it: an item's own name keeps its case)
            self:drawText(A.truncateText(tostring(name or ""), f1, x + w - padX - tx),
                tx, cy + math.floor((T.px(HEAD_H) - (T.fontF1H or tm:getFontHeight(f1))) / 2), d.r, d.g, d.b, d.a or 1, f1)
            cy = cy + T.px(HEAD_H)
            self:drawRect(x, cy - u, w, u, bs.a, bs.r, bs.g, bs.b)
        end
        for ri, r in ipairs(lv.rows) do
            if r.sep then
                self:drawRect(x + u, cy + math.floor((sepH - u) / 2), w - 2 * u, u, bs.a, bs.r, bs.g, bs.b)
                cy = cy + sepH
            elseif r.def.heading then
                -- a group's small label (F1, dim, sentence case): not a choice
                r.y = cy - y
                local d = T.textDim
                self:drawText(A.truncateText(A.textCase(tostring(r.def.name or "")), f1, w - padX * 2), x + padX,
                    cy + math.floor((rowH - (T.fontF1H or tm:getFontHeight(f1))) / 2), d.r, d.g, d.b, d.a or 1, f1)
                self:addHitZone("row:" .. li .. ":" .. ri, x, cy, w, rowH)
                cy = cy + rowH
            elseif cy >= below and lv.sel ~= ri and not (self._levels[li + 1] and self._levels[li + 1].parentRow == ri) then
                -- (a level taller than the screen, a recipe book's "Use in crafting" with 1,000 rows: the rows past the
                -- screen's edge are placed, never drawn. Dec 22 2026)
                r.y = cy - y
                cy = cy + rowH
            else
                local def = r.def
                r.y = cy - y
                local off = disabled(def, self._ctx.target)
                local over = li == topLi and mx >= x and mx < x + w and my >= cy and my < cy + rowH
                -- (the best guess the clamp kept off the pointer reads as pointed until the mouse moves; smart menu,
                -- the director, Nov 24 2026)
                if li == 1 and self._guessHold then over = true end
                local isSel = (lv.sel == ri)
                local openParent = self._levels[li + 1] and self._levels[li + 1].parentRow == ri
                -- the row the cue is on, the deepest level's winning (a submenu with nothing picked
                -- yet leaves its parent lit). For the mouse lv.sel outlives the pointer, so it counts
                -- only on the row the mouse is on, or one whose submenu is open.
                local pointed = isSel and (nav ~= "mouse" or over or openParent)
                if pointed then hl = def end
                -- the row whose submenu is open is selected: the one accent wash
                if openParent then
                    self:drawRect(x + u, cy, w - 2 * u, rowH, T.selectionA, ac.r, ac.g, ac.b)
                end
                -- the cue for the row the selection is on: the pad's mark, or the hover wash
                local onFocus = false
                if isSel then
                    if nav == "pad" then
                        _focus.win = self
                        onFocus = ZeD.Focus.mark(self, x + u, cy, w - 2 * u, rowH, _focus)
                        -- (the row whose words are on the focus ink, for a menu that draws more on its rows)
                        if onFocus then lv.inkRow = ri end
                    elseif nav == "key" or over then
                        self:drawRect(x + u, cy, w - 2 * u, rowH, hv.a or 1, hv.r, hv.g, hv.b)
                    end
                end
                local a = off and T.disabledAlpha or 1
                -- on a wash of 0.5 or more the label is the focus ink
                local tc = onFocus and T.textOnFocus or T.text
                local ix = x + padX
                local isz = T.px(ICON)
                if def.check ~= nil then
                    -- a choice that is on or off: the checkbox in the icon's place
                    local cs = T.checkboxSz
                    A.drawCheckbox(self, ix + math.floor((isz - cs) / 2), cy + math.floor((rowH - cs) / 2), checked(def), false, off)
                elseif def.pxIcon then
                    -- at rest a pair's mark takes the theme's shade of its color (punch list 138); the row the
                    -- selection is on keeps the whole icon in its words' color
                    A.drawPxIcon(self, def.pxIcon, ix, cy + math.floor((rowH - isz) / 2), isz, a, tc, (not pointed and not openParent) and T.marks or nil)
                elseif def.iconTexture then
                    -- (def.iconColor: an icon pack's color, picked by the player: ModSupport/ContextMenuIconPacks.lua)
                    local tint = def.iconTintable and tc or def.iconColor or T.iconWhite
                    local draw = def.iconTrim and A.drawIconTrim or A.drawIcon   -- (punch list 200: world sprites cropped)
                    draw(self, def.iconTexture, ix, cy + math.floor((rowH - isz) / 2), isz, a, tint)
                end
                local tx = ix + isz + T.px(8)
                local hasKids = (def.children and #def.children > 0) or def.subOption
                local right = x + w - padX - (hasKids and T.px(10) or 0)
                -- a state that is bad (it cannot be done) is a red square, the words stay the default ink
                if def.stateKind and def.stateKind(self._ctx.target) == "bad" then
                    local sq = T.px(6)
                    local dc = T.danger
                    _dim.r, _dim.g, _dim.b, _dim.a = dc.r, dc.g, dc.b, (dc.a or 1) * a
                    A.drawStatusDot(self, right - sq, cy + math.floor((rowH - sq) / 2), _dim, sq)
                    right = right - sq - T.px(6)
                end
                local ns = def.note
                if type(ns) == "function" then
                    local okN, v = pcall(ns)
                    ns = okN and v or nil
                end
                if ns then
                    ns = tostring(ns)
                    local nw = tm:MeasureStringX(f1, ns)
                    local nc = onFocus and T.textOnFocus or T.textDim
                    self:drawText(ns, right - nw, cy + math.floor((rowH - (T.fontF1H or tm:getFontHeight(f1))) / 2),
                        nc.r, nc.g, nc.b, (nc.a or 1) * a, f1)
                    right = right - nw - T.px(8)
                end
                self:drawText(A.truncateText(tostring(def.name or ""), f2, right - tx), tx,
                    cy + math.floor((rowH - (T.fontF2H or tm:getFontHeight(f2))) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * a, f2)
                if hasKids then
                    A.drawTriangleRight(self, x + w - padX - T.px(6), cy + math.floor((rowH - T.px(8)) / 2), T.px(8), onFocus and T.textOnFocus or T.textDim)
                end
                self:addHitZone("row:" .. li .. ":" .. ri, x, cy, w, rowH)
                if isSel and (nav ~= "mouse" or over or openParent) and (def.body or def.bodyRich or def.state) then
                    local body = def.body or ""
                    local st = def.state and def.state(self._ctx.target) or ""
                    if body ~= "" or st ~= "" or def.bodyRich then
                        balloon = self._bl
                        if not balloon then balloon = { a = {} }; self._bl = balloon end
                        balloon.def, balloon.li, balloon.body, balloon.st = def, li, body, st
                        balloon.key = li .. ":" .. ri
                        balloon.a.x, balloon.a.y, balloon.a.w, balloon.a.h = x, cy, w, rowH
                    end
                end
                cy = cy + rowH
            end
        end
        -- the level's frame, last: nothing of its own covers it
        A.frame(self, x, y, w, h, bs)
    end
    ZeD.ContextMenu.Registry.highlight(self, hl)   -- every frame, as the game's menu render does
    -- the pointed row's tooltip, in a balloon beside the row with its tail on it (System 7's
    -- Balloon Help): at once for the pad and the keys, after the shared hover delay for the
    -- mouse. With the pointer moved off the row onto the balloon, it stays.
    local ready = A.hoverReady(self._hv, balloon and balloon.key or nil)
    if balloon and (nav ~= "mouse" or ready) then
        self:_drawBalloon(balloon)
    elseif not balloon and nav == "mouse" and ZeD.Balloon then
        ZeD.Balloon.redrawHeld(self, self)
    end
    ZeD.Focus.drawOverlay(self, self)
end

-- the path of submenu names down to level li (the parents' selected rows)
function ZeD_ContextList:_pathTo(li)
    local path = {}
    for k = 1, li - 1 do
        local lv = self._levels[k]
        local nx = self._levels[k + 1]
        local r = lv and nx and lv.rows[nx.parentRow]
        if r and r.def and r.def.name then path[#path + 1] = tostring(r.def.name) end
    end
    return path
end

-- b = { def, li, body, st, key, a = the row in screen px (the list covers the screen from 0, 0) }
function ZeD_ContextList:_drawBalloon(b)
    local def = b.def
    local sig = b.key .. "\1" .. tostring(def) .. "\1" .. b.body .. "\1" .. b.st
    local c = self._blC
    if not c or self._blSig ~= sig then
        c = { kind = "rich", title = tostring(def.name or ""), path = self:_pathTo(b.li) }
        if def.bodyRich then
            c.req, c.pic = def.bodyRich, def.tipTex
        else
            if b.body ~= "" then
                local lines = {}
                for para in b.body:gmatch("[^\n]+") do lines[#lines + 1] = para end
                c.lines = lines
            end
            -- the reason it cannot be done, when the body does not already say it
            if b.st ~= "" and b.st ~= b.body then
                local bad = def.stateKind and def.stateKind(self._ctx.target) == "bad"
                c.req = { rows = {}, conds = { { t = b.st, st = bad and "bad" or nil } }, sig = b.st }
            end
        end
        self._blC, self._blSig = c, sig
    end
    local ox, oy = self:getAbsoluteX(), self:getAbsoluteY()
    local a = b.a
    local sa = self._blA
    if not sa then sa = {}; self._blA = sa end
    sa.x, sa.y, sa.w, sa.h, sa.below, sa.noFlip = ox + a.x, oy + a.y, a.w, a.h, nil, nil
    ZeD.Balloon.draw(self, c, sa, "right", { key = "list:" .. sig, prio = 2, owner = self })
end

-- ----------------------------------------------------------------------------
-- mouse: the pointed row is the selection; hovering a submenu row opens it
-- ----------------------------------------------------------------------------
-- The deepest level whose box holds the point. A cascade drawn over its parent is the
-- one that takes the pointer there; the parent's rows under it do not exist. (hitZoneAt
-- answers the first zone registered, the top level's, so it alone put the parent's row
-- under the cascade and the cascade closed the moment the pointer crossed it.)
function ZeD_ContextList:_levelAt(x, y)
    for li = #self._levels, 1, -1 do
        local lv = self._levels[li]
        if x >= lv.x and x < lv.x + lv.w and y >= lv.y and y < lv.y + lv.h then return li end
    end
    return nil
end

local function rowAt(self, x, y)
    local top = self:_levelAt(x, y)
    if not top then return nil end
    -- only that level's rows answer; its padding or heading answers nothing
    for _, z in ipairs(self._hitZones) do
        if type(z.id) == "string" and self:hitTest(x, y, z.x, z.y, z.w, z.h) then
            local li, ri = z.id:match("^row:(%d+):(%d+)$")
            if tonumber(li) == top then return top, tonumber(ri) end
        end
    end
    return nil
end

-- true when the list's player walked off from where it opened (punch list 228d)
function ZeD_ContextList:_walkedOff()
    -- (punch 306c, Ache Dec 9 2026: only a list the pad is working; a mouse list stays up while the player walks, as
    -- the game's own menu does, and a click elsewhere or Escape shuts it)
    if not self._joyfocus then return false end
    local now = standAt(self.player)
    if not now then return false end
    local at = self._openAt
    if not at then self._openAt = now; return false end   -- (a list that did not come through :open: from here)
    -- (beast W12: a seated player moves with the car, so the walk-off rule only applies on foot; getting in, out
    -- or changing vehicle still closes the list)
    if now.veh ~= at.veh then return true end
    if now.veh then return false end
    local dx, dy = now.x - at.x, now.y - at.y
    return dx * dx + dy * dy > WALK_OFF_TILES * WALK_OFF_TILES or math.floor(now.z) ~= math.floor(at.z)
end

function ZeD_ContextList:update()
    ZeD_Panel.update(self)
    if not self._ctx.open then return end
    if self:_walkedOff() then
        self:close()
        return
    end
    if self._joyfocus and getJoypadFocus and getJoypadFocus(self.player) == nil and self:isReallyVisible() then
        pcall(setJoypadFocus, self.player, self)
    end
    local mx, my = self:getMouseX(), self:getMouseY()
    if self._lastMx == nil then
        -- (a list that did not come through :open, the window box's menu: who opened it)
        local D = ZeD.Input and ZeD.Input.Detector
        self._nav = (self._joyfocus and D and D.getMode and D.getMode(self.player) == "gamepad") and "pad" or "mouse"
        self._lastMx, self._lastMy = mx, my
    end
    if mx == self._lastMx and my == self._lastMy then
        -- the controller keeps its row while the mouse rests; a pointer resting on a row still opens its submenu.
        -- The test is the pointer itself (still on the row the mouse picked, and that row still the selection),
        -- not who moved last: a key or a pad event in between left the old test waiting for the next move.
        local hl = self._hoverLi
        if hl and not self._levels[hl + 1] and getTimestampMs() - (self._hoverAt or 0) > 180 then
            local li, ri = rowAt(self, mx, my)
            local lv = self._levels[hl]
            if li == hl and lv and lv.sel == ri and self._hoverRow == li .. ":" .. ri then
                self._hoverLi = nil   -- (one try per rest: a row with no submenu is not asked again every update)
                self:_openSub(hl, false)
            end
        end
        return
    end
    self._lastMx, self._lastMy = mx, my
    self._nav = "mouse"
    self._guessHold = false   -- (the mouse moved: the pointer picks again; smart menu, the director, Nov 24 2026)
    local li, ri = rowAt(self, mx, my)
    if not li then return end
    local lv = self._levels[li]
    if not lv then return end
    if not live(lv.rows[ri] and lv.rows[ri].def) then return end   -- (a heading is not a choice)
    local key = li .. ":" .. ri
    if lv.sel ~= ri or self._hoverRow ~= key then
        -- (the first row is selected when the list opens, so a row the pointer reaches starts its rest even if selected)
        if lv.sel ~= ri then
            lv.sel = ri
            for k = #self._levels, li + 1, -1 do self._levels[k] = nil end
        end
        self._hoverAt, self._hoverRow, self._hoverLi = getTimestampMs(), key, li
    end
    -- System 7 opens a hierarchical menu once the pointer rests on its row
    if self._hoverRow == li .. ":" .. ri and not self._levels[li + 1] and getTimestampMs() - (self._hoverAt or 0) > 180 then
        self:_openSub(li, false)
    end
end

-- A list opened by a press (a picker's zone answers on the button going down) gets
-- that click's release too: it must not close the list or choose under it — without
-- this guard the loadout and Journal pickers stayed open only while the button was
-- held. Dragged onto a row, the release still chooses it, as a System 7 pull-down
-- does.
function ZeD_ContextList:_notePress()
    self._openPress = isMouseButtonDown and isMouseButtonDown(0) and true or false
    self._openPx, self._openPy = getMouseX(), getMouseY()
end

function ZeD_ContextList:onMouseDown(x, y) self._openPress = false; return true end

function ZeD_ContextList:onMouseUp(x, y)
    local li, ri = rowAt(self, x, y)
    if self._openPress then
        self._openPress = false
        local moved = math.abs(getMouseX() - (self._openPx or 0)) + math.abs(getMouseY() - (self._openPy or 0)) > ZeD.T.px(4)
        if not (li and moved) then return true end
    end
    if not li then self:close(); return true end
    local lv = self._levels[li]
    if not live(lv.rows[ri] and lv.rows[ri].def) then return true end
    lv.sel = ri
    for k = #self._levels, li + 1, -1 do self._levels[k] = nil end
    self:confirm(li)
    return true
end

function ZeD_ContextList:onRightMouseDown(x, y)
    -- (a row a mod ticks on a right-click keeps the menu up)
    local li, ri = rowAt(self, x, y)
    local r = li and self._levels[li].rows[ri]
    if r and ZeD.ContextMenu.modPress(self, r.def, "onRightMouseUp", x, y) then return true end
    self:close()
    return true
end
-- (punch 306c, QA Dec 9 2026: the list covers the screen, so the game never tells it of a press "outside", and a
-- press that lands on a window drawn over it never reaches it. With the walk-off rule now for the pad only, a mouse
-- list stayed up. ZeD's own press listener (ZeD_MouseTick) hears every press: one off the list's boxes shuts it, as a
-- release off its rows does. The press that opened it, or one in the first moments after, is let be.)
ZeD_ContextList.OPEN_GRACE_MS = 150
-- the open list a press off its boxes shuts (every :open, the window box's menu's too, ZeD_WindowMenu)
function ZeD_ContextList:_noteShown()
    ZeD_ContextList._shown, self._openedAt = self, getTimestampMs()
    if not ZeD_ContextList._listening and ZeD.MouseTick and ZeD.MouseTick.listen then
        ZeD_ContextList._listening = true
        ZeD.MouseTick.listen(function(b, x, y) return ZeD_ContextList.onAnyPress(b, x, y) end)
    end
end
function ZeD_ContextList.onAnyPress(button, x, y)
    local l = ZeD_ContextList._shown
    if not (l and l._ctx and l._ctx.open) then return end
    if getTimestampMs() - (l._openedAt or 0) < ZeD_ContextList.OPEN_GRACE_MS then return end
    -- (a place the list's owner keeps for itself: the window box that toggles its menu, ZeD_WindowMenu:keepsPress)
    if l.keepsPress and l:keepsPress(x, y) then return end
    -- (a press on the list's own boxes, rows or not, is left to its release, ZeD_ContextList:onMouseUp)
    if l:_levelAt(x - l:getAbsoluteX(), y - l:getAbsoluteY()) then return end
    l:close()
end
function ZeD_ContextList:onRightMouseUp(x, y) return true end
-- (as an arrow key: the wheel's row is lit though the pointer rests on another, until the mouse moves; nothing was lit
-- after a notch. Dec 22 2026)
function ZeD_ContextList:onMouseWheel(del) self._nav = "key"; self:move(del > 0 and 1 or -1); return true end

-- ----------------------------------------------------------------------------
-- controller and keyboard
-- ----------------------------------------------------------------------------
-- (directions only in onJoypadDir*: the engine fires onJoypadDown for the same
-- D-pad press too, and handling both moves twice)
function ZeD_ContextList:onJoypadDown(button)
    self._nav = "pad"
    if button == Joypad.AButton then self:confirm()
    elseif button == Joypad.BButton then self:cancel()
    elseif button == Joypad.YButton then
        local lv = self._levels[#self._levels]
        local r = lv and lv.sel and lv.rows[lv.sel]
        if r then ZeD.ContextMenu.modPress(self, r.def, "onJoypadDown", button) end
    end
end
function ZeD_ContextList:onJoypadDirUp() self._nav = "pad"; self:move(-1) end
function ZeD_ContextList:onJoypadDirDown() self._nav = "pad"; self:move(1) end
function ZeD_ContextList:onJoypadDirRight() self._nav = "pad"; self:_openSub(#self._levels, true) end
function ZeD_ContextList:onJoypadDirLeft() self._nav = "pad"; if #self._levels > 1 then self:cancel() end end

local NAV = {}
function ZeD_ContextList:isKeyConsumed(key) return NAV[key] == true end
function ZeD_ContextList:onKeyPress(key)
    -- (only the menu's own keys hand the selection to the keyboard: a modifier or another key
    -- the menu ignores leaves the mouse's row and its balloon alone)
    if NAV[key] then self._nav = "key" end
    if key == Keyboard.KEY_UP then self:move(-1)
    elseif key == Keyboard.KEY_DOWN then self:move(1)
    elseif key == Keyboard.KEY_RIGHT then self:_openSub(#self._levels, true)
    elseif key == Keyboard.KEY_LEFT then if #self._levels > 1 then self:cancel() end
    elseif key == Keyboard.KEY_RETURN then self:confirm()
    elseif key == Keyboard.KEY_ESCAPE then ZeD.ContextList.escNow(); self:cancel() end
end
-- (punch list 295c, QA Dec 5 2026: Escape shut the menu as the key went down, and the game's pause menu, which opens
-- as the key comes up (OnKeyPressed), opened too, the menu being gone by then. The key's release is now the menu's
-- too: an Escape taker swallows the one release that follows a menu's own Escape.)
ZeD.ContextList = ZeD.ContextList or {}
function ZeD.ContextList.escNow() ZeD.ContextList._escAt = getTimestampMs() end
function ZeD.ContextList.takeEscape()
    local t = ZeD.ContextList._escAt
    ZeD.ContextList._escAt = nil
    return t ~= nil and getTimestampMs() - t < 1000
end
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
ZeD.EscapeTakers.contextMenu = ZeD.ContextList.takeEscape
if Keyboard then
    NAV = { [Keyboard.KEY_UP] = true, [Keyboard.KEY_DOWN] = true, [Keyboard.KEY_LEFT] = true,
            [Keyboard.KEY_RIGHT] = true, [Keyboard.KEY_RETURN] = true, [Keyboard.KEY_ESCAPE] = true }
end
