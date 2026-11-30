-- ZeDUI/tools/qa/gallery_lo10.lua  (Nov 30 2026, QA): ZeD-GUI: Loadouts 1.0 gallery, full game screens at 1920x1080
-- (the Loadouts session's request, Hermit's pick: full screens, no book page). Jon Zomboid in the living room of a
-- furnished house in West Point (C2.house, as gallery_v1_c2_house.lua). Needs ZeD-GUI and ZeD-Loadouts on; turns the
-- add-on's Loadouts switch on for the run. Pictures in Zomboid/Screenshots:
--   lo10_01_equip    the Equip tab in the doll view, the Loadouts fold open under the doll, the to-do showing; the
--                    loadout "Supply run" short of a cap, a flashlight, a hammer and bandages, so the doll's faint
--                    marks show in the empty head and off-hand slots
--   lo10_02_journal  the Journal's Loadouts page with "Supply run" open (gear and supplies lines)
--   lo10_03_restock  a Restock run going (Casual): the to-do open, the game's timed action under way, the missing
--                    things in the room's containers
--   lo10_04_save     the right-click menu (as a list) on the machete: Save to loadout
-- Puts back the lists, the switch, the view, the fold, the tab, the hands, the items given and the house.
-- Run after gallery_v1_c2_common.lua (manifest gallery_lo10.txt). grep "ZEDQA glo10".
if not (C2 and C2.make and ZeD and ZeD_CharacterWindow) then print("ZEDQA glo10 ERR run gallery_v1_c2_common.lua first (and ZeD on)"); print("ZEDQA glo10 DONE"); return end
local S = C2.make("glo10")
S.v.p, S.v.pn = C2.p, C2.pn
S.v.L, S.v.R, S.v.EL, S.v.LO = ZeD.Lists, ZeD.Restock, ZeD.EquipLoadout, ZeDLoadouts
S.v.noLo = not (S.v.L and S.v.R and S.v.EL and S.v.LO and S.v.LO.loadoutsOption)
if S.v.noLo then S.say("ERR ZeD-Loadouts is not loaded: nothing to shoot") end

function S.v.deepCopy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = S.v.deepCopy(v) end
    return o
end
function S.v.line(t) t.amount = t.amount or 1; t.unit = t.unit or "n"; t.place = t.place or "inv"; t.rule = t.rule or "any"; return t end
function S.v.found(ft)
    local items = S.v.p:getInventory():getAllTypeRecurse(ft)
    return items and items:size() > 0 and items:get(0) or nil
end
function S.v.real(ft) local ok = false; pcall(function() ok = getScriptManager():FindItem(ft) ~= nil end); return ok end
function S.v.first(...) for _, ft in ipairs({ ... }) do if S.v.real(ft) then return ft end end return nil end

-- ===================================================================== the house, the living room
S.step(5, function()
    C2.save(S)
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    C2.rule()
end)
C2.goWestPoint(S)
S.step(2, function()
    S.v.B = C2.scan(C2.STORE.cx, C2.STORE.cy, 70)
    S.v.H = C2.house(S, S.v.B)
    if not S.v.H then S.say("ERR no furnished house within 70 squares of the store") end
end)
S.step(5, function()
    if not S.v.H then return end
    C2.tpSq(S.v.H.living); C2.face("SE")
    C2.placeName = "the " .. tostring(S.v.H.living.room) .. " of a house in West Point"
    C2.power(true)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
end)
S.waitFor(240, 7200, function() return not (GAL_VANTAGE_BUSY and GAL_VANTAGE_BUSY()) end, function() end)
S.step(90, function() if S.v.H then C2.lights(S, S.v.H) end end)
S.step(30, function() if S.v.H then C2.pairOpen() end end)
S.step(30, function() if S.v.H then C2.sides(S) end end)

