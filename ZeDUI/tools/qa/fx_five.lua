-- ZeDUI/tools/qa/fx_five.lua  (Dec 23 2026, QA; tag fx_five): Hermit's small calls of Dec 23 (punch 343) and two of 344, in the game.
--   filter    typed on one crate: another crate opened beside it is narrowed and keeps nothing; Clear with both up clears both (c08-B3)
--   car       a car window's card has no Open window and no Close window, standing beside the car and in its seat (c13-B4)
--   odds      First Aid 9 leaves the infection odds shut, First Aid 10 opens them, and the guide's page shows them (c29-B3)
--   loot      the World window shut on another tab opens on Loot (c43-B4)
--   words     a real right-click on food and on a sick crop: Treat Problem and Create are plain actions, Eat, Drink and Read as before
--   map       the mouse moved, then a trigger of the controller: the cross it zooms at shows (344)
--   oven      a full oven popped out of the Craft tab, Devices on Simple: Up from Bring it back leaves the button (344)
-- zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first. Pictures: zqa_fx_five_1_car.png, _2_seated.png, _3_odds.png, _4_map.png.
if not (RT and QAPAD) then error("fx_five: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_five")
Q.maxMs = 420000
local F, D, IR, IFL, ST = RT.focus(), ZeD.Input.Detector, ZeD.InventoryRenderer, ZeD.InvFilter, ZeD.Stations
local S = { p = RT.p, pn = RT.pn, undo = {}, crates = {}, dead = false }
local P, H = { ok = true }, {}
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then Q.check(false, "put back: " .. name, err) end
            return
        end
    end
end
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end
local function part(fn)
    Q.step(2, function() H.backAll(); P = { ok = not S.dead } end)
    fn()
end
local function run(fn, arg)
    local t = P
    t.ok, t.off = false, false
    fn(arg)
    t.ok = not t.off
end
local function step(n, fn) Q.step(n, function() if P.ok then run(fn) end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not P.ok or cond() end, function(ok) if P.ok then run(fn, ok) end end)
end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, what, detail)
    P.off = true
    return false
end
local function shot(n) getCore():TakeFullScreenshot("zqa_fx_five_" .. n .. ".png") end

