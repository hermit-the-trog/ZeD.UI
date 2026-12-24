-- ZeDUI/tools/qa/fx_craft.lua  (Dec 22 2026, QA; tag fx_craft): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- Presses the Craft and Build tabs, the Journal's Recipes page, the Cooking tab, a campfire's card and the Thermal tab.
-- Mended today: c05-B1 to c05-B6, c05-S2, c05-S3, p6-S1, c03-B1, c04-B1, c04-B2, c04-B3, c04-S3, c20-B1 and two inputs of one name.
-- Found by the read, mended since (what 1.1.8 still has is in ZeDUI/qa/CHECK_release_1_1_8_20261222.md): craft1-1 to craft1-7, craft2-1 to craft2-3.
-- Puts back: his own things, hands, skills, place, the time of day, the cheats, pins, counts and saved dishes, the input
-- lock, the windows' places; every thing and object it made is taken away.

if not RT then error("fx_craft: rt_kit.lua first") end
local Q = RT.make("fx_craft")
Q.maxMs = 420000
Q.maySkip = {
    "two inputs of one name",   -- the game has one such recipe, and only when it lists the ball peen hammer first
    "half card",                -- a screen may not hold the 220 card with the width cap this test sets
    "c05-B6",                   -- a world that hides recipes not learned yet lists none of them
}
local S = { p = RT.p, pn = RT.pn, made = {}, all = {}, stash = {}, xp = {}, wraps = {}, half = {}, keep = {}, md = {}, fav = {}, had = {}, found = {} }
local H, C = {}, {}
S.CC, S.CK, S.F = ZeD and ZeD.CraftingCore, ZeD and ZeD.CookingTab, RT.focus()
S.MD = { "ZeD_CraftPins", "ZeD_CraftCounts", "ZeD_BuildPins", "ZeD_BuildCounts", "ZeD_CookDishes", "ZeD_CookLast" }
S.KEEP = { "show", "showAll", "sort", "activeCat", "ownedOnly", "reqCollapsed", "outCollapsed", "pinnedCollapsed", "freqCollapsed", "allCollapsed" }
S.CARD = { cardSection = true, slotAlt = true, icon = true, stUse = true, modBtn = true, modOpt = true, modOptHead = true }
S.NEAR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
S.RING2 = { { 2, 0 }, { 0, 2 }, { -2, 0 }, { 0, -2 }, { 2, 2 }, { -2, 2 }, { 2, -2 }, { -2, -2 } }
S.FAR = { { 8, 0 }, { 0, 8 }, { -8, 0 }, { 0, -8 }, { 7, 3 }, { -7, 3 }, { 7, -3 }, { 6, 0 }, { 0, 6 }, { -6, 0 }, { 0, -6 }, { 9, 0 } }
S.STAIRS = { { 1, -2 }, { -1, -2 }, { 1, -3 }, { -1, -3 }, { 0, -3 }, { 1, -1 }, { -1, -1 } }
S.MINE = { "carpentry_", "crafted_", "camping_", "walls_" }
S.OWN = { "Base.Plank", "Base.Log", "Base.LargeBranch", "Base.Nails", "Base.Hammer", "Base.Saw", "Base.Screwdriver", "Base.NailsBox",
    "Base.RippedSheets", "Base.StoneWheel", "Base.StoneWheelSmall", "Base.Handle", "Base.Bowl", "Base.ClayBowl", "Base.Lettuce", "Base.Apple", "Base.Steak" }
if not (S.p and S.CC and S.CK and S.F and ZeD_WorldWindow and ZeD_CharacterWindow and ISEntityUI and ISTimedActionQueue) then
    Q.check(false, "set-up: the character, ZeD's Craft tab and the controller's focus are loaded")
    Q.start()
    return
end

-- == steps. T is one part; T.off once its set-up failed
function H.errN() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
function H.nothing() end
function H.s(T, n, fn)
    Q.step(n, function()
        if S.dead or T.off then return end
        local ok, err = pcall(fn)
        if not ok then T.off = true; Q.check(false, T.id .. " set-up: a step of this part ran without an error", err) end
    end)
end
function H.w(T, ms, cond, fn)
    local k = {}
    Q.waitFor(1, 4000000, function()
        if S.dead or T.off then return true end
        local now = getTimestampMs()
        k.t = k.t or now
        local ok, r = pcall(cond)
        if ok and r then k.ok = true; return true end
        return now - k.t >= ms
    end, function()
        if S.dead or T.off then return end
        local ok, err = pcall(fn, k.ok == true)
        if not ok then T.off = true; Q.check(false, T.id .. " set-up: a wait of this part ran without an error", err) end
    end)
end
function H.pause(T, ms) H.w(T, ms, function() return false end, H.nothing) end
function H.setup(T, ok, id, what, detail)
    if ok then return true end
    T.off = true
    Q.check(false, id .. " set-up: " .. what, detail)
    return false
