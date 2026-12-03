-- ZeDUI/tools/qa/rw_diesel.lua  (Dec 2 2026, QA; tag rwd): IN GAME, Roadworthy's diesel side and ZeD's action bar words
-- for the mod's actions (Build c2acc902c: "a mod action derived from a game action gets that action's words"; the
-- drains read the mod's Draining, oil poured in POURING, the seat belt BUCKLING UP / UNBUCKLING). With ZeD and the
-- mods only. ONLY ON A THROWAWAY SAVE (Saves/Sandbox/ZeD-Shots-RwZed, rw_look_run.ps1 -Test rw_diesel -Only zed).
-- Built on rw_pump.lua's site: the car on the drag strip and a real Fossoil pump tile beside its filler cap. Here the
-- car is made diesel for this run (RDO.registerVehicle, the mod's own API for other mods' cars) and the pump diesel
-- (RDO.Fuel.setPumpType, what the mod's debug "Make this a Diesel pump" row does). Then, each with the bar's words:
--   1. the car's right-click menu at the cap: the pump row named for diesel
--   2. the refuel from the diesel pump: the tank fills, the pump gives, Roadworthy records diesel (nothing wrong)
--   3. Take diesel into an empty can at the pump: the can holds the mod's diesel
--   4. Drain fuel tank into an empty can (a wrench carried): the tank goes down
--   5. the engine oil drained on the ground (a wrench), then oil poured in from a jug
--   6. in the driver's seat, the seat belt on, then off
-- Each action's words are read while it runs, from ZeD.ActionBar.label and from the bar's own state (what it draws),
-- with a picture. Pictures rwdz_NN_<what>.png. grep "ZEDQA rwd".
local TAG = "rwd"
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
    local name = string.format("rwd%s_%02d_%s", SIDE, S.n, what)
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
    S.ok = (w == "ZeD-Shots-RwZed") and Z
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
    -- the car made diesel for this run (the mod's own API for other mods' cars; this save only, in memory)
    pcall(function() RDO.registerVehicle("Base.ModernCar", { cat = "sedan", year = 1993, drive = "fwd", fuel = "diesel" }) end)
    pcall(function() say("0. Base.ModernCar runs on " .. tostring(RDO.Profiles.get("Base.ModernCar", getScriptManager():getVehicle("Base.ModernCar")).spec.fuel)) end)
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
                    pcall(function() RDO.Fuel.setPumpType(obj, "diesel"); t = RDO.Fuel.pumpType(obj) end)
                    pcall(function() amt = obj:getPipedFuelAmount() end)
                    pcall(function() seen = ISVehiclePartMenu.getNearbyFuelPump(v) end)
                    local seesIt = seen ~= nil and seen:getSquare() == q
                    tried[#tried + 1] = (ax + dx) .. "," .. (ay + dy) .. " " .. tostring(t) .. " " .. tostring(amt) .. (seesIt and " seen" or "")
                    if obj and t == "diesel" and seesIt then
                        S.pump, S.pumpSq = obj, q
                    else
                        pcall(function() q:RemoveTileObject(obj) end)
                    end
                end
            end
        end end
    end
    say("0. pump squares tried round the cap " .. ax .. "," .. ay .. ": " .. table.concat(tried, "; "))
    check(S.pump ~= nil, "a Fossoil pump beside the car's filler cap, made diesel (the mod's debug row), seen by the game's pump finder",
        S.pump and (S.pumpSq:getX() .. "," .. S.pumpSq:getY() .. ", grid power " .. tostring(S.pumpSq:hasGridPower())) or "")
    if not S.pump then pcall(function() v:permanentlyRemove() end); S.v = nil end
end)
step(10, function()
    if not S.ok then return end
    check(S.v ~= nil, "a diesel car stands with its filler cap by a diesel pump", "the drag strip, spot " .. tostring(S.si))
    local v = S.v
    if not v then return end
    pcall(function() v:repair() end)
    pcall(function() if v:isKeysInIgnition() then v:setKeysInIgnition(false) end end)
    pcall(function() S.key = p:getInventory():AddItem(v:createVehicleKey()) end)
    S.tank = v:getPartById("GasTank")
    pcall(function() S.tank:setContainerContentAmount(S.tank:getContainerCapacity() - 15) end)
    S.fuel0 = S.tank:getContainerContentAmount()
    -- (Dec 3 2026: Roadworthy can spawn a car with some wrong fuel in it, 0.757 diesel on one run: the check after the
    -- refuel expects the mix, the old fuel plus the pump's diesel)
    S.d0 = 1; pcall(function() S.d0 = RDO.Fuel.dieselFrac(v, S.tank) or 1 end)
    S.pump0 = S.pump:getPipedFuelAmount()
    say(string.format("0. the tank %.1f of %.1f; the pump %s; Roadworthy: the engine runs on %s, the tank's diesel share %s",
        S.fuel0, S.tank:getContainerCapacity(), tostring(S.pump0), tostring(RDO.Fuel.nativeType(v)), tostring(RDO.Fuel.dieselFrac(v))))
    -- the character at the filler cap, facing the car
    tp(math.floor(S.ac:getX()) + 0.5, math.floor(S.ac:getY()) + 0.5)
    pcall(function() p:faceThisObject(v) end)
end)

-- ---- the bar's words for the action running now
local function curAction()
    local cur = nil
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        cur = q and q.queue and q.queue[1]
    end)
    return cur
end
local function queueNames()
    local names = {}
    pcall(function()
        local q = ISTimedActionQueue.getTimedActionQueue(p)
        for _, a in ipairs(q and q.queue or {}) do names[#names + 1] = tostring(a.Type) end
    end)
    return table.concat(names, ", ")
end
local function up(s) return (ZeD and ZeD.upper) and ZeD.upper(s) or string.upper(s) end
local function trAct(cls)
    local s = nil
    pcall(function() s = ZeD.tr("UI_ZeD_Act_" .. cls) end)
    return s
end
local function drainWords()
    local ok, s = pcall(getText, "IGUI_RDO_Job_Drain")
    if ok and type(s) == "string" and s ~= "" and s ~= "IGUI_RDO_Job_Drain" then return up(s) end
    return "DRAINING"
end

-- act(name, queueFn, cls, want, opts): queueFn queues the action; when the running action is cls its words are read
-- (want: the words expected, or nil for "anything but WORKING"); opts.full lets it finish (opts.done(): the end
-- reached), else it is stopped once opts.moved() says it is doing its work, or after opts.runMs (6 s)
local function act(name, queueFn, cls, want, opts)
    opts = opts or {}
    step(10, function()
        if not S.v then return end
        pcall(function() ISTimedActionQueue.clear(p) end)
        S.a = { t0 = getTimestampMs(), seen = nil, words = nil, bar = nil }
        local ok, err = pcall(queueFn)
        if not ok then check(false, name .. ": the action is queued", tostring(err)) ; S.a.dead = true end
        say(name .. ": queued [" .. queueNames() .. "]")
    end)
    step(5, function()
        if not S.v or S.a.dead then return end
        local a = S.a
        local now = getTimestampMs()
        local cur = curAction()
        if cur and cur.Type == cls then
            if not a.seen then
                a.seen = now
                pcall(function() a.words = ZeD.ActionBar.label(cur) end)
                pcall(function() local st = ZeD.ActionBar.state(p, pn); a.bar = st and st.label end)
            end
            if not a.shot and now - a.seen > 1500 then
                a.shot = true
                pcall(function() local st = ZeD.ActionBar.state(p, pn); if st and st.label then a.bar = st.label end end)
                shot(name:gsub("[^%w]+", "_"))
            end
            if opts.full then
                if now - a.t0 < (opts.maxMs or 90000) then return "wait" end
            else
                local moved = (not opts.moved) or opts.moved()
                if not (a.shot and moved) and now - a.seen < (opts.runMs or 6000) then return "wait" end
            end
        elseif not a.seen then
            if now - a.t0 < 45000 then return "wait" end
        elseif opts.full and not (opts.done and opts.done()) and now - a.t0 < (opts.maxMs or 90000) and cur then
            return "wait"
        end
        local w = a.words
        local good = w ~= nil and w ~= "" and w ~= "WORKING" and (want == nil or w == want)
        check(a.seen ~= nil, name .. ": the action runs", a.seen and "" or ("the queue never ran " .. cls .. ": [" .. queueNames() .. "]"))
        if a.seen then
            check(good, name .. ": the action bar reads " .. tostring(want or "its own words (not WORKING)"), "label " .. tostring(w))
            check(a.bar == w, name .. ": the bar draws those words", "the bar's state " .. tostring(a.bar))
        end
        a.moved = opts.moved and opts.moved() or nil
        if not opts.full then pcall(function() ISTimedActionQueue.clear(p) end) end
    end)
    if opts.after then step(20, function() if S.v and S.a and S.a.seen then opts.after() end end) end
end

-- 1. the car's right-click menu at the cap: the pump row named for diesel
step(10, function()
    if not S.v then return end
    local ok, err = pcall(function()
        local sx, sy = screenOf(S.ac:getX(), S.ac:getY())
        local ctx = ISContextMenu.get(pn, sx, sy)
        ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, S.v, false)
        ctx:setVisible(true)
        S.ctx = ctx
    end)
    check(ok, "the car's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.v then return end
    local rows = menuRows(S.ctx)
    say("1. the car's right-click menu at the cap: " .. #rows .. " rows: " .. table.concat(rows, " | "))
    local dname = getText("IGUI_RDO_Fuel_Type_diesel"):lower()
    local named = nil
    for _, r in ipairs(rows) do if r:lower():find("pump", 1, true) and r:lower():find(dname, 1, true) then named = r end end
    check(named ~= nil, "the right-click menu's pump row is named for diesel (Roadworthy)", tostring(named))
    shot("car_right_click_diesel_pump")
end)
step(10, function() closeMenu() end)

-- 2. the refuel from the diesel pump (the mod's own pump row: RDO.FuelClient.onPump)
act("2. refuel from the diesel pump", function() RDO.FuelClient.onPump(p, S.tank, S.pump) end, "ISRefuelFromGasPump", nil,
    { full = true, maxMs = 90000, done = function() return S.tank:getContainerContentAmount() >= S.tank:getContainerCapacity() - 0.5 end })
step(30, function()
    if not S.v then return end
    local amt, cap = S.tank:getContainerContentAmount(), S.tank:getContainerCapacity()
    check(amt >= cap - 0.5, "2. the tank fills from the diesel pump", string.format("%.1f -> %.1f of %.1f", S.fuel0, amt, cap))
    local p1 = S.pump:getPipedFuelAmount()
    check(p1 < S.pump0, "2. the pump gives the fuel", tostring(S.pump0) .. " -> " .. tostring(p1))
    local d, wrong = RDO.Fuel.dieselFrac(S.v, S.tank), RDO.Fuel.wrongFrac(S.v, S.tank)
    local want = (amt > 0) and (S.fuel0 * S.d0 + (amt - S.fuel0)) / amt or 1
    check(type(d) == "number" and math.abs(d - want) <= 0.01, "2. Roadworthy records the pump's fuel as diesel (the old fuel plus diesel)",
        string.format("diesel share %s (expected %.3f from %.1f L at %.3f + %.1f L diesel), wrong %s, modData rdoFuel %s",
            tostring(d), want, S.fuel0, S.d0, amt - S.fuel0, tostring(wrong), tostring(S.tank:getModData().rdoFuel)))
end)

-- 3. Take diesel into an empty can at the pump
step(10, function()
    if not S.v then return end
    pcall(function()
        S.can = p:getInventory():AddItem("Base.PetrolCan")
        local fc = S.can and S.can:getFluidContainer()
        if fc then fc:Empty() end
    end)
    say("3. an empty gas can carried: " .. tostring(S.can and S.can:getFullType()))
end)
act("3. take diesel into a can", function() RDO.FuelClient.onTakeDiesel(nil, S.pump, { S.can }, pn) end, "RDO_ISTakeDiesel", trAct("ISTakeFuel"),
    { full = true, maxMs = 60000, done = function()
        local fc = S.can and S.can:getFluidContainer()
        return fc ~= nil and fc:getFreeCapacity() < 0.05
    end })
step(20, function()
    if not S.v then return end
    local fc = S.can and S.can:getFluidContainer()
    local amt, frac = fc and fc:getAmount() or 0, nil
    pcall(function() frac = RDO.Fuel.containerDieselFrac(fc) end)
    check(amt > 0.5 and frac ~= nil and frac >= 0.995, "3. the can holds the mod's diesel", string.format("%.1f L, diesel share %s", amt, tostring(frac)))
end)

-- 4. Drain fuel tank into an empty can, a wrench carried
step(10, function()
    if not S.v then return end
    pcall(function() S.wrench = p:getInventory():AddItem("Base.Wrench") end)
    pcall(function()
        S.can2 = p:getInventory():AddItem("Base.PetrolCan")
        local fc = S.can2 and S.can2:getFluidContainer()
        if fc then fc:Empty() end
    end)
    S.tankBefore = S.tank:getContainerContentAmount()
    say(string.format("4. a wrench (%s) and a second empty can carried; the tank %.1f", tostring(S.wrench and S.wrench:getFullType()), S.tankBefore))
end)
act("4. drain the fuel tank", function() RDO.FuelClient.onDrain(p, S.tank, S.can2) end, "RDO_ISDrainFuelTank", drainWords(),
    { runMs = 20000, moved = function() return S.tank:getContainerContentAmount() < S.tankBefore - 0.3 end })
step(10, function()
    if not S.v or not (S.a and S.a.seen) then return end
    local amt = S.tank:getContainerContentAmount()
    check(amt < S.tankBefore - 0.3, "4. the tank goes down while it drains", string.format("%.1f -> %.1f", S.tankBefore, amt))
end)

-- 5. the engine oil: drained on the ground (a wrench), then poured in from a jug
local M = RDO.Maint
local function oilLevel()
    local lv = nil
    pcall(function() lv = M.engineAmount(S.v, "oil") end)
    return lv
end
step(10, function()
    if not S.v then return end
    S.oil0 = oilLevel()
    say("5. the engine oil before: " .. tostring(S.oil0))
end)
act("5a. drain the engine oil", function() RDO.MaintUI.onDrain(p, S.v, "oil", nil) end, "ISRDOEngineFluid", drainWords(),
    { runMs = 15000, moved = function() local l = oilLevel(); return type(l) == "number" and type(S.oil0) == "number" and l < S.oil0 end })
step(10, function()
    if not S.v then return end
    say("5. the engine oil after the drain: " .. tostring(oilLevel()))
    pcall(function()
        S.jug = p:getInventory():AddItem("RDO.MotorOilJug")
        local fc = S.jug and S.jug:getFluidContainer()
        if fc then fc:Empty(); fc:addFluid(M.fluid("MotorOil"), math.min(2, fc:getCapacity())) end
    end)
    local fc = S.jug and S.jug:getFluidContainer()
    say("5. a jug of motor oil carried: " .. tostring(S.jug and S.jug:getFullType()) .. ", " .. tostring(fc and fc:getAmount()) .. " L")
    S.oil1 = oilLevel()
end)
act("5b. pour oil into the engine", function() RDO.MaintUI.onAdd(p, S.v, "oil", S.jug) end, "ISRDOEngineFluid", trAct("ISFluidTransferAction"),
    { runMs = 15000, moved = function() local l = oilLevel(); return type(l) == "number" and type(S.oil1) == "number" and l > S.oil1 end })
step(10, function()
    if not S.v then return end
    say("5. the engine oil after pouring: " .. tostring(oilLevel()))
end)

-- 6. the seat belt, in the driver's seat
step(10, function()
    if not S.v then return end
    pcall(function() ISTimedActionQueue.clear(p) end)
    -- (Dec 3 2026: through the game's own Enter Vehicle, which walks to the door first. A bare ISEnterVehicle from the
    -- engine bay did nothing on 42.22: its start() gives up more than 2 squares from the door)
    pcall(function() ISVehicleMenu.onEnter(p, S.v, 0) end)
    S.t6 = getTimestampMs()
end)
step(10, function()
    if not S.v then return end
    -- (Dec 3 2026: seated AND the get-in finished: the belt step clears the queue first, and clearing a get-in still
    -- running took the character back out on the night run)
    if (p:getVehicle() ~= S.v or curAction() ~= nil) and getTimestampMs() - S.t6 < 20000 then return "wait" end
    check(p:getVehicle() == S.v, "6. the character sits in the driver's seat", tostring(p:getVehicle()))
end)
-- (Dec 3 2026: the mod's belt takes 35 and 22 ticks, done before the first look on the night run; made longer here
-- so the bar can be read and pictured while it runs. It still ends in the mod's own perform.)
local function belt(on)
    local a = ISRDOSeatbelt:new(p, S.v, on)
    a.maxTime = 400
    ISTimedActionQueue.add(a)
end
act("6a. buckle the seat belt", function() belt(true) end, "ISRDOSeatbelt", "BUCKLING UP",
    { full = true, maxMs = 20000, done = function() return curAction() == nil end })
step(10, function()
    if not S.v then return end
    local on = nil; pcall(function() on = RDO.Belt.isOn(p) end)
    check(on == true, "6a. the belt is on after buckling (Roadworthy)", tostring(on))
end)
act("6b. unbuckle the seat belt", function() belt(false) end, "ISRDOSeatbelt", "UNBUCKLING",
    { full = true, maxMs = 20000, done = function() return curAction() == nil end })
step(10, function()
    if not S.v then return end
    local on = nil; pcall(function() on = RDO.Belt.isOn(p) end)
    check(on == false, "6b. the belt is off after unbuckling (Roadworthy)", tostring(on))
end)
step(10, function()
    pcall(function() if p:getVehicle() then ISTimedActionQueue.add(ISExitVehicle:new(p)) end end)
end)
step(120, function() end)

-- the car, its key, the cans, the jug, the wrench and the pump taken away; home
step(10, function()
    pcall(function() ISTimedActionQueue.clear(p) end)
    pcall(function() if p:getVehicle() then p:getVehicle():exit(p) end end)
    pcall(function() if S.v then S.v:permanentlyRemove() end end)
    for _, it in ipairs({ "key", "can", "can2", "jug", "wrench" }) do
        pcall(function() if S[it] then p:getInventory():Remove(S[it]) end end)
    end
    pcall(function() if S.pump then S.pumpSq:RemoveTileObject(S.pump) end end)
    tp(925.5, 13040.5)
    say("the car, its key, the cans, the jug, the wrench and the pump taken away; home to the drag strip")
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
