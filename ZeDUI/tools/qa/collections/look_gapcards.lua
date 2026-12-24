-- ZeDUI/tools/qa/collections/look_gapcards.lua  (Dec 23 2026, Build; tag lok): punch 351 on what look_gaps.lua does not reach. Object
-- cards (generator, campfire, washer, stove, fluid, farm plot, placement) and the radio with Devices on Simple, the Fishing tab
-- with its Trophy wall button, the Maps tab's tools and note box, a pick in Craft at half width, a typed Find, the Journal with
-- an entry, two bags side by side, at both text sizes, for gap_watch.lua (--gaps) to measure the lines beside the buttons.
-- ZEDQA_LOOK_ARG "pics": a full picture of each too.
--   py -3 whole_run.py 0 --look look_gapcards --gaps --wait 15 [--arg pics --gamecam] [--ref <commit>] [--small]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails, S, steps = 0, { used = {}, given = {}, placed = {} }, {}
local p, PICS = getPlayer(), ZEDQA_LOOK_ARG == "pics"
local inv, size = p:getInventory(), nil
local OC = ZeD.ObjectCards
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function see(tag, fn, ms)
    local name = size .. "_" .. tag
    step(100, function() ZEDQA_GAPS_AT = tag; fn() end)
    step(ms or 1500, function() end)
    if PICS then
        step(100, function() getCore():TakeFullScreenshot("look_gapcards_" .. name .. ".png") end)
        step(2500, function() end)
    end
end
local function give(t) local it = nil; pcall(function() it = inv:AddItem(t) end); if it then S.given[#S.given + 1] = it else say("not made: " .. t) end; return it end
local function freeSq()
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 2, 0 }, { 0, 2 } }) do
        local sq = getCell():getGridSquare(p:getX() + o[1], p:getY() + o[2], p:getZ())
        local k = o[1] .. "," .. o[2]
        if sq and not S.used[k] and sq:isFree(false) and not sq:HasTree() then S.used[k] = true; return sq end
    end