-- (Nov 30 2026, first take: the ground west of the house stayed black, a radio talked over the room, Jon was panicked)
-- every building within 40 explored and its squares seen; a look round from four points 12 squares out (a 720 at
-- each); the TVs and radios near turned off; panic and stress cleared before each shot
S.step(10, function()
    if not S.v.H then return end
    local cell = getCell()
    local px, py = math.floor(S.v.p:getX()), math.floor(S.v.p:getY())
    S.v.home = { x = px, y = py }
    local done, n, off = {}, 0, 0
    for x = px - 40, px + 40 do
        for y = py - 40, py + 40 do
            for z = 0, 1 do
                local sq = cell:getGridSquare(x, y, z)
                if sq then
                    if sq.setIsSeen then pcall(function() sq:setIsSeen(0, true) end) end
                    local b = sq:getBuilding()
                    local def = b and b:getDef()
                    if def and not done[def] then
                        done[def] = true; n = n + 1
                        if def.setAllExplored then def:setAllExplored(true) end
                        if def.setHasBeenVisited then def:setHasBeenVisited(true) end
                    end
                    if math.abs(x - px) <= 20 and math.abs(y - py) <= 20 then
                        local objs = sq:getObjects()
                        for i = 0, objs:size() - 1 do
                            local o = objs:get(i)
                            local dd = (instanceof(o, "IsoWaveSignal") and o.getDeviceData) and o:getDeviceData() or nil
                            if dd and dd:getIsTurnedOn() then dd:setIsTurnedOn(false); off = off + 1 end
                        end
                    end
                end
            end
        end
    end
    S.say("buildings explored " .. n .. ", TVs and radios turned off " .. off)
end)
S.v.ring = { { -12, -8 }, { 8, -12 }, { 12, 8 }, { -8, 12 } }
function S.v.calm()
    local st = S.v.p:getStats()
    if CharacterStat and st.set then
        st:set(CharacterStat.PANIC, 0)
        st:set(CharacterStat.STRESS, 0)
    else
        if st.setPanic then st:setPanic(0) end
        if st.setStress then st:setStress(0) end
    end
end
for k = 1, #S.v.ring do
    S.step(5, function()
        if not S.v.home then return end
        local cell = getCell()
        local tx, ty = S.v.home.x + S.v.ring[k][1], S.v.home.y + S.v.ring[k][2]
        local fx, fy = nil, nil
        for d = 0, 5 do for dx = -d, d do for dy = -d, d do
            if not fx then
                local sq = cell:getGridSquare(tx + dx, ty + dy, 0)
                local ok = false
                pcall(function() ok = sq ~= nil and sq:getBuilding() == nil and sq:isFree(false) end)
                if ok then fx, fy = tx + dx, ty + dy end
            end
        end end end
        if fx then C2.tp(fx + 0.5, fy + 0.5, 0) end
        S.say("look round " .. k .. ": " .. tostring(fx) .. "," .. tostring(fy))
        S.v.sp = 0
    end)
    S.waitFor(8, 400, function()
        S.v.sp = (S.v.sp or 0) + 1
        local dirs = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
        pcall(function() S.v.p:setDir(IsoDirections[dirs[(S.v.sp - 1) % 8 + 1]]) end)
        return S.v.sp >= 17
    end, function() end)
end
S.step(10, function()
    if not S.v.H then return end
    C2.tpSq(S.v.H.living); C2.face("SE"); S.v.calm()
    S.say("look round done; back in the " .. tostring(S.v.H.living.room))
end)
S.waitFor(240, 7200, function() return not (GAL_VANTAGE_BUSY and GAL_VANTAGE_BUSY()) end, function() end)
S.step(60, function() if S.v.H then C2.lights(S, S.v.H); C2.sides(S); S.v.calm() end end)

-- ===================================================================== the loadout
S.step(5, function()
    if S.v.noLo or not S.v.H then S.v.noLo = true; return end
    local md = S.v.p:getModData()
    local w = C2.cw()
    S.v.was = { lists = S.v.deepCopy(md.ZeD_Lists), on = S.v.LO.loadoutsOption:getValue(), view = ZeD.EquipDoll.view(),
                ctx = ZeD.Settings.contextStyleOption:getValue(), fold = S.v.EL.openFor[S.v.pn], tab = w and w._activeTab,
                listExp = w and w._equipListExpanded, sec = S.v.p:getSecondaryHandItem() }
    S.v.LO.loadoutsOption:setValue(2)
    S.say("Loadouts on (was " .. tostring(S.v.was.on) .. "); Restock " .. tostring(S.v.R.mode()))
    -- the off hand empty, so its mark shows
    pcall(function() S.v.p:setSecondaryHandItem(nil) end)
    if not S.v.found("Base.Machete") then C2.give("Base.Machete"); S.say("a machete given") end
    local machete = S.v.found("Base.Machete")
    pcall(function() S.v.p:setPrimaryHandItem(machete) end)
    S.v.ft = { cap = S.v.first("Base.Hat_BaseballCap", "Base.Hat_BaseballCapBlue"), torch = S.v.first("Base.HandTorch", "Base.Torch"),
               hammer = "Base.Hammer", apple = "Base.Apple", bandage = "Base.Bandage", water = "Base.WaterBottle" }
    md.ZeD_Lists = nil
    local lo = S.v.L.create(S.v.p, "loadout", "Supply run")
    local id = lo.id
    S.v.loId = id
    if machete then S.v.L.addLine(S.v.p, id, S.v.line({ sec = "gear", place = "hand:main", rule = "this", type = "Base.Machete", itemId = machete:getID(), name = machete:getDisplayName() })) end
    if S.v.ft.torch then S.v.L.addLine(S.v.p, id, S.v.line({ sec = "gear", place = "hand:off", type = S.v.ft.torch, name = "Flashlight" })) end
    if S.v.ft.cap then S.v.L.addLine(S.v.p, id, S.v.line({ sec = "gear", place = "worn:hat", type = S.v.ft.cap, name = "Baseball Cap" })) end
    S.v.L.addLine(S.v.p, id, S.v.line({ sec = "gear", type = "Base.Hammer", name = "Hammer" }))
    S.v.L.addLine(S.v.p, id, S.v.line({ sec = "supply", per = "day", type = "Base.Apple", name = "Apple", amount = 2 }))
    S.v.L.addLine(S.v.p, id, S.v.line({ sec = "supply", per = "day", kind = "water", unit = "l", type = "Base.WaterBottle", name = "Water", amount = 1 }))
    S.v.L.addLine(S.v.p, id, S.v.line({ sec = "supply", per = "fixed", type = "Base.Bandage", name = "Bandage", amount = 4 }))
    S.v.R.setLoadout(S.v.p, id); S.v.R.setDays(S.v.p, 2)
    S.say("loadout Supply run made (machete " .. tostring(machete ~= nil) .. ", torch " .. tostring(S.v.ft.torch) .. ", cap " .. tostring(S.v.ft.cap) .. ")")
end)

