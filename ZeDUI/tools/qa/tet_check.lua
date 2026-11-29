-- ZeDUI/tools/qa/tet_check.lua  (Nov 29 2026, QA; tag tet): Inventory Tetris beside ZeD-GUI, and the same with ZeD in
-- safe mode as the baseline. Hermit (via Build): "QA checks it." Build's five questions: does Tetris's grid show
-- anywhere (ZeD's windows, the game's inventory window, nowhere); does ZeD step aside for it; can a thing move between
-- the inventory and a container by mouse and by controller; any Lua error; the same moves in safe mode.
-- Run after rt_kit.lua and rt_inventory.lua (which does ZeD's own moves: the drag both ways and pad X both ways, with
-- Tetris on), in a save whose mods are ZeD_UI and INVENTORY_TETRIS (Workshop 3775513231) or INVENTORY_TETRIS +
-- EQUIPMENT_UI (3397561666).
--   1. Tetris is running; ZeD's step-aside verdict for the windows; the game's inventory and loot pages (shown or
--      hidden) and Tetris's grids on them (made, shown, drawn: each grid container's render is counted);
--   2. ZeD's windows open on a crate beside the character (a spoon, a fork, a spatula and a ladle in the bag; twine
--      and a rope in the crate): a picture; does any Tetris grid draw while ZeD's windows are up; one ZeD move each way
--      (ContainerControls.moveToOther, what X and Move To run) and whether Tetris gives the moved thing a place;
--   3. safe mode on (the ZeD-GUI option, as a player sets it): the game's pages come back with Tetris's grids, the
--      crate on the loot page, a picture; Tetris's own moves: its search of the crate, a Ctrl-click (its quick
--      move) bag to crate, a drag (the drop handler the mouse's release runs, handleDragAndDrop_generic) crate to
--      bag, and its controller's X (the quick move, controllerNodeOnJoypadDown) both ways;
--   4. safe mode off again, ZeD's windows back, everything put away (crate, things, the option).
-- New Lua errors are counted in each part. Pictures: Zomboid/Screenshots/zqa_tet_<item>_<part>.png. grep "ZEDQA tet".

local Q = RT.make("tet")
Q.maxMs = 600000
local S = { p = RT.p, pn = RT.pn, made = {}, renders = 0, item = "3775513231" }
local H = {}

function H.errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
function H.where(it) local c = nil; pcall(function() c = it:getContainer() end); return c end
function H.name(it) local s = "nothing"; pcall(function() s = it:getDisplayName() end); return tostring(s) end
function H.shot(part)
    local n = "zqa_tet_" .. S.item .. "_" .. part .. ".png"
    pcall(function() getCore():TakeFullScreenshot(n) end)
    Q.say("NOTE picture Zomboid/Screenshots/" .. n)
end
function H.ip() local p = nil; pcall(function() p = getPlayerInventory(S.pn) end); return p end
function H.lp() local p = nil; pcall(function() p = getPlayerLoot(S.pn) end); return p end
function H.vis(pg)
    if not pg then return "none" end
    local v, rv = false, false
    pcall(function() v = pg:isVisible() end)
    pcall(function() rv = pg:isReallyVisible() end)
    return (v and "shown" or "hidden") .. (rv and "" or " (not drawn)")
end
-- Tetris's grid containers on a page, and how many are shown
function H.grids(pg)
    local n, shown = 0, 0
    pcall(function()
        for _, cu in ipairs(pg.inventoryPane.gridContainerUis or {}) do
            n = n + 1
            local v = false
            pcall(function() v = cu:isReallyVisible() end)
            if v then shown = shown + 1 end
        end
    end)
    return n, shown
end
-- count every draw of every Tetris grid container (wrapped on each instance, put back at the end)
function H.watchGrids()
    S.wrapped = S.wrapped or {}
    for _, pg in ipairs({ H.ip(), H.lp() }) do
        pcall(function()
            for _, cu in ipairs(pg.inventoryPane.gridContainerUis or {}) do
                if not S.wrapped[cu] then
                    local had = rawget(cu, "render")
                    local base = cu.render
                    S.wrapped[cu] = { had = had }
                    cu.render = function(self, ...) S.renders = S.renders + 1; return base(self, ...) end
                end
            end
        end)
    end
end
function H.unwatchGrids()
    for cu, w in pairs(S.wrapped or {}) do pcall(function() cu.render = w.had end) end
    S.wrapped = {}
end
-- the Tetris grid UI that holds a thing, and its stack, on a page
function H.gridOf(pg, item)
    local found, stack = nil, nil
    pcall(function()
        for _, cu in ipairs(pg.inventoryPane.gridContainerUis or {}) do
            for _, uis in pairs(cu.gridUis or {}) do
                for _, gu in ipairs(uis) do
                    local st = gu.grid and gu.grid:findStackByItem(item)
                    if st and not found then found, stack = gu, st end
                end
            end
        end
    end)
    return found, stack
end
-- a Tetris grid UI for a container (its first grid)
function H.gridFor(pg, inv)
    local g = nil
    pcall(function()
        for _, cu in ipairs(pg.inventoryPane.gridContainerUis or {}) do
            local uis = cu.gridUis and cu.gridUis[inv]
            if uis and uis[1] and not g then g = uis[1] end
        end
    end)
    return g
end
-- the Tetris place a thing has in whatever grid of its container (the data, wherever it is drawn)
function H.placed(item)
    local inv = H.where(item)
    if not inv then return "no container" end
    local s = "no place"
    pcall(function()
        local ICG = ItemContainerGrid or require("InventoryTetris/Model/ItemContainerGrid")
        local cg = ICG.GetOrCreate(inv, S.pn)
        for _, g in ipairs(cg.grids or {}) do
            local st = g:findStackByItem(item)
            if st then s = "at " .. tostring(st.x) .. "," .. tostring(st.y) end
        end
    end)
    return s
end
function H.add(inv, ft)
    local it = nil
    pcall(function() it = inv:AddItem(ft) end)
    if it then S.made[#S.made + 1] = it; pcall(function() it:getModData().ZeDQA_spawned = true end) end
    return it
end
function H.queueEmpty()
    local q = nil
    pcall(function() q = ISTimedActionQueue.getTimedActionQueue(S.p) end)
    return not (q and q.queue and #q.queue > 0)
end
function H.safe(on)
    pcall(function() ZeD.Settings.safeModeOption:setValue(on and 2 or 1) end)
    pcall(function() ZeD.Safe.reread() end)
end
function H.safeOn() local v = false; pcall(function() v = ZeD.Safe.on() end); return v and true or false end
-- is a thing where it should be: a container, or "char" (the character's inventory or any bag on him)
function H.at(it, to)
    local c = H.where(it)
    if not c then return false end
    if to == "char" then
        local ok, v = pcall(function() return c == S.bag or c:isInCharacterInventory(S.p) end)
        return ok and v and true or false
    end
    return c == to
end
function H.cname(it)
    local c = H.where(it)
    if not c then return "nowhere" end
    local s = "?"
    pcall(function() s = tostring(c:getType()) end)
    if c == S.bag then s = "the main inventory" end
    pcall(function() if c:getType() == "floor" then s = "the floor" end end)
    return s
end
-- wait for a thing to reach a container (the timed action done), then a PASS or FAIL line
function H.qMove(label, getItem, getTo, fire)
    Q.step(3, function()
        S.mv = { e = H.errs(), fired = false, why = "" }
        local ok, err = pcall(fire)
        S.mv.fired = ok and type(err) ~= "string"
        if not ok then S.mv.why = "threw: " .. tostring(err) elseif type(err) == "string" then S.mv.why = err end
    end)
    Q.waitFor(5, 1500, function() return (S.mv.fired == false) or (H.at(getItem(), getTo()) and H.queueEmpty()) end, function(ok)
        local it = getItem()
        local e = H.errs() - S.mv.e
        local moved = H.at(it, getTo())
        Q.check(moved and e == 0, label, (moved and ("moved, now in " .. H.cname(it)) or ("not moved, it is in " .. H.cname(it)))
            .. "; Tetris place " .. H.placed(it) .. "; new Lua errors " .. e .. (S.mv.why ~= "" and ("; " .. S.mv.why) or ""))
    end)
end

-- ===================================================================== 1. Tetris and ZeD at the start
Q.step(5, function()
    S.e0 = H.errs()
    local on = {}
    pcall(function()
        local am = getActivatedMods()
        for _, id in ipairs({ "INVENTORY_TETRIS", "EQUIPMENT_UI", "ZeD_UI" }) do if am:contains(id) then on[#on + 1] = id end end
    end)
    for _, id in ipairs(on) do if id == "EQUIPMENT_UI" then S.item = "3397561666" end end
    Q.say("NOTE mods on: " .. table.concat(on, ", ") .. " (the item under test " .. S.item .. ")")
    local tet = false
    for _, id in ipairs(on) do if id == "INVENTORY_TETRIS" then tet = true end end
    Q.check(tet, "Inventory Tetris is running")
    Q.say("NOTE Lua errors before this script " .. S.e0)
    local d = {}
    pcall(function() d = ZeD.StepAside.detect() or {} end)
    local t = {}
    for scr, v in pairs(d) do t[#t + 1] = tostring(scr) .. " (" .. tostring(v.name or v.id) .. ": " .. tostring(v.why) .. ")" end
    Q.say("NOTE step-aside: screens a mod takes: " .. (#t > 0 and table.concat(t, "; ") or "none"))
    local wOff = false
    pcall(function() wOff = ZeD.Safe.on("windows") end)
    Q.say("NOTE ZeD's inventory windows handed to the game: " .. tostring(wOff))
    local ip, lp = H.ip(), H.lp()
    local n1, s1 = H.grids(ip)
    local n2, s2 = H.grids(lp)
    Q.say("NOTE the game's inventory page " .. H.vis(ip) .. ", Tetris grids " .. n1 .. " made, " .. s1 .. " shown; loot page " .. H.vis(lp) .. ", grids " .. n2 .. " made, " .. s2 .. " shown")
    H.watchGrids()
end)

-- ===================================================================== 2. ZeD's windows on a crate
Q.step(3, function()
    RT.pairOpen()
    if not RT.worldTab("loot") then pcall(ZeD_WorldWindow.openTab, S.pn, "loot") end
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 } }) do
        if not S.crate then
            local sq = getCell():getGridSquare(x + d[1], y + d[2], z)
            local free = sq ~= nil
            if sq then pcall(function() free = sq:isFree(false) end) end
            if free then
                pcall(function()
                    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
                    o:createContainersFromSpriteProperties()
                    sq:AddTileObject(o)
                    local inv = o:getContainer()
                    if inv then pcall(function() inv:setExplored(true) end); S.crate = { obj = o, inv = inv, sq = sq } end
                end)
            end
        end
    end
    if not Q.check(S.crate ~= nil, "a crate stands beside the character") then return end
    S.bag = S.p:getInventory()
    S.m1 = H.add(S.bag, "Base.Spoon"); S.m2 = H.add(S.bag, "Base.Fork")
    S.p1 = H.add(S.bag, "Base.Spatula"); S.p2 = H.add(S.bag, "Base.Ladle")
    S.c1 = H.add(S.crate.inv, "Base.Twine"); S.c2 = H.add(S.crate.inv, "Base.Rope")
    Q.check(S.m1 and S.m2 and S.p1 and S.p2 and S.c1 and S.c2, "the test's things were made",
        H.name(S.m1) .. ", " .. H.name(S.m2) .. ", " .. H.name(S.p1) .. ", " .. H.name(S.p2) .. " in the bag; " .. H.name(S.c1) .. ", " .. H.name(S.c2) .. " in the crate")
    pcall(ZeD_WorldWindow.selectContainer, S.crate.inv, 200, S.pn)
    pcall(function() ISInventoryPage.dirtyUI() end)
end)
Q.waitFor(10, 600, function()
    local ww = RT.ww()
    return S.crate == nil or (ww and ww._mainContent and ww._mainContent._inventory == S.crate.inv)
end, function(ok)
    Q.check(ok and S.crate ~= nil, "ZeD's World window shows the crate")
    S.r0 = S.renders
    H.watchGrids()
end)
Q.waitMs(2500)
Q.step(1, function()
    H.shot("1_zed")
    local ip, lp = H.ip(), H.lp()
    local n1, s1 = H.grids(ip)
    local n2, s2 = H.grids(lp)
    local drawn = S.renders - (S.r0 or 0)
    Q.say("NOTE with ZeD's windows up: the game's inventory page " .. H.vis(ip) .. " (Tetris grids " .. n1 .. ", " .. s1 .. " shown), loot page "
        .. H.vis(lp) .. " (grids " .. n2 .. ", " .. s2 .. " shown); Tetris grid draws in 2.5 s: " .. drawn)
    Q.say("NOTE Tetris places (its data) of the bag's things: spoon " .. H.placed(S.m1) .. ", spatula " .. H.placed(S.p1) .. "; the crate's twine " .. H.placed(S.c1))
    Q.check(true, "ZeD's windows up with Tetris on (what shows is in the NOTE lines and the picture)")
end)
-- one ZeD move each way, as X and Move To run it
H.qMove("ZeD moves the spatula from the bag to the crate (ContainerControls.moveToOther, X / Move To)", function() return S.p1 end, function() return S.crate and S.crate.inv end, function()
    local cw = RT.cw()
    ZeD.ContainerControls.moveToOther(cw._mainContent, { S.p1 })
end)
H.qMove("ZeD moves the twine from the crate to the bag (ContainerControls.moveToOther)", function() return S.c1 end, function() return "char" end, function()
    local ww = RT.ww()
    ZeD.ContainerControls.moveToOther(ww._mainContent, { S.c1 })
end)
Q.waitMs(4000)
Q.step(1, function()
    Q.check(H.at(S.c1, "char"), "4 s after ZeD's move, the twine is still on the character (Tetris did not drop it)",
        "in " .. H.cname(S.c1) .. "; Tetris place " .. H.placed(S.c1))
end)
Q.step(2, function()
    Q.check(H.errs() == S.e0, "no new Lua error with ZeD on", (H.errs() - S.e0) .. " new")
    S.e1 = H.errs()
end)

-- ===================================================================== 3. safe mode: Tetris on its own
Q.step(2, function()
    S.safeWas = 1
    pcall(function() S.safeWas = ZeD.Settings.safeModeOption:getValue() end)
    H.safe(true)
end)
Q.waitFor(5, 600, function() return H.safeOn() end, function(ok)
    Q.check(ok, "safe mode is on (the ZeD-GUI option)")
    pcall(function()
        local ip, lp = H.ip(), H.lp()
        ip:setVisible(true); lp:setVisible(true)
        ip.isCollapsed = false; lp.isCollapsed = false
        lp:setNewContainer(S.crate.inv)
    end)
    pcall(function() ISInventoryPage.dirtyUI() end)
end)
Q.waitMs(2500)
Q.step(1, function()
    H.watchGrids()
    S.r1 = S.renders
    local lp = H.lp()
    pcall(function() if lp.inventoryPane.inventory ~= S.crate.inv then lp:setNewContainer(S.crate.inv); ISInventoryPage.dirtyUI() end end)
end)
Q.waitMs(2000)
Q.step(1, function()
    H.shot("2_safe")
    local ip, lp = H.ip(), H.lp()
    local n1, s1 = H.grids(ip)
    local n2, s2 = H.grids(lp)
    local drawn = S.renders - (S.r1 or 0)
    local lootInv = nil
    pcall(function() lootInv = lp.inventoryPane.inventory end)
    Q.check(s1 > 0 and drawn > 0, "safe mode: the game's inventory page shows Tetris's grids",
        "inventory page " .. H.vis(ip) .. ", grids " .. n1 .. " (" .. s1 .. " shown); loot page " .. H.vis(lp) .. ", grids " .. n2 .. " (" .. s2 .. " shown), on the crate: "
        .. tostring(lootInv == (S.crate and S.crate.inv)) .. "; grid draws in 2 s: " .. drawn)
    S.gBag = H.gridFor(ip, S.bag)
    S.gCrate = H.gridFor(lp, S.crate and S.crate.inv)
    Q.say("NOTE Tetris grid UIs: bag " .. tostring(S.gBag ~= nil) .. ", crate " .. tostring(S.gCrate ~= nil))
    local un = false
    pcall(function() un = S.gCrate.grid:isUnsearched(S.pn) end)
    S.unsearched = un
    Q.say("NOTE the crate needs Tetris's search first: " .. tostring(un))
    if un then pcall(function() S.gCrate:handleClick(1, 1, nil) end) end
end)
Q.waitFor(5, 1800, function()
    local un = false
    pcall(function() un = S.gCrate.grid:isUnsearched(S.pn) end)
    return not un and H.queueEmpty()
end, function(ok)
    if S.unsearched then Q.check(ok, "safe mode: Tetris's search of the crate finishes (a click on its grid)") end
end)
-- mouse: a Ctrl-click (Tetris's quick move, its default Ctrl-click action) bag to crate
H.qMove("safe mode, mouse: Tetris's Ctrl-click quick move takes the spoon from the bag to the crate", function() return S.m1 end, function() return S.crate and S.crate.inv end, function()
    local gu, st = H.gridOf(H.ip(), S.m1)
    if not (gu and st) then return "the spoon has no stack in the bag's grids" end
    local OPT = require("InventoryTetris/Settings")
    gu:doAction(st, (OPT and OPT.CTRL_CLICK_ACTION) or "move")
end)
-- mouse: a drag, the crate's rope dropped on a free cell of the bag's grid (the release's drop handler)
H.qMove("safe mode, mouse: the rope dragged from the crate's grid onto the bag's grid (handleDragAndDrop_generic)", function() return S.c2 end, function() return "char" end, function()
    local gu, st = H.gridOf(H.lp(), S.c2)
    if not (gu and st) then return "the rope has no stack in the crate's grids" end
    local ItemStack = require("InventoryTetris/Model/ItemStack")
    local vs = ItemStack.convertStackToVanillaStackList(st, gu.grid.inventory, gu.inventoryPane)[1]
    local tg, gx, gy = nil, nil, nil
    pcall(function()
        for _, cu in ipairs(H.ip().inventoryPane.gridContainerUis or {}) do
            for inv, uis in pairs(cu.gridUis or {}) do
                if inv == S.bag then
                    for _, g in ipairs(uis) do
                        for yy = 0, (g.grid.height or 1) - 1 do
                            for xx = 0, (g.grid.width or 1) - 1 do
                                if not gx and g.grid:canAddItemAt(S.c2, xx, yy, false) then tg, gx, gy = g, xx, yy end
                            end
                        end
                    end
                end
            end
        end
    end)
    if not gx then return "no free cell in the main inventory's grids (Tetris: the bag is full)" end
    tg:handleDragAndDrop_generic(vs, gx, gy, nil)
end)
-- controller: Tetris's X on a grid cell (the quick move), bag to crate and crate to bag
H.qMove("safe mode, controller: Tetris's X on the fork's cell moves it from the bag to the crate", function() return S.m2 end, function() return S.crate and S.crate.inv end, function()
    local gu, st = H.gridOf(H.ip(), S.m2)
    if not (gu and st) then return "the fork has no stack in the bag's grids" end
    gu.selectedX, gu.selectedY = st.x, st.y
    if not gu:controllerNodeOnJoypadDown(Joypad.XButton) then return "X was not handled" end
end)
H.qMove("safe mode, controller: Tetris's X on the spatula's cell moves it from the crate to the bag", function() return S.p1 end, function() return "char" end, function()
    local gu, st = H.gridOf(H.lp(), S.p1)
    if not (gu and st) then return "the spatula has no stack in the crate's grids" end
    gu.selectedX, gu.selectedY = st.x, st.y
    if not gu:controllerNodeOnJoypadDown(Joypad.XButton) then return "X was not handled" end
end)
Q.step(2, function()
    Q.check(H.errs() == S.e1, "safe mode: no new Lua error over Tetris's moves", (H.errs() - S.e1) .. " new")
    H.shot("3_safe_after")
end)

-- ===================================================================== 4. back to ZeD, put away
Q.mark()
Q.step(2, function()
    H.unwatchGrids()
    H.safe(S.safeWas == 2)
end)
Q.waitFor(5, 600, function() return not H.safeOn() or S.safeWas == 2 end, function(ok)
    Q.check(ok, "safe mode is off again")
    RT.pairOpen()
end)
Q.step(20, function()
    local ip = H.ip()
    Q.check(RT.isOpen(), "ZeD's windows are back", "the game's inventory page " .. H.vis(ip))
    for _, it in ipairs(S.made) do
        pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
    end
    if S.crate and S.crate.obj then
        pcall(function() local sq = S.crate.obj:getSquare() or S.crate.sq; sq:transmitRemoveItemFromSquare(S.crate.obj); sq:RemoveTileObject(S.crate.obj) end)
    end
    pcall(function() ISInventoryPage.dirtyUI() end)
    Q.check(H.errs() == S.e0, "no new Lua error over the whole script", (H.errs() - S.e0) .. " new")
end)
Q.start()
