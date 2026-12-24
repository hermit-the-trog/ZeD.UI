-- ZeD-UI/42/media/lua/client/ZeD/InventoryPicked.lua
-- ============================================================================
-- THE PICKED LINE. Client; the help line's resting words for an inventory side
-- (the Character window's inventory and bags, the World window's containers).
-- The help line explains what the pointer rests on; on nothing with help, it
-- says this.
--
-- Like the Finder's "3 of 48 selected": while rows are picked (a click, Ctrl or
-- Shift, a box drawn round them, or the controller's marks) the line says
-- "3 of 48 picked | 4.2 kg", so a pile's weight shows before it is moved. With
-- nothing picked it says nothing (nil): the count and the weight are the
-- heading's job, so this line no longer repeats either (QA's visual noise
-- audit 1, Nov 20 2026).
--
-- A picked stack row counts every thing in it, as a drag of that row moves the
-- whole stack (InventoryRenderer.dragItems): a closed stack, or any stack in the
-- grid. An open stack's rows each count their own thing. The weight is summed
-- as the rows sum a stack (getUnequippedWeight) and shown as the rows show it,
-- one decimal.
--
-- Several columns: every picked thing in every shown column, against what all
-- the shown columns hold.
--
-- The inventory draws every frame and a pick can be hundreds of rows, so the
-- picks are looked at every CHECK_MS, not per frame, and weighed only when they
-- changed. A pick that stays put is weighed again every REWEIGH_MS: a bottle
-- drunk from while picked shows its new weight.
--
-- A picked thing that has left every shown list (eaten, crafted away, moved,
-- taken by someone) drops out of the picks at the same look (P.prune).
-- ============================================================================

ZeD = ZeD or {}
ZeD.InventoryPicked = ZeD.InventoryPicked or {}
local P = ZeD.InventoryPicked

local CHECK_MS   = 100    -- how often the picks are looked at
local ASK_MAX    = 300    -- list searches in one look
local REWEIGH_MS = 1000   -- how often an unchanged pick is weighed again

P.CHECK_MS, P.REWEIGH_MS = CHECK_MS, REWEIGH_MS

local function nowMs() return getTimestampMs and getTimestampMs() or 0 end

