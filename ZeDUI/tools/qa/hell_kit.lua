-- ZeDUI/tools/qa/hell_kit.lua  (Dec 7 2026, QA; tag hkit): the hellscape stress pass. The director, Dec 7: "lots of
-- cars everywhere, lots of zombies everywhere, lots of dead zombies everywhere, lots of things in containers, lots of
-- things on the ground. Make it look like a world that has gone through hell ... We want to bog it down."
-- Run ONLY on the throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Hell, hell_run.ps1): this kit checks the
-- world's name and refuses any other save. It defines the global HELL; hell_s1.lua, hell_s2.lua and hell_s3.lua each
-- call HELL.run(step, tag), which stages one step on top of the last (cumulative, a little each frame so the staging
-- itself does not stall the game) and then measures inside it:
--   staging, round the character at the QA home (the drag strip; the prelude moves it there):
--     wrecked and burnt cars 6 to 40 tiles out, their parts battered and their trunks full; live zombies 8 to 40 tiles
--     out (the character is invisible, unhurt and ignored); dead zombies 3 to 38 tiles out with loot on them, and some
--     inside the character's reach (the 3 x 3 the World window lists); wooden crates on the reach's corners and sides,
--     stuffed; a pile on every reach square; items strewn on the ground all round; the character's own bags filled
--   measuring, each scene 60 frames to settle then 300 recorded (OnRenderTick deltas):
--     shut   ZeD's windows shut (ZeD's HUD only)
--     loot   both windows on Loot (the World window lists every crate, corpse and pile in reach)
--     equip  Character on Equip, World on Loot
--     walk   both windows on Loot while the character is moved to a new spot every 1.5 s (each move makes the World
--            window read a new reach), 20 moves
--     game   ZeD in safe mode with the game's own inventory and loot windows up: the same world without ZeD's windows,
--            so ZeD's share of the slowdown can be read apart from the game's
--   "FRAME|<step>|<scene>|frames=N|avgMs=X|p95=Y|worst=Z|errs=E" per scene; two pictures a step,
--   hell_<size>_s<step>_shut.png (the world) and hell_<size>_s<step>_loot.png (both windows on Loot).
-- A step FAILs on a Lua error while it ran, a scene that recorded no frames, or ZeD not back after safe mode.
-- A step whose windows-shut frame takes longer than STOP_MS on average stops the climb: later steps say SKIP.
-- grep "ZEDQA hkit" / "ZEDQA hs1" / "ZEDQA hs2" / "ZEDQA hs3"; the FRAME lines are the numbers.
local function say0(s) print("ZEDQA hkit " .. tostring(s)) end
local okWorld, world = pcall(function() return getWorld():getWorld() end)
if not (okWorld and tostring(world):find("ZeD-Shots-Hell", 1, true)) then
    say0("FAIL the world is " .. tostring(world) .. ", not ZeD-Shots-Hell: this kit only runs on the throwaway save")
    local n0 = 0
    local function late()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(late)
        say0("VERDICT FAIL 1")
        say0("DONE")
    end
    Events.OnRenderTick.Add(late)
    return
end

local K = { stop = false, STOP_MS = 250 }
HELL = K
K.SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"

-- each step adds this much on top of the last; totals after step 3: 100 cars, 500 zombies, 500 dead (20 in reach),
-- 6 crates of 350 items, a pile of 140 on each of the 9 reach squares, 3,000 strewn items, 180 more in the bags
K.STEPS = {
    { name = "heavy",   cars = 30, zeds = 100, dead = 100, near = 6, crate = 100, pile = 40, strew = 500,  bag = 60 },
    { name = "heavier", cars = 30, zeds = 150, dead = 150, near = 6, crate = 100, pile = 40, strew = 1000, bag = 60 },
    { name = "worst",   cars = 40, zeds = 250, dead = 250, near = 8, crate = 150, pile = 60, strew = 1500, bag = 60 },
}
-- per frame while staging
K.PER = { cars = 2, zeds = 10, dead = 4, items = 150 }

