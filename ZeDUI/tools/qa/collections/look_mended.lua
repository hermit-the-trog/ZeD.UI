-- ZeDUI/tools/qa/collections/look_mended.lua  (Dec 23 2026, Build; tag lok): punch 353 in the game. A cow's page names her
-- breed (A17); a radio and a stove on plain cards in the Lite look, Off clear of the circle of On (B12); the one crate on
-- show picked keeps its heading (A2); three lists beside an object's card, pushed out and back again (A6: at 4K one goes,
-- on a small screen all may); a bed's and an armchair's row in the world menu draw the bed and the chair (B10).
-- Pictures look_mended_<size>_<name>.png.
--   py -3 whole_run.py 0 --look look_mended --wait 15 --gamecam [--small] [--ref <commit>]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local steps, i, at, fails, S = {}, 1, getTimestampMs(), 0, { used = {} }
local p = getPlayer()
local size0, liteWas, simpleWas = ZeD.currentSize, ZeD.Settings.lite, ZeD.Settings.devicesSimple
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function check(ok, name, d) if not ok then fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
local function shot(name) step(300, function() getCore():TakeFullScreenshot("look_mended_" .. name .. ".png") end); step(2500, function() end) end
local function freeSq()
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }) do
        local sq = getCell():getGridSquare(p:getX() + o[1], p:getY() + o[2], p:getZ())
        local k = o[1] .. "," .. o[2]
        if sq and not S.used[k] and sq:isFree(false) and not sq:HasTree() then S.used[k] = true; return sq end
    end
end
local function crate(sprite, what)
    local sq = freeSq()
    local o = IsoThumpable.new(getCell(), sq, sprite, false, {})
    o:setIsContainer(true); o:setIsThumpable(true); sq:AddSpecialObject(o)
    o:getContainer():setExplored(true)
    for _, t in ipairs(what) do o:getContainer():AddItem(t) end
    return o:getContainer()
