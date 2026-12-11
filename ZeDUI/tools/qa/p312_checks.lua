-- ZeDUI/tools/qa/p312_checks.lua  (Dec 10 2026, QA; Hermit: "Yes, run it"): punch 312, what can be read from the windows.
-- After zedqa_prelude.lua and rt_kit.lua, on a throwaway save. Pictures of the rest are taken by hand (p312 in the report).
-- fire, padlock, rope slot, inventory picks, animal zones, map inks, foraging, washer tub. grep "ZEDQA p312".
local Q = RT.make("p312")
Q.maxMs = 400000
local p, pn = RT.p, RT.pn
local S = {}
local CC = ZeD.CraftingCore
local function at(dx, dy) return getCell():getGridSquare(math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, math.floor(p:getZ())) end
local function inList(inv) local w = RT.ww(); for _, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return c end end end
Q.step(5, function()
    pcall(function() p:setGodMod(true); p:setInvisible(true) end)
    RT.pairOpen(); RT.worldTab("loot")
    Q.say("at " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
end)

-- ------------------------------------------------------------- inventory: a picked thing that goes drops out of the count
Q.step(60, function()
    S.it = { RT.give("Base.Plank"), RT.give("Base.Nails"), RT.give("Base.Saw") }
    RT.charTab("inventory")
end)
Q.waitMs(1500)
Q.step(2, function()
    local w = RT.cw()
    for _, k in ipairs({ "_listPanel", "_inventoryPanel", "_mainContent", "_content", "_itemList" }) do local h = w[k]; if h and h._selectedItems then S.h = h; S.hk = k; break end end
    if not S.h then for k, v in pairs(w) do if type(v) == "table" and type(rawget(v, "_selectedItems")) == "table" and not S.h then S.h = v; S.hk = k end end end
    if not S.h and type(w._selectedItems) == "table" then S.h = w; S.hk = "window" end
    if not S.h then Q.skip("inventory picks", "no list found"); return end
    for _, i in ipairs(S.it) do S.h._selectedItems[i] = true end
    local names = {}
end)
Q.waitMs(1500)
Q.step(2, function()
    if not S.h then return end
    S.n0 = S.h._zedPicked and S.h._zedPicked.n
    p:getInventory():Remove(S.it[2])
end)
Q.waitMs(1500)
Q.step(2, function()
    if not S.h then return end
    local n = S.h._zedPicked and S.h._zedPicked.n
    Q.check(S.n0 == 3 and n == 2, "inventory: three picked, one goes, the count follows", S.hk .. ": " .. tostring(S.n0) .. " then " .. tostring(n) .. ", " .. tostring(S.h._zedPicked and S.h._zedPicked.text))
    for k in pairs(S.h._selectedItems) do S.h._selectedItems[k] = nil end
end)

-- ------------------------------------------------------------- the padlocked crate leaves the list at once
Q.step(5, function()
    local sq = at(1, 0)
    local t = IsoThumpable.new(getCell(), sq, "carpentry_01_19", false, {})
    t:setIsContainer(true)
    t:getContainer():setType("crate")
    t:getContainer():AddItem("Base.Plank")
    pcall(function() t:setCanBeLockByPadlock(true) end)
    sq:AddSpecialObject(t)
    S.crate = t
    pcall(function() sq:RecalcProperties() end)
end)
Q.waitFor(5, 600, function() return S.crate and inList(S.crate:getContainer()) ~= nil end, function(ok)
    Q.check(ok, "padlock: the crate is in the World window's list")
    local w = RT.ww()
    S.lockT = getTimestampMs()
    S.crate:setLockedByCode(312)
    S.lockedNow = S.crate:isLockedToCharacter(p)
    pcall(function() triggerEvent("OnContainerUpdate") end)
end)
Q.waitFor(1, 600, function() local c = inList(S.crate:getContainer()); return c == nil or c.locked end, function(ok)
    local c = inList(S.crate:getContainer())
    local w = RT.ww()
    Q.check(S.lockedNow and ok and (c == nil or c.locked), "padlock: locked to him, it is out (or marked locked) at once", (getTimestampMs() - S.lockT) .. " ms, " .. (c and "still in the list, locked" or "gone from the list"))
end)
Q.waitMs(1200)
Q.step(2, function()
    local w = RT.ww()
    local a = w._activeContainer or w._container or w.activeContainer
    local inv = a and (a.inventory or a) or w._inventory
    Q.check(inv ~= S.crate:getContainer(), "padlock: the window no longer shows the locked crate", tostring(a and a.name))
    getCore():TakeFullScreenshot("p312_lock.png")
end)
Q.waitMs(1500)

-- ------------------------------------------------------------- the fire: an ID card and a passport last, never Light's own
Q.step(2, function()
    for _, ft in ipairs({ "Base.IDcard", "Base.Passport", "Base.SheetPaper2", "Base.Plank", "Base.Matches", "Base.Newspaper" }) do RT.give(ft) end
    local sq = at(0, 2); S.fsq = sq
    pcall(function() SCampfireSystem.instance:addCampfire(sq) end)
end)
Q.waitFor(5, 1200, function() local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fsq); return lo and lo:getIsoObject() ~= nil end, function(ok)
    Q.check(ok, "fire: a campfire stands")
    local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fsq)
    if lo then pcall(ISCampingMenu.onDisplayInfo, nil, p, lo:getIsoObject(), lo) end
