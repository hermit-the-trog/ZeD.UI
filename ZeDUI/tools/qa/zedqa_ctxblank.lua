-- ZeDUI/tools/qa/zedqa_ctxblank.lua  (Dec 1 2026, QA; tag ctxb): IN GAME WITH ZeD and This Is Your Life, on the
-- throwaway save Saves/Sandbox/ZeD-Shots-TiylZed (tiyl_book_run.ps1 -Check zedqa_ctxblank.lua -CheckTag ctxb).
-- Build 0c2736b90, the director's blank rows in right-click menus (ZeD_ContextList.lua): a target the menu cannot
-- name gets no heading row; an option or group with no words is left out. The list look (ZeD setup's Context menu:
-- the list), on: bare ground, the world objects round the character (each kind once), a vehicle, This Is Your Life's
-- journal (a mod's item) and a plain item in the bag. For each menu: no row and no heading without words, no two
-- rules together or a rule at an end, no row reading as a raw translation key; each submenu the same; the pad walks
-- the rows and B closes; a mouse pick (Walk to on the ground) runs and closes the menu. Pictures ctxb_<size>_NN_*.
-- grep "ZEDQA ctxb".
local TAG = "ctxb"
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
local function shot(what)
    S.n = S.n + 1
    local name = string.format("ctxb_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = 0
local R = ZeD.ContextMenu and ZeD.ContextMenu.Registry
local function menu() local m = nil; pcall(function() local v = getPlayerContextMenu(pn); m = v and v._zedMenu end); return m end
local function closeMenu() local m = menu(); if m then pcall(function() m:close() end) end; pcall(function() getPlayerContextMenu(pn):setVisible(false) end) end
local function blank(s) return s == nil or tostring(s):gsub("%s", "") == "" end
-- (Dec 1 2026, Build f: a heading that reads as code: an Iso class name, or one run of capitalised words with no space)
local function codeName(s) s = tostring(s or ""); return s:find("^Iso%u") ~= nil or (s:find(" ", 1, true) == nil and s:find("^%u%l+%u") ~= nil) end
local function rawKey(s) s = tostring(s or ""); return s:find("^ContextMenu_") ~= nil or s:find("^UI_") ~= nil or s:find("^IGUI_") ~= nil or s:find("^Tooltip_") ~= nil end
-- one level's rows: blank rows, raw keys, rules out of place; names for the log
local function audit(lv, where)
    local rows = (lv and lv.rows) or {}
    local bad, names, lastSep = {}, {}, true
    for i, r in ipairs(rows) do
        if r.sep then
            if lastSep then bad[#bad + 1] = "a rule at the top or two together (row " .. i .. ")" end
            lastSep = true
        else
            local nm = r.def and r.def.name
            if blank(nm) then bad[#bad + 1] = "a row with no words (row " .. i .. ")" end
            if rawKey(nm) then bad[#bad + 1] = "a raw key: " .. tostring(nm) end
            names[#names + 1] = tostring(nm)
            lastSep = false
        end
    end
    if #rows > 0 and rows[#rows].sep then bad[#bad + 1] = "a rule at the bottom" end
    return bad, names
end
-- the menu now: its heading and every level, each submenu opened in turn
local function auditMenu(label)
    local m = menu()
    if not check(m ~= nil and m.Type == "ZeD_ContextList" and m._levels and m._levels[1], label .. ": ZeD's list menu opens", tostring(m and m.Type)) then return end
    local top = m._levels[1]
    local nm = nil
    pcall(function() nm = (R.getTargetDisplay(m._ctx.target, m._ctx.actions)) end)   -- (as the list asks, with its rows: 6709b29c7)
    local headOk = (not top.head) or not blank(nm)
    check(headOk, label .. ": no heading without words", "heading " .. tostring(top.head) .. ", name '" .. tostring(nm) .. "'")
    check(not (top.head and codeName(nm)), label .. ": the heading is words, not a code name", "'" .. tostring(nm) .. "'")
    -- (Dec 1 2026, Build: a world menu is headed by its first object row with a submenu; a generic group must not be
    -- taken for the thing clicked)
    local generic = { [getText("ContextMenu_Gardening") or "Gardening"] = true, ["Gardening"] = true, ["Extended 3D Placement"] = true,
                      [getText("ContextMenu_Grab") or "Grab"] = true, ["Grab"] = true, ["Build"] = true, ["Craft"] = true, ["Disassemble"] = true }
    check(not (top.head and generic[tostring(nm)]), label .. ": the heading is not a generic group", "'" .. tostring(nm) .. "'")
    if label == "bare ground" then check(not top.head or tostring(nm) == getText("IGUI_ItemCat_Ground") or tostring(nm) == "Ground", "bare ground: headed by the ground", "'" .. tostring(nm) .. "'") end
    local srcBlank = 0
    for _, d in ipairs(m._ctx.actions or {}) do if blank(d.name) then srcBlank = srcBlank + 1 end end
    local bad, names = audit(top, label)
    say(label .. ": heading '" .. tostring(top.head and nm or "") .. "'; " .. #names .. " rows: " .. table.concat(names, ", ") .. (srcBlank > 0 and ("; " .. srcBlank .. " wordless option(s) left out") or ""))
    check(#bad == 0, label .. ": every row has words, rules only between groups", table.concat(bad, "; "))
    S.subs = {}
    for i, r in ipairs(top.rows or {}) do
        if r.def and ((r.def.children and #r.def.children > 0) or r.def.subOption) then S.subs[#S.subs + 1] = i end
    end
end

-- ---------------------------------------------------------------------------
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is the throwaway copy", tostring(w))
    pcall(function() S.styleWas = ZeD.Settings.contextStyleOption:getValue() end)
    pcall(function() ZeD.Settings.contextStyleOption:setValue(2) end)   -- (the list)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    -- the targets round the character: a square of bare ground, and each kind of thing on the squares near
    local px, py, pz = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    local kinds, seen = {}, {}
    S.ground, S.vehSq = nil, nil
    for r = 1, 9 do
        for dx = -r, r do for dy = -r, r do
            if math.max(math.abs(dx), math.abs(dy)) == r then
                local sq = getCell():getGridSquare(px + dx, py + dy, pz)
                if sq then
                    local objs = sq:getObjects()
                    local n = objs:size()
                    if not S.ground and n == 1 and not sq:getVehicleContainer() and sq:isFree(false) then S.ground = sq end
                    if not S.vehSq and sq:getVehicleContainer() then S.vehSq = sq end
                    for k = 0, n - 1 do
                        local o = objs:get(k)
                        local spr = o:getSprite() and o:getSprite():getName() or ""
                        local kind = spr:gsub("_%d+$", "")
                        if kind ~= "" and not seen[kind] and not o:isFloor() and #kinds < 6 then
                            seen[kind] = true
                            kinds[#kinds + 1] = { sq = sq, kind = kind }
                        end
                    end
                end
            end
        end end
    end
    S.kinds = kinds
    say("targets: ground " .. tostring(S.ground ~= nil) .. ", a vehicle's square " .. tostring(S.vehSq ~= nil) .. ", world kinds: " .. #kinds)
    pcall(function()
        local items = p:getInventory():getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local ft = it:getFullType()
            if not S.modItem and ft:find("ThisIsYourLife.", 1, true) == 1 then S.modItem = it end
            if not S.plain and ft == "Base.Hammer" or ft == "Base.HuntingKnife" then S.plain = S.plain or it end
        end
    end)
    say("items: " .. tostring(S.modItem and S.modItem:getFullType()) .. ", " .. tostring(S.plain and S.plain:getFullType()))
end)

local function worldMenu(sq)
    local objs = {}
    local list = sq:getObjects()
    for k = 0, list:size() - 1 do objs[#objs + 1] = list:get(k) end
    local sx = isoToScreenX(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())
    local sy = isoToScreenY(pn, sq:getX() + 0.5, sq:getY() + 0.5, sq:getZ())
    ISWorldObjectContextMenu.createMenu(pn, objs, sx, sy)
end
local function itemMenu(it)
    ISInventoryPaneContextMenu.createMenu(pn, true, { it }, math.floor(SW / 2), math.floor(SH / 2))
end
local function oneMenu(label, open)
    step(10, function() closeMenu(); S.opened, S.openErr = pcall(open); if not S.opened then say(label .. ": " .. tostring(S.openErr)) end end)
    step(30, function()
        if not check(S.opened, label .. ": the game's menu was asked for") then return end
        auditMenu(label)
        shot(label:gsub("[^%w]+", "_"):lower())
        S.si = 0
    end)
    -- each submenu: opened, its rows checked (up to four)
    for k = 1, 4 do
        step(10, function()
            local m = menu()
            local li = S.subs and S.subs[k]
            if not (m and li) then return end
            pcall(function() m._levels[1].sel = li; m:_openSub(1, false) end)
        end)
        step(15, function()
            local m = menu()
            local li = S.subs and S.subs[k]
            if not (m and li) then return end
            local sub = m._levels and m._levels[2]
            local nm = m._levels[1].rows[li].def.name
            if not check(sub ~= nil, label .. ": the submenu " .. tostring(nm) .. " opens") then return end
            local bad, names = audit(sub)
            check(#bad == 0, label .. " > " .. tostring(nm) .. ": every row has words", (#bad > 0) and table.concat(bad, "; ") or (#names .. " rows"))
            if k == 1 then shot(label:gsub("[^%w]+", "_"):lower() .. "_sub") end
        end)
    end
end

step(5, function() end)
oneMenu("bare ground", function() worldMenu(S.ground) end)
-- the pad on the ground's menu, then B
step(10, function() closeMenu(); pcall(worldMenu, S.ground) end)
step(30, function()
    local m = menu()
    if not m then check(false, "pad: the ground's menu opens again"); return end
    local lv = m._levels[1]
    S.sel0 = lv.sel
    m:onJoypadDirDown()
end)
step(10, function()
    local m = menu()
    local lv = m and m._levels[1]
    check(lv and lv.sel ~= S.sel0 or (lv and #lv.rows <= 1), "pad: Down walks the rows", tostring(S.sel0) .. " > " .. tostring(lv and lv.sel))
    if m then pcall(function() m:onJoypadDown(Joypad.BButton) end) end
end)
step(15, function()
    local m = menu()
    check(not (m and m._ctx and m._ctx.open), "pad: B closes the menu")
    closeMenu()
end)
-- the mouse: Walk to on the ground runs and closes the menu
step(10, function() pcall(worldMenu, S.ground) end)
step(30, function()
    local m = menu()
    local lv = m and m._levels[1]
    local want = getText("ContextMenu_Walk_to")
    S.walkLi = nil
    for i, r in ipairs((lv and lv.rows) or {}) do if r.def and tostring(r.def.name) == want then S.walkLi = i end end
    if not check(S.walkLi ~= nil, "mouse: the ground's menu has Walk to", want) then return end
    pcall(function() lv.sel = S.walkLi; m:confirm(1) end)
end)
step(30, function()
    local m = menu()
    local moving = false
    pcall(function() moving = p:getPathFindBehavior2():isGoalLocation() or p:isPlayerMoving() or not (ISTimedActionQueue.getTimedActionQueue(p).queue[1] == nil) end)
    check(not (m and m._ctx and m._ctx.open), "mouse: picking Walk to closes the menu")
    say("walking: " .. tostring(moving))
    pcall(function() ISTimedActionQueue.clear(p) end)
    pcall(function() p:getPathFindBehavior2():cancel() end)
end)
for k = 1, 6 do
    oneMenu("world " .. k, function()
        local t = S.kinds[k]
        if not t then error("no kind " .. k) end
        say("world " .. k .. " is " .. t.kind)
        worldMenu(t.sq)
    end)
end
-- a car of our own beside the character (the prelude's helpers), its body right-clicked: the game picks the vehicle
-- by the screen point, so the menu is asked for at the car's middle on screen
step(5, function()
    if not ZEDQA_CAR_WAIT then S.carWhy = "no prelude car helpers"; return end
    ZEDQA_CAR_WAIT("Base.CarNormal", TAG, function(v) S.veh = v; S.carReady = true end, function(why) S.carWhy = why or "no car" end, 6000)
end)
step(240, function() say("the car: " .. tostring(S.veh ~= nil) .. " " .. tostring(S.carWhy)) end)
oneMenu("a vehicle", function()
    local v = S.veh
    if not v then error("no car: " .. tostring(S.carWhy)) end
    local sq = v:getSquare()
    local objs = {}
    local list = sq:getObjects()
    for k = 0, list:size() - 1 do objs[#objs + 1] = list:get(k) end
    local sx = isoToScreenX(pn, v:getX(), v:getY(), v:getZ())
    local sy = isoToScreenY(pn, v:getX(), v:getY(), v:getZ())
    say("the vehicle at " .. math.floor(sx) .. "," .. math.floor(sy))
    ISWorldObjectContextMenu.createMenu(pn, objs, sx, sy)
end)
step(10, function() if S.veh and ZEDQA_CAR_AWAY then pcall(ZEDQA_CAR_AWAY, S.veh) end end)
oneMenu("the mod's journal (item)", function() itemMenu(S.modItem) end)
oneMenu("a plain item", function() itemMenu(S.plain) end)
step(10, function()
    closeMenu()
    pcall(function() ZeD.Settings.contextStyleOption:setValue(S.styleWas or 2) end)
end)

local frames, fin = 0, 0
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
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
