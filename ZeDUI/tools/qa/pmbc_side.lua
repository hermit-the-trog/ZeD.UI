-- ZeDUI/tools/qa/pmbc_side.lua  (Dec 4 2026, QA; tag pmbc): IN GAME, two mods a Workshop player asked about on the
-- stable page (Qadrix Hackin): Picking Meister (3422220305, P4PickingMeister) and Better Containers (3586216562,
-- EURY_CONTAINERS). ONLY ON A THROWAWAY SAVE (pmbc_run.ps1 makes and deletes it). One mod per run; the script finds
-- which one is on. With ZeD, or the game alone (ZeDQAShim, ZeD off) for Better Containers' load errors.
-- Picking Meister: its rows on a bag's right-click menu ("Unpack Contents" > item > One / Half / All) in ZeD's menu,
--   and Unpack One and Unpack All run from ZeD's rows (the mod's own timed action moves the things).
-- Better Containers: what it logged at load, then the things a player does every minute: the windows open, a thing
--   moved into a bag and back (the mod rewrites the game's transfer action), a bag's right-click menu.
-- After each act: no new Lua error. Pictures pmbc_<side>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA pmbc".
local Q = RT.make("pmbc")
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local PM = (P4PickingMeister ~= nil)
local BC = false
pcall(function() BC = getActivatedMods():contains("EURY_CONTAINERS") or getActivatedMods():contains("REORDER_CONTAINERS") end)
local SIDE = (PM and "pm" or (BC and "bc" or "none")) .. (Z and "z" or "v")
local S = { p = RT.p, pn = RT.pn, n = 0 }

local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local function noErr(what)
    local e = errs()
    Q.check(e == S.err, what .. ": no new Lua error", "errors " .. tostring(S.err) .. " -> " .. tostring(e))
    S.err = e
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("pmbc_%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    Q.say("PICTURE " .. name .. ".png")
end
local function cleanLook()
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e:getClass():getSimpleName() == "UIDebugConsole" and e:isVisible() then e:setVisible(false) end
        end
    end)
    pcall(function() getGameTime():setTimeOfDay(10.0) end)
end
local function menu()
    local m = nil
    pcall(function() local v = getPlayerContextMenu(S.pn); m = v and v._zedMenu end)
    if m then
        local open = false
        pcall(function() open = m._ctx ~= nil and m._ctx.open == true and m:isVisible() end)
        if not open then return nil end
    end
    return m
end
local function closeMenu()
    pcall(function() local m = menu(); if m then m:close() end end)
    pcall(function() local v = getPlayerContextMenu(S.pn); if v and v:getIsVisible() then v:hideAndChildren() end end)
end
local function kids(def)
    local out = nil
    pcall(function() out = ZeD.ContextMenu.Registry.childrenOf(def, def.target) end)
    return out or def.children or {}
end
local function findDef(list, name)
    for _, d in ipairs(list or {}) do if type(d) == "table" and tostring(d.name) == tostring(name) then return d end end
    return nil
end
local function names(list)
    local t = {}
    for _, d in ipairs(list or {}) do if type(d) == "table" then t[#t + 1] = tostring(d.name) end end
    return table.concat(t, " | ")
end
local function count(cont, ft)
    local n = 0
    pcall(function() n = cont:getCountTypeRecurse(ft) end)
    return n
end
local function countTop(cont, ft)
    local n = 0
    pcall(function() n = cont:getCountType(ft) end)
    return n
end
local function openBagMenu()
    pcall(function() ISInventoryPaneContextMenu.createMenu(S.pn, true, { S.bag }, math.floor(getCore():getScreenWidth() * 0.45), math.floor(getCore():getScreenHeight() * 0.3)) end)
end

-- ===================================================================== the start
Q.step(30, function()
    cleanLook()
    S.err0 = errs(); S.err = S.err0
    Q.say("side " .. SIDE .. ": ZeD " .. tostring(Z) .. ", Picking Meister " .. tostring(PM) .. ", Better Containers " .. tostring(BC))
    Q.check(PM or BC, "the mod is on", SIDE)
    -- what reached the game's error count while the game and the save loaded (the runner lists the lines)
    Q.say("ERRORS AT LOAD " .. tostring(S.err0))
    if Z then
        local who = {}
        pcall(function()
            local _, es = ZeD.Messages.list()
            for _, s in ipairs(es or {}) do who[#who + 1] = tostring(s.name) end
        end)
        Q.say("Messages names for the errors: " .. (#who > 0 and table.concat(who, ", ") or "none"))
    end
    -- a bag with things in it, in the main inventory
    S.bag = RT.give("Base.Bag_Schoolbag")
    Q.check(S.bag ~= nil, "a school bag given")
    pcall(function()
        local c = S.bag:getItemContainer()
        for _ = 1, 6 do c:AddItem("Base.Nails") end
        c:AddItem("Base.Screwdriver")
    end)
    S.nails0 = countTop(S.p:getInventory(), "Nails")
    Q.check(count(S.bag:getItemContainer(), "Nails") == 6, "six nails and a screwdriver in the bag",
        "in the bag " .. count(S.bag:getItemContainer(), "Nails") .. ", loose in the inventory " .. S.nails0)
end)
Q.step(10, function()
    if Z then RT.pairOpen() end
    pcall(function() if Z then RT.charTab("inventory") end end)
end)
Q.waitMs(800)
Q.step(1, function()
    if Z then Q.check(RT.isOpen(), "ZeD's windows open with the mod on"); RT.bounds(Q, "the windows") end
    noErr("the windows open")
    shot("windows")
end)

-- ===================================================================== Picking Meister
if PM then
    Q.step(2, function() openBagMenu() end)
    Q.waitFor(2, 150, function() return (not Z) or menu() ~= nil end, function(ok)
        S.m = Z and menu() or nil
        if Z then Q.check(ok and S.m ~= nil, "the bag's right-click opens ZeD's menu") end
    end)
    Q.step(4, function()
        if not Z then
            local v = getPlayerContextMenu(S.pn)
            local t = {}
            for _, o in ipairs(v and v.options or {}) do t[#t + 1] = tostring(o.name) end
            Q.say("the game's menu: " .. table.concat(t, " | "))
            return
        end
        if not S.m then return end
        local top = S.m._ctx.actions or {}
        Q.say("ZeD's menu rows: " .. names(top))
        local un = findDef(top, P4PickingMeister.Menu_UnpackContents)
        Q.check(un ~= nil, "Picking Meister's row is in ZeD's menu", tostring(P4PickingMeister.Menu_UnpackContents))
        if not un then return end
        local items = kids(un)
        Q.say("under it: " .. names(items))
        local nails = nil
        for _, d in ipairs(items) do if tostring(d.name):find("Nail", 1, true) then nails = d end end
        Q.check(nails ~= nil, "the nails are listed under it")
        if not nails then return end
        local acts = kids(nails)
        Q.say("under the nails: " .. names(acts))
        S.one = findDef(acts, P4PickingMeister.Menu_UnpackOne)
        S.all = findDef(acts, P4PickingMeister.Menu_UnpackAll)
        Q.check(S.one ~= nil and S.all ~= nil and findDef(acts, P4PickingMeister.Menu_UnpackHalf) ~= nil,
            "the nails' One, Half and All rows are there", names(acts))
        -- show the drill-in for the picture, as a player's click on the row does
        pcall(function() if S.m.openPath then S.m:openPath({ un, nails }) end end)
    end)
    Q.waitMs(400)
    Q.step(1, function() shot("menu_unpack"); noErr("Picking Meister's rows read") end)
    Q.step(2, function()
        if not S.one then return end
        S.before = countTop(S.p:getInventory(), "Nails")
        local ok, e = pcall(S.one.onFire, S.one.target)
        Q.check(ok, "Unpack One runs from ZeD's row", ok and nil or tostring(e))
        closeMenu()
    end)
    Q.waitFor(2, 1500, function() return (not S.one) or countTop(S.p:getInventory(), "Nails") == S.before + 1 end, function(ok)
        if not S.one then return end
        Q.check(ok, "Unpack One: one nail came out of the bag into the inventory",
            "loose " .. S.before .. " -> " .. countTop(S.p:getInventory(), "Nails") .. ", in the bag " .. count(S.bag:getItemContainer(), "Nails"))
        noErr("Unpack One")
    end)
    -- Unpack All, from a fresh menu (the old one's rows name the nails that were there)
    Q.step(30, function() openBagMenu() end)
    Q.waitFor(2, 150, function() return (not Z) or menu() ~= nil end, function()
        S.all = nil
        local m = Z and menu() or nil
        if not m then return end
        local un = findDef(m._ctx.actions or {}, P4PickingMeister.Menu_UnpackContents)
        local nails = nil
        for _, d in ipairs(un and kids(un) or {}) do if tostring(d.name):find("Nail", 1, true) then nails = d end end
        S.all = nails and findDef(kids(nails), P4PickingMeister.Menu_UnpackAll) or nil
        Q.check(S.all ~= nil, "the second menu has Unpack All for the nails")
    end)
    Q.step(2, function()
        if not S.all then return end
        local ok, e = pcall(S.all.onFire, S.all.target)
        Q.check(ok, "Unpack All runs from ZeD's row", ok and nil or tostring(e))
        closeMenu()
    end)
    Q.waitFor(2, 3000, function() return (not S.all) or count(S.bag:getItemContainer(), "Nails") == 0 end, function(ok)
        if not S.all then return end
        Q.check(ok and count(S.bag:getItemContainer(), "Screwdriver") == 1, "Unpack All: the other five nails came out, the screwdriver stayed in",
            "in the bag: nails " .. count(S.bag:getItemContainer(), "Nails") .. ", screwdriver " .. count(S.bag:getItemContainer(), "Screwdriver")
            .. "; loose nails " .. countTop(S.p:getInventory(), "Nails"))
        noErr("Unpack All")
    end)
    Q.waitMs(500)
    Q.step(1, function() shot("after_unpack") end)
end

-- ===================================================================== Better Containers
if BC then
    -- a thing moved into the bag and back through the game's transfer action (the mod's Proximity file rewrites it)
    Q.step(2, function()
        S.tool = RT.give("Base.Hammer")
        local ok, e = pcall(function()
            ISTimedActionQueue.add(ISInventoryTransferAction:new(S.p, S.tool, S.p:getInventory(), S.bag:getItemContainer()))
        end)
        Q.check(ok, "a hammer's move into the bag starts", ok and nil or tostring(e))
    end)
    Q.waitFor(2, 1500, function() return S.tool and S.tool:getContainer() == S.bag:getItemContainer() end, function(ok)
        Q.check(ok, "the hammer is in the bag")
        noErr("the move into the bag")
        if ok then
            pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(S.p, S.tool, S.bag:getItemContainer(), S.p:getInventory())) end)
        end
    end)
    Q.waitFor(2, 1500, function() return S.tool and S.tool:getContainer() == S.p:getInventory() end, function(ok)
        Q.check(ok, "the hammer is back in the main inventory")
        noErr("the move back")
    end)
    Q.step(2, function() openBagMenu() end)
    Q.waitFor(2, 150, function() return (not Z) or menu() ~= nil end, function(ok)
        if Z then
            local m = menu()
            Q.check(ok and m ~= nil, "the bag's right-click opens ZeD's menu", m and (#(m._ctx.actions or {}) .. " rows: " .. names(m._ctx.actions)) or nil)
        else
            local v = getPlayerContextMenu(S.pn)
            local t = {}
            for _, o in ipairs(v and v.options or {}) do t[#t + 1] = tostring(o.name) end
            Q.say("the game's menu: " .. table.concat(t, " | "))
        end
    end)
    Q.waitMs(400)
    Q.step(1, function() shot("bag_menu"); noErr("the bag's menu"); closeMenu() end)
    -- the game's own inventory window: is it hidden with ZeD (Better Containers draws its own parts in it)
    Q.step(4, function()
        local shown = false
        pcall(function() local pg = getPlayerInventory(S.pn); shown = pg ~= nil and pg:isVisible() end)
        Q.say("the game's inventory window visible: " .. tostring(shown))
        if Z then Q.check(not shown, "with ZeD the game's inventory window (where Better Containers draws) stays hidden") end
    end)
    Q.waitMs(1500)
    Q.step(1, function() noErr("a second and a half in play") end)
end

-- ===================================================================== put back (a throwaway save: the given things go)
Q.mark()
Q.step(2, function() closeMenu() end)
Q.step(2, function()
    if PM then
        -- the loose nails the test made
        pcall(function()
            local inv = S.p:getInventory()
            local extra = countTop(inv, "Nails") - (S.nails0 or 0)
            for _ = 1, extra do local it = inv:getFirstType("Nails"); if it then inv:Remove(it) end end
        end)
    end
    if Z then RT.pairShut() end
    Q.say("errors at the end " .. tostring(errs()) .. " (at load " .. tostring(S.err0) .. ")")
end)
Q.start()
