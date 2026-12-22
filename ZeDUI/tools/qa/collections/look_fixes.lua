-- ZeDUI/tools/qa/collections/look_fixes.lua  (Dec 22 2026, Build; tag lok; punch 324 and 327): the seven faults QA made
-- happen in the game, done again on the fixed code: the Messages and guide windows' clicks, a fluid card's question, the
-- animal zone's Create, a notebook locked, covered by a paper and cut short, a trailer animal's card. Pictures of each.
--   py -3 whole_run.py 0 --look look_fixes --wait          (with -debug: the zone, the trailer and the cow need it)
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local function shot(n) getCore():TakeFullScreenshot("look_fixes_" .. n .. ".png") end
local p = getPlayer()
local inv = p:getInventory()
local errs = function() return getLuaDebuggerErrorCount() end
local e0 = errs()
local X, MS, MT = {}, ZeD.Messages, ZeD.MechanicsTab
local function mid(b) return b.x + b.w / 2, b.y + b.h / 2 end
local function foot(w, id) for _, b in ipairs(w._g.foot) do if b.id == id then return b end end end
local down = nil
local function press(w, b) if not b then error("no such button") end local x, y = mid(b); w:onMouseDown(x, y); down = { w, x, y } end
local function letGo() local d = down; down = nil; d[1]:onMouseUp(d[2], d[3]) end
-- a real click on the fluid card: the mouse as the card polls it
local rD, rX, rY = isMouseButtonDown, getMouseX, getMouseY
local function cardDown(c, z)
    if not z then error("no such zone on the card") end
    local sx, sy = c:getAbsoluteX() + z.x + z.w / 2, c:getAbsoluteY() + z.y + z.h / 2
    getMouseX = function() return sx end; getMouseY = function() return sy end
    isMouseButtonDown = function(b) return b == 0 end
