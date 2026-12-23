-- ZeDUI/tools/qa/fx_grave.lua  (Dec 22 2026, QA; tag fx_grave): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- The gravest findings of the hunt that no other script presses in the game (ZeDUI/qa/bughunt_20261222/mod_bugs_serious.md
-- and fixes_and_new.md). A sim stands for each of them out of the game; here they meet the real one.
--   c02-B1  Create zone: Create makes one zone and the drawing ends
--   c13-B1  an animal's card in a trailer draws, for more than the two seconds safe mode gives a broken page
--   c15-B1  Empty's question empties the thing it named, whatever a click puts on the left meanwhile
--   c36-B1  Messages: a press and a release some frames apart work a card's button and a band's button
--   c40-B1  the simple guide window: the same for Next
--   c38-B1  a notebook written in, locked and left keeps its words
--   c38-B2  a flyer opened while writing: the words are kept and no text field is left over the paper
--   N4      the admin's Edit item card: a press and a release some frames apart on Save save the new name and shut it
--   N15     a tab scrolled out of the strip's sight opens when its key or a button asks for it, in both windows
--   N2      the window menu over the pause page: a click on its row presses no button under it (in a pause: the last part)
-- It puts back: the hands, each thing given, the trailer and its animal, the zone, the message, the guide's page, the mouse.
if not RT then error("fx_grave: rt_kit.lua first") end
local Q = RT.make("fx_grave")
Q.maxMs = 240000
local S = { p = RT.p, pn = RT.pn, undo = {}, fake = { x = -1, y = -1, down = false } }
local H = {}
local P = { ok = true }