-- ===================================================================== helpers
function H.wc() local w = RT.ww(); return w and w._mainContent end
function H.zoneStarts(c, pre)
    for _, z in ipairs(c and c._hitZones or {}) do if type(z.id) == "string" and string.sub(z.id, 1, #pre) == pre then return z end end
    return nil
end
-- the pointer and the Ctrl key stood in for while fn runs
function H.at(c, x, y, ctrl, fn)
    local ax, ay = c:getAbsoluteX() + x, c:getAbsoluteY() + y
    local gx, gy, gc = getMouseX, getMouseY, isCtrlKeyDown
    getMouseX, getMouseY, isCtrlKeyDown = function() return ax end, function() return ay end, function() return ctrl == true end
    local ok, e = pcall(fn)
    getMouseX, getMouseY, isCtrlKeyDown = gx, gy, gc
    if not ok then error(tostring(e)) end
end
function H.click(c, z)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    c._zedLastClick, c._emptyPress = nil, nil
    H.at(c, x, y, false, function() c:onMouseDown(x, y); c:onMouseUp(x, y) end)
end
function H.strip(inv, ctrl)
    local ww = RT.ww()
    local i = nil
    for k, c in ipairs(ww._containers or {}) do if c.inventory == inv then i = k end end
    for _, z in ipairs(i and ww._containerStrip and ww._containerStrip._hitZones or {}) do
        if z.id == i then
            local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
            H.at(ww._containerStrip, x, y, ctrl, function() ww._containerStrip:onMouseDown(x, y) end)
            return true
        end
    end
    return false
end
function H.sq(dx, dy) return getCell():getGridSquare(math.floor(S.p:getX()) + dx, math.floor(S.p:getY()) + dy, 0) end
S.NEAR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
function H.free(skip)
    for _, o in ipairs(S.NEAR) do
        local sq = H.sq(o[1], o[2])
        if sq and sq ~= skip and sq:getFloor() and sq:isFree(false) and not sq:HasTree() and sq:getSpecialObjects():size() == 0 and sq:getWorldObjects():size() == 0
            and sq:getVehicleContainer() == nil then return sq end
    end
    return nil
end
function H.take(o)
    for i = 0, o:getContainerCount() - 1 do o:getContainerByIndex(i):removeAllItems() end
    local sq = o:getSquare()
    if not sq then return end
    sq:transmitRemoveItemFromSquare(o)
    if o:getObjectIndex() >= 0 then sq:RemoveTileObject(o) end
end
function H.focused(w) local el = F.getFocusedElement(w); return el and el.id or nil end
function H.padOn(w)
    D.setLockedMode("gamepad")
    F.claimFocus(w)
    H.later("pad", function() F.releaseFocus(S.pn); D.setLockedMode(nil) end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_five")
    S.pairWas = RT.isOpen()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    RT.pairOpen()
end)
Q.waitFor(20, 300, function() return RT.ww() ~= nil and H.wc() ~= nil and RT.worldTab("loot") end, function(ok)
    S.dead = not ok
    Q.check(ok, "set-up: both windows are open, the World window on Loot")
    if S.snap and ok then RT.cw():setPinned(true); RT.ww():setPinned(true) end
end)

-- ===================================================================== the filter over two crates
local function shows(inv) local c = H.wc(); return c ~= nil and c._inventory == inv and #(RT.ww()._mcSelected or {}) == 0 and H.zoneStarts(c, "view:filter:") ~= nil end
local function saved(k) local t = S.p:getModData().ZeD_Filters; return t and t[k] end
local function filterWords()
    local f = H.wc()._zedFilter
    return "typed \"" .. tostring(f and f.q) .. "\", the first crate keeps " .. tostring(saved(P.ka)) .. ", the second " .. tostring(saved(P.kb)) .. ", " .. #(H.wc()._colStates or {}) .. " lists"
end
part(function()
    step(2, function()
        if not need(not ZeD.NearbyLoot.on(), "filter set-up: the World window lists containers one by one") then return end
        local my = P
        my.crates = {}
        H.later("crates", function()
            ZeD_WorldWindow.closeColumns(RT.ww())
            for _, o in ipairs(my.crates) do H.take(o) end
            local t = S.p:getModData().ZeD_Filters
            if t then t[my.ka or ""], t[my.kb or ""] = nil, nil end
            local f = H.wc()._zedFilter
            if f and f.open then IFL.toggleOpen(f) end
        end)
        for n = 1, 2 do
            local sq = H.free()
            if not need(sq ~= nil, "filter set-up: a free square for crate " .. n) then return end
            local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
            o:createContainersFromSpriteProperties()
            sq:AddTileObject(o)
            my.crates[n] = o
            local inv = o:getContainer()
            inv:setExplored(true)
            for _, ft in ipairs({ "Base.Nails", "Base.Nails", "Base.Plank", "Base.Fork", "Base.Pen" }) do inv:AddItem(ft) end
        end
        P.a, P.b = my.crates[1]:getContainer(), my.crates[2]:getContainer()
        P.ka, P.kb = IR.containerKey(P.a, S.p), IR.containerKey(P.b, S.p)
        IR.setGridKey(P.ka, false, S.p)
        IR.setGridKey(P.kb, false, S.p)
        P.word = string.lower(tostring(getItemNameFromFullType("Base.Plank")))
        if need(P.ka ~= P.kb, "filter set-up: each crate has a key of its own", tostring(P.ka)) then ZeD_WorldWindow.selectContainer(P.a, 200, S.pn) end
    end)
    waitFor(15, 900, function() return shows(P.a) end, function(ok) if need(ok, "filter set-up: the first crate is shown") then H.click(H.wc(), H.zoneStarts(H.wc(), "view:filter:")) end end)
    step(10, function()
        local f = H.wc()._zedFilter
        if not need(f and f.open and f.field, "filter set-up: the Filter button opens the bar") then return end
        f.field.input:setText(P.word)
        f.field.onFilter(f.field, P.word)
    end)
    step(10, function() need(saved(P.ka) ~= nil and saved(P.kb) == nil, "filter set-up: the first crate keeps what was typed", filterWords()); H.strip(P.b, true) end)
    waitFor(15, 600, function() return #(H.wc()._colStates or {}) == 2 end, function(ok) need(ok, "filter set-up: the second crate is beside it", filterWords()) end)
    step(10, function()
        local f = H.wc()._zedFilter
        Q.check(IFL.active(f) and saved(P.ka) ~= nil and saved(P.kb) == nil, "c08-B3 a crate opened beside a filtered one is narrowed, and keeps nothing itself", filterWords())
        ZeD_WorldWindow.closeColumns(RT.ww())
        ZeD_WorldWindow.selectContainer(P.b, 200, S.pn)
    end)
    waitFor(15, 900, function() return shows(P.b) end, function(ok)
        if not need(ok, "filter: the second crate alone") then return end
        Q.check(not IFL.active(H.wc()._zedFilter) and saved(P.ka) ~= nil, "c08-B3 the second crate alone is not filtered, the first keeps its own", filterWords())
        ZeD_WorldWindow.selectContainer(P.a, 200, S.pn)
    end)
    waitFor(15, 900, function() return shows(P.a) end, function(ok)
        if not need(ok, "filter: the first crate again") then return end
        Q.check(H.wc()._zedFilter.q == P.word, "c08-B3 (guard) the first crate opened again has its filter back", filterWords())
        H.strip(P.b, true)
    end)
    waitFor(15, 600, function() return #(H.wc()._colStates or {}) == 2 and H.zoneStarts(H.wc(), "view:fbar:clear") ~= nil end, function(ok)
        if need(ok, "filter: both again, with Clear in the bar", filterWords()) then H.click(H.wc(), H.zoneStarts(H.wc(), "view:fbar:clear")) end
    end)
    step(10, function()
        Q.check(not IFL.active(H.wc()._zedFilter) and saved(P.ka) == nil and saved(P.kb) == nil, "c08-B3 Clear with both up clears both", filterWords())
        ZeD_WorldWindow.closeColumns(RT.ww())
        ZeD_WorldWindow.selectContainer(P.a, 200, S.pn)
    end)
    waitFor(15, 900, function() return shows(P.a) end, function(ok) if need(ok, "filter: the first crate last") then Q.check(not IFL.active(H.wc()._zedFilter), "c08-B3 the filter does not come back after Clear", filterWords()) end end)
end)

-- ===================================================================== the World window opens on Loot
part(function()
    step(5, function()
        H.later("loot", function() RT.pairOpen(); RT.worldTab("loot") end)
        need(RT.worldTab("craft") and RT.ww()._activeTab == "craft", "loot set-up: the Craft tab is open", tostring(RT.ww()._activeTab))
    end)
    Q.waitMs(1500)   -- (the layout is written about once a second)
    step(1, function()
        local ws = S.p:getModData().ZeD_WinState and S.p:getModData().ZeD_WinState.world
        Q.check(type(ws) == "table" and ws.activeTab == nil and ws.drawerMode == nil and ws.drawerOpen == nil, "c43-B4 the remembered place of the World window holds no tab", tostring(ws and ws.activeTab))
        RT.pairShut()
    end)
    step(40, function() if need(not RT.isOpen(), "loot: both windows are shut") then RT.pairOpen() end end)
    step(60, function() Q.check(RT.isOpen() and RT.ww()._activeTab == "loot", "c43-B4 shut on Craft, the World window opens on Loot", tostring(RT.ww() and RT.ww()._activeTab)) end)
end)

-- ===================================================================== First Aid 10 and the infection odds
part(function()
    local function page(lv)
        S.p:setPerkLevelDebug(Perks.Doctor, lv)
        local r = ZeD.Finds.infectionPage()
        return ZeD.Finds.has("medical", S.p), r and #(r.rows or {}) or 0, r
    end
    step(2, function()
        local o = ZeD.Settings.hiddenFactsOption
        local lv, was, md = S.p:getPerkLevel(Perks.Doctor), o:getValue(), S.p:getModData()
        local finds = md.ZeD_Finds
        H.later("odds", function()
            S.p:setPerkLevelDebug(Perks.Doctor, lv)
            o:setValue(was)
            md.ZeD_Finds = finds
            local w = ZeD.Guide.windows and ZeD.Guide.windows[S.pn]
            if w and w:isReallyVisible() then w:close() end
            ZeD.GuideBook.close(S.pn)
        end)
        for v = 1, 2 do o:setValue(v); if not ZeD.Finds.always() then break end end
        md.ZeD_Finds = nil
        if not need(not ZeD.Finds.always(), "odds set-up: ZeD's hidden facts are found in the world, not always shown") then return end
        local has9, rows9 = page(9)
        local has10, rows10, r = page(10)
        Q.check(not has9 and rows9 < 3, "c29-B3 (guard) First Aid 9 with no book read leaves the infection odds shut", tostring(has9) .. ", " .. rows9 .. " rows")
        Q.check(has10 and rows10 == 3, "c29-B3 First Aid 10 opens the infection odds", tostring(has10) .. ", " .. rows10 .. " rows, " .. tostring(r and r.title))
        ZeD.Guide.open(S.pn, "SurvivalGuide_zombie_attacks_title")
    end)
    step(60, function() shot("3_odds") end)
    step(60, function() end)
end)

-- ===================================================================== the right-click words
local CTX = {}
function CTX.menu() local v = getPlayerContextMenu(S.pn); return v and v._zedMenu or nil end
function CTX.all(defs, out, seen)
    for _, d in ipairs(defs or {}) do
        if type(d) == "table" and not seen[d] then
            seen[d] = true
            if d.name and not d.heading then out[#out + 1] = { name = tostring(d.name), cat = tostring(d.category or "ACTION") } end
            CTX.all(d.children, out, seen)
        end
    end
    return out
end
function CTX.read()
    local m = CTX.menu()
    local defs = {}
    if m and m._levels then for _, r in ipairs(m._levels[1].rows or {}) do defs[#defs + 1] = r.def end
    elseif m and m._ctx then defs = m._ctx.items end
    return CTX.all(defs, {}, {})
end
function CTX.words(list) local t = {}; for _, d in ipairs(list) do t[#t + 1] = d.name .. " (" .. d.cat .. ")" end; return table.concat(t, ", ") end
-- every row whose name starts with word: they are all in group cat, and there is one
function CTX.stands(list, word, cat)
    local n, good = 0, true
    for _, d in ipairs(list) do
        if string.sub(string.lower(d.name), 1, #word) == string.lower(word) then n = n + 1; if d.cat ~= cat then good = false end end
    end
    return n > 0 and good
end
local function shut() local m = CTX.menu(); if m then m:close() end end
local function onItem(what, ft, look)
    step(3, function()
        shut()
        local it = RT.give(ft)
        if not need(it ~= nil, what .. " set-up: the thing is given", ft) then return end
        P.it = it
        if ft == "Base.WaterBottle" then 
            it:getFluidContainer():addFluid(FluidType.Water, 0.8)
            S.p:getStats():set(CharacterStat.THIRST, 0.3)   -- (the game offers Drink to someone thirsty)
        end
        ISInventoryPaneContextMenu.createMenu(S.pn, true, { it }, math.floor(getCore():getScreenWidth() / 2), math.floor(getCore():getScreenHeight() / 3))
    end)
    waitFor(2, 120, function() return CTX.menu() ~= nil end, function(ok)
        if not need(ok, what .. " set-up: its right-click menu is up", ft) then return end
        look(CTX.read())
        shut()
    end)
end
part(function()
    step(2, function()
        local o = ZeD.Settings.contextStyleOption
        local was = o:getValue()
        o:setValue(2)
        H.later("menu", function() shut(); o:setValue(was) end)
    end)
    onItem("words", "Base.Apple", function(l) Q.check(CTX.stands(l, getText("ContextMenu_Eat"), "USE"), "c04-B4 (guard) Eat on an apple is with the uses", CTX.words(l)) end)
    step(2, function() RT.give("Base.Cheese"); RT.give("Base.Lettuce") end)   -- (Create Sandwich wants something to put in it)
    onItem("words", "Base.BreadSlices", function(l)
        Q.check(CTX.stands(l, "Create", "ACTION") and CTX.stands(l, getText("ContextMenu_Eat"), "USE"), "c04-B4 Create on bread is a plain action, Eat with the uses", CTX.words(l))
    end)
    onItem("words", "Base.WaterBottle", function(l) Q.check(CTX.stands(l, getText("ContextMenu_Drink"), "USE"), "c04-B4 (guard) Drink on a bottle is with the uses", CTX.words(l)) end)
    onItem("words", "Base.Book", function(l) Q.check(CTX.stands(l, getText("ContextMenu_Read"), "USE"), "c04-B4 (guard) Read on a book is with the uses", CTX.words(l)) end)
    step(3, function()
        local ss = SFarmingSystem and SFarmingSystem.instance
        local sq = H.free()
        if not need(ss and sq, "words set-up: a square for a crop") then return end
        local md = sq:getModData()
        local day = md.plowDay
        ss:plow(sq)
        local pl = ss:getLuaObjectOnSquare(sq)
        H.later("crop", function()
            local q = ss:getLuaObjectOnSquare(sq)
            if q then ss:removePlant(q) end
            md.plowDay = day
        end)
        if not need(pl ~= nil, "words set-up: the ground is plowed") then return end
        local kind = nil
        for k in pairs(farming_vegetableconf.props) do if not kind or k == "Potatoes" then kind = k end end
        pl:seed(kind, 3)
        pl.aphidLvl = 5
        pl:saveData()
        RT.give("Base.GardeningSprayAphids")
        P.sq = sq
    end)
    step(40, function()
        local objs, l = {}, P.sq:getObjects()
        for i = 0, l:size() - 1 do objs[#objs + 1] = l:get(i) end
        ISWorldObjectContextMenu.createMenu(S.pn, objs, math.floor(getCore():getScreenWidth() / 2), math.floor(getCore():getScreenHeight() / 3), false)
    end)
    waitFor(2, 120, function() return CTX.menu() ~= nil end, function(ok)
        if not need(ok, "words set-up: the crop's right-click menu is up") then return end
        local l = CTX.read()
        Q.check(CTX.stands(l, getText("ContextMenu_Treat_Problem"), "ACTION"), "c04-B4 Treat Problem on a sick crop is a plain action", CTX.words(l))
        shut()
    end)
end)

-- ===================================================================== a full oven popped out, Up from Bring it back
part(function()
    local function craft() return RT.ww()._craftState end
    local function box(kind) for _, z in ipairs(craft() and craft().zones or {}) do if z.type == kind then return z end end; return nil end
    step(2, function()
        local look = ZeD.Settings.lookStyleOption
        local sq, spr = H.free(), getSprite("appliances_cooking_01_0")
        if not need(look and sq and spr, "oven set-up: a square, the oven's picture and the Devices row") then return end
        local was = look:getValue()
        look:setValue(2)
        local o = IsoStove.new(getCell(), sq, spr)
        o:createContainersFromSpriteProperties()
        sq:AddSpecialObject(o)
        if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
        H.later("oven", function()
            ZeD.StationPopout.close(S.p)
            ST.unbind(S.p)
            H.take(o)
            look:setValue(was)
            RT.worldTab("loot")
        end)
        for _ = 1, 45 do o:getContainer():AddItem("Base.Spoon") end
        ST.open(S.p, o)
    end)
    waitFor(10, 600, function() return RT.ww()._activeTab == "craft" and box("popout") ~= nil end, function(ok)
        if need(ok, "oven set-up: the oven is in the Craft tab, with the button to its own window") then craft().scroll:setScrollPos(0.02) end   -- (a little, so the button is still to be seen)
    end)
    step(20, function()
        P.was = craft().scroll.scrollPos
        local z = box("popout")
        if need(z ~= nil and P.was > 0, "oven set-up: its list is scrolled down", tostring(P.was)) then
            RT.ww()._drawerPanel:onMouseDown(math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2))
        end
    end)
    waitFor(5, 300, function() return ZeD.StationPopout.get(S.pn) ~= nil and ZeD.StationPopout.get(S.pn):isReallyVisible() and box("popin") ~= nil end, function(ok)
        if need(ok, "oven set-up: the oven is in its own window, Bring it back in the tab") then H.padOn(RT.ww()) end
    end)
    step(10, function()
        local el = F.focusWhere(RT.ww(), "worldTabContent", function(e) return e.id == "craft:a:popin" end)
        need(el ~= nil and H.focused(RT.ww()) == "craft:a:popin", "oven set-up: the controller is on Bring it back", tostring(H.focused(RT.ww())))
    end)
    step(5, function() RT.padDir("up", RT.ww()) end)
    step(5, function()
        local z = F.getFocusedZone(RT.ww())
        Q.check(H.focused(RT.ww()) ~= "craft:a:popin", "punch 344 Up from Bring it back leaves the button at the first press", "on " .. tostring(H.focused(RT.ww())) .. " in " .. tostring(z and z.zone))
    end)
end)

-- ===================================================================== the map: a trigger after the mouse
part(function()
    local MT = ZeD.MapsTab
    local function mapWords() return "controller in use " .. tostring(F.cuesVisible(S.pn)) .. ", the cross drawn " .. tostring(P.mp and P.mp._gpCursorLive) .. ", zoom " .. tostring(P.mp and P.mp.mapAPI:getZoomF()) end
    waitFor(5, 300, function() return RT.worldTab("maps") end, function(ok) if need(ok, "map set-up: the Maps tab is up") then P.win = RT.ww() end end)
    step(40, function()
        local win = P.win
        H.later("map", function() if win._mapPopout then MT.closePopout(win, true) end; RT.worldTab("loot") end)
        MT.openPopout(win)
    end)
    step(60, function()
        P.mp = P.win._worldMapPanel
        if not need(P.win._mapPopout and P.mp and P.mp:isReallyVisible(), "map set-up: the map is unfolded") then return end
        if not need(QAPAD.on(), "map set-up: the stand-in controller took the place of controller 0") then return end
        H.later("standin", QAPAD.off)
        D.setLockedMode("gamepad")
        H.later("mode", function() F.releaseFocus(S.pn); D.setLockedMode(nil) end)
        F.dispatchJoypadDir(P.win._mapPopout, "up")
    end)
    for _ = 1, 2 do
        step(10, function()
            local el = F.getFocusedElement(P.win._mapPopout)
            if not (el and el.isCanvasCursor) then F.dispatchJoypadDir(P.win._mapPopout, "down") end
        end)
    end
    step(10, function()
        local el = F.getFocusedElement(P.win._mapPopout)
        if not need(el and el.isCanvasCursor and F.cuesVisible(S.pn), "map set-up: the controller is on the map's cursor", mapWords()) then return end
        local gx, gy, x, y = getMouseX, getMouseY, getMouseX(), getMouseY()
        getMouseX, getMouseY = function() return x + 60 end, function() return y + 60 end
        H.later("mouse", function() getMouseX, getMouseY = gx, gy end)
    end)
    step(10, function()
        need(not F.cuesVisible(S.pn) and P.mp._gpCursorLive ~= true, "map set-up: the mouse moved puts the cross away", mapWords())
        P.zoom = P.mp.mapAPI:getZoomF()
        QAPAD.axis(5, 1)
    end)
    step(12, function()
        Q.check(F.cuesVisible(S.pn) and P.mp._gpCursorLive == true, "punch 344 the right trigger brings the map's cross back while it zooms", mapWords() .. ", it was " .. tostring(P.zoom))
        shot("4_map")
    end)
    step(30, function()
        QAPAD.up()
        Q.check(P.mp.mapAPI:getZoomF() > P.zoom, "punch 344 (guard) the trigger zooms the map in", mapWords() .. ", it was " .. tostring(P.zoom))
    end)
end)

-- ===================================================================== a car window's card, beside the car and in it
local VT = ZeD.MechanicsTab
local function mech() return RT.ww() and VT.getState(RT.ww()) end
local function card()
    local s, t = mech(), {}
    for _, z in ipairs(s and s.zones or {}) do if type(z.id) == "string" and string.sub(z.id, 1, 10) == "mech:verb:" then t[#t + 1] = string.sub(z.id, 11) end end
    return t
end
local function cardCheck(what, pic)
    step(2, function()
        local s = mech()
        s.card, s.cardScroll = P.part, 0
        P.asked = {}
        local was = ZeD.tr
        ZeD.tr = function(k, ...) P.asked[tostring(k)] = true; return was(k, ...) end
        H.later("tr", function() ZeD.tr = was end)
    end)
    step(30, function()
        H.back("tr")
        local t = card()
        local bad = P.asked.ContextMenu_Open_window or P.asked.ContextMenu_Close_window
        for _, id in ipairs(t) do if id == "openWindow" or id == "closeWindow" then bad = true end end
        Q.check(mech().card == P.part and #t > 0 and not bad, "c13-B4 " .. what .. ": the window's card has its buttons, and no Open window or Close window", P.part .. ": " .. table.concat(t, ", "))
        shot(pic)
    end)
    step(40, function() end)
end
part(function()
    step(2, function()
        local my = P
        ZEDQA_CAR_WAIT("Base.CarNormal", "fx_five", function(v)
            my.v, my.done = v, true
            H.later("car", function() RT.worldTab("loot"); ZEDQA_CAR_AWAY(v) end)
        end, function(why) my.why, my.done = why, true end, 6000)
    end)
    waitFor(5, 3600, function() return P.done == true end, function()
        if not need(P.v ~= nil, "car set-up: a car beside him", tostring(P.why)) then return end
        for i = 0, P.v:getPartCount() - 1 do
            local pt = P.v:getPartByIndex(i)
            local w = pt:getWindow()
            if not P.part and w and w:isOpenable() and not w:isDestroyed() and pt:getInventoryItem() then P.part = pt:getId() end
        end
        if need(P.part ~= nil, "car set-up: it has a window that opens") then ISVehicleMenu.onMechanic(S.p, P.v) end
    end)
    waitFor(30, 3600, function() return VT.isInspected(P.v) and RT.ww()._activeTab == "vehicle" end, function(ok) need(ok, "car set-up: the car is inspected, its tab open", tostring(RT.ww()._activeTab)) end)
    step(30, function() end)
    cardCheck("beside the car", "1_car")
    step(2, function()
        local ok, why = ZEDQA_CAR_ENTER(P.v, 0)
        need(ok, "car set-up: he sits in it", tostring(why))
    end)
    step(60, function() RT.pairOpen() end)
    waitFor(30, 600, function() return RT.isOpen() and RT.worldTab("vehicle") end, function(ok) need(ok and S.p:getVehicle() == P.v, "car set-up: seated, the Vehicle tab is open", tostring(RT.ww() and RT.ww()._activeTab)) end)
    step(30, function() end)
    cardCheck("in the seat", "2_seated")
end)

Q.mark()
Q.step(5, function() H.backAll(); QAPAD.off() end)
Q.step(20, function()
    Q.check(JoypadState.players[1] == nil and S.p:getVehicle() == nil and not RT.ww()._mapPopout, "put back: no controller, no car, the map folded", tostring(S.p:getVehicle()))
    if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_five") end
    if not S.pairWas then RT.pairShut() end
end)
Q.start()
