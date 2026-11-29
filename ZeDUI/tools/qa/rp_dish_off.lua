-- ZeDUI/tools/qa/rp_dish_off.lua  (Nov 28 2026, QA; tag rp_dish_off): in game on the QA save with Dishes OFF, built on
-- rt_kit.lua (rp_dish_off.txt). ZeD's dishwasher support must sit quiet without the mod: a game dishwasher
-- (appliances_cooking_01_72) placed beside him is listed under the game's own word for it, with no ZeD gears (no
-- face card) and no Lua error. Picture: rp_dish_off.png. Put back: the dishwasher taken away. grep "ZEDQA rp_dish_off".
if not RT then
    print("ZEDQA rp_dish_off ERR the kit (rt_kit.lua) did not run first"); print("ZEDQA rp_dish_off VERDICT FAIL 1"); print("ZEDQA rp_dish_off DONE")
    return
end
local Q = RT.make("rp_dish_off")
local S = { p = RT.p, pn = RT.pn }
local function inList(inv)
    local w = RT.ww()
    for i, e in ipairs((w and w._containers) or {}) do if e.inventory == inv then return i, e end end
    return nil
end
Q.step(2, function()
    S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
    RT.pairOpen()
    RT.worldTab("loot")
    local on = false
    pcall(function() on = getActivatedMods():contains("Dishes") end)
    Q.check(not on and Dishes == nil, "Dishes is off", "Dishes on " .. tostring(on) .. ", its global " .. tostring(Dishes ~= nil))
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local sq = getCell():getGridSquare(math.floor(S.home.x) + o[1], math.floor(S.home.y) + o[2], math.floor(S.home.z))
        if not S.obj and sq and sq:isFree(false) then
            pcall(function()
                S.obj = IsoObject.new(getCell(), sq, "appliances_cooking_01_72")
                S.obj:createContainersFromSpriteProperties()
                sq:AddTileObject(S.obj)
            end)
        end
    end
    S.inv = S.obj and S.obj:getContainer()
    Q.check(S.inv ~= nil, "the game's dishwasher (appliances_cooking_01_72) placed beside him", tostring(S.inv and S.inv:getType()))
    -- (Nov 28 2026: guarded, as rp_dish's H.lootRefresh: a caught call to nil is still logged as a Java exception in -debug)
    local w = RT.ww()
    if w and w.refreshContainers then pcall(function() w:refreshContainers() end) end
end)
Q.waitFor(5, 600, function() return S.inv == nil or inList(S.inv) ~= nil end, function(ok)
    local _, e = inList(S.inv)
    local ty = S.inv and S.inv:getType()
    local game = ty and getTextOrNull("IGUI_ContainerTitle_" .. tostring(ty))
    Q.check(ok and e ~= nil and (game == nil or e.name == game), "the World window lists it under the game's own word", tostring(e and e.name) .. " (the game: " .. tostring(game) .. ")")
    pcall(ZeD_WorldWindow.selectContainer, S.inv, 60, S.pn)
end)
Q.step(30, function()
    local keys = {}
    local c = RT.ww() and RT.ww()._mainContent
    for _, h in ipairs((c and c._cc and c._cc.hits) or {}) do keys[#keys + 1] = tostring(h.key) end
    local gears = false
    for _, k in ipairs(keys) do if k == "obj:ZeDDishwasher" then gears = true end end
    Q.check(not gears, "no ZeD dishwasher gears on its row without Dishes", table.concat(keys, ", "))
    pcall(function() getCore():TakeFullScreenshot("rp_dish_off.png") end)
    Q.say("PICTURE Zomboid/Screenshots/rp_dish_off.png | a game dishwasher with Dishes off: the game's word, no face card")
end)
Q.mark()
Q.step(5, function()
    pcall(function()
        local sq = S.obj and S.obj:getSquare()
        if sq then sq:transmitRemoveItemFromSquare(S.obj); if S.obj:getObjectIndex() >= 0 then sq:RemoveTileObject(S.obj) end end
    end)
    RT.worldTab("loot")
end)
Q.step(5, function()
    local idx = -1
    pcall(function() idx = S.obj:getObjectIndex() end)
    Q.check(idx < 0, "put back: the dishwasher is taken away")
end)
Q.start()
