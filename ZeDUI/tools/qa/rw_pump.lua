-- ZeDUI/tools/qa/rw_pump.lua  (Dec 2 2026, QA; tag rwp): IN GAME, Roadworthy's pump refueling (Workshop 3828608843,
-- mod id RealisticDrivingOverhaul, on Vehicle Kit Library 3828607335), the game alone (ZeDQAShim's bridge, ZeD off) or
-- with ZeD. ONLY ON A THROWAWAY SAVE (Saves/Sandbox/ZeD-Shots-RwVan or ZeD-Shots-RwZed, copies of ZeD-QA;
-- rw_look_run.ps1 -Test rw_pump deletes them). Build asked for it after Roadworthy support (62fb8940e).
-- On the drag strip, where spawned cars run: a ModernCar on the open asphalt (the prelude's spot 9 first) and a real
-- Fossoil pump tile set beside its filler cap, on a square Roadworthy's per-pump rule makes gasoline, 500 L piped and
-- the grid's power on (this save only; a station far from home did not work: the cars spawned there after a teleport
-- never joined the world). The tank 15 L short. Then:
--   1. the wheel beside the car: the game's "Refuel from pump" slice named for the pump's fuel by Roadworthy
--   2. the car's right-click menu: the same row (ISVehicleMenu.FillPartMenu), and a diesel pump's own row when one is
--      in reach
--   3. the pump's right-click menu with an empty gas can carried (doFillFuelMenu): Roadworthy's "Take gasoline"
--   4. the refuel itself, through that right-click row: the tank fills, the pump gives, and Roadworthy records
--      gasoline in the tank (F.dieselFrac 0, nothing wrong for the engine)
-- Each menu's rows and the wheel's slices are printed. Pictures rwp<v|z>_NN_<what>.png. grep "ZEDQA rwp".
-- The car, its key and the can are taken away and the character goes home (the drag strip) at the end.
local TAG = "rwp"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("rwp%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = 0

local function sqAt(x, y) return getCell():getGridSquare(x, y, 0) end
local function free(sq)
    if not sq then return false end
    local ok = false
    pcall(function() ok = sq:isFree(false) and not sq:getVehicleContainer() end)
    return ok
end
local function tp(x, y)
    pcall(function() p:teleportTo(x, y, 0) end)
    pcall(function() p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0) end)
end
local function texName(t)
    local n = "none"
    pcall(function() if t then n = tostring(t:getName()) end end)
    return n
end
local function wheelSlices(label)
    local out = {}
    pcall(function()
        for _, s in ipairs(getPlayerRadialMenu(pn).slices or {}) do
            out[#out + 1] = tostring(s.text):gsub("\n", " ") .. " [" .. texName(s.texture) .. "]"
        end
    end)
    say(label .. ": " .. #out .. " slices: " .. table.concat(out, " | "))
    return out
end
local function closeWheel() pcall(function() getPlayerRadialMenu(pn):undisplay() end) end
local function menuRows(ctx)
    local names = {}
    pcall(function()
        local zm = getPlayerContextMenu(pn)._zedMenu
        if Z and zm and zm._levels and zm._levels[1] then
            for _, r in ipairs(zm._levels[1].rows or {}) do if r.def and r.def.name then names[#names + 1] = tostring(r.def.name) end end
        elseif ctx then
            for _, o in ipairs(ctx.options or {}) do names[#names + 1] = tostring(o.name) end
        end
    end)
    return names
end
local function closeMenu()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
    pcall(function() if S.ctx then S.ctx:setVisible(false) end end)
    S.ctx = nil
end
local function screenOf(x, y) return isoToScreenX(pn, x, y, 0), isoToScreenY(pn, x, y, 0) end
local VANILLA_PUMP_ROW = getText("ContextMenu_VehicleRefuelFromPump")

-- 0. the checks, the save, the site
step(20, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-RwVan" or w == "ZeD-Shots-RwZed")
    check(S.ok, "the game is a throwaway copy with the mods", tostring(w) .. ", ZeD " .. tostring(Z))
    check(RDO ~= nil and RDO.Fuel ~= nil and RDO.FuelClient ~= nil, "Roadworthy's fuel parts are loaded")
    if not S.ok then return end
    pcall(function() p:setGodMod(true) end)
    pcall(function() p:setZombiesDontAttack(true) end)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
    pcall(function() if Z and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggle(0) end end)
    pcall(function() if Z and ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    -- the pumps need the grid's power in this save (the gallery's way: the shut-off far off)
    pcall(function()
        local so = getSandboxOptions()
        local o = so:getOptionByName("ElecShutModifier")
        if o then o:setValue(99999); so:toLua() end
    end)
    say(string.format("0. the character starts at %d,%d (the save keeps the drag strip)", math.floor(p:getX()), math.floor(p:getY())))
    S.spots, S.si = { { 917, 13037 }, { 917, 13043 }, { 917, 13030 }, { 910, 13037 } }, 0
end)
-- (Dec 2: at the West Point Fossoil (runs 1-4) and at the station by the drag strip, 975,12964 (van runs 1-3), the
-- cars spawned after a teleport never woke (no physics): not drawn, and the refuel moved nothing. So the
-- station comes to the car: the car on the drag strip, where cars run (the prelude's spot 9, 917,13037, first), and a
-- real Fossoil pump tile (location_shop_fossoil_01_12, a sprite Roadworthy knows) set beside its filler cap, on a
-- square Roadworthy's own per-pump rule makes gasoline, with 500 L piped.)
step(5, function()
    if not S.ok then return end
    if S.try then
        S.wait = S.wait - 1
        local phys = false
        pcall(function() phys = S.try:isPhysicsActive() == true end)
        if phys then S.woke = true end
        -- (the car counts once its physics wakes, as ZEDQA_CAR_READY; the station cars never woke. The vehicle list is a
        -- set (an iterator, no get(i)): the earlier runs' "not in the vehicle list" was this script's own get(i) failing)
        if S.wait > 0 or (not S.woke and S.wait > -600) then return "wait" end
        local sp = S.spots[S.si]
        say(string.format("0. the car on the strip at %d,%d: its physics woke %s", sp[1], sp[2], tostring(S.woke)))
        if S.woke then S.v = S.try; S.try = nil; return end
        pcall(function() S.try:permanentlyRemove() end)
        S.try = nil
    end
    S.si = S.si + 1
    local sp = S.spots[S.si]
    if not sp then return end
    local clear = true
    for dy = -3, 3 do for dx = -1, 1 do
        local q = sqAt(sp[1] + dx, sp[2] + dy)
        local ok = free(q)
        pcall(function() if q:getRoom() ~= nil then ok = false end end)
        if not ok then clear = false end
    end end
    if not clear then say("0. spot " .. sp[1] .. "," .. sp[2] .. " is not clear"); return "wait" end
    S.woke = false
    pcall(function() S.try = addVehicleDebug("Base.ModernCar", IsoDirections.N, nil, sqAt(sp[1], sp[2])) end)
    S.wait = 40
    return "wait"
end)
-- the pump beside the filler cap
step(10, function()
    if not S.v then return end
    local v = S.v
    pcall(function() S.ac = v:getAreaCenter(v:getPartById("GasTank"):getArea()) end)
    if not S.ac then say("0. ERR no filler cap"); return end
    local ax, ay = math.floor(S.ac:getX()), math.floor(S.ac:getY())
    local tried = {}
    for r = 1, 2 do
        for dy = -r, r do for dx = -r, r do
            if not S.pump and (math.abs(dx) == r or math.abs(dy) == r) then
                local q = sqAt(ax + dx, ay + dy)
                if free(q) then
                    local obj = nil
                    pcall(function()
                        obj = IsoObject.new(getCell(), q, "location_shop_fossoil_01_12")
                        q:AddTileObject(obj)
                        obj:setPipedFuelAmount(500)
                    end)
                    local t, seen, amt = nil, nil, nil
                    pcall(function() t = RDO.Fuel.pumpType(obj) end)
                    pcall(function() amt = obj:getPipedFuelAmount() end)
                    pcall(function() seen = ISVehiclePartMenu.getNearbyFuelPump(v) end)
                    local seesIt = seen ~= nil and seen:getSquare() == q
                    tried[#tried + 1] = (ax + dx) .. "," .. (ay + dy) .. " " .. tostring(t) .. " " .. tostring(amt) .. (seesIt and " seen" or "")
                    if obj and t == "gas" and seesIt then
                        S.pump, S.pumpSq = obj, q
                    else
                        pcall(function() q:RemoveTileObject(obj) end)
                    end
                end
            end
        end end
    end
    say("0. pump squares tried round the cap " .. ax .. "," .. ay .. ": " .. table.concat(tried, "; "))
    check(S.pump ~= nil, "a Fossoil pump beside the car's filler cap, gasoline by Roadworthy's rule, seen by the game's pump finder",
        S.pump and (S.pumpSq:getX() .. "," .. S.pumpSq:getY() .. ", grid power " .. tostring(S.pumpSq:hasGridPower())) or "")
    if not S.pump then pcall(function() v:permanentlyRemove() end); S.v = nil end
end)
step(10, function()
    if not S.ok then return end
    check(S.v ~= nil, "a car stands with its filler cap by a gasoline pump", "the drag strip, spot " .. tostring(S.si))
    local v = S.v
    if not v then return end
    pcall(function() v:repair() end)
    pcall(function() if v:isKeysInIgnition() then v:setKeysInIgnition(false) end end)
    pcall(function() S.key = p:getInventory():AddItem(v:createVehicleKey()) end)
    S.tank = v:getPartById("GasTank")
    pcall(function() S.tank:setContainerContentAmount(S.tank:getContainerCapacity() - 15) end)
    S.fuel0 = S.tank:getContainerContentAmount()
    S.pump0 = S.pump:getPipedFuelAmount()
    say(string.format("0. the tank %.1f of %.1f; the pump %s; Roadworthy: the engine runs on %s, the tank's diesel share %s",
        S.fuel0, S.tank:getContainerCapacity(), tostring(S.pump0), tostring(RDO.Fuel.nativeType(v)), tostring(RDO.Fuel.dieselFrac(v))))
    -- the character at the filler cap, facing the car
    tp(math.floor(S.ac:getX()) + 0.5, math.floor(S.ac:getY()) + 0.5)
    pcall(function() p:faceThisObject(v) end)
end)
-- 1. the wheel beside the car
step(60, function()
    if not S.v then return end
    -- (Dec 3 2026: on 42.22 the wheel opened with no slices; say what the game's wheel sees before it opens)
    pcall(function()
        local sc = UIManager.getSpeedControls()
        say(string.format("1. before the wheel: useable car %s, near car %s, the game's pick %s, the wheel open %s, speed %s",
            tostring(p:getUseableVehicle() == S.v), tostring(p:getNearVehicle() == S.v),
            tostring(ISVehicleMenu.getVehicleToInteractWith(p) == S.v), tostring(getPlayerRadialMenu(pn):isReallyVisible()),
            tostring(sc and sc:getCurrentGameSpeed())))
    end)
    local ok, err = pcall(function() ISVehicleMenu.showRadialMenu(p) end)
    if not ok then say("ERR showRadialMenu: " .. tostring(err)) end
end)
step(45, function()
    if not S.v then return end
    local sl = wheelSlices("1. the wheel at the filler cap")
    local named = nil
    for _, s in ipairs(sl) do
        if s:lower():find("pump", 1, true) and not s:find(VANILLA_PUMP_ROW, 1, true) then named = s end
    end
    check(named ~= nil, "the wheel's pump slice is named for the pump's fuel (Roadworthy)", tostring(named))
    shot("wheel_at_pump")
end)
-- 2. the car's right-click menu at the cap
step(10, function()
    closeWheel()
    if not S.v then return end
    local ok, err = pcall(function()
        local sx, sy = screenOf(S.ac:getX(), S.ac:getY())
        local ctx = ISContextMenu.get(pn, sx, sy)
        ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, S.v, false)
        ctx:setVisible(true)
        S.ctx = ctx
        S.carCtx = ctx
    end)
    check(ok, "the car's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.v then return end
    local rows = menuRows(S.ctx)
    say("2. the car's right-click menu at the cap: " .. #rows .. " rows: " .. table.concat(rows, " | "))
    local named = nil
    for _, r in ipairs(rows) do if r:lower():find("pump", 1, true) and r ~= VANILLA_PUMP_ROW then named = r end end
    check(named ~= nil, "the right-click menu's pump row is named for the pump's fuel (Roadworthy)", tostring(named))
    -- the row's own option, kept for the refuel (the game's ISContextMenu holds it, with ZeD drawing it or not)
    pcall(function()
        for _, o in ipairs(S.carCtx.options or {}) do
            if tostring(o.name):lower():find("pump", 1, true) and o.onSelect then S.pumpOpt = o end
        end
    end)
    local near = nil
    pcall(function() near = RDO.FuelClient.nearbyPumps(S.v) end)
    say("2. pumps in reach of the cap: gas " .. tostring(near and near.gas ~= nil) .. ", diesel " .. tostring(near and near.diesel ~= nil))
    shot("car_right_click_at_pump")
end)
-- 3. the pump's right-click menu, an empty gas can carried
step(10, function()
    closeMenu()
    if not S.v then return end
    pcall(function()
        S.can = p:getInventory():AddItem("Base.PetrolCan")
        local fc = S.can and S.can:getFluidContainer()
        if fc then fc:Empty() end
    end)
    say("3. an empty gas can carried: " .. tostring(S.can and S.can:getFullType()))
    local ok, err = pcall(function()
        local sx, sy = screenOf(S.pump:getSquare():getX() + 0.5, S.pump:getSquare():getY() + 0.5)
        local ctx = ISContextMenu.get(pn, sx, sy)
        ISWorldObjectContextMenu.doFillFuelMenu(S.pump, pn, ctx)
        ctx:setVisible(true)
        S.ctx = ctx
    end)
    check(ok, "the pump's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.v then return end
    local rows = menuRows(S.ctx)
    say("3. the pump's right-click menu: " .. #rows .. " rows: " .. table.concat(rows, " | "))
    local take = nil
    for _, r in ipairs(rows) do if r ~= getText("ContextMenu_TakeGasFromPump") and r:lower():find("gasoline", 1, true) then take = r end end
    check(take ~= nil, "the pump offers Roadworthy's Take gasoline", tostring(take))
    shot("pump_right_click")
end)
-- 4. the refuel, through the right-click row
step(10, function()
    closeMenu()
    if not S.v then return end
    local o = S.pumpOpt
    local ok, err = pcall(function() o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4, o.param5) end)
    check(o ~= nil and ok, "the pump row's own action starts", tostring(err or (o and o.name)))
    S.t1, S.nextLog = getTimestampMs(), 0
    -- (Dec 2 van run 1: nothing moved in 60 s and the car wasn't drawn: what the queue holds, every 5 s)
    local sq = nil
    pcall(function() sq = S.v:getSquare() end)
    say(string.format("4. the car on square %s, its script %s", sq and (sq:getX() .. "," .. sq:getY()) or "nil", tostring(S.v:getScriptName())))
end)
local function queueLine()
    local names = {}
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        for _, a in ipairs(q and q.queue or {}) do names[#names + 1] = tostring(a.Type) end
    end)
    local inArea = false
    pcall(function() inArea = S.v:isInArea(S.tank:getArea(), p) end)
    return string.format("queue [%s], the character at %.1f,%.1f, in the cap's area %s, tank %.1f, pump %s", table.concat(names, ", "),
        p:getX(), p:getY(), tostring(inArea), S.tank:getContainerContentAmount(), tostring(S.pump:getPipedFuelAmount()))
end
-- the tank filling (a picture half way), up to 60 s
step(5, function()
    if not S.v then return end
    local amt = S.tank:getContainerContentAmount()
    if not S.mid and amt >= S.fuel0 + 6 then S.mid = true; shot("refueling") end
    if getTimestampMs() >= S.t1 + S.nextLog then
        say(string.format("4. at %d s: %s", math.floor(S.nextLog / 1000), queueLine()))
        S.nextLog = S.nextLog + 5000
    end
    local busy = false
    pcall(function() busy = ISTimedActionQueue.isPlayerDoingAction(p) == true end)
    local full = amt >= S.tank:getContainerCapacity() - 0.5
    if (not full or busy) and getTimestampMs() - S.t1 < 60000 then return "wait" end
end)
step(30, function()
    if not S.v then return end
    local amt, cap = S.tank:getContainerContentAmount(), S.tank:getContainerCapacity()
    check(amt >= cap - 0.5, "the tank fills from the pump", string.format("%.1f -> %.1f of %.1f in %d s", S.fuel0, amt, cap, math.floor((getTimestampMs() - S.t1) / 1000)))
    local p1 = S.pump:getPipedFuelAmount()
    check(p1 < S.pump0, "the pump gives the fuel", tostring(S.pump0) .. " -> " .. tostring(p1))
    local d, wrong = RDO.Fuel.dieselFrac(S.v, S.tank), RDO.Fuel.wrongFrac(S.v, S.tank)
    check(d == 0 and wrong == 0, "Roadworthy records gasoline in the tank (nothing wrong for the engine)",
        "diesel share " .. tostring(d) .. ", wrong " .. tostring(wrong) .. ", modData rdoFuel " .. tostring(S.tank:getModData().rdoFuel))
    if not S.mid then shot("refueled") end
end)
-- the car, its key and the can taken away; home
step(10, function()
    pcall(function() ISTimedActionQueue.clear(p) end)
    pcall(function() if S.v then S.v:permanentlyRemove() end end)
    pcall(function() if S.key then p:getInventory():Remove(S.key) end end)
    pcall(function() if S.can then p:getInventory():Remove(S.can) end end)
    pcall(function() if S.pump then S.pumpSq:RemoveTileObject(S.pump) end end)
    tp(925.5, 13040.5)
    say("the car, its key, the can and the pump taken away; home to the drag strip")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        local ok, r = pcall(st.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
say("start (" .. #S.steps .. " steps)")
