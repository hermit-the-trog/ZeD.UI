-- ZeDUI/tools/qa/place_side.lua  (Dec 3 2026, QA; tag plr): a player's report on the Unstable 1.0.16 thread (Dec 3):
-- "The option to place objects in the scene has stopped working." With ZeD and with the game alone (ZeDQAShim's
-- bridge), keyboard and mouse, the real cursor (release_check_mouse.ps1, started by place_side_run.ps1):
--   1. Place item on a mug in the player's inventory (the menu's own row, as picked), the cursor over a clear floor
--      tile, a real left click: does the ghost follow, does the click place it; getCell():getDrag before and after.
--   2. Place item on a mug in a schoolbag on the floor (a container that is not the player's: the World window's).
--   3. Several mugs from that bag: Place One / Half / All, Place All picked.
--   4. Furniture: a chair from the inventory placed with the game's furniture cursor (ISMoveableCursor "place").
-- Pictures plr<v|z>_NN_<what>.png in Zomboid/Screenshots. grep "ZEDQA plr".
local TAG = "plr"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("plr%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0

-- ---- the real cursor (release_check_mouse.ps1: "move", "left", "right" x y in the game's pixels)
local function mouseReq(kind, x, y)
    pcall(function() local fw = getFileWriter("zedqa_click_done.txt", true, false); fw:write(""); fw:close() end)
    pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write(kind .. " " .. math.floor(x) .. " " .. math.floor(y)); f:close() end)
end
local function mouseDone()
    local r = getFileReader("zedqa_click_done.txt", false)
    local l = r and r:readLine()
    if r then r:close() end
    return l ~= nil and l:find("done", 1, true) ~= nil
end
local MOUSE = true

-- ---- the queue: step(ms, fn); fn returning "wait" runs again next frame
local Q, qi, tNext = {}, 0, nil
local function step(ms, fn) Q[#Q + 1] = { ms = ms, fn = fn } end
local function waitMouse()
    if not MOUSE then return nil end
    if mouseDone() then return nil end
    if getTimestampMs() - S.tm < 8000 then return "wait" end
    MOUSE = false
    say("ERR the real cursor never answered (no release_check_mouse.ps1): the clicks are skipped")
    return nil
end
local function mouse(kind, x, y) S.tm = getTimestampMs(); if MOUSE then mouseReq(kind, x, y) end end

local function dragDesc()
    local d = nil
    pcall(function() d = getCell():getDrag(pn) end)
    if not d then return "nil", nil end
    local sq = d.selectedSqDrop or d.itemSq or d.previousSq
    local s = tostring(d.Type or d)
    pcall(function() if sq then s = s .. string.format(" over %d,%d,%d", sq:getX(), sq:getY(), sq:getZ()) end end)
    pcall(function() if d.Type == "ISMoveableCursor" then s = s .. ", mode " .. tostring(ISMoveableCursor.mode[pn]) end end)
    return s, d
end
local function tileScreen(sq)
    local x, y, z = sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ()
    return math.floor(isoToScreenX(pn, x, y, z)), math.floor(isoToScreenY(pn, x, y, z))
end
local function clearSquare(dx, dy)
    local cell = getCell()
    for r = 0, 4 do
        for _, o in ipairs({ { dx + r, dy }, { dx, dy + r }, { dx + r, dy + r } }) do
            local sq = cell:getGridSquare(math.floor(p:getX()) + o[1], math.floor(p:getY()) + o[2], math.floor(p:getZ()))
            if sq and sq:isFree(false) and sq:getObjects():size() <= 1 and sq:getWorldObjects():size() == 0 and not sq:getVehicleContainer() then return sq end
        end
    end
    return nil
end
local function onSquare(item, sq)
    local ok = false
    pcall(function()
        local wi = item:getWorldItem()
        ok = wi ~= nil and wi:getSquare() ~= nil and (sq == nil or wi:getSquare() == sq)
    end)
    return ok
end
local function closeMenu()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
end
-- the item's right-click menu as the game builds it; the row (or submenu row) whose name has want
local function menuRow(items, want, sub)
    local ctx
    pcall(function() ctx = ISInventoryPaneContextMenu.createMenu(pn, true, items, 600, 400) end)
    if not ctx then return nil, "no menu" end
    local names = {}
    for _, o in ipairs(ctx.options or {}) do
        names[#names + 1] = tostring(o.name)
        if o.name and o.name:find(want, 1, true) then
            if sub and o.subOption then
                local sm = ctx:getSubMenu(o.subOption)
                local sn = {}
                for _, so in ipairs(sm and sm.options or {}) do
                    sn[#sn + 1] = tostring(so.name)
                    if so.name and so.name:find(sub, 1, true) then return so, table.concat(sn, " | ") end
                end
                return nil, "submenu: " .. table.concat(sn, " | ")
            end
            return o, o.name
        end
    end
    return nil, "rows: " .. table.concat(names, " | ")
end
local function pick(o)
    pcall(function() o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4, o.param5, o.param6, o.param7, o.param8, o.param9, o.param10) end)
end

-- ---- 0. the save, the things
step(500, function()
    if not p then say("ERR no player"); return end
    pcall(function() p:setGodMod(true) end)
    pcall(function() p:setZombiesDontAttack(true) end)
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    say("ZeD " .. tostring(Z) .. ", build " .. tostring(getCore():getVersion()) .. ", at " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()) .. "," .. math.floor(p:getZ()))
    local inv = p:getInventory()
    S.mug = inv:AddItem("Base.Mugl")
    -- the schoolbag with four mugs, on the floor a tile off
    S.bagSq = getCell():getGridSquare(math.floor(p:getX()) - 1, math.floor(p:getY()), math.floor(p:getZ()))
    pcall(function()
        local bag = instanceItem("Base.Bag_Schoolbag")
        S.bagMugs = {}
        for i = 1, 4 do S.bagMugs[i] = bag:getItemContainer():AddItem("Base.Mugl") end
        S.bagSq:AddWorldInventoryItem(bag, 0.5, 0.5, 0)
        S.bag = bag
    end)
    -- a chair as an inventory item
    pcall(function()
        for _, spr in ipairs({ "furniture_seating_indoor_01_0", "furniture_seating_indoor_02_0", "furniture_seating_outdoor_01_0" }) do
            if not S.chair then
                local it = instanceItem("Moveables.Moveable")
                if it and it:ReadFromWorldSprite(spr) then S.chair = inv:AddItem(it); S.chairSpr = spr end
            end
        end
    end)
    check(S.mug ~= nil and S.bag ~= nil and S.chair ~= nil, "0. the things are given", "mug " .. tostring(S.mug ~= nil) .. ", bag with 4 mugs " .. tostring(S.bag ~= nil) .. ", chair " .. tostring(S.chairSpr))
    -- the inventory up, as a player right-clicks in it
    if Z then
        pcall(function() if not ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(pn) end end)
        pcall(function() ZeD_CharacterWindow.openTab(pn, "equip") end)
    else
        pcall(function() getPlayerInventory(pn):setVisible(true); getPlayerLoot(pn):setVisible(true) end)
    end
end)

-- a place round: start (a function that puts the cursor up), move over sq, look, click, look
local function round(n, what, start, item, wantType)
    step(1500, function()
        S.r = { sq = clearSquare(2 + n, 1) }
        local d0 = dragDesc()
        local ok, info = start()
        local d1, dobj = dragDesc()
        say(n .. ". " .. what .. ": " .. tostring(info) .. "; drag before " .. d0 .. ", after picking " .. d1)
        S.r.started = dobj ~= nil and (wantType == nil or dobj.Type == wantType)
        check(ok and S.r.started, n .. ". " .. what .. ": picking it puts the place cursor up", d1)
        closeMenu()
        if S.r.sq then
            local x, y = tileScreen(S.r.sq)
            S.r.x, S.r.y = x, y
            say(n .. ". the floor tile " .. S.r.sq:getX() .. "," .. S.r.sq:getY() .. " at screen " .. x .. "," .. y)
            mouse("move", x, y)
        else
            say(n .. ". ERR no clear floor tile near")
        end
    end)
    step(0, waitMouse)
    step(1500, function()
        if not (S.r.started and S.r.sq and MOUSE) then return end
        local d = dragDesc()
        local _, dobj = dragDesc()
        local over = false
        pcall(function()
            local sq = dobj.selectedSqDrop or dobj.itemSq or dobj.previousSq
            over = sq ~= nil and sq:getX() == S.r.sq:getX() and sq:getY() == S.r.sq:getY()
        end)
        if dobj and dobj.Type == "ISMoveableCursor" then over = true end   -- (its square is not kept on the cursor)
        check(over, n .. ". the ghost follows the cursor onto the tile", d .. string.format(", cursor %d,%d", getMouseX(), getMouseY()))
        shot(what:gsub("[^%w]+", "_") .. "_ghost")
        mouse("left", S.r.x, S.r.y)
    end)
    step(0, function() local r = waitMouse(); if r == nil then S.r.tc = getTimestampMs() end; return r end)
    -- (the character walks to the tile and places it as a timed action: up to 12 s after the click)
    step(500, function()
        if not (S.r.started and S.r.sq and MOUSE) then
            pcall(function() getCell():setDrag(nil, pn) end)
            return
        end
        local d = dragDesc()
        local placed, where = item()
        if not placed and getTimestampMs() - (S.r.tc or 0) < 12000 then return "wait" end
        local q = "none"
        pcall(function() local a = ISTimedActionQueue.getTimedActionQueue(p).queue; if a and a[1] then q = tostring(a[1].Type) end end)
        say(string.format("%d. %.1f s after the click; the action queue's first: %s", n, (getTimestampMs() - (S.r.tc or 0)) / 1000, q))
        check(placed, n .. ". the click places it", "at " .. tostring(where) .. "; drag after the click " .. d)
        shot(what:gsub("[^%w]+", "_") .. "_after_click")
        pcall(function() getCell():setDrag(nil, pn) end)
    end)
end

-- 1. a mug in the player's inventory
round(1, "Place item from the inventory", function()
    local o, info = menuRow({ S.mug }, getText("ContextMenu_PlaceItemOnGround"))
    if not o then return false, info end
    pick(o); return true, info
end, function()
    local where = "?"
    pcall(function() local wi = S.mug:getWorldItem(); where = wi and (wi:getSquare():getX() .. "," .. wi:getSquare():getY()) or ("in " .. tostring(S.mug:getContainer() and S.mug:getContainer():getType())) end)
    return onSquare(S.mug, nil), where
end, "ISPlace3DItemCursor")

-- 2. one mug from the bag on the floor (the World window's container)
round(2, "Place item from a bag on the floor", function()
    local o, info = menuRow({ S.bagMugs[1] }, getText("ContextMenu_PlaceItemOnGround"))
    if not o then return false, info end
    pick(o); return true, info
end, function() return onSquare(S.bagMugs[1], nil), "mug 1 on the floor " .. tostring(onSquare(S.bagMugs[1], nil)) end, "ISPlace3DItemCursor")

-- 3. the other three from the bag: Place All
round(3, "Place All from a bag on the floor", function()
    local o, info = menuRow({ S.bagMugs[2], S.bagMugs[3], S.bagMugs[4] }, getText("ContextMenu_PlaceItemOnGround"), getText("ContextMenu_PlaceAll"))
    if not o then return false, info end
    pick(o); return true, info
end, function()
    local n = 0
    for i = 2, 4 do if onSquare(S.bagMugs[i], nil) then n = n + 1 end end
    return n == 3, n .. " of 3 on the floor"
end, "ISPlace3DItemCursor")

-- 4. the chair, with the game's furniture cursor
round(4, "Place furniture", function()
    local ok = pcall(function()
        local mo = ISMoveableCursor:new(p)
        getCell():setDrag(mo, mo.player)
        mo:setMoveableMode("place")
        mo:tryInitialItem(S.chair)
    end)
    return ok, "ISMoveableCursor place, " .. tostring(S.chairSpr)
end, function()
    local inInv = S.chair and p:getInventory():contains(S.chair)
    local found = false
    pcall(function()
        local sq = S.r.sq
        for i = 0, sq:getObjects():size() - 1 do
            local spr = sq:getObjects():get(i):getSprite()
            if spr and spr:getName() == S.chairSpr then found = true end
        end
    end)
    return found and not inInv, "chair on the tile " .. tostring(found) .. ", still in the inventory " .. tostring(inInv)
end, "ISMoveableCursor")

step(1000, function()
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
    say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
    say("DONE")
end)

local function tick()
    local now = getTimestampMs()
    if qi == 0 then qi, tNext = 1, now + Q[1].ms end
    local it = Q[qi]
    if not it then Events.OnTick.Remove(tick); return end
    if now < tNext then return end
    local ok, r = pcall(it.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(r)) end
    if ok and r == "wait" then return end
    qi = qi + 1
    if Q[qi] then tNext = now + Q[qi].ms end
end
Events.OnTick.Add(tick)
