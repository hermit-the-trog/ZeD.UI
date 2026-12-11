-- ZeD-UI/42/media/lua/client/ZeD/ListRefresh.lua
-- ============================================================================
-- WHAT OTHER MODS DO AS THE GAME LISTS A CONTAINER (1.2, Dec 10 2026). Client;
-- a helper, no component of its own (InventoryRenderer asks it).
--
-- Many mods work on a container's things as the game's list is filled, around
-- ISInventoryPane.refreshContainer: a new category, a name in the player's
-- language, a picture for a weapon's parts. ZeD's lists never fill that list,
-- so a crate's things stayed as they were until they were carried.
--
-- HOW: before ZeD lists a container, the game's function, with every mod's
-- around it, is run on a list of its own, never shown (RowMarks' stand-in, so
-- nothing is drawn). The game's own part sees an empty container, so it costs
-- nothing; the mods see the real one. Only when a mod works on that function,
-- and for one container at most every EVERY_MS unless its count changed. Six
-- errors end it for the session.
-- ============================================================================

require "ISUI/ISInventoryPane"
require "ZeD/ZeD_StepAside"
require "ZeD/RowMarks"

ZeD = ZeD or {}
ZeD.ListRefresh = ZeD.ListRefresh or {}
local L = ZeD.ListRefresh

local EVERY_MS = 10000
local KEPT     = 64      -- containers remembered
local ERRORS   = 6

local seenFn, wanted = nil, false
--- Does any mod work on the game's filling of its list? (a comparison)
function L.on()
    local fn = ISInventoryPane and ISInventoryPane.refreshContainer
    if fn ~= seenFn then
        seenFn = fn
        wanted = fn ~= nil and ZeD.StepAside.ownerOfFn(fn) ~= nil
    end
    return wanted and not L._dead
end

local function nothing() end
local function no() return false end
local NONE = { size = function() return 0 end, get = nothing }
local EMPTY = { getItems = function() return NONE end, setDrawDirty = nothing, isDrawDirty = no }
local HIDDEN = { setVisible = nothing }

-- the stand-in: the game's part begins at saveSelection and ends at updateWorldObjectHighlight
local pane, real = nil, nil
local function makePane(box)
    local p = ZeD.RowMarks.newPane(box)
    p.refreshContainer = nil   -- (the class's: the game's and every mod's)
    p.collapsed = {}
    p.collapseAll, p.expandAll = HIDDEN, HIDDEN
    p.saveSelection = function(self, t) self.inventory = EMPTY; return t end
    p.restoreSelection, p.updateScrollbars, p.onMouseMove = nothing, nothing, nothing
    p.isMouseOver = no
    p.updateWorldObjectHighlight = function(self) self.inventory = real end
    return p
end

local done, doneN, errors = {}, 0, 0   -- container -> { n = its count, at = when }

--- ZeD is about to list inv (playerObj's window): the mods' work on it first.
function L.run(inv, playerObj)
    if not L.on() or inv == nil or not playerObj then return end
    if ZeD.NearbyLoot and ZeD.NearbyLoot.isProxy(inv) then return end   -- (its one list: no container)
    local now, n = getTimestampMs(), inv:getItems():size()
    local d = done[inv]
    if d and d.n == n and now >= d.at and now - d.at < EVERY_MS then return end
    if not d then
        if doneN >= KEPT then done, doneN = {}, 0 end
        d = {}
        done[inv], doneN = d, doneN + 1
    end
    d.n, d.at = n, now
    local ok, err = pcall(function()
        pane = pane or makePane(inv)
        local pn = playerObj:getPlayerNum()
        local page = ZeD.RowMarks.pageOf(inv, playerObj, pn)
        real = inv
        pane.player, pane.inventory = pn, inv
        pane.parent, pane.inventoryPage = page or {}, page or {}
        pane.hotbar = getPlayerHotbar and getPlayerHotbar(pn) or nil
        pane:refreshContainer()
    end)
    real = nil
    if not ok then
        pane = nil
        errors = errors + 1
        if ZeD.logOnce then ZeD.logOnce("ListRefresh: a mod's work on an inventory list failed", err) end
        if errors >= ERRORS then L._dead = true end
    end
end

return L