end
function H.val(v) if type(v) == "function" then return v() end; return v end
function H.join(t) local o = {}; for _, v in ipairs(t or {}) do o[#o + 1] = tostring(v) end; return #o > 0 and table.concat(o, ", ") or "none" end
function H.copy(v) if type(v) ~= "table" then return v end; local t = {}; for k, x in pairs(v) do t[k] = H.copy(x) end; return t end
function H.wrap(key, t, n, fn)
    local o = t[n]
    local m = function(...) return fn(o, ...) end
    t[n] = m
    S.wraps[key] = { t = t, n = n, o = o, m = m }
end
function H.unwrapAll() for _, w in pairs(S.wraps) do if w.t[w.n] == w.m then w.t[w.n] = w.o end end; S.wraps = {} end

-- == the game: speed, queue, things, squares
function H.speed(n) if ZEDQA_SPEED then pcall(ZEDQA_SPEED, n) else pcall(setGameSpeed, n) end end
function H.queue() local q = nil; pcall(function() q = ISTimedActionQueue.getTimedActionQueue(S.p) end); return (q and q.queue) or {} end
function H.qkinds() local o = {}; for _, a in ipairs(H.queue()) do o[#o + 1] = tostring(a.Type) end; return H.join(o) end
function H.qstop() pcall(function() ISTimedActionQueue.clear(S.p) end) end
function H.moves()   -- the moves queued before the build, and whether a build is queued
    local n, b = 0, false
    for _, a in ipairs(H.queue()) do
        if a.Type == "ISBuildAction" then b = true end
        if a.Type == "ISInventoryTransferAction" and not b then n = n + 1 end
    end
    return n, b
end
function H.refresh()
    pcall(function() local lp = getPlayerLoot(S.pn); if lp and lp.refreshBackpacks then lp:refreshBackpacks() end end)
    pcall(function() local ip = getPlayerInventory(S.pn); if ip and ip.refreshBackpacks then ip:refreshBackpacks() end end)
    pcall(function() triggerEvent("OnContainerUpdate") end)
    local w = RT.ww()
    if w then w._containersDirty = true; w._craftContainerAt, w._craftTypeCache, w._buildContainerAt, w._buildTypeCache = nil, nil, nil, nil end
end
function H.isItem(it) return it ~= nil and instanceof(it, "InventoryItem") end
function H.ft(it) local s = "?"; if H.isItem(it) then pcall(function() s = tostring(it:getFullType()) end) end; return s end
function H.walkInv(inv, out, depth)
    local items = inv:getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        out[#out + 1] = it
        if depth < 4 and instanceof(it, "InventoryContainer") then
            local sub = it:getInventory()
            if sub then H.walkInv(sub, out, depth + 1) end
        end
    end
end
function H.carried() local out = {}; pcall(H.walkInv, S.p:getInventory(), out, 0); return out end
function H.mark(it) if not H.isItem(it) then return nil end; S.made[#S.made + 1] = it; S.all[#S.all + 1] = it; return it end
function H.put(c, ft) local it = nil; pcall(function() it = c:AddItem(ft) end); return H.mark(it) end
function H.give(ft) return H.put(S.p:getInventory(), ft) end
function H.giveN(ft, n) for _ = 1, n do H.give(ft) end end
function H.drop(ft, sq, ox, oy) local it = nil; pcall(function() it = sq:AddWorldInventoryItem(ft, ox or 0.5, oy or 0.5, 0.0) end); return H.mark(it) end
function H.count(ft) local n = 0; pcall(function() n = S.p:getInventory():getCountTypeRecurse(ft) end); return n end
function H.hammer() local h = H.give("Base.Hammer"); if h then S.p:setPrimaryHandItem(h) end end
function H.removeItem(it)
    if not H.isItem(it) then return end
    pcall(function() if S.p:getPrimaryHandItem() == it then S.p:setPrimaryHandItem(nil) end end)
    pcall(function() if S.p:getSecondaryHandItem() == it then S.p:setSecondaryHandItem(nil) end end)
    pcall(function() if S.p:isEquippedClothing(it) then S.p:removeWornItem(it) end end)
    pcall(function()
        local wo = it:getWorldItem()
        if wo then
            local sq = wo:getSquare()
            if sq and sq:getWorldObjects():contains(wo) then sq:transmitRemoveItemFromSquare(wo) end
            wo:removeFromWorld()
            wo:removeFromSquare()
            it:setWorldItem(nil)
        end
    end)
    pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
end
function H.gone(it) local g = true; pcall(function() g = it:getContainer() == nil and it:getWorldItem() == nil end); return g end
function H.sq(x, y) local s = nil; pcall(function() s = getCell():getGridSquare(x, y, 0) end); return s end
function H.by(d) return H.sq(S.hx + d[1], S.hy + d[2]) end
function H.key(sq) return sq:getX() .. "," .. sq:getY() end
function H.free(sq)
    local good = false
    pcall(function()
        good = sq ~= nil and sq:getFloor() ~= nil and sq:isFree(false) and not sq:HasTree() and sq:getObjects():size() <= 1
            and sq:getWorldObjects():size() == 0 and sq:getVehicleContainer() == nil
    end)
    return good
end
function H.goHome() pcall(function() local f = S.found; S.p:setX(f.x); S.p:setY(f.y); S.p:setZ(f.z); S.p:setLastX(f.x); S.p:setLastY(f.y); S.p:setLastZ(f.z) end) end
function H.sprName(o) local n = ""; pcall(function() local s = o:getSprite(); n = s and tostring(s:getName()) or "" end); return n end
function H.spritesOn(sq, names)
    local n = 0
    pcall(function() local objs = sq:getObjects(); for i = 0, objs:size() - 1 do if names[H.sprName(objs:get(i))] then n = n + 1 end end end)
    return n
end
function H.snapObjs(r)
    local set = {}
    for y = S.hy - r, S.hy + r do
        for x = S.hx - r, S.hx + r do
            local sq = H.sq(x, y)
            local objs = sq and sq:getObjects()
            for i = 0, (objs and objs:size() or 0) - 1 do set[objs:get(i)] = true end
        end
    end
    return set
end
function H.newObjs()   -- built or laid since the start, by the sprites this script uses
    local out = {}
    for o in pairs(H.snapObjs(14)) do
        if not S.objs0[o] and not instanceof(o, "IsoWorldInventoryObject") then
            local n = H.sprName(o)
            for _, pre in ipairs(S.MINE) do if string.sub(n, 1, #pre) == pre then out[#out + 1] = o; break end end
        end
    end
    return out
end
function H.rmObj(o)
    local sq = nil
    pcall(function() sq = o:getSquare() end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(o) end)
        pcall(function() if o:getObjectIndex() >= 0 then sq:RemoveTileObject(o) end end)
        pcall(function() if sq:getObjects():contains(o) then sq:getObjects():remove(o) end end)
        pcall(function() if sq:getSpecialObjects():contains(o) then sq:getSpecialObjects():remove(o) end end)
        pcall(function() sq:RecalcProperties(); sq:RecalcAllWithNeighbours(true) end)
    end
    pcall(function() o:removeFromWorld() end)
    pcall(function() o:removeFromSquare() end)
end
function H.crate()   -- a crate on a free tile beside him; its container
    for _, d in ipairs(S.NEAR) do
        local sq, inv = H.by(d), nil
        if H.free(sq) then
            pcall(function()
                local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
                o:createContainersFromSpriteProperties()
                if o:getContainer() then sq:AddTileObject(o); inv = o:getContainer(); inv:setExplored(true) end
            end)
            if inv then return inv end
        end
    end
    return nil
end
function H.landing(x, y)   -- the floor the stairs' own code adds one level up, and its mark
    pcall(function()
        local up = getCell():getGridSquare(x, y - 1, 1)
        if not up then return end
        local f = up:getFloor()
        if f then H.rmObj(f) end
        up:getModData()["ConnectedToStairstrue"] = nil
        up:RecalcAllWithNeighbours(true)
    end)
end
function H.visible(on)
    if on then
        S.vis = S.vis or { i = S.p:isInvisible() and true or false, c = S.p:isUnlimitedCarry() and true or false }
        S.p:setInvisible(false)
        S.p:setUnlimitedCarry(false)
    elseif S.vis then S.p:setInvisible(S.vis.i); S.p:setUnlimitedCarry(S.vis.c); S.vis = nil end
end
function H.level(name, n) local pk = Perks[name]; if pk and S.p:getPerkLevel(pk) < n then S.p:setPerkLevelDebug(pk, n) end end
function H.xpSnap()
    pcall(function()
        local xp = S.p:getXp()
        for i = 0, PerkFactory.PerkList:size() - 1 do
            local perk = PerkFactory.PerkList:get(i)
            S.xp[#S.xp + 1] = { perk = perk, xp = xp:getXP(perk), lvl = S.p:getPerkLevel(perk) }
        end
    end)
end
function H.xpBack()
    pcall(function()
        local xp = S.p:getXp()
        for _, r in ipairs(S.xp) do
            if math.abs(xp:getXP(r.perk) - r.xp) > 0.001 or S.p:getPerkLevel(r.perk) ~= r.lvl then
                S.p:setPerkLevelDebug(r.perk, r.lvl)
                xp:setXPToLevel(r.perk, r.lvl)
                local now = xp:getXP(r.perk)
                if math.abs(r.xp - now) > 0.001 then xp:AddXPNoMultiplier(r.perk, r.xp - now) end
            end
        end
    end)
    pcall(function() SyncXp(S.p) end)
end

-- == the recipe pages (which: craft, build, jrecipe)
function H.win(which) if which == "jrecipe" then return RT.cw() end; return RT.ww() end
function H.st(which)
    local w = H.win(which)
    if not w then return nil end
    if which == "craft" then return w._craftState elseif which == "build" then return w._buildState end
    return w._jrecipeState
end
function H.data(which)
    local w = H.win(which)
    if not w then return nil end
    if which == "craft" then return w._craftCache elseif which == "build" then return w._buildCache end
    return w._jrecipeData
end
function H.row(which, name)
    local d = H.data(which)
    if not d then return nil end
    if d.byName and d.byName[name] then return d.byName[name] end
    for _, rd in ipairs(d.recipes or {}) do if rd.entry and rd.entry.name == name then return rd end end
    return nil
end
function H.slotOf(which, name, ft)
    local rd = H.row(which, name)
    for i, d in ipairs((rd and rd.entry.inputDefs) or {}) do if d.validTypes and d.validTypes[ft] then return i end end
    return nil
end
function H.zone(which, kind, pred)
    local st = H.st(which)
    for _, z in ipairs((st and st.zones) or {}) do if z.type == kind and (z.w or 0) > 0 and (pred == nil or pred(z)) then return z end end
    return nil
end
function H.slotStop(which, idx)
    local z = H.zone(which, "slotAlt", function(s) return s.idx == idx end)
    return z and (which .. ":slotAlt:" .. tostring(z.sid or z.id)) or nil
end
function H.listed(which) local t = {}; for _, z in ipairs(H.st(which).zones or {}) do if z.type == "recipeRow" then t[z.id] = true end end; return t end
function H.press(w, x, y) local d = w._drawerPanel; d:onMouseDown(x, y); if d.onMouseUp then d:onMouseUp(x, y) end end
function H.click(which, z) H.press(H.win(which), z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)) end
function H.cardUp(which, name)
    local st = H.st(which)
    return st ~= nil and st.selected == name and (st.splitFrac or 0) >= 1 and st._cardGeo ~= nil and H.zone(which, "cardSection") ~= nil
end
function H.keepState(st) local k = {}; for _, f in ipairs(S.KEEP) do k[f] = st[f] end; return k end
function H.plain(which)   -- no card, no list open, every recipe, the list at its top
    local w, st = H.win(which), H.st(which)
    if not st then return end
    if st.altSlotName then S.CC.exitAltMode(st) end
    if st.selected then S.CC.closeCraft(st) end
    st.catDropdownOpen, st.stDropdownOpen, st.sortMenuOpen, st.showMenuOpen = false, false, false, false
    st.pinnedCollapsed, st.freqCollapsed, st.allCollapsed, st.reqCollapsed, st.outCollapsed = false, false, false, false, false
    st._sectionsStale = true
    if which ~= "jrecipe" then S.CC.setShow(st, "all") end
    st.activeCat = "all"
    local f = w["_" .. which .. "Search"]
    if f and f.input then pcall(function() f.input:setText(""); f._lastText = "" end) end
    st.search, st.filterDirty = "", true
    st.scroll:setScrollPos(0)
end
function H.toTab(T, which)   -- queue: the page with its recipes drawn, plain
    local k = {}
    H.s(T, 2, function() if not RT.isOpen() then RT.pairOpen() end end)
    if which == "jrecipe" then
        H.s(T, 10, function() if not RT.charTab("journal") then ZeD_CharacterWindow.openTab(S.pn, "journal") end end)
        H.s(T, 15, function() ZeD.JournalTab.setPage(RT.cw(), 4) end)
    else
        H.s(T, 10, function() if not RT.worldTab(which) then ZeD_WorldWindow.openTab(S.pn, which) end end)
    end
    H.w(T, 15000, function()
        local st = H.st(which)
        if not st or not H.data(which) then return false end
        if which ~= "jrecipe" and ZeD_WorldWindow.isTabShowing(which, S.pn) ~= true then return false end
        if not k.on then k.on = true; S.keep[which] = S.keep[which] or H.keepState(st); H.plain(which); return false end
        return H.zone(which, "recipeRow") ~= nil
    end, function(ok)
        H.setup(T, ok, T.id, "the " .. which .. " page shows its recipes", "tabs " .. tostring(RT.ww() and RT.ww()._activeTab) .. ", " .. tostring(RT.cw() and RT.cw()._activeTab))
    end)
    H.s(T, 25, H.nothing)
end
function H.rowInView(which, name)   -- its zone when the row is wholly in view; else the list is scrolled to it
    local st = H.st(which)
    local g = st and st._listGeo
    local z = H.zone(which, "recipeRow", function(r) return r.id == name end)
    if not (g and z) then return nil end
    if z.y >= g.viewY and z.y + z.h <= g.viewY + g.viewH then return z end
    local span = g.totalH - g.viewH
    if span > 0 then st.scroll:setScrollPos(math.max(0, math.min(1, (st.scroll.scrollPos * span + (z.y - g.viewY) - g.viewH / 2) / span))) end
    return nil
end
function H.openRow(T, which, id, name)   -- queue: a press on the recipe's row opens its card
    -- (Dec 24 2026: the things just laid out make recipes ready, and the list sorts them up a part a frame: three fixed looks
    -- missed a row that had moved. It is followed until it lies still in view for eight looks.)
    local n = 0
    H.w(T, 5000, function()
        if H.rowInView(which, H.val(name)) then n = n + 1 else n = 0 end
        return n >= 8
    end, function()
        local z = H.rowInView(which, H.val(name))
        if H.setup(T, z ~= nil, id, "the row of " .. tostring(H.val(name)) .. " is in view") then H.click(which, z) end
    end)
    H.w(T, 4000, function() return H.cardUp(which, H.val(name)) end, function(ok)
        H.setup(T, ok, id, "a press on the row of " .. tostring(H.val(name)) .. " opens its card", "open " .. tostring(H.st(which).selected))
    end)
end
function H.slot(T, which, id, idx)   -- queue: a press on the idx-th ingredient's row
    local function z() return H.zone(which, "slotAlt", function(s) return s.idx == H.val(idx) end) end
    H.s(T, 3, function() local s = z(); if H.setup(T, s ~= nil, id, "the card shows the ingredient to press") then S.CC.cardFollow(H.st(which), s) end end)
    H.s(T, 4, function() local s = z(); if H.setup(T, s ~= nil, id, "the ingredient is in the card's view") then H.click(which, s) end end)
end
function H.bar(T, which, key, what)   -- queue: a press on the down arrow of a scroll bar (craft1-2)
    local k = {}
    H.s(T, 3, function()
        local sc = H.st(which)[key]
        if H.setup(T, sc ~= nil and sc.visible == true and (sc.height or 0) > 0 and (sc.width or 0) > 0, "craft1-2", what .. " has a scroll bar", tostring(sc and sc.visible)) then
            sc:setScrollPos(0)
            k.sc = sc
        end
    end)
    H.s(T, 4, function()
        local sc = k.sc
        local a = sc.arrowH or sc.width
        k.x, k.y = math.floor(sc.x + sc.width / 2), math.floor(sc.y + sc.height - (sc.reserveBottom or 0) - a / 2)
        k.p0 = sc.scrollPos
        H.win(which)._drawerPanel:onMouseDown(k.x, k.y)
        k.p1 = sc.scrollPos
    end)
    H.s(T, 3, function()
        local d, p = H.win(which)._drawerPanel, math.max(k.p1, k.sc.scrollPos)
        if d.onMouseUp then d:onMouseUp(k.x, k.y) end
        -- now: the press is taken and nothing moves; only the wheel reaches this bar
        Q.check(p > k.p0, "craft1-2 a press on the down arrow of the bar of " .. what .. " scrolls it", string.format("from %.4f to %.4f", k.p0, p))
        k.sc:setScrollPos(0)
    end)
end
function H.favKeep(name)   -- the game's own favorite mark of a recipe, as found
    pcall(function()
        local k = BaseCraftingLogic.getFavouriteModDataString(name)
        if k and S.fav[k] == nil then S.fav[k] = { v = S.p:getModData()[k] } end
    end)
end
function H.favBack() local md = S.p:getModData(); for k, v in pairs(S.fav) do md[k] = v.v end end
function H.pinFlip(name)
    local w, st = RT.ww(), H.st("craft")
    pcall(S.CC.togglePin, w, name, "ZeD_CraftPins", "_craftPins", "filterDirty")
    st.pins, st.filterDirty = w._craftPins or {}, true
    H.favBack()
end
function H.pinned(name) return S.CC.isPinned(RT.ww(), name, "_craftPins") and true or false end
function H.tallest()   -- the listed recipe with the most ingredients to choose for, all of different names
    local seen, best, name = H.listed("craft"), 2, nil
    for _, rd in ipairs(H.data("craft").recipes or {}) do
        local e = rd.entry
        if e and seen[e.name] and not e.stationInfo and not S.CC.outputsRepeatTitle(e) then
            local n, names, twice = 0, {}, false
            for _, d in ipairs(e.inputDefs or {}) do
                if names[d.name] then twice = true end
                names[d.name] = true
                if (d.altCount or 0) > 0 then n = n + 1 end
            end
            if n > best and not twice then best, name = n, e.name end
        end
    end
    return name
end

-- == the pad
function H.lockFound()
    local key = nil
    pcall(function()
        local zo = PZAPI.ModOptions:getOptions("ZeD_UI")
        local o, keys = zo and zo.dict and zo.dict["inputModeLock"], ZeD.Settings.inputLockKeys
        if o and keys then key = keys[o:getValue() or 1] end
    end)
    if key == nil then pcall(function() local md = S.p:getModData().ZeD_Gamepad; key = md and md.inputModeLock end) end
    return key or "auto"
end
function H.padOn(which)
    local Det = ZeD.Input and ZeD.Input.Detector
    if not (Det and Det.setLockedMode) then return end
    pcall(Det.setLockedMode, "gamepad")
    S.padUp = true
    pcall(S.F.claimFocus, H.win(which))
end
function H.padOff()
    if not S.padUp then return end
    S.padUp = nil
    for _, b in ipairs({ "A", "B", "X", "Y" }) do RT.pad(b, nil) end
    pcall(function() S.F.releaseFocus(S.pn) end)
    local Det = ZeD.Input and ZeD.Input.Detector
    pcall(function()
        Det.setLockedMode(nil)
        if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
    end)
end
function H.zoneName(which) return which == "jrecipe" and "charTabContent" or "worldTabContent" end
function H.stops(which)
    local w = H.win(which)
    for _, z in ipairs((w and w._focusRing) or {}) do if z.zone == H.zoneName(which) then return z.elements or {} end end
    return {}
end
function H.stop(which, id) for _, e in ipairs(H.stops(which)) do if e.id == id then return e end end; return nil end
function H.kindIds(which, kind) local o = {}; for _, e in ipairs(H.stops(which)) do if e.craftKind == kind then o[#o + 1] = e.id end end; return o end
function H.cardStops(which, from)   -- the card's stops in their order, from the stop `from` on
    local out, on = {}, false
    for _, e in ipairs(H.stops(which)) do
        if e.id == from then on = true end
        if on and S.CARD[e.craftKind] then out[#out + 1] = e.id end
    end
    return out
end
function H.focused(which) local el = nil; pcall(function() el = S.F.getFocusedElement(H.win(which)) end); return el and el.id or nil, el end
function H.focusId(which, id)
    local w, e = H.win(which), nil
    if id == nil then return false end
    pcall(S.F.claimFocus, w)
    pcall(function() e = S.F.focusWhere(w, H.zoneName(which), function(el) return el.id == id end) end)
    w._navLast = nil
    return e and true or false
end
function H.tap(T, which, name)
    local k = {}
    H.s(T, 1, function() k.on = true; RT.pad(name, true); RT.padDown(Joypad[name .. "Button"], H.win(which)) end)
    Q.step(4, function() if k.on then RT.pad(name, false) end end)
    Q.step(4, function() if k.on then RT.pad(name, nil) end end)
end
function H.pressStop(T, which, id, stop)   -- queue: the controller put on a stop, then A
    H.s(T, 4, function() H.setup(T, H.focusId(which, H.val(stop)), id, "the controller stands on " .. tostring(H.val(stop)), "it stands on " .. tostring((H.focused(which)))) end)
    H.s(T, 6, H.nothing)
    H.tap(T, which, "A")
end
function H.padRow(T, which, id, name)   -- queue: A on a recipe's row opens its card
    H.s(T, 4, function() H.rowInView(which, H.val(name)) end)
    H.s(T, 4, H.nothing)
    H.pressStop(T, which, id, function() return which .. ":row:" .. tostring(H.val(name)) end)
    H.w(T, 4000, function() return H.cardUp(which, H.val(name)) end, function(ok)
        H.setup(T, ok, id, "A on the row of " .. tostring(H.val(name)) .. " opens its card", "open " .. tostring(H.st(which).selected))
    end)
    H.pause(T, 500)
end
function H.walk(T, which, dir, max, stop, fn)   -- queue: the D-pad one way, a press every sixth frame (80 ms at least), until stop(id, el)
    local k = { n = 0, gap = 0, at = 0, seen = {} }
    H.w(T, 25000, function()
        if k.gap > 0 then k.gap = k.gap - 1; return false end
        if getTimestampMs() - k.at < 80 then return false end
        if k.n > 0 then
            local id, el = H.focused(which)
            k.seen[#k.seen + 1] = id or "nothing"
            if stop(id, el) then return true end
        end
        if k.n >= max() then return true end
        k.n, k.gap, k.at = k.n + 1, 5, getTimestampMs()
        RT.padDir(dir, H.win(which))
        return false
    end, function() fn(k.seen) end)
end
function H.halfOn(T, which, what, soft)   -- soft: goes on beside the list when the half card does not hold
    local k = { last = -1, n = 0 }
    H.s(T, 2, function()
        local w = H.win(which)
        H.plain(which)
        S.half[which] = S.half[which] or { v = w._maxWinW }
        w._maxWinW = ZeD.T.px(700)
    end)
    H.w(T, 4000, function()
        local e = math.floor(H.win(which)._drawerEffW or 0)
        if e == k.last then k.n = k.n + 1 else k.last, k.n = e, 0 end
        return k.n >= 6 and math.abs(e - ZeD.T.px(220)) <= 1
    end, function(ok)
        if ok then return end
        if soft then Q.say("note " .. what .. ": the half card does not hold here (" .. k.last .. " px), pressed beside the list"); return end
        T.off = true
        Q.skip("half card: " .. what, "the drawer is " .. k.last .. " px here")
    end)
end
function H.halfOff() for which, m in pairs(S.half) do local w = H.win(which); if w then w._maxWinW = m.v end end; S.half = {} end

-- == the build cursor
function H.cursor() local c = nil; pcall(function() c = getCell():getDrag(S.pn) end); return c end
function H.noCursor() pcall(function() if getCell():getDrag(S.pn) ~= nil then getCell():setDrag(nil, S.pn) end end) end
function H.onPointer(T, id, name)   -- queue: the piece's card, then a press on Build; T.cur is the game's cursor
    H.toTab(T, "build")
    H.openRow(T, "build", id, name)
    H.w(T, 8000, function() local rd = H.row("build", name); return rd ~= nil and rd.status == "craftable" and H.zone("build", "action_build") ~= nil end, function(ok)
        local rd = H.row("build", name)
        H.setup(T, ok, id, name .. " can be built with what is in reach", "status " .. tostring(rd and rd.status) .. ", missing " .. tostring(rd and rd.missingCount))
    end)
    H.s(T, 20, function() H.click("build", H.zone("build", "action_build")) end)
    H.w(T, 3000, function() local c = H.cursor(); return c ~= nil and c.objectInfo ~= nil end, function(ok)
        if H.setup(T, ok, id, "a press on Build puts the piece on the pointer") then T.cur = H.cursor() end
    end)
    H.s(T, 8, H.nothing)
end
function H.wallLike(cur, id)
    if cur.isWallLike then return end
    cur.isWallLike = true
    Q.say("note " .. id .. ": the pointer is not over the world, so the piece was named a wall by hand, as the game does while it draws it")
end
function H.place(cur, sq)   -- as a click's release (ISBuildingObject's DoTileBuilding)
    cur.square, cur.isLeftDown = sq, false
    cur.canBeBuild = cur:isValid(sq) and true or false
    cur.build = true
    DoTileBuilding(cur, false, sq:getX(), sq:getY(), sq:getZ(), sq)
    cur.build = false
end
function H.spot(cur, ring, used)
    for _, d in ipairs(ring) do
        local sq = H.by(d)
        if H.free(sq) and not (used and used[H.key(sq)]) and cur:isValid(sq) then return sq end
    end
    return nil
end
function H.idle(T) if #H.queue() == 0 then T.still = (T.still or 0) + 1 else T.still = 0 end; return T.still >= 10 end

-- == the end of every part
function H.campIso()
    local iso = nil
    pcall(function() local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq); if lo then iso = lo:getIsoObject() end end)
    return iso
end
function H.campOff()
    local so = nil
    pcall(function() so = SCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq) end)
    if so then pcall(function() SCampfireSystem.instance:removeCampfire(so) end) end
    S.fireSq = nil
end
function H.tidy()
    H.speed(1)
    H.unwrapAll()
    H.padOff()
    H.noCursor()
    H.qstop()
    for _, which in ipairs({ "craft", "build", "jrecipe" }) do if H.st(which) then pcall(H.plain, which) end end
    local s = RT.cw() and RT.cw()._cook
    if s then s.plan, s.popup, s.qty = {}, nil, 1 end
    pcall(ZeD_WorldWindow.closeObjectCard, S.pn)
    for _, it in ipairs(S.made) do H.removeItem(it) end
    S.made = {}
    if S.fireSq then H.campOff() end
    for _, o in ipairs(H.newObjs()) do H.rmObj(o) end
    if S.stairs then H.landing(S.stairs.x, S.stairs.y); S.stairs = nil end
    for _, it in ipairs(H.carried()) do if not S.had[it] then H.removeItem(it) end end
    H.visible(false)
    local f = S.found
    pcall(function() if S.p:getPrimaryHandItem() ~= f.hp then S.p:setPrimaryHandItem(f.hp) end end)
    pcall(function() if S.p:getSecondaryHandItem() ~= f.hs then S.p:setSecondaryHandItem(f.hs) end end)
    H.goHome()
    H.refresh()
end
function H.clean(ms)
    Q.step(2, function() if not S.dead then H.tidy() end end)
    if ms then Q.waitMs(ms) else Q.step(8, H.nothing) end
end

-- == 0. set-up
function C.setup()
    Q.step(30, function()
        if S.p:isDead() then S.dead = true; Q.check(false, "set-up: the character is alive"); return end
        local f, md = S.found, S.p:getModData()
        S.e0 = H.errN()
        if ZEDQA_HOME then pcall(ZEDQA_HOME, "fx_craft") end
        H.speed(1)
        H.qstop()
        f.x, f.y, f.z = S.p:getX(), S.p:getY(), S.p:getZ()
        S.hx, S.hy = math.floor(f.x), math.floor(f.y)
        f.hp, f.hs = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
        f.open, f.tod = RT.isOpen(), getGameTime():getTimeOfDay()
        if not S.p:isGodMod() then S.p:setGodMod(true); Q.say("note: god mode was off, turned on and left on") end
        f.invinc = S.p:isInvincible() and true or false
        f.inst = S.p:isTimedActionInstantCheat() and true or false
        f.bc = S.p:isBuildCheat() and true or false
        f.bm, f.mdc = ISBuildMenu.cheat, ISMoveableDefinitions.cheat
        S.p:setInvincible(true)
        S.p:setTimedActionInstantCheat(false)
        S.p:setBuildCheat(false)
        ISBuildMenu.cheat, ISMoveableDefinitions.cheat = false, false
        for _, it in ipairs(H.carried()) do S.had[it] = true end
        S.objs0 = H.snapObjs(14)
        for _, k in ipairs(S.MD) do S.md[k] = { v = H.copy(md[k]) } end
        H.xpSnap()
        S.lockWas = H.lockFound()
        pcall(function() local cur = ZeD.Stations.current(S.p); if cur then f.st = cur; ZeD.Stations.unbind(S.p) end end)
        RT.pairOpen()
    end)
    Q.step(40, function()
        if S.dead then return end
        if ZEDQA_LAYOUT_SNAP then S.layout = ZEDQA_LAYOUT_SNAP() end
        S.found.jpage = RT.cw() and RT.cw()._journalSubTab or 1
        S.found.jkept = (ZeD.JournalTab._kept or {})[S.pn]
    end)
    local T = { id = "set-up" }
    H.toTab(T, "craft")
    H.s(T, 2, function()   -- his own things of the kinds used here, set aside
        local set = {}
        for _, ft in ipairs(S.OWN) do set[ft] = true end
        for _, nm in ipairs({ "DrillPlank", "OpenBox100" }) do
            local rd = H.row("craft", nm)
            for _, d in ipairs((rd and rd.entry.inputDefs) or {}) do for ft in pairs(d.validTypes or {}) do set[ft] = true end end
        end
        for _, it in ipairs(H.carried()) do
            if set[H.ft(it)] and it:getAttachedSlot() == -1 and not it:isEquipped() and not S.p:isEquippedClothing(it) then
                local c = it:getContainer()
                if c then c:Remove(it); S.stash[#S.stash + 1] = { it = it, c = c } end
            end
        end
        H.refresh()
        Q.say(#S.stash .. " of his own things of the kinds used here set aside")
    end)
end

-- == 1. the Craft tab in a window of the usual height
function C.mouse()
    local T = { id = "c05-B2" }
    H.toTab(T, "craft")
    H.s(T, 2, function()
        local z = H.zone("craft", "sortMenu")
        if not H.setup(T, z ~= nil, "c05-B2", "the band shows its Sort box") then return end
        local x, y, r = z.x + math.floor(z.w / 2), 0, nil
        for _, dy in ipairs({ math.floor(z.h / 2), 3, z.h - 3 }) do   -- (a head of the list may lie under one of them)
            if not r then
                y = z.y + dy
                r = H.zone("craft", "recipeRow", function(q) return x >= q.x and x < q.x + q.w and y >= q.y and y < q.y + q.h end)
            end
        end
        if not H.setup(T, r ~= nil, "c05-B2", "a recipe's row lies hidden under the Sort box", #(H.st("craft").zones or {}) .. " zones") then return end
        H.favKeep(r.id)
        local was = H.pinned(r.id)
        RT.ww()._drawerPanel:onRightMouseDown(x, y)
        local now = H.pinned(r.id)
        -- before: the recipe hidden under the box was pinned, or lost its pin
        Q.check(now == was, "c05-B2 a right-click on the Sort box pins no recipe hidden under it", tostring(r.id) .. " pinned: " .. tostring(was) .. " before, " .. tostring(now) .. " after")
        if now ~= was then H.pinFlip(r.id) end
    end)
    H.clean()
end
function C.listBar(which, what)
    local T = { id = "craft1-2" }
    H.toTab(T, which)
    H.bar(T, which, "scroll", what)
    H.clean()
end
function C.sameName()
    local T = { id = "two inputs of one name" }
    H.toTab(T, "craft")
    H.s(T, 2, function()
        local listed = H.listed("craft")
        for _, rd in ipairs(H.data("craft").recipes or {}) do
            local seen = {}
            for i, d in ipairs(rd.entry.inputDefs or {}) do
                if (d.altCount or 0) > 0 then
                    if seen[d.name] and not T.name and listed[rd.entry.name] then T.name, T.i, T.j = rd.entry.name, seen[d.name], i end
                    seen[d.name] = seen[d.name] or i
                end
            end
        end
        if not T.name then T.off = true; Q.skip("two inputs of one name: the second one's list opens", "no recipe here has two inputs of one name") end
    end)
    H.openRow(T, "craft", T.id, function() return T.name end)
    H.slot(T, "craft", T.id, function() return T.i end)
    H.s(T, 8, function() H.setup(T, H.st("craft").altSlotIdx == T.i, T.id, "a press on the first of the two opens its list", tostring(H.st("craft").altSlotIdx)) end)
    H.slot(T, "craft", T.id, function() return T.j end)
    H.s(T, 8, function()
        -- before: the second press was taken for the same input and only shut the list
        Q.check(H.st("craft").altSlotIdx == T.j, "two inputs of one name: a press on the second opens its own list", T.name .. ": inputs " .. T.i .. " and " .. T.j .. ", open " .. tostring(H.st("craft").altSlotIdx))
    end)
    H.clean()
end
function C.noTable()
    local T = { id = "c05-S2", n = 0, f = 0 }
    H.toTab(T, "craft")
    H.s(T, 2, function()
        H.give("Base.Plank")
        H.give("Base.Screwdriver")
        H.refresh()
        H.setup(T, ISEntityUI.FindCraftSurface(S.p, 2) == nil, "c05-S2", "no table stands within two tiles of him")
    end)
    H.openRow(T, "craft", "c05-S2", "DrillPlank")
    H.w(T, 10000, function()
        local rd = H.row("craft", "DrillPlank")
        return rd ~= nil and #(rd.ingredients or {}) > 0 and (rd.missingCount or 0) == 0 and (rd.status == "missing" or rd.status == "station")
    end, function(ok)
        local rd = H.row("craft", "DrillPlank")
        if not H.setup(T, ok, "c05-S2", "both things are there and the card still asks for a table", "status " .. tostring(rd and rd.status) .. ", missing " .. tostring(rd and rd.missingCount)) then return end
        H.wrap("surface", ISEntityUI, "FindCraftSurface", function(o, ...) T.n = T.n + 1; return o(...) end)
    end)
    H.w(T, 2000, function() T.f = T.f + 1; return false end, function()
        H.unwrapAll()
        -- before: a look for a table on every drawn frame the line showed
        Q.check(T.n >= 1 and T.n <= 10, "c05-S2 a card that needs a table looks for one about once a second", T.n .. " looks in 2 s, " .. T.f .. " frames")
    end)
    H.clean()
end
function C.batch()
    local T = { id = "c05-S3", calls = 0, rows = 0, inFrame = 0, worst = 0 }
    H.toTab(T, "craft")
    H.s(T, 2, function() H.giveN("Base.NailsBox", 20); H.refresh() end)
    H.openRow(T, "craft", "c05-S3", "OpenBox100")
    H.slot(T, "craft", "c05-S3", 1)
    H.s(T, 8, function()
        local z = H.zone("craft", "altPick", function(a) return a.id == "Base.NailsBox" end)
        if H.setup(T, z ~= nil, "c05-S3", "the list of boxes holds the box of nails") then H.click("craft", z) end
    end)
    H.w(T, 10000, function()
        local c, rd = RT.ww()._craftStartChk, H.row("craft", "OpenBox100")
        return S.CC.pickFor(H.st("craft"), "OpenBox100", 1) == "Base.NailsBox" and c ~= nil and c.name == "OpenBox100" and c.pickMost ~= nil
            and (rd.maxBatchQty or 0) > 1
    end, function(ok)
        local c = RT.ww()._craftStartChk
        if not H.setup(T, ok, "c05-S3", "the box of nails is chosen and its batch counted", "most " .. tostring(c and c.most) .. ", counted " .. tostring(c and c.pickMost)) then return end
        T.most = math.max(c.most or 1, c.pickMost or 1)
        H.wrap("picked", S.CC, "pickedCraftAction", function(o, ...) T.calls = T.calls + 1; return o(...) end)
        H.wrap("row", S.CC, "refreshRow", function(o, ...)   -- (made slow on purpose, so a slice of a frame ends on any computer)
            T.rows, T.inFrame = T.rows + 1, T.inFrame + 1
            if T.rows - math.floor(T.rows / 50) * 50 == 0 then local t = getTimestampMs() + 2; while getTimestampMs() < t do end end
            return o(...)
        end)
    end)
    H.w(T, 6500, function() if T.inFrame > T.worst then T.worst = T.inFrame end; T.inFrame = 0; return false end, function()
        H.unwrapAll()
        local all = #(H.data("craft").recipes or {})
        -- before: the whole batch was counted again with each gathering, about five times in this time
        Q.check(T.calls <= math.floor(T.most * 2.5), "c05-S3 the batch of a chosen ingredient is not counted anew every second", T.calls .. " crafts tried in 6.5 s for a batch of " .. T.most)
        if not H.setup(T, all > 0 and T.rows >= all, "p6-S1", "every row was gone over in this time", T.rows .. " of " .. all) then return end
        -- before, on the stable line: every row in one frame, once a second
        Q.check(T.worst <= math.floor(all / 2), "p6-S1 the list's rows are gone over a part a frame, not all in one", "at most " .. T.worst .. " of " .. all .. " in one frame")
    end)
    H.clean()
end
function C.amount()
    local T = { id = "craft1-7" }
    H.toTab(T, "craft")
    H.s(T, 2, function() H.giveN("Base.NailsBox", 20); H.refresh() end)
    H.openRow(T, "craft", "craft1-7", "OpenBox100")
    H.w(T, 10000, function() local rd = H.row("craft", "OpenBox100"); return rd ~= nil and (rd.maxBatchQty or 0) > 1 and H.zone("craft", "action_dec") ~= nil end, function(ok)
        H.setup(T, ok, "craft1-7", "twenty boxes can be opened and the card shows its amount", tostring(H.row("craft", "OpenBox100") and H.row("craft", "OpenBox100").maxBatchQty))
    end)
    H.s(T, 1, function() S.CC.closeCraft(H.st("craft")) end)
    H.s(T, 40, function() H.padOn("craft") end)
    H.padRow(T, "craft", "craft1-7", "OpenBox100")
    H.pause(T, 300)
    H.s(T, 1, function()
        local id = H.stop("craft", "craft:actDec") and "craft:actDec" or "craft:actQty"
        H.setup(T, H.focusId("craft", id), "craft1-7", "the controller stands on the amount", tostring((H.focused("craft"))))
    end)
    H.s(T, 6, function() RT.padDir("up", RT.ww()) end)
    H.s(T, 6, function()
        local id, el = H.focused("craft")
        -- now: the list beside the card, or the search box over it
        Q.check(el ~= nil and S.CARD[el.craftKind] == true, "craft1-7 Up from the amount goes to the card over it", "landed on " .. tostring(id))
    end)
    H.clean()
end

-- == 2. the Craft tab in a short window
function C.short(on)
    Q.step(2, function()
        if S.dead then return end
        local w = RT.ww()
        if on then
            if w and not S.tall then S.tall = w:getHeight(); w:setHeight(math.max(w.minimumHeight or 0, math.floor(ZeD.T.px(280)))) end
        else
            H.halfOff()
            if w and S.tall then w:setHeight(S.tall) end
            S.tall = nil
        end
    end)
    Q.step(55, H.nothing)
end
function C.tallCard()
    local T = { id = "c05-B1", want = {} }
    H.toTab(T, "craft")
    H.s(T, 2, function() T.name = H.tallest(); H.setup(T, T.name ~= nil, "c05-B1", "the list has a recipe with three ingredients or more to choose for") end)
    H.openRow(T, "craft", "c05-B1", function() return T.name end)
    H.s(T, 20, function()
        local g = H.st("craft")._cardGeo
        H.setup(T, g ~= nil and g.total > g.h, "c05-B1", "the card of " .. T.name .. " is taller than its view", tostring(g and g.total) .. " px in " .. tostring(g and g.h))
    end)
    H.bar(T, "craft", "cardScroll", "the recipe card")
    H.s(T, 4, function() H.plain("craft") end)
    H.s(T, 40, function() H.padOn("craft") end)
    H.padRow(T, "craft", "c05-B1", function() return T.name end)
    H.s(T, 2, function()
        local e = H.stop("craft", "craft:card:req")
        if H.setup(T, e ~= nil, "c05-B1", "the card's Required head has a stop") then T.x0, T.w0 = e.x or 0, e.w or 0 end
    end)
    -- (the card is moved a little and back: its stops are then put in anew, and the walk under this is judged alone)
    H.s(T, 2, function() H.st("craft").cardScroll:setScrollPos(0.3) end)
    H.s(T, 10, function() H.st("craft").cardScroll:setScrollPos(0) end)
    H.s(T, 10, function()
        local e = H.stop("craft", "craft:card:req")
        local x, w = e and e.x or 0, e and e.w or 0
        -- now: they keep the place of the slide's first frame. The faster the frames the narrower they are, and past
        -- about 150 a second Down from the head goes straight to Craft
        Q.check(e ~= nil and math.abs(x - T.x0) <= 1 and math.abs(w - T.w0) <= 1, "craft1-7 the stops of a card opened by A lie on its rows once it has slid open",
            string.format("the head's stop at x %d, %d wide; the row at x %d, %d wide", T.x0, T.w0, x, w))
    end)
    H.s(T, 2, function()
        T.want = H.cardStops("craft", "craft:card:req")
        H.setup(T, #T.want >= 4 and H.focusId("craft", "craft:card:req"), "c05-B1", "the controller stands on the card's Required head", H.join(T.want))
    end)
    H.s(T, 6, H.nothing)
    H.walk(T, "craft", "down", function() return #T.want + 3 end, function(_, el) return el == nil or not S.CARD[el.craftKind] end, function(seen)
        local good = #seen == #T.want
        for i = 2, #T.want do if seen[i - 1] ~= T.want[i] then good = false end end
        -- before: from the first row out of view Down went straight to Craft and passed over the rows under it
        Q.check(good, "c05-B1 Down walks every stop of a card taller than its view, then leaves it", "wanted " .. H.join(T.want) .. "; got " .. H.join(seen))
    end)
    H.s(T, 4, function() H.setup(T, H.focusId("craft", "craft:actBuild"), "c05-B1", "the controller stands on Craft", tostring((H.focused("craft")))) end)
    H.s(T, 6, H.nothing)
    H.walk(T, "craft", "up", function() return #T.want + 3 end, function(id, el) return id == "craft:card:req" or el == nil or not S.CARD[el.craftKind] end, function(seen)
        local n, good = #T.want, #seen == #T.want
        for i = 1, n do if seen[i] ~= T.want[n + 1 - i] then good = false end end
        -- before: Up from Craft took the row the view's edge cuts and passed over the ones under it
        Q.check(good, "c05-B1 Up from Craft walks the same stops backwards", "got " .. H.join(seen))
    end)
    H.tap(T, "craft", "B")
    H.pause(T, 1500)
    H.s(T, 1, function()
        local st, id = H.st("craft"), (H.focused("craft"))
        -- now: the card shuts and the controller stands on Show at the foot of the tab
        Q.check(st.selected == nil and id == "craft:row:" .. T.name, "craft1-3 B on an open card shuts it and goes back to its recipe's row", "open " .. tostring(st.selected) .. ", on " .. tostring(id))
    end)
    H.s(T, 10, function()   -- (pin-1)
        local rows = {}
        for _, z in ipairs(H.st("craft").zones or {}) do if z.type == "recipeRow" then rows[#rows + 1] = z.id end end
        T.deep = rows[math.max(1, math.floor(#rows * 0.7))]
        if T.deep == nil or H.pinned(T.deep) or not H.focusId("craft", "craft:row:" .. T.deep) then
            T.off = true
            Q.check(false, "pin-1 set-up: a free row deep in the list (" .. tostring(T.deep) .. ")")
            return
        end
        H.favKeep(T.deep)
    end)
    H.s(T, 30, H.nothing)
    H.tap(T, "craft", "X")
    H.pause(T, 700)
    H.s(T, 1, function()
        local st = H.st("craft")
        local g, z = st._listGeo, H.zone("craft", "recipeRow", function(r) return r.id == T.deep end)
        local at = H.focused("craft")
        local m = H.zone("craft", "recipeRow", function(r) return "craft:row:" .. tostring(r.id) == at end)
        local up = m and g and (m.y - g.viewY)
        -- before: the mark went along to Pinned at the top, far out of the view, and the view stayed
        Q.check(up ~= nil and up > -m.h and up < g.viewH, "pin-1 X on a recipe deep in the list leaves the mark in view",
            "X on " .. T.deep .. "; the mark is on " .. tostring(at) .. ", its row " .. tostring(up) .. " px from the top of a view " .. tostring(g and g.viewH)
            .. " px high; the pinned row at " .. tostring(z and g and (z.y - g.viewY)) .. string.format("; the list scrolled to %.4f", st.scroll and st.scroll.scrollPos or -1))
        if H.pinned(T.deep) then H.pinFlip(T.deep) end
    end)
    H.clean()
end
function C.drillPlank(T, id)   -- queue: one plank, one screwdriver, the card of Drill Plank by the controller; T.s1, T.s2, T.j
    H.toTab(T, "craft")
    H.s(T, 2, function() H.give("Base.Plank"); H.give("Base.Screwdriver"); H.refresh(); H.padOn("craft") end)
    H.padRow(T, "craft", id, "DrillPlank")
    H.s(T, 10, function()
        T.j = H.slotOf("craft", "DrillPlank", "Base.Screwdriver")
        T.s1, T.s2 = H.slotStop("craft", H.slotOf("craft", "DrillPlank", "Base.Plank")), H.slotStop("craft", T.j)
        H.setup(T, T.s1 ~= nil and T.s2 ~= nil and T.s1 ~= T.s2, id, "the card shows both ingredients", tostring(T.s1) .. ", " .. tostring(T.s2))
    end)
    H.pressStop(T, "craft", id, function() return T.s1 end)
    H.s(T, 20, function() H.setup(T, H.stop("craft", "craft:altPick:Base.Plank") ~= nil, id, "the first ingredient's list offers the plank", H.join(H.kindIds("craft", "altPick"))) end)
end
function C.twoLists()
    local T = { id = "craft1-1" }
    C.drillPlank(T, "craft1-1")
    H.pressStop(T, "craft", "craft1-1", function() return T.s2 end)
    H.s(T, 20, function()
        if not H.setup(T, H.st("craft").altSlotIdx == T.j, "craft1-1", "the second ingredient's list is open", tostring(H.st("craft").altSlotIdx)) then return end
        -- now: the first list's stops stay, and A on one of them chooses a plank for the second ingredient
        Q.check(H.stop("craft", "craft:altPick:Base.Screwdriver") ~= nil and H.stop("craft", "craft:altPick:Base.Plank") == nil,
            "craft1-1 the second ingredient's list has its own stops", H.join(H.kindIds("craft", "altPick")))
    end)
    H.clean()
end
function C.slotBack()
    local T = { id = "craft1-4" }
    C.drillPlank(T, "craft1-4")
    H.s(T, 4, function() H.setup(T, H.focusId("craft", "craft:altPick:Base.Plank"), "craft1-4", "the controller stands on the plank in the list") end)
    H.s(T, 6, H.nothing)
    H.tap(T, "craft", "B")
    H.pause(T, 1500)
    H.s(T, 1, function()
        local st, id = H.st("craft"), (H.focused("craft"))
        -- now: the stop with the same number takes the mark, another recipe's row
        Q.check(st.altSlotName == nil and st.selected == "DrillPlank" and id == T.s1, "craft1-4 B in an ingredient's list goes back to that ingredient", "card " .. tostring(st.selected) .. ", on " .. tostring(id) .. ", wanted " .. T.s1)
        H.giveN("Base.Plank", 30)
        H.refresh()
    end)
    H.pause(T, 1600)
    H.pressStop(T, "craft", "c05-B5", function() return T.s1 end)
    H.s(T, 20, function() H.setup(T, H.focusId("craft", "craft:altPick:Base.Plank"), "c05-B5", "the list is open again, the controller on the plank") end)
    H.s(T, 6, H.nothing)
    H.tap(T, "craft", "A")
    H.w(T, 4000, function() local st = H.st("craft"); local g = st._altGeo; return (st._altItemN or 0) >= 30 and g ~= nil and g.total > g.h end, function(ok)
        local st = H.st("craft")
        for _, o in ipairs((st.altItems and st.altItems.owned) or {}) do if o.fullType == "Base.Plank" and o.items then T.last = o.items[#o.items] end end
        H.setup(T, ok and T.last ~= nil, "c05-B5", "the planks are listed one by one and run past the view", tostring(st._altItemN) .. " listed")
    end)
    H.s(T, 6, function() H.focusId("craft", "craft:altPick:Base.Plank") end)
    H.s(T, 6, H.nothing)
    H.walk(T, "craft", "down", function() return 45 end, function(_, el) return el ~= nil and el.item ~= nil and el.item == T.last end, function(seen)
        local _, el = H.focused("craft")
        -- before: only the rows in view had a stop and nothing scrolled the list, so Down went from the last of them to the band
        Q.check(el ~= nil and el.item == T.last, "c05-B5 Down reaches the last of the planks listed one by one", #seen .. " presses, now on " .. tostring(seen[#seen]))
    end)
    H.clean()
end
function C.half()
    local T = { id = "c05-B4" }
    H.toTab(T, "craft")
    H.s(T, 2, function() H.giveN("Base.NailsBox", 20); H.refresh() end)
    H.halfOn(T, "craft", "an ingredient's list on the 220 card")
    H.s(T, 2, function() H.padOn("craft") end)
    H.padRow(T, "craft", "c05-B4", "OpenBox100")
    H.s(T, 4, function() T.s1 = H.slotStop("craft", 1); H.setup(T, T.s1 ~= nil, "c05-B4", "the half card shows its ingredient") end)
    H.pressStop(T, "craft", "c05-B4", function() return T.s1 end)
    H.s(T, 20, function()
        local id, el = H.focused("craft")
        -- before: the list was never drawn on the half card, so there was nothing to land on
        Q.check(#H.kindIds("craft", "altPick") > 0 and el ~= nil and el.craftKind == "altPick", "c05-B4 on the half card A on an ingredient lands on the first thing to choose", "on " .. tostring(id) .. " of " .. H.join(H.kindIds("craft", "altPick")))
    end)
    H.tap(T, "craft", "B")
    H.pause(T, 700)
    H.s(T, 1, function()
        local st, id = H.st("craft"), (H.focused("craft"))
        -- (guards the way back out of the list; before there was no list to leave, so the mark had not moved)
        Q.check(st.altSlotName == nil and st.selected == "OpenBox100" and id == T.s1, "c05-B4 on the half card B in the list goes back to that ingredient", "card " .. tostring(st.selected) .. ", on " .. tostring(id))
    end)
    H.pressStop(T, "craft", "c05-B4", function() return T.s1 end)
    H.s(T, 20, H.nothing)
    H.tap(T, "craft", "A")
    H.pause(T, 700)
    H.s(T, 1, function()
        local pick = S.CC.pickFor(H.st("craft"), "OpenBox100", 1)
        -- before: no list was drawn, so the second A chose nothing
        Q.check(pick == "Base.NailsBox" and #H.queue() == 0 and H.count("Base.NailsBox") == 20, "c05-B4 on the half card a second A chooses, it starts no craft",
            "chosen " .. tostring(pick) .. ", " .. H.count("Base.NailsBox") .. " of 20 boxes left, queued: " .. H.qkinds())
    end)
    H.clean(900)
end
function C.wheel()
    local T = { id = "c05-B3" }
    H.toTab(T, "craft")
    H.halfOn(T, "craft", "the wheel over the 220 card")
    H.s(T, 2, function() T.name = H.tallest(); H.setup(T, T.name ~= nil, "c05-B3", "the list has a recipe with three ingredients or more to choose for") end)
    H.openRow(T, "craft", "c05-B3", function() return T.name end)
    H.s(T, 20, function()
        local d, st = RT.ww()._drawerPanel, H.st("craft")
        local g = st._cardGeo
        if not H.setup(T, g ~= nil and st._listGeo == nil and g.total > g.h, "c05-B3", "the card lies over the list and is taller than its view", tostring(g and g.total) .. " px in " .. tostring(g and g.h)) then return end
        local ox, oy, x, y = d.getMouseX, d.getMouseY, (g.x or 0) + math.floor((g.w or d:getWidth()) / 2), g.y + math.floor(g.h / 2)
        local c0, l0 = st.cardScroll.scrollPos, st.scroll.scrollPos
        d.getMouseX = function() return x end
        d.getMouseY = function() return y end
        local ok, err = pcall(function() d:onMouseWheel(1) end)
        d.getMouseX, d.getMouseY = nil, nil
        if d.getMouseX ~= ox then d.getMouseX = ox end
        if d.getMouseY ~= oy then d.getMouseY = oy end
        -- before: the wheel moved the list, which is not on screen there
        Q.check(ok and st.cardScroll.scrollPos > c0 and st.scroll.scrollPos == l0, "c05-B3 the wheel over the half card scrolls the card, not the hidden list",
            string.format("card %.4f to %.4f, list %.4f to %.4f", c0, st.cardScroll.scrollPos, l0, st.scroll.scrollPos) .. (ok and "" or (", " .. tostring(err))))
    end)
    H.clean(900)
end

-- == 3. the Journal's Recipes page
function C.learn()
    local T = { id = "c05-B6" }
    H.toTab(T, "jrecipe")
    H.s(T, 2, function()
        local seen, best = H.listed("jrecipe"), -1
        for _, rd in ipairs(H.data("jrecipe").recipes or {}) do
            local e = rd.entry
            if e and e.needLearn and rd.learned == false and seen[e.name] and not S.CC.outputsRepeatTitle(e) and #(e.inputDefs or {}) > best then best, T.name = #(e.inputDefs or {}), e.name end
        end
        if not T.name then T.off = true; Q.skip("c05-B6 the magazine's row of a recipe not learned", "every recipe listed here is known"); return end
        S.CC.openCraft(H.st("jrecipe"), T.name)
    end)
    H.w(T, 4000, function() return H.cardUp("jrecipe", T.name) end, function(ok) H.setup(T, ok, "c05-B6", "the card of " .. tostring(T.name) .. " opens") end)
    H.s(T, 20, function()
        H.wrap("slotRow", ZeD.Molecules, "drawSlotRow", function(o, panel, x, y, ...)
            local g = H.st("jrecipe")._cardGeo
            if g and g.off then local over = y + ZeD.T.px(24) - (g.y - g.off + g.total); if T.past == nil or over > T.past then T.past = over end end
            return o(panel, x, y, ...)
        end)
    end)
    H.s(T, 10, function()
        H.unwrapAll()
        -- before: the magazine's row was not counted, and the last row ended 8 px or more past the card's height
        Q.check(T.past ~= nil and T.past <= 1, "c05-B6 every row of a recipe not learned lies inside the card's height", T.name .. ": the last row ends " .. tostring(T.past) .. " px past it")
    end)
    H.clean()
end
function C.openIn()
    local T = { id = "craft1-5" }
    H.toTab(T, "jrecipe")
    H.s(T, 2, function() H.padOn("jrecipe") end)
    H.padRow(T, "jrecipe", "craft1-5", "SawLargeBranch")
    H.s(T, 1, function() if H.st("jrecipe")._listGeo == nil then T.off = true; Q.skip("half card: a second recipe opened in the Journal", "the Journal's page is the 220 card here") end end)
    H.padRow(T, "jrecipe", "craft1-5", "SawLogs")
    H.pressStop(T, "jrecipe", "craft1-5", "jrecipe:actOpen")
    H.w(T, 3000, function() local c = H.st("craft"); return c ~= nil and c.selected ~= nil end, function()
        local c = H.st("craft")
        -- now: the stops of the recipe opened before stay, and Open in Craft opens that one
        Q.check(c ~= nil and c.selected == "SawLogs", "craft1-5 Open in Craft opens the recipe the Journal's card shows", "the card shows " .. tostring(H.st("jrecipe").selected) .. ", Craft opened " .. tostring(c and c.selected))
    end)
    H.clean()
end
function C.journalBack()
    local T = { id = "craft1-6" }
    H.toTab(T, "jrecipe")
    H.halfOn(T, "jrecipe", "craft1-6", true)
    H.s(T, 2, function() H.padOn("jrecipe") end)
    H.padRow(T, "jrecipe", "craft1-6", "SawLogs")
    H.s(T, 4, function() H.setup(T, H.focusId("jrecipe", "jrecipe:card:req"), "craft1-6", "the controller stands on the card's Required head", tostring((H.focused("jrecipe")))) end)
    H.s(T, 6, H.nothing)
    H.tap(T, "jrecipe", "B")
    H.pause(T, 1500)
    H.s(T, 1, function()
        local st, id = H.st("jrecipe"), (H.focused("jrecipe"))
        -- now: B has no job there, the card stays open
        Q.check(st.selected == nil and id == "jrecipe:row:SawLogs", "craft1-6 B on a recipe's card in the Journal shuts it and goes back to its row", "open " .. tostring(st.selected) .. ", on " .. tostring(id))
    end)
    H.clean()
    Q.step(2, H.halfOff)
    Q.step(30, H.nothing)
end

-- == 4. cooking, the campfire, the body's heat
function H.cook() local w = RT.cw(); return w and w._cook or nil end
function H.cookLook() local s = H.cook(); if s then s.scanAt, s.visAt, s.ingCache = -1, nil, nil end end
function H.cookDrawn() local w, s = RT.cw(), H.cook(); return w ~= nil and w._activeTab == "cooking" and s ~= nil and #(s.zones or {}) > 0 end
function H.cpress(id)   -- a click at the middle of a zone of the tab; one scrolled out of its pane as the controller's A presses it
    local s = H.cook()
    local z = s and s.byId and s.byId[id]
    if not z then return false end
    local x, y, c = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2), z.clip
    if c and not (x >= c.x and x < c.x + c.w and y >= c.y and y < c.y + c.h) then z.fn() else RT.cw()._drawerPanel:onMouseDown(x, y) end
    return true
end
function H.cookRows() local t = {}; for _, g in ipairs(S.CK._test.ingredients(H.cook(), S.p)) do t[g.ft] = true end; return t end
function H.dish(T, id, key)   -- queue: the dish picked from its list
    H.s(T, 6, function() if H.cook().popup ~= "dish" then H.cpress("cook:dish") end end)
    H.s(T, 6, function() H.cpress("cook:pop:dish:" .. key) end)
    H.s(T, 6, function() H.setup(T, H.cook().dish == key, id, "the Dish list picks " .. key, tostring(H.cook().dish)) end)
end
function C.cook()
    local T = { id = "c04-S3" }
    H.s(T, 2, function() if not RT.isOpen() then RT.pairOpen() end end)
    H.s(T, 10, function()
        T.bowl = H.give("Base.Bowl")
        H.give("Base.Lettuce")
        H.give("Base.Apple")
        S.p:getModData().ZeD_CookDishes = {}
        H.refresh()
        H.cookLook()
    end)
    H.w(T, 8000, function() for _, id in ipairs(RT.tabs(RT.charStrip())) do if id == "cooking" then return true end end; return false end, function(ok)
        if H.setup(T, ok, "c04-S3", "with a bowl and a lettuce the Cooking tab is in the strip", H.join(RT.tabs(RT.charStrip()))) then RT.charTab("cooking") end
    end)
    H.w(T, 6000, H.cookDrawn, function(ok) H.setup(T, ok, "c04-S3", "the Cooking tab opens") end)
    H.s(T, 10, function()
        T.shut = #H.cook().dishGeo.modes + #H.cook().baseGeo.modes
        H.cpress("cook:dish")
    end)
    H.s(T, 6, function()
        local n = #H.cook().dishGeo.modes
        -- before: both lists were made on every frame, open or shut
        Q.check(T.shut == 0 and n > 0, "c04-S3 the Dish list is made only while it is open", T.shut .. " rows made while shut, " .. n .. " when open")
    end)
    H.dish(T, "c04-B1", "Salad")
    H.s(T, 6, function() H.cpress("cook:ing:Base.Lettuce") end)
    H.s(T, 6, function() H.cpress("cook:save") end)
    H.s(T, 6, function() H.setup(T, #(S.p:getModData().ZeD_CookDishes or {}) == 1, "c04-B1", "a salad of one lettuce is saved") end)
    H.dish(T, "c04-B1", "FruitSalad")
    H.s(T, 6, function() H.cpress("cook:ing:Base.Apple") end)
    H.s(T, 10, function() H.cpress("cook:dish") end)
    H.s(T, 6, function()
        local s, r = H.cook(), H.cookRows()
        if not H.setup(T, s.dish == "FruitSalad" and #s.plan == 1 and r["Base.Apple"] and not r["Base.Lettuce"], "c04-B1", "a fruit salad with an apple is open, no lettuce among its rows", tostring(s.dish) .. ", " .. #s.plan .. " planned") then return end
        local ok = H.cpress("cook:pop:saved:1")
        r = H.cookRows()
        -- before: the fruit salad's rows stayed until the next look, up to a second later
        Q.check(ok and s.dish == "Salad" and r["Base.Lettuce"] == true, "c04-B1 a saved salad picked over a fruit salad in the same bowl lists its own things at once", tostring(s.dish) .. ", lettuce listed " .. tostring(r["Base.Lettuce"]))
    end)
    -- the base: two bowls in a crate, the second one chosen, then picked up
    H.s(T, 4, function()
        T.inv = H.crate()
        if not H.setup(T, T.inv ~= nil, "c04-B2", "a crate stands beside him") then return end
        H.put(T.inv, "Base.Bowl")
        H.put(T.inv, "Base.ClayBowl")
        H.refresh()
        H.cookLook()
    end)
    H.w(T, 8000, function() local b = H.cook().bases; return b ~= nil and #(b.Salad or {}) == 3 end, function(ok)
        if not H.setup(T, ok, "c04-B2", "the tab finds the two bowls in the crate", #((H.cook().bases or {}).Salad or {}) .. " bowls") then return end
        H.removeItem(T.bowl)
        H.refresh()
        H.cookLook()
    end)
    H.w(T, 8000, function() local b = H.cook().bases; return H.cookDrawn() and b ~= nil and #(b.Salad or {}) == 2 end, function(ok) H.setup(T, ok, "c04-B2", "only the crate's two bowls are left") end)
    H.dish(T, "c04-B2", "Salad")
    H.s(T, 6, function() H.cpress("cook:base") end)
    H.s(T, 6, function()
        local ok, s = H.cpress("cook:pop:base:2"), H.cook()
        local o = s.bases.Salad[2]
        if not H.setup(T, ok and s.baseIdx == 2 and o ~= nil, "c04-B2", "the second bowl is chosen", tostring(s.baseIdx)) then return end
        T.it = o.item
        T.inv:Remove(T.it)
        S.p:getInventory():AddItem(T.it)
        H.refresh()
    end)
    H.w(T, 5000, function() for _, o in ipairs(H.cook().bases.Salad or {}) do if o.item == T.it and o.mine then return true end end; return false end, function(ok)
        if not H.setup(T, ok, "c04-B2", "the tab sees the bowl on him") then return end
        local s = H.cook()
        local o = s.bases.Salad[s.baseIdx]
        -- before: the number 2 was kept, which then named the other bowl
        Q.check(o ~= nil and o.item == T.it, "c04-B2 the chosen bowl stays chosen when he picks it up", "chosen " .. tostring(o and o.name) .. ", number " .. tostring(s.baseIdx) .. ", picked up " .. H.ft(T.it))
    end)
    H.clean()
end
function C.fire()
    local T = { id = "c04-B3", n = 0, all = 0 }
    H.s(T, 2, function()
        for _, d in ipairs(S.RING2) do if not S.fireSq and H.free(H.by(d)) then S.fireSq = H.by(d) end end
        if H.setup(T, S.fireSq ~= nil and SCampfireSystem ~= nil and SCampfireSystem.instance ~= nil and CCampfireSystem ~= nil, "c04-B3", "a free tile for a campfire") then SCampfireSystem.instance:addCampfire(S.fireSq) end
    end)
    H.w(T, 5000, function() T.iso = H.campIso(); return T.iso ~= nil end, function(ok)
        if not H.setup(T, ok, "c04-B3", "a cold campfire stands beside him") then return end
        local c = T.iso:getContainer()
        T.food = c and H.put(c, "Base.Steak") or nil
        if H.setup(T, T.food ~= nil, "c04-B3", "a steak lies in it") then ZeD.ObjectCards.open(S.p, "fire", T.iso) end
    end)
    H.w(T, 4000, function() local c = ZeD_WorldWindow.getObjectCard(S.pn); return c ~= nil and c.entry ~= nil and c.entry.def ~= nil and c.entry.def.id == "fire" end, function(ok)
        if not H.setup(T, ok, "c04-B3", "the campfire's card opens") then return end
        H.wrap("clock", ZeD.CookClock, "minutesLeft", function(o, it, ct, target, hot)
            T.all = T.all + 1
            if it == T.food and not hot then T.n = T.n + 1 end
            return o(it, ct, target, hot)
        end)
    end)
    H.w(T, 2500, function() return T.n >= 5 end, function()
        H.unwrapAll()
        -- before: this card asked the clock only on the heat, so it never forgot the last fire's pace
        Q.check(T.n >= 1, "c04-B3 the card of a cold campfire tells the cook clock its steak is off the heat", T.n .. " of " .. T.all .. " calls")
    end)
    H.clean()
end
function C.thermal()
    local T = { id = "c20-B1", g = 0, m = 0, seen = {}, nw = 0 }
    H.s(T, 2, function() if not RT.isOpen() then RT.pairOpen() end end)
    H.s(T, 10, function() if not RT.charTab("thermal") then ZeD_CharacterWindow.openTab(S.pn, "thermal") end end)
    H.w(T, 6000, function() local w = RT.cw(); return w ~= nil and w._activeTab == "thermal" and w._thermalScroll ~= nil end, function(ok) H.setup(T, ok, "c20-B1", "the Thermal tab opens", tostring(RT.cw() and RT.cw()._activeTab)) end)
    H.s(T, 40, function()
        H.wrap("cols", ZeD.ThermalTab, "gridCols", function(o, lw, c) T.g = T.g + 1; if not T.seen[lw] then T.seen[lw] = true; T.nw = T.nw + 1 end; return o(lw, c) end)
        H.wrap("grid", ZeD.ThermalTab, "_measureGridContent", function(o, ...) T.m = T.m + 1; return o(...) end)
    end)
    H.w(T, 3000, function() return T.m >= 10 end, function()
        H.unwrapAll()
        -- before: two counts a draw, one for the measure and one for the draw, at two widths
        Q.check(T.m > 0 and T.g == T.m and T.nw == 1, "c20-B1 the thermal grid is measured and drawn by one count of columns", T.m .. " draws, " .. T.g .. " counts at " .. T.nw .. " widths")
    end)
    H.clean()
end

-- == 5. the Build tab
function C.wallFar()
    local T = { id = "c03-B1", ms = {}, kinds = {} }
    H.s(T, 2, function()
        H.level("Woodwork", 3)
        local inv = H.crate()
        if not H.setup(T, inv ~= nil, "c03-B1", "a crate stands beside him") then return end
        for _, ft in ipairs({ "Base.Plank", "Base.Plank", "Base.Nails", "Base.Nails" }) do H.put(inv, ft) end
        H.hammer()
        H.refresh()
    end)
    H.onPointer(T, "c03-B1", "WoodenWallFrame")
    H.s(T, 2, function()
        H.wallLike(T.cur, "c03-B1")
        T.sq = H.spot(T.cur, S.FAR)
        if not H.setup(T, T.sq ~= nil, "c03-B1", "a free tile about eight tiles away takes the wall") then return end
        T.n0 = (S.p:getModData().ZeD_BuildCounts or {}).WoodenWallFrame or 0
        H.place(T.cur, T.sq)
        local n, b = H.moves()
        -- before: the walk to the wall threw the moves away, a walk and the build were left
        Q.check(b and n >= 1, "c03-B1 a wall eight tiles from the crate: its planks and nails are fetched before the build", n .. " moves; queued: " .. H.qkinds())
    end)
    H.w(T, 60000, function()   -- (at normal speed: to see 55 asks how long it takes)
        local a, now = H.queue()[1], getTimestampMs()
        if a ~= T.head then
            if T.head then
                local k = tostring(T.head.Type)
                if not T.ms[k] then T.ms[k] = 0; T.kinds[#T.kinds + 1] = k end
                T.ms[k] = T.ms[k] + now - T.at
            end
            T.head, T.at = a, now
        end
        return H.idle(T)
    end, function()
        local n1 = (S.p:getModData().ZeD_BuildCounts or {}).WoodenWallFrame or 0
        local up = H.spritesOn(T.sq, { carpentry_02_100 = true, carpentry_02_101 = true })
        -- before: the build ran its whole time for nothing and was never counted
        Q.check(up == 1 and n1 == T.n0 + 1, "c03-B1 the wall then stands and is counted once", up .. " walls on the tile, counted " .. T.n0 .. " to " .. n1 .. ", still queued: " .. H.qkinds())
        local t = {}
        for _, k in ipairs(T.kinds) do t[#t + 1] = k .. " " .. string.format("%.1f", T.ms[k] / 1000) .. " s" end
        Q.say("note, to see 55, at normal speed: " .. H.join(t))
    end)
    H.clean()
end
function C.stairs()
    local T = { id = "craft2-1" }
    H.s(T, 2, function()
        H.level("Woodwork", 3)
        for _, c in ipairs(S.STAIRS) do
            local a, b, d = H.by(c), H.by({ c[1], c[2] + 1 }), H.by({ c[1], c[2] + 2 })
            if not T.tiles and H.free(a) and H.free(b) and H.free(d) then T.tiles = { a, b, d } end
        end
        if not H.setup(T, T.tiles ~= nil, "craft2-1", "three free tiles in a row for the stairs") then return end
        local used, piles = {}, {}
        for _, sq in ipairs(T.tiles) do used[H.key(sq)] = true end
        for _, d in ipairs(S.NEAR) do local sq = H.by(d); if #piles < 3 and H.free(sq) and not used[H.key(sq)] then piles[#piles + 1] = sq end end
        if not H.setup(T, #piles == 3, "craft2-1", "three free tiles beside him for the logs", #piles .. " found") then return end
        for i = 1, 12 do H.drop("Base.Log", piles[math.floor((i - 1) / 4) + 1], 0.2 + 0.2 * (i - math.floor((i - 1) / 4) * 4 - 1), 0.5) end
        H.hammer()
        H.give("Base.Saw")
        H.giveN("Base.RippedSheets", 12)
        H.visible(true)
        H.refresh()
        H.setup(T, S.p:getInventory():getCapacityWeight() > 0, "craft2-1", "what he carries has its weight")
    end)
    H.onPointer(T, "craft2-1", "Log_Stairs")
    H.s(T, 2, function()
        local sq = T.tiles[1]
        if not H.setup(T, T.cur:isValid(sq) and true or false, "craft2-1", "the stairs fit there") then return end
        S.stairs = { x = sq:getX(), y = sq:getY() }
        H.place(T.cur, sq)
        T.q0 = H.qkinds()
        H.speed(2)
    end)
    H.w(T, 30000, function() return H.idle(T) end, function()
        H.speed(1)
        local up, logs = 0, H.count("Base.Log")
        for _, sq in ipairs(T.tiles) do up = up + H.spritesOn(sq, { crafted_02_96 = true, crafted_02_97 = true, crafted_02_98 = true }) end
        -- now: every log is carried first, the fifth does not fit, and the build is gone with no word
        Q.check(up == 3 and logs == 0, "craft2-1 log stairs are built from the logs beside him, more than he can carry", up .. " of 3 parts stand, " .. logs .. " logs carried; queued at the start: " .. T.q0)
    end)
    H.clean()
end
function C.quern()
    local T = { id = "craft2-2" }
    H.s(T, 2, function()
        H.level("Masonry", 1)
        local piles = {}
        T.used = {}
        for _, d in ipairs(S.NEAR) do local sq = H.by(d); if #piles < 2 and H.free(sq) then piles[#piles + 1] = sq; T.used[H.key(sq)] = true end end
        if not H.setup(T, #piles == 2, "craft2-2", "two free tiles beside him for the stones", #piles .. " found") then return end
        H.drop("Base.StoneWheel", piles[1])
        H.drop("Base.StoneWheelSmall", piles[2], 0.3, 0.3)
        H.drop("Base.StoneWheelSmall", piles[2], 0.7, 0.3)
        H.drop("Base.Handle", piles[2], 0.5, 0.7)
        H.visible(true)
        H.refresh()
    end)
    H.onPointer(T, "craft2-2", "Stone_Quern")
    H.s(T, 2, function()
        T.sq = H.spot(T.cur, S.NEAR, T.used)
        if not H.setup(T, T.sq ~= nil, "craft2-2", "a free tile beside him takes the quern") then return end
        H.place(T.cur, T.sq)
        T.q0 = H.qkinds()
        H.speed(2)
    end)
    H.w(T, 20000, function() return H.idle(T) end, function()
        H.speed(1)
        local up, kept = H.spritesOn(T.sq, { crafted_02_40 = true }), H.count("Base.StoneWheel") + H.count("Base.StoneWheelSmall") + H.count("Base.Handle")
        -- now: the stones are carried first, the third does not fit, and the build is gone with no word
        Q.check(up == 1 and kept == 0, "craft2-2 a stone quern is built from the stones beside him, more than he can carry", up .. " quern stands, " .. kept .. " of its things carried; queued at the start: " .. T.q0)
    end)
    H.clean()
end
function H.wornBag()   -- the bag he wears, else a school bag put on
    local inv = nil
    local wi = S.p:getWornItems()
    for i = 0, wi:size() - 1 do local it = wi:get(i):getItem(); if not inv and instanceof(it, "InventoryContainer") then inv = it:getInventory() end end
    if inv then return inv end
    local it = H.give("Base.Bag_Schoolbag")
    local loc = it and it:canBeEquipped()
    if loc then S.p:setWornItem(loc, it) end
    if it and S.p:isEquippedClothing(it) then return it:getInventory() end
    return nil
end
function C.wallBag()
    local T = { id = "craft2-3" }
    H.s(T, 2, function()
        H.level("Woodwork", 3)
        local inv = H.wornBag()
        if not H.setup(T, inv ~= nil, "craft2-3", "he wears a bag") then return end
        for _, ft in ipairs({ "Base.Plank", "Base.Plank", "Base.Nails", "Base.Nails" }) do H.put(inv, ft) end
        H.hammer()
        H.refresh()
    end)
    H.onPointer(T, "craft2-3", "WoodenWallFrame")
    H.s(T, 2, function()
        H.wallLike(T.cur, "craft2-3")
        local sq = H.spot(T.cur, S.NEAR)
        if not H.setup(T, sq ~= nil, "craft2-3", "a free tile beside him takes the wall") then return end
        H.place(T.cur, sq)
        local n, b = H.moves()
        -- now: each plank and nail is moved out of the bag first, about 20 s for a wall in place of 5
        Q.check(b and n == 0, "craft2-3 a wall from the planks in the bag he wears starts at once, nothing moved first", n .. " moves; queued: " .. H.qkinds())
    end)
    H.clean()
end

-- == the put-back
function C.putBack()
    Q.mark()
    Q.step(2, function() if not S.dead then H.tidy() end end)
    Q.step(5, function()
        if S.dead then return end
        local f, md, w = S.found, S.p:getModData(), RT.ww()
        H.halfOff()
        if S.tall and w then w:setHeight(S.tall); S.tall = nil end
        for _, s in ipairs(S.stash) do pcall(function() if s.it:getContainer() == nil then s.c:AddItem(s.it) end end) end
        for k, v in pairs(S.md) do md[k] = v.v end
        H.favBack()
        for _, r in ipairs({ { "craft", "ZeD_CraftPins", "_craftPins" }, { "build", "ZeD_BuildPins", "_buildPins" } }) do
            if w then pcall(S.CC.loadPins, w, r[2], r[3]); local st = H.st(r[1]); if st then st.pins = w[r[3]] or {} end end
        end
        for which, k in pairs(S.keep) do
            local st = H.st(which)
            if st then for _, n in ipairs(S.KEEP) do st[n] = k[n] end; st._sectionsStale, st.filterDirty = true, true end
        end
        pcall(function() ZeD.JournalTab.setPage(RT.cw(), f.jpage or 1); ZeD.JournalTab._kept[S.pn] = f.jkept end)
        S.p:setTimedActionInstantCheat(f.inst)
        S.p:setBuildCheat(f.bc)
        S.p:setInvincible(f.invinc)
        ISBuildMenu.cheat, ISMoveableDefinitions.cheat = f.bm, f.mdc
        H.xpBack()
        pcall(function() getGameTime():setTimeOfDay(f.tod) end)
        if f.st then pcall(function() ZeD.Stations.bind(S.p, f.st) end) end
        H.goHome()
        H.refresh()
    end)
    Q.step(10, function() if not S.dead and ZEDQA_LAYOUT_BACK and S.layout then ZEDQA_LAYOUT_BACK(S.layout, "fx_craft") end end)
    Q.step(40, function()
        if S.dead then return end
        local f, left, lost = S.found, {}, 0
        for _, it in ipairs(S.all) do if not H.gone(it) then left[#left + 1] = H.ft(it) end end
        for _, o in ipairs(H.newObjs()) do left[#left + 1] = H.sprName(o) end
        for _, it in ipairs(H.carried()) do if not S.had[it] then left[#left + 1] = "carried " .. H.ft(it) end end
        for _, s in ipairs(S.stash) do if s.it:getContainer() == nil then lost = lost + 1 end end
        Q.check(#left == 0 and lost == 0, "put back: every thing and object this script made is gone, his own are back", "left " .. H.join(left) .. "; " .. lost .. " of his own missing")
        local bad = {}
        local function same(ok, what) if not ok then bad[#bad + 1] = what end end
        same(math.abs(S.p:getX() - f.x) < 0.6 and math.abs(S.p:getY() - f.y) < 0.6, "place")
        same(S.p:getPrimaryHandItem() == f.hp and S.p:getSecondaryHandItem() == f.hs, "hands")
        for _, r in ipairs(S.xp) do if S.p:getPerkLevel(r.perk) ~= r.lvl then bad[#bad + 1] = "skill " .. tostring(r.perk) end end
        same((S.p:isTimedActionInstantCheat() and true or false) == f.inst and (S.p:isBuildCheat() and true or false) == f.bc and ISBuildMenu.cheat == f.bm, "cheats")
        same(H.lockFound() == S.lockWas, "input lock")
        same(getGameSpeed() == 1 and #H.queue() == 0 and H.cursor() == nil, "speed, queue or pointer")
        Q.check(#bad == 0, "put back: place, hands, skills, cheats, input lock as found, nothing queued, speed 1", "differs: " .. H.join(bad))
        local e1 = H.errN()
        Q.check(e1 == S.e0, "no Lua error came up while the script ran", tostring(S.e0) .. " before, " .. tostring(e1) .. " after")
        if f.open == false then RT.pairShut() end
    end)
end

C.setup()
C.mouse(); C.listBar("craft", "the Craft list"); C.sameName(); C.noTable(); C.batch(); C.amount()
C.short(true)
C.tallCard(); C.twoLists(); C.slotBack(); C.half(); C.wheel()
C.short(false)
C.listBar("jrecipe", "the Journal's recipe list"); C.learn(); C.openIn(); C.journalBack()
C.cook(); C.fire(); C.thermal()
C.listBar("build", "the Build list"); C.wallFar(); C.stairs(); C.quern(); C.wallBag()
C.putBack()
Q.start()
