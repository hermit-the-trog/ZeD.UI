-- ZeDUI/tools/qa/ki5_look.lua  (Dec 2 2026, QA; tag ki5l): IN GAME, KI5's M911 truck's menus for the director's side by
-- side, the game alone (ZeDQAShim's bridge, ZeD off) or with ZeD. ONLY ON A THROWAWAY SAVE (Saves/Sandbox/ZeD-Shots-
-- KiVan or ZeD-Shots-KiZed, copies of ZeD-QA with damnlib, 82oshkoshM911 and KI5trailers; ki5_look_run.ps1 deletes them).
-- The director, Dec 2, on a Workshop player's report ("an error with the context menu ... vehicles and trailers by KI5"):
-- "Could it not be both? Right click and the vehicle wheel?" So, on the M911 beside the character on the drag strip:
--   1. the vehicle wheel from the driver's seat (V: ISVehicleMenu.showRadialMenu; KI5's library adds its slices here)
--   2. the vehicle wheel standing beside it (V outside: ISVehicleMenu.showRadialMenuOutside)
--   3. its right-click menu (what the game builds for the truck: ISVehicleMenu.FillMenuOutsideVehicle, shown)
-- Each one's slices or rows are printed with their icon's texture name. The run is in debug mode, so the right-click
-- menu has the game's debug-only "Vehicle" row; players never see it. Pictures ki5l<v|z>_NN_<what>.png.
-- The truck is taken away after. grep "ZEDQA ki5l".
local TAG = "ki5l"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("ki5l%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = 0
local function texName(t)
    local n = "none"
    pcall(function() if t then n = tostring(t:getName()) end end)
    return n
end
local function wheelSlices(label)
    local m = getPlayerRadialMenu(pn)
    local out = {}
    pcall(function()
        for i, s in ipairs(m.slices or {}) do out[#out + 1] = tostring(s.text):gsub("\n", " ") .. " [" .. texName(s.texture) .. "]" end
    end)
    say(label .. ": " .. #out .. " slices: " .. table.concat(out, " | "))
    return #out
end
local function closeWheel() pcall(function() local m = getPlayerRadialMenu(pn); if m then m:undisplay() end end) end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-KiVan" or w == "ZeD-Shots-KiZed")
    check(S.ok, "the game is a throwaway copy with KI5's mods", tostring(w) .. ", ZeD " .. tostring(Z))
    check(DAMN ~= nil and DAMN.VehicleMenu ~= nil, "that DAMN Library is loaded")
    pcall(function() p:setGodMod(true) end)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
    pcall(function() if Z and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggle(0) end end)
    pcall(function() if Z and ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
end)
step(10, function()
    if not S.ok then return end
    -- (the cleared drag strip: the spot the M911 stood on in the hand run, 917,13037)
    local sq = getCell():getGridSquare(917, 13037, 0)
    pcall(function() S.v = addVehicleDebug("Base.82oshkoshM911", IsoDirections.N, nil, sq) end)
    check(S.v ~= nil, "the M911 spawned beside the character")
end)
step(120, function()
    if not S.v then return end
    local ok, err = pcall(function() S.v:enter(0, p); triggerEvent("OnEnterVehicle", p) end)
    say("seated: " .. tostring(ok) .. " " .. tostring(err or ""))
end)
step(120, function()
    if not S.v then return end
    check(p:getVehicle() == S.v, "the character sits in the M911's driver seat")
    pcall(function() ISVehicleMenu.showRadialMenu(p) end)
end)
step(45, function()
    if not S.v then return end
    S.inN = wheelSlices("wheel in the seat")
    check((S.inN or 0) > 0, "the wheel in the seat has slices")
    shot("wheel_in_seat")
end)
step(10, function()
    closeWheel()
    if not S.v then return end
    pcall(function() S.v:exit(p); triggerEvent("OnExitVehicle", p) end)
end)
step(90, function()
    if not S.v then return end
    pcall(function() p:teleportTo(919.5, 13039.5, 0) end)
    check(p:getVehicle() == nil, "out of the truck again")
end)
step(60, function()
    if not S.v then return end
    pcall(function() ISVehicleMenu.showRadialMenuOutside(p) end)
end)
step(45, function()
    if not S.v then return end
    S.outN = wheelSlices("wheel beside it")
    shot("wheel_beside")
end)
step(10, function()
    closeWheel()
    if not S.v then return end
    local ok, err = pcall(function()
        local sx = isoToScreenX(pn, S.v:getX(), S.v:getY(), 0)
        local sy = isoToScreenY(pn, S.v:getX(), S.v:getY(), 0)
        local ctx = ISContextMenu.get(pn, sx, sy)
        ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, S.v, false)
        ctx:setVisible(true)
        S.ctx = ctx
    end)
    check(ok, "the truck's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.v then return end
    local names = {}
    pcall(function()
        local zm = getPlayerContextMenu(pn)._zedMenu
        if zm and zm._levels and zm._levels[1] then
            for _, r in ipairs(zm._levels[1].rows or {}) do if r.def and r.def.name then names[#names + 1] = tostring(r.def.name) end end
        else
            for _, o in ipairs(S.ctx.options or {}) do names[#names + 1] = tostring(o.name) .. " [" .. texName(o.iconTexture) .. "]" end
        end
    end)
    say("right-click menu: " .. #names .. " rows: " .. table.concat(names, " | "))
    shot("right_click")
end)
step(10, function()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
    pcall(function() if S.v then S.v:permanentlyRemove() end end)
    say("the truck taken away")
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
say("start (" .. #S.steps .. " steps)")
