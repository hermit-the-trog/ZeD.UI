-- ZeDUI/tools/qa/compat_top_a.lua  (Nov 28 2026, QA; tag ctop): the top-1,000 audit's "test first" mods that are installed,
-- with ZeD on (Build's ask, Hermit's OK). Run after the prelude and rt_kit.lua (compat_top_a.txt), with Authentic Z
-- (2335368829: Authentic Z - Current) and Containers! (2625625421: isoContainers) in the save's mod list. Logs and pictures,
-- the few hard checks below; what the pictures show is for QA's eye and the director's.
--   Authentic Z  the belt's slots as the game's hotbar has them (AuthZ hooks ISHotbar), ZeD's belt pictured; a big
--                backpack worn, its ZeD item card open and pictured (AuthZ's bag notes live in the game's tooltip,
--                ISToolTipInv, which ZeD's card does not use); the windows' weights in the same picture
--   Containers!  one of its containers (a vehicle: Base.isoContainer2) placed beside him; the game's Vehicle Mechanics
--                on it opens ZeD's Vehicle tab (MechanicsTab reads ISCarMechanicsOverlay.CarList, where the mod adds
--                its pictures); its trunk in the World window's loot, pictured
-- Pictures: Zomboid/Screenshots/zqa_ctop_*.png. Put back: the backpack taken off and away, the container removed,
-- him where he stood, both windows on Loot. grep "ZEDQA ctop".
if not RT then
    print("ZEDQA ctop ERR the kit (rt_kit.lua) did not run first"); print("ZEDQA ctop VERDICT FAIL 1"); print("ZEDQA ctop DONE")
    return
end
local Q = RT.make("ctop")
local S = { p = RT.p, pn = RT.pn }
local H = {}

function H.shot(name)
    pcall(function() getCore():TakeFullScreenshot("zqa_ctop_" .. name .. ".png") end)
    Q.say("PICTURE Zomboid/Screenshots/zqa_ctop_" .. name .. ".png")
end
function H.active(id)
    local on = false
    pcall(function() on = getActivatedMods():contains(id) end)
    return on
end

-- ===================================================================== setup
Q.step(2, function()
    S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
    RT.pairOpen()
    RT.charTab("loot")
    RT.worldTab("loot")
    S.az = H.active("Authentic Z - Current")
    S.ic = H.active("isoContainers")
    Q.say("mods on: Authentic Z - Current " .. tostring(S.az) .. ", isoContainers " .. tostring(S.ic))
    Q.check(S.az and S.ic, "both mods are loaded with ZeD")
end)

