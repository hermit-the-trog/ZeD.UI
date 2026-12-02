-- ZeDUI/tools/qa/ki5_ctx.lua  (Dec 2 2026, QA; tag ki5c): IN GAME WITH ZeD and KI5's vehicles, on the throwaway save
-- Saves/Sandbox/ZeD-Shots-KiFive only (ki5_run.ps1 makes and deletes it; mods ZeD_UI, damnlib, 82oshkoshM911, KI5trailers).
-- A Workshop player (Dec 2): "I'm encountering an error with the context menu when using mods that include vehicles
-- and trailers by KI5". This spawns, one at a time on the drag strip beside the character (the prelude's car spots):
-- a plain car (Base.CarNormal, the control), the M911 truck, its stake and lowbed semi-trailers, and three of
-- Trailers! (cargo small, utility large, livestock). For each vehicle the character is put at the middle of every
-- part area the vehicle has (doors, hood, trunk, gas tank, hitch...), and there the vehicle's own right-click menu is
-- asked for as the game builds it (ISVehicleMenu.FillMenuOutsideVehicle into ISContextMenu.get, shown: ZeD takes it
-- over) and kept up 20 frames so ZeD draws it. Each menu is wrapped in "ZEDQA ki5c MENU <n> begin/end" lines, so a
-- stack trace in console.txt between them names the vehicle and the area. Then ZeD's Mechanics for the vehicle opens
-- (ISVehicleMenu.onMechanic) and stays up 60 frames. Last, the M911 and its stake trailer are hitched and the menu is
-- asked for at the truck's back. Errors the menu code raised directly are caught and printed. Pictures ki5c_NN_*.
-- Each vehicle is taken away after. grep "ZEDQA ki5c".
local TAG = "ki5c"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, menus = 0, errs = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("ki5c_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = 0
local function menu() local m = nil; pcall(function() local v = getPlayerContextMenu(pn); m = v and v._zedMenu end); return m end
local function closeMenu() local m = menu(); if m then pcall(function() m:close() end) end; pcall(function() getPlayerContextMenu(pn):setVisible(false) end) end
local function goTo(x, y)
    pcall(function() p:teleportTo(x, y, 0) end)
    pcall(function() p:setX(x); p:setY(y); p:setZ(0); p:setLastX(x); p:setLastY(y); p:setLastZ(0) end)
end
local function rowNames()
    local m = menu()
    local top = m and m._levels and m._levels[1]
    local names = {}
    for _, r in ipairs((top and top.rows) or {}) do if r.def and r.def.name then names[#names + 1] = tostring(r.def.name) end end
    return names, m
end
local function areas(v)
    local out, seen = {}, {}
    pcall(function()
        for i = 0, v:getPartCount() - 1 do
            local part = v:getPartByIndex(i)
            local a = part and part:getArea()
            if a and a ~= "" and not seen[a] then
                seen[a] = true
                out[#out + 1] = a
            end
        end
    end)
    return out
end

local VEHICLES = {
    { script = "Base.CarNormal",            what = "plain car (control)" },
    { script = "Base.82oshkoshM911",        what = "KI5 M911 truck" },
    { script = "Base.TrailerM127stake",     what = "KI5 M127 stake semi-trailer" },
    { script = "Base.TrailerM747lowbed",    what = "KI5 M747 lowbed semi-trailer" },
    { script = "Base.TrailerKI5cargoSmall", what = "KI5 small cargo trailer" },
    { script = "Base.TrailerKI5utilityLarge", what = "KI5 large utility trailer" },
    { script = "Base.TrailerKI5livestock",  what = "KI5 livestock trailer" },
}

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-KiFive")
    check(S.ok, "the game is the throwaway copy", tostring(w))
    check(DAMN ~= nil, "that DAMN Library is loaded")
    check(ZeD ~= nil and ZeD.ContextMenu ~= nil, "ZeD is loaded")
    for _, d in ipairs(VEHICLES) do
        local sc = nil
        pcall(function() sc = getScriptManager():getVehicle(d.script) end)
        say("script " .. d.script .. (sc and " found" or " NOT FOUND"))
    end
    pcall(function() p:setGodMod(true) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
end)

-- one menu at one spot: begin line, ask, 20 frames drawn, end line with its rows
local function menuAt(label, v, x, y)
    step(4, function()
        if not S.ok or not v.v then return end
        closeMenu()
        goTo(x, y)
    end)
    step(8, function()
        if not S.ok or not v.v then return end
        S.menus = S.menus + 1
        S.cur = S.menus
        say("MENU " .. S.cur .. " begin | " .. label)
        local ok, err = pcall(function()
            local sx = isoToScreenX(pn, v.v:getX(), v.v:getY(), v.v:getZ())
            local sy = isoToScreenY(pn, v.v:getX(), v.v:getY(), v.v:getZ())
            local ctx = ISContextMenu.get(pn, sx, sy)
            ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, v.v, false)
            ctx:setVisible(true)
        end)
        if not ok then S.errs = S.errs + 1; say("MENU " .. S.cur .. " ERROR building | " .. label .. " | " .. tostring(err)) end
    end)
    step(20, function()
        if not S.ok or not v.v then return end
        local names, m = rowNames()
        say("MENU " .. S.cur .. " end | " .. label .. " | " .. tostring(m and m.Type) .. " | " .. #names .. " rows: " .. table.concat(names, ", "))
        if S.cur and S.shotFor ~= v.script then S.shotFor = v.script; shot(v.script:gsub("^Base%.", ""):gsub("[^%w]+", "_")) end
        closeMenu()
    end)
end

for _, d in ipairs(VEHICLES) do
    local v = { script = d.script }
    step(5, function()
        if not S.ok then return end
        v.ready, v.why = false, nil
        if not ZEDQA_CAR_WAIT then v.why = "no prelude car helpers"; return end
        ZEDQA_CAR_WAIT(d.script, TAG, function(car) v.v = car; v.ready = true end, function(why) v.why = why or "no vehicle" end, 6000)
    end)
    waitFor(3600, function() return v.ready or v.why ~= nil end, function()
        if not S.ok then return end
        check(v.v ~= nil, d.what .. " spawned beside the character", tostring(v.why))
        if not v.v then return end
        v.areas = areas(v.v)
        say(d.what .. ": " .. #v.areas .. " part areas: " .. table.concat(v.areas, ", "))
    end)
    -- the spots are known only once it stands: up to 8 areas, then its middle side
    for k = 1, 8 do
        step(1, function() end)
        S.steps[#S.steps].fn = function()
            if not v.v or not v.areas or not v.areas[k] then v["skip" .. k] = true; return end
            local c = nil
            pcall(function() c = v.v:getAreaCenter(v.areas[k]) end)
            if c then v["x" .. k], v["y" .. k] = c:getX(), c:getY() else v["skip" .. k] = true end
        end
        local label = d.what .. " at area " .. k
        step(4, function()
            if v["skip" .. k] or not v.v then return end
            closeMenu()
            goTo(v["x" .. k], v["y" .. k])
        end)
        step(8, function()
            if v["skip" .. k] or not v.v then return end
            S.menus = S.menus + 1
            S.cur = S.menus
            say("MENU " .. S.cur .. " begin | " .. label .. " (" .. tostring(v.areas[k]) .. ")")
            local ok, err = pcall(function()
                local sx = isoToScreenX(pn, v.v:getX(), v.v:getY(), v.v:getZ())
                local sy = isoToScreenY(pn, v.v:getX(), v.v:getY(), v.v:getZ())
                local ctx = ISContextMenu.get(pn, sx, sy)
                ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, v.v, false)
                ctx:setVisible(true)
            end)
            if not ok then S.errs = S.errs + 1; say("MENU " .. S.cur .. " ERROR building | " .. label .. " | " .. tostring(err)) end
        end)
        step(20, function()
            if v["skip" .. k] or not v.v then return end
            local names, m = rowNames()
            say("MENU " .. S.cur .. " end | " .. label .. " (" .. tostring(v.areas[k]) .. ") | " .. tostring(m and m.Type) .. " | " .. #names .. " rows: " .. table.concat(names, ", "))
            if k == 1 then shot(d.script:gsub("^Base%.", ""):gsub("[^%w]+", "_")) end
            closeMenu()
        end)
    end
    -- ZeD's Mechanics for it
    step(5, function()
        if not v.v then return end
        say("MECH begin | " .. d.what)
        local ok, err = pcall(function() ISVehicleMenu.onMechanic(p, v.v) end)
        if not ok then S.errs = S.errs + 1; say("MECH ERROR | " .. d.what .. " | " .. tostring(err)) end
    end)
    step(60, function()
        if not v.v then return end
        shot("mech_" .. d.script:gsub("^Base%.", ""):gsub("[^%w]+", "_"))
        say("MECH end | " .. d.what)
        v.parts = {}
        pcall(function() for i = 0, v.v:getPartCount() - 1 do v.parts[#v.parts + 1] = v.v:getPartByIndex(i) end end)
        say(d.what .. ": " .. #v.parts .. " parts")
    end)
    -- the game's own part menu, as a right-click on a part in ZeD's Mechanics opens it (MT._test.partContextMenu),
    -- for up to 40 parts
    local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
    for k = 1, 40 do
        step(3, function()
            local part = v.parts and v.parts[k]
            if not part then return end
            closeMenu()
            S.menus = S.menus + 1
            S.cur = S.menus
            local id = "?"
            pcall(function() id = part:getId() end)
            v.pid = id
            say("MENU " .. S.cur .. " begin | " .. d.what .. " part menu " .. id)
            local f = ZeD.MechanicsTab and ZeD.MechanicsTab._test and ZeD.MechanicsTab._test.partContextMenu
            local ok, err = pcall(function() f(part, p, nil, math.floor(SW / 2), math.floor(SH / 2)) end)
            if not ok then S.errs = S.errs + 1; say("MENU " .. S.cur .. " ERROR building | part " .. id .. " | " .. tostring(err)) end
        end)
        step(12, function()
            local part = v.parts and v.parts[k]
            if not part then return end
            local names, m = rowNames()
            say("MENU " .. S.cur .. " end | " .. d.what .. " part menu " .. tostring(v.pid) .. " | " .. tostring(m and m.Type) .. " | " .. #names .. " rows: " .. table.concat(names, ", "))
            if k == 1 then shot("partmenu_" .. d.script:gsub("^Base%.", ""):gsub("[^%w]+", "_")) end
        end)
    end
    step(5, function()
        closeMenu()
        pcall(function() if ZeD_WorldWindow and ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    end)
    -- taken away, except the M911 and the stake trailer (hitched below)
    step(10, function()
        if not v.v then return end
        if d.script == "Base.82oshkoshM911" then S.truck = v.v; ZEDQA_CAR_KEEP = ZEDQA_CAR_KEEP or {}; ZEDQA_CAR_KEEP[v.v] = true; return end
        if d.script == "Base.TrailerM127stake" then S.stake = v.v; ZEDQA_CAR_KEEP = ZEDQA_CAR_KEEP or {}; ZEDQA_CAR_KEEP[v.v] = true; return end
        pcall(function() v.v:permanentlyRemove() end)
        v.v = nil
    end)
end

-- the M911 and its stake trailer hitched, the menu at the truck's back and at the trailer's front
local H = { script = "hitched" }
step(10, function()
    if not (S.truck and S.stake) then say("hitch: skipped (truck " .. tostring(S.truck ~= nil) .. ", trailer " .. tostring(S.stake ~= nil) .. ")"); return end
    local ok, err = pcall(function()
        local tp = S.truck:getAttachmentWorldPos("trailer", Vector3f.new())
        say("hitch: truck's hitch at " .. math.floor(tp:x()) .. "," .. math.floor(tp:y()))
        S.truck:addPointConstraint(p, S.stake, "trailer", "trailerfront")
    end)
    say("hitch: " .. (ok and "asked" or ("ERROR " .. tostring(err))))
end)
step(60, function()
    if not S.truck then return end
    local towing = nil
    pcall(function() towing = S.truck:getVehicleTowing() end)
    say("hitch: the truck tows " .. tostring(towing and towing:getScript():getFullName()))
    H.v = S.truck
    pcall(function()
        local a = S.truck:getAttachmentWorldPos("trailer", Vector3f.new())
        H.x, H.y = a:x(), a:y()
    end)
end)
menuAt("the M911 at its hitch, trailer on", H, 0, 0)
-- (menuAt's goTo used 0,0 placeholders: set the real spot before it runs)
S.steps[#S.steps - 2].fn = function()
    if not H.v then return end
    closeMenu()
    goTo(H.x or H.v:getX(), H.y or H.v:getY())
end
step(10, function()
    closeMenu()
    for _, c in ipairs({ S.truck, S.stake }) do
        pcall(function() if c:getVehicleTowing() then c:breakConstraint(true, false) end end)
    end
end)
step(10, function()
    for _, c in ipairs({ S.stake, S.truck }) do
        if c then pcall(function() ZEDQA_CAR_KEEP[c] = nil; c:permanentlyRemove() end) end
    end
    say("menus asked " .. S.menus .. ", errors raised while building " .. S.errs)
    check(S.errs == 0, "no menu or Mechanics call raised an error while building (stack traces in console.txt are read by ki5_run.ps1)", S.errs .. " errors")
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
say("start (" .. #S.steps .. " steps)")
