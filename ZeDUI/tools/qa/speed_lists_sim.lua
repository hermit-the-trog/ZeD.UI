-- ZeDUI/tools/qa/speed_lists_sim.lua  (Dec 22 2026, Build): the lists' speed work of the hitch hunt (briefs c03, c08,
-- c09, c18, c24 and the bursts found beside them), checked on the real pieces of the files with no game running.
--   STOPS    c24-S1, S2: the Character window's main list, Loot columns and item card make no controller stop while the
--            mouse is in use; the remembered row, the ring's lit zones and, once the controller asks, every stop and the
--            focus come out as they did when they were made on every frame. With the pad a scroll keeps the rows' stops.
--            Rolled up, the list has none, with the mouse and at the controller's first press
--   BEAT     a list standing still is looked over a few things a frame and never built again; a new name, condition,
--            weight, folder, a thing hidden, one swapped in the middle: found within one beat, built once; two lists back
--            on the screen are both built anew within two frames; the rolled up side's count follows the Worn setting
--   SORT     300 like-named things: comparisons in the low thousands, not 45,000; the order as before
--   SHAPES   c08: a shaped cell's outline is made once for its shape, whatever the layouts; made anew for another
--            square, gap or line; a mask's letters read once; an add-on's huge rows, cols, y, w or h end in a normal
--            grid; a very full place keeps every row past the limit where the add-on put it
--   PICKED   c09-S3: 400 picked things gone at once all drop out, 300 a look; the one Nearby list is not searched
--   READ     c18: two players' lists asked in turn work each row out once a second, not once a frame; a clock set back
--   STRIP    the bag strip asks what a carried thing is once, not three or four times each half second; the same bags;
--            two players with much and little on them keep one another's answers
--   CARRIED  "New" marks: 500 things carried are read 40 a tick, the record the same and written once; switched off half
--            way and on again they are read after all
--   SHOWN    c03-S6: a side nobody asks about lets go of the containers that are gone
-- With the files as they were beside these (SPEED_BASE, else ../base) STOPS and SORT run both and compare.
-- What it can't show: how long any of it takes in the game (suite_perf.lua).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_lists_sim.lua
-- It prints FAIL lines and a last line "speed_lists_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_lists_sim%.lua$", "")
local BASE = (os.getenv("SPEED_BASE") or (ROOT .. "../base")) .. "/"
local CL = "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function readFile(root, rel)
    local f = io.open(root .. CL .. rel, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src and src:find(from, 1, true)
    local b = a and src:find(to, a + #from, true)
    return b and src:sub(a, b - 1) or nil
end
local function fn(src, from) local s = cut(src, from, "\nend\n"); return s and (s .. "\nend\n") or nil end

local NOW = 1766400000000   -- (past 2^31, as the real clock is)
getTimestampMs = function() return NOW end
local HANDLERS = {}
Events = setmetatable({}, { __index = function(_, k) return { Add = function(f) HANDLERS[k] = f end } end })
instanceof = function(o, cls) return type(o) == "table" and o._class == cls end
getText = function(k) return k end
require = function() end
getSpecificPlayer = function() return nil end
local SEED = 12345
local function rnd(n) SEED = (SEED * 16807) % 2147483647; return SEED % n + 1 end

local IRS, CWS, FMS = readFile(ROOT, "InventoryRenderer.lua"), readFile(ROOT, "ZeD_CharacterWindow.lua"), readFile(ROOT, "Input/FocusManager.lua")
local OLD_IR, OLD_CW = readFile(BASE, "InventoryRenderer.lua"), readFile(BASE, "ZeD_CharacterWindow.lua")
if not OLD_CW then print("  (no files to compare with at " .. BASE .. ": today's alone)") end

ZeD = { T = { rowH = 26, px = function(n) return n end, sp = { catHdrH = 24 } }, tr = function(k) return k end,
        playerNumOf = function() return 0 end, uiSound = function() end }
assert(loadfile(ROOT .. CL .. "ZeD_ModOrder.lua"))()
check("ZeD_ModOrder's merge sort loads", type(ZeD.ModOrder.sort) == "function")

-- ---------------------------------------------------------------------------
section("STOPS")
-- ---------------------------------------------------------------------------
do
    local waits = false
    local parts = {}
    for _, m in ipairs({ "local function _resolveZoneIdx(", "local function _clampIdx(", "function Focus.setRingZoneElements(",
                         "function Focus.setRingZoneElementsKeepId(", "function Focus.setZoneFocusable(", "function Focus.markOffscreen(" }) do
        parts[#parts + 1] = fn(FMS, m) or ""
        check("STOPS: FocusManager's " .. m .. " found", parts[#parts] ~= "")
    end
    local Focus = {}
    assert(loadstring("local Focus = ...\nlocal function _zonePanel() return nil end\n" .. table.concat(parts, "\n")))(Focus)
    Focus.stopsMayWait = function() return waits end
    Focus.getFocusedZone = function(w) return w._focusRing and w._focusRing[w._focusIdx or 1] end
    local buttons = 0
    ZeD.GridLayout = { active = function() return nil end }
    ZeD.InvFilter = {}
    ZeD.ContainerControls = {}
    ZeD.InventoryRenderer = { padItemButtons = function(el) buttons = buttons + 1; return el end }
    assert(loadstring((cut(IRS, "local function headFocus(w, el)", "-- The quick use itself, for the double-click") or "error()")
        .. (cut(IRS, "local function filterOf(w)", "-- is this item the controller's focused") or "error()")))()
    ZeD.Input = { Focus = Focus }

    -- a window's stops code: the builders and the refresh, from one CharacterWindow
    local function load(src, old)
        local CW = { extScrollKey = function() end }
        local b1 = cut(src, "_buildInvRowFocusables = function(win", "-- One MC column's stops, for the column")
        local b2 = cut(src, "_buildCharacterMCColumnFocusables = function(win, slot", "-- The list's and the doll's stops share")
        local refresh = cut(src, "    content._focusRefresh = function(self)\n", "\n    -- The title, every frame, from the window itself")
        local fresh = cut(src, "    win._focusFresh = function(w)\n", "\n    -- The Character window's per-frame stop refresh")
        check("STOPS: the window's pieces found" .. (old and " (as it was)" or ""), b1 and b2 and refresh and fresh)
        local code = "local ZeD_CharacterWindow, win, content = ...\nlocal _buildInvRowFocusables, _buildCharacterMCColumnFocusables, _buildCardActionFocusables\n"
            .. "local function _refreshCharStripFocus() end\nlocal function _shutTabLists() end\n" .. b1 .. "\n" .. b2 .. "\n"
            .. refresh .. "\n" .. fresh .. "\n"
        return function(win, content) assert(loadstring(code))(CW, win, content) end
    end
    local setNew, setOld = load(CWS), OLD_CW and load(OLD_CW, true)

    local card = { getActionStripElements = function(s) local t = {}; for i = 1, s.n do t[i] = { id = "verb" .. i, x = i, y = 0, w = 1, h = 1 } end; return t end,
                   getZoneDockElements = function() return {} end, n = 4 }
    local BAG1, BAG2 = { id = "bag1" }, { id = "bag2" }
    local function things(n, tag) local t = {}; for i = 1, n do t[i] = { id = tag .. i } end; return t end
    local function mk(setup)
        local content = { _inventory = BAG1, _scroll = { scrollPos = 0 }, _renderW = 200, _viewToggleRects = {}, _collapsedGroups = {},
                          getWidth = function() return 200 end, _tabStopsRefresh = function() end, _rowView = { top = 40, bottom = 400 } }
        local win = { _mainContent = content, _activeTab = "loot", _mcSelected = {}, _itemCard = card, _focusIdx = 1,
                      _focusRing = { { zone = "charMainInv", focusable = false, elements = {}, focusedElementIdx = 1 },
                                     { zone = "charMC1", focusable = false, elements = {}, focusedElementIdx = 1 },
                                     { zone = "charItemCard", focusable = false, elements = {}, focusedElementIdx = 1 } } }
        setup(win, content)
        return win, content
    end
    -- the scene both windows draw: rows, their places, the heading's stops, a column, a card
    local S = { items = things(60, "a"), scroll = 0, toggles = 2, inv = BAG1, col = nil, card = nil, heads = nil }
    local function draw(win, c)
        c._invRowItems = S.items   -- (the renderer's table: the same one while the model stands)
        c._inventory = S.inv
        c._scroll.scrollPos = S.scroll
        c._itemRenderYMap = {}
        for i, it in ipairs(S.items) do c._itemRenderYMap[it] = 40 + i * 26 - S.scroll * 500 end
        c._headCats = S.heads
        c._stackedGroups = S.heads and { Food = S.items } or nil
        if S.heads then c._itemRenderYMap["cat:Food"] = 40 - S.scroll * 500 end
        c._viewToggleRects = {}
        for i = 1, S.toggles do c._viewToggleRects[i] = { x = i * 20, y = 2, w = 16, h = 16, view = "grid", key = "k" .. i } end
        win._mcSelected = S.col and { 2 } or {}
        c._colStates = nil
        if S.col then
            local y = {}
            for i, it in ipairs(S.col) do y[it] = 40 + i * 26 end
            c._colStates = { { flatItems = S.col, itemRenderYMap = y, renderX = 210, renderW = 200, containerIdx = 2, inventory = BAG2,
                               scroll = { scrollPos = 0 }, rowView = { top = 40, bottom = 400 } } }
        end
        win._drawerItem = S.card
    end
    local function zone(win, n) for _, z in ipairs(win._focusRing) do if z.zone == n then return z end end end
    -- (the Loot column's own zone goes when its column does, _rebuildCharMCRingZones; with no column it is not compared)
    local function looked(z) return z.zone ~= "charMC1" or S.col ~= nil end
    local function mem(win)
        local a, b = win._gpFocusedRowItem, win._mainContent._gpFocusedRowItem
        return tostring(win._focusIdx) .. "," .. tostring(type(a) == "table" and a.id or a) .. "," .. tostring(type(b) == "table" and b.id or b)
    end
    local function sig(win)
        local t = { mem(win) }
        for _, z in ipairs(win._focusRing) do
            if looked(z) then
                t[#t + 1] = z.zone .. (z.focusable and "+" or "-") .. tostring(z.focusedElementIdx)
                for _, e in ipairs(z.elements) do
                    t[#t + 1] = e.id .. "@" .. e.x .. "," .. e.y .. "," .. e.w .. "," .. e.h .. (e.offscreen and "o" or "") .. tostring(e.item and e.item.id)
                end
            end
        end
        return table.concat(t, "|")
    end
    local function lit(win)
        local t = { mem(win) }
        for _, z in ipairs(win._focusRing) do
            if z.zone ~= "charMC1" then t[#t + 1] = z.zone .. (z.focusable and "+" or "-") .. (#z.elements > 0 and "n" or "0") end
        end
        return table.concat(t, "|")
    end
    local function head(a, b)   -- (where two signatures part)
        for i = 1, math.max(#a, #b) do if a:sub(i, i) ~= b:sub(i, i) then return a:sub(1, 40) .. " .. " .. a:sub(math.max(1, i - 30), i + 60) .. " / " .. b:sub(math.max(1, i - 30), i + 60) end end
        return ""
    end
    local wn, cn = mk(setNew)
    local wo, co
    if setOld then wo, co = mk(setOld) end
    local function frame()
        draw(wn, cn)
        cn._focusRefresh(cn)
        if wo then draw(wo, co); co._focusRefresh(co) end
    end
    -- a press: the stops brought up to date, then the focus n stops along
    local function press(n)
        wn._focusFresh(wn)
        if wo then check("STOPS: a press finds the stops and the focus as they were", sig(wn) == sig(wo), head(sig(wn), sig(wo))) end
        for _, w in ipairs(wo and { wn, wo } or { wn }) do
            local z = zone(w, "charMainInv")
            if #z.elements > 0 then
                z.focusedElementIdx = (z.focusedElementIdx + n - 1) % #z.elements + 1
                local e = z.elements[z.focusedElementIdx]
                if e.onFocus then e.onFocus(w, e) end
            end
        end
    end
    waits = false
    for i = 1, 5 do S.scroll = i * 0.01; frame() end
    if wo then check("STOPS: with the pad, as they were", sig(wn) == sig(wo), head(sig(wn), sig(wo))) end
    buttons = 0
    local el1 = zone(wn, "charMainInv").elements[7]
    S.scroll = 0.2
    draw(wn, cn); cn._focusRefresh(cn)
    check("STOPS: a pad's scroll keeps the rows' stops (moved, not made)", buttons == 0 and zone(wn, "charMainInv").elements[7] == el1 and el1.y == 40 + 7 * 26 - 100, buttons)
    if wo then draw(wo, co); co._focusRefresh(co); check("STOPS: and they are the same", sig(wn) == sig(wo), head(sig(wn), sig(wo))) end
    press(8)
    -- the mouse: a wheel over the list, a column, a card
    waits = true
    S.col, S.card = things(40, "c"), { id = "carded" }
    frame()
    buttons = 0
    -- (the rows kept through a scroll make no buttons either: the zones' tables say that nothing was built at all)
    local before, asked, ask0 = {}, 0, card.getActionStripElements
    for i, zz in ipairs(wn._focusRing) do before[i] = zz.elements end
    card.getActionStripElements = function(s) asked = asked + 1; return ask0(s) end
    for i = 1, 120 do S.scroll = (i % 40) / 40; draw(wn, cn); cn._focusRefresh(cn) end
    card.getActionStripElements = ask0
    local stood = true
    for i, zz in ipairs(wn._focusRing) do if zz.elements ~= before[i] then stood = false end end
    check("STOPS: a wheel over the list for two seconds makes no stop", buttons == 0 and stood and asked == 0, buttons .. "/" .. tostring(stood) .. "/" .. asked)
    check("STOPS: its zones stay lit", zone(wn, "charMainInv").focusable and zone(wn, "charItemCard").focusable)
    check("STOPS: the row the pad left is remembered", (wn._gpFocusedRowItem or {}).id == "a9", (wn._gpFocusedRowItem or {}).id)
    frame()
    press(0)
    -- a long day: everything that moves the list, in any order, mouse and pad
    local presses = 0
    for step = 1, 3000 do
        local k = rnd(14)
        if k == 1 then S.items = things(rnd(50), "n" .. step .. "_")
        elseif k == 2 and #S.items > 1 then
            local t, gone = {}, rnd(#S.items)
            for i, it in ipairs(S.items) do if i ~= gone then t[#t + 1] = it end end
            S.items = t
        elseif k == 3 then S.items = {}
        elseif k == 4 then S.items = things(20 + rnd(30), "m"); S.inv = S.inv == BAG1 and BAG2 or BAG1
        elseif k == 5 then S.toggles = rnd(3) - 1
        elseif k == 6 then S.heads = not S.heads and { "Food" } or nil; S.scroll = S.scroll + 0.0001   -- (a heading moves the rows)
        elseif k == 7 then S.col = not S.col and things(rnd(30), "c") or nil
        elseif k == 8 then S.card = not S.card and { id = "x" } or nil
        elseif k == 9 then waits = not waits
        elseif k == 10 and #S.items > 0 then
            local t = {}
            for i, it in ipairs(S.items) do t[i] = it end
            t[#t + 1] = { id = "add" .. step }
            S.items = t
        else S.scroll = rnd(100) / 100 end
        frame()
        if wo then
            if waits then check("STOPS: with the mouse, the remembered row and the lit zones as they were (step " .. step .. ")", lit(wn) == lit(wo), lit(wn) .. " / " .. lit(wo))
            else check("STOPS: with the pad, as they were (step " .. step .. ")", sig(wn) == sig(wo), head(sig(wn), sig(wo))) end
        end
        if failed > 5 then break end
        if rnd(6) == 1 then press(rnd(9) - 1); presses = presses + 1 end
    end
    check("STOPS: presses made", presses > 300 or failed > 0, presses)
    -- one swapped in the middle: the pad's stop is the new thing
    waits = false
    S.items, S.heads, S.col, S.card = things(9, "s"), nil, nil, nil
    draw(wn, cn); cn._focusRefresh(cn)
    local t = {}
    for i, it in ipairs(S.items) do t[i] = it end
    t[5] = { id = "swapped" }
    S.items = t
    draw(wn, cn); cn._focusRefresh(cn)
    check("STOPS: a thing swapped in the middle of the list has its own stop", zone(wn, "charMainInv").elements[5].item.id == "swapped")
    -- nothing changed: nothing made
    buttons = 0
    local els = zone(wn, "charMainInv").elements
    for _ = 1, 60 do draw(wn, cn); cn._focusRefresh(cn) end
    check("STOPS: standing still the stops stand", buttons == 0 and zone(wn, "charMainInv").elements == els)
    -- the inventory side rolled up by the mouse, an item card over the tab: the curtain's own onFrame, then the refresh
    -- (the window's layout calls them in that order)
    ZeD.Curtain = { padElement = function() return { id = "curtain:unroll", x = 0, y = 0, w = 1, h = 1 } end }
    local body = cut(CWS, "        onFrame = function()\n", "\n        end,\n    })\n    -- Halves")
    check("STOPS: the curtain's onFrame found", body ~= nil)
    local onFrame = assert(loadstring("local win, containerStrip = ...\nreturn function()\n" .. (body or ""):gsub("^[^\n]*\n", "") .. "\nend"))(wn,
        { getX = function() return 0 end, getY = function() return 0 end })
    waits, S.card = true, { id = "over the tab" }
    local function rolledFrame() onFrame(); draw(wn, cn); cn._focusRefresh(cn) end
    draw(wn, cn); cn._focusRefresh(cn)
    wn._rolled = true
    for _ = 1, 3 do rolledFrame() end
    local z = zone(wn, "charMainInv")
    check("STOPS: rolled up with the mouse, the list has no stop and is not lit", #z.elements == 0 and not z.focusable, #z.elements)
    wn._focusFresh(wn)
    check("STOPS: nor at the controller's first press", #z.elements == 0 and not z.focusable, #z.elements)
    local cz = zone(wn, "charItemCard")
    check("STOPS: the card's stops are there at that press", cz.focusable and #cz.elements == 4 and cz.elements[1].id == "verb1", #cz.elements)
    waits = false
    for _ = 1, 3 do rolledFrame() end
    check("STOPS: rolled up with the pad: none", #z.elements == 0 and not z.focusable, #z.elements)
    wn._rolled = false
    draw(wn, cn); cn._focusRefresh(cn)
    check("STOPS: down again its rows have their stops on the first frame", z.focusable and #z.elements >= 9 and z.elements[5].item.id == "swapped", #z.elements)
end

-- ---------------------------------------------------------------------------
section("BEAT and SORT")
-- ---------------------------------------------------------------------------
do
    local CMPS, GETS = 0, 0
    local realSort = table.sort
    local function setup(src, root)
        ZeD.InventoryRenderer = { wornListed = function() return false end, WORN_KEY = "zed:worn",
            catKey = function(it) return it:getDisplayCategory() end }
        ZeD.ItemMeter = { sortKey = function(it) return it:getCondition() end }
        ZeD.ContainerGates = { get = function() return nil end, keeps = function() return true end }
        ZeD.ContainerGroups = { groupOf = function(it) return it.folder end, keys = function() return {} end, sig = function() return false end,
            sortKeys = function(k) realSort(k) end, rank = function() return nil end }
        stackWeight = function(s) local w = 0; for _, it in ipairs(s.items) do w = w + it:getUnequippedWeight() end; return w end
        local a, b = src:find("local MODEL_REFRESH_MS", 1, true), src:find("-- ROW PARTS", 1, true)
        check("BEAT: the list model found in " .. root, a and b)
        local i, build = assert(loadstring(src:sub(a, b - 1) .. "\nreturn itemModel, buildItemModel"))()
        return i, build, ZeD.InventoryRenderer
    end
    local function item(id, nm, cat, wt, cond, ft)
        local it = { id = id, nm = nm, cat = cat, wt = wt, cond = cond }
        function it:getName() GETS = GETS + 1; return self.nm end
        function it:getDisplayCategory() return self.cat end
        function it:getCategory() return self.cat end
        function it:getCondition() return self.cond end
        function it:getConditionMax() return 1 end
        function it:getUnequippedWeight() return self.wt end
        function it:getFullType() return ft or self.nm end
        function it:isHidden() return self.hid or false end
        function it:getContainer() return self.inv end
        function it:isEquipped() return false end
        return it
    end
    local function box(n, mk)
        local inv = { t = {} }
        for i = 1, n do inv.t[i] = mk(i); inv.t[i].inv = inv end
        local L = { size = function() return #inv.t end, get = function(_, i) return inv.t[i + 1] end }
        function inv:getItems() return L end
        function inv:getCapacityWeight() return 10 end
        function inv:getParent() return nil end
        return inv
    end
    local pl = { _class = "IsoPlayer", isEquipped = function() return false end }

    local itemModel, build, R = setup(IRS, "today's file")
    check("SORT: the lists sort by the merge", type(R._sort) == "function")
    for _, col in ipairs({ "name", "cat", "cond", "wt" }) do
        local inv = box(600, function(i) return item(i, "Thing " .. (i * 7) % 600, "Junk", i % 9, (i % 5) / 5) end)
        local pan, folds, open = {}, {}, {}
        local function ask() NOW = NOW + 16; HANDLERS.OnPreUIDraw(); return itemModel(pan, inv, pl, false, col, true, folds, open) end
        local m = ask()
        local most, same = 0, true
        for _ = 1, 3750 do   -- (a minute at 60 fps)
            GETS = 0
            if ask() ~= m then same = false; m = ask() end
            most = math.max(most, GETS)
        end
        check("BEAT: " .. col .. ": a minute standing still, never built again", same)
        check("BEAT: " .. col .. ": 24 things a frame at most", most <= 24, most)
        local mid = inv.t[300]
        local changes = {
            { "a new name", function() mid.nm = "Zed " .. col end, true },
            { "filed in a mod's folder", function() mid.folder = "vif:0:Tools" end, true },
            { "a new condition", function() mid.cond = mid.cond + 0.1 end, col == "cond" },
            { "a new weight", function() mid.wt = mid.wt + 1 end, col == "wt" },
            { "hidden", function() mid.hid = true end, true },
            { "shown again", function() mid.hid = false end, true },
            { "a thing swapped in the middle", function() inv.t[301] = item(9000, "New", "Junk", 1, 1); inv.t[301].inv = inv end, true },
            { "another like it", function() inv.t[302] = item(9001, "New", "Junk", 1, 1); inv.t[302].inv = inv end, true },
            { "the two alike trade places", function() inv.t[301], inv.t[302] = inv.t[302], inv.t[301] end, true },
        }
        for _, ch in ipairs(changes) do
            m = ask()
            ch[2]()
            local builds = 0
            for _ = 1, 300 do local x = ask(); if x ~= m then builds = builds + 1; m = x end end   -- (4.8 s: a beat and its look)
            if ch[3] then check("BEAT: " .. col .. ": " .. ch[1] .. " is found, and the list built once", builds == 1, builds)
            else check("BEAT: " .. col .. ": " .. ch[1] .. " is no matter of this sort", builds == 0, builds) end
        end
        -- a list not drawn for a while is built when it comes back, as it was
        m = ask()
        NOW = NOW + 5000
        check("BEAT: " .. col .. ": a list off the screen for five seconds is built anew", ask() ~= m)
        -- an add-on's grid is asked for its layout again on each beat: another table, the same rows
        pan._zedGL = { [inv] = {} }
        m = ask()
        local others, rows = 0, true
        for _ = 1, 750 do
            local x = ask()
            if x ~= m then others = others + 1; rows = rows and x.flatItems == m.flatItems; m = x end
        end
        check("BEAT: " .. col .. ": with an add-on's grid its layout is asked for each beat, the rows kept", others >= 3 and others <= 5 and rows, others)
    end
    -- two lists that come back on the screen together: one build a frame, and both new within two frames (the second
    -- used to begin its look over the old list instead)
    do
        local a = box(60, function(i) return item(i, "Thing " .. i, "Junk", 1, 1) end)
        local b = box(600, function(i) return item(i, "Thing " .. i, "Junk", 1, 1) end)
        local pa, pb, folds, open = {}, {}, {}, {}
        local ma, mb
        local function both()
            NOW = NOW + 16
            HANDLERS.OnPreUIDraw()
            ma, mb = itemModel(pa, a, pl, false, "name", true, folds, open), itemModel(pb, b, pl, false, "name", true, folds, open)
        end
        for _ = 1, 400 do both() end
        local oa, ob = ma, mb
        b.t[590].nm = "Changed while away"
        NOW = NOW + 8000
        both()
        check("BEAT: back on the screen: one list is built on the first frame", ma ~= oa and mb == ob)
        both()
        check("BEAT: and the other on the next", mb ~= ob)
    end
    -- the rolled up side's count: three worn of forty, the Worn and held setting turned while it is rolled
    do
        local worn, listed = {}, false
        local inv = box(40, function(i) return item(i, "Thing " .. i, "Junk", 1, 1) end)
        for i = 1, 3 do worn[i] = { getItem = function() return inv.t[i] end } end
        local me = { _class = "IsoPlayer", isEquipped = function() return false end, getInventory = function() return inv end,
            getPrimaryHandItem = function() return nil end, getSecondaryHandItem = function() return nil end,
            getWornItems = function() return { size = function() return #worn end, get = function(_, i) return worn[i + 1] end } end }
        R.wornListed = function() return listed end
        check("BEAT: the rolled up side counts what is not worn", R.liveCount(inv, me) == 37, R.liveCount(inv, me))
        listed = true
        NOW = NOW + 16
        check("BEAT: and follows the Worn and held setting at once", R.liveCount(inv, me) == 40, R.liveCount(inv, me))
        R.wornListed = function() return false end
    end
    -- the sort: 300 like things
    local like = box(300, function(i) return item(i, "Nails", "Junk", 0.1, 1, "T" .. i) end)
    local real = ZeD.ModOrder.sort
    ZeD.ModOrder.sort = function(t, by) return real(t, function(a, b) CMPS = CMPS + 1; return by(a, b) end) end
    itemModel, build, R = setup(IRS, "today's file")
    local m = build(like, pl, false, "name", true, {}, {})
    check("SORT: 300 things of one name: under 3,000 comparisons", CMPS > 0 and CMPS < 3000, CMPS)
    local inOrder = true
    for i = 1, 300 do if m.flatItems[i].id ~= i then inOrder = false end end
    check("SORT: things that compare the same stand as the container has them", inOrder)
    print("  300 things of one name: " .. CMPS .. " comparisons")
    if OLD_IR then
        local mixed = box(400, function(i) return item(i, "Thing " .. string.format("%04d", (i * 37) % 400), ({ "Food", "Tool", "Junk" })[i % 3 + 1], ((i * 91) % 400) / 10, ((i * 53) % 400) / 400) end)
        local got = {}
        for w, src in ipairs({ IRS, OLD_IR }) do
            local _, bld = setup(src, w == 1 and "today's file" or "the file as it was")
            got[w] = {}
            for _, col in ipairs({ "name", "cat", "cond", "wt" }) do
                for _, asc in ipairs({ true, false }) do
                    local mm = bld(mixed, pl, false, col, asc, {}, {})
                    local t = {}
                    for i, it in ipairs(mm.flatItems) do t[i] = it.id end
                    got[w][#got[w] + 1] = col .. tostring(asc) .. table.concat(t, ",") .. "/" .. table.concat(mm.catOrder, ",")
                end
            end
        end
        for i = 1, 8 do check("SORT: the same rows in the same order as before (" .. got[2][i]:sub(1, 9) .. ")", got[1][i] == got[2][i]) end
    end
    ZeD.ModOrder.sort = real
end

-- ---------------------------------------------------------------------------
section("SHAPES")
-- ---------------------------------------------------------------------------
do
    ZeD.GridLayout = {}
    local GLS = readFile(ROOT, "GridLayout.lua")
    local GL = ZeD.GridLayout
    local piece = cut(GLS, "-- SHAPES (version 2): a mask is the table", "-- may a mask (has, or every square when nil)")
    local code = piece and ("local GL = ...\nlocal function logOnce() end\n" .. piece .. "\nreturn geomOf, maskOf")
    local ok, geomOf, maskOf = pcall(function() return assert(loadstring(code))(GL) end)
    check("SHAPES: the outlines' keeper loads", ok, geomOf)
    if ok then
        local made, read = 0, 0
        local g0, p0 = GL.geom, GL.parseMask
        GL.geom = function(...) made = made + 1; return g0(...) end
        GL.parseMask = function(...) read = read + 1; return p0(...) end
        local masks = { "XX/X.", "XXX/.X.", "XX/XX/X." }
        local function layout(cell, gap, t)
            local out = {}
            for i = 1, 150 do
                local s = masks[i % 3 + 1]
                local mk = maskOf(s)
                out[#out + 1] = geomOf(s, mk.has, mk.w, mk.h, cell, gap, t)
                out[#out + 1] = geomOf(nil, nil, i % 2 + 1, 1, cell, gap, t)
            end
            return out
        end
        local first = layout(40, 2, 2)
        check("SHAPES: 300 shaped cells of five shapes: five outlines, three masks read", made == 5 and read == 3, made .. "/" .. read)
        for _ = 1, 20 do layout(40, 2, 2) end
        check("SHAPES: twenty layouts more make none", made == 5 and read == 3, made)
        local function flat(v)
            if type(v) ~= "table" then return tostring(v) end
            local k = {}
            for kk in pairs(v) do k[#k + 1] = kk end
            table.sort(k, function(a, b) return tostring(a) < tostring(b) end)
            local o = {}
            for _, kk in ipairs(k) do o[#o + 1] = tostring(kk) .. "=" .. flat(v[kk]) end
            return "{" .. table.concat(o, ",") .. "}"
        end
        local mk = maskOf("XXX/.X.")
        check("SHAPES: the outline kept is the one worked out", flat(geomOf("XXX/.X.", mk.has, 3, 2, 40, 2, 2)) == flat(g0(mk.has, 3, 2, 40, 2, 2)))
        layout(32, 2, 2)
        check("SHAPES: another square size has its own, the first stay", made == 10 and layout(40, 2, 2)[1] == first[1], made)
        layout(40, 3, 2)
        check("SHAPES: another gap: made anew", made == 15, made)
        layout(40, 3, 3)
        check("SHAPES: another line: made anew", made == 20, made)
        check("SHAPES: letters that are no mask stay none", not maskOf("...") and not maskOf(nil) and not maskOf(7))
    end
    local w = fn(GLS, "local ROWS_MOST, SIDE_MOST")
    w = w and loadstring(w .. "return whole, ROWS_MOST, SIDE_MOST")
    check("SHAPES: the limits found", w ~= nil)
    if w then
        local whole, rows, side = w()
        check("SHAPES: an add-on's billion rows, y or squares are cut short", whole(1e9, 1, rows) == rows and whole(1e9, 1, side) == side and rows == 512 and side == 16)
        check("SHAPES: any true number stands", whole(37.6, 1, rows) == 37 and whole(-2, 0, rows) == 0 and whole("x", 1) == nil and whole(1e6, 1) == 1e6)
    end
    -- the real layout, on answers with a slip in them (a hook stops a loop that never ends)
    ZeD.InventoryRenderer = { catKey = function() return "Junk" end }
    ZeD.GridLayout = {}
    local okL, errL = pcall(function() assert(loadstring(GLS))() end)
    local shapeOf = ZeD.GridLayout._shape
    check("SHAPES: the layout file loads", okL and type(shapeOf) == "function", errL)
    if okL and shapeOf then
        local function lay(n, ans)
            local items = {}
            for i = 1, n do items[i] = { getFullType = function() return "t" .. i end } end
            local cells = {}
            for i = 1, n do cells[i] = ans.cell(i); cells[i].item = items[i] end
            debug.sethook(function() debug.sethook(); error("it never ends") end, "", 30000000)
            local okS, L = pcall(shapeOf, { flat = true, fixed = ans.fixed, rows = ans.rows, cols = ans.cols, cells = cells },
                { items = items, cols = 6 }, {}, { cell = 40, gap = 2 }, false, nil, 24, 250)
            debug.sethook()
            return okS and L or nil, items, L
        end
        for _, slip in ipairs({ { "rows", { rows = 1e9, fixed = true, cell = function(i) return { x = i - 1, y = 0 } end } },
                                { "cols", { cols = 1e9, fixed = true, cell = function(i) return { x = i - 1, y = 0 } end } },
                                { "y", { fixed = true, cell = function(i) return { x = i - 1, y = i == 2 and 1e9 or 0 } end } },
                                { "w", { fixed = true, cell = function(i) return { x = 0, y = i, w = i == 2 and 1e9 or 1 } end } },
                                { "h", { fixed = true, cell = function(i) return { x = i - 1, y = 0, h = i == 2 and 1e9 or 1 } end } } }) do
            local L, items, err = lay(3, slip[2])
            check("SHAPES: a billion " .. slip[1] .. " ends in a grid with every thing in it", L and #L.list == 3 and L.rows <= 1024, L and L.rows or err)
            if L and slip[1] == "y" then check("SHAPES: the cell whose y slipped takes the first free square", L.sqy[items[2]] == 0 and L.sqx[items[2]] == 1, L.sqy[items[2]]) end
        end
        -- a very full place: 3,600 things six across are 600 rows, each where the add-on put it
        local L, items = lay(3600, { cell = function(i) return { x = (i - 1) % 6, y = math.floor((i - 1) / 6) } end })
        local seen, heap = {}, 0
        for _, it in ipairs(L and items or {}) do
            local k = L.sqy[it] * 6 + L.sqx[it]
            if seen[k] then heap = heap + 1 end
            seen[k] = true
        end
        check("SHAPES: 3,600 things six across: no two on one square", L and heap == 0 and L.rows == 600, heap)
    end
end

-- ---------------------------------------------------------------------------
section("PICKED")
-- ---------------------------------------------------------------------------
do
    ZeD.NearbyLoot = { isProxy = function(i) return type(i) == "table" and i._zedNearby == true end }
    ZeD.InventoryPicked = nil
    assert(loadfile(ROOT .. CL .. "InventoryPicked.lua"))()
    local P = ZeD.InventoryPicked
    local asks = 0
    local function inv(things, near)
        local set = {}
        for _, t in ipairs(things) do set[t] = true end
        local L = { contains = function(_, t) asks = asks + 1; return set[t] == true end }
        return { _zedNearby = near, getItems = function() return L end }
    end
    local away = {}
    local function thing(at) return { getContainer = function() return at end } end
    local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end
    local kept, sel = {}, {}
    for i = 1, 20 do kept[i] = thing(nil); sel[kept[i]] = true end
    for _ = 1, 400 do sel[thing(away)] = true end
    local bag = inv(kept)
    local h = { _selectedItems = sel, _inventory = bag, _padMarks = true }
    P.prune(h, { { inventory = bag, selectedItems = sel } })
    check("PICKED: 400 gone at once: the first look drops most and asks 300 times", count(sel) <= 140 and asks == 300, count(sel) .. "/" .. asks)
    P.prune(h, { { inventory = bag, selectedItems = sel } })
    check("PICKED: the next the rest; what is there stays", count(sel) == 20 and sel[kept[1]], count(sel))
    -- the one Nearby list: a set, so all in one look
    sel = {}
    for i = 1, 20 do sel[kept[i]] = true end
    for _ = 1, 400 do sel[thing(away)] = true end
    h = { _selectedItems = sel, _inventory = inv(kept, true) }
    P.prune(h, nil)
    check("PICKED: in the one Nearby list all 400 go at the first look", count(sel) == 20, count(sel))
    local lone = thing(away)
    h = { _selectedItems = { [lone] = true }, _inventory = bag }
    check("PICKED: a lone clicked pick stays (its card may be open)", P.prune(h, nil) == lone and h._selectedItems[lone])
end

-- ---------------------------------------------------------------------------
section("READ")
-- ---------------------------------------------------------------------------
do
    ZeD.ReadMarks = nil
    ZeD.trDefaults = function() end
    ZeD.Settings = { readMarksOn = function() return true end }
    local ok, err = pcall(function() assert(loadfile(ROOT .. CL .. "ReadMarks.lua"))() end)
    local R = ZeD.ReadMarks
    check("READ: the file loads", ok and R and R.state, err)
    if ok and R and R.state then
        local n = 0
        R.compute = function(p, it) n = n + 1; return { st = "u", p = p, it = it } end
        local function P(pn) return { getPlayerNum = function() return pn end } end
        local p0, p1 = P(0), P(1)
        local books = {}
        for i = 1, 30 do books[i] = { i } end
        ZeD._trGen = 1
        local right = true
        local function frame(...)
            for _, p in ipairs({ ... }) do
                for _, b in ipairs(books) do
                    local s = R.state(p, b)
                    if not s or s.p ~= p or s.it ~= b then right = false end
                end
            end
        end
        for _ = 1, 50 do NOW = NOW + 16; frame(p0, p1) end
        check("READ: two players' lists for most of a second: each row worked out once a player", n == 60, n)
        check("READ: each has their own answer", right)
        NOW = NOW + 1100; frame(p0, p1)
        check("READ: a second on, once more", n == 120, n)
        ZeD._trGen = 2; frame(p0, p1)
        check("READ: another language: worked out anew", n == 180, n)
        NOW = NOW - 86400000; frame(p0, p1)
        check("READ: the clock set back: worked out anew", n == 240, n)
        frame(P(0), p1)
        check("READ: a new character on the same number: theirs", n == 270 and right, n)
        R.clear(); frame(p1)
        check("READ: clear drops every player's", n == 300, n)
    end
end

-- ---------------------------------------------------------------------------
section("SHOWN")
-- ---------------------------------------------------------------------------
do
    ZeD.ContainerGates = nil
    local ok, err = pcall(function() assert(loadfile(ROOT .. CL .. "ContainerGates.lua"))() end)
    local G = ZeD.ContainerGates
    check("SHOWN: the file loads", ok and G and G.trackShown, err)
    if ok and G and G.trackShown then
        G.trackShown()
        local char, world = { _ccSide = "char" }, { _ccSide = "world" }
        local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end
        local a, last = {}, nil
        for i = 1, 200 do
            last = { i }
            for _ = 1, 5 do G.frame = G.frame + 1; G.seen(char, a); G.seen(char, last); G.seen(world, a) end
        end
        check("SHOWN: 200 bags later the player's side holds the two on show", count(G._shown.char) <= 3, count(G._shown.char))
        check("SHOWN: what is on show still says so", G.shownNow(a, "char") and G.shownNow(last, "char") and G.shownNow(a, "world"))
        check("SHOWN: and the world's list is right", #G.shownList("world") == 1)
    end
end

-- ---------------------------------------------------------------------------
section("STRIP")
-- ---------------------------------------------------------------------------
do
    ItemType, ItemTag = { KEY_RING = "kr" }, { KEY_RING = "krt" }
    getTexture = function(p) return p end
    ZeD.PageButtons = { dress = function(_, _, l) return l end }
    ZeD.ExtraContainers = { merge = function(_, _, l) return l end }
    local asks = 0
    local carried, on = {}, {}
    for i = 1, 300 do
        local cat = i % 40 == 0 and "Container" or "Junk"
        carried[i] = { getCategory = function() asks = asks + 1; return cat end, isItemType = function() asks = asks + 1; return i == 77 end,
            hasTag = function() asks = asks + 1; return i == 78 end, getInventory = function() return "inv" .. i end, getName = function() return "n" .. i end, getTex = function() return i end }
        on[carried[i]] = i % 80 == 0
    end
    local L = { size = function() return #carried end, get = function(_, i) return carried[i + 1] end }
    local pl = { getInventory = function() return { getItems = function() return L end } end, isEquipped = function(_, it) asks = asks + 1; return on[it] end }
    local function build(src, name)
        local code = cut(src, "function ZeD_CharacterWindow._stripKind(", "local function buildContainers(playerObj)") or ""
        code = "local ZeD_CharacterWindow = {}\n" .. code .. (fn(src, "local function buildContainers(playerObj)") or "") .. "return buildContainers"
        local f, err = loadstring(code)
        check("STRIP: " .. name .. " compiles", f ~= nil, err)
        return f and f()
    end
    local function names(l) local t = {}; for i, c in ipairs(l) do t[i] = c.name end; return table.concat(t, ",") end
    local new, old = build(CWS, "today's list"), OLD_CW and build(OLD_CW, "the list as it was")
    local a = names(new(pl))
    check("STRIP: the inventory, the two key rings and the worn bags", a == "IGUI_InventoryTooltip,n77,n78,n80,n160,n240", a)
    if old then check("STRIP: the same as before", names(old(pl)) == a) end
    asks = 0
    new(pl)
    check("STRIP: after the first, only the bags are asked whether they are worn", asks == 7, asks)
    on[carried[40]], on[carried[80]] = true, false
    a = names(new(pl))
    check("STRIP: a bag put on, another taken off", a == "IGUI_InventoryTooltip,n40,n77,n78,n160,n240", a)
    -- split screen: one player with 300 things, another with three
    local few = {}
    for i = 1, 3 do few[i] = { getCategory = function() asks = asks + 1; return "Junk" end, isItemType = function() asks = asks + 1; return false end, hasTag = function() asks = asks + 1; return false end } end
    local two = { getInventory = function() return { getItems = function() return { size = function() return 3 end, get = function(_, i) return few[i + 1] end } end } end, isEquipped = function() return false end }
    new(pl); new(two)
    asks = 0
    for _ = 1, 10 do new(pl); new(two) end
    check("STRIP: a player with little on them does not throw out what another's things are", asks == 70, asks)
end

-- ---------------------------------------------------------------------------
section("CARRIED")
-- ---------------------------------------------------------------------------
local hasMarks = io.open(ROOT .. CL .. "ItemMarks.lua", "rb")   -- (1.2's: the stable line has no marks)
if hasMarks then
    hasMarks:close()
    ZeD.ItemCard = { addMark = function() end, addGen = function() end }
    ZeD.ItemMarks = nil
    getNumActivePlayers = function() return 1 end
    local me
    getSpecificPlayer = function() return me end
    ZeD.Settings = { newMarksOn = function() return true end }
    local K = assert(loadfile(ROOT .. CL .. "ItemMarks.lua"))()
    local keys = 0
    local function thing(ft, box)
        return { _class = box and "InventoryContainer" or "Item", getFullType = function() keys = keys + 1; return ft end, getInventory = box and function() return box end or nil }
    end
    local function box(t) return { getItems = function() return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end, getCapacityWeight = function() return #t end } end
    local deep, inner, main = {}, {}, {}
    for i = 1, 60 do deep[i] = thing("deep" .. i) end
    for i = 1, 140 do inner[i] = thing("inner" .. i) end
    inner[141] = thing("bag2", box(deep))
    for i = 1, 299 do main[i] = thing("main" .. i) end
    main[300] = thing("bag1", box(inner))
    local md, sent = {}, 0
    me = { getModData = function() return md end, transmitModData = function() sent = sent + 1 end, isDead = function() return false end, getInventory = function() return box(main) end }
    local most, ticks = 0, 0
    K.wake()
    repeat
        NOW = NOW + 16
        keys = 0
        K.onTick()
        most, ticks = math.max(most, keys), ticks + 1
    until md[K.HAD] or ticks > 100
    local n = 0
    for _ in pairs(md[K.HAD] or {}) do n = n + 1 end
    check("CARRIED: 501 things, bags in bags: 40 a tick at most", most == 40 and ticks >= 12 and ticks <= 14, most .. "/" .. ticks)
    check("CARRIED: every kind is in the record, written once", n == 501 and sent == 1, n .. "/" .. sent)
    main[#main + 1] = thing("late")
    for _ = 1, 200 do NOW = NOW + 16; K.onTick() end
    check("CARRIED: a thing picked up after is in within a few seconds", md[K.HAD].late == true and sent == 2, sent)
    NOW = NOW - 86400000
    main[#main + 1] = thing("later")
    for _ = 1, 200 do NOW = NOW + 16; K.onTick() end
    check("CARRIED: and with the clock set back", md[K.HAD].later == true)
    for _ = 1, 100 do NOW = NOW + 16; keys = 0; K.onTick(); if keys > 0 then break end end
    check("CARRIED: standing still nothing is read", keys == 0, keys)
    -- switched off while the read is on its way, and on again with nothing moved since
    local onNow = true
    ZeD.Settings.newMarksOn = function() return onNow end
    for i = 1, 100 do table.insert(main, i, thing("moved" .. i)) end
    main[#main + 1] = thing("last of all")
    for _ = 1, 300 do NOW = NOW + 16; keys = 0; K.onTick(); if keys > 0 then break end end
    onNow = false
    for _ = 1, 10 do NOW = NOW + 16; K.onTick() end
    check("CARRIED: switched off half way, the read stops", md[K.HAD]["last of all"] == nil)
    onNow = true
    for _ = 1, 200 do NOW = NOW + 16; K.onTick() end
    check("CARRIED: on again: read after all", md[K.HAD]["last of all"] == true)
end

-- STOPS (WORLD)   the World window's own refresh (QA's lists-2): a list that only scrolls makes no stop again with the
-- mouse in use, a thing gone does at once, and the controller's first press finds every place right
do
    local WWS = readFile(ROOT, "ZeD_WorldWindow.lua")
    local code = cut(WWS, "    content._listStopsRefresh = function(self, Focus, waits)\n", "\n    content._focusRefresh = function(self)")
    local fresh = cut(WWS, "    win._focusFresh = function(w)\n", "\n    -- The World window's per-frame stop refresh")
    check("STOPS (WORLD): the window's pieces found", code ~= nil and fresh ~= nil)
    if code and fresh then
        local builds, geo, at = 0, false, 0
        local list = {}; for i = 1, 300 do list[i] = { id = i } end
        local els = {}
        local Fo = { setRingZoneElements = function(_, z, e) els[z] = e end, setZoneFocusable = function() end, getFocusedZone = function() return nil end }
        ZeD.Input = { Focus = Fo }
        ZeD.InventoryRenderer = {}
        assert(loadstring(cut(IRS, "function ZeD.InventoryRenderer.keepPadRow(", "\nend\n") .. "\nend\n"))()   -- (the pad's row in a list beside: columns_pad_sim)
        local WW = { _rowGeoChanged = function() local g = geo; geo = false; return g end, _groundIfNoRows = function() end }
        local content = { _inventory = {}, _invRowItems = list, _tabStopsRefresh = function() end }
        local win = { _focusRing = { { zone = "worldMainInv", focusedElementIdx = 1 } }, _mcSelected = {}, _activeTab = "loot", _mainContent = content }
        local env = "local ZeD_WorldWindow, win, content, _buildWorldInvRowFocusables = ...\nlocal function _refreshWorldStripFocus() end\n"
            .. "local function _closeCardIfItemGone() end\nlocal function _worldMCSlotStale() return false end\n"
        assert(loadstring(env .. code .. "\n" .. fresh))(WW, win, content, function()
            builds = builds + 1
            local e = {}; for i, it in ipairs(content._invRowItems) do e[i] = { item = it, y = i * 20 - at } end
            return e
        end)
        content._listStopsRefresh(content, Fo, true)
        check("STOPS (WORLD): made once as the list comes", builds == 1, builds)
        for i = 1, 60 do geo, at = true, i * 7; content._listStopsRefresh(content, Fo, true) end
        check("STOPS (WORLD): 60 scrolled frames make none", builds == 1, builds)
        win:_focusFresh()
        check("STOPS (WORLD): the controller's first press finds them right", builds == 2 and els.worldMainInv[1].y == 20 - 420, builds .. " " .. tostring(els.worldMainInv[1].y))
        win:_focusFresh()
        check("STOPS (WORLD): and makes them once", builds == 2, builds)
        local fewer = {}; for i = 2, 300 do fewer[i - 1] = list[i] end
        content._invRowItems = fewer
        content._listStopsRefresh(content, Fo, true)
        check("STOPS (WORLD): a thing gone makes them at once", builds == 3 and #els.worldMainInv == 299, builds)
        geo = true; content._listStopsRefresh(content, Fo, false)
        check("STOPS (WORLD): with the controller in use, every scroll", builds == 4, builds)
    end
end

print(string.format("speed_lists_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