-- ===================================================================== Authentic Z: the belt
Q.step(20, function()
    local hb = ZeD.Belt and ZeD.Belt.hotbar and ZeD.Belt.hotbar(S.pn)
    local names = {}
    for i, sl in pairs((hb and hb.availableSlot) or {}) do
        names[#names + 1] = tostring(i) .. ":" .. tostring(sl.slotType or (sl.def and sl.def.type)) .. "(" .. tostring(sl.name or (sl.def and sl.def.name)) .. ")"
    end
    Q.check(hb ~= nil and #names > 0, "Authentic Z: the game's hotbar has its slots for ZeD's belt", #names .. " slots: " .. table.concat(names, ", "))
end)
Q.step(30, function() H.shot("belt") end)

-- ===================================================================== Authentic Z: a big backpack's card
Q.step(10, function()
    local ok, err = pcall(function()
        S.bag = S.p:getInventory():AddItem("Base.Bag_ALICEpack_Army")
        S.backWas = S.p:getClothingItem_Back()
        S.p:setClothingItem_Back(S.bag)
    end)
    Q.check(ok and S.bag ~= nil, "Authentic Z: a big backpack worn on his back", tostring(err))
end)
Q.step(20, function()
    local w = RT.cw()
    local c = w and w._mainContent
    if not (w and c and S.bag and w._updateDrawer) then Q.check(false, "Authentic Z: the backpack's card opens"); return end
    c._selectedItems = { [S.bag] = true }
    pcall(w._updateDrawer, c)
end)
Q.waitFor(2, 120, function()
    local w = RT.cw()
    return w ~= nil and w._drawerItem == S.bag and w._itemCard ~= nil and w._itemCard.item == S.bag
end, function(ok)
    Q.check(ok, "Authentic Z: the backpack's ZeD item card opens")
end)
Q.step(30, function() H.shot("bagcard") end)

-- ===================================================================== Containers!: a container beside him
Q.step(10, function()
    local w = RT.cw()
    if w and w._mainContent then w._mainContent._selectedItems = {}; pcall(w._updateDrawer, w._mainContent) end
    local sq = getCell():getGridSquare(math.floor(S.home.x) + 4, math.floor(S.home.y), math.floor(S.home.z))
    local ok, err = pcall(function() S.v = addVehicleDebug("Base.isoContainer2", IsoDirections.S, nil, sq) end)
    -- (Nov 28 2026: with the mod not loaded, an unknown name spawned an ordinary car; the vehicle's own script name)
    local sn = nil
    pcall(function() sn = S.v:getScriptName() end)
    Q.check(ok and S.v ~= nil and sn ~= nil and string.find(tostring(sn), "isoContainer2", 1, true) ~= nil,
        "Containers!: its container (Base.isoContainer2) placed beside him", "the vehicle's script " .. tostring(sn) .. (err and ("; " .. tostring(err)) or ""))
    if not (sn and string.find(tostring(sn), "isoContainer2", 1, true)) then
        pcall(function() S.v:permanentlyRemove() end)
        S.v = nil
    end
    S.ov = ISCarMechanicsOverlay and ISCarMechanicsOverlay.CarList and ISCarMechanicsOverlay.CarList["Base.isoContainer2"]
    Q.say("the mod's mechanics picture entry: " .. tostring(S.ov and S.ov.imgPrefix))
end)
Q.step(30, function()
    if not S.v then return end
    S.mech = true
    pcall(ISVehicleMenu.onMechanic, S.p, S.v)
end)
Q.waitFor(30, 1800, function()
    local w = RT.ww()
    return not S.mech or (ZeD.MechanicsTab and ZeD.MechanicsTab.isInspected and ZeD.MechanicsTab.isInspected(S.v) and w ~= nil and w._activeTab == "vehicle")
end, function(ok)
    if not S.mech then return end
    Q.check(ok, "Containers!: the game's Vehicle Mechanics on the container opens ZeD's Vehicle tab")
end)
Q.step(30, function() if S.mech then H.shot("mech") end end)
Q.step(10, function()
    RT.worldTab("loot")
    local names = {}
    pcall(function()
        for i = 1, S.v:getPartCount() do
            local pt = S.v:getPartByIndex(i - 1)
            if pt and pt:getItemContainer() then names[#names + 1] = tostring(pt:getId()) end
        end
    end)
    Q.say("the container's parts with a container: " .. table.concat(names, ", "))
end)
Q.step(40, function() H.shot("loot") end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    pcall(function() S.p:StopAllActionQueue() end)
    pcall(function() if S.bag then S.p:setClothingItem_Back(S.backWas); S.p:getInventory():Remove(S.bag) end end)
    pcall(function() if S.v then S.v:permanentlyRemove() end end)
    pcall(function() S.p:setX(S.home.x); S.p:setY(S.home.y); S.p:setZ(S.home.z); S.p:setLastX(S.home.x); S.p:setLastY(S.home.y) end)
    RT.charTab("loot")
    RT.worldTab("loot")
end)
Q.step(10, function()
    local kept = false
    pcall(function() kept = S.bag ~= nil and S.p:getInventory():contains(S.bag) end)
    Q.check(not kept, "put back: the backpack is taken away")
end)
Q.start()