end)
Q.waitFor(2, 600, function() local c = ZeD_WorldWindow.getObjectCard(pn); local e = c and c.entry; return e and e.def.id == "fire" and e.t.d ~= nil end, function(ok)
    if not Q.check(ok, "fire: the card opens") then return end
    local d = ZeD_WorldWindow.getObjectCard(pn).entry.t.d
    local l, lastFree, firstKept = {}, 0, 999
    for i, r in ipairs(d.lightRows or {}) do
        l[#l + 1] = tostring(r.name) .. (r.kept and "*" or "")
        if r.kept then firstKept = math.min(firstKept, i) else lastFree = i end
    end
    Q.check(#l > 2 and firstKept < 999 and lastFree < firstKept, "fire: Light with lists the kept things last (* kept)", table.concat(l, ", "))
    local fl = {}
    for _, r in ipairs(d.fuelRows or {}) do fl[#fl + 1] = tostring(r.name) end
    Q.say("fire: fuel rows " .. table.concat(fl, ", "))
    getCore():TakeFullScreenshot("p312_fire.png")
end)
Q.waitMs(1500)
Q.step(2, function()
    pcall(function() ZeD_WorldWindow.closeObjectCard(pn) end)
    pcall(function() local lo = SCampfireSystem.instance:getLuaObjectOnSquare(S.fsq); if lo then SCampfireSystem.instance:removeCampfire(lo) end end)
end)

-- ------------------------------------------------------------- the washer's tub on house water
Q.step(2, function()
    local tile
    for i = 0, 47 do
        local n = "appliances_laundry_01_" .. i
        local s = getSprite(n)
        local pr = s and s:getProperties()
        if not tile and pr and pr:has("IsoType") and pr:get("IsoType") == "IsoClothingWasher" then tile = n end
    end
    local st = ZeD.ObjectCardLaundry and ZeD.ObjectCardLaundry.plateState
    if not st then Q.skip("washer", "no plateState"); return end
    local function rd(d) local ok, r = pcall(st, { key = "qa", obj = {} }, d); return ok and r or tostring(r) end
    for _, c in ipairs({ { "piped, off", { fluid = 20, cap = 20, powered = true, piped = true, on = false, washMode = true, n = 0, hasWater = true, combo = false } },
        { "piped, running", { fluid = 20, cap = 20, powered = true, piped = true, on = true, washMode = true, n = 0, hasWater = true, combo = false } },
        { "own tank, off", { fluid = 20, cap = 20, powered = true, piped = false, on = false, washMode = true, n = 0, hasWater = true, combo = false } } }) do
        local r = rd(c[2])
        Q.say("washer " .. c[1] .. ": " .. (type(r) == "table" and ("tub " .. tostring(r.water) .. ", bare " .. tostring(r.waterBare) .. ", meter " .. tostring(r.waterMeter)) or r))
    end
end)

-- ------------------------------------------------------------- Building: rope named and counted whole
Q.step(2, function() for _ = 1, 4 do RT.give("Base.Rope"); RT.give("Base.Log") end; RT.worldTab("build") end)
Q.waitMs(4000)
Q.step(2, function()
    local w = RT.ww()
    local n = 0
    for _, rd in ipairs(w._buildCache and w._buildCache.recipes or {}) do
        local nm = tostring(rd.entry.name)
        local rec = rd.entry.recipe
        if rec and n < 3 and nm:lower():find("log") and nm:lower():find("wall") then
            local ok = pcall(CC.gatherDetail, rd, p, w, "build")
            local l = {}
            for _, ing in ipairs(rd.ingredients or {}) do l[#l + 1] = tostring(ing.foundName or ing.name) .. " " .. tostring(ing.have) .. "/" .. tostring(ing.need) end
            Q.say("rope: " .. nm .. " reads " .. table.concat(l, "; "))
            n = n + 1
            if n == 1 then S.lw = nm; S.lwT = table.concat(l, "; ") end
        end
    end
    Q.check(S.lwT ~= nil and S.lwT:find("Rope") ~= nil and S.lwT:find("/4") ~= nil, "rope: a log wall asks for Rope, four of them", tostring(S.lwT))
    if S.lw then CC.openCraft(w._buildState, S.lw) end
end)
Q.waitMs(1500)
Q.step(2, function() getCore():TakeFullScreenshot("p312_rope.png") end)
Q.waitMs(1200)
Q.step(2, function() pcall(CC.closeCraft, RT.ww()._buildState) end)

-- ------------------------------------------------------------- animals: two zones of one name, apart (the game joins zones that touch)
Q.step(2, function()
    local x, y = math.floor(p:getX()), math.floor(p:getY())
    S.za = DesignationZoneAnimal.new("QA Pen", x - 12, y - 4, 0, x - 8, y, true)
    S.zb = DesignationZoneAnimal.new("QA Pen", x - 5, y - 4, 0, x - 1, y, true)
    S.an = {}
    local function put(kind, dx, dy)
        local def = AnimalDefinitions.getDef(kind)
        local a = addAnimal(getCell(), x + dx, y + dy, 0, kind, def:getBreeds():get(0))
        if a then pcall(function() a:addToWorld() end); S.an[#S.an + 1] = a end
    end
    put("hen", -11, -3); put("hen", -10, -2); put("sow", -3, -2)
end)
Q.waitMs(4000)
Q.step(2, function()
    local AP = ZeD.AnimalsAlertPoller
    AP.refreshCache()
    RT.worldTab("animals")
    local zl = AP.getZoneList() or {}
    local t = {}
    for _, z in ipairs(zl) do
        local s = AP.getSummaryOf(z)
        t[#t + 1] = tostring(z.getName and z:getName() or z) .. "=" .. tostring(s and s.animals and #s.animals)
    end
    Q.say("animals: zones " .. table.concat(t, ", ") .. "; all " .. tostring(AP.getAllAnimals() and #AP.getAllAnimals()))
    local a, b = AP.getSummaryOf(S.za), AP.getSummaryOf(S.zb)
    Q.check(a and b and #(a.animals or {}) == 2 and #(b.animals or {}) == 1, "animals: two zones of one name, apart, each list their own", (a and #a.animals or "none") .. " and " .. (b and #b.animals or "none"))
end)
Q.waitMs(1500)
Q.step(2, function() getCore():TakeFullScreenshot("p312_animals.png") end)
Q.waitMs(1200)

-- ------------------------------------------------------------- foraging: a find once, gone when taken
Q.step(2, function()
    RT.worldTab("foraging")
    local F = ZeD.ForagingTab
    local m = ISSearchManager.getManager(p)
    S.m = m
    local x, y = math.floor(p:getX()) + 2, math.floor(p:getY()) + 1
    local icon = { xCoord = x, yCoord = y, zCoord = 0, itemType = "Base.Pinecone", iconID = "qa312", iconClass = "forageIcon", getIsSeen = function() return true end }
    S.q0 = F._findQueues[pn] and #F._findQueues[pn] or 0
    local orig = pcall(ISSearchManager.spotIcon, m, icon)
    pcall(ISSearchManager.spotIcon, m, icon)
    local n = 0
    for _, f in ipairs(F._findQueues[pn] or {}) do if f.id == "qa312" then n = n + 1 end end
    Q.check(n == 1, "foraging: a spot found twice is one row", n .. " rows, the hook ran " .. tostring(orig))
    F.dropFind("qa312")
    n = 0
    for _, f in ipairs(F._findQueues[pn] or {}) do if f.id == "qa312" then n = n + 1 end end
    Q.check(n == 0, "foraging: taken, the row goes")
end)

-- ------------------------------------------------------------- maps: the inks on the dark map, and the marks' own colors kept
Q.step(2, function()
    RT.worldTab("maps")
    local M = ZeD.MapNotes
    S.sy = {}
    for i = 1, 5 do S.sy[i] = M.addNote("Note " .. i, p:getX() + 8, p:getY() - 50 + i * 16, i) end
    Q.say("maps: survey key " .. tostring(ZeD.MapsSurvey.key()) .. ", notes " .. #S.sy)
end)
Q.waitMs(3000)
Q.step(2, function()
    local M = ZeD.MapNotes
    local ok, t = true, {}
    for i, s in ipairs(S.sy) do
        local k = M.INKS[i]
        local same = math.abs(s:getRed() - k.r) < 0.02 and math.abs(s:getGreen() - k.g) < 0.02 and math.abs(s:getBlue() - k.b) < 0.02
        ok = ok and same
        t[#t + 1] = string.format("%.2f %.2f %.2f%s", s:getRed(), s:getGreen(), s:getBlue(), same and "" or " not its own")
    end
    Q.check(ok and #S.sy == 5, "maps: the marks keep the game's colors", table.concat(t, "; "))
    getCore():TakeFullScreenshot("p312_maps.png")
end)
Q.waitMs(1500)
Q.mark()
Q.step(2, function()
    for _, s in ipairs(S.sy or {}) do pcall(ZeD.MapNotes.remove, s) end
    for _, a in ipairs(S.an or {}) do pcall(function() a:removeFromWorld(); a:removeFromSquare() end) end
    for _, z in ipairs({ S.za, S.zb }) do pcall(function() z:removeZone(true) end) end
    if S.crate then pcall(function() local sq = S.crate:getSquare(); sq:transmitRemoveItemFromSquare(S.crate) end) end
    RT.worldTab("loot")
end)
Q.start()
