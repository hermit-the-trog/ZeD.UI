-- ZeDUI/tools/qa/zedqa_ctxspots.lua  (Dec 1 2026, QA; tag ctxs): IN GAME WITH ZeD and This Is Your Life, on the
-- throwaway save Saves/Sandbox/ZeD-Shots-TiylZed (tiyl_book_run.ps1 -Check zedqa_ctxspots.lua -CheckTag ctxs).
-- Right-click menu headings (ZeD_ContextList, ContextMenuRegistry.getTargetDisplay) at spots chosen for what they test
-- (the director, Dec 1: the drag strip is for cars; farm things at the farm; the rest on clean, ordinary squares):
--   the drag strip   a car of our own beside the character: its outside menu as vanilla builds it
--                    (ISVehicleMenu.FillMenuOutsideVehicle into ISContextMenu.get, then shown: ZeD takes it over)
--   West Point house (kitchen at 12029,7080): a bare floor square, the fridge, a door, one hammer dropped alone on a
--                    clear floor square
--   the farm         (1635,14221): a trough, and a hutch only if the farm has one
--   the bag          This Is Your Life's journal (a mod item) and a hunting knife
-- For each: no row or heading without words, no code name, no generic group as the heading, the heading names the
-- thing (Ground on a bare floor); submenus the same. The list look. Pictures ctxs_<size>_NN_*. grep "ZEDQA ctxs".
local TAG = "ctxs"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
local SZ = (SW >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("ctxs_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = 0
local R = ZeD.ContextMenu and ZeD.ContextMenu.Registry
local function menu() local m = nil; pcall(function() local v = getPlayerContextMenu(pn); m = v and v._zedMenu end); return m end
local function closeMenu() local m = menu(); if m then pcall(function() m:close() end) end; pcall(function() getPlayerContextMenu(pn):setVisible(false) end) end
local function blank(s) return s == nil or tostring(s):gsub("%s", "") == "" end
local function codeName(s) s = tostring(s or ""); return s:find("^Iso%u") ~= nil or (s:find(" ", 1, true) == nil and s:find("^%u%l+%u") ~= nil) end
local function rawKey(s) s = tostring(s or ""); return s:find("^ContextMenu_") ~= nil or s:find("^UI_") ~= nil or s:find("^IGUI_") ~= nil or s:find("^Tooltip_") ~= nil end
local GENERIC = { ["Gardening"] = true, ["Extended 3D Placement"] = true, ["Grab"] = true, ["Build"] = true, ["Craft"] = true, ["Disassemble"] = true }
local function sprite(o) local n = ""; pcall(function() n = o:getSprite():getName() or "" end); return n end
local function audit(lv)
    local rows = (lv and lv.rows) or {}
    local bad, names, lastSep = {}, {}, true
    for i, r in ipairs(rows) do
        if r.sep then
            if lastSep then bad[#bad + 1] = "a rule at the top or two together (row " .. i .. ")" end
            lastSep = true
        else
            local nm = r.def and r.def.name
            if blank(nm) then bad[#bad + 1] = "row " .. i .. " has no words" end
            if rawKey(nm) then bad[#bad + 1] = "a raw key: " .. tostring(nm) end
            names[#names + 1] = tostring(nm)
            lastSep = false
        end
    end
    if #rows > 0 and rows[#rows].sep then bad[#bad + 1] = "a rule at the bottom" end
    return bad, names
end
-- the menu now; want: a word the heading should hold (lower case), or "ground", or nil (any words)
local function auditMenu(label, want)
    local m = menu()
    if not check(m ~= nil and m.Type == "ZeD_ContextList" and m._levels and m._levels[1], label .. ": ZeD's list menu opens", tostring(m and m.Type)) then return end
    local top = m._levels[1]
    local nm = nil
    pcall(function() nm = (R.getTargetDisplay(m._ctx.target, m._ctx.actions)) end)
    local head = top.head and tostring(nm) or ""
    local bad, names = audit(top)
    say(label .. ": heading '" .. head .. "'; " .. #names .. " rows: " .. table.concat(names, ", ") .. "; target " .. tostring(m._ctx.target and (m._ctx.target.Type or type(m._ctx.target))))
    check(not top.head or not blank(nm), label .. ": no heading without words", "'" .. head .. "'")
    check(not (top.head and codeName(nm)), label .. ": the heading is words, not a code name", "'" .. head .. "'")
    check(not (top.head and GENERIC[head]), label .. ": the heading is not a generic group", "'" .. head .. "'")
    if want then
        local ok = head:lower():find(want, 1, true) ~= nil
        check(ok, label .. ": the heading names it (" .. want .. ")", "'" .. head .. "'")
    end
    check(#bad == 0, label .. ": every row has words, rules only between groups", table.concat(bad, "; "))
    S.sub = nil
    for i, r in ipairs(top.rows or {}) do
        if not S.sub and r.def and ((r.def.children and #r.def.children > 0) or r.def.subOption) then S.sub = i end
    end
end
local function worldMenu(sq)
    local objs = {}
    local list = sq:getObjects()
    for k = 0, list:size() - 1 do objs[#objs + 1] = list:get(k) end
    local sx = isoToScreenX(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())
    local sy = isoToScreenY(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())
    ISWorldObjectContextMenu.createMenu(pn, objs, sx, sy)
end
-- a menu step set: open, audit, picture, first submenu
local function oneMenu(label, open, want)
    step(10, function()
        closeMenu()
        S.opened, S.err = pcall(open)
        if not S.opened then say(label .. ": " .. tostring(S.err)) end
    end)
    step(30, function()
        if not check(S.opened, label .. ": the game's menu was asked for", S.err) then return end
        auditMenu(label, want)
        shot(label:gsub("[^%w]+", "_"):lower())
    end)
    step(10, function()
        local m = menu()
        if m and S.sub then pcall(function() m._levels[1].sel = S.sub; m:_openSub(1, false) end) end
    end)
    step(15, function()
        local m = menu()
        local sub = m and m._levels and m._levels[2]
        if sub then
            local bad, names = audit(sub)
            check(#bad == 0, label .. ": its first submenu has words in every row", (#bad > 0) and table.concat(bad, "; ") or (#names .. " rows"))
            shot(label:gsub("[^%w]+", "_"):lower() .. "_sub")
        end
        closeMenu()
    end)
end
local function goTo(x, y)
    -- (the gallery's way: teleportTo, then the place and the last place set)
    pcall(function() p:teleportTo(x + 0.5, y + 0.5, 0) end)
    pcall(function() p:setX(x + 0.5); p:setY(y + 0.5); p:setZ(0); p:setLastX(x + 0.5); p:setLastY(y + 0.5); p:setLastZ(0) end)
end
local function find(r, test)
    local px, py = math.floor(p:getX()), math.floor(p:getY())
    for d = 0, r do
        for dx = -d, d do for dy = -d, d do
            if math.max(math.abs(dx), math.abs(dy)) == d then
                local sq = getCell():getGridSquare(px + dx, py + dy, 0)
                if sq then
                    local o = test(sq)
                    if o then return sq, o end
                end
            end
        end end
    end
    return nil
end

-- ---------------------------------------------------------------------------
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    check(w == "ZeD-Shots-TiylZed", "the game is the throwaway copy", tostring(w))
    pcall(function() S.styleWas = ZeD.Settings.contextStyleOption:getValue(); ZeD.Settings.contextStyleOption:setValue(2) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
end)

-- THE DRAG STRIP: a car's own outside menu --------------------------------------
step(5, function()
    if not ZEDQA_CAR_WAIT then S.carWhy = "no prelude car helpers"; return end
    ZEDQA_CAR_WAIT("Base.CarNormal", TAG, function(v) S.veh = v; S.carReady = true end, function(why) S.carWhy = why or "no car" end, 6000)
end)
waitFor(3600, function() return S.carReady or S.carWhy ~= nil end, function()
    check(S.veh ~= nil, "a car beside the character at the drag strip", tostring(S.carWhy))
end)
-- (Build dcbd1a5cf, KISS #60: a car's right-click runs ISVehicleMenu.FillMenuOutsideVehicle, ZeD's hook adds Enter
-- Vehicle and Vehicle Mechanics; the character stands beside the car)
local function carMenu()
    local v = S.veh
    if not v then error("no car") end
    local sx = isoToScreenX(pn, v:getX(), v:getY(), v:getZ())
    local sy = isoToScreenY(pn, v:getX(), v:getY(), v:getZ())
    local ctx = ISContextMenu.get(pn, sx, sy)
    ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, v, false)
    ctx:setVisible(true)
end
local function rowOf(name)
    local m = menu()
    local top = m and m._levels and m._levels[1]
    for i, r in ipairs((top and top.rows) or {}) do if r.def and tostring(r.def.name) == name then return m, top, i end end
    return m, top, nil
end
step(10, function()
    if S.veh then goTo(math.floor(S.veh:getX()) + 3, math.floor(S.veh:getY())) end
end)
step(120, function() say("beside the car: " .. math.floor(p:getX()) .. "," .. math.floor(p:getY())) end)
oneMenu("the car (its right-click, FillMenuOutsideVehicle)", carMenu, nil)
step(10, function()
    closeMenu()
    local ok, err = pcall(carMenu)
    if not ok then say("the car menu again: " .. tostring(err)) end
end)
step(20, function()
    S.enterName, S.mechName = getText("IGUI_EnterVehicle"), getText("ContextMenu_VehicleMechanics")
    local _, _, ei = rowOf(S.enterName)
    local m, top, mi = rowOf(S.mechName)
    check(ei ~= nil, "the car's menu has " .. S.enterName)
    check(mi ~= nil, "the car's menu has " .. S.mechName)
    if m and top and ei then top.sel = ei; pcall(function() m:confirm(1) end) end
end)
waitFor(100000, function() S.te = S.te or getTimestampMs(); return p:getVehicle() == S.veh or getTimestampMs() - S.te > 30000 end, function(to)
    to = p:getVehicle() ~= S.veh   -- (30 real seconds to walk round and get in)
    local seat = -1
    pcall(function() seat = S.veh:getSeat(p) end)
    check(not to, S.enterName .. " puts the character in the car", "seat " .. tostring(seat))
    shot("car_entered")
    pcall(function() ISTimedActionQueue.add(ISExitVehicle:new(p)) end)
end)
waitFor(1500, function() return p:getVehicle() == nil end, function(to)
    check(not to, "out of the car again")
end)
step(10, function() closeMenu(); pcall(carMenu) end)
step(20, function()
    local m, top, mi = rowOf(S.mechName)
    if m and top and mi then top.sel = mi; pcall(function() m:confirm(1) end) end
end)
waitFor(1800, function()
    local st = nil
    pcall(function() st = ZeD.MechanicsTab.getState(RT.ww()) end)
    return st ~= nil and RT.ww() ~= nil and RT.ww():isReallyVisible()
end, function(to)
    check(not to, S.mechName .. " opens ZeD's mechanics (the World window's Vehicle tab)")
    shot("car_mechanics")
    pcall(function() ISTimedActionQueue.clear(p) end)
end)-- (Build 4d62ac41f: in play a right-click on a car goes through the world menu, its target the world list: the
-- heading names the car from its square)
oneMenu("the car (its square, as in play)", function()
    local v = S.veh
    if not v then error("no car") end
    local sq = v:getSquare()
    local objs = {}
    local list = sq:getObjects()
    for k = 0, list:size() - 1 do objs[#objs + 1] = list:get(k) end
    local sx = isoToScreenX(pn, v:getX(), v:getY(), v:getZ())
    local sy = isoToScreenY(pn, v:getX(), v:getY(), v:getZ())
    ISWorldObjectContextMenu.createMenu(pn, objs, sx, sy)
end, nil)
step(5, function()
    local nm = nil
    pcall(function() nm = getText("IGUI_VehicleName" .. S.veh:getScript():getName()) end)
    say("the car's name as the dash writes it: " .. tostring(nm))
end)
step(10, function() if S.veh and ZEDQA_CAR_AWAY then pcall(ZEDQA_CAR_AWAY, S.veh) end end)

-- THE HOUSE ---------------------------------------------------------------------
step(10, function() goTo(12029, 7080) end)
step(900, function()
    say("at the house: " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
    if not check(math.abs(p:getX() - 12029.5) < 20 and math.abs(p:getY() - 7080.5) < 20, "the character is at the West Point house", math.floor(p:getX()) .. "," .. math.floor(p:getY())) then return end
    S.fridgeSq = find(10, function(sq)
        local l = sq:getObjects()
        for k = 0, l:size() - 1 do local sn = sprite(l:get(k)):lower(); if sn:find("fridge", 1, true) or sn:find("refrigerat", 1, true) then return l:get(k) end end
    end)
    S.doorSq = find(10, function(sq)
        local l = sq:getObjects()
        for k = 0, l:size() - 1 do if instanceof(l:get(k), "IsoDoor") then return l:get(k) end end
    end)
    local floors = {}
    find(8, function(sq)
        if sq:getRoom() and sq:getObjects():size() == 1 and sq:isFree(false) and not sq:getVehicleContainer() then floors[#floors + 1] = sq end
        return nil
    end)
    S.floorSq, S.itemSq = floors[1], floors[3] or floors[2]
    say("fridge " .. tostring(S.fridgeSq ~= nil) .. ", door " .. tostring(S.doorSq ~= nil) .. ", bare floors " .. #floors)
    if S.itemSq then pcall(function() S.itemSq:AddWorldInventoryItem("Base.Hammer", 0.5, 0.5, 0) end) end
    shot("house")
end)
oneMenu("a bare floor in the house", function() worldMenu(S.floorSq) end, "ground")
oneMenu("the fridge", function() worldMenu(S.fridgeSq) end, "fridge")
oneMenu("a door", function() worldMenu(S.doorSq) end, "door")
oneMenu("a hammer alone on the floor", function() worldMenu(S.itemSq) end, "hammer")

-- THE FARM ----------------------------------------------------------------------
step(10, function() goTo(1635, 14221) end)
step(900, function()
    say("at the farm: " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
    if not check(math.abs(p:getX() - 1635.5) < 20 and math.abs(p:getY() - 14221.5) < 20, "the character is at the farm", math.floor(p:getX()) .. "," .. math.floor(p:getY())) then return end
    S.troughSq = find(20, function(sq)
        local l = sq:getObjects()
        for k = 0, l:size() - 1 do if sprite(l:get(k)):lower():find("trough", 1, true) or instanceof(l:get(k), "IsoFeedingTrough") then return l:get(k) end end
    end)
    S.hutchSq = find(20, function(sq)
        local l = sq:getObjects()
        for k = 0, l:size() - 1 do if instanceof(l:get(k), "IsoHutch") then return l:get(k) end end
    end)
    say("trough " .. tostring(S.troughSq ~= nil) .. ", hutch " .. tostring(S.hutchSq ~= nil))
    shot("farm")
end)
oneMenu("a trough at the farm", function() if not S.troughSq then error("no trough near") end; worldMenu(S.troughSq) end, "trough")
oneMenu("a hutch at the farm", function() if not S.hutchSq then error("no hutch at the farm (left out)") end; worldMenu(S.hutchSq) end, "hutch")

-- THE BAG -----------------------------------------------------------------------
step(10, function()
    pcall(function()
        local items = p:getInventory():getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local ft = it:getFullType()
            if not S.modItem and ft:find("ThisIsYourLife.", 1, true) == 1 then S.modItem = it end
            if not S.plain and ft == "Base.HuntingKnife" then S.plain = it end
        end
    end)
end)
oneMenu("the mod's journal (item)", function() ISInventoryPaneContextMenu.createMenu(pn, true, { S.modItem }, math.floor(SW / 2), math.floor(SH / 2)) end, "journal")
oneMenu("a hunting knife (item)", function() ISInventoryPaneContextMenu.createMenu(pn, true, { S.plain }, math.floor(SW / 2), math.floor(SH / 2)) end, "knife")
step(10, function()
    closeMenu()
    pcall(function() ZeD.Settings.contextStyleOption:setValue(S.styleWas or 2) end)
end)

local frames, fin, waited = 0, 0, 0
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
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            local to = not (okc and done)
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn, to)
            if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
