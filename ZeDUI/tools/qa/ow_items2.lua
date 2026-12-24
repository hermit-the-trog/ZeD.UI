-- ZeDUI/tools/qa/ow_items2.lua  (Dec 23 2026, QA; tag ow_items2): IN GAME, single player, on 1.1.9 and on 1.2.5, after zedqa_prelude.lua,
-- rt_kit.lua and zedqa_farm_spot.lua, with key_post.ps1 beside the game (ow_items.txt says how). The second half of ow_items.lua:
--   312   a real foraging find on the Foraging tab, off it once it is picked up; the breeds' portraits on the Animals tab beside the animals
--         themselves (both on the farm field); a recipe made at a table beside him, and what its card says with none
--   224   food in an oven that is switched on with no power
--   S35   the fishing line on the tension meter; the Place Item keys and the frame figures with the left column away; the Button map's
--         labels after a change of the text size; on the small screen an oven's own window with many things in it
--   353   B11: Options' Find field gone on the Button map and on Game sounds, back on the first page (with S35's Button map)
--   S10   the sharpness strip under a blade's condition (1.2 only)
--   S37   the Mark chip on an item's card in Thai (1.2 only): with the game in Thai nothing else runs (ow_thai.txt)
-- On a screen under 1000 lines (1280x800) only S10 and the oven's window run.
-- The pointer, its buttons and its wheel are real ones, posted to the game's own window. What is asked for by a call says so.
-- Every part first puts away what the one before left. Pictures: zqa_ow_*.png, "_deck" at the end on the small screen.
if not RT then error("ow_items2: rt_kit.lua first") end
local Q = RT.make("ow_items2")
Q.maxMs = 720000
Q.maySkip = { "S10 on this build" }
local BIG = getCore():getScreenHeight() >= 1000
local THAI = tostring(Translator.getLanguage():name()) == "TH"
local S = { p = RT.p, pn = RT.pn, made = {}, tiles = {}, held = {}, grid = {}, mx = 0, my = 0, ok = false, dead = false, part = "set-up", size = BIG and "" or "_deck" }
local H, NIL = {}, {}
local IR = ZeD.InventoryRenderer
S.PEN = "ZeDQA breeds"

-- ===================================================================== steps: a part whose set-up failed is passed over
local function run(fn, ok)
    local good, err = pcall(fn, ok)
    if good then return end
    S.ok = false
    error(tostring(err))
end
local function step(n, fn) Q.step(n, function() if not S.dead then run(fn) end end) end
local function on(n, fn) step(n, function() if S.ok then fn() end end) end
local function onWait(n, max, cond, fn)
    Q.waitFor(n, max, function() if S.dead or not S.ok then return true end; return cond() end, function(ok) if not S.dead and S.ok then run(fn, ok) end end)
end
function H.need(ok, what, detail)
    if ok then return true end
    S.ok = false
    Q.check(false, "set-up: " .. S.part .. ": " .. what, detail)
    return false
end
local function part(name, fn)
    step(6, function()
        S.part, S.ok = name, true
        H.tidy()
        if fn then fn() end
    end)
end
local function shot(name)
    on(30, function() getCore():TakeFullScreenshot("zqa_ow_" .. name .. S.size .. ".png") end)
    on(30, function() end)
end

-- ===================================================================== the posted pointer (key_post.ps1)
function H.post(s) print("ZEDQA MOUSE " .. s) end
function H.move(x, y)
    S.mx, S.my = math.floor(x), math.floor(y)
    H.post("MOVE " .. S.mx .. " " .. S.my)
end
function H.down(b) S.held[b] = true; H.post("DOWN " .. b .. " " .. S.mx .. " " .. S.my) end
function H.up(b) S.held[b] = nil; H.post("UP " .. b .. " " .. S.mx .. " " .. S.my) end
function H.letGo() for _, b in ipairs({ "R", "L" }) do if S.held[b] then H.up(b) end end end
function H.there() return math.abs(getMouseX() - S.mx) <= 2 and math.abs(getMouseY() - S.my) <= 2 end
function H.at() return "the pointer at " .. getMouseX() .. "," .. getMouseY() .. ", posted " .. S.mx .. "," .. S.my end
local function moveTo(what, spot)
    on(2, function()
        local x, y, why = spot()
        if H.need(x ~= nil, what .. ": a spot to point at", why) then H.move(x, y) end
    end)
    onWait(2, 300, H.there, function(ok) H.need(ok, what .. ": the posted pointer is there", H.at()) end)
end
local function click(b) on(3, function() H.down(b); H.up(b) end) end
function H.quiet()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, at in ipairs({ { sw * 0.12, sh * 0.6 }, { sw * 0.3, sh * 0.72 }, { sw * 0.5, sh * 0.78 }, { 8, sh * 0.5 } }) do
        local x, y, free = math.floor(at[1]), math.floor(at[2]), true
        for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
            local r = w and RT.rectOf(w)
            if r and x >= r.x - 4 and x < r.x + r.w + 4 and y >= r.y - 4 and y < r.y + r.h + 4 then free = false end
        end
        if free then return x, y end
    end
    return 8, math.floor(sh * 0.5)
end
-- the middle of a thing the World window's tab drew, for the pointer (its places count from the drawer's own corner)
function H.onDrawer(z)
    local d = RT.ww()._drawerPanel
    if not z then return nil, nil, "it is not drawn" end
    return d:getAbsoluteX() + z.x + math.floor(z.w / 2), d:getAbsoluteY() + z.y + math.floor(z.h / 2)
end

-- ===================================================================== the words a panel draws, read from the draw itself
function H.hear(panel)
    H.deaf()
    S.words, S.ear = {}, panel
    local own = panel.drawText
    panel.drawText = function(pp, s, x, y, ...)
        S.words[tostring(s)] = y
        return own(pp, s, x, y, ...)
    end