end
local function shown()     -- the containers whose lists stand side by side now
    local w, t = RT.ww(), {}
    for _, ci in ipairs(w._mcSelected or {}) do t[#t + 1] = (w._containers[ci] or {}).inventory end
    return t
end
local function has(list, inv) for _, v in ipairs(list) do if v == inv then return true end end return false end
step(300, function()
    p:setPerkLevelDebug(Perks.Husbandry, 10)
    local def = AnimalDefinitions.getDef("cow")
    S.cow = addAnimal(getCell(), math.floor(p:getX()) + 3, math.floor(p:getY()) + 3, 0, "cow", def:getBreeds():get(0)); S.cow:addToWorld()
    S.a = crate("carpentry_01_16", { "Base.Hammer", "Base.Saw", "Base.Nails" })
    S.b = crate("carpentry_01_17", { "Base.Apple", "Base.Banana" })
    S.c = crate("carpentry_01_18", { "Base.Book", "Base.Newspaper" })
    local sq = freeSq()
    S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq); S.gen:setConnected(true); S.gen:setFuel(40); S.gen:setCondition(60)
    sq = freeSq()
    S.stove = IsoStove.new(getCell(), sq, getSprite("appliances_cooking_01_0")); sq:AddSpecialObject(S.stove)
    pcall(function() S.stove:createContainersFromSpriteProperties() end)
    local r = instanceItem("Base.RadioBlack"); p:getInventory():AddItem(r); p:setSecondaryHandItem(r)
end)
step(2500, function() end)
-- B10: what the game's own rows for a bed and a chair draw
step(300, function()
    local R = ZeD.ContextMenu.Registry
    local ctx = ISContextMenu.get(0, 200, 200)
    local function row(name, sprite, bare)
        local pr = getSprite(sprite):getProperties()   -- (named as the game names it, in his language)
        name = name or Translator.getMoveableDisplayName((pr:get("GroupName") or "") .. " " .. pr:get("CustomName"))
        local o = ctx:addOption(name, nil, nil)
        if not bare then o.iconTexture = getTexture(sprite):splitIcon() end   -- (a dryer's row comes with no picture)
        local sub = ISContextMenu:getNew(ctx); ctx:addSubMenu(o, sub)
        local obj = IsoObject.new(p:getCurrentSquare(), sprite, false)
        sub:addOption(getText("ContextMenu_Rest"), obj, nil, 0)
        local d = R._makeActionDef(o, 1, ctx, nil)
        return d.pxIcon or (d.iconTexture and "the piece's own picture") or "nothing"
    end
    local b, c = row("Single Bed with Black Frame", "furniture_bedding_01_8"), row("Blue Armchair", "furniture_seating_indoor_01_0")
    check(b == "bed", "a single bed's row draws the bed", b)
    check(c == "the piece's own picture", "a blue armchair's row draws the chair", c)
    local e = row(nil, "appliances_laundry_01_12", true)
    check(e == "the piece's own picture", "a clothing dryer's row draws the dryer", e)
    ctx:hideAndChildren()
end)
for _, size in ipairs({ "small", "large" }) do
    step(300, function() RT.pairShut(); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size) end)
    step(900, function() RT.pairOpen() end)
    step(1200, function() RT.worldTab("animals") end)
    step(1500, function() ZeD.AnimalsTab.showAnimal(RT.ww(), S.cow) end)
    step(900, function() check(ZeD.AnimalsData.getBreedLabel(S.cow) == getText("IGUI_Breed_angus"), "the cow's breed in the game's words", ZeD.AnimalsData.getBreedLabel(S.cow)) end)
    shot(size .. "_breed")
    step(300, function() ZeD.Settings.lite = function() return true end; ZeD.Settings.devicesSimple = function() return true end; ZeD_CharacterWindow.openTab(0, "radio") end)
    step(1500, function() end)
    shot(size .. "_lite_radio")
    step(300, function() ISTimedActionQueue.add(ISOvenUITimedAction:new(p, S.stove, nil)) end)
    step(3000, function() end)
    shot(size .. "_lite_stove")
    step(300, function() pcall(function() ZeD.Stations.unbind(p) end); ZeD.Settings.lite, ZeD.Settings.devicesSimple = liteWas, simpleWas; ZeD_WorldWindow.openTab(0, "loot") end)
    step(2500, function()   end)
    -- A2: the one on show picked
    step(300, function() check(ZeD_WorldWindow.toggleColumn(S.a, 0) == true, "the first crate picked", #shown()) end)
    step(1200, function()
        local w = RT.ww()
        say("on show " .. tostring(w._activeContainer) .. ", picked " .. #shown() .. ", columns " .. tostring(ZeD_WorldWindow._colCount and ZeD_WorldWindow._colCount(w)))
    end)
    step(300, function() ZeD_WorldWindow.toggleColumn(S.b, 0) end)
    step(900, function() ZeD_WorldWindow.toggleColumn(S.c, 0) end)
    step(1500, function() S.was, S.wide = shown(), RT.ww():getWidth(); check(#S.was >= 2, "lists side by side", #S.was .. " picked, " .. S.wide .. " wide") end)
    shot(size .. "_lists")
    step(300, function() check(ZeD.ObjectCards.open(p, "generator", S.gen), "a generator's card beside them") end)
    step(2000, function() S.left = #shown(); say("beside the card: " .. S.left .. " of " .. #S.was .. " left") end)
    shot(size .. "_lists_card")
    step(300, function() ZeD_WorldWindow.closeObjectCard(0) end)
    step(2500, function()
        local t, all = shown(), true
        for _, v in ipairs(S.was) do if not has(t, v) then all = false end end
        check(all and #t == #S.was, "the card shut: the same lists back", #t .. " of " .. #S.was .. ", " .. RT.ww():getWidth() .. " wide, was " .. S.wide)
    end)
    shot(size .. "_lists_back")
    step(300, function() ZeD_WorldWindow.closeColumns(RT.ww()) end)
    step(900, function() end)
end
step(500, function()
    ZeD.Settings.lite, ZeD.Settings.devicesSimple = liteWas, simpleWas
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size0)
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start, scale " .. ZeD.T.scale .. ", " .. #steps .. " steps")