-- is this container shown as a grid (its List | Grid toggle)? Asked once per list per look, never per row
local function isGrid(inv, playerObj)
    local IR = ZeD.InventoryRenderer
    if not (inv and IR and IR.containerKey and IR.isGridKey) then return false end
    local ok, g = pcall(function() return IR.isGridKey(IR.containerKey(inv, playerObj), playerObj) end)   -- (the player's own choice, split view)
    return ok and g == true
end

-- one list's picks into the set: sel the picked rows, stacks row -> its stack, open stack key -> true
-- cols: the shown columns, asked for a row that is none of this list's (a window may pick a thing in the list its panel
-- is on, Inspect's garment: a closed stack there counted as one thing. Dec 22 2026, c09-B4)
local function addList(set, n, sel, stacks, open, inv, playerObj, cols)
    local grid = nil
    for it in pairs(sel) do
        local stk = stacks and stacks[it]
        local rows = nil
        if stk == nil and cols then
            for i = 1, #cols do
                local cs = cols[i]
                local s2 = cs.stacks and cs.stacks[it]
                if s2 then
                    if s2.count and s2.count > 1 and s2.items
                        and (not (cs.expandedStacks and cs.expandedStacks[s2.key]) or isGrid(cs.inventory, playerObj)) then
                        rows = s2.items
                    end
                    break
                end
            end
        elseif stk and stk.count and stk.count > 1 and stk.items then
            if grid == nil then grid = isGrid(inv, playerObj) end
            if grid or not (open and open[stk.key]) then rows = stk.items end
        end
        if rows then
            for _, si in ipairs(rows) do
                if not set[si] then set[si] = true; n = n + 1 end
            end
        elseif not set[it] then
            set[it] = true; n = n + 1
        end
    end
    return n
end

--- Every picked thing of an inventory side, as a set (thing -> true), and how many.
--- holder: the list panel (its own picked table, stacks and open stacks); cols: the
--- column states shown, or nil for the one list. A table two places share counts once
--- (in columns the panel's own table is one column's: the last one's, or after a click the clicked one's; so the
--- columns go first, each with its own stacks. Dec 22 2026, c09-B4).
function P.gather(holder, cols, playerObj)
    local set, n, seen = {}, 0, {}
    local own = holder._selectedItems
    if cols then
        for _, cs in ipairs(cols) do
            local sel = cs.selectedItems
            if sel and not seen[sel] then
                seen[sel] = true
                n = addList(set, n, sel, cs.stacks, cs.expandedStacks, cs.inventory, playerObj, cols)
            end
        end
    end
    if own and not seen[own] then
        n = addList(set, n, own, holder._stacks, holder._expandedStacks, holder._inventory, playerObj, cols)
    end
    return set, n
end

--- One list's picks handed on, to a menu: a closed stack's row is its whole stack, as the help line counts it. sel: the
--- picked rows; cs: the column they are in, nil for the one list. A new list. (QA's lists-4)
function P.widen(holder, cs, sel, playerObj)
    local set, out = {}, {}
    addList(set, 0, sel, (cs or holder)[cs and "stacks" or "_stacks"], (cs or holder)[cs and "expandedStacks" or "_expandedStacks"],
        (cs or holder)[cs and "inventory" or "_inventory"], playerObj or holder._playerObj, holder._colStates)
    for it in pairs(set) do out[#out + 1] = it end
    return out
end

--- Drops the picks of things no shown list holds any more, out of the tables themselves (columns share them, so every
--- shown list is asked). A lone clicked pick stays: its card may be open on it (a thing taken from the World window
--- keeps its card), and the window closes the card of a thing that is gone; it is handed back so the line leaves it out.
function P.prune(holder, cols)
    local lists, sets, tables, seen, shown = {}, {}, {}, {}, {}
    local NL = ZeD.NearbyLoot
    local known = true
    local function add(inv, sel)
        if inv and not shown[inv] then   -- (once: in columns the panel's own list is the last column's as well)
            shown[inv] = true
            local items = inv.getItems and inv:getItems()
            -- (the one Nearby list answers from a set: asking it costs nothing, NearbyLoot.lua)
            local into = (NL and NL.isProxy and NL.isProxy(inv)) and sets or lists
            if items and items.contains then into[#into + 1] = items else known = false end
        end
        if sel and not seen[sel] then seen[sel] = true; tables[#tables + 1] = sel end
    end
    add(holder._inventory, holder._selectedItems)
    for _, cs in ipairs(cols or {}) do add(cs.inventory, cs.selectedItems) end
    if not known or #lists + #sets == 0 then return nil end   -- (a list that can't be read: nothing is known to be gone)
    local gone, was, asked = {}, 0, 0
    for _, sel in ipairs(tables) do
        for it in pairs(sel) do
            was = was + 1
            -- (its own container first; searching a list is slow, so a big pick of things that don't name theirs waits)
            local at = it.getContainer and it:getContainer()
            local here = at ~= nil and shown[at] == true
            for i = 1, here and 0 or #sets do
                if sets[i]:contains(it) then here = true; break end
            end
            -- (Dec 22 2026, c09-S3: past ASK_MAX a pick is left for a later look. It used to end the look, before
            -- anything was dropped, so 300 picked things gone at once stayed counted and weighed until a click)
            if not here and asked + #lists > ASK_MAX then
                here = true
            elseif not here then
                asked = asked + #lists
                for i = 1, #lists do
                    if lists[i]:contains(it) then here = true; break end
                end
            end
            if not here then gone[#gone + 1] = { sel, it } end
        end
    end
    if #gone == 0 then return nil end
    if was == 1 and not holder._padMarks then return gone[1][2] end
    for _, g in ipairs(gone) do g[1][g[2]] = nil end
    if #gone == was then holder._padMarks = nil end   -- (nothing picked any more: as the windows' own clears do)
    return nil
end

--- What the picked things weigh together (kg, unrounded).
function P.weigh(set)
    local w = 0
    local ok = pcall(function()
        -- (summed in whole grams: a sum of tenths such as 0.5 + 0.3 + 1.25 otherwise lands a hair either side of
        -- 2.05 depending on the order pairs() hands the picks over, and the shown tenth flickered between runs)
        for it in pairs(set) do w = w + math.floor((it:getUnequippedWeight() or 0) * 1000 + 0.5) end
    end)
    return ok and w / 1000 or 0
end

-- the same things in both sets
local function sameSet(a, an, b, bn)
    if not b or an ~= bn then return false end
    for k in pairs(a) do if not b[k] then return false end end
    return true
end

-- how many things the shown columns hold, as their headings count them (what their rows show: InventoryRenderer)
local function colsTotal(holder, cols, playerObj)
    local t = 0
    for _, cs in ipairs(cols) do
        if cs.inventory then t = t + (ZeD.InventoryRenderer.shownCount(holder, cs.inventory, playerObj) or 0) end
    end
    return t
end

--- The resting words. holder: the inventory side's list panel (the cache lives on it);
--- cols: the shown column states, or nil for the one list; total: how many things the list
--- holds (nil: the columns' sum); oneKey / manyKey: the window's own "%1 item" / "%1 items".
function P.line(holder, cols, total, oneKey, manyKey, playerObj)
    local c = holder._zedPicked
    if not c then c = { n = 0, w = 0 }; holder._zedPicked = c end
    local now = nowMs()
    -- (a clock that went back, a load: look again at once)
    if not c.at or now - c.at >= CHECK_MS or now < c.at then
        c.at = now
        local ok, lone = pcall(P.prune, holder, cols)
        local set, n = P.gather(holder, cols, playerObj)
        if ok and lone and set[lone] then set[lone] = nil; n = n - 1 end
        local reweigh = not c.wAt or now - c.wAt >= REWEIGH_MS or now < c.wAt
        if reweigh or not sameSet(set, n, c.set, c.n) then
            c.set, c.n = set, n
            c.w = n > 0 and P.weigh(set) or 0
            c.wAt = now
            c.text = nil
        end
        if cols and total == nil then c.colsTotal = colsTotal(holder, cols, playerObj) end
    end
    if total == nil then total = c.colsTotal or 0 end
    if c.text and c.total == total and c.oneKey == oneKey then return c.text end
    local n = c.n
    if n > 0 then
        c.text = ZeD.tr(n == 1 and "UI_ZeD_Inv_PickedOne" or "UI_ZeD_Inv_PickedMany", n, total, string.format("%.1f", c.w))
    else
        -- (QA's visual noise audit 1, Nov 20 2026: "48 items" here repeated the heading's count, and stayed under
        -- the Radio and Health tabs; at rest the line says nothing, and the window's help line folds away)
        c.text = nil
    end
    c.total, c.oneKey = total, oneKey
    return c.text
end

--- Forget the cache: the next line looks at the picks at once (a test, a window rebuilt).
function P.reset(holder)
    if holder then holder._zedPicked = nil end
end