-- ===================================================================== parts, steps, what to put back (as fx_world.lua's)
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
function H.safe() return ZeD.Safe ~= nil and ZeD.Safe.on() == true end
function H.queueN()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return q and #q.queue or 0
end
function H.mouse(x, y, down)
    if not S.mouseOn then
        local gx, gy, gd = getMouseX, getMouseY, isMouseButtonDown
        getMouseX = function() return S.fake.x end
        getMouseY = function() return S.fake.y end
        isMouseButtonDown = function(b)
            if b == 0 then return S.fake.down == true end
            return gd(b)
        end
        S.mouseOn = true
        H.later("mouse", function() getMouseX, getMouseY, isMouseButtonDown = gx, gy, gd; S.mouseOn = nil end)
    end
    S.fake.x, S.fake.y, S.fake.down = x, y, down
end
function H.mid(r) return math.floor(r.x + r.w / 2), math.floor(r.y + r.h / 2) end

Q.step(1, function()
    ZEDQA_HOME("fx_grave")
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    ZEDQA_SPEED(1)
end)
Q.step(45, function()
    local gone = {}
    if not RT.ww() then gone[#gone + 1] = "the World window" end
    for _, k in ipairs({ "AnimalsTab", "MechTrailer", "MechanicsTab", "ObjectCards", "Messages", "MessagesWindow", "Guide", "Reader", "WindowMenu", "MainMenu" }) do
        if not ZeD[k] then gone[#gone + 1] = "ZeD." .. k end
    end
    if H.safe() then gone[#gone + 1] = "safe mode is on" end
    S.dead = #gone > 0
    Q.check(not S.dead, "set-up: the windows are up and the parts of the mod this presses are there", S.dead and table.concat(gone, ", ") or "all of them")
    if S.dead then return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    S.tabWas = RT.ww()._activeTab
    S.hand1, S.hand2 = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
    S.instWas = S.p:isTimedActionInstantCheat()
    S.had = {}
    local l = S.p:getInventory():getItems()
    for i = 0, l:size() - 1 do S.had[l:get(i)] = true end
end)

-- ===================================================================== c02-B1: Create zone
part(function()
    local AT = ZeD.AnimalsTab
    local function zones(name)
        local n, all = 0, DesignationZoneAnimal.getAllZones()
        for i = 0, all:size() - 1 do if all:get(i):getName() == name then n = n + 1 end end
        return n
    end
    step(2, function()
        local w = RT.ww()
        AT.switchSubmode(w, "ranch")
        if not RT.worldTab("animals") then ZeD_WorldWindow.openTab(S.pn, "animals") end
        H.later("draw", function() AT.endZoneDraw(); AT.switchSubmode(w, "ranch"); RT.worldTab("loot") end)
    end)
    waitFor(20, 300, function() return RT.ww()._activeTab == "animals" and RT.ww()._animalsAddZoneBtn ~= nil end, function(ok)
        if not need(ok, "c02-B1 set-up: the Animals tab has its Create zone button", tostring(RT.ww()._activeTab)) then return end
        AT.onClick(RT.ww(), H.mid(RT.ww()._animalsAddZoneBtn))
        local zc = RT.ww()._zoneCreate
        if not need(zc and zc.active, "c02-B1 set-up: the drawing begins", "it did not") then return end
        -- (four by four beside him, as a drag on the ground leaves it)
        local x, y = math.floor(S.p:getX()) + 2, math.floor(S.p:getY()) + 2
        zc.startX, zc.startY, zc.endX, zc.endY, zc.phase = x, y, x + 3, y + 3, "confirm"
        P.name = zc.name
        H.later("zone", function()
            local all = DesignationZoneAnimal.getAllZones()
            for i = all:size() - 1, 0, -1 do if all:get(i):getName() == P.name then DesignationZoneAnimal.removeZone(all:get(i), true) end end
        end)
    end)
    waitFor(5, 120, function() return RT.ww()._zoneConfirmYes ~= nil end, function(ok)
        if not need(ok, "c02-B1 set-up: the band asks with its Create button", "none drawn") then return end
        P.yes = RT.ww()._zoneConfirmYes
        AT.onClick(RT.ww(), H.mid(P.yes))
    end)
    step(10, function()
        local zc = RT.ww()._zoneCreate
        Q.check(zones(P.name) == 1 and not zc.active and ISWorldObjectContextMenu.disableWorldMenu ~= true,
            "c02-B1: Create makes one zone, the drawing ends and the right-click menu is back",
            zones(P.name) .. " zones of the name, drawing " .. tostring(zc.active) .. ", menu off " .. tostring(ISWorldObjectContextMenu.disableWorldMenu))
        local all, square = DesignationZoneAnimal.getAllZones(), "none"
        for i = 0, all:size() - 1 do if all:get(i):getName() == P.name then square = all:get(i):getW() .. " by " .. all:get(i):getH() end end
        Q.check(square == "4 by 4", "c02-B1: the zone is as large as the drawing", square)
    end)
end)

-- ===================================================================== c13-B1: an animal's card in a trailer
part(function()
    local MT, TR = ZeD.MechanicsTab, ZeD.MechTrailer
    step(5, function()
        P.asked = true
        ZEDQA_CAR_WAIT("Base.Trailer_Livestock", "fx_grave", function(v) P.v = v; P.done = true end,
            function(why) P.why = why or "no trailer ready"; P.done = true end, 6000)
    end)
    waitFor(5, 3600, function() return P.done end, function()
        if not need(P.v ~= nil, "c13-B1 set-up: an animal trailer beside him", tostring(P.why)) then return end
        H.later("trailer", function() ZEDQA_CAR_AWAY(P.v) end)
        local a = addAnimal(getCell(), math.floor(S.p:getX()) + 1, math.floor(S.p:getY()) + 1, 0, "hen", AnimalDefinitions.getDef("hen"):getBreeds():get(0))
        if not need(a ~= nil, "c13-B1 set-up: a hen", "none") then return end
        P.v:addAnimalInTrailer(a)
        ISVehicleMenu.onCheckAnimalInside(P.v, S.p)
    end)
    waitFor(10, 1800, function()
        local w = RT.ww()
        local s = w and MT.getState(w)
        local cur = s and s.vehicles and s.vehicles[s.idx or 1]
        return w._activeTab == "vehicle" and cur ~= nil and cur.id == P.v:getId() and P.v:getAnimals():size() > 0
    end, function(ok)
        if not need(ok, "c13-B1 set-up: the Vehicle tab is on the trailer with the hen in it", tostring(P.v:getAnimals():size()) .. " animals") then return end
        P.s = MT.getState(RT.ww())
        local real = TR.renderAnimal
        P.n, P.bad = 0, 0
        TR.renderAnimal = function(...)
            P.n = P.n + 1
            local r = { pcall(real, ...) }
            if not r[1] then P.bad = P.bad + 1; P.err = tostring(r[2]); error(r[2], 0) end
            return r[2]
        end
        H.later("render", function() TR.renderAnimal = real end)
        TR.openAnimal(RT.ww(), P.s, P.v:getAnimals():get(0))
    end)
    Q.waitMs(3500)
    step(2, function()
        Q.check(P.n > 10 and P.bad == 0 and P.s.view == "animal" and not H.safe(), "c13-B1: the hen's card draws for three and a half seconds and safe mode stays off",
            P.n .. " redraws, " .. P.bad .. " failed" .. (P.err and (", " .. P.err) or "") .. ", view " .. tostring(P.s.view) .. ", safe mode " .. tostring(H.safe()))
        TR.closeAnimal(RT.ww(), P.s)
    end)
end)

-- ===================================================================== c15-B1: Empty's question
part(function()
    local OC = ZeD.ObjectCards
    local function card() return ZeD_WorldWindow.getObjectCard(S.pn) end
    local function zoneOf(test)
        local c = card()
        for _, z in ipairs(c and c._zones or {}) do if z.fid and test(tostring(z.fid)) then return z end end
        return nil
    end
    local function press(z)
        local c = card()
        if not (c and z and z.run) then return false end
        if c.runZone then c:runZone(z) else OC.ownRun(c.entry, S.p, z.run, c, S.p) end
        return true
    end
    local function ids()
        local out = {}
        for _, z in ipairs(card() and card()._zones or {}) do out[#out + 1] = tostring(z.fid) end
        return table.concat(out, " ")
    end
    step(2, function()
        P.a, P.b = RT.give("Base.WaterBottle"), RT.give("Base.PetrolCan")
        local fa, fb = P.a and P.a:getFluidContainer(), P.b and P.b:getFluidContainer()
        if not need(fa and fb, "c15-B1 set-up: a water bottle and a gas can", tostring(fa) .. " " .. tostring(fb)) then return end
        fa:Empty(); fb:Empty()
        fa:addFluid(Fluid.Water, 0.5)
        fb:addFluid(Fluid.Petrol, 3)
        P.fa, P.fb = fa, fb
        S.p:setTimedActionInstantCheat(true)
        H.later("card", function() S.p:setTimedActionInstantCheat(S.instWas); ZeD_WorldWindow.closeObjectCard(S.pn) end)
        need(OC.open(S.p, "fluid", { container = ISFluidContainer:new(fa), source = true }), "c15-B1 set-up: the fluid card opens on the bottle", "it did not")
    end)
    waitFor(20, 300, function() return zoneOf(function(f) return f == "oc:verb:empty" end) ~= nil end, function(ok)
        if not need(ok, "c15-B1 set-up: the card has its Empty button", ids()) then return end
        press(zoneOf(function(f) return f == "oc:verb:empty" end))
    end)
    step(10, function()
        local c = card()
        if not need(c and c._confirm ~= nil, "c15-B1 set-up: Empty asks first", ids()) then return end
        P.asked = c._confirm.text
        -- a click on the gas can's From, under the question: its rows carry the item's own id
        local key = "i" .. tostring(P.b:getID())
        local z = zoneOf(function(f) return string.find(f, key, 1, true) ~= nil and string.find(string.lower(f), "from", 1, true) ~= nil end)
        P.ids = ids()
        if z then press(z)
        else   -- (no such button under the question any more: then the can is put on the left by hand, as the click did)
            P.noFrom = true
            c.entry.t.from = ISFluidContainer:new(P.fb)
            c.entry.t._refreshT = OC.REFRESH
        end
    end)
    step(15, function()
        local yes = zoneOf(function(f) return f == "confirm:yes" or f == "oc:confirm:yes" or f == "oc:yes" end)
        P.still = card() and card()._confirm ~= nil
        if P.still and not need(yes ~= nil, "c15-B1 set-up: the question has its own button", ids()) then return end
        if P.still then press(yes) end
    end)
    waitFor(30, 300, function() return H.queueN() == 0 end, function()
        Q.check(math.abs(P.fb:getAmount() - 3) < 0.01, "c15-B1: with the bottle named in the question, the gas can keeps its gas",
            "asked \"" .. tostring(P.asked) .. "\", question still up after the click " .. tostring(P.still) .. ", the can holds " .. string.format("%.2f", P.fb:getAmount()) .. " of 3.00, the bottle "
            .. string.format("%.2f", P.fa:getAmount()) .. (P.noFrom and ", no From button under the question" or ""))
    end)
end)

-- ===================================================================== c36-B1: Messages by the mouse
part(function()
    local MS, St = ZeD.Messages, ZeD.Settings or {}
    local SRC = "ZeD QA test mod"
    step(5, function()
        local catch, toast = St.messagesCatchOption, St.messagesToastOption
        local c0, t0 = catch and catch:getValue(), toast and toast:getValue()
        local pop0 = MS.popupsFor(SRC)
        local toasts0 = {}
        for _, t in ipairs(MS.toasts or {}) do toasts0[#toasts0 + 1] = t end
        P.calls = 0
        if catch then catch:setValue(2) end
        if toast then toast:setValue(2) end
        if pop0 then MS.setPopups(SRC, false) end
        H.later("messages", function()
            MS.clear(SRC)
            if P.win then P.win:close() end
            MS.toasts = toasts0
            if pop0 then MS.setPopups(SRC, true) end
            if c0 then catch:setValue(c0) end
            if t0 then toast:setValue(t0) end
        end)
        MS.qaSource = SRC
        local my = P
        local note = ISModalDialog:new(0, 0, 300, 150, "QA: a note from another mod.", false, {}, function() my.calls = my.calls + 1 end, S.pn)
        note:initialise()
        note:addToUIManager()
        MS.qaSource = nil
        P.win = ZeD.MessagesWindow.open(S.pn, SRC)
    end)
    waitFor(20, 200, function() return P.win and P.win._g and #P.win._g.btns == 1 end, function(ok)
        if not need(ok, "c36-B1 set-up: the Messages window shows the note with its button", tostring(P.win and P.win._g and #P.win._g.btns)) then return end
        P.x, P.y = H.mid(P.win._g.btns[1])
        P.win:onMouseDown(P.x, P.y)
    end)
    step(6, function() P.win:onMouseUp(P.x, P.y) end)
    step(6, function()
        Q.check(P.calls == 1, "c36-B1: a press and a release six frames later on the card's button run it once", P.calls .. " calls")
        local b
        for _, f in ipairs(P.win._g.foot) do if string.find(tostring(f.id), "pop", 1, true) then b = f end end
        P.b = b
        if not need(b ~= nil, "c36-B1 set-up: the band has its Pop-ups button", tostring(#P.win._g.foot) .. " buttons") then return end
        P.pop = MS.popupsFor(SRC)
        P.x, P.y = H.mid(b)
        P.win:onMouseDown(P.x, P.y)
    end)
    step(6, function() P.win:onMouseUp(P.x, P.y) end)
    step(6, function()
        Q.check(MS.popupsFor(SRC) ~= P.pop, "c36-B1: the same on the band's Pop-ups button turns it", tostring(P.pop) .. " to " .. tostring(MS.popupsFor(SRC)))
        MS.setPopups(SRC, P.pop)
    end)
end)

-- ===================================================================== c40-B1: the simple guide by the mouse
part(function()
    step(5, function()
        P.win = ZeD.Guide.openWindow(S.pn)
        H.later("guide", function() if P.win then P.win:close() end end)
    end)
    waitFor(20, 200, function() return P.win and P.win._g and P.win._g.foot and #P.win._g.foot >= 2 end, function(ok)
        if not need(ok, "c40-B1 set-up: the simple guide window is up with its band", tostring(P.win and P.win._g ~= nil)) then return end
        local n
        for _, f in ipairs(P.win._g.foot) do if f.id == "next" then n = f end end
        if not need(n ~= nil, "c40-B1 set-up: the band has Next", tostring(#P.win._g.foot)) then return end
        P.was = P.win.sel
        P.x, P.y = H.mid(n)
        P.win:onMouseDown(P.x, P.y)
    end)
    step(6, function() P.win:onMouseUp(P.x, P.y) end)
    step(6, function()
        Q.check(P.win.sel ~= P.was, "c40-B1: a press and a release six frames later on Next turn to the next topic", tostring(P.was) .. " to " .. tostring(P.win.sel))
        P.win.sel = P.was
    end)
end)

-- ===================================================================== c38: the notebook
local function partNote(id, back, during, after)
    part(function()
        step(2, function()
            P.words = "QA wrote " .. id
            P.book, P.pen = RT.give("Base.Notebook"), RT.give("Base.Pencil")
            if not need(P.book and P.pen, id .. " set-up: a notebook and a pencil", tostring(P.book)) then return end
            ISInventoryPaneContextMenu.onWriteSomething(P.book, true, S.pn)
            H.later("write", function()
                ISTimedActionQueue.clear(S.p)
                local w = ZeD.Reader.get(S.pn)
                if w and w:getIsVisible() then w:close() end
            end)
        end)
        waitFor(5, 900, function()
            local w = ZeD.Reader.get(S.pn)
            return w ~= nil and w:getIsVisible() and w.mode == "notebook" and w.item == P.book
        end, function(ok)
            if not need(ok, id .. " set-up: ZeD's notebook opens to write", tostring(H.queueN()) .. " actions queued") then return end
            P.w = ZeD.Reader.get(S.pn)
        end)
        step(30, function() P.w.nbEntry:setText(P.words) end)
        step(10, function() during() end)
        waitFor(20, 300, function() return after == nil or after() end, function()
            local w = P.w
            -- (Back leaves the notebook as it was, by design: only what Lock saved is there after it. Done writes)
            if w:getIsVisible() and w.mode == "notebook" then if back then w:endWriting() else w:done() end end
        end)
        step(20, function()
            local got = tostring(P.book:seePage(1))
            Q.check(got == P.words, id .. ": the words written are on the notebook's page", "wrote \"" .. P.words .. "\", the page has \"" .. got .. "\", locked by " .. tostring(P.book:getLockedBy()))
        end)
    end)
end
partNote("c38-B1", true, function()
    P.w:toggleLock()
    Q.check(P.book:getLockedBy() ~= nil, "c38-B1 set-up: Lock locks it", tostring(P.book:getLockedBy()))
end)
partNote("c38-B2", false, function()
    -- a flyer with a picture of its own, as the Journal's Open full and a pin on the map open one
    local media
    for _, ft in ipairs({ "Base.Flier", "Base.Newspaper", "Base.Brochure" }) do
        if not media then
            local it = RT.give(ft)
            if it and it:getModData().printMedia then media = it end
        end
    end
    if not need(media ~= nil, "c38-B2 set-up: a flyer, newspaper or brochure with print on it", "none given") then return end
    P.opened = ZeD.Reader.openPrint(S.p, media)
    P.media = media
end, function()
    if P.said then return true end
    local w = ZeD.Reader.get(S.pn)
    if not w then return false end
    P.said = true
    local over = w.mode ~= "notebook" and (w.nbEntry:getIsVisible() or w.nbTitle:getIsVisible())
    Q.check(P.opened and not over, "c38-B2: the paper opens with no text field left over it", "opened " .. tostring(P.opened) .. ", mode " .. tostring(w.mode) .. ", fields over it " .. tostring(over))
    local box = tostring(P.w.nbEntry:getText())
    Q.check(P.w.mode == "notebook" and P.w:getIsVisible() and box == P.words, "c38-B2: the notebook is still open behind the paper, with what was typed", "mode " .. tostring(P.w.mode) .. ", in the box \"" .. box .. "\"")
    local two = ZeD.Reader.beside and ZeD.Reader.beside[P.w.playerNum]
    if two and two:getIsVisible() then two:close() end
    return true
end)

-- ===================================================================== N4: the Edit item card by the mouse
part(function()
    local FC = ZeD.FormCard
    local function card() for c in pairs(FC.up) do if not c._done then return c end end return nil end
    local function hit(id) for _, h in ipairs(P.c._hits or {}) do if h.btn and h.btn.id == id then return h end end return nil end
    step(5, function()
        P.item = RT.give("Base.Plank")
        if not need(P.item ~= nil and card() == nil, "N4 set-up: a plank, and no card up", tostring(P.item)) then return end
        P.was = P.item:getName()
        H.later("edit item", function() local c = card(); if c then c:finish() end end)
        ZeD.MpLeftovers.openItemEditor(S.p, P.item)
        P.c = card()
        need(P.c ~= nil, "N4 set-up: the card is up", tostring(P.c))
    end)
    waitFor(20, 200, function() return P.c._hits ~= nil and hit("save") ~= nil end, function(ok)
        if not need(ok, "N4 set-up: the card draws its Save button", tostring(P.c._hits and #P.c._hits)) then return end
        -- the name's own field: the one that reads as the plank's name does
        for i = 1, 12 do
            local ok2, t = pcall(P.c.text, P.c, "f" .. i)
            if ok2 and t == P.was and not P.f then P.f = "f" .. i end
        end
        local e = P.f and P.c._fields[P.f]
        if not need(e ~= nil and e.setText ~= nil, "N4 set-up: the card has the name in a field", tostring(P.f)) then return end
        e:setText("QA plank")
    end)
    step(10, function()
        P.x, P.y = H.mid(hit("save"))
        P.c:onMouseDown(P.x, P.y)
    end)
    step(6, function() P.c:onMouseUp(P.x, P.y) end)
    step(10, function()
        Q.check(P.c._done == true and P.item:getName() == "QA plank", "N4: a press and a release six frames later on Save save the name and shut the card",
            "shut " .. tostring(P.c._done) .. ", the name was " .. tostring(P.was) .. ", is " .. tostring(P.item:getName()))
    end)
end)

-- ===================================================================== N15: a tab out of the strip's sight
-- Each window twice: asked for by a key (the game tells of a key first, one nothing is bound to, and the tab is asked for in
-- the same frame, as a bound key's own handler does), and by a script alone, as another mod asks. In 1.2 a strip at rest
-- plays its last draw again until something is pressed (DrawTape.lua), so the two are not the same.
local sides = {}
for _, side in ipairs({
    { say = "Character", win = RT.cw, strip = RT.charStrip, open = function(id) return ZeD_CharacterWindow.openTab(S.pn, id) end, first = "equip" },
    { say = "World", win = RT.ww, strip = RT.worldStrip, open = function(id) return ZeD_WorldWindow.openTab(S.pn, id) end, first = "loot" },
}) do
    for _, key in ipairs({ true, false }) do
        local t = { key = key }
        for k, v in pairs(side) do t[k] = v end
        sides[#sides + 1] = t
    end
end
for _, side in ipairs(sides) do
    part(function()
        local what = "N15 (" .. side.say .. " window, " .. (side.key and "a key" or "a script") .. ")"
        step(10, function()
            local w = side.win()
            P.all = RT.tabs(side.strip())
            P.h = w:getHeight()
            if not need(#P.all >= 5, what .. " set-up: the strip offers its tabs", table.concat(P.all, ", ")) then return end
            local was = w._activeTab
            H.later("height", function() w:setHeight(P.h); RT.goTab(w, side.strip(), was) end)
            RT.goTab(w, side.strip(), P.all[1])
            w:setHeight(w.minimumHeight or ZeD.T.px(220))
        end)
        waitFor(20, 120, function() return #RT.tabs(side.strip()) < #P.all end, function(ok)
            local now = RT.tabs(side.strip())
            if #now >= #P.all then
                P.off = true
                Q.skip(what, "every tab still fits at the window's smallest height: " .. #now)
                return
            end
            local seen = {}
            for _, id in ipairs(now) do seen[id] = true end
            for _, id in ipairs(P.all) do if not seen[id] then P.id = id end end      -- (the farthest)
            P.seen = table.concat(now, ", ")
            -- (each change of the window on the way, a drawn frame at a time: which part of the way fails, if one does)
            local w, last, n = side.win(), nil, 0
            local t0, drawn, ticks = getTimestampMs(), 0, 0
            local function drew() drawn = drawn + 1 end
            local function ticked() ticks = ticks + 1 end
            local function look()
                n = n + 1
                local t = "tab " .. tostring(w._activeTab) .. ", drawer " .. tostring(w._drawerOpen) .. ", wanted " .. tostring(w._tabWant) .. ", scrolled " .. tostring(w._tabScrollOffset or w._actionTabScroll)
                    .. ", rolled up " .. tostring(w.windowShaded) .. ", in sight " .. table.concat(RT.tabs(side.strip()), " ")
                if t ~= last and n < 400 then last = t; Q.say(what .. " frame " .. n .. ", " .. (getTimestampMs() - t0) .. " ms, interface drawn " .. drawn .. ", ticks " .. ticks .. ": " .. t) end
            end
            Events.OnPreUIDraw.Add(drew)
            Events.OnTick.Add(ticked)
            Events.OnRenderTick.Add(look)
            H.later("look", function() Events.OnRenderTick.Remove(look); Events.OnTick.Remove(ticked); Events.OnPreUIDraw.Remove(drew) end)
            look()
            if side.key then triggerEvent("OnKeyPressed", Keyboard.KEY_F15 or 102) end
            P.said = side.open(P.id)
        end)
        waitFor(5, 90, function() return side.win()._activeTab == P.id end, function()
            Q.check(side.win()._activeTab == P.id, what .. ": a tab out of the strip's sight opens when it is asked for",
                "asked for " .. tostring(P.id) .. " with " .. P.seen .. " in sight, said " .. tostring(P.said) .. ", the tab now is " .. tostring(side.win()._activeTab))
        end)
    end)
end

-- ===================================================================== N2: the window menu over the pause page (last: it pauses)
part(function()
    local MM = ZeD.MainMenu
    local function up()
        local ms = MainScreen.instance
        return ms ~= nil and ms.inGame and ms:isVisible()
    end
    local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
    step(5, function()
        RT.pairShut()
        if not need(MM.pause ~= nil and not up(), "N2 set-up: the pause page is there and not up", tostring(up())) then return end
        H.later("pause", function() if up() then esc() end; RT.pairOpen() end)
        esc()
    end)
    waitFor(10, 300, function() return up() and MM.pause:isReallyVisible() and MM.pause._hits ~= nil and #MM.pause._hits > 3 end, function(ok)
        if not need(ok, "N2 set-up: Escape brings the pause page", tostring(up())) then return end
        -- (whatever a button under the menu would do, here it only counts: Save and quit is one of them)
        P.fired, P.t0 = {}, {}
        local my, real = P, MM.pause.prerender
        MM.pause.prerender = function(self, ...)
            local r = real(self, ...)
            for _, h in ipairs(self._hits or {}) do
                if h.fn and not h._qa then
                    local id = tostring(h.id)
                    h._qa = true
                    h.fn = function() my.fired[#my.fired + 1] = id end
                end
            end
            return r
        end
        H.later("hits", function() MM.pause.prerender = nil end)
        H.mouse(5, 5, false)
        ZeD.WindowMenu.open(MM.pause)
    end)
    waitFor(20, 200, function() local m = ZeD.WindowMenu.current; return m ~= nil and m._hitZones ~= nil and #m._hitZones > 3 end, function(ok)
        if not need(ok, "N2 set-up: the page's window menu is down", tostring(ok)) then return end
        -- a row of the menu that lies over a button of the page: the point both answer to
        local m = ZeD.WindowMenu.current
        for _, z in ipairs(m._hitZones) do
            if type(z.id) == "string" and string.find(z.id, "row:1:", 1, true) == 1 then
                local x, y = math.floor(m:getAbsoluteX() + z.x + z.w * 0.6), math.floor(m:getAbsoluteY() + z.y + z.h / 2)
                for _, h in ipairs(MM.pause._hits) do
                    if h.fn and not h.disabled and x >= h.x and x < h.x + h.w and y >= h.y and y < h.y + h.h then P.x, P.y, P.under, P.row = x, y, tostring(h.id), z.id end
                end
            end
        end
        need(P.x ~= nil, "N2 set-up: a row of the menu lies over a button of the page", #MM.pause._hits .. " buttons, " .. #m._hitZones .. " rows")
    end)
    Q.waitMs(300)
    step(2, function() H.mouse(P.x, P.y, false) end)
    Q.waitMs(250)
    step(1, function() H.mouse(P.x, P.y, true) end)
    Q.waitMs(250)
    step(1, function()
        H.mouse(P.x, P.y, false)
        local m = ZeD.WindowMenu.current
        if m then m:close() end      -- (the row's own work is not wanted here: the menu shuts as a chosen row shuts it)
    end)
    Q.waitMs(500)
    step(1, function()
        Q.check(#P.fired == 0, "N2: a click on the menu's row presses no button of the page under it", "under it " .. P.under .. ", pressed " .. (#P.fired == 0 and "none" or table.concat(P.fired, ", ")))
        P.fired = {}
        H.mouse(P.x, P.y, false)
    end)
    -- the other side: with the menu gone the same click does press it
    Q.waitMs(250)
    step(1, function() H.mouse(P.x, P.y, true) end)
    Q.waitMs(250)
    step(1, function() H.mouse(P.x, P.y, false) end)
    Q.waitMs(400)
    step(1, function()
        Q.check(P.fired[1] == P.under and #P.fired == 1, "N2 (guard): with the menu gone the same click presses the button there, once", "wanted " .. P.under .. ", pressed " .. table.concat(P.fired, ", "))
    end)
end)

-- ===================================================================== everything back
Q.mark()
Q.step(2, function()
    H.backAll()
    ZEDQA_SPEED(1)
    if S.dead or not S.had then return end
    ISTimedActionQueue.clear(S.p)
    S.p:setTimedActionInstantCheat(S.instWas)
    S.p:setPrimaryHandItem(S.hand1); S.p:setSecondaryHandItem(S.hand2)
    ZEDQA_LAYOUT_BACK(S.snap, "fx_grave")
    RT.worldTab(S.tabWas or "loot")
    if not S.pairWas then RT.pairShut() end
end)
Q.step(30, function()
    if S.dead then return end
    local ms = MainScreen.instance
    Q.check(not (ms and ms.inGame and ms:isVisible()) and not H.safe() and ISWorldObjectContextMenu.disableWorldMenu ~= true, "put back: no pause, no safe mode, the right-click menu on", "safe mode " .. tostring(H.safe()))
end)
Q.start()
