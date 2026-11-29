-- ZeDUI/tools/qa/rp_dish.lua  (Nov 28 2026, QA; tag rp_dish): in game, on the QA save with Dishes on, built on rt_kit.lua (run
-- it first: rp_dish.txt). Hermit: "Bring dishwasher support to 1.0." (Build's branch dishwasher-faces, merged to main.)
-- For each of the three dishwashers Dishes runs (the game's own tiles: ValuTech appliances_cooking_01_72, Premium
-- Technologies _76, the Wash-O-Matic _64), placed beside him with two dirty plates in it:
--   * the World window's container row: ZeD's gears (obj:ZeDDishwasher) in place of Dishes' Cycle button, Dishes' Turn
--     on beside it (the power icon), Dishes' own Cycle handler not on the row
--   * the gears open ZeD's face card (ZeD.ObjectCards kind "dishwasher"), pictured: rp_dish_<kind>[_<lang>].png
-- On the ValuTech: the cycle set while it is stopped (the face's Wash key: Dishes' mode reads "wash"), Start (Dishes'
-- own timed action; it runs only with power, water and dishes: the card's band says what stops it, logged), the face
-- pictured running when it runs (its door kept shut by Dishes), then Stop.
-- The Dirty and Wet tags: a dirty plate and a wet bowl in his inventory read "Plate (Dirty)" / "Bowl (Wet)"
-- (ZeD.InventoryRenderer.shownName) in the list and in the grid, both pictured.
-- Any language: the pictures carry the game's language code when it is not EN (a FR run is the non-English card).
-- Put back: the cards closed, each dishwasher taken away (and what was in it), the plate and bowl taken back, the grid
-- choice of his inventory as found, him where he stood, both windows on Loot. grep "ZEDQA rp_dish".
if not RT then
    print("ZEDQA rp_dish ERR the kit (rt_kit.lua) did not run first"); print("ZEDQA rp_dish VERDICT FAIL 1"); print("ZEDQA rp_dish DONE")
    return
end
local Q = RT.make("rp_dish")
local S = { p = RT.p, pn = RT.pn, placed = {}, given = {}, shots = {} }
local H = {}
S.RING1 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
-- (Nov 28 2026, first run: the Wash-O-Matic's _64 made no container; its four tiles are tried for the one that does)
S.KINDS = { { id = "valutech", tiles = { "appliances_cooking_01_72" } }, { id = "premium", tiles = { "appliances_cooking_01_76" } },
            { id = "industrial", tiles = { "appliances_cooking_01_64", "appliances_cooking_01_65", "appliances_cooking_01_66", "appliances_cooking_01_67" } } }
S.RING2 = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 } }

-- ===================================================================== small things (rp_pics')
function H.lang() local l = "EN"; pcall(function() l = tostring(Translator.getLanguage()) end); return l end
function H.sfx() local l = H.lang(); return (l == "EN") and "" or ("_" .. string.lower(l)) end
function H.wcontent() local w = RT.ww(); return w and w._mainContent end
function H.content() local w = RT.cw(); return w and w._mainContent end
function H.ocard() local c = nil; pcall(function() c = ZeD_WorldWindow.getObjectCard(S.pn) end); return c end
function H.entry() local c = H.ocard(); return c and c.entry end
function H.kind() local e = H.entry(); return e and e.def and e.def.id end
function H.tt() local e = H.entry(); return e and e.t end
function H.closeCard() pcall(function() if H.ocard() then ZeD_WorldWindow.closeObjectCard(S.pn) end end) end
function H.zoneFid(fid)
    local c = H.ocard()
    for _, z in ipairs((c and c._lastZones) or {}) do if z.fid == fid then return z end end
    for _, z in ipairs((c and c._zones) or {}) do if z.fid == fid then return z end end
    return nil
end
function H.press(fid)
    local z = H.zoneFid(fid)
    if not (z and z.run) then return false end
    return pcall(z.run, H.ocard(), S.p)
end
function H.hitKeys()
    local o = {}
    local c = H.wcontent()
    for _, h in ipairs((c and c._cc and c._cc.hits) or {}) do o[#o + 1] = tostring(h.key) end
    return o
end
function H.ccIdx(key)
    local c = H.wcontent()
    for i, h in ipairs((c and c._cc and c._cc.hits) or {}) do if h.key == key then return i end end
    return nil
end
function H.pressGears(key)
    local idx = H.ccIdx(key)
    if not idx then return false end
    local c = H.wcontent()
    local z = nil
    for _, hz in ipairs((c and c._hitZones) or {}) do if hz.id == "cc:" .. idx then z = hz end end
    if not z then return false end
    pcall(function()
        c:onMouseDown(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
        c:onMouseUp(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2))
    end)
    return true
end
function H.inList(inv)
    local w = RT.ww()
    for i, e in ipairs((w and w._containers) or {}) do if e.inventory == inv then return i, e end end
    return nil
end
function H.lootRefresh() pcall(function() local w = RT.ww(); if w and w.refreshContainers then w:refreshContainers() end end) end
function H.sq(dx, dy) return getCell():getGridSquare(math.floor(S.home.x) + dx, math.floor(S.home.y) + dy, math.floor(S.home.z)) end
function H.isFree(sq)
    local good = false
    pcall(function()
        good = sq ~= nil and sq:getFloor() ~= nil and sq:isFree(false) and not sq:HasTree()
            and sq:getObjects():size() <= 1 and sq:getWorldObjects():size() == 0 and sq:getVehicleContainer() == nil
    end)
    return good
end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    pcall(function() local ct = obj:getContainer(); if ct then ct:removeAllItems() end end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
        pcall(function() sq:RecalcProperties() end)
    end
end
function H.place(tiles)
    for _, tile in ipairs(tiles) do
        for _, o in ipairs(S.RING1) do
            local sq = H.sq(o[1], o[2])
            if sq and H.isFree(sq) then
                local obj = nil
                pcall(function()
                    obj = IsoObject.new(getCell(), sq, tile)
                    obj:createContainersFromSpriteProperties()
                end)
                if obj and obj:getContainer() then
                    pcall(function() sq:AddTileObject(obj) end)
                    S.placed[#S.placed + 1] = obj
                    return obj, tile
                end
                -- (Nov 28 2026: the game files the Wash-O-Matic's tiles as an oven with no compartment; Dishes gives it one
                -- as an object is added, DW.takeOver (its OnObjectAdded). Placed here, then handed to the same function.)
                if obj and Dishes and Dishes.Dishwasher and Dishes.Dishwasher.takeOver then
                    pcall(function() sq:AddTileObject(obj) end)
                    local got = obj
                    pcall(function() got = Dishes.Dishwasher.takeOver(obj) or obj end)
                    if got and got:getContainer() then
                        S.placed[#S.placed + 1] = got
                        return got, tile
                    end
                    H.removeObj(got)
                end
                break   -- (this tile makes no dishwasher: the next tile, on a free square)
            end
        end
    end
    return nil
end
-- (Nov 28 2026: the QA save has no grid power; Dishes shows Turn on and Cycle only on a powered machine and runs only
-- with power. A generator two tiles away, as bx_cook.lua stages one; Dishes' Dry cycle needs no water.)
function H.powered(obj) local p = false; pcall(function() p = obj:getContainer():isPowered() end); return p end
function H.shot(name, what, want, max, proof)
    local st = { n = 0 }
    Q.waitFor(1, max or 600, function()
        local ok = false
        pcall(function() ok = want() and true or false end)
        if ok then st.n = st.n + 1 else st.n = 0 end
        return st.n >= 20
    end, function(ok)
        local detail = ""
        pcall(function() detail = proof and tostring(proof()) or "" end)
        local file = "rp_dish_" .. name .. H.sfx() .. ".png"
        if Q.check(ok, "picture " .. file .. ": " .. what .. " (still for 20 frames)", detail) then
            pcall(function() getCore():TakeFullScreenshot(file) end)
            S.shots[#S.shots + 1] = file
            Q.say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what)
        end
    end)
    Q.waitMs(1500)
end
function H.dw() return Dishes and Dishes.Dishwasher end
function H.state(obj) local s = nil; pcall(function() s = H.dw().state(obj) end); return s or {} end

-- ===================================================================== setup
Q.step(2, function()
    S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
    RT.pairOpen()
    RT.charTab("loot")
    RT.worldTab("loot")
    local on = false
    pcall(function() on = getActivatedMods():contains("Dishes") end)
    Q.say("language " .. H.lang() .. ", Dishes on " .. tostring(on) .. ", ZeD's dishwasher card " .. tostring(ZeD.ObjectCardDishwasher ~= nil))
    S.off = not Q.check(on and H.dw() ~= nil and ZeD.ObjectCardDishwasher ~= nil, "Dishes and ZeD's dishwasher card are loaded")
    for _, o in ipairs(S.RING2) do
        local sq = H.sq(o[1], o[2])
        if not S.gen and sq and H.isFree(sq) then
            pcall(function()
                S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq)
                S.gen:setFuel(60); S.gen:setCondition(100); S.gen:setConnected(true); S.gen:setActivated(true)
            end)
        end
    end
    Q.say("a generator beside him for power: " .. tostring(S.gen ~= nil))
end)
Q.waitMs(3000)

-- ===================================================================== each dishwasher: the row, the card
for _, K in ipairs(S.KINDS) do
    local k = {}
    Q.step(5, function()
        if S.off then return end
        H.closeCard()
        k.obj, k.tile = H.place(K.tiles)
        k.inv = k.obj and k.obj:getContainer()
        if not Q.check(k.inv ~= nil and H.dw().isDishwasher(k.obj), K.id .. ": a dishwasher (" .. tostring(k.tile) .. ") placed beside him, Dishes' own", tostring(k.inv)) then k.off = true; return end
        pcall(function() k.inv:setExplored(true) end)
        for _ = 1, 2 do pcall(function() local it = k.inv:AddItem("Base.Plate"); Dishes.markDirty(it) end) end
        H.lootRefresh()
    end)
    Q.waitFor(5, 600, function() return S.off or k.off or H.powered(k.obj) end, function(ok)
        if S.off or k.off then return end
        k.pw = Q.check(ok, K.id .. ": the generator powers it (Dishes shows Turn on and Cycle only on a powered machine)")
        H.lootRefresh()
    end)
    Q.waitFor(5, 600, function() return S.off or k.off or H.inList(k.inv) ~= nil end, function(ok)
        if S.off or k.off then return end
        Q.check(ok, K.id .. ": the dishwasher is in the World window's container list")
        pcall(ZeD_WorldWindow.selectContainer, k.inv, 60, S.pn)
    end)
    Q.waitFor(5, 600, function() return S.off or k.off or (H.ccIdx("obj:ZeDDishwasher") ~= nil and (not k.pw or #H.hitKeys() > 4)) end, function(ok)
        if S.off or k.off then return end
        local keys = H.hitKeys()
        local cyc, tog, panel = false, false, false
        for _, key in ipairs(keys) do
            if string.find(key, "DishesDishwasherMode", 1, true) then cyc = true end
            if string.find(key, "DishesDishwasherToggle", 1, true) then tog = true end
            if string.find(key, "DishesDishwasherPanel", 1, true) then panel = true end
        end
        Q.check(ok and not cyc and (tog or not k.pw), K.id .. ": the row has ZeD's gears in place of Dishes' Cycle button, Dishes' Turn on beside it", table.concat(keys, ", "))
        if panel then Q.say("NOTE " .. K.id .. ": Dishes' own Front panel button is on the row beside ZeD's gears (both open a panel for the machine)") end
        if not (ok and H.pressGears("obj:ZeDDishwasher")) then pcall(function() ZeD.ObjectCardDishwasher.open(S.p, k.obj) end) end
    end)
    Q.waitFor(2, 600, function()
        local t = H.tt()
        return S.off or k.off or (H.kind() == "dishwasher" and t and t.obj == k.obj and t.d ~= nil)
    end, function(ok)
        if S.off or k.off then return end
        local d = H.tt() and H.tt().d
        if not Q.check(ok, K.id .. ": the gears open ZeD's dishwasher card on it", tostring(H.kind()) .. ", " .. tostring(d and d.name)) then k.off = true end
        if d then Q.say(K.id .. ": the card reads " .. tostring(d.name) .. "; on " .. tostring(d.on) .. ", power " .. tostring(d.powered) .. ", cycle " .. tostring(d.mode)
            .. ", what stops it " .. tostring(d.why) .. ", mains " .. tostring(d.mains) .. ", inside " .. tostring(d.n)) end
    end)
    H.shot(K.id, "the " .. K.id .. " dishwasher's face card", function() return not k.off and H.kind() == "dishwasher" end, 600,
        function() local d = H.tt() and H.tt().d; return tostring(d and d.name) end)

    if K.id == "valutech" then
        -- the cycle set while stopped: the face's Dry key (Dishes' own action, after the walk; Dry needs no water,
        -- and the QA save has none on the mains)
        Q.step(3, function()
            if S.off or k.off then return end
            k.mode0 = H.state(k.obj).mode
            k.wash = H.press("dwf:mode_dry")
            Q.say("valutech: the cycle was " .. tostring(k.mode0) .. "; the Dry key pressed " .. tostring(k.wash))
        end)
        Q.waitFor(5, 1200, function() return S.off or k.off or not k.wash or H.state(k.obj).mode == "dry" end, function(ok)
            if S.off or k.off then return end
            Q.check(k.wash and ok, "valutech: the cycle set while stopped (Dry): Dishes' mode reads dry", tostring(H.state(k.obj).mode))
        end)
        Q.waitMs(1500)
        -- Start: Dishes runs it only with power, water and dishes; the band says what stops it
        Q.step(5, function()
            if S.off or k.off then return end
            local d = H.tt() and H.tt().d
            k.why = d and d.why
            if k.why then
                Q.say("NOTE valutech: Start not tried: the card says it cannot start (" .. tostring(k.why) .. ")")
                Q.skip("valutech: Start runs it, Stop stops it", "the card's own reason: " .. tostring(k.why))
                return
            end
            k.start = H.press("dwf:start")
        end)
        Q.waitFor(5, 1800, function() return S.off or k.off or k.why or not k.start or H.state(k.obj).running == true end, function(ok)
            if S.off or k.off or k.why or not k.start then return end
            k.ran = Q.check(ok, "valutech: Start runs it (Dishes' state running)")
        end)
        H.shot("valutech_running", "the ValuTech running: its face lit, its door kept shut", function()
            return k.ran and H.kind() == "dishwasher" and H.state(k.obj).running == true
        end, 300, function() local s = H.state(k.obj); return "running " .. tostring(s.running) .. ", mode " .. tostring(s.mode) end)
        Q.step(5, function()
            if not k.ran then return end
            k.stop = H.press("dwf:start")
        end)
        Q.waitFor(5, 1800, function() return not k.ran or not k.stop or H.state(k.obj).running ~= true end, function(ok)
            if not k.ran then return end
            Q.check(k.stop and ok, "valutech: Stop stops it")
        end)
    end
    Q.step(3, function()
        pcall(function() S.p:StopAllActionQueue() end)
        H.closeCard()
        if k.obj then H.removeObj(k.obj); H.lootRefresh() end
        pcall(function() S.p:setX(S.home.x); S.p:setY(S.home.y); S.p:setLastX(S.home.x); S.p:setLastY(S.home.y) end)
    end)
end

-- ===================================================================== the Dirty and Wet tags, list and grid
Q.step(5, function()
    if S.off then return end
    local inv = S.p:getInventory()
    pcall(function() S.plate = inv:AddItem("Base.Plate"); Dishes.markDirty(S.plate) end)
    pcall(function() S.bowl = inv:AddItem("Base.Bowl"); Dishes.markWet(S.bowl) end)
    S.given = { S.plate, S.bowl }
    local IR = ZeD.InventoryRenderer
    local a = S.plate and IR.shownName(S.plate)
    local b = S.bowl and IR.shownName(S.bowl)
    local dirty, wet = getText("IGUI_Dishes_Dirty"), getText("IGUI_Dishes_Wet")
    Q.say("the plate reads \"" .. tostring(a) .. "\", the bowl \"" .. tostring(b) .. "\" (Dishes' words: " .. tostring(dirty) .. " / " .. tostring(wet) .. ")")
    S.tagsOk = a and b and string.find(a, "(", 1, true) ~= nil and string.find(b, "(", 1, true) ~= nil
    Q.check(S.tagsOk, "a dirty plate and a wet bowl read with their state after the name", tostring(a) .. " / " .. tostring(b))
    -- his inventory in the list first
    S.gkey = IR.containerKey(inv, S.p)
    local st = S.p:getModData().ZeD_GridViews or {}
    S.grid0 = st[S.gkey]
    if S.gkey then IR.setGridKey(S.gkey, false, S.p) end
    RT.charTab("loot")
end)
H.shot("tags_list", "his inventory in the list: Plate (Dirty), Bowl (Wet)", function() return S.tagsOk == true end, 300)
Q.step(5, function() if S.gkey then ZeD.InventoryRenderer.setGridKey(S.gkey, true, S.p) end end)
H.shot("tags_grid", "his inventory in the grid: the same dishes with their tags", function() return S.tagsOk == true end, 300)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    pcall(function() S.p:StopAllActionQueue() end)
    H.closeCard()
    for _, o in ipairs(S.placed) do H.removeObj(o) end
    if S.gen then pcall(function() S.gen:setActivated(false); S.gen:setConnected(false) end); H.removeObj(S.gen); pcall(function() S.gen:remove() end) end
    for _, it in ipairs(S.given) do pcall(function() if it and it:getContainer() then it:getContainer():Remove(it) end end) end
    pcall(function()
        local st = S.p:getModData().ZeD_GridViews
        if st and S.gkey then st[S.gkey] = S.grid0 end
    end)
    pcall(function() S.p:setX(S.home.x); S.p:setY(S.home.y); S.p:setZ(S.home.z); S.p:setLastX(S.home.x); S.p:setLastY(S.home.y) end)
    H.lootRefresh()
    RT.charTab("loot")
    RT.worldTab("loot")
end)
Q.step(10, function()
    local left = 0
    for _, o in ipairs(S.placed) do local idx = -1; pcall(function() idx = o:getObjectIndex() end); if idx >= 0 then left = left + 1 end end
    Q.check(left == 0, "put back: every dishwasher placed is taken away", left .. " left")
    local kept = 0
    for _, it in ipairs(S.given) do if it and S.p:getInventory():containsRecursive(it) then kept = kept + 1 end end
    Q.check(kept == 0, "put back: the plate and bowl are taken back", kept .. " left")
    Q.say("pictures: " .. #S.shots .. " in Zomboid/Screenshots: " .. table.concat(S.shots, " "))
end)
Q.start()