-- ===================================================================== 01 the Equip tab: doll, fold, to-do
S.step(10, function()
    if S.v.noLo then return end
    local w = C2.cw()
    ZeD.EquipDoll.setView("doll")
    C2.charTab("equip")
    w._activeTab = "equip"; w._drawerMode = "tab"; w._drawerOpen = true
    w._equipSelected = nil
    S.v.EL.openFor[S.v.pn] = true
    S.v.EL.plan(w, true)
end)
S.step(10, function() if not S.v.noLo then S.v.EL.openTodo(C2.cw()) end end)
S.step(30, function() end)

-- ===================================================================== 02 the Journal's Loadouts page
S.step(10, function() if not S.v.noLo then pcall(function() S.v.EL.closeTodo(C2.cw()) end); S.v.EL.openJournal(C2.cw(), S.v.loId) end end)
S.step(30, function() end)
C2.ready(S)
S.step(5, function()
    if S.v.noLo then S.notTaken("lo10_02_journal", "no Loadouts or no house"); return end
    local w = C2.cw()
    S.say("journal tab " .. tostring(w and w._activeTab))
    S.v.calm(); C2.shot(S, "lo10_02_journal")
end)

-- ===================================================================== 01 the Equip tab: the doll's foot, the fold under it
-- (first take: the to-do page took the tab and hid the doll; second: the tab scrolled to its foot showed the defense
-- panel) taken where the first take's 04 was: the Equip tab back after the Journal, the doll's hands row and the
-- Loadouts fold in view, the off hand's faint mark
S.step(10, function()
    if S.v.noLo then return end
    local w = C2.cw()
    C2.charTab("equip")
    w._activeTab = "equip"
    S.v.EL.openFor[S.v.pn] = true
    S.v.calm()
end)
S.step(30, function() end)
C2.ready(S)
S.step(5, function()
    if S.v.noLo then S.notTaken("lo10_01_equip", "no Loadouts or no house"); return end
    local gh = S.v.EL.ghosts(C2.cw(), true)
    local ids = {}
    for k in pairs(gh or {}) do ids[#ids + 1] = tostring(k) end
    S.say("doll marks: " .. ((#ids > 0) and table.concat(ids, ", ") or "NONE") .. " | to-do " .. tostring(S.v.EL.todoOpen(C2.cw())))
    S.v.calm()
    C2.shot(S, "lo10_01_equip")
end)

-- ===================================================================== 04 the right-click menu: Save to loadout
S.step(10, function()
    if S.v.noLo then return end
    C2.charTab("equip")
    ZeD.Settings.contextStyleOption:setValue(2)
    local it = S.v.found("Base.Machete") or S.v.found("Base.Apple")
    local w = C2.cw()
    ISInventoryPaneContextMenu.createMenu(S.v.pn, true, { it }, w:getX() + math.floor(w:getWidth() * 0.42), w:getY() + math.floor(w:getHeight() * 0.22))
end)
S.step(40, function() if S.v.noLo then S.notTaken("lo10_04_save", "no Loadouts or no house") else S.v.calm(); C2.shot(S, "lo10_04_save", { menu = true }) end end)
S.step(5, function() C2.closeMenus(); if S.v.was then ZeD.Settings.contextStyleOption:setValue(S.v.was.ctx) end end)

-- ===================================================================== 03 a Restock run under way
-- the missing things put in the room's containers (the nearest few with room), then Restock started
S.step(5, function()
    if S.v.noLo then return end
    local cell = getCell()
    local px, py, pz = math.floor(S.v.p:getX()), math.floor(S.v.p:getY()), math.floor(S.v.p:getZ())
    local conts = {}
    for d = 0, 7 do
        for dx = -d, d do for dy = -d, d do
            if math.max(math.abs(dx), math.abs(dy)) == d then
                local sq = cell:getGridSquare(px + dx, py + dy, pz)
                if sq and sq:getBuilding() then
                    local objs = sq:getObjects()
                    for i = 0, objs:size() - 1 do
                        local c = nil
                        pcall(function() c = objs:get(i):getContainer() end)
                        if c and #conts < 4 then conts[#conts + 1] = c end
                    end
                end
            end
        end end
    end
    S.v.placed = {}
    local put = { S.v.ft.cap, S.v.ft.torch, "Base.Hammer", "Base.Bandage", "Base.Bandage", "Base.Bandage", "Base.Bandage",
                  "Base.Apple", "Base.Apple", "Base.Apple", "Base.Apple" }
    for i, ft in ipairs(put) do
        local c = conts[((i - 1) % math.max(1, #conts)) + 1]
        if c and ft then
            local it = nil
            pcall(function() it = c:AddItem(ft) end)
            if it then S.v.placed[#S.v.placed + 1] = it end
        end
    end
    local names = {}
    for _, c in ipairs(conts) do names[#names + 1] = tostring(c:getType()) end
    S.say("containers " .. #conts .. " (" .. table.concat(names, ", ") .. "), things placed " .. #S.v.placed)
end)
S.step(20, function()
    if S.v.noLo then return end
    local w = C2.cw()
    C2.charTab("equip")
    w._activeTab = "equip"
    S.v.EL.openFor[S.v.pn] = true
    S.v.EL.openTodo(w)
    -- (Loadouts session, Nov 30 2026: Casual takes only from what is in reach and waits for Jon to walk past the rest)
    -- Access (Restock's third mode): Jon walks to each container and takes, so the picture catches a take with the game's bar
    S.v.rsWas = S.v.LO.restockOption and S.v.LO.restockOption:getValue()
    if S.v.LO.restockOption then S.v.LO.restockOption:setValue(3) end
    S.v.run = S.v.R.start(S.v.p, "restock")
    S.v.EL.plan(w, true)
    S.say("restock started: " .. tostring(S.v.run ~= nil) .. ", jobs " .. tostring(S.v.run and S.v.run.jobs0))
end)
-- the shot mid-take: the queue's current action is not the walk and is a third done or more; at most 90 s
function S.v.cur()
    local q = ISTimedActionQueue.getTimedActionQueue(S.v.p)
    return q and q.queue and q.queue[1] or nil
end
S.waitFor(5, 5400, function()
    local a = S.v.cur()
    if not a or a.Type == "ISWalkToTimedAction" then return false end
    local d = (a.action and a.action.getJobDelta) and a.action:getJobDelta() or 0
    S.v.delta, S.v.atype = d, a.Type
    return d >= 0.35
end, function() end)
S.step(2, function()
    if S.v.noLo then S.notTaken("lo10_03_restock", "no Loadouts or no house"); return end
    S.say("restock (" .. tostring(S.v.R.mode()) .. "): action " .. tostring(S.v.atype) .. " at " .. tostring(S.v.delta) .. ", pending " .. tostring(S.v.R.pending(S.v.p, S.v.run)))
    S.v.calm(); C2.shot(S, "lo10_03_restock")
end)
S.step(10, function()
    if S.v.run then S.v.R.stop(S.v.p, "user") end
    if S.v.rsWas and S.v.LO.restockOption then S.v.LO.restockOption:setValue(S.v.rsWas) end
end)

-- ===================================================================== put back
S.mark()
S.step(20, function()
    pcall(function() ISTimedActionQueue.clear(S.v.p) end)
    for _, it in ipairs(S.v.placed or {}) do pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end) end
    local W = S.v.was
    if W then
        local w = C2.cw()
        pcall(function() S.v.EL.closeTodo(w) end)
        S.v.p:getModData().ZeD_Lists = W.lists
        S.v.L.gen = S.v.L.gen + 1
        if S.v.R.touch then S.v.R.touch() end
        pcall(function() S.v.LO.loadoutsOption:setValue(W.on) end)
        ZeD.EquipDoll.setView(W.view)
        S.v.EL.openFor[S.v.pn] = W.fold
        if w then w._equipListExpanded = W.listExp; w._activeTab = W.tab or "loot" end
        C2.charTab("loot")
        S.say("loadouts put back")
    end
    C2.pairOpen()
end)
S.step(20, function() C2.back(S) end)
S.step(30, function() end)
S.start()