end
local function shut() pcall(function() ZeD_WorldWindow.closeObjectCard(0) end) end
local function open(kind, obj) shut(); local ok = OC.open(p, kind, obj); if not ok then say("no card: " .. kind) end end
local function special(o, sq) sq:AddSpecialObject(o); if o:getObjectIndex() < 0 then sq:AddTileObject(o) end; S.placed[#S.placed + 1] = o; return o end
step(300, function() RT.pairOpen() end)
step(2500, function() ZeD_Window.resetLayout() end)
step(500, function()
    S.size = ZeD.currentSize
    for _, t in ipairs({ "Base.Log", "Base.Log", "Base.Twigs", "Base.Newspaper", "Base.Lighter", "Base.PetrolCan", "Base.Pencil", "Base.Pen",
        "Base.Eraser", "Base.FishingRod", "Base.Hammer", "Base.Saw", "Base.Plank", "Base.Plank", "Base.Nails", "Base.HempSeed", "Base.CabbageSeed" }) do give(t) end
    S.map, S.bottle, S.pack, S.duffel = give("Base.Map"), give("Base.WaterBottle"), give("Base.Bag_Schoolbag"), give("Base.Bag_DuffelBag")
    pcall(function() S.bottle:getFluidContainer():addFluid(Fluid.Water, 1.0) end)
    p:setClothingItem_Back(S.pack); p:setSecondaryHandItem(S.duffel)
    local sq = freeSq()
    S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq); S.gen:setConnected(true); S.gen:setFuel(40); S.gen:setCondition(60)
    S.fireSq = freeSq(); SCampfireSystem.instance:addCampfire(S.fireSq)
    sq = freeSq()
    for i = 0, 47 do
        local n = "appliances_laundry_01_" .. i
        local pr = getSprite(n) and getSprite(n):getProperties()
        if pr and pr:has("IsoType") and pr:get("IsoType") == "IsoClothingWasher" then S.washer = special(IsoClothingWasher.new(getCell(), sq, getSprite(n)), sq); break end
    end
    pcall(function() S.washer:createContainersFromSpriteProperties() end)
    sq = freeSq()
    S.stove = special(IsoStove.new(getCell(), sq, getSprite("appliances_cooking_01_0")), sq)
    pcall(function() S.stove:createContainersFromSpriteProperties() end)
    S.farmSq = freeSq(); pcall(function() SFarmingSystem.instance:plow(S.farmSq) end)
    local wi = p:getCurrentSquare():AddWorldInventoryItem(instanceItem("Base.Hammer"), 0.5, 0.5, 0)
    S.world = wi and wi:getWorldItem()
end)
step(4000, function() end)
for _, sz in ipairs({ "small", "large" }) do
    size = sz
    step(300, function() RT.pairShut(); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, sz) end)
    step(600, function() RT.pairOpen() end)
    step(1200, function() end)
    see("generator", function() open("generator", S.gen) end)
    see("fire", function() local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq); open("fire", lo and lo:getIsoObject()) end)
    see("farm", function() local lo = CFarmingSystem.instance:getLuaObjectOnSquare(S.farmSq); open("plant", lo and lo:getIsoObject()) end)
    see("fluid", function() open("fluid", { container = ISFluidContainer:new(S.bottle:getFluidContainer()) }) end)
    see("washer", function() open("laundry", S.washer) end)
    see("placement", function() open("place3d", S.world) end)
    step(100, function() shut(); S.simple = ZeD.Settings.devicesSimple; ZeD.Settings.devicesSimple = function() return true end end)
    see("generator_simple", function() open("generator", S.gen) end)
    see("washer_simple", function() open("laundry", S.washer) end)
    see("stove_simple", function() shut(); ISTimedActionQueue.add(ISOvenUITimedAction:new(p, S.stove, nil)) end, 3000)
    see("radio_simple", function() ZeD_CharacterWindow.openTab(0, "radio") end)
    step(100, function() ZeD.Settings.devicesSimple = S.simple end)
    see("fishing", function() S.vis = S.vis or ZeD.FishingLog.visible; ZeD.FishingLog.visible = function() return true end; ZeD_WorldWindow.openTab(0, "fishing") end)
    step(100, function() ZeD.FishingLog.visible = S.vis end)
    see("maps_tools", function() ZeD_WorldWindow.openTab(0, "maps"); RT.ww()._mapToolsExpanded = true end)
    see("maps_note", function() RT.ww()._mapToolsExpanded = false; RT.ww()._mapActiveTool = "text" end)
    step(900, function() RT.ww()._mapActiveTool = nil; pcall(function() ZeD.Stations.unbind(p) end); ZeD_WorldWindow.openTab(0, "craft") end)
    see("craft_pick", function()
        local w = RT.ww()
        local st = w._craftState
        local row = st and st.filteredCache and st.filteredCache[1]
        local id = row and row.entry and row.entry.name
        if id then ZeD.CraftingCore.handleRecipeClick(st, id) else say("no recipe to pick") end
    end)
    step(100, function() RT.charTab("equip") end)
    step(900, function() end)   -- (a tab's field is made as the tab draws)
    see("find_typed", function()
        local f = RT.cw()._findFields and RT.cw()._findFields.equip
        if f and f.input then f.input:setText("be") else say("no Find field") end
    end)
    step(100, function() ZeD.TabFind.clear(RT.cw(), "equip"); RT.charTab("loot") end)
    see("furniture", function() ZeD_WorldWindow.openTab(0, "furniture") end)
    see("mechanics", function() ZeD_WorldWindow.openTab(0, "vehicle") end)
    step(100, function() ZeD_WorldWindow.openTab(0, "loot"); RT.charTab("loot") end)
    see("two_bags", function()
        local w = RT.cw(); local c = w._mainContent
        local R = ZeD.InventoryRenderer
        say("containers: " .. tostring(#(w._containers or {})))
        w._mcSelected, w._mainVisible = { 2 }, true
        c._selectedContainers, c._containers = { 2, 1 }, w._containers
        R.rebuildColStates(c); c._activeCol = 2
    end)
end
step(600, function()
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, S.size)
    shut()
    say("places told: " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.n) .. " in " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.frames) .. " redraws")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local at, i = getTimestampMs(), 1
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. " (" .. tostring(ZEDQA_GAPS_AT) .. "): " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start, " .. #steps .. " steps")