K.ITEM_TRY = { "Base.TinnedBeans", "Base.TinnedSoup", "Base.CannedCorn", "Base.Apple", "Base.Banana", "Base.Bread",
    "Base.Crisps", "Base.Pop", "Base.WaterBottle", "Base.Bandage", "Base.Pills", "Base.Battery", "Base.Lighter",
    "Base.Matches", "Base.Pen", "Base.Pencil", "Base.Screwdriver", "Base.Hammer", "Base.Saw", "Base.Plank", "Base.Rope",
    "Base.Sheet", "Base.RippedSheets", "Base.Spoon", "Base.Fork", "Base.KitchenKnife", "Base.Pan", "Base.Pot",
    "Base.Book", "Base.Magazine", "Base.Newspaper", "Base.Wallet", "Base.CigarettePack", "Base.Bullets9mm",
    "Base.ShotgunShells", "Base.Pistol", "Base.BaseballBat", "Base.Axe", "Base.Crowbar", "Base.Nails", "Base.Socks",
    "Base.Hat_BaseballCap", "Base.Glasses_Sun", "Base.Bag_Schoolbag", "Base.Mug", "Base.Bowl", "Base.Scissors",
    "Base.DuctTape", "Base.Twine", "Base.Candle", "Base.Map", "Base.Garbagebag", "Base.Brick", "Base.Stone" }
K.CAR_TRY = { "Base.CarNormalBurnt", "Base.SmallCarBurnt", "Base.PickUpTruckBurnt", "Base.VanBurnt", "Base.ModernCarBurnt",
    "Base.SUVBurnt", "Base.TaxiBurnt", "Base.PickUpVanBurnt", "Base.CarNormal", "Base.SmallCar", "Base.SmallCar02",
    "Base.PickUpTruck", "Base.PickUpVan", "Base.Van", "Base.StepVan", "Base.SUV", "Base.ModernCar", "Base.ModernCar02",
    "Base.CarStationWagon", "Base.CarLuxury", "Base.OffRoad", "Base.SportsCar", "Base.CarTaxi", "Base.PickUpVanLights" }