end
local function cardUp() isMouseButtonDown = function() return false end end
local function cardEnd() isMouseButtonDown, getMouseX, getMouseY = rD, rX, rY end
local function zone(id) for _, q in ipairs(X.card._zones) do if tostring(q.fid):find(id, 1, true) then return q end end end
local function amounts() return X.A:getFluidContainer():getAmount(), X.B:getFluidContainer():getAmount() end
local function asked() return X.card._confirm and tostring(X.card._confirm.text) or nil end
local steps = {}
local function st(ms, f, till) steps[#steps + 1] = { ms, f, till } end
local function cardClick(idf, after)
    st(300, function() cardDown(X.card, zone(idf())) end)
    st(150, cardUp)
    st(150, cardEnd)
    st(500, after)
end

-- the guide's window and Messages
st(500, function() X.g = ZeD.Guide.openWindow(0) end)
st(700, function() X.s0 = X.g.sel; press(X.g, foot(X.g, "next")) end)
st(120, letGo)
st(300, function() check(X.g.sel ~= X.s0, "the guide's Next moves on", tostring(X.s0) .. " to " .. tostring(X.g.sel)); shot("guide"); end)
st(700, function()
    X.g:close(); X.got = {}
    X.note = function(n) return MS.add("QA clicks", "mods", { k = "note", text = "Note " .. n, buttons = { { title = "Yes" } }, prompt = { press = function() X.got[#X.got + 1] = n end } }) end
    X.note("one"); X.w = ZeD.MessagesWindow.open(0, "QA clicks")
end)
st(700, function() press(X.w, X.w._g.btns[1]); X.note("two") end)
st(150, letGo)
st(150, function() check(#X.got == 0, "a card that moved under a held press is not answered", #X.got); press(X.w, X.w._g.btns[1]) end)
st(120, letGo)
st(200, function() check(X.got[1] == "two", "a message's own click answers it", X.got[1]); press(X.w, foot(X.w, "clear")) end)
st(120, letGo)
st(300, function() check(X.w.asking ~= nil and X.w.asking ~= false, "Delete asks first", X.w.asking); shot("messages") end)
st(700, function() MS.clear("QA clicks") end)
st(300, function() check(not X.w.asking, "the question goes with its source", X.w.asking); X.w:close() end)

-- the fluid card
st(300, function()
    RT.pairOpen()
    X.A, X.B = inv:AddItem("Base.WaterBottle"), inv:AddItem("Base.PetrolCan")
    local a, b = X.A:getFluidContainer(), X.B:getFluidContainer()
    a:Empty(); a:addFluid(Fluid.Water, 1.0); b:Empty(); b:addFluid(Fluid.Petrol, 5.0)
end)
st(800, function() ISFluidInfoUI.OpenPanel(p, ISFluidContainer:new(X.A:getFluidContainer())) end)
st(900, function() X.card = ZeD_WorldWindow.getObjectCard(0) end)
cardClick(function() return "oc:verb:empty" end, function() check(asked() ~= nil, "Empty asks about the bottle", asked()); shot("fluid_ask") end)
cardClick(function() return "fl:from:i" .. tostring(X.B:getID()) end, function()
    local a, b = amounts()
    check(asked() == nil and zone("oc:confirm:yes") == nil and a > 0.9 and b > 4.9, "another container picked: the question goes, nothing emptied", tostring(asked()) .. " " .. a .. " " .. b)
end)
cardClick(function() return "fl:from:i" .. tostring(X.A:getID()) end, function() end)
cardClick(function() return "oc:verb:empty" end, function() X.q = asked() end)
cardClick(function() return "oc:confirm:yes" end, function() end)
st(9000, function()
    local a, b = amounts()
    check(a < 0.01 and b > 4.9, "Yes empties the one it named", tostring(X.q) .. " | bottle " .. a .. " can " .. b)
    pcall(function() X.card:close() end)
end)

-- the notebook
st(500, function()
    inv:AddItem("Base.Pencil")
    X.n1, X.n2, X.n3 = inv:AddItem("Base.Notebook"), inv:AddItem("Base.Notebook"), inv:AddItem("Base.Notebook")
    X.fl = inv:AddItem("Base.Flier") or inv:AddItem("Base.Newspaper")
    X.fl:getModData().printMedia = X.fl:getModData().printMedia or "sunstarmotel"
    X.long = string.rep("a long page ", 200); X.n3:addPage(1, X.long)
    ISInventoryPaneContextMenu.onWriteSomething(X.n1, true, 0)
end)
st(3500, function() X.r = ZeD.Reader.get(0); X.r.nbEntry:setText("Meet at the river") end)
st(600, function() X.r:toggleLock(); X.r:endWriting() end)
st(1500, function() check(X.n1:seePage(1) == "Meet at the river" and X.n1:getLockedBy() ~= nil, "Lock then Back keeps the page", tostring(X.n1:seePage(1)) .. " | " .. tostring(X.n1:getLockedBy()))
    ISInventoryPaneContextMenu.onWriteSomething(X.n2, true, 0) end)
st(3500, function() X.r.nbEntry:setText("Half a page of notes") end)
st(600, function() ZeD.Reader.openPrint(p, X.fl) end)
st(1000, function() X.two = ZeD.Reader.beside[0]; check(X.r.mode == "notebook" and X.two and X.two:getIsVisible(), "a paper opens over the notebook", X.r.mode); shot("paper") end)
st(900, function() X.two:onKeyPress(Keyboard.KEY_ESCAPE) end)
st(700, function() check(not X.two:getIsVisible() and X.r:getIsVisible() and X.r.nbEntry:getText() == "Half a page of notes", "Escape puts the paper away, the words are there", X.r.nbEntry:getText()); shot("paper_gone") end)
st(900, function() ISTimedActionQueue.clear(p) end)
st(1500, function() check(X.n2:seePage(1) == "Half a page of notes" and not X.r:getIsVisible(), "writing cut short keeps the words", X.n2:seePage(1))
    ISInventoryPaneContextMenu.onWriteSomething(X.n3, true, 0) end)
st(3500, function() ISTimedActionQueue.clear(p) end)
st(1500, function() check(X.n3:seePage(1) == X.long, "a long page only looked at is whole", #tostring(X.n3:seePage(1)) .. " of " .. #X.long) end)

-- the animal zone
st(300, function() RT.pairOpen(); say("tab Animals " .. tostring(RT.worldTab("animals"))) end)
st(1500, function()
    local w, AT = RT.ww(), ZeD.AnimalsTab
    X.nz = DesignationZoneAnimal.getAllZones():size()
    AT.startZoneCreate(w)
    AT.gpMoveCursor(w, 3, 3); AT.gpConfirm(w); AT.gpMoveCursor(w, 5, 5); AT.gpConfirm(w)
    say("phase " .. tostring(w._zoneCreate.phase))
end)
st(900, function()
    shot("zone_ask")
    local w = RT.ww(); local z = w._zoneConfirmYes; local x, y = mid(z)
    for _ = 1, 2 do local ok, e = pcall(ZeD.AnimalsTab.onClick, w, x, y); if not ok then check(false, "Create", e) end end
end)
st(900, function()
    local n = DesignationZoneAnimal.getAllZones():size()
    check(n == X.nz + 1 and not RT.ww()._zoneCreate.active and not ISWorldObjectContextMenu.disableWorldMenu, "Create makes one zone and lets go",
        X.nz .. " to " .. n .. ", active " .. tostring(RT.ww()._zoneCreate.active) .. ", menu off " .. tostring(ISWorldObjectContextMenu.disableWorldMenu))
    shot("zone_made")
end)

-- the trailer's animal
st(900, function()
    local x, y = math.floor(p:getX()), math.floor(p:getY())
    for _, o in ipairs({ { 4, 6 }, { 6, 6 }, { 8, 4 }, { 3, 9 }, { 10, 8 } }) do
        local sq = getCell():getGridSquare(x + o[1], y + o[2], 0)
        if not X.tr and sq then local ok, v = pcall(addVehicleDebug, "Base.Trailer_Livestock", IsoDirections.N, nil, sq); if ok and v then X.tr = v end end
    end
    local def = AnimalDefinitions.getDef("cow")
    X.cow = addAnimal(getCell(), x + 1, y + 1, 0, "cow", def:getBreeds():get(0)); X.cow:addToWorld()
end)
st(1500, function() X.tr:addAnimalInTrailer(X.cow); p:setX(X.tr:getX() + 2.5); p:setY(X.tr:getY() + 0.5) end)
st(1500, function() MT.openFromAction(p, X.tr) end)
st(2500, function()
    X.s = RT.ww()._mech
    local row
    for k, z in pairs(X.s.byId) do if k:sub(1, 8) == "mech:an:" then row = z end end
    if not row then error("no animal row") end
    row.fn()
end)
st(5000, function()
    check(X.s.view == "animal" and not ZeD.Safe.on(), "the animal's card stays up, no safe mode", tostring(X.s.view) .. ", safe " .. tostring(ZeD.Safe.on()) .. ", lid band " .. tostring(X.s.byId["mech:openlid"] ~= nil))
    shot("animal")
end)
st(900, function() local b = X.s.byId["mech:openlid"]; if b then b.fn() end end)
st(8000, function() say("lid open " .. tostring(ZeD.MechTrailer.lidOpen(X.tr)) .. ", band gone " .. tostring(X.s.byId["mech:openlid"] == nil)); shot("animal_open") end)
st(900, function()
    check(errs() == e0, "no errors on the way", errs() - e0)
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local at, i, seen, tick = getTimestampMs(), 1, 0, nil    -- (seen: frames drawn since the last step; a 4K picture stops the game for longer than a step waits)
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); cardEnd(); say("DONE"); return end
    seen = seen + 1
    if getTimestampMs() - at < s[1] or seen < math.min(40, s[1] / 10) then return end
    seen = 0
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