end
function H.deaf() if S.ear then S.ear.drawText = nil; S.ear = nil end end
-- a word as it was drawn, or cut short with dots: its place from the panel's top, else nil
function H.said(word)
    if S.words[word] then return S.words[word] end
    for s, y in pairs(S.words) do
        local cut = #s > 6 and (string.sub(s, -3) == "...") and string.sub(s, 1, #s - 3) or nil
        if cut and string.sub(word, 1, #cut) == cut then return y end
    end
    return nil
end
function H.allWords()
    local t = {}
    for s in pairs(S.words) do if #t < 14 then t[#t + 1] = s end end
    return table.concat(t, ", ")
end

-- ===================================================================== things, tiles, lists
function H.make(inv, ft)
    local it = inv:AddItem(ft)
    if it then it:getModData().ZeDQA_spawned = true; S.made[#S.made + 1] = it end
    return it
end
function H.take(it)
    if S.p:getPrimaryHandItem() == it then S.p:setPrimaryHandItem(nil) end
    if S.p:getSecondaryHandItem() == it then S.p:setSecondaryHandItem(nil) end
    local c = it:getContainer()
    if c then c:Remove(it) end
end
function H.freshKind(list)
    for _, n in ipairs(list) do
        if getScriptManager():FindItem("Base." .. n) and S.p:getInventory():getItemCountRecurse("Base." .. n) == 0 then return "Base." .. n end
    end
    return nil
end
S.RING = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }
function H.freeSq()
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for _, d in ipairs(S.RING) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and q:isFree(false) and not q:HasTree() and not q:getVehicleContainer() then
            local taken = false
            for _, t in ipairs(S.tiles) do if t.sq == q then taken = true end end
            if not taken then return q end
        end
    end
    return nil
end
function H.tile(sq, name)
    if not (sq and getSprite(name)) then return nil end
    local o = IsoObject.new(getCell(), sq, name)
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    S.tiles[#S.tiles + 1] = { o = o, sq = sq }
    return o
end
function H.oven()
    local sq = H.freeSq()
    local spr = getSprite("appliances_cooking_01_0") or getSprite("appliances_cooking_01_8")
    if not (sq and spr) then return nil end
    local o = IsoStove.new(getCell(), sq, spr)
    o:createContainersFromSpriteProperties()
    sq:AddSpecialObject(o)
    if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
    S.tiles[#S.tiles + 1] = { o = o, sq = sq }
    return o
end
function H.tilesAway()
    for _, t in ipairs(S.tiles) do
        if t.o:getObjectIndex() >= 0 then
            t.sq:transmitRemoveItemFromSquare(t.o)
            if t.o:getObjectIndex() >= 0 then t.sq:RemoveTileObject(t.o) end
        end
    end
    S.tiles = {}
end
function H.screenOf(sq)
    return math.floor(isoToScreenX(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())), math.floor(isoToScreenY(S.pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()))
end
function H.stand(x, y)
    S.p:setX(x); S.p:setY(y); S.p:setZ(0)
    S.p:setLastX(x); S.p:setLastY(y); S.p:setLastZ(0)
end
function H.asList(inv)
    local md = S.p:getModData()
    local st = md.ZeD_GridViews or {}
    md.ZeD_GridViews = st
    local key = IR.containerKey(inv, S.p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (st[key] == nil) and NIL or st[key] end
    IR.setGridKey(key, false, S.p)
end
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
function H.spotOf(c, it)
    local z = H.zone(c, it)
    if z then
        for _, f in ipairs({ 0.6, 0.5, 0.75 }) do
            local x, y = z.x + math.floor(z.w * f), z.y + math.floor(z.h / 2)
            local hit = y > 0 and y < c:getHeight() and c:hitZoneAt(x, y)
            if hit and hit.id == it then return c:getAbsoluteX() + x, c:getAbsoluteY() + y end
        end
    end
    return nil, nil, "its row is not in view"
end
function H.seek(c, it)
    if H.spotOf(c, it) then return true end
    local sc = c._scroll
    if sc and sc.setScrollPos then
        S.seekPos = (S.seekPos or -0.08) + 0.08
        if S.seekPos > 1.001 then S.seekPos = 0 end
        sc:setScrollPos(S.seekPos)
    end
    return false
end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    w._updateDrawer(c)
end
function H.queue() local q = ISTimedActionQueue.getTimedActionQueue(S.p); return q and q.queue or {} end
function H.doing()
    local t = {}
    for _, a in ipairs(H.queue()) do t[#t + 1] = tostring(a.Type) end
    return #t > 0 and table.concat(t, ", ") or "nothing"
end
function H.look(v)
    local o = ZeD.Settings.lookStyleOption
    if S.lookWas == nil then S.lookWas = o:getValue() end
    o:setValue(v)
end

-- ===================================================================== what a part leaves is put away here, whichever part it was
function H.tidy()
    H.letGo()
    H.deaf()
    if S.barWas then ZeD.Atoms.drawFillBar = S.barWas; S.barWas = nil end
    if S.chipWas then ZeD.Atoms.drawFlagChip = S.chipWas; S.chipWas = nil end
    if S.rodWas then ZeD.FishRod.draw = S.rodWas; S.rodWas = nil end
    if S.meter then S.meter:removeFromUIManager(); S.meter = nil end
    if S.heat then Events.OnPreUIDraw.Remove(H.heat); S.heat = nil end
    if ZeD.StationPopout.get(S.pn) then ZeD.StationPopout.close(S.p) end
    if S.oven then S.oven:setActivated(false); ZeD.Stations.unbind(S.p); S.oven = nil end
    if S.craft then ISTimedActionQueue.clear(S.p); ZeD.CraftingCore.closeCraft(S.craft); S.craft = nil end
    H.columnBack()
    if S.mgr then
        ISTimedActionQueue.clear(S.p)
        if S.mgr.isSearchMode ~= S.searchWas then S.mgr:toggleSearchMode(S.searchWas) end
        S.mgr = nil
    end
    for _, a in ipairs(S.animals or {}) do if a.it:isExistInTheWorld() then a.it:removeFromWorld(); a.it:removeFromSquare() end end
    S.animals = nil
    local pen = DesignationZoneAnimal.getZoneByName(S.PEN)
    if pen then DesignationZoneAnimal.removeZone(pen, true); ZeD.AnimalsTab.switchSubmode(RT.ww(), "ranch") end
    if S.wide then ZEDQA_LAYOUT_BACK(S.snap, nil); S.wide = nil end
    if S.lookWas ~= nil then ZeD.Settings.lookStyleOption:setValue(S.lookWas); S.lookWas = nil end
    if S.before then
        for _, it in ipairs(H.carried()) do if not S.before[it] then H.take(it) end end
        S.before = nil
    end
    for _, it in ipairs(S.made) do H.take(it) end
    S.made = {}
    H.tilesAway()
    if RT.ww() then
        RT.ww()._containerTimer = 30
        if RT.ww()._activeTab ~= "loot" then RT.worldTab("loot") end
    end
end
-- the things in his own inventory, not those inside his bags
function H.carried()
    local out, items = {}, S.p:getInventory():getItems()
    for i = 0, items:size() - 1 do out[#out + 1] = items:get(i) end
    return out
end
function H.remember() S.before = {}; for _, it in ipairs(H.carried()) do S.before[it] = true end end
function H.columnBack()
    if S.fpsWas ~= nil then ISFPS.start = S.fpsWas; ISEquippedItem.text = nil; S.fpsWas = nil end
    if S.promptUi then S.promptUi.drawText = nil; S.promptUi = nil end
    if S.cursor then getCell():setDrag(nil, S.pn); S.cursor = nil end
    local e = S.eq
    if not e then return end
    S.eq = nil
    e.prerender = nil
    for _, ch in ipairs(S.eqOut or {}) do ch:setVisible(true) end
    e._zedColHidden, e._zedColFrames, e._zedColKeep = nil, nil, nil
    e:setVisible(true)
end

-- ===================================================================== set-up
Q.step(5, function()
    S.pairWas = RT.isOpen()
    if getGameSpeed() ~= 1 then ZEDQA_SPEED(1) end
    RT.pairOpen()
    S.hands = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    S.started = true
end)
Q.waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and RT.isOpen() and cw._mainContent ~= nil and ww._mainContent ~= nil and ww._drawerPanel ~= nil
end, function(ok)
    if not (ok and S.started) then S.dead = true; Q.check(false, "set-up: both windows are open"); return end
    ZEDQA_LAYOUT_DEFAULT("ow_items2")
    S.snap = ZEDQA_LAYOUT_SNAP()
    S.tabC, S.tabW = RT.cw()._activeTab, RT.ww()._activeTab
    RT.charTab("loot")
    RT.worldTab("loot")
    H.move(H.quiet())
end)
Q.waitFor(5, 600, H.there, function(ok)
    if S.dead then return end
    Q.check(ok, "set-up: the pointer that is posted is the pointer the game has", H.at())
    if not ok then S.dead = true; Q.say("key_post.ps1 has to run beside the game: nothing else is tried") end
end)

if BIG and not THAI then
    -- ================================================================= 312: a real foraging find (on the farm field)
    -- the nearest spot the game itself has put down that he may find, on open ground: he is stood beside it, the finding is the game's
    function H.nearSpot()
        local best, bd = nil, nil
        for id, ic in pairs(S.mgr.forageIcons) do
            local sq = getCell():getGridSquare(ic.xCoord, ic.yCoord, 0)
            if not S.tried[id] and ic.iconClass ~= "worldObject" and not ic:getIsSeen() and sq and sq:isFree(false) and not sq:HasTree() and ic:checkIsForageable()
                and forageSystem.isValidSquare(sq, ic.itemDef, ic.catDef) then
                local dx, dy = ic.xCoord - S.p:getX(), ic.yCoord - S.p:getY()
                if not bd or dx * dx + dy * dy < bd then best, bd = ic, dx * dx + dy * dy end
            end
        end
        return best
    end
    function H.toSpot(ic)
        S.spot = { id = ic.iconID, x = ic.xCoord, y = ic.yCoord }
        S.find = getScriptManager():FindItem(ic.itemType):getDisplayName()
        H.stand(math.floor(ic.xCoord) + 0.5, math.floor(ic.yCoord) + 0.5)
    end
    function H.finds()
        local n, row = 0, nil
        for _, f in ipairs(ZeD.ForagingTab._findQueues[S.pn] or {}) do if S.spot and f.id == S.spot.id then n = n + 1; row = f end end
        return n, row
    end
    function H.searchButton() return H.onDrawer(RT.ww()._forageSearchBtn) end
    part("312 a real find", function()
        if not H.need(ZEDQA_FARM and ZEDQA_FARM.zone, "zedqa_farm_spot.lua ran first and found open ground") then return end
        S.mgr, S.tried = ISSearchManager.getManager(S.p), {}
        S.searchWas = S.mgr.isSearchMode
        if S.searchWas then S.mgr:toggleSearchMode(false) end
        H.remember()
        RT.worldTab("forage")
    end)
    onWait(20, 300, function() return RT.ww()._activeTab == "forage" and RT.ww()._forageSearchBtn ~= nil end, function(ok) H.need(ok, "the Foraging tab shows its Search button") end)
    moveTo("the Search button", H.searchButton)
    click("L")
    onWait(5, 300, function() return S.mgr.isSearchMode end, function(ok) H.need(ok, "a click on Search starts the search", H.at()) end)
    onWait(60, 1500, function() return S.mgr.currentZone ~= nil and S.mgr:isFinishedLoadingIcons() and H.nearSpot() ~= nil end, function(ok)
        local n = 0
        for _ in pairs(S.mgr.forageIcons) do n = n + 1 end
        if H.need(ok, "the game has put a spot down that he may find", "zone " .. tostring(S.mgr.currentZone and S.mgr.currentZone.name) .. ", " .. n .. " spots") then H.toSpot(H.nearSpot()) end
    end)
    -- (a spot on a square of the wrong kind of ground is moved by the game when he comes near: he goes after it, five spots at most)
    onWait(20, 2400, function()
        local ic = S.mgr.forageIcons[S.spot.id]
        if ic and ic:getIsSeen() then return true end
        S.tick = (S.tick or 0) + 1
        if S.tick % 60 == 0 and (not ic or ic.xCoord ~= S.spot.x or ic.yCoord ~= S.spot.y) then
            S.tried[S.spot.id] = true
            S.moves = (S.moves or 0) + 1
            local new = S.moves <= 5 and H.nearSpot() or nil
            if new then H.toSpot(new) end
        end
        return false
    end, function(ok) H.need(ok, "standing beside it he finds it", tostring(S.find) .. ", " .. tostring(S.moves or 0) .. " spots given up") end)
    on(2, function()
        H.move(H.quiet())
        H.hear(RT.ww()._drawerPanel)
    end)
    on(30, function()
        local n, row = H.finds()
        Q.check(n == 1 and row.name == S.find and H.said(S.find) ~= nil, "312 a real find: one row on the Foraging tab with its name, once he has found it (look at zqa_ow_forage_find: the pin over the spot and the row under Recent finds say the same thing)",
            tostring(S.find) .. ", " .. n .. " rows" .. (row and (", " .. tostring(row.dist) .. " m " .. tostring(row.bearing) .. ", weight " .. tostring(row.weight)) or "") .. ", drawn " .. tostring(H.said(S.find) ~= nil))
        local sc = RT.ww()._forageScroll
        if sc and sc.visible then sc:setScrollPos(1) end
    end)
    shot("forage_find")
    -- the search stopped and started again: the spot is a new one to the game, the row must not come twice
    moveTo("the Search button again", H.searchButton)
    click("L")
    onWait(5, 300, function() return not S.mgr.isSearchMode end, function(ok) H.need(ok, "a click on it stops the search", H.at()) end)
    on(30, function() end)
    click("L")
    onWait(5, 300, function() return S.mgr.isSearchMode end, function(ok) H.need(ok, "a click on it starts the search again", H.at()) end)
    onWait(30, 1800, function() local ic = S.mgr.forageIcons[S.spot.id]; return ic ~= nil and ic:getIsSeen() end, function(ok) H.need(ok, "he sees the same spot again") end)
    on(20, function() Q.check(H.finds() == 1, "312 a real find: the search stopped and started does not list it twice", (H.finds()) .. " rows") end)
    -- picked up with a real double click on its pin, else by what that double click calls
    moveTo("the find's pin", function()
        local ic = S.mgr.forageIcons[S.spot.id]
        return ic:getAbsoluteX() + ic:getWidth() / 2, ic:getAbsoluteY() + ic:getHeight() / 2
    end)
    on(4, function() H.down("L"); H.up("L"); H.down("L"); H.up("L") end)
    onWait(5, 240, function() return #H.queue() > 0 or H.finds() == 0 end, function(ok)
        S.how = "a double click on its pin"
        if ok then return end
        S.how = "by its own call"
        S.mgr.forageIcons[S.spot.id]:doForage(0, 0)
    end)
    onWait(20, 2400, function() return H.finds() == 0 and #H.queue() == 0 end, function(ok)
        Q.check(ok, "312 a real find: picked up (" .. S.how .. "), its row leaves the tab", (H.finds()) .. " rows, he is doing " .. H.doing())
    end)

    -- ================================================================= 312: the breeds' portraits
    S.KINDS = { "cow", "bull", "sow", "boar", "ewe", "rabdoe", "hen", "cockerel" }
    -- the picture the game itself has for the breed: its head, a hen's or a cockerel's whole body
    function H.gamesPicture(kind, breed, a)
        if kind == "hen" or kind == "cockerel" then return tostring(a:getInventoryIconTextureName()) end
        local parts = AnimalPartsDefinitions.animals[kind .. breed]
        local head = parts and parts.head and getScriptManager():FindItem(parts.head)
        return head and tostring(head:getIcon()) or "none"
    end
    function H.bare(n)
        n = string.lower(tostring(n))
        n = string.match(n, "([^/\\]+)$") or n
        return (string.gsub(string.gsub(n, "%.png$", ""), "^item_", ""))
    end
    part("312 breeds", function()
        if not H.need(ZEDQA_FARM and ZEDQA_FARM.zone, "zedqa_farm_spot.lua ran first and found open ground") then return end
        local z = ZEDQA_FARM.zone
        local cx, cy = math.floor((z[1] + z[3]) / 2), math.floor((z[2] + z[4]) / 2)
        H.stand(cx + 0.5, cy + 0.5)
        DesignationZoneAnimal.new(S.PEN, z[1], z[2], 0, z[3] + 1, z[4] + 1, true)
        S.animals, S.tex = {}, {}
        for _, kind in ipairs(S.KINDS) do
            local breeds = AnimalDefinitions.getDef(kind):getBreeds()
            for i = 0, breeds:size() - 1 do
                local b, k = breeds:get(i), #S.animals
                local a = addAnimal(getCell(), cx - 4 + 2 * (k % 5), cy + 1 + 2 * math.floor(k / 5), 0, kind, b)
                if a then
                    a:getModData().ZeDQA_spawned = true
                    a:setCustomName(tostring(b:getName()) .. " " .. kind)
                    a:getBehavior():setBlockMovement(true)
                    S.animals[#S.animals + 1] = { it = a, kind = kind, breed = tostring(b:getName()) }
                end
            end
        end
        H.need(#S.animals >= 14, "the breeds stand in a pen", #S.animals .. " came")
    end)
    on(60, function()
        ZeD.AnimalsTab.switchSubmode(RT.ww(), "ranch")
        if not RT.worldTab("animals") then ZeD_WorldWindow.openTab(S.pn, "animals") end
        S.t = 0
    end)
    -- (the game ties the animals to the pen at a check of its own, every 2.5 s)
    onWait(20, 1800, function()
        local AP = ZeD.AnimalsAlertPoller
        if getTimestampMs() - S.t > 1000 then S.t = getTimestampMs(); AP.refreshCache(S.pn) end
        for _, z in ipairs(RT.ww()._animalsZoneCardZones or {}) do
            local s = AP.getZoneSummary(z.zoneName, S.pn)
            if s and s.name == S.PEN then S.penKey = z.zoneName end
        end
        return S.penKey ~= nil and #AP.getAnimalsInZone(S.penKey, S.pn) >= #S.animals
    end, function(ok)
        if H.need(ok, "the Animals tab counts them all in the pen", tostring(S.penKey) .. ", " .. (S.penKey and #ZeD.AnimalsAlertPoller.getAnimalsInZone(S.penKey, S.pn) or 0) .. " of " .. #S.animals) then
            ZeD.AnimalsTab.navigate(RT.ww(), "zone", S.penKey)
        end
    end)
    onWait(10, 300, function() return ZeD.AnimalsTab.getState(RT.ww()).view == "zone" and RT.ww()._animalsRosterScroll ~= nil end, function(ok)
        H.need(ok, "the pen's page is up")
        S.more = true
    end)
    -- (the list shows two animals in a window of the game's own height: taller for this part; tidy puts it back)
    on(4, function()
        local w = RT.ww()
        S.wide = true
        w:setHeight(math.min(getCore():getScreenHeight() - w:getY() - 200, w:getHeight() * 2))
    end)
    on(30, function() end)
    for page = 1, 9 do
        on(4, function()
            local w = RT.ww()
            local rs = w._animalsRosterScroll
            local by = rs.h - ZeD.T.px(48)
            if page > 1 and (page - 1) * by >= rs.maxScroll + by then S.more = false end
            if S.more then w._animalsZoneState.scrollY = math.min(rs.maxScroll, (page - 1) * by) end
        end)
        on(45, function()
            if not S.more then return end
            local rm = RT.ww()._animalsZoneState._rowModels
            for _, a in ipairs(S.animals) do
                local m = rm and rm.rows[a.it]
                if m then S.tex[a.it] = m.tex and tostring(m.tex:getName()) or "none" end
            end
            getCore():TakeFullScreenshot("zqa_ow_breeds_" .. page .. ".png")
        end)
        on(30, function() end)
    end
    on(2, function()
        local bad, all = {}, {}
        for _, a in ipairs(S.animals) do
            local got, want = H.bare(S.tex[a.it] or "its row was not drawn"), H.bare(H.gamesPicture(a.kind, a.breed, a.it))
            all[#all + 1] = a.breed .. " " .. a.kind .. " = " .. got
            if got ~= want then bad[#bad + 1] = a.breed .. " " .. a.kind .. " shows " .. got .. ", the game's own is " .. want end
        end
        Q.check(#bad == 0, "312 breeds: every breed's row has the portrait the game gives that breed (look at zqa_ow_breeds_1 and on: each portrait has the color of the animal of that name in the pen)",
            #bad > 0 and table.concat(bad, "; ") or table.concat(all, "; "))
    end)

    -- ================================================================= home again, for the rest
    step(6, function() H.tidy(); ZEDQA_HOME("ow_items2") end)
    step(300, function() H.move(H.quiet()) end)

    -- ================================================================= 312: a recipe made beside a table
    function H.board() local d = RT.ww()._craftCache; return d and d.byName and d.byName.DrillPlank or nil end
    function H.refresh()
        getPlayerLoot(S.pn):refreshBackpacks()
        getPlayerInventory(S.pn):refreshBackpacks()
        triggerEvent("OnContainerUpdate")
        local w = RT.ww()
        w._containersDirty = true
        w._craftContainerAt, w._craftTypeCache = nil, nil
    end
    function H.needsTable() return H.said(ZeD.tr("UI_ZeD_Craft_NeedsSurface")) ~= nil end
    part("312 a table", function()
        if not H.need(ZeD.CraftingCore.findHandSurface(S.p) == nil, "no table or counter within two squares of him to begin with") then return end
        H.remember()
        H.make(S.p:getInventory(), "Base.Plank")
        H.make(S.p:getInventory(), "Base.Screwdriver")
        RT.worldTab("craft")
    end)
    onWait(20, 1500, function() return RT.ww()._activeTab == "craft" and RT.ww()._craftState ~= nil and H.board() ~= nil end, function(ok)
        if not H.need(ok, "the Craft tab lists the recipe that drills a plank", tostring(RT.ww()._activeTab)) then return end
        S.craft = RT.ww()._craftState
        S.craft.search, S.craft.activeCat = "", "all"
        ZeD.CraftingCore.setShow(S.craft, "all")
        S.craft.filterDirty = true
        ZeD.CraftingCore.openCraft(S.craft, "DrillPlank")
        H.refresh()
        H.hear(RT.ww()._drawerPanel)
    end)
    onWait(60, 1200, function() local r = H.board(); return r ~= nil and (r.missingCount or 0) == 0 and H.needsTable() end, function(ok)
        local r = H.board()
        Q.check(ok and r.status ~= "craftable", "312 beside a table: with none near, the recipe's card says it needs a table or a counter (look at zqa_ow_craft_no_table)",
            "state " .. tostring(r and r.status) .. ", missing " .. tostring(r and r.missingCount) .. ", the line drawn " .. tostring(H.needsTable()))
    end)
    shot("craft_no_table")
    on(5, function()
        for _, n in ipairs({ "furniture_tables_high_01_16", "furniture_tables_high_01_0", "furniture_tables_high_01_8", "furniture_tables_low_01_0", "furniture_tables_low_01_8" }) do
            if not S.table then
                local o = H.tile(H.freeSq(), n)
                if o and S.p:canUseAsGenericCraftingSurface(o) then S.table = n else H.tilesAway() end
            end
        end
        if not H.need(S.table ~= nil and ZeD.CraftingCore.findHandSurface(S.p) ~= nil, "a table beside him that the game takes for one") then return end
        H.refresh()
    end)
    onWait(30, 1500, function() local r = H.board(); return r ~= nil and r.status == "craftable" end, function() S.words = {} end)
    on(30, function()
        local r = H.board()
        Q.check(r.status == "craftable" and not H.needsTable(), "312 beside a table: with a table beside him the same card is ready and the line is gone (look at zqa_ow_craft_table)",
            "state " .. tostring(r.status) .. ", the line drawn " .. tostring(H.needsTable()) .. ", " .. tostring(S.table))
        S.had = S.p:getInventory():getCountTypeRecurse("Base.PercedWood")
    end)
    shot("craft_table")
    moveTo("the Craft button", function()
        for _, z in ipairs(S.craft.zones or {}) do if z.type == "action_build" then return H.onDrawer(z) end end
        return nil, nil, "no Craft button drawn"
    end)
    click("L")
    onWait(20, 2400, function() return S.p:getInventory():getCountTypeRecurse("Base.PercedWood") > S.had and #H.queue() == 0 end, function(ok)
        Q.check(ok, "312 beside a table: a click on Craft makes it there", (S.p:getInventory():getCountTypeRecurse("Base.PercedWood") - S.had) .. " made, he is doing " .. H.doing())
    end)

    -- ================================================================= 224: food in an oven that is on with no power
    -- (the game switches such an oven off by itself after a moment, so it is switched on again before every drawing; S.hot: the food held hot)
    function H.heat()
        if not S.oven then return end
        S.oven:setActivated(true)
        S.wasOn = S.oven:Activated()   -- (the game puts it out again in the same frame)
        S.pork:setHeat(S.hot and 2.5 or 1.0)
    end
    S.w224 = { raw = ZeD.textCase(ZeD.tr("UI_ZeD_Appliance_Raw")), cooking = ZeD.textCase(ZeD.tr("IGUI_invpanel_Cooking")), dead = ZeD.textCase(ZeD.tr("UI_ZeD_Appliance_NoPower")) }
    function H.says224()
        return S.w224.raw .. " " .. tostring(H.said(S.w224.raw) ~= nil) .. ", " .. S.w224.cooking .. " " .. tostring(S.words[S.w224.cooking] ~= nil) .. ", "
            .. S.w224.dead .. " " .. tostring(H.said(S.w224.dead) ~= nil) .. "; the oven on at the drawing " .. tostring(S.wasOn) .. ", with power " .. tostring(S.oven:getContainer():isPowered())
    end
    part("224", function()
        S.oven = H.oven()
        local c = S.oven and S.oven:getContainer()
        if not H.need(c ~= nil and not c:isPowered(), "an oven beside him with no power", tostring(c and c:isPowered())) then S.oven = nil; return end
        c:setExplored(true)
        S.pork, S.hot = c:AddItem("Base.PorkChop"), false
        S.heat = true
        Events.OnPreUIDraw.Add(H.heat)
        ZeD.Stations.open(S.p, S.oven)
        H.move(H.quiet())
    end)
    onWait(20, 600, function() local st = ZeD.Stations.current(S.p); return RT.ww()._activeTab == "craft" and st ~= nil and st.obj == S.oven end, function(ok)
        if H.need(ok, "the oven is open on the Craft tab", tostring(RT.ww()._activeTab)) then H.hear(RT.ww()._drawerPanel) end
    end)
    on(30, function()
        S.words = {}
        local sc = RT.ww()._craftState.scroll
        if sc and sc.visible then sc:setScrollPos(1) end
    end)
    on(40, function()
        Q.check(S.wasOn and H.said(S.w224.raw) ~= nil and S.words[S.w224.cooking] == nil and H.said(S.w224.dead) ~= nil,
            "224 an oven switched on with no power: the food in it reads Raw, the oven No power, and nothing reads Cooking (look at zqa_ow_oven_no_power)", H.says224())
    end)
    shot("oven_no_power")
    on(2, function() S.hot, S.words = true, {} end)
    on(45, function()
        Q.check(S.words[S.w224.cooking] ~= nil, "224 (guard) the same row reads Cooking when the food is held hot", H.says224())
        S.hot = false
        H.deaf()
        ZeD.Stations.unbind(S.p)
        RT.worldTab("loot")
        RT.ww()._containerTimer = 30
    end)
    -- the same food in the oven's own list, by a real click on the oven's button
    onWait(20, 900, function()
        if ZeD.NearbyLoot and ZeD.NearbyLoot.on and ZeD.NearbyLoot.on() then S.oneList = true; return true end
        for i, c in ipairs(RT.ww()._containers or {}) do if c.inventory == S.oven:getContainer() then S.at = i; return H.zone(RT.ww()._containerStrip, i) ~= nil end end
        return false
    end, function(ok) H.need(ok, "the oven has a button in the World window", #(RT.ww()._containers or {}) .. " containers") end)
    moveTo("the oven's button", function()
        if S.oneList then return H.quiet() end
        local st = RT.ww()._containerStrip
        local z = H.zone(st, S.at)
        if not z then return nil, nil, "no zone" end
        return st:getAbsoluteX() + z.x + math.floor(z.w / 2), st:getAbsoluteY() + z.y + math.floor(z.h / 2)
    end)
    on(2, function() if not S.oneList then H.down("L"); H.up("L") end end)
    onWait(5, 300, function() return S.oneList or RT.ww()._mainContent._inventory == S.oven:getContainer() end, function(ok)
        if not H.need(ok, "a click on the oven's button shows what is in it") then return end
        H.asList(RT.ww()._mainContent._inventory)
        H.move(H.quiet())
        S.seekPos = nil
    end)
    onWait(20, 300, function() return H.seek(RT.ww()._mainContent, S.pork) end, function(ok)
        if H.need(ok, "the food's row is in view") then H.hear(RT.ww()._mainContent) end
    end)
    on(60, function()
        -- (the list writes the food's state behind its name and cuts the end)
        local row, says = false, false
        for s in pairs(S.words) do
            if string.sub(s, 1, #S.pork:getDisplayName()) == S.pork:getDisplayName() then row = true end
            if string.find(s, S.w224.cooking, 1, true) then says = true end
        end
        Q.check(row and not says, "224 in the oven's list the food's row does not read Cooking (look at zqa_ow_oven_list)",
            "words: " .. H.allWords())
    end)
    shot("oven_list")

    -- ================================================================= S35: the fishing line on the tension meter
    -- (the game's own meter, put up with no fish on: its value set as the game's fishing sets it)
    part("S35 the line", function()
        S.meter = Fishing.ISTensionUI:new(S.p)
        S.meter:initialise()
        S.meter:addToUIManager()
        S.rodWas = ZeD.FishRod.draw
        ZeD.FishRod.draw = function(el, ox, oy, k, t)
            local r = { ox = ox, k = k, t = t, line = {} }
            local own = el.drawRect
            el.drawRect = function(e, x, y, w, h, a, cr, cg, cb)
                local pale = math.abs(cr - 0.914) < 0.002 and math.abs(cg - 0.902) < 0.002
                local hot = math.abs(cr - 1) < 0.002 and math.abs(cg - 0.541) < 0.002
                if pale or hot then r.line[#r.line + 1] = { x = x, y = y, w = w, h = h, hot = hot } end
                return own(e, x, y, w, h, a, cr, cg, cb)
            end
            local ok, drawn = pcall(S.rodWas, el, ox, oy, k, t)
            el.drawRect = nil
            if not ok then error(tostring(drawn)) end
            if el == S.meter then S.rod = r end
            return drawn
        end
        H.move(H.quiet())
    end)
    for _, c in ipairs({ { v = -0.6, key = "slack", what = "slack", hot = false }, { v = 0.4, key = "load", what = "under a load", hot = false }, { v = 0.95, key = "snap", what = "about to snap", hot = true } }) do
        on(5, function() S.meter:updateValue(c.v); S.rod = nil end)
        on(15, function()
            local r, gaps, wrong = S.rod, 0, 0
            if not H.need(r ~= nil and #r.line > 0, "the meter draws its line", "value " .. c.v) then return end
            for i, q in ipairs(r.line) do
                local b = r.line[i - 1]
                if b and not (b.x <= q.x + q.w and q.x <= b.x + b.w and b.y <= q.y + q.h and q.y <= b.y + b.h) then gaps = gaps + 1 end
                if q.hot ~= c.hot then wrong = wrong + 1 end
            end
            local last = r.line[#r.line]
            Q.check(gaps == 0 and wrong == 0 and last.x + last.w >= r.ox + 358 * r.k, "S35 the fishing line " .. c.what .. ": one line with no gap from the reel through every guide to the water, "
                .. (c.hot and "all of it pale red" or "none of it red") .. " (look at zqa_ow_line_" .. c.key .. ")",
                #r.line .. " pieces, " .. gaps .. " gaps, " .. wrong .. " of the wrong color, tension " .. tostring(r.t))
        end)
        shot("line_" .. c.key)
    end

    -- ================================================================= S35: the Place Item keys and the frame figures with the left column away
    -- (with -debug on the column never goes, for the Debug button is another's. Here that button is hidden and the column's own drawing is told
    -- that debug mode is off, for as long as it takes to go; what shows after that is what a player without debug mode has)
    S.OWN = { "mainHand", "offHand", "invBtn", "healthBtn", "craftingBtn", "buildBtn", "movableBtn", "searchBtn", "zoneBtn", "mapBtn", "movableTooltip", "movablePopup", "metaPopup", "mapPopup" }
    part("S35 the column", function()
        local e = getPlayerData(S.pn).equipped
        if not H.need(e ~= nil, "the game's left column") then return end
        local own = {}
        for _, k in ipairs(S.OWN) do if e[k] then own[e[k]] = true end end
        S.eq, S.eqOut = e, {}
        for _, ch in pairs(e.children or {}) do
            if not own[ch] and ch.getIsVisible and ch:getIsVisible() then ch:setVisible(false); S.eqOut[#S.eqOut + 1] = ch end
        end
        e._zedColKeep, e._zedColFrames, e._zedColHidden = nil, nil, nil
        local core, asked = getCore(), getCore
        local stand = setmetatable({}, { __index = function(_, k)
            if k == "getDebug" then return function() return false end end
            return function(_, ...) return core[k](core, ...) end
        end })
        e.prerender = function(el)
            getCore = function() return stand end
            local ok, err = pcall(ISEquippedItem.prerender, el)
            getCore = asked
            if not ok then error(tostring(err)) end
        end
    end)
    onWait(30, 400, function() return S.eq._zedColHidden == true and not S.eq:getIsVisible() end, function(ok)
        S.eq.prerender = nil
        H.need(ok, "the left column goes once nothing of another's is on it", "kept " .. tostring(S.eq._zedColKeep) .. ", " .. #S.eqOut .. " buttons hidden first")
    end)
    on(2, function()
        local sq = H.freeSq()
        local o = nil
        for _, n in ipairs({ "fixtures_counters_01_39", "fixtures_counters_01_37", "fixtures_counters_01_5" }) do if not o then o = H.tile(sq, n) end end
        if not H.need(o ~= nil, "a counter beside him to place a thing on") then return end
        S.onSq = sq
        ISInventoryPaneContextMenu.onPlaceItemOnGround({ H.make(S.p:getInventory(), "Base.Hammer") }, S.p)
        S.cursor = getCell():getDrag(S.pn)
        if not H.need(S.cursor ~= nil and S.cursor.isPlace3DCursor, "Place Item has the pointer (by its own call)") then return end
        S.cursor.drawPrompt = function(self, pn, ui)
            local own = ui.drawTextRight
            S.keysAt = {}
            ui.drawTextRight = function(u, s, x, y, ...)
                S.keysAt[#S.keysAt + 1] = { s = tostring(s), x = x + u:getAbsoluteX(), y = y + u:getAbsoluteY() }
                return own(u, s, x, y, ...)
            end
            local ok, err = pcall(ISPlace3DItemCursor.drawPrompt, self, pn, ui)
            ui.drawTextRight = nil
            if not ok then error(tostring(err)) end
            if not S.promptUi then
                S.promptUi = ui
                local text = ui.drawText
                ui.drawText = function(u, s, x, y, ...)
                    S.figures = { s = tostring(s), x = x + u:getAbsoluteX(), y = y + u:getAbsoluteY() }
                    return text(u, s, x, y, ...)
                end
            end
        end
        S.fpsWas = ISFPS.start
        ISFPS.start = false
        S.figures, S.keysAt = nil, nil
        print("ZEDQA KEY " .. getCore():getKey(KeybindId.DISPLAY_FPS))
    end)
    moveTo("the counter", function() return H.screenOf(S.onSq) end)
    onWait(10, 240, function() return ISFPS.start end, function(ok)
        S.fpsHow = ok and "the key" or "by its own switch: the key " .. getCore():getKey(KeybindId.DISPLAY_FPS) .. " did nothing"
        ISFPS.start = true
    end)
    on(60, function()
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local want = getText("IGUI_Place3DItem_Rotate", getKeyName(getCore():getKey(KeybindId.ROTATE_BUILDING)), getKeyName(42))
        local k, words, good = S.keysAt or {}, {}, false
        for _, r in ipairs(k) do
            words[#words + 1] = r.s .. " at " .. math.floor(r.x) .. "," .. math.floor(r.y)
            if r.s == want and math.abs(r.x - (sw - 30)) <= 1 and r.y > sh * 0.7 and r.y < sh - 20 then good = true end
        end
        Q.check(good and S.promptUi ~= S.eq and not S.eq:getIsVisible(), "S35 with the left column away the keys of Place Item stand at the lower right (look at zqa_ow_place_item: whole words, over nothing of ZeD's)", table.concat(words, "; "))
        local f = S.figures
        Q.check(f ~= nil and string.find(f.s, "^FPS") ~= nil and f.x >= 0 and f.x < sw * 0.2 and f.y >= 0 and f.y < sh * 0.5 and not S.eq:getIsVisible(),
            "S35 with the left column away the frame figures stand at the left edge (look at zqa_ow_place_item: five lines, all to be read)", f and (string.sub(f.s, 1, 8) .. " at " .. math.floor(f.x) .. "," .. math.floor(f.y) .. ", " .. tostring(S.fpsHow)) or "none drawn")
    end)
    shot("place_item")
end

-- ===================================================================== S10: the sharpness strip under a blade's condition
function H.wider(w, by)
    local right, want, mx = w:getX() + w:getWidth(), w:getWidth() + by, tonumber(w.maximumWidth) or 0
    if mx > 0 and want > mx then want = mx end
    if want > right then want = right end
    if want <= w:getWidth() then return false end
    S.wide = true
    w:setWidth(want)
    w:setX(right - w:getWidth())
    if w._anchorRightEdge ~= nil then w._anchorRightEdge = right end
    return true
end
-- the two bars of a thing's row, from the last drawing of it: its condition's, and the strip under it
function H.twoBars(c, it)
    local z, cond, strip = H.zone(c, it), nil, nil
    if not z then return nil end
    for _, b in ipairs(S.bars) do
        if b.y >= z.y and b.y < z.y + z.h then if b.label == S.edgeWord then strip = b else cond = b end end
    end
    return cond, strip, z
end
if not THAI then
    if not ZeD.ItemMore then
        step(2, function() Q.skip("S10 on this build", "1.1 has no sharpness strip: it came with 1.2") end)
    else
        part("S10", function()
            S.edgeWord = getText("Tooltip_weapon_Sharpness")
            S.knives = {}
            for _, n in ipairs({ "KitchenKnife", "HuntingKnife", "MeatCleaver", "Machete", "HandAxe", "Axe" }) do
                if #S.knives < 2 and H.freshKind({ n }) then
                    local it = H.make(S.p:getInventory(), "Base." .. n)
                    if it and it:hasSharpness() then
                        it:setSharpness(it:getMaxSharpness() * (#S.knives == 0 and 1 or 0.2))
                        S.knives[#S.knives + 1] = it
                    end
                end
            end
            if not H.need(#S.knives == 2, "two blades of kinds he has none of, one sharp and one blunt", #S.knives .. " of them") then return end
            RT.charTab("loot")
            H.asList(S.p:getInventory())
            H.clear(RT.cw())
            H.move(H.quiet())
            S.cIn, S.seekPos, S.bars, S.tick = RT.cw()._mainContent, nil, {}, 0
            S.barWas = ZeD.Atoms.drawFillBar
            ZeD.Atoms.drawFillBar = function(panel, x, y, w, percent, graduated, fill, h, label, ...)
                if panel == S.cIn then
                    if #S.bars > 300 then S.bars = {} end
                    S.bars[#S.bars + 1] = { x = x, y = y, w = w, h = h or 0, p = percent, label = label }
                end
                return S.barWas(panel, x, y, w, percent, graduated, fill, h, label, ...)
            end
            H.hear(S.cIn)   -- (a list somebody listens to is drawn anew each time, not from what it kept)
        end)
        onWait(30, 1500, function()
            if S.cIn._showCond then return true end
            S.tick = S.tick + 1
            if S.tick % 20 == 0 and not H.wider(RT.cw(), ZeD.T.px(24)) then S.tick = -100000 end
            return false
        end, function(ok) H.need(ok, "the list is wide enough for its Status column", "the window at " .. RT.cw():getWidth() .. ", the list at " .. S.cIn:getWidth() .. ", the column ticked in ZeD setup " .. tostring(ZeD.Settings.listCol("cond"))) end)
        onWait(30, 400, function() return H.seek(S.cIn, S.knives[1]) and H.spotOf(S.cIn, S.knives[2]) ~= nil end, function(ok) H.need(ok, "both blades' rows are in view") end)
        on(20, function() S.bars = {} end)
        on(20, function()
            local bad, all = {}, {}
            for _, it in ipairs(S.knives) do
                local cond, strip, z = H.twoBars(S.cIn, it)
                local f = it:getSharpness() / it:getMaxSharpness()
                all[#all + 1] = it:getDisplayName() .. ": sharp " .. string.format("%.2f", f) .. ", strip " .. (strip and string.format("%.2f, %d high, %d wide", strip.p, strip.h, strip.w) or "none")
                    .. ", condition " .. (cond and string.format("%.2f", cond.p) or "none")
                if not (cond and strip and math.abs(strip.p - f) < 0.02 and strip.y >= cond.y + cond.h and strip.y + strip.h <= z.y + z.h and strip.w == cond.w and strip.h < cond.h) then bad[#bad + 1] = it:getDisplayName() end
            end
            Q.check(#bad == 0, "S10 a blade's row has a thin strip for its sharpness under its condition, full on the sharp one and one fifth on the blunt one (look at zqa_ow_sharpness" .. S.size
                .. ": the strip is not cut off by the row and does not touch the bar above it)", table.concat(all, "; ") .. ", the window at " .. RT.cw():getWidth())
            H.deaf()
        end)
        shot("sharpness")
    end
end

-- ===================================================================== S35: an oven's own window with many things in it, on the small screen
if not BIG and not THAI then
    S.MANY = { "Spoon", "Fork", "ButterKnife", "Pan", "Pot", "Bowl", "Mugl", "Plate", "RollingPin", "CuttingBoardPlastic", "Kettle", "Saucepan", "Tongs", "Whisk", "Ladle", "Spatula", "GridlePan",
        "BakingPan", "RoastingPan", "BakingTray", "TinOpener", "KitchenKnife", "BreadKnife", "Sponge", "Pencil", "Eraser", "Needle", "Candle" }
    function H.pop() local w = ZeD.StationPopout.get(S.pn); return w and w:isReallyVisible() and w or nil end
    function H.popout() for _, z in ipairs(RT.ww()._craftState and RT.ww()._craftState.zones or {}) do if z.type == "popout" then return z end end; return nil end
    part("S35 the oven's window", function()
        H.look(2)   -- (the window with the list is the Simple look's)
        S.oven = H.oven()
        local c = S.oven and S.oven:getContainer()
        if not H.need(c ~= nil, "an oven beside him") then S.oven = nil; return end
        for _, n in ipairs(S.MANY) do if getScriptManager():FindItem("Base." .. n) then c:AddItem("Base." .. n) end end
        ZeD.Stations.open(S.p, S.oven)
    end)
    onWait(20, 600, function() return RT.ww()._activeTab == "craft" and H.popout() ~= nil end, function(ok) H.need(ok, "the oven is open on the Craft tab with the button to its own window") end)
    on(10, function() end)
    moveTo("the button to its own window", function() return H.onDrawer(H.popout()) end)
    click("L")
    onWait(10, 300, function() return H.pop() ~= nil end, function(ok) if H.need(ok, "a click on it opens the oven's own window", H.at()) then H.hear(H.pop()); H.move(4, 4) end end)
    on(30, function()
        local w, n = H.pop(), S.oven:getContainer():getItems():size()
        local x, y, sw, sh = w:getX(), w:getY(), getCore():getScreenWidth(), getCore():getScreenHeight()
        Q.check(n >= 18 and x >= 0 and y >= 0 and x + w:getWidth() <= sw and y + w:getHeight() <= sh and w.state.scroll.visible == true,
            "S35 the window of an oven with " .. n .. " things in it fits the small screen and scrolls (look at zqa_ow_oven_window_top" .. S.size .. ": the title bar and its close box are whole, no words over each other)",
            "from " .. math.floor(x) .. "," .. math.floor(y) .. ", " .. math.floor(w:getWidth()) .. " by " .. math.floor(w:getHeight()) .. " of " .. sw .. " by " .. sh .. ", scrolls " .. tostring(w.state.scroll.visible))
    end)
    shot("oven_window_top")
    moveTo("the list in the oven's window", function()
        local w = H.pop()
        return w:getX() + w:getWidth() / 2, w:getY() + w.state._viewY + w.state._viewH - 24
    end)
    onWait(5, 900, function()
        local sc = H.pop() and H.pop().state.scroll
        if not sc or sc.scrollPos >= 0.999 then return true end
        S.turns = (S.turns or 0) + 1
        if S.turns % 15 == 1 then H.post("WHEEL -1 " .. S.mx .. " " .. S.my) end
        return false
    end, function() S.words = {} end)
    on(20, function()
        local w, items = H.pop(), S.oven:getContainer():getItems()
        local name = items:get(items:size() - 1):getDisplayName()
        local y = H.said(name)
        Q.check(w.state.scroll.scrollPos >= 0.999 and y ~= nil and y >= w.state._viewY and y <= w.state._viewY + w.state._viewH - 8,
            "S35 the wheel reaches the last thing in the oven's window, whole above the window's foot (look at zqa_ow_oven_window_end" .. S.size .. ")",
            name .. " drawn at " .. tostring(y) .. ", the list from " .. math.floor(w.state._viewY) .. " to " .. math.floor(w.state._viewY + w.state._viewH) .. ", scrolled to " .. string.format("%.2f", w.state.scroll.scrollPos))
        H.move(4, 4)
    end)
    shot("oven_window_end")
end

-- ===================================================================== S37: the Mark chip on an item's card, in Thai (1.2 only)
if THAI then
    part("S37", function()
        if not H.need(ZeD.ItemMarks ~= nil, "a build with the Mark chip (1.2)") then return end
        if ZeD.Settings.lite() then H.look(1) end
        local kind = H.freshKind({ "KitchenKnife", "HuntingKnife", "Hammer", "Saw", "Wrench" })
        if not H.need(kind ~= nil, "a kind he has none of") then return end
        S.thing = H.make(S.p:getInventory(), kind)
        RT.charTab("loot")
        H.asList(S.p:getInventory())
        H.clear(RT.cw())
        S.cIn, S.seekPos, S.chips = RT.cw()._mainContent, nil, {}
        S.chipWas = ZeD.Atoms.drawFlagChip
        ZeD.Atoms.drawFlagChip = function(panel, x, y, kindOf, lit, glyph, label, rect, compact, opts)
            local w = S.chipWas(panel, x, y, kindOf, lit, glyph, label, rect, compact, opts)
            if panel == RT.cw()._itemCard then S.chips[kindOf] = { x = x, y = y, w = w, lit = lit, label = tostring(label), compact = compact == true } end
            return w
        end
    end)
    onWait(20, 500, function() return H.seek(S.cIn, S.thing) end, function(ok) H.need(ok, "the thing's row is in view") end)
    moveTo("its row", function() return H.spotOf(S.cIn, S.thing) end)
    click("L")
    onWait(10, 400, function() return RT.cw()._drawerItem == S.thing and S.chips.zedmark ~= nil end, function(ok)
        H.need(ok, "a click on its row opens its card with the Mark chip", "card on " .. tostring(RT.cw()._drawerItem and RT.cw()._drawerItem:getDisplayName()) .. ", " .. H.at())
        H.move(H.quiet())
        S.t = getTimestampMs()
    end)
    onWait(10, 300, function() return getTimestampMs() - S.t > 1500 end, function() S.chips = {} end)
    on(10, function()
        local card, t, over, right = RT.cw()._itemCard, {}, 0, -1
        for _, k in ipairs({ "fav", "nocraft", "dispose", "zedmark" }) do
            local c = S.chips[k]
            if c then
                if c.x < right then over = over + 1 end
                right = c.x + c.w
                t[#t + 1] = k .. " " .. c.x .. " to " .. right .. (c.compact and " (icon alone)" or "")
            end
        end
        local m = S.chips.zedmark
        Q.check(m ~= nil and #t == 4 and over == 0 and right <= card:getWidth() and m.label ~= "Mark" and m.label ~= "UI_ZeD_Mark_Chip",
            "S37 in Thai the four chips stand side by side inside the card, the Mark chip with its Thai word (look at zqa_ow_thai_mark_chip: no box for a letter, no mark above or under a letter cut off, the word whole in its chip)",
            table.concat(t, ", ") .. "; the card is " .. card:getWidth() .. " wide, the word is " .. (m and #m.label or 0) .. " letters")
    end)
    shot("thai_mark_chip")
    moveTo("the Mark chip", function()
        local card, r = RT.cw()._itemCard, RT.cw()._itemCard._flagRects.zedmark
        return card:getAbsoluteX() + r.x + r.w / 2, card:getAbsoluteY() + r.y + r.h / 2
    end)
    on(30, function() end)
    shot("thai_mark_hint")
    click("L")
    onWait(5, 300, function() return ZeD.ItemMarks.allMine(S.p, { S.thing }) and S.chips.zedmark.lit == true end, function(ok)
        Q.check(ok, "S37 a click on the chip marks the thing and lights the chip (look at zqa_ow_thai_marked: the flag on its row too)", H.at())
        S.marked = true
        H.move(H.quiet())
    end)
    on(40, function() end)
    shot("thai_marked")
    step(2, function() if S.marked and ZeD.ItemMarks.allMine(S.p, { S.thing }) then ZeD.ItemMarks.toggle(S.p, { S.thing }) end; S.marked = nil end)
end

-- ===================================================================== S35: the Button map's labels after a change of the text size
local MM = ZeD.MainMenu
function H.paused() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
function H.esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
function H.textSize(key)
    local o = PZAPI.ModOptions:getOptions("ZeD_UI"):getOption("textSize")
    for i, k in ipairs(ZeD.Settings.sizeKeys) do if k == key then o.onChange(o, i) end end
end
-- the labels: how many, the tallest and widest, the room they all take, how many leave the box and how many lie over another
function H.labels()
    local f = MM.pauseOpts._padFig
    local n, out, over, wide, tall, room, all = 0, 0, 0, 0, 0, 0, {}
    for _, l in pairs(f and f.labs or {}) do
        n = n + 1
        wide, tall, room = math.max(wide, l.w), math.max(tall, l.h), room + l.w * l.h
        local b = f.box
        if l.x < b.x or l.y < b.y or l.x + l.w > b.x + b.w or l.y + l.h > b.y + b.h then out = out + 1 end
        for _, o in ipairs(all) do if l.x < o.x + o.w and o.x < l.x + l.w and l.y < o.y + o.h and o.y < l.y + l.h then over = over + 1 end end
        all[#all + 1] = l
    end
    return { n = n, out = out, over = over, wide = wide, tall = tall, room = room }
end
-- the Find field of Options' first page: on the screen and whole inside the window
function H.findShown()
    local w, f = MM.pauseOpts, MM.pauseOpts.find
    return f ~= nil and f:isVisible() and f:getX() >= 0 and f:getY() >= 0 and f:getX() + f:getWidth() <= w:getWidth() and f:getY() + f:getHeight() <= w:getHeight()
end
function H.findAt()
    local f = MM.pauseOpts.find
    return f and ("the field shown " .. tostring(f:isVisible()) .. ", at " .. math.floor(f:getX()) .. "," .. math.floor(f:getY()) .. " in the window, " .. math.floor(f:getWidth()) .. "x" .. math.floor(f:getHeight())) or "no field"
end
function H.says(l) return l.n .. " labels, widest " .. math.floor(l.wide) .. ", tallest " .. math.floor(l.tall) .. ", " .. l.out .. " out of the box, " .. l.over .. " over another" end
if BIG and not THAI then
    part("S35 the Button map", function()
        S.sizeWas = ZeD.currentSize
        S.sizeNew = (S.sizeWas == "large") and "small" or "large"
        H.esc()
    end)
    onWait(5, 300, H.paused, function(ok) H.need(ok, "the pause screen is up") end)
    on(20, function() MM.openOptions() end)
    onWait(5, 300, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) H.need(ok, "Options is up") end)
    on(20, function() MM.pauseOpts:openSub("pad") end)
    onWait(10, 300, function() return MM.pauseOpts.sub == "pad" and MM.pauseOpts._padFig ~= nil end, function(ok) H.need(ok, "the Button map is up") end)
    on(2, function()
        local f = MM.pauseOpts.find
        Q.check(f ~= nil and not f:isVisible(), "the Button map: the Find field of the first page is gone (look at zqa_ow_button_map_before: Test Controller and its pull-down whole)",
            f and ("shown " .. tostring(f:isVisible()) .. " at " .. math.floor(f:getAbsoluteX()) .. "," .. math.floor(f:getAbsoluteY())) or "no field")
    end)
    -- (punch 353, B11: Find stood on the other pages too, an empty box over their first line; 1.1.9 and 1.2.5 have that fault)
    on(2, function() MM.pauseOpts:closeSub() end)
    on(20, function()
        Q.check(H.findShown(), "353 B11 back on the first page of Options the Find field is there again, inside the window", H.findAt())
    end)
    on(2, function() MM.pauseOpts:openSub("sounds") end)
    on(20, function()
        Q.check(MM.pauseOpts.sub == "sounds" and not MM.pauseOpts.find:isVisible(), "353 B11 Game sounds: the Find field of the first page is gone (look at zqa_ow_game_sounds: no empty box over the page's first line)",
            "page " .. tostring(MM.pauseOpts.sub) .. ", " .. H.findAt())
    end)
    shot("game_sounds")
    on(2, function() MM.pauseOpts:closeSub() end)
    on(20, function() MM.pauseOpts._padFig = nil; MM.pauseOpts:openSub("pad") end)
    onWait(10, 300, function() return MM.pauseOpts.sub == "pad" and MM.pauseOpts._padFig ~= nil end, function(ok) H.need(ok, "the Button map is up again") end)
    shot("button_map_before")
    on(2, function() S.lab0 = H.labels(); H.textSize(S.sizeNew) end)
    -- (twenty frames, well under the second after which the labels are measured again whatever happened)
    on(20, function()
        local a, b = S.lab0, H.labels()
        local new = (S.sizeNew == "large" and b.room > a.room) or (S.sizeNew == "small" and b.room < a.room)
        Q.check(new and b.n == a.n and b.out == 0 and b.over == 0, "S35 the text size changed to " .. S.sizeNew .. " with the Button map open: its labels change at once, stay in their box and none lies over another (look at zqa_ow_button_map_before and _after: every line ends on its label and on its button)",
            S.sizeWas .. ": " .. H.says(a) .. "; " .. S.sizeNew .. ": " .. H.says(b))
    end)
    shot("button_map_after")
end

-- ===================================================================== the put-back
Q.mark()
Q.step(5, function()
    if S.sizeWas and ZeD.currentSize ~= S.sizeWas then H.textSize(S.sizeWas) end
end)
Q.step(20, function() if H.paused() and MM.pauseOpts.sub then MM.pauseOpts:closeSub() end end)
Q.waitFor(20, 600, function()
    if not H.paused() then return true end
    S.out = (S.out or 0) + 1
    if S.out % 50 == 1 then if MM.pauseOpts.confirm then MM.pauseOpts:discard() else H.esc() end end
    return false
end, function(ok) if S.sizeWas then Q.check(ok and ZeD.currentSize == S.sizeWas, "put back: the pause screen is closed and the text size is what it was", tostring(ZeD.currentSize)) end end)
Q.step(30, function()
    if not RT.isOpen() then RT.pairOpen() end
    H.tidy()
    H.post("FREE")
end)
Q.step(10, function()
    if S.marked and ZeD.ItemMarks.allMine(S.p, { S.thing }) then ZeD.ItemMarks.toggle(S.p, { S.thing }) end
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do if w then H.clear(w) end end
    if S.hands then S.p:setPrimaryHandItem(S.hands[1]); S.p:setSecondaryHandItem(S.hands[2]) end
    local md = S.p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "ow_items2") end
    ZEDQA_HOME("ow_items2")
end)
Q.step(5, function()
    if S.tabC then RT.charTab(S.tabC) end
    if S.tabW then RT.worldTab(S.tabW) end
    if S.pairWas == false then RT.pairShut() end
end)
Q.start()