K.ITEMS, K.CARS = {}, {}
for _, t in ipairs(K.ITEM_TRY) do if getScriptManager():FindItem(t) then K.ITEMS[#K.ITEMS + 1] = t end end
for _, t in ipairs(K.CAR_TRY) do
    local ok, s = pcall(function() return getScriptManager():getVehicle(t) end)
    if ok and s then K.CARS[#K.CARS + 1] = t end
end
say0("items " .. #K.ITEMS .. " of " .. #K.ITEM_TRY .. ", car kinds " .. #K.CARS .. " of " .. #K.CAR_TRY)

function K.rand(n) return ZombRand(n) end
function K.item() return K.ITEMS[K.rand(#K.ITEMS) + 1] end
function K.errs()
    local n = 0
    pcall(function() n = getLuaDebuggerErrorCount() end)
    return n
end
function K.p() return getPlayer() end
function K.sq(x, y) return getCell():getGridSquare(x, y, 0) end
-- an outdoor square r1 to r2 tiles from home (a ring), free, no tree, no car; nil after 40 tries
function K.ringSq(r1, r2, needFree)
    for _ = 1, 40 do
        local dx, dy = K.rand(2 * r2 + 1) - r2, K.rand(2 * r2 + 1) - r2
        local d = math.max(math.abs(dx), math.abs(dy))
        if d >= r1 then
            local sq = K.sq(K.hx + dx, K.hy + dy)
            local ok = false
            pcall(function()
                ok = sq ~= nil and sq:isOutside() and sq:getTree() == nil and sq:getVehicleContainer() == nil
                    and ((not needFree) or sq:isFree(false))
            end)
            if ok then return sq end
        end
    end
    return nil
end
function K.fillInv(inv, n)
    for _ = 1, n do pcall(function() inv:AddItem(K.item()) end) end
end

-- ---------------------------------------------------------------------------- staging
function K.car()
    local sq = K.ringSq(6, 40, true)
    if not sq then return false end
    local dirs = { IsoDirections.N, IsoDirections.E, IsoDirections.S, IsoDirections.W }
    local ok, v = pcall(function() return addVehicleDebug(K.CARS[K.rand(#K.CARS) + 1], dirs[K.rand(4) + 1], nil, sq) end)
    if not (ok and v) then return false end
    pcall(function()
        for i = 0, v:getPartCount() - 1 do
            local part = v:getPartByIndex(i)
            if part then
                pcall(function() part:setCondition(K.rand(70)) end)
                local c = part:getItemContainer()
                if c then K.fillInv(c, 10 + K.rand(25)) end
            end
        end
    end)
    return true
end
function K.live()
    local n = 0
    pcall(function() n = getCell():getZombieList():size() end)
    return n
end
function K.zeds(n)
    local sq = K.ringSq(6, 30, true)
    if not sq then return 0 end
    local got = 0
    pcall(function()
        local l = addZombiesInOutfit(sq:getX(), sq:getY(), 0, n, nil, 50)
        got = l and l:size() or 0
    end)
    return got
end
function K.body(sq)
    if not sq then return false end
    local made = false
    pcall(function()
        local z = createZombie(sq:getX() + 0.2 + K.rand(6) / 10, sq:getY() + 0.2 + K.rand(6) / 10, 0, nil, 0, IsoDirections.S)
        pcall(function() z:dressInRandomOutfit() end)
        pcall(function() z:DoZombieInventory() end)
        local b = IsoDeadBody.new(z, false)
        pcall(function() z:removeFromWorld() end)
        pcall(function() z:removeFromSquare() end)
        if b then
            made = true
            local c = b:getContainer()
            if c then K.fillInv(c, 3 + K.rand(8)) end
        end
    end)
    return made
end
function K.reach(i)
    -- the 3 x 3 round home, i = 1..9 (5 is home itself)
    local dx, dy = math.fmod(i - 1, 3) - 1, math.floor((i - 1) / 3) - 1
    return K.sq(K.hx + dx, K.hy + dy)
end
-- the crates go on the reach's corners and its west and east sides; north, south and home stay open, so every
-- crate is reachable (reach goes round solid things)
K.CRATE_AT = { 1, 3, 4, 6, 7, 9 }
function K.findInfo(pat)
    local infos = SpriteConfigManager.GetObjectInfoList()
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent and tostring(parent:getScriptObjectFullType()) == pat then return info end
    end
    return nil
end
function K.crate(sq)
    local p = K.p()
    local info = K.findInfo("Base.Wood_Crate_Lvl1")
    if not (info and sq) then return nil end
    local before = sq:getObjects():size()
    p:setBuildCheat(true)
    pcall(function()
        local b = ISBuildIsoEntity:new(p, info, 1, ISInventoryPaneContextMenu.getContainers(p))
        b.buildCheat = true; b.player = 0; b.sq = sq
        if b:isValid(sq) then b:create(sq:getX(), sq:getY(), 0, false, nil) end
    end)
    p:setBuildCheat(false)
    local objs = sq:getObjects()
    if objs:size() <= before then return nil end
    local o = objs:get(objs:size() - 1)
    pcall(function() o:getModData().ZeDHell = true end)
    return o
end
function K.crateOn(sq)
    local objs = sq and sq:getObjects()
    for i = 0, (objs and objs:size() or 0) - 1 do
        local o = objs:get(i)
        local tagged = false
        pcall(function() tagged = o:getModData().ZeDHell == true end)
        if tagged and o:getContainer() then return o end
    end
    return nil
end

-- the staging queue for one step: a list of jobs, each a count and a per-frame function returning how many it did
function K.jobs(st)
    local J = {}
    J[#J + 1] = { what = "cars", left = st.cars, fn = function(n) local d = 0; for _ = 1, n do if K.car() then d = d + 1 end end; return n, d end, per = K.PER.cars }
    J[#J + 1] = { what = "zombies", left = st.zeds, fn = function(n) return n, K.zeds(n) end, per = K.PER.zeds }
    J[#J + 1] = { what = "dead", left = st.dead, fn = function(n) local d = 0; for _ = 1, n do if K.body(K.ringSq(3, 38, false)) then d = d + 1 end end; return n, d end, per = K.PER.dead }
    J[#J + 1] = { what = "dead in reach", left = st.near, fn = function(n)
        local d = 0
        local spots = { 2, 8, 5, 2, 8, 2, 8, 5 }
        for _ = 1, n do if K.body(K.reach(spots[K.rand(#spots) + 1])) then d = d + 1 end end
        return n, d
    end, per = 2 }
    J[#J + 1] = { what = "crates", left = 1, fn = function()
        local d = 0
        for _, i in ipairs(K.CRATE_AT) do
            local sq = K.reach(i)
            local o = K.crateOn(sq) or K.crate(sq)
            if o and o:getContainer() then K.fillInv(o:getContainer(), st.crate); d = d + 1 end
        end
        return 1, d
    end, per = 1 }
    J[#J + 1] = { what = "piles", left = 9, fn = function(n)
        local d = 0
        for _ = 1, n do
            local sq = K.reach(10 - J.pileLeft)
            J.pileLeft = J.pileLeft - 1
            if sq then
                for _ = 1, st.pile do pcall(function() sq:AddWorldInventoryItem(K.item(), K.rand(90) / 100 + 0.05, K.rand(90) / 100 + 0.05, 0); d = d + 1 end) end
            end
        end
        return n, d
    end, per = 1 }
    J.pileLeft = 9
    J[#J + 1] = { what = "strewn", left = st.strew, fn = function(n)
        local d = 0
        for _ = 1, n do
            local sq = K.ringSq(2, 38, false)
            if sq then pcall(function() sq:AddWorldInventoryItem(K.item(), K.rand(90) / 100 + 0.05, K.rand(90) / 100 + 0.05, 0); d = d + 1 end) end
        end
        return n, d
    end, per = K.PER.items }
    J[#J + 1] = { what = "in the bags", left = 1, fn = function()
        local p = K.p()
        local d = 0
        pcall(function()
            local inv = p:getInventory()
            local items = inv:getItems()
            local bags = {}
            for i = 0, items:size() - 1 do
                local it = items:get(i)
                if instanceof(it, "InventoryContainer") then bags[#bags + 1] = it:getInventory() end
            end
            bags[#bags + 1] = inv
            for k = 1, st.bag do
                local b = bags[math.fmod(k - 1, #bags) + 1]
                pcall(function() b:AddItem(K.item()); d = d + 1 end)
            end
        end)
        return 1, d
    end, per = 1 }
    return J
end

-- ---------------------------------------------------------------------------- the windows
local CWm, WWm = ZeD_CharacterWindow, ZeD_WorldWindow
function K.CW() return CWm and CWm.getWindow() end
function K.WW() return WWm and WWm.getWindow() end
function K.closePair()
    if CWm.isOpen() and WWm.isOpen() then CWm.toggleBothPaired(0)
    else
        if CWm.isOpen() then CWm.toggle(0) end
        if WWm.isOpen() then WWm.close() end
    end
end
function K.openPair() if not (CWm.isOpen() and WWm.isOpen()) then CWm.toggleBothPaired(0) end end
function K.goTab(win, strip, tab)
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab then strip:onMouseDown(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
function K.onTabs(cTab, wTab)
    local cw, ww = K.CW(), K.WW()
    if not (cw and ww) then return false end
    local a = K.goTab(cw, cw._tabStripPanel, cTab)
    local b = K.goTab(ww, ww._actionTabStrip, wTab)
    return a and b and cw._activeTab == cTab and ww._activeTab == wTab
end
function K.moveTo(x, y)
    local p = K.p()
    p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0)
end
function K.shot(name)
    local f = "hell_" .. K.SZ .. "_" .. name .. ".png"
    -- (Dec 7 2026, Build: a 4K shot stalls about 1.5 s; hell_move.lua shoots while the recorder runs, so the shot's
    -- frames are left out of the frame record. K.R: the recorder below is declared after this function.)
    if K.R and K.R.on then K.R.skip = 3 end
    pcall(function() getCore():TakeFullScreenshot(f) end)
    return f
end

-- ---------------------------------------------------------------------------- the frame recorder
local R = { on = false, n = 0, sum = 0, ds = {}, last = 0, skip = 0 }
K.R = R
function R.reset() R.n, R.sum, R.ds, R.last, R.skip = 0, 0, {}, 0, 0 end
function R.tick()
    if not R.on then return end
    local t = getTimestampMs()
    -- (the frames round a screenshot, K.shot: not counted)
    if (R.skip or 0) > 0 then R.skip = R.skip - 1; R.last = t; return end
    if R.last > 0 then
        local d = t - R.last
        R.n = R.n + 1; R.sum = R.sum + d; R.ds[R.n] = d
    end
    R.last = t
end
function R.line(step, scene, errs)
    if R.n < 2 then return nil, "no frames" end
    local avg = R.sum / R.n
    table.sort(R.ds)
    local i95 = math.max(1, math.min(R.n, math.floor(R.n * 0.95 + 0.5)))
    return string.format("FRAME|s%d|%s|frames=%d|avgMs=%.1f|p95=%d|worst=%d|errs=%d", step, scene, R.n, avg, R.ds[i95], R.ds[R.n], errs), avg
end

-- ---------------------------------------------------------------------------- one step
-- A list of phases run one after another from OnRenderTick; each phase is { frames = n } (wait), or a function
-- returning true when done (it is called every frame until then).
function K.run(step, tag)
    local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
    local st = K.STEPS[step]
    if K.stop then
        say("SKIP step " .. step .. " (" .. st.name .. "): " .. tostring(K.stopWhy))
        local n0 = 0
        local function late()
            n0 = n0 + 1
            if n0 < 5 then return end
            Events.OnRenderTick.Remove(late)
            say("VERDICT PASS 0")
            say("DONE")
        end
        Events.OnRenderTick.Add(late)
        return
    end
    local p = K.p()
    pcall(function() p:setGodMod(true) end)
    pcall(function() p:setInvisible(true) end)
    pcall(function() p:setInvincible(true) end)
    pcall(function() p:setZombiesDontAttack(true) end)
    if ZEDQA_HOME then ZEDQA_HOME(tag) end
    K.hx, K.hy = math.floor(p:getX()), math.floor(p:getY())
    local pass, fail = 0, 0
    local function check(ok, what, detail)
        if ok then pass = pass + 1 else fail = fail + 1 end
        say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    end
    local E0 = K.errs()
    local jobs = K.jobs(st)
    local ji = 1
    local t0 = getTimestampMs()
    local made = {}
    local frames = {}
    local P = {}
    local scErr = 0
    -- staging, a little each frame
    P[#P + 1] = function()
        local j = jobs[ji]
        if not j then
            local parts = {}
            for _, jj in ipairs(jobs) do parts[#parts + 1] = jj.what .. " " .. tostring(made[jj.what] or 0) end
            say("live zombies in the loaded cells: " .. K.live())
            say("staged step " .. step .. " (" .. st.name .. ") in " .. math.floor((getTimestampMs() - t0) / 100) / 10 .. " s: " .. table.concat(parts, ", "))
            return true
        end
        local n = math.min(j.per, j.left)
        local used, did = j.fn(n)
        j.left = j.left - used
        made[j.what] = (made[j.what] or 0) + (did or 0)
        if j.left <= 0 then ji = ji + 1 end
        return false
    end
    P[#P + 1] = { frames = 90 }
    -- a scene: set up, settle, record
    local function scene(name, setup, check2)
        P[#P + 1] = function() scErr = K.errs(); local ok = true; if setup then ok = setup() end; return ok ~= false end
        P[#P + 1] = { frames = 60 }
        P[#P + 1] = function() R.reset(); R.on = true; return true end
        P[#P + 1] = function() return R.n >= 300 end
        P[#P + 1] = function()
            R.on = false
            local line, avg = R.line(step, name, K.errs() - scErr)
            if line then say(line); frames[name] = avg else check(false, "scene " .. name .. " recorded frames", "none") end
            if check2 then check2() end
            return true
        end
    end
    scene("shut", function() K.closePair(); return true end, function()
        say("shot " .. K.shot("s" .. step .. "_shut"))
    end)
    P[#P + 1] = { frames = 30 }
    scene("loot", function() K.openPair(); return K.onTabs("loot", "loot") end, function()
        local ww = K.WW()
        check(ww ~= nil and ww:isVisible(), "the World window is up on Loot in the " .. st.name .. " world")
        say("shot " .. K.shot("s" .. step .. "_loot"))
    end)
    P[#P + 1] = { frames = 30 }
    scene("equip", function() K.openPair(); return K.onTabs("equip", "loot") end)
    -- walk: twenty moves 1.5 s apart, windows on Loot, recording all the while
    local W = { n = 0, at = 0 }
    P[#P + 1] = function() K.openPair(); return K.onTabs("loot", "loot") end
    P[#P + 1] = { frames = 30 }
    P[#P + 1] = function() scErr = K.errs(); R.reset(); R.on = true; W.at = getTimestampMs(); return true end
    P[#P + 1] = function()
        if getTimestampMs() - W.at < 1500 then return false end
        W.at = getTimestampMs()
        W.n = W.n + 1
        if W.n > 20 then return true end
        local sq = K.ringSq(2, 14, true)
        if sq then K.moveTo(sq:getX() + 0.5, sq:getY() + 0.5) end
        return false
    end
    P[#P + 1] = function()
        R.on = false
        local line, avg = R.line(step, "walk", K.errs() - scErr)
        if line then say(line); frames.walk = avg else check(false, "scene walk recorded frames", "none") end
        K.moveTo(K.hx + 0.5, K.hy + 0.5)
        return true
    end
    P[#P + 1] = { frames = 60 }
    -- game: safe mode, the game's own inventory and loot windows up
    -- (the Safe mode option, as rt_system turns it: On is 2; put back as found, then a forced re-read)
    scene("game", function()
        K.closePair()
        local o = ZeD.Settings.safeModeOption
        K.safeWas = o:getValue()
        o:setValue(2)
        ZeD.Safe.reread()
        pcall(function() getPlayerInventory(0):setVisible(true) end)
        pcall(function() getPlayerLoot(0):setVisible(true) end)
        return true
    end, function()
        local on = ZeD.Safe.on()
        local vi, vl = false, false
        pcall(function() vi = getPlayerInventory(0):isVisible(); vl = getPlayerLoot(0):isVisible() end)
        say("safe mode on for the game scene: " .. tostring(on) .. ", the game's inventory " .. tostring(vi) .. ", loot " .. tostring(vl))
        say("shot " .. K.shot("s" .. step .. "_game"))
        pcall(function() getPlayerInventory(0):setVisible(false) end)
        pcall(function() getPlayerLoot(0):setVisible(false) end)
        pcall(function() ZeD.Settings.safeModeOption:setValue(K.safeWas or 1); ZeD.Safe.reread() end)
    end)
    P[#P + 1] = { frames = 60 }
    P[#P + 1] = function() K.openPair(); return true end
    P[#P + 1] = { frames = 30 }
    P[#P + 1] = function()
        local up = K.onTabs("loot", "loot")
        local on = ZeD.Safe.on()
        check(up and not on, "ZeD is back after safe mode, both windows on Loot", "safe mode " .. tostring(on))
        local e = K.errs() - E0
        check(e == 0, "no Lua error while step " .. step .. " ran", e .. " new")
        local sh, lo = frames.shut or 0, frames.loot or 0
        local gm = frames.game or 0
        say(string.format("SHARE|s%d|%s|shut=%.1f|loot=%.1f|equip=%.1f|walk=%.1f|game=%.1f|windows=%.1f|live=%d", step, st.name, sh, lo,
            frames.equip or 0, frames.walk or 0, gm, lo - sh, K.live()))
        if sh > K.STOP_MS then
            K.stop = true
            K.stopWhy = string.format("step %d's windows-shut frame averaged %.0f ms (over %d): the game gave out there", step, sh, K.STOP_MS)
            say("STOP " .. K.stopWhy)
        end
        say("end: " .. pass .. " pass, " .. fail .. " fail")
        say((fail == 0) and ("VERDICT PASS " .. pass) or ("VERDICT FAIL " .. fail))
        return true
    end
    -- the driver
    local pi, waitN = 1, nil
    local function tick()
        R.tick()
        local ph = P[pi]
        if not ph then
            Events.OnRenderTick.Remove(tick)
            say("DONE")
            return
        end
        local ok, done
        if type(ph) == "table" then
            waitN = (waitN or ph.frames) - 1
            done = waitN <= 0
            if done then waitN = nil end
            ok = true
        else
            ok, done = pcall(ph)
            if not ok then
                say("FAIL phase " .. pi .. " error: " .. tostring(done))
                say("VERDICT FAIL 1")
                Events.OnRenderTick.Remove(tick)
                say("DONE")
                return
            end
        end
        if done then pi = pi + 1 end
    end
    say("step " .. step .. " (" .. st.name .. ") at " .. K.hx .. "," .. K.hy .. ", screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight())
    Events.OnRenderTick.Add(tick)
end

-- (the runner counts DONE only after the bridge's own "run #" line, which is printed once this file returns: the
-- last lines go out a few frames later)
local endN = 0
local function endTick()
    endN = endN + 1
    if endN < 5 then return end
    Events.OnRenderTick.Remove(endTick)
    say0("ready: HELL.run(step, tag) for steps 1 to " .. #K.STEPS)
    say0("VERDICT PASS 1")
    say0("DONE")
end
Events.OnRenderTick.Add(endTick)
