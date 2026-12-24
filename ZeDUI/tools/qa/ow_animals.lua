-- ZeDUI/tools/qa/ow_animals.lua  (Dec 23 2026, QA; tag ow_animals): IN GAME, single player, after zedqa_prelude.lua, zedqa_farm_spot.lua,
-- rt_kit.lua and fx_pad.lua (ow_animals.txt). Row S87 of the punch list: what no script had pressed, for want of a farm.
--   1  an animal trailer on the farm field: its lid by the Vehicle tab's button, a ewe put in by her Put in button, water and hay
--      given to her from her card, the lid shut again (MechTrailer.lua)
--   2  a feeding trough across a pen, opened from the Animals tab's own row: he walks up to it first and the card opens then
--      (ObjectCards.lua, OC.openNear: past the card's leash)
-- Every press goes through the drawer's own mouse handler, at the button's place. It puts back: the trailer, the ewe, the trough,
-- the pen, the things given, his hands, the windows and his place on the drag strip.
if not (RT and ZEDQA_FARM) then error("ow_animals: zedqa_farm_spot.lua and rt_kit.lua first") end
local Q = RT.make("ow_animals")
Q.maxMs = 280000
local S = { p = RT.p, pn = RT.pn, undo = {} }
local P, H = { ok = true }, {}

-- ===================================================================== parts, steps, what to put back (fx_grave.lua's)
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
local function r2(v) return string.format("%.2f", v or 0) end

function H.stand(x, y)
    S.p:setX(x); S.p:setY(y); S.p:setZ(0)
    S.p:setLastX(x); S.p:setLastY(y); S.p:setLastZ(0)
end
function H.queue() local q = ISTimedActionQueue.getTimedActionQueue(S.p); return q and q.queue or {} end
function H.kinds()
    local o = {}
    for _, a in ipairs(H.queue()) do o[#o + 1] = tostring(a.Type) end
    return #o > 0 and table.concat(o, ", ") or "nothing"
end
function H.shot(name) getCore():TakeFullScreenshot("zqa_ow_" .. name .. ".png") end

-- ---- the Vehicle tab's buttons
function H.ms() local w = RT.ww(); return w and ZeD.MechanicsTab.getState(w) or nil end
function H.z(id) local s = H.ms(); return s and s.byId and s.byId[id] or nil end
function H.ids(pre)
    local o, s = {}, H.ms()
    for _, z in ipairs(s and s.zones or {}) do if string.find(tostring(z.id), pre, 1, true) == 1 then o[#o + 1] = z.id .. (z.disabled and " (grey)" or "") end end
    return #o > 0 and table.concat(o, ", ") or "none"
end
-- a button wholly inside its column; when it is not, the column is scrolled toward it (true a frame later)
function H.sight(id)
    local s, z = H.ms(), H.z(id)
    if not z then return false end
    local c = z.clip
    if not c or (z.y >= c.y and z.y + z.h <= c.y + c.h) then return true end
    local d = z.y < c.y and (z.y - c.y - 4) or (z.y + z.h - c.y - c.h + 4)
    if s.view == "animal" or z.pane == "right" then s.cardScroll = math.max(0, (s.cardScroll or 0) + d) else s.scrollY = math.max(0, (s.scrollY or 0) + d) end
    return false
end
function H.press(id)
    local z = H.z(id)
    local w = RT.ww()
    w._drawerPanel:onMouseDown(math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2))
    if w._drawerPanel.onMouseUp then w._drawerPanel:onMouseUp(math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2)) end
end

-- ===================================================================== set-up
Q.step(1, function()
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    ZEDQA_SPEED(1)
end)
Q.step(45, function()
    local gone = {}
    if not (RT.ww() and RT.ww()._drawerPanel) then gone[#gone + 1] = "the World window" end
    for _, k in ipairs({ "AnimalsTab", "AnimalsAlertPoller", "MechTrailer", "MechanicsTab", "ObjectCards" }) do if not ZeD[k] then gone[#gone + 1] = "ZeD." .. k end end
    if not ZEDQA_FARM.zone then gone[#gone + 1] = "open ground (zedqa_farm_spot.lua found none)" end
    if ZeD.Safe and ZeD.Safe.on() then gone[#gone + 1] = "safe mode is on" end
    S.dead = #gone > 0
    Q.check(not S.dead, "set-up: he stands on the farm field with both windows up", S.dead and table.concat(gone, ", ") or (math.floor(S.p:getX()) .. "," .. math.floor(S.p:getY())))
    if S.dead then return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    ZEDQA_LAYOUT_DEFAULT("ow_animals")
    local z = ZEDQA_FARM.zone
    S.cx, S.cy = math.floor((z[1] + z[3]) / 2), math.floor((z[2] + z[4]) / 2)
    S.hand1, S.hand2 = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
end)

-- ===================================================================== 1. the trailer
part(function()
    local TR = ZeD.MechTrailer
    local function stat(k) return P.ewe:getStats():get(k) end
    step(2, function()
        local sq = getCell():getGridSquare(S.cx + 3, S.cy, 0)
        P.v = sq and addVehicleDebug("Base.Trailer_Livestock", IsoDirections.N, nil, sq) or nil
        if not need(P.v ~= nil, "trailer set-up: an animal trailer on the field", "none came") then return end
        ZEDQA_CAR_KEEP[P.v] = true
        H.later("trailer", function()
            for _ = 1, 5 do
                if P.v:getAnimals():size() == 0 then break end
                local o = P.v:removeAnimalFromTrailer(P.v:getAnimals():get(0))
                if o then o:removeFromWorld(); o:removeFromSquare() end
            end
            ZEDQA_CAR_KEEP[P.v] = nil
            ZEDQA_CAR_AWAY(P.v)
        end)
    end)
    waitFor(10, 900, function() return ZEDQA_CAR_READY(P.v) end, function(ok)
        if not need(ok, "trailer set-up: the trailer rests on the field", "its physics never woke") then return end
        local lid = P.v:getPartById("TrunkDoor") or P.v:getPartById("DoorRear") or P.v:getPartById("TrunkDoorOpened")
        if not need(lid and lid:getDoor(), "trailer set-up: the trailer has a lid", "no door part") then return end
        lid:getDoor():setLocked(false)
        lid:getDoor():setOpen(false)
        local at = P.v:getAreaCenter("AnimalEntry")
        P.bx, P.by = at:getX(), at:getY()
        H.stand(P.bx - 2.5, P.by + 1.5)
        local breed = AnimalDefinitions.getDef("ewe"):getBreeds():get(0)
        P.ewe = addAnimal(getCell(), math.floor(P.bx) + 1, math.floor(P.by) + 1, 0, "ewe", breed)
        if not need(P.ewe ~= nil, "trailer set-up: a ewe behind the trailer", "none came") then return end
        P.ewe:setCustomName("Dolly")
        P.ewe:getBehavior():setBlockMovement(true)
        H.later("ewe", function()
            H.back("trailer")   -- (with her in it, when she is)
            if P.ewe:isExistInTheWorld() then P.ewe:removeFromWorld(); P.ewe:removeFromSquare() end
        end)
        H.later("hands", function() ISTimedActionQueue.clear(S.p); S.p:setPrimaryHandItem(S.hand1); S.p:setSecondaryHandItem(S.hand2) end)
        P.bottle = RT.give("Base.WaterBottle")
        P.hay = RT.give("Base.HayTuft")
        RT.give("Base.Carrots")
        local fc = P.bottle and P.bottle:getFluidContainer()
        if not need(fc and P.hay, "trailer set-up: a bottle and hay in his bags", tostring(P.bottle) .. " " .. tostring(P.hay)) then return end
        fc:Empty()
        fc:addFluid(Fluid.Water, fc:getCapacity())
        P.full = fc:getAmount()
    end)
    step(60, function() ISVehicleMenu.onCheckAnimalInside(P.v, S.p) end)
    waitFor(10, 1500, function()
        local s = H.ms()
        local cur = s and s.vehicles and s.vehicles[s.idx or 1]
        return RT.ww()._activeTab == "vehicle" and cur ~= nil and cur.id == P.v:getId() and H.sight("mech:lid")
    end, function(ok)
        if not need(ok, "trailer: Check Animals opens the Vehicle tab on the trailer, with its lid's button", "tab " .. tostring(RT.ww()._activeTab) .. ", " .. H.ids("mech:lid")) then return end
        Q.check(not TR.lidOpen(P.v) and H.ids("mech:load:") == "none", "trailer: with the lid shut nothing can be put in", "lid open " .. tostring(TR.lidOpen(P.v)) .. ", Put in buttons " .. H.ids("mech:load:"))
        H.press("mech:lid")
    end)
    waitFor(5, 1800, function() return TR.lidOpen(P.v) and #H.queue() == 0 end, function(ok)
        if not need(ok, "trailer: the lid's button walks him to the back and opens the lid", "open " .. tostring(TR.lidOpen(P.v)) .. ", he is doing " .. H.kinds()) then return end
        Q.check(true, "trailer: the lid's button walks him to the back and opens the lid", "open")
        P.load = "mech:load:a" .. tostring(P.ewe:getAnimalID())
    end)
    waitFor(5, 600, function() local z = H.z(P.load); return z ~= nil and not z.disabled and H.sight(P.load) end, function(ok)
        if not need(ok, "trailer: the ewe behind it is listed with a Put in button that works", H.ids("mech:load:") .. ", " .. r2(P.v:getAreaDist("AnimalEntry", P.ewe)) .. " tiles from the back") then return end
        P.n = P.v:getAnimals():size()
        H.shot("trailer_1_load")
    end)
    step(20, function() H.press(P.load) end)
    waitFor(5, 1800, function() return P.v:getAnimals():size() > P.n and #H.queue() == 0 end, function(ok)
        if not need(ok, "trailer: Put in puts the ewe in the trailer", P.v:getAnimals():size() .. " inside, he is doing " .. H.kinds()) then return end
        P.ewe = P.v:getAnimals():get(0)
        P.row = "mech:an:" .. tostring(P.ewe:getAnimalID())
        P.ewe:getStats():set(CharacterStat.THIRST, 0.6)
        P.ewe:getStats():set(CharacterStat.HUNGER, 0.6)
    end)
    -- (the page reads the animals inside again within a second)
    waitFor(60, 600, function() return H.sight(P.row) end, function(ok)
        Q.check(ok and H.z(P.load) == nil, "trailer: Put in puts the ewe in the trailer: she is on the list of those inside and off the list to load",
            P.v:getAnimals():size() .. " inside, rows " .. H.ids("mech:an:") .. ", to load " .. H.ids("mech:load:"))
        if not need(ok, "trailer: the ewe's row", "none drawn") then return end
        H.press(P.row)
    end)
    waitFor(10, 600, function() return H.ms().view == "animal" and H.sight("mech:water:1") end, function(ok)
        if not need(ok, "trailer: her row opens her card, with Water from his bottle", "view " .. tostring(H.ms().view) .. ", " .. H.ids("mech:water:")) then return end
        H.shot("trailer_2_card")
        P.thirst = stat(CharacterStat.THIRST)
    end)
    step(20, function() H.press("mech:water:1") end)
    waitFor(5, 2400, function() return stat(CharacterStat.THIRST) < 0.1 and #H.queue() == 0 end, function()
        local left = P.bottle:getFluidContainer():getAmount()
        Q.check(P.thirst - stat(CharacterStat.THIRST) > 0.3 and left < P.full, "trailer: Water gives her the bottle's water: her thirst falls and the bottle is lower",
            "thirst " .. r2(P.thirst) .. " to " .. r2(stat(CharacterStat.THIRST)) .. ", bottle " .. r2(P.full) .. " to " .. r2(left) .. " L, he is doing " .. H.kinds())
        ISTimedActionQueue.clear(S.p)
    end)
    waitFor(30, 600, function() return H.sight("mech:feed:1") end, function(ok)
        if not need(ok, "trailer: her card offers the food he carries", H.ids("mech:feed:")) then return end
        P.hunger = stat(CharacterStat.HUNGER)
        P.food = H.ms().trItems and H.ms().trItems.feed[1] and H.ms().trItems.feed[1].item
        P.was = P.food and P.food:getHungerChange() or 0
        H.press("mech:feed:1")
    end)
    waitFor(5, 1800, function() return stat(CharacterStat.HUNGER) < P.hunger - 0.02 and #H.queue() == 0 end, function(ok)
        local held = P.food ~= nil and S.p:getInventory():contains(P.food)
        Q.check(ok and (not held or P.food:getHungerChange() ~= P.was), "trailer: Feed gives her the food: her hunger falls and the food is eaten",
            "hunger " .. r2(P.hunger) .. " to " .. r2(stat(CharacterStat.HUNGER)) .. ", " .. tostring(P.food and P.food:getDisplayName()) .. " still whole " .. tostring(held and P.food:getHungerChange() == P.was) .. ", he is doing " .. H.kinds())
        ISTimedActionQueue.clear(S.p)
        H.shot("trailer_3_fed")
    end)
    step(20, function() H.press("mech:back") end)
    waitFor(5, 600, function() return H.ms().view == "overview" and H.sight("mech:lid") end, function(ok)
        if not need(ok, "trailer: the card's back key goes back to the trailer's page", "view " .. tostring(H.ms().view)) then return end
        H.press("mech:lid")
    end)
    waitFor(5, 1800, function() return not TR.lidOpen(P.v) and #H.queue() == 0 end, function(ok)
        Q.check(ok, "trailer: the lid's button shuts it again", "open " .. tostring(TR.lidOpen(P.v)) .. ", he is doing " .. H.kinds())
    end)
end)

-- ===================================================================== 2. a card past its leash
part(function()
    local AT, AP, OC = ZeD.AnimalsTab, ZeD.AnimalsAlertPoller, ZeD.ObjectCards
    local NAME = "ZeDQA far trough"
    local function trough()
        local objs = P.sq:getObjects()
        for i = 0, objs:size() - 1 do if instanceof(objs:get(i), "IsoFeedingTrough") then return objs:get(i) end end
        return nil
    end
    local function zone() return DesignationZoneAnimal.getZoneByName(NAME) end
    local function entry() local c = ZeD_WorldWindow.getObjectCard(S.pn); return c and c.entry or nil end
    local function row()
        for _, z in ipairs(RT.ww()._animalsStructZones or {}) do if z.kind == "trough" and z.obj == P.tr then return z end end
        return nil
    end
    local function click(z) RT.ww()._drawerPanel:onMouseDown(math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2)) end
    step(60, function()
        H.stand(S.cx + 6.5, S.cy - 5.5)
        P.sq = getCell():getGridSquare(S.cx - 6, S.cy + 6, 0)
        SFeedingTroughSystem.instance:addTrough(P.sq, FeedingTroughDef.simple, false, -1, -1)
        H.later("trough", function()
            ISTimedActionQueue.clear(S.p)
            ZeD_WorldWindow.closeObjectCard(S.pn)
            local lo = SFeedingTroughSystem.instance:getLuaObjectOnSquare(P.sq)
            if lo then lo:removeIsoObject() end
            local t = trough()
            if t then P.sq:transmitRemoveItemFromSquare(t) end
        end)
        DesignationZoneAnimal.new(NAME, S.cx - 8, S.cy - 8, 0, S.cx + 9, S.cy + 9, true)
        H.later("pen", function()
            local z = zone()
            if z then DesignationZoneAnimal.removeZone(z, true) end
            AT.switchSubmode(RT.ww(), "ranch")
            RT.worldTab("loot")
        end)
    end)
    step(40, function()
        P.tr = trough()
        if not need(P.tr ~= nil and zone() ~= nil, "leash set-up: a pen with a feeding trough at its far corner", "trough " .. tostring(P.tr ~= nil) .. ", pen " .. tostring(zone() ~= nil)) then return end
        AT.switchSubmode(RT.ww(), "ranch")
        if not RT.worldTab("animals") then ZeD_WorldWindow.openTab(S.pn, "animals") end
        AP.refreshCache(S.pn)
        P.t = getTimestampMs()
    end)
    -- (the game ties a trough to its pen at its own check, every 2.5 s)
    waitFor(20, 1200, function()
        if getTimestampMs() - P.t > 1000 then P.t = getTimestampMs(); AP.refreshCache(S.pn) end
        local w = RT.ww()
        for _, z in ipairs(w._animalsZoneCardZones or {}) do if AT.getState(w).view == "overview" and AP.getZoneSummary(z.zoneName, S.pn) and AP.getZoneSummary(z.zoneName, S.pn).name == NAME then P.card = z end end
        return P.card ~= nil
    end, function(ok)
        if not need(ok, "leash set-up: the Animals tab lists the pen", #(RT.ww()._animalsZoneCardZones or {}) .. " pens listed") then return end
        click(P.card)
    end)
    waitFor(10, 1500, function()
        if getTimestampMs() - P.t > 1000 then
            P.t = getTimestampMs()
            AP.refreshCache(S.pn)
            -- (its card was scrolled out of the list's sight: the page all the same)
            if AT.getState(RT.ww()).view == "overview" then AT.navigate(RT.ww(), "zone", P.card.zoneName) end
        end
        return row() ~= nil
    end, function(ok)
        if not need(ok, "leash: the pen's page lists its trough", "view " .. tostring(AT.getState(RT.ww()).view) .. ", the game ties " .. zone():getTroughsConnected():size() .. " troughs to the pen") then return end
        P.far = OC.squareDist(S.p, P.sq)
        click(row())
    end)
    step(3, function()
        local q = H.queue()
        Q.check(entry() == nil and #q > 0 and q[#q].Type == "ZeDOpenCardAction", "leash: the row of a trough across the pen opens no card yet: he sets off toward it",
            r2(P.far) .. " tiles off, card " .. tostring(entry() ~= nil) .. ", he is doing " .. H.kinds())
    end)
    waitFor(5, 2700, function() return entry() ~= nil end, function(ok)
        local e = entry()
        P.near = OC.squareDist(S.p, P.sq)
        if not need(ok and e.def.id == "trough" and P.near < P.far - 4 and P.near <= OC.LEASH, "leash: once he has walked up to it the trough's card opens",
            "card " .. tostring(e and e.def.id) .. ", " .. r2(P.far) .. " tiles off, now " .. r2(P.near) .. ", he is doing " .. H.kinds()) then return end
        Q.check(true, "leash: once he has walked up to it the trough's card opens", r2(P.far) .. " tiles off, then " .. r2(P.near))
        P.t = getTimestampMs()
    end)
    waitFor(5, 600, function() return getTimestampMs() - P.t > 1500 end, function()
        local e = entry()
        Q.check(e ~= nil and e.def.id == "trough", "leash: the card stays open beside the trough", "card " .. tostring(e and e.def.id))
        H.shot("leash_card")
    end)
end)

-- ===================================================================== put back
Q.mark()
Q.step(20, function() H.backAll() end)
Q.step(30, function()
    if S.dead then return end
    local left = {}
    if DesignationZoneAnimal.getZoneByName("ZeDQA far trough") then left[#left + 1] = "the pen" end
    if S.p:getPrimaryHandItem() ~= S.hand1 then left[#left + 1] = "his hands" end
    if #H.queue() > 0 then left[#left + 1] = "something he is still doing" end
    Q.check(#left == 0, "put back: the trailer, the ewe, the trough, the pen and his hands", #left == 0 and "all of it" or table.concat(left, ", "))
    ZEDQA_LAYOUT_BACK(S.snap, "ow_animals")
    if not S.pairWas then RT.pairShut() end
    ZEDQA_HOME("ow_animals")
end)
Q.start()
