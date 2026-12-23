-- ZeDUI/tools/qa/fx_cards.lua  (Dec 22 2026, QA; tag fx_cards): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- Presses today's fixes to the item cards, the Equip, Identity and Radio tabs, the World window, put back and pins, and to
-- the belt, the dash, the car radio, the seat picker, the watch and the two-way radio (lots cards and hud1).
-- Ids: c06-B1 c06-B2 c08-B2 c10-B1 c10-B2 c10-B3 c10-B4 c10-B5 c12-B3 c18-B2 c20-B3 c21-S1 c22-B1 c23-B1 c27-B1 c27-B2
-- c27-B3 c27-S2 c30-B2 c36-B2 c37-B4 c38-B3 c39-B1 c42-B3 c43-B1 c43-B2 c43-S1 c43-S2; to_see_in_game 20, 27, 47, 48, 72.
-- Found by the read of the fixes, mended since (what 1.1.8 still has is in ZeDUI/qa/CHECK_release_1_1_8_20261222.md): cards-1 cards-2 cards-3 cards-4 cards-5 hud1-1 hud1-2.
-- Puts back: the windows, tabs, hands, clothes, belt, pins, pages read, a recipe learned, body hair, ZeD's options, the scale, the
-- watch's place, the Defense fold, the list's stacks and scroll, his place. What it places (a rain collector, a fridge, a bag,
-- a body, a police car) and what it gives him goes again. No pictures.
if not RT then error("fx_cards: rt_kit.lua first") end
local Q = RT.make("fx_cards")
Q.maxMs = 270000
Q.maySkip = {
    "c39-B1",   -- 1.2 only: the stable line has no ZeD.Seats.modPress
    "c08-B2",   -- body hair is a man's line: left out when the save's character is a woman
}
local Z = ZeD
local H = {}
local S = { p = RT.p, pn = RT.pn, built = {}, all = {}, stackWas = {}, worn = {}, optWas = {}, sizes = {} }
S.RING1 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
S.NEAR = { { 2, 1 }, { -2, -1 }, { 1, 2 }, { -1, -2 }, { 2, -1 }, { -2, 1 }, { 1, -2 }, { -1, 2 } }

-- ===================================================================== helpers
function H.speed(n) if ZEDQA_SPEED then ZEDQA_SPEED(n) else setGameSpeed(n) end end
function H.nm(it)
    if it == nil then return "nothing" end
    local n = nil
    pcall(function() n = it:getDisplayName() end)
    return tostring(n)
end
function H.has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end
function H.copy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = H.copy(v) end
    return o
