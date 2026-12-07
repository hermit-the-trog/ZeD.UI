-- ZeDUI/tools/qa/mac/stress_build.lua  (Dec 7 2026, QA on the Mac laptop; tag sbd)
-- Turns a COPY of the ZeD-QA save into a crowded scene round the prelude's home square (the drag strip, 925,13040):
-- zombies walking everywhere, dead bodies on the ground, cars parked all round, and long loot lists (items on the
-- floor round the character, in the cars' trunks and in the character's own inventory). Run after zedqa_prelude.lua,
-- in a staged copy only (never the real ZeD-QA save); quit to the menu afterwards so the scene is saved.
-- The numbers below are the defaults; ZEDQA_STRESS = { zombies = .., bodies = .., cars = .., floor = .., bag = .. }
-- before the run changes them. grep "ZEDQA sbd". Ends "ZEDQA sbd DONE".
local function say(s) print("ZEDQA sbd " .. tostring(s)) end
local C = ZEDQA_STRESS or {}
local NZ, NB, NC, NF, NI = C.zombies or 300, C.bodies or 80, C.cars or 40, C.floor or 240, C.bag or 150
local p = getPlayer()
if not p then say("ERR no player"); say("DONE"); return end
p:setGodMod(true)
local cell = getCell()
local px, py = math.floor(p:getX()), math.floor(p:getY())
local rnd = ZombRand
local function sqAt(x, y) return cell:getGridSquare(x, y, 0) end
local function open(sq)
    return sq and sq:isOutside() and sq:getFloor() and sq:isFree(false) and not sq:getVehicleContainer()
        and not sq:getProperties():has(IsoFlagType.water)
end
local function spot(rmin, rmax)
    for _ = 1, 60 do
        local a = rnd(360) * math.pi / 180
        local r = rmin + rnd(math.max(1, rmax - rmin))
        local x, y = px + math.floor(math.cos(a) * r), py + math.floor(math.sin(a) * r)
        local sq = sqAt(x, y)
        if open(sq) then return sq, x, y end
    end
end
local function make(t)
    local it
    pcall(function() it = instanceItem(t) end)
    if not it then pcall(function() it = InventoryItemFactory.CreateItem(t) end) end
    return it
end
local ITEMS = { "Base.Apple", "Base.Hammer", "Base.Nails", "Base.TinnedBeans", "Base.WaterBottle", "Base.Bandage",
    "Base.Plank", "Base.Battery", "Base.Pencil", "Base.Screwdriver", "Base.CannedCorn", "Base.Crisps", "Base.Pop",
    "Base.Socks_Ankle", "Base.Tshirt_DefaultTEXTURE", "Base.Book", "Base.Magazine", "Base.Rope", "Base.Saw",
    "Base.DuctTape", "Base.Glue", "Base.Lighter", "Base.Matches", "Base.Torch", "Base.Pillow", "Base.Spoon" }
local made = { cars = 0, zombies = 0, bodies = 0, floor = 0, trunk = 0, bag = 0 }

-- cars: a ring round the strip, 8 to 30 tiles out
local NAMES = { "Base.CarNormal", "Base.SmallCar", "Base.PickUpTruck", "Base.PickUpVan", "Base.SUV", "Base.CarStationWagon",
    "Base.ModernCar", "Base.OffRoad", "Base.SportsCar", "Base.CarLuxury", "Base.StepVan", "Base.CarTaxi" }
local cars = {}
for i = 1, NC do
    local sq = spot(8, 30)
    if sq then
        local v
        pcall(function() v = addVehicleDebug(NAMES[(i - 1) % #NAMES + 1], IsoDirections.N, nil, sq) end)
        if v then made.cars = made.cars + 1; cars[#cars + 1] = v end
    end
end
-- dead bodies, 3 to 25 tiles out
for _ = 1, NB do
    local sq = spot(3, 25)
    if sq and pcall(function() createRandomDeadBody(sq, 10) end) then made.bodies = made.bodies + 1 end
end
-- zombies, in groups of ten, 12 to 50 tiles out
for _ = 1, math.ceil(NZ / 10) do
    local sq, x, y = spot(12, 50)
    if sq then
        local ok, list = pcall(function() return addZombiesInOutfit(x, y, 0, 10, nil, 50) end)
        if ok and list then made.zombies = made.zombies + (list.size and list:size() or 10) end
    end
end
-- the floor round the character: the square and its eight neighbours
for i = 1, NF do
    local sq = sqAt(px - 1 + (i % 3), py - 1 + (math.floor(i / 3) % 3))
    local it = make(ITEMS[(i - 1) % #ITEMS + 1])
    if sq and it and pcall(function() sq:AddWorldInventoryItem(it, 0.2 + rnd(60) / 100, 0.2 + rnd(60) / 100, 0) end) then
        made.floor = made.floor + 1
    end
end
-- every car's trunk: 20 items each
for _, v in ipairs(cars) do
    local part
    for _, id in ipairs({ "TruckBed", "TruckBedOpen", "TrunkDoor" }) do
        if not part then pcall(function() local pp = v:getPartById(id); if pp and pp:getItemContainer() then part = pp end end) end
    end
    if part then
        local c = part:getItemContainer()
        for j = 1, 20 do
            local it = make(ITEMS[(j - 1) % #ITEMS + 1])
            if it and pcall(function() c:AddItem(it) end) then made.trunk = made.trunk + 1 end
        end
    end
end
-- the character's own inventory
local inv = p:getInventory()
for i = 1, NI do
    local it = make(ITEMS[(i - 1) % #ITEMS + 1])
    if it and pcall(function() inv:AddItem(it) end) then made.bag = made.bag + 1 end
end
say(string.format("at %d,%d made: cars %d, zombies %d, bodies %d, floor items %d, trunk items %d, inventory items %d",
    px, py, made.cars, made.zombies, made.bodies, made.floor, made.trunk, made.bag))
local n = 0
local function later()
    n = n + 1
    if n < 120 then return end
    Events.OnTick.Remove(later)
    say("after 120 ticks: zombies in the cell " .. tostring(cell:getZombieList():size()) .. ", cars " .. tostring(cell:getVehicles():size()))
    say("DONE")
end
Events.OnTick.Add(later)