end
function H.mid(z) return math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2) end
-- his queue of actions
function H.queue() local q = ISTimedActionQueue.getTimedActionQueue(S.p); return (q and q.queue) or {} end
function H.idle() return #H.queue() == 0 end
function H.types()
    local t = {}
    for _, a in ipairs(H.queue()) do t[#t + 1] = tostring(a.Type) end
    return (#t > 0) and table.concat(t, " ") or "none"
end
function H.count(ty)
    local n = 0
    for _, a in ipairs(H.queue()) do if tostring(a.Type) == ty then n = n + 1 end end
    return n
end
function H.clear() pcall(ISTimedActionQueue.clear, S.p) end
function H.hands(a, b) S.p:setPrimaryHandItem(a); S.p:setSecondaryHandItem(b) end
-- the Character window's list, a row in it, its card
function H.content() local w = RT.cw(); return w and w._mainContent end
function H.shut()
    local w, c = RT.cw(), H.content()
    if not (w and c) then return end
    c._selectedItems = {}
    c._lastClickedItem = nil
    if w._updateDrawer then w._updateDrawer(c) end
end
function H.rowZone(item)
    local c = H.content()
    for _, z in ipairs((c and c._hitZones) or {}) do if z.id == item then return z end end
    return nil
end
function H.clickPoint(c, z, item)
    if not (c and z and c.hitZoneAt) then return nil end
    local x = z.x + math.floor(z.w / 2)
    for _, f in ipairs({ 0.5, 0.3, 0.7, 0.15, 0.85 }) do
        local y = z.y + math.floor(z.h * f)
        local hz = c:hitZoneAt(x, y)
        if hz ~= nil and hz.id == item then return x, y end
    end
    return nil
end
function H.seekRow(item)   -- a condition: the row where a press reaches it, else the list one step further down
    local c = H.content()
    if not c then return false end
    local z0 = H.rowZone(item)
    if z0 and H.clickPoint(c, z0, item) ~= nil then return true end
    local sc = c._scroll
    if sc and sc.setScrollPos then
        S.seekPos = (S.seekPos or -0.1) + 0.1
        if S.seekPos > 1.001 then S.seekPos = 0 end
        sc:setScrollPos(S.seekPos)
    end
    return false
end
function H.click(item)   -- (a click on the row of the card already up shuts it: only when not H.cardOn(item))
    local c, z = H.content(), H.rowZone(item)
    if not (c and z) then return false end
    local x, y = H.clickPoint(c, z, item)
    if not x then return false end
    c._zedLastClick = nil   -- (never a double-click)
    c:onMouseDown(x, y)
    c:onMouseUp(x, y)
    return true
end
function H.card() local w = RT.cw(); return w and w._itemCard end
function H.cardOn(item)
    local w = RT.cw()
    local c = w and w._itemCard
    return item ~= nil and w ~= nil and w._drawerItem == item and c ~= nil and c.item == item
end
function H.unstack(it)
    local c = H.content()
    if not (c and it) then return end
    local ft = it:getFullType()
    c._expandedStacks = c._expandedStacks or {}
    if S.stackWas[ft] == nil then S.stackWas[ft] = c._expandedStacks[ft] or false end
    c._expandedStacks[ft] = true
end
function H.cardStill(it)   -- a condition: its card is up and has stood still for some frames
    if not H.cardOn(it) then S.geo = nil; return false end
    local c = H.card()
    local k = math.floor(c:getAbsoluteX()) .. ":" .. math.floor(c:getAbsoluteY()) .. ":" .. math.floor(c:getWidth()) .. ":" .. math.floor(c:getHeight())
    if S.geo and S.geo.k == k then S.geo.n = S.geo.n + 1 else S.geo = { k = k, n = 0 } end
    return S.geo.n >= 8 and c._model ~= nil and c._model.item == it
end
-- the steps that open S[key]'s card by a click on its row; S.cardOk after (flag: only when S[flag] holds)
function H.open(key, id, flag)
    local function off() return flag ~= nil and not S[flag] end
    Q.step(2, function()
        S.cardOk, S.seekPos, S.geo = false, nil, nil
        if not off() then H.unstack(S[key]) end
    end)
    Q.waitFor(3, 240, function() return off() or (S[key] ~= nil and H.seekRow(S[key])) end, function(ok)
        if ok and not off() and not H.cardOn(S[key]) then H.click(S[key]) end
    end)
    Q.waitFor(2, 240, function() return off() or H.cardStill(S[key]) end, function(ok)
        if off() then return end
        S.cardOk = ok
        if not ok then Q.check(false, id .. " set-up: its card opens by a click on its row", H.nm(S[key])) end
    end)
    Q.waitMs(300)
end
-- the card reads the raw pointer when it is drawn: the globals stood in for the polls of one step, put back at once.
-- points { x, y, down } in screen px; over: what the window's isMouseOver answers
function H.poll(card, points, over)
    local win = Z.Atoms.windowOf(card)
    local gx, gy, gb, at = getMouseX, getMouseY, isMouseButtonDown, { 0, 0, false }
    local own, had = false, nil
    for k, v in pairs(win) do if k == "isMouseOver" then own, had = true, v end end
    getMouseX = function() return at[1] end
    getMouseY = function() return at[2] end
    isMouseButtonDown = function(b) return (b == nil or b == 0) and at[3] or false end
    win.isMouseOver = function() return over end
    local ok, e = pcall(function()
        for _, q in ipairs(points) do
            at[1], at[2], at[3] = q[1], q[2], q[3]
            card:_pointer()
        end
    end)
    if own then win.isMouseOver = had else win.isMouseOver = nil end
    getMouseX, getMouseY, isMouseButtonDown = gx, gy, gb
    return ok, e
end
function H.tap(card, x, y, over) return H.poll(card, { { x, y, false }, { x, y, true }, { x, y, false } }, over) end
function H.verbAt(card, id)
    for i, v in ipairs((card and card._lastHeaderVerbs) or {}) do
        local r = card._backBarRects and card._backBarRects.verbs and card._backBarRects.verbs[i]
        if v.id == id and r then return math.floor(card:getAbsoluteX() + r.x + r.w / 2), math.floor(card:getAbsoluteY() + r.y + r.h / 2) end
    end
    return nil
end
function H.careAt(card, key)
    for i, d in ipairs((card and card._verbDefs) or {}) do
        local r = card.verbRects and card.verbRects[i]
        if d.key == key and r then return H.mid(r) end
    end
    return nil
end
function H.factRow(panel, label)
    for _, g in ipairs((panel and panel.groups) or {}) do
        for _, r in ipairs(g.rows or {}) do if r.label == label then return r end end
    end
    return nil
end
-- the game's list of what is on screen
function H.inUi(el)
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do if el and ui:get(i) == el.javaObject then return true end end
    return false
end
function H.overWin(x, y)   -- what stands over the Character window at a point
    local out, ui, w = {}, UIManager.getUI(), RT.cw()
    for i = ui:size() - 1, 0, -1 do
        local el = ui:get(i)
        if w and el == w.javaObject then break end
        if el:isVisible() then
            local ex, ey = x - el:getX(), y - el:getY()
            if ex >= 0 and ey >= 0 and ex < el:getWidth() and ey < el:getHeight() then
                local t = el:getTable()
                out[#out + 1] = tostring(t and t.Type)
            end
        end
    end
    return (#out > 0) and table.concat(out, " ") or "nothing"
end
-- the World window's list and things placed beside him
function H.inList(inv)
    local w = RT.ww()
    for _, c in ipairs((w and w._containers) or {}) do if c.inventory == inv then return c end end
    return nil
end
function H.charHas(inv)
    local w = RT.cw()
    for _, c in ipairs((w and w._containers) or {}) do if c.inventory == inv then return true end end
    return false
end
function H.freeSq(offsets)
    for _, o in ipairs(offsets) do
        local sq = getCell():getGridSquare(math.floor(S.p:getX()) + o[1], math.floor(S.p:getY()) + o[2], math.floor(S.p:getZ()))
        if sq and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then return sq end
    end
    return nil
end
function H.placed(obj) S.built[#S.built + 1] = obj; S.all[#S.all + 1] = obj end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
    end
end
function H.takeBuilt()
    for _, o in ipairs(S.built) do H.removeObj(o) end
    S.built = {}
end
function H.tileObject(sq, sprites)
    for _, name in ipairs(sprites) do
        if sq and getSprite(name) then
            local o = IsoObject.new(sq, name, nil, false)
            sq:AddTileObject(o)
            pcall(function() o:createContainersFromSpriteProperties() end)
            if o:getContainer() then return o end
            pcall(function() sq:transmitRemoveItemFromSquare(o) end)
        end
    end
    return nil
end
-- an entity built with the game's build code and the build cheat (as rt_cards.lua builds)
function H.findInfo(full)
    local infos = SpriteConfigManager.GetObjectInfoList()
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent and tostring(parent:getScriptObjectFullType()) == full then return info end
    end
    return nil
end
function H.snapshot(cx, cy, r)
    local set = {}
    for y = cy - r, cy + r do
        for x = cx - r, cx + r do
            local sq = getCell():getGridSquare(x, y, math.floor(S.p:getZ()))
            if sq then
                local objs = sq:getObjects()
                for i = 0, objs:size() - 1 do set[objs:get(i)] = true end
            end
        end
    end
    return set
end
function H.build(full, offsets)
    local info = H.findInfo(full)
    if not info then return nil end
    local px, py, pz = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for _, o in ipairs(offsets) do
        local x, y = px + o[1], py + o[2]
        local before, was = H.snapshot(x, y, 2), S.p:isBuildCheat()
        S.p:setBuildCheat(true)
        local okB = pcall(function()
            local b = ISBuildIsoEntity:new(S.p, info, 1, ISInventoryPaneContextMenu.getContainers(S.p))
            b.buildCheat = true
            b.player = S.pn
            local sq = getCell():getGridSquare(x, y, pz)
            b.sq = sq
            if b:isValid(sq) then b:create(x, y, pz, false, nil) end
        end)
        S.p:setBuildCheat(was)
        if okB then
            local new = {}
            for obj in pairs(H.snapshot(x, y, 2)) do
                if not before[obj] then new[#new + 1] = obj; H.placed(obj) end
            end
            if #new > 0 then return new end
        end
    end
    return nil
end
-- ZeD's settings
function H.opt(name)
    local o, v = Z.Settings and Z.Settings[name], nil
    if o and o.getValue then pcall(function() v = o:getValue() end) end
    return v
end
function H.setOpt(name, v)
    local o = Z.Settings and Z.Settings[name]
    if o and o.setValue and v ~= nil then pcall(function() o:setValue(v) end) end
end
-- the belt
function H.hud() return Z.Belt and Z.Belt._huds and Z.Belt._huds[S.pn] end
function H.box(kind, which)
    local hud = H.hud()
    for i, b in ipairs((hud and hud._boxes) or {}) do
        if b.kind == kind and (which == nil or b.which == which or b.i == which) then return b, i end
    end
    return nil
end
function H.slotBox()
    local b, i = H.box("slot", S.si)
    if b and b.s and b.s.item == S.rifle then return b, i end
    return nil
end
function H.pressBox(b)
    local hud = H.hud()
    local x, y = H.mid(b)
    local took = hud:onMouseDown(x, y)
    hud:onMouseUp(x, y)
    return took
end
function H.wearBack()
    local wi = S.p:getWornItems()
    for _, e in ipairs(S.worn) do if e.it and not wi:contains(e.it) then S.p:setWornItem(e.loc, e.it) end end
end
function H.watchesOff()
    local off, wi = {}, S.p:getWornItems()
    for i = 0, wi:size() - 1 do
        local it = wi:get(i):getItem()
        if it and instanceof(it, "AlarmClockClothing") then off[#off + 1] = it end
    end
    for _, it in ipairs(off) do S.p:removeWornItem(it) end
end
function H.farReach(inv)   -- what put back says from 15 tiles off
    local x = S.p:getX()
    S.p:setX(x + 15)
    local ok, r = pcall(Z.PutBack.inReach, S.p, inv)
    S.p:setX(x)
    return ok and r
end
-- a condition: a filled row of the Equip list where a press reaches it, off the column lines: S.ex, S.ey
function H.seekEquip(pred)
    local w = RT.cw()
    local rc = w and w._equipRowClip
    if not (w and w._activeTab == "equip" and rc and rc.y0 and rc.y1) then return false end
    local z = nil
    for _, q in ipairs(w._equipSlotZones or {}) do if q.item and pred(q) then z = q end end
    if not z then return false end
    local y = z.y + math.floor(z.h / 2)
    if y < rc.y0 + 2 or y > rc.y1 - 2 then
        local now = getTimestampMs()
        if (not S.scT or now - S.scT > 250) and w._equipScroll and w._equipScroll.setScrollPos then
            S.scT = now
            S.scP = (S.scP or -0.1) + 0.1
            if S.scP > 1.001 then S.scP = 0 end
            w._equipScroll:setScrollPos(S.scP)
        end
        return false
    end
    for _, f in ipairs({ 0.4, 0.3, 0.55, 0.2, 0.7 }) do
        local x, clear = z.x + math.floor(z.w * f), true
        for _, dz in ipairs(w._equipDivZones or {}) do
            if x >= dz.x and x < dz.x + dz.w and y >= dz.y and y < dz.y + dz.h then clear = false end
        end
        if clear then S.ex, S.ey = x, y; return true end
    end
    return false
end
-- the car
function H.dash() return Z.Dashboard and Z.Dashboard.getInstance and Z.Dashboard.getInstance(S.pn) end
function H.hit(id)
    local d = H.dash()
    for _, h in ipairs((d and d._hit) or {}) do if h.id == id then return h end end
    return nil
end
function H.heater()
    local part = S.v and S.v:getPartById("Heater")
    return part and part:getModData() or {}
end
function H.heat(on, temp) sendClientCommand(S.p, "vehicle", "toggleHeater", { on = on, temp = temp }) end
function H.seatWin()
    local St = Z.Seats
    local a, b = St and St.get and St.get(S.pn), St and St.getPopout and St.getPopout(S.pn)
    if b and b:isReallyVisible() then return b end
    if a and a:isReallyVisible() then return a end
    return nil
end
function H.carThere(v)
    local it = getCell():getVehicles():iterator()
    while it:hasNext() do if it:next() == v then return true end end
    return false
end
function H.goHome()
    if not S.home or S.p:getVehicle() then return end
    S.p:setX(S.home[1]); S.p:setY(S.home[2]); S.p:setZ(S.home[3])
    S.p:setLastX(S.home[1]); S.p:setLastY(S.home[2]); S.p:setLastZ(S.home[3])
end

-- ===================================================================== set-up
Q.step(5, function() H.speed(1); H.clear(); if ZEDQA_HOME then ZEDQA_HOME("fx_cards") end end)
Q.step(30, function()
    S.home = { S.p:getX(), S.p:getY(), S.p:getZ() }
    S.pairWas = RT.isOpen()
    RT.pairOpen()
end)
Q.step(60, function()
    S.snap = ZEDQA_LAYOUT_SNAP()
    ZEDQA_LAYOUT_DEFAULT("fx_cards")
    S.hand = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    S.handKept = true
    H.hands(nil, nil)
    local wi = S.p:getWornItems()
    for i = 0, wi:size() - 1 do
        local x = wi:get(i)
        S.worn[#S.worn + 1] = { it = x:getItem(), loc = x:getLocation() }
    end
    -- the Full look (every device as its own face), the watch on the belt, the ammo tab on
    for k, v in pairs({ lookStyleOption = 1, watchPlaceOption = 1, ammoBoxOption = 2 }) do
        S.optWas[k] = H.opt(k)
        H.setOpt(k, v)
    end
end)
Q.step(60, function()
    RT.worldTab("loot"); RT.charTab("loot"); H.shut()
    local c = H.content()
    if c and c._inventory ~= S.p:getInventory() then ZeD_CharacterWindow.showBagAlone(S.pn, S.p:getInventory()) end
    S.scrollWas = c and c._scroll and c._scroll.scrollPos
    Q.check(RT.cw() ~= nil and RT.ww() ~= nil and c ~= nil, "set-up: both windows are open")
end)

-- ===================================================================== A: words and counts, no window needed
-- before: food that never goes off wore the green Fresh tag too
Q.step(5, function()
    local word = (string.gsub(getText("Tooltip_food_Fresh"), "%s*:%s*$", ""))
    local function tags(ft)
        local it, out = instanceItem(ft), {}
        local f = it and Z.LootCard.facts(it, S.p) or nil
        for _, t in ipairs((f and f.tags) or {}) do out[#out + 1] = tostring(t[1]) end
        return f ~= nil, out
    end
    local okC, crisps = tags("Base.Crisps")
    local okA, apple = tags("Base.Apple")
    Q.check(okC and okA and not H.has(crisps, word) and H.has(apple, word), "c30-B2 the loot card says Fresh for an apple and not for crisps",
        "crisps: " .. table.concat(crisps, ", ") .. "; apple: " .. table.concat(apple, ", "))
end)
-- before: -0.15 was cut down to -16, and a full spool read 19/19
Q.step(1, function()
    local function values(it)
        local out = {}
        for _, f in ipairs((it and (Z.itemFacts(it))) or {}) do out[#out + 1] = tostring(f.value) end
        return out
    end
    local crisps, thread = instanceItem("Base.Crisps"), instanceItem("Base.Thread")
    local v, tv = values(crisps), values(thread)
    local max = thread and thread:getMaxUses() or 0
    local want = string.format("%d/%d", max, max)
    Q.check(H.has(v, "-15") and H.has(v, "-5") and not H.has(v, "-16"), "c10-B5 the recipe preview's figures for crisps are the game's", table.concat(v, ", "))
    Q.check(max > 0 and H.has(tv, want), "c10-B5 a full spool of thread shows all its uses", table.concat(tv, ", ") .. " (want " .. want .. ")")
end)
-- open: Uses and a fabric's name are still written in English in every language; the words' lookup stood in for this step
Q.step(1, function()
    local a, b = instanceItem("Base.Thread"), instanceItem("Base.Tshirt_DefaultTEXTURE")
    if not (a and b) then Q.check(false, "cards-4 set-up: thread and a T-shirt"); return end
    local trWas, textWas = Z.tr, getText
    local stub = function(k) return "<" .. tostring(k) .. ">" end
    Z.tr, getText = stub, stub
    local ok, la, lb = pcall(function() return (Z.itemFacts(a)), (Z.itemFacts(b)) end)
    Z.tr, getText = trWas, textWas
    local raw, n = {}, 0
    for _, l in ipairs({ ok and la or {}, ok and lb or {} }) do
        for _, f in ipairs(l) do
            n = n + 1
            if f.label == "Uses" then raw[#raw + 1] = "Uses" end
            if f.value == "Cotton" then raw[#raw + 1] = "Cotton" end
        end
    end
    Q.check(ok and n >= 2 and #raw == 0, "cards-4 the recipe preview says Uses and the fabric in the player's language", n .. " rows, still in English: " .. table.concat(raw, ", "))
end)
-- before: a second copy of a book read to the end showed 0 pages in the title bar's pin (cards-3, open: the loot card still does)
Q.step(2, function()
    local ft = "Base.BookCarpentry1"
    local was, book = S.p:getAlreadyReadPages(ft), RT.give(ft)
    local n = book and book:getNumberOfPages() or 0
    if n <= 0 then Q.check(false, "c37-B4 set-up: a book with pages"); return end
    local list, kept = Z.Pins.list(S.p), {}
    for i, e in ipairs(list) do kept[i] = e end
    for i = #list, 1, -1 do table.remove(list, i) end
    S.p:setAlreadyReadPages(ft, n)
    local got, want, val = nil, nil, nil
    local ok, e = pcall(function()
        local name = book:getDisplayName()
        Z.Pins.toggle(S.p, "book", book:getID(), name)
        local st = Z.Pins.stats(S.p)
        got = st[1] and st[1].text
        want = Z.tr("UI_ZeD_Pin_Of", (Z.Pins.shortName(name)), n, n)
        for _, r in ipairs(Z.LootCard.facts(book, S.p).rows) do if r[1] == Z.tr("UI_ZeD_Loot_Pages") then val = r[2] end end
    end)
    for i = #list, 1, -1 do table.remove(list, i) end
    for i, x in ipairs(kept) do list[i] = x end
    S.p:setAlreadyReadPages(ft, was)
    Q.check(ok and got ~= nil and got == want, "c37-B4 a pinned second copy shows the pages he has read", tostring(got) .. " (want " .. tostring(want) .. ")" .. (ok and "" or tostring(e)))
    local wantV = string.format("%d / %d", n, n)
    Q.check(val == wantV, "cards-3 the loot card of a second copy shows the pages he has read", tostring(val) .. " (want " .. wantV .. ")")
end)
-- before: a mod action's words were made again on every frame (20 of 20)
Q.step(1, function()
    local AB = Z.ActionBar
    if not (AB and AB.label and AB.autoLabel) then Q.check(false, "c21-S1 set-up: the action bar's words are there"); return end
    local a = setmetatable({ Type = "TakeQaAction" }, {})
    local real, n, same, first = AB.autoLabel, 0, true, nil
    AB.autoLabel = function(...) n = n + 1; return real(...) end
    local ok = pcall(function()
        for _ = 1, 20 do
            local w = AB.label(a)
            first = first or w
            if w ~= first then same = false end
        end
    end)
    AB.autoLabel = real
    if AB._auto then AB._auto["TakeQaAction"] = nil end
    Q.check(ok and first ~= nil and same and n <= 1, "c21-S1 a mod action's words are made once, not on every frame", "made " .. n .. " times in 20: " .. tostring(first))
end)
-- before: an unread error among a mod's own notes lit the belt's lamp as a note
Q.step(1, function()
    local M = Z.Messages
    local was = M.sources
    M.sources = { ["Some mod"] = { kind = "mods", items = { { k = "err", read = false } } } }
    local ok, tone = pcall(Z.Belt.lampTone)
    M.sources = was
    Q.check(ok and tone == "others", "c36-B2 an unread error beside a mod's notes lights the lamp as an error", tostring(tone))
end)
-- before: a new error went to the last row whatever it was, or made a row of its own each time; the game's error list stood in for this step
Q.step(1, function()
    local M = Z.Messages
    local cWas, eWas, sWas, qWas = getLuaDebuggerErrorCount, getLuaDebuggerErrors, M.sources, M.qaLog
    M.qaLog = nil
    M.readErrors()
    local n0 = cWas()
    local text = "java.lang.RuntimeException: attempted index: x of non-table: null\nLua((MOD:QA press)).fn(QaPress.lua:12)"
    local count, size, one, two = n0, 0, nil, nil
    getLuaDebuggerErrorCount = function() return count end
    getLuaDebuggerErrors = function() return { size = function() return size end, get = function() return text end } end
    local ok = pcall(function()
        M.sources = { ["QA press"] = { name = "QA press", kind = "err", at = 1, items = {
            { k = "ask", text = "q", read = true }, { k = "err", count = 1, firsts = {}, texts = { "t" }, read = true } } } }
        count, size = n0 + 1, 1
        M.readErrors()
        one = M.sources["QA press"]
        M.sources = { ["QA press"] = { name = "QA press", kind = "mods", at = 1, items = { { k = "note", text = "hi", read = true } } } }
        count, size = n0 + 3, 2
        M.readErrors()
        two = M.sources["QA press"]
    end)
    getLuaDebuggerErrorCount, getLuaDebuggerErrors, M.sources = cWas, eWas, sWas
    M.readErrors()
    M.qaLog = qWas
    for i = #(M.toasts or {}), 1, -1 do if M.toasts[i] and M.toasts[i].source == "QA press" then table.remove(M.toasts, i) end end
    local a = one and one.items or {}
    Q.check(ok and #a == 2 and a[2] ~= nil and a[2].k == "err" and a[2].count == 2, "c36-B2 a new error is counted on the source's error row, under its question", #a .. " rows, count " .. tostring(a[2] and a[2].count))
    local errs, cnt = 0, nil
    for _, it in ipairs(two and two.items or {}) do if it.k == "err" then errs = errs + 1; cnt = it.count end end
    Q.check(ok and errs == 1 and cnt == 2, "c36-B2 two errors of a mod with notes make one error row", errs .. " error rows, count " .. tostring(cnt))
end)

-- ===================================================================== B: the item card
-- before: a lighter's card had no line for what is left in it
Q.step(2, function() S.lighter = RT.give("Base.Lighter") end)
H.open("lighter", "c10-B1")
Q.step(1, function()
    if not S.cardOk then return end
    local r = H.factRow(H.card()._model.facts, getText("IGUI_invpanel_Remaining"))
    local want = string.format("%d%%", math.floor(S.lighter:getCurrentUsesFloat() * 100 + 0.5))
    Q.check(r ~= nil and r.value == want, "c10-B1 a lighter's card says how much is left", tostring(r and r.value) .. " (want " .. want .. ")")
end)
-- open: a recipe learned in the half second after the Craft tab looked through the recipes stays Unknown on an open card
Q.step(2, function()
    S.mkAll = S.p:isKnowAllRecipes()
    if S.mkAll then S.p:setKnowAllRecipes(false) end
    local r = ScriptManager.instance:getCraftRecipe("GetWireBack")   -- (a broken fishing net back into wire; no skill needed)
    if r and S.p:isRecipeActuallyKnown(r) then S.mkHad = r:getName(); S.p:getKnownRecipes():remove(S.mkHad) end
    if r and not S.p:isRecipeActuallyKnown(r) then S.mk, S.net = Z.RecipeIndex.rec(r, "craft"), RT.give("Base.BrokenFishingNet") end
    if not S.mk then Q.check(false, "cards-1 set-up: a recipe he has not learned") end
end)
H.open("net", "cards-1", "mk")
function H.makes()   -- the recipe's row under Used to make
    local c = H.card()
    for _, r in ipairs((c and c._makesCache and c._makesCache.rows) or {}) do
        if r.rec.name == S.mk.name then return r.known and "known" or "unknown" end
    end
    return "not listed"
end
function H.unlearn()
    if S.mkTold and not S.mkHad then S.p:getKnownRecipes():remove(S.mk.name) end
    if S.mkHad and not S.mkTold then S.p:learnRecipe(S.mkHad) end
    if S.mkAll then S.p:setKnowAllRecipes(true) end
    if S.mkTold or S.mkHad then Z.RecipeIndex.forget() end
    S.mkTold, S.mkHad, S.mkAll = nil, nil, nil
end
Q.waitFor(2, 240, function() local c = H.card(); return not S.cardOk or (c ~= nil and c._makesCache ~= nil and c._makesCache.ft == S.net:getFullType()) end, function(ok)
    if not S.cardOk then return end
    if not ok then Q.check(false, "cards-1 set-up: the card looks up what the thing is used for"); return end
    local RI = Z.RecipeIndex
    RI.forget()
    RI.visible(S.p, S.mk)                            -- (what the Craft tab asks of every recipe)
    RI.forCard(S.p, S.net:getScriptItem())           -- (and the card)
    S.mkWas = H.makes()
    S.p:learnRecipe(S.mk.name)
    S.mkTold = true
    H.card()._makesCache.at = 0                      -- (the card's own look, once a second, falls on this frame)
end)
Q.waitFor(5, 200, function() return not S.mkTold or H.makes() == "known" end, function()
    if S.mkTold then
        local word = H.makes()
        Q.check(word == "known", "cards-1 a recipe he just learned turns to Known on the open card of the thing it needs", S.mk.name .. ": " .. tostring(S.mkWas) .. " before, " .. word .. " after")
    end
    H.unlearn()
end)
-- before: the first click on the Defense heading left it open, and the next garment never knew it had been folded
Q.step(2, function()
    local md = S.p:getModData()
    S.foldWas, S.foldKept = md.ZeD_fold_facts_defense, true
    md.ZeD_fold_facts_defense = nil
    S.cap = RT.give("Base.Hat_BaseballCap")
end)
H.open("cap", "c10-B4")
Q.step(1, function()
    if not S.cardOk then return end
    local c, z = H.card(), nil
    for _, r in ipairs(c._foldHitRects or {}) do if r.key == "facts_defense" then z = r end end
    local top, bot = c:getAbsoluteY() + (c._headH or 0), c:getAbsoluteY() + c:getHeight() - (c._verbStripResvH or 0)
    if not (z and z.y + z.h / 2 > top and z.y + z.h / 2 < bot) then Q.check(false, "c10-B4 set-up: the cap's card shows its Defense heading", tostring(z and z.y) .. " in " .. tostring(top) .. " to " .. tostring(bot)); return end
    local x, y = H.mid(z)
    H.tap(c, x, y, true)
    local st, kept = c._foldStates and c._foldStates.facts_defense, S.p:getModData().ZeD_fold_facts_defense
    S.foldOk = Q.check(st == false and kept == false, "c10-B4 the first click on the Defense heading folds it", "state " .. tostring(st) .. ", kept " .. tostring(kept))
end)
Q.step(2, function() H.clear(); S.bat = RT.give("Base.BaseballBat") end)
H.open("bat", "c10-B3")
Q.step(1, function()
    if not S.cardOk then return end
    local c = H.card()
    local x, y = H.verbAt(c, "EQUIP")
    if not x then Q.check(false, "c10-B3 set-up: the bat's card has its Equip button"); return end
    S.batOk, S.bx, S.by = true, x, y
    -- guards: a plain press still works
    H.tap(c, x, y, true)
    local n = H.count("ISEquipWeaponAction")
    H.clear()
    Q.check(n == 1, "c10-B3 a press and release on the card's Equip runs it once", n .. " queued")
    -- before: a button pressed beside the card and let go on it ran what stood there
    local ox, oy = math.floor(c:getAbsoluteX()) - 10, math.floor(c:getAbsoluteY()) + 10
    H.poll(c, { { ox, oy, false }, { ox, oy, true }, { x, y, true }, { x, y, false } }, true)
    n = H.count("ISEquipWeaponAction")
    H.clear()
    Q.check(n == 0, "c10-B3 a press that began beside the card does nothing on it", n .. " queued")
    RT.cw():bringToTop()
end)
-- (the game lifts a window at its next look at the list: a panel made in the same breath would come to lie under it)
Q.step(6, function()
    if not S.batOk then return end
    local p = ISPanel:new(S.bx - 40, S.by - 20, 80, 40)
    p:initialise()
    p:addToUIManager()
    S.cover = p
end)
-- before: the press went through a window that lay over the card
Q.waitFor(3, 120, function() return not S.batOk or H.inUi(S.cover) end, function(ok)
    if not S.batOk then return end
    local above = H.overWin(S.bx, S.by)
    H.tap(H.card(), S.bx, S.by, false)
    local n = H.count("ISEquipWeaponAction")
    H.clear()
    Q.check(ok and n == 0, "c10-B3 a panel over the card's button keeps the press from it", n .. " queued; over the window: " .. above)
    S.cover:removeFromUIManager()
    S.cover = nil
    local l = ISPanel:new(0, 0, RT.core:getScreenWidth(), RT.core:getScreenHeight())
    l:initialise()
    l.background = false
    l:addToUIManager()
    l.javaObject:setConsumeMouseEvents(false)
    l:setAlwaysOnTop(true)
    S.layer = l
end)
-- guards (to_see 27 and 48): a see-through layer over the whole screen, as the first tour's, must not make the card dead
Q.waitFor(3, 120, function() return not S.batOk or (H.inUi(S.layer) and not H.inUi(S.cover)) end, function(ok)
    if not S.batOk then return end
    H.tap(H.card(), S.bx, S.by, false)
    local n = H.count("ISEquipWeaponAction")
    H.clear()
    Q.check(ok and n == 1, "c10-B3 under a see-through layer over the whole screen the card's Equip still works", n .. " queued; over the window: " .. H.overWin(S.bx, S.by))
    S.layer:removeFromUIManager()
    S.layer = nil
end)
-- open: while the game is paused the card's buttons still act under the cover that says look only
Q.step(2, function() if S.batOk then H.speed(0) end end)
Q.waitFor(5, 240, function() return not S.batOk or (Z.PausedLook ~= nil and Z.PausedLook.on() == true) end, function(ok)
    if not S.batOk then return end
    if not ok then Q.check(false, "cards-5 set-up: the game is paused"); return end
    H.tap(H.card(), S.bx, S.by, true)
    local n = H.count("ISEquipWeaponAction")
    H.clear()
    Q.check(n == 0, "cards-5 while the game is paused the card's Equip does nothing", n .. " queued")
end)
Q.step(5, function() H.speed(1) end)
Q.waitFor(5, 240, function() return getGameSpeed() > 0 end, function() end)
-- the wash: a dirty shirt in a bag in his hand, water beside him
Q.step(5, function()
    H.clear(); H.hands(nil, nil)
    S.bag, S.shirt = RT.give("Base.Bag_Schoolbag"), RT.give("Base.Tshirt_DefaultTEXTURE")
    if not (S.bag and S.shirt) then Q.check(false, "c10-B2 set-up: a bag and a shirt"); return end
    S.shirt:setDirtiness(2)
    S.p:getInventory():Remove(S.shirt)
    S.bag:getInventory():AddItem(S.shirt)
    S.p:setSecondaryHandItem(S.bag)
    local spots, water = {}, false
    for _, o in ipairs(S.RING1) do spots[#spots + 1] = o end
    for _, o in ipairs(S.NEAR) do spots[#spots + 1] = o end
    for _, o in ipairs(H.build("Base.RainCollector", spots) or {}) do
        local m = o
        pcall(function() m = o:getMasterObject() or o end)
        if not water then
            pcall(function()
                local fc = m:getFluidContainer()
                if fc then fc:addFluid(Fluid.Water, fc:getCapacity()) end
                if m:hasWater() and m:getFluidAmount() > 0 then water = true end
            end)
        end
    end
    S.wash = water
    if not water then Q.check(false, "c10-B2 set-up: a rain collector with water beside him") end
    RT.cw()._containersDirty = true
end)
Q.waitFor(2, 300, function() return not S.wash or H.charHas(S.bag:getInventory()) end, function()
    if S.wash then ZeD_CharacterWindow.showBagAlone(S.pn, S.bag:getInventory()) end
end)
Q.waitFor(5, 300, function() local c = H.content(); return not S.wash or (c ~= nil and c._inventory == S.bag:getInventory()) end, function(ok)
    if S.wash and not ok then S.wash = nil; Q.check(false, "c10-B2 set-up: the bag alone is on show") end
end)
Q.waitMs(300)
H.open("shirt", "c10-B2", "wash")
Q.waitFor(5, 300, function() return not S.cardOk or H.careAt(H.card(), "wash") ~= nil end, function(ok)
    if not S.cardOk then return end
    if S.foldOk then
        local st = H.card()._foldStates and H.card()._foldStates.facts_defense
        Q.check(st == false, "c10-B4 the next garment's Defense heading stays as he left it", "state " .. tostring(st))
    end
    if not ok then Q.check(false, "c10-B2 set-up: the dirty shirt's card offers Wash"); return end
    -- before: only the wash was queued, and the game drops a wash of a thing that is in a bag
    local x, y = H.careAt(H.card(), "wash")
    H.tap(H.card(), x, y, true)
    local tr, wa = nil, nil
    for i, a in ipairs(H.queue()) do
        if tostring(a.Type) == "ISInventoryTransferAction" then tr = tr or i end
        if tostring(a.Type) == "ISWashClothing" then wa = wa or i end
    end
    S.washing = wa ~= nil
    Q.check(tr ~= nil and wa ~= nil and tr < wa, "c10-B2 Wash on a shirt in a bag takes it out, then washes it", H.types())
end)
Q.waitFor(5, 1500, function() return not S.washing or H.idle() end, function(ok)
    if not S.washing then return end
    -- (Put things back is on in these runs: the shirt goes back into its bag after the wash)
    local home = S.shirt:getContainer()
    Q.check(ok and S.shirt:getDirtiness() == 0 and (home == S.p:getInventory() or home == S.bag:getInventory()), "c10-B2 the shirt from the bag comes out clean",
        "dirt " .. tostring(S.shirt:getDirtiness()) .. ", in the main inventory " .. tostring(home == S.p:getInventory()) .. ", in its bag " .. tostring(home == S.bag:getInventory()) .. ", queue " .. H.types())
end)
Q.step(5, function()
    H.clear()
    ZeD_CharacterWindow.showBagAlone(S.pn, S.p:getInventory())
    H.hands(nil, nil)
    H.shut()
    H.takeBuilt()
    if RT.cw() then RT.cw()._containersDirty = true end
end)

-- ===================================================================== C: the belt, the Equip and Identity tabs
Q.step(10, function()
    H.clear(); H.hands(nil, nil); H.shut()
    local hb = Z.Belt.hotbar(S.pn)
    S.hb = hb
    for i, sl in pairs((hb and hb.availableSlot) or {}) do if sl.slotType == "Back" then S.si = i end end
    S.rifle = RT.give("Base.HuntingRifle")
    local sl = S.si and hb.availableSlot[S.si]
    local model = sl and S.rifle and sl.def and sl.def.attachments and sl.def.attachments[S.rifle:getAttachmentType()]
    if not model then S.si = nil; Q.check(false, "c22-B1 set-up: the belt has a Back slot that takes a rifle"); return end
    S.sl, S.backWas = sl, hb.attachedItems[S.si]
    if S.backWas then S.backSpot = S.backWas:getAttachedToModel(); hb:removeItem(S.backWas, false) end
    hb:attachItem(S.rifle, model, S.si, sl.def, false)
end)
Q.waitFor(5, 240, function() return S.si == nil or H.slotBox() ~= nil end, function()
    if not S.si then return end
    local b, i = H.slotBox()
    S.beltOk = b ~= nil
    if not b then Q.check(false, "c22-B1 set-up: the rifle hangs on the belt"); return end
    H.hud()._gp = { idx = i, inList = false, row = 1, list = {} }
    S.idx0 = i
end)
Q.step(6, function() if S.beltOk then H.hud():onJoypadDown(Joypad.AButton, nil) end end)
Q.waitFor(5, 900, function() return not S.beltOk or (H.idle() and S.p:getPrimaryHandItem() == S.rifle) end, function(ok)
    if S.beltOk and not ok then
        S.beltOk = false
        Q.check(false, "c22-B1 set-up: A on the slot draws the rifle", H.types() .. ", main hand " .. H.nm(S.p:getPrimaryHandItem()))
    end
end)
-- before: the controller's place was a number, the ammo tab came in at it, and the next A put the off hand's item away
Q.step(15, function()
    if not S.beltOk then return end
    local hud = H.hud()
    local g = hud._gp
    local b = g and hud._boxes[g.idx]
    Q.check(H.box("ammo") ~= nil and b ~= nil and b.kind == "slot" and b.i == S.si, "c22-B1 the controller stays on the rifle's slot when the ammo tab comes in",
        "box " .. tostring(S.idx0) .. " then " .. tostring(g and g.idx) .. ", " .. tostring(b and b.kind) .. " " .. tostring(b and b.i) .. ", ammo tab " .. tostring(H.box("ammo") ~= nil))
    hud._gp = nil
end)
Q.step(2, function()
    local w = RT.cw()
    S.viewWas, S.expWas = Z.EquipDoll.view(), w._equipListExpanded
    Z.EquipDoll.setView("list")
    w._equipSelected = nil
    w._equipListExpanded = true
    RT.charTab("equip")
    S.scT, S.scP = nil, nil
end)
Q.waitFor(20, 500, function() return not S.beltOk or H.seekEquip(function(z) return z.type == "PRI" and z.item == S.rifle end) end, function(ok)
    if not S.beltOk then return end
    if not ok then Q.check(false, "c06-B2 set-up: the rifle has its Main hand row on the Equip tab"); return end
    local d = RT.cw()._drawerPanel
    for _ = 1, 2 do d.onMouseDown(d, S.ex, S.ey); d.onMouseUp(d, S.ex, S.ey) end
    S.dblOk = true
end)
Q.waitFor(5, 600, function() return not S.dblOk or H.idle() end, function() end)
Q.step(10, function()
    if S.dblOk then   -- before: it came off its belt slot and stayed in the hand
        local inHand = S.p:getPrimaryHandItem() == S.rifle or S.p:getSecondaryHandItem() == S.rifle
        Q.check(not inHand and S.hb.attachedItems[S.si] == S.rifle, "c06-B2 a double-click on the Main hand row hangs the rifle back on its slot",
            "in hand " .. tostring(inHand) .. ", slot " .. H.nm(S.hb.attachedItems[S.si]))
    end
    if S.si and S.rifle and S.hb then S.hb:removeItem(S.rifle, false) end
    H.hands(nil, nil)
    if S.si and S.backWas then S.hb:attachItem(S.backWas, S.backSpot, S.si, S.sl.def, false); S.backWas = nil end
    if not S.cap then S.cap = RT.give("Base.Hat_BaseballCap") end
    if not (S.cap and ItemBodyLocation and ItemBodyLocation.LEGS5) then Q.check(false, "c06-B1 set-up: a cap and a place without a row"); return end
    S.p:setWornItem(ItemBodyLocation.LEGS5, S.cap)
    RT.cw()._equipCache = nil
    S.legs = true
end)
-- before: a thing worn on a place the tab has no row for was not on the list, nor on the doll
Q.waitFor(10, 300, function()
    if not S.legs then return true end
    local w = RT.cw()
    for _, z in ipairs((w and w._equipSlotZones) or {}) do if z.item == S.cap then return true end end
    return false
end, function(ok)
    if not S.legs then return end
    Q.check(ok, "c06-B1 a thing worn on a place without a row of its own is on the Equip list", #((RT.cw() and RT.cw()._equipSlotZones) or {}) .. " rows")
    Z.EquipDoll.setView("doll")
end)
Q.waitFor(10, 300, function()
    if not S.legs then return true end
    local w = RT.cw()
    local d = w and w._equipDollData
    local sl = d and d.slots and d.slots.torso
    for _, it in ipairs((sl and sl.items) or {}) do if it == S.cap or (type(it) == "table" and it.item == S.cap) then return true end end
    return false
end, function(ok)
    if S.legs then
        Q.check(ok, "c06-B1 a thing worn on a place without a row of its own is on the Equip doll")
        S.p:removeWornItem(S.cap)
        H.wearBack()
        S.legs = nil
    end
    if S.viewWas then Z.EquipDoll.setView(S.viewWas); S.viewWas = nil end
end)
Q.step(5, function() S.torch = RT.give("Base.HandTorch"); H.hands(nil, S.torch) end)
Q.step(15, function()
    local b, s = H.box("hand", "p"), H.box("hand", "s")
    if not (S.torch and b and s and H.hud()._drawn) then Q.check(false, "c22-B1 set-up: the belt shows both hands, a flashlight in the off hand"); return end
    -- before: a click on the empty main hand put the off hand's item away
    H.pressBox(b)
    local q1, held = H.types(), S.p:getSecondaryHandItem() == S.torch
    H.clear()
    Q.check(q1 == "none" and held, "c22-B1 a click on the empty main hand leaves the off hand alone", "queue " .. q1 .. ", off hand kept " .. tostring(held))
    -- guards: a click on the hand that holds something still puts it away
    H.pressBox(s)
    local n = H.count("ISUnequipAction")
    H.clear()
    Q.check(n == 1, "c22-B1 a click on the off hand puts its item away", n .. " queued")
    H.hands(nil, nil)
end)
-- before: a man with body hair read None
Q.step(5, function()
    if S.p:isFemale() then Q.skip("c08-B2 body hair on the Identity tab", "the save's character is a woman"); RT.charTab("loot"); return end
    local v = S.p:getHumanVisual()
    RT.charTab("identity")
    S.hairWas = v:getBodyHairIndex()
    v:setBodyHairIndex(0)
    RT.cw()._identityCache = nil
    S.hairOn = true
end)
Q.waitFor(15, 240, function() local w = RT.cw(); local c = w and w._identityCache; return not S.hairOn or (c ~= nil and c.bodyHair ~= nil) end, function()
    if not S.hairOn then return end
    local w = RT.cw()
    local c = w and w._identityCache
    Q.check(c ~= nil and c.bodyHair == getText("UI_Yes"), "c08-B2 the Identity tab says Yes for a man with body hair", tostring(c and c.bodyHair))
    S.p:getHumanVisual():setBodyHairIndex(S.hairWas)
    S.hairOn = nil
    RT.cw()._identityCache = nil
    RT.charTab("loot")
end)

-- ===================================================================== D: the World window, put back
Q.step(10, function()
    H.hands(nil, nil)
    RT.worldTab("loot")
    local o = H.tileObject(H.freeSq(S.RING1), { "appliances_refrigeration_01_0", "appliances_refrigeration_01_4" })
    if o then H.placed(o); S.fInv = o:getContainerByType("fridge") or o:getContainer() end
    if RT.ww() then RT.ww()._containersDirty = true end
end)
Q.waitFor(5, 600, function() return S.fInv == nil or H.inList(S.fInv) ~= nil end, function(ok)
    S.fOk = S.fInv ~= nil and ok
    if not S.fOk then Q.check(false, "c43-S2 set-up: a fridge beside him is in the World window's list") end
end)
-- before: each ask read everything round him again (20 of 20)
Q.step(20, function()
    if not S.fOk then return end
    local EC = Z.ExtraContainers
    local real, n, yes = EC.merge, 0, 0
    EC.merge = function(side, ...) if side == "world" then n = n + 1 end; return real(side, ...) end
    local ok = pcall(function() for _ = 1, 20 do if ZeD_WorldWindow.inReach(S.fInv, S.pn) then yes = yes + 1 end end end)
    EC.merge = real
    Q.check(ok and yes == 20 and n <= 1, "c43-S2 asked 20 times whether a fridge is in reach, the World window reads round him once at most", yes .. " times yes, " .. n .. " reads")
    -- before: put back had no such test and he walked off to a far crate
    local has = Z.PutBack ~= nil and type(Z.PutBack.inReach) == "function"
    local near = has and Z.PutBack.inReach(S.p, S.fInv) or false
    local far = has and H.farReach(S.fInv)
    Q.check(has and near == true and far == false, "c38-B3 put back asks whether the fridge is still in reach", "beside it " .. tostring(near) .. ", from 15 tiles off " .. tostring(far))
end)
Q.step(5, function()
    H.takeBuilt()
    local sq = S.p:getCurrentSquare()
    S.gbag = instanceItem("Base.Bag_Schoolbag")
    if not (sq and S.gbag) then S.gbag = nil; return end
    S.gbag:getModData().ZeDQA_spawned = true
    sq:AddWorldInventoryItem(S.gbag, 0.5, 0.5, 0)
    RT.given[#RT.given + 1] = S.gbag
    if RT.ww() then RT.ww()._containersDirty = true end
end)
-- open: a bag that lies on the ground counts as in reach from any distance
Q.waitFor(5, 600, function() return S.gbag == nil or H.inList(S.gbag:getInventory()) ~= nil end, function(ok)
    local has = Z.PutBack ~= nil and type(Z.PutBack.inReach) == "function"
    if not (S.gbag and ok and has) then Q.check(false, "cards-2 set-up: a bag on the ground is in the World window's list"); return end
    local inv = S.gbag:getInventory()
    local near, far = Z.PutBack.inReach(S.p, inv), H.farReach(inv)
    Q.check(near == true and far == false, "cards-2 put back asks whether a bag on the ground is still in reach", "beside it " .. tostring(near) .. ", from 15 tiles off " .. tostring(far))
end)
Q.step(5, function()
    local sq = H.freeSq(S.RING1)
    S.body = sq and createRandomDeadBody(sq, 0) or nil
    if not S.body then Q.check(false, "c43-B2 set-up: a body beside him") end
end)
Q.step(60, function() if S.body and S.body:getContainer() then S.body:getContainer():setExplored(false) end end)
-- before: a body or a car's box opened while he stood still or sat was never filled, so it showed nothing
Q.waitFor(5, 400, function() return not (S.body and S.body:getContainer()) or S.body:getContainer():isExplored() end, function(ok)
    if not S.body then return end
    Q.check(ok and S.body:getContainer() ~= nil, "c43-B2 a body beside him is filled while he stands still", "opened " .. tostring(ok))
    local sq = S.body:getSquare()
    if sq then sq:removeCorpse(S.body, false) end
    S.body = nil
end)
-- before: with a pen and a pencil the map wrote with the pencil
Q.step(5, function() RT.give("Base.Pen"); RT.give("Base.Pencil") end)
Q.waitMs(1300)
Q.step(1, function() RT.pairShut() end)
Q.step(20, function() RT.pairOpen() end)
Q.step(40, function() RT.worldTab("maps") end)
Q.waitFor(10, 300, function() local w = RT.ww(); return w ~= nil and w._activeTab == "maps" and w._mapActiveColor ~= nil end, function()
    local w = RT.ww()
    Q.check(w ~= nil and w._mapActiveColor == 2, "c12-B3 the map writes with the pen when he carries a pen and a pencil", "tab " .. tostring(w and w._activeTab) .. ", color " .. tostring(w and w._mapActiveColor) .. " (pen 2, pencil 1)")
    RT.worldTab("loot")
end)

-- ===================================================================== E: the watch, the two-way radio
Q.step(10, function()
    local md = S.p:getModData()
    S.popWas, S.popKept = H.copy(md.ZeD_WatchPop), true
    H.watchesOff()
    S.dig = RT.give("Base.WristWatch_Left_DigitalBlack")
    if not S.dig then Q.check(false, "c42-B3 set-up: a digital watch"); return end
    S.dig:setHour(6); S.dig:setMinute(30); S.dig:setAlarmSet(true)
    S.p:setWornItem(S.dig:getBodyLocation(), S.dig)
end)
function H.watchIs(it) local w = Z.Watch.getInstance(); return w ~= nil and w._item == it end
Q.waitFor(5, 300, function() return not S.dig or H.watchIs(S.dig) end, function(ok)
    S.digOk = S.dig ~= nil and ok
    if S.dig and not ok then Q.check(false, "c42-B3 set-up: the watch on his wrist is the one on screen") end
    if S.digOk then Z.Watch.togglePop(true) end
end)
function H.alm() local w = Z.Watch.getInstance(); local d = w and w._st and w._st.display; return d and d.almTime end
-- before: an alarm at 6:30 read 6:00
Q.waitFor(5, 240, function() return not S.digOk or H.alm() == "6:30" end, function(ok)
    if not S.digOk then return end
    Q.check(ok, "c42-B3 the full watch shows an alarm's minutes", tostring(H.alm()))
    -- open: the wheel's Alarm slice still says 6:00
    local W, d = Z.DpadWheels and Z.DpadWheels.H and Z.DpadWheels.H.watch, nil
    local okW, list = false, nil
    if W then okW, list = pcall(W, S.p, S.pn) end
    for _, e in ipairs((okW and list) or {}) do if e.icon == "alarm" then d = e.detail end end
    Q.check(d ~= nil and string.find(tostring(d), "6:30", 1, true) ~= nil, "hud1-2 the controller wheel's Alarm slice shows the alarm's minutes", tostring(d))
end)
Q.step(5, function()
    if S.dig then S.dig:setAlarmSet(false); S.p:removeWornItem(S.dig) end
    S.cla = RT.give("Base.WristWatch_Left_ClassicBlack")
    if not S.cla then Q.check(false, "hud1-1 set-up: a watch with hands"); return end
    S.cla:setHour(-1); S.cla:setMinute(-1); S.cla:setAlarmSet(false)   -- (as the game makes it)
    S.p:setWornItem(S.cla:getBodyLocation(), S.cla)
end)
-- open: the alarm key on a watch with hands nobody has set arms an alarm that never rings
Q.waitFor(5, 300, function() return not S.cla or H.watchIs(S.cla) end, function(ok)
    if S.cla then
        if not ok then Q.check(false, "hud1-1 set-up: the watch with hands is the one on screen")
        else
            Z.Watch.act("alarm")
            Q.check(S.cla:isAlarmSet() and S.cla:getHour() >= 0, "hud1-1 the alarm key on a watch with hands sets an alarm with an hour", "set " .. tostring(S.cla:isAlarmSet()) .. ", hour " .. tostring(S.cla:getHour()))
        end
        S.cla:setAlarmSet(false)
        S.p:removeWornItem(S.cla)
    end
    Z.Watch.togglePop(false)
    H.wearBack()
end)
Q.step(5, function()
    S.walkie = RT.give("Base.WalkieTalkie3")
    local d = S.walkie and S.walkie:getDeviceData()
    if not d then Q.check(false, "c18-B2 set-up: a walkie talkie"); return end
    if d:getIsBatteryPowered() then d:setHasBattery(true); d:setPower(0.6) end
    d:setIsTurnedOn(false)
    H.hands(S.walkie, nil)
    S.dev = d
end)
-- before: the name was cut at its period, " Walkie Talkie"
Q.waitFor(5, 400, function() local w = RT.cw(); local r = w and w._radios and w._radios[1]; return S.dev == nil or (r ~= nil and r.radioInstance == S.walkie) end, function(ok)
    if not S.dev then return end
    if not ok then Q.check(false, "c18-B2 set-up: the walkie in his hand is the Radio tab's first set"); return end
    S.radOk = true
    local it = Z.RadioTab.tabItems(RT.cw()._radios)[1]
    local name = tostring(S.dev:getDeviceName())
    Q.check(it ~= nil and it.label == name, "c18-B2 a radio's name with a period in it is shown whole", tostring(it and it.label) .. " (the game: " .. name .. ")")
    RT.charTab("radio")
end)
Q.waitFor(10, 400, function()
    if not S.radOk then return true end
    local w = RT.cw()
    local tw = w and w._radioTw
    if not (tw and tw.dev == S.walkie and w._radioFullZone and w._drawerEffW) then S.rw = nil; return false end
    local k = math.floor(w._drawerEffW)
    if S.rw and S.rw.k == k then S.rw.n = S.rw.n + 1 else S.rw = { k = k, n = 0 } end
    return S.rw.n >= 5
end, function(ok)
    if not S.radOk then return end
    local w = RT.cw()
    if not (ok and w._radioCanPop == true and w._radioFullZone) then
        S.radOk = nil
        Q.check(false, "c20-B3 set-up: the walkie's face with its pop-out button is on the Radio tab", "can pop out " .. tostring(w and w._radioCanPop))
        return
    end
    local x, y = H.mid(w._radioFullZone)
    Z.RadioTab.onClick(w, x, y)
end)
Q.waitFor(5, 300, function() return not S.radOk or Z.TwoWayFull.showing(S.pn) == S.walkie end, function() end)
-- before: closed with Escape in the middle of a drag, the face kept the mouse for the next time it came out
Q.step(10, function()
    if S.radOk then
        local v = Z.TwoWayFull.get(S.pn)
        local x, y = v and math.floor(v:getWidth() / 2), v and math.floor(v:getHeight()) - 2   -- (the room under the face)
        if not (v and Z.TwoWayFull.showing(S.pn) == S.walkie and Z.TwoWay.hitAt(v._hits, x, y) == nil) then
            Q.check(false, "c20-B3 set-up: the pop-out button pops the face out")
        else
            v:onMouseDown(x, y)
            local held = v:isCapture()
            v:onKeyPress(Keyboard.KEY_ESCAPE)
            local left = v:isCapture()
            v:setCapture(false)
            Q.check(held == true and left == false, "c20-B3 Escape in the middle of a drag gives the mouse back", "held " .. tostring(held) .. ", after Escape " .. tostring(left))
        end
        Z.TwoWayFull.close(S.pn)
    end
    H.hands(nil, nil)
    RT.charTab("loot")
end)

-- ===================================================================== F: the car
Q.step(5, function()
    ZEDQA_CAR_WAIT("Base.CarLightsPolice", "fx_cards", function(v)
        if S.over then ZEDQA_CAR_AWAY(v); return end   -- (the put-back is already running)
        S.v = v
        S.key = ZEDQA_CAR_PREP(v)
        if v:isKeysInIgnition() then v:setKeysInIgnition(false) end
        local ok, why = ZEDQA_CAR_ENTER(v, 0)
        if not ok then S.failWhy = tostring(why) end
        S.ready = true
    end, function(why) S.failWhy = tostring(why or "no ready car") end, 6000)
end)
Q.waitFor(5, 3600, function() return S.ready or S.failWhy ~= nil end, function() end)
Q.waitFor(10, 300, function() local d = H.dash(); return S.failWhy ~= nil or (d ~= nil and d:isReallyVisible() and d._st ~= nil) end, function(ok)
    S.seated = Q.check(ok and S.failWhy == nil and S.v ~= nil and S.p:getVehicle() == S.v, "set-up: he sits at the wheel of a police car, ZeD's dash up", tostring(S.failWhy))
    if S.seated then RT.pairOpen() end
end)
Q.step(60, function()
    if not S.seated then return end
    for _, c in ipairs((RT.ww() and RT.ww()._containers) or {}) do
        if c.sourceType == "vehicle" and c.inventory and not S.carBox then S.carBox = c.inventory end
    end
    if not S.carBox then Q.check(false, "c43-B2 set-up: the car's boxes are in the World window's list"); return end
    S.carBox:setExplored(false)
end)
Q.waitFor(5, 400, function() return not S.carBox or S.carBox:isExplored() end, function(ok)
    if S.carBox then Q.check(ok, "c43-B2 a box of the car he sits in is filled", "opened " .. tostring(ok)) end
end)
-- before: the heater key went on with no key in the ignition
Q.step(5, function()
    if not S.seated then return end
    local d, h = H.dash(), H.hit("heat")
    if not (h and d._st.keysIn ~= true) then Q.check(false, "c27-B3 set-up: the dash shows its heater key, no key in the ignition", "keys in " .. tostring(d._st.keysIn)); return end
    local x, y = H.mid(h)
    S.took = tostring(d:onMouseDown(x, y))
    S.b3 = true
end)
Q.step(20, function()
    if not S.b3 then return end
    Q.check(H.heater().active ~= true, "c27-B3 the dash's heater key does nothing without the key in the ignition", "heater on " .. tostring(H.heater().active) .. ", press taken " .. S.took)
    H.heat(false, 0)
end)
Q.step(20, function()
    if not S.seated then return end
    local h = H.hit("ignition")
    if not h then Q.check(false, "c27-B1 set-up: the dash shows its ignition"); return end
    local x, y = H.mid(h)
    H.dash():onMouseDown(x, y)
end)
Q.waitFor(5, 300, function() local d = H.dash(); return not S.seated or (d ~= nil and d._st ~= nil and d._st.keysIn == true) end, function(ok)
    if not S.seated then return end
    S.keyIn = ok
    if not ok then Q.check(false, "c27-B1 set-up: a press on the ignition puts the key in"); return end
    ISVehicleMenu.onToggleHeater(S.p)
end)
-- before: a heater nobody had set went on at 0, and the knob's right press went from 8 to 0 (the game's cold is -8)
Q.step(20, function()
    if not S.keyIn then return end
    local m = H.heater()
    Q.check(m.active == true and m.temperature == 8, "c27-B1 the game's heater key turns the heater on warm", "on " .. tostring(m.active) .. ", at " .. tostring(m.temperature))
    if m.temperature ~= 8 or m.active ~= true then H.heat(true, 8) end
end)
Q.waitFor(5, 300, function() local d = H.dash(); return not S.keyIn or (d ~= nil and d._st ~= nil and d._st.heaterOn == true and d._st.heaterTemp == 8) end, function(ok)
    if not S.keyIn then return end
    local h = H.hit("temp")
    if not (ok and h) then S.keyIn = nil; Q.check(false, "c27-B1 set-up: the dash shows the heater on at 8"); return end
    local x, y = H.mid(h)
    H.dash():onRightMouseDown(x, y)
end)
Q.step(20, function()
    if S.keyIn then
        local m = H.heater()
        Q.check(m.temperature == -8, "c27-B1 a right press on the dash's knob turns warm to cold", "at " .. tostring(m.temperature))
    end
    if S.seated then H.heat(false, 0) end
end)
-- before: every control got a press function of its own on every frame
function H.elems()
    local d, f, same, n = H.dash(), nil, true, 0
    for _, e in ipairs((d and d._elements) or {}) do
        if e.id ~= "dash:vol" then
            n = n + 1
            f = f or e.onActivate
            if e.onActivate == nil or e.onActivate ~= f or e.ctl == nil then same = false end
        end
    end
    return f, same, n
end
Q.step(5, function() if S.seated then S.elF, S.elSame, S.elN = H.elems() end end)
Q.step(10, function()
    if not S.seated then return end
    local f, same, n = H.elems()
    Q.check(S.elN >= 5 and n >= 5 and S.elSame and same and f == S.elF, "c27-S2 the dash's controls share one press function, kept from frame to frame", S.elN .. " controls, shared " .. tostring(S.elSame and same) .. ", kept " .. tostring(f == S.elF))
end)
Q.step(5, function()
    if not S.seated then return end
    local part = S.v:getPartById("Radio")
    if not (part and part:getInventoryItem() and part:getDeviceData()) then Q.check(false, "c23-B1 set-up: the police car has its radio"); return end
    S.radio = part
    ISVehicleMenu.onSignalDevice(S.p, part)
end)
Q.waitFor(5, 300, function() local pr = Z.CarRadio.get(S.pn); return not S.radio or (pr ~= nil and pr:isReallyVisible() and #(pr._hits or {}) > 0) end, function(ok)
    if not S.radio then return end
    local pr = Z.CarRadio.get(S.pn)
    if not ok or pr._plain then S.radio = nil; Q.check(false, "c23-B1 set-up: the car radio's face pops out"); return end
    Z.CarRadio.qaJoy = {}   -- (the radio's own hook: the controller's look without a controller)
end)
Q.step(20, function()
    if not S.radio then return end
    local pr = Z.CarRadio.get(S.pn)
    for _, h in ipairs(pr._hits or {}) do if h.c and not h.c.knob and not S.fid then S.fid = h.id end end
    if not S.fid then S.radio = nil; Z.CarRadio.qaJoy = nil; Q.check(false, "c23-B1 set-up: the radio has a key"); return end
    pr.focusId = S.fid
    local real = Z.Plate.markKey
    S.markReal = real
    Z.Plate.markKey = function(panel, c, ox, oy, k, opts)
        if panel == pr then S.mark = { id = c.id, y = oy + c.y * k, oy = oy } end
        return real(panel, c, ox, oy, k, opts)
    end
end)
-- before: the controller's mark stood above the key by the height of the close box
Q.waitFor(3, 120, function() return not S.markReal or S.mark ~= nil end, function()
    if not S.markReal then return end
    Z.Plate.markKey = S.markReal
    S.markReal = nil
    Z.CarRadio.qaJoy = nil
    local pr, m, zy = Z.CarRadio.get(S.pn), S.mark, nil
    for _, h in ipairs(pr._hits or {}) do if m and h.id == m.id then zy = h.y end end
    Q.check(m ~= nil and zy ~= nil and (pr._lid or 0) > 0 and math.abs(m.y - zy) <= 1, "c23-B1 the controller's mark on a car radio's key is on the key",
        "mark at " .. tostring(m and m.y) .. ", key at " .. tostring(zy) .. ", close box " .. tostring(pr._lid))
    Z.CarRadio.closeFor(S.pn)
end)
Q.step(5, function()
    if not S.seated then return end
    if not (Z.Seats and Z.Seats.modPress) then Q.skip("c39-B1 a mod's controller button on the seat picker", "the stable line has no such part"); return end
    S.askSeat = true
    ISVehicleMenu.onShowSeatUI(S.p, S.v)
end)
-- before: the game's own part of the press threw on ZeD's picker, and the mod's button did nothing
Q.waitFor(10, 300, function() return not S.askSeat or H.seatWin() ~= nil end, function()
    if not S.askSeat then return end
    local w = H.seatWin()
    if not w then Q.check(false, "c39-B1 set-up: the seat key opens the seat picker"); return end
    local SA, ran, took = Z.StepAside, 0, nil
    local fnWas, ownWas, pressWas = ISVehicleSeatUI.onJoypadDown, SA.ownerOfFn, Z.Seats.modPress
    local mine = function(self, b, j) ran = ran + 1; return fnWas(self, b, j) end
    ISVehicleSeatUI.onJoypadDown = mine
    SA.ownerOfFn = function(fn, ...) if fn == mine then return { id = "qa", name = "a mod" } end; return ownWas(fn, ...) end
    Z.Seats.modPress = function(...) took = pressWas(...); return took end
    local okP = pcall(w.onJoypadDown, w, Joypad.YButton, nil)
    ISVehicleSeatUI.onJoypadDown, SA.ownerOfFn, Z.Seats.modPress = fnWas, ownWas, pressWas
    Q.check(okP and ran == 1 and took == true, "c39-B1 a mod's Y on the seat picker runs through", "ran " .. ran .. ", taken " .. tostring(took))
    w:close()
end)
-- guards (to_see 47; passes on the old code too): the World window's tabs are read a frame after its list now
Q.step(5, function()
    if not S.seated then return end
    S.v:exit(S.p)
    triggerEvent("OnExitVehicle", S.p)
    RT.pairOpen()
    S.outAt = getTimestampMs()
end)
Q.waitFor(5, 300, function() return not S.outAt or H.has(RT.tabs(RT.worldStrip()), "vehicle") end, function(ok)
    if S.outAt then Q.check(ok, "c43-S1 beside the car the World window offers its Vehicle tab", (getTimestampMs() - S.outAt) .. " ms after he got out: " .. table.concat(RT.tabs(RT.worldStrip()), " ")) end
end)
-- before: he took the wheel with the interface hidden, and the dash never came when it was shown again
Q.step(5, function() if S.seated then RT.pairShut() end end)
Q.step(15, function() if S.seated and ISUIHandler.allUIVisible ~= false then ISUIHandler.toggleUI() end end)
Q.step(5, function() if S.seated then S.again = ZEDQA_CAR_ENTER(S.v, 0) end end)
Q.step(15, function() if ISUIHandler.allUIVisible == false then ISUIHandler.toggleUI() end end)
Q.step(20, function()
    if not S.seated then return end
    local d = H.dash()
    Q.check(S.again == true and S.v:isDriver(S.p) and d ~= nil and d:isVisible(), "c27-B2 the dash comes when he took the wheel with the interface hidden", "in the seat " .. tostring(S.again) .. ", dash " .. tostring(d ~= nil and d:isVisible()))
end)
Q.step(5, function() if S.v then S.carAway = true; ZEDQA_CAR_AWAY(S.v, S.key) end end)
Q.waitFor(5, 900, function() return S.v == nil or (S.p:getVehicle() == nil and not H.carThere(S.v)) end, function() H.goHome() end)

-- ===================================================================== G: the windows' width (to_see 20 and 72)
Q.step(10, function()
    RT.pairShut()
    local md, SC = S.p:getModData(), Z.Scale
    S.stateWas, S.stateKept = H.copy(md.ZeD_WinState), true
    md.ZeD_WinState = nil
    S.ovWas = SC.override
    local k, sw = Z.T.scale / SC.root(), RT.core:getScreenWidth()
    for _, o in ipairs({ 0.85, 1.0, 0.9, 1.1, 0.86 }) do   -- (0.86: 1920 wide with Large text, where the others fit no window)
        local sc = o * k
        local px = function(u) return math.floor(u * sc + 0.5) end
        local room = math.min(math.floor(sw * 0.5), sw - (math.floor(sw / 2) + px(5)))
        if not S.ov and px(72) ~= 2 * px(36) and type((SC.fitInvW({ scale = sc, px = px }, room, 72))) ~= "number" then S.ov = o end
    end
    if not S.ov then Q.check(false, "c43-B1 set-up: an interface scale at which the old width crept"); return end
    SC.override = S.ov
    SC.refresh()
    SC.applyRootNow()
end)
function H.openOnce(i)
    Q.step(15, function() if S.ov then RT.pairOpen() end end)
    Q.step(30, function()
        if not S.ov then return end
        local c, w = RT.cw(), RT.ww()
        if c and w then S.sizes[i] = { c:getX(), c:getWidth(), w:getX(), w:getWidth() } end
        RT.pairShut()
    end)
end
for i = 1, 5 do H.openOnce(i) end
-- before: the windows were a pixel wider or narrower each time they were opened
Q.step(5, function()
    if not S.ov then return end
    local cw, ww, sameW, sameX, f, g = {}, {}, true, true, S.sizes[1], S.sizes[2]
    for i = 1, 5 do
        local s = S.sizes[i]
        if not (s and f and g) then sameW = false
        else
            cw[#cw + 1], ww[#ww + 1] = tostring(math.floor(s[2])), tostring(math.floor(s[4]))
            if s[2] ~= f[2] or s[4] ~= f[4] then sameW = false end
            if i > 2 and (s[1] ~= g[1] or s[3] ~= g[3]) then sameX = false end
        end
    end
    Q.check(sameW and sameX, "c43-B1 opened five times, both windows keep their width and place", "scale " .. tostring(S.ov) .. ", Character " .. table.concat(cw, " ") .. ", World " .. table.concat(ww, " ") .. ", places kept " .. tostring(sameX))
end)

-- ===================================================================== put back
Q.mark()
Q.step(2, function()
    S.over = true
    H.speed(1)
    H.clear()
    if S.cover then S.cover:removeFromUIManager(); S.cover = nil end
    if S.layer then S.layer:removeFromUIManager(); S.layer = nil end
    if S.markReal then Z.Plate.markKey = S.markReal; S.markReal = nil end
    if Z.CarRadio then Z.CarRadio.qaJoy = nil; Z.CarRadio.closeFor(S.pn) end
    local hud = H.hud()
    if hud then hud._gp = nil end
    if ISUIHandler and ISUIHandler.allUIVisible == false then ISUIHandler.toggleUI() end
    local sw = H.seatWin()
    if sw then sw:close() end
    local v = Z.TwoWayFull and Z.TwoWayFull.get(S.pn)
    if v then v:setCapture(false); Z.TwoWayFull.close(S.pn) end
    if S.v and not S.carAway then S.carAway = true; ZEDQA_CAR_AWAY(S.v, S.key) end
end)
Q.waitFor(5, 900, function() return S.v == nil or (S.p:getVehicle() == nil and not H.carThere(S.v)) end, function(ok)
    if S.v then Q.check(ok, "put back: the car is gone") end
    H.goHome()
end)
Q.step(5, function()
    RT.pairShut()
    local SC = Z.Scale
    if S.ov then SC.override = S.ovWas; SC.refresh(); SC.applyRootNow() end
    if S.stateKept then S.p:getModData().ZeD_WinState = S.stateWas end
end)
Q.step(20, function() RT.pairOpen() end)
Q.step(60, function()
    H.hands(nil, nil)
    if S.hb and S.rifle and S.rifle:getAttachedSlot() >= 0 then S.hb:removeItem(S.rifle, false) end
    if S.hb and S.backWas and S.si and S.sl then S.hb:attachItem(S.backWas, S.backSpot, S.si, S.sl.def, false); S.backWas = nil end
    for _, it in ipairs({ S.cap or false, S.dig or false, S.cla or false }) do if it and S.p:getWornItems():contains(it) then S.p:removeWornItem(it) end end
    H.wearBack()
    H.unlearn()
    if S.hairOn then S.p:getHumanVisual():setBodyHairIndex(S.hairWas); S.hairOn = nil end
    if S.body and S.body:getSquare() then S.body:getSquare():removeCorpse(S.body, false); S.body = nil end
    H.takeBuilt()
    H.shut()
    RT.worldTab("loot"); RT.charTab("loot")
    local c, w = H.content(), RT.cw()
    ZeD_CharacterWindow.showBagAlone(S.pn, S.p:getInventory())
    for ft, was in pairs(S.stackWas) do if c and c._expandedStacks then c._expandedStacks[ft] = was or nil end end
    if c and c._scroll and c._scroll.setScrollPos and S.scrollWas then c._scroll:setScrollPos(S.scrollWas) end
    if S.viewWas then Z.EquipDoll.setView(S.viewWas); S.viewWas = nil end
    if w and S.expWas ~= nil then w._equipListExpanded = S.expWas end
    for k, v in pairs(S.optWas) do H.setOpt(k, v) end
    local md = S.p:getModData()
    if S.foldKept then md.ZeD_fold_facts_defense = S.foldWas end
    if S.popKept then md.ZeD_WatchPop = S.popWas end
    RT.takeBack()
    if S.handKept then H.hands(S.hand[1], S.hand[2]) end
end)
Q.step(30, function() if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_cards") end end)
Q.step(10, function()
    if S.pairWas == false then RT.pairShut() end
    local left, wi, bare = 0, S.p:getWornItems(), 0
    for _, o in ipairs(S.all) do if o:getObjectIndex() >= 0 then left = left + 1 end end
    for _, e in ipairs(S.worn) do if e.it and not wi:contains(e.it) then bare = bare + 1 end end
    local hands = not S.handKept or (S.p:getPrimaryHandItem() == S.hand[1] and S.p:getSecondaryHandItem() == S.hand[2])
    Q.check(left == 0 and bare == 0 and hands, "put back: nothing placed is left, his hands and clothes as found", left .. " things left, " .. bare .. " clothes missing, hands " .. tostring(hands))
end)
Q.start()
