-- ZeDUI/tools/qa/rw_look.lua  (Dec 2 2026, QA; tag rwl): IN GAME, Roadworthy (Workshop 3828608843, mod id
-- RealisticDrivingOverhaul) on Vehicle Kit Library (3828607335, VehicleSwissKnife), the game alone (ZeDQAShim's
-- bridge, ZeD off) or with ZeD. ONLY ON A THROWAWAY SAVE (Saves/Sandbox/ZeD-Shots-RwVan or ZeD-Shots-RwZed, copies of
-- ZeD-QA; rw_look_run.ps1 deletes them). Punch list 281 (the director, Dec 2: the next mod to support, after Unstable
-- 1.0.15); Build asked for a look past the dash too. On the drag strip, one ModernCar, everything the mods add:
--   1. the dash, engine running: Vehicle Kit Library's lamp strip docked to the game's dashboard (VSK.Dashboard.Strip)
--   2. Roadworthy's driving-tips box docked above the dashboard (RDO.Explain.notify, "NeutralGas")
--   3. the vehicle wheel in the seat (its seat belt slice comes through VSK.Menu.radial)
--   4. the seat belt fastened (RDO.Belt.toggle): the belt lamp
--   5. Mechanics (the game's window alone, ZeD's with ZeD): Roadworthy's radiator row and spark plugs row
--   6. the part right-click menus of the Engine, the Radiator (RDO_Radiator) and the Gas tank: Roadworthy's oil,
--      coolant and fuel rows (VSK.Menu.part after ISVehicleMechanics.doPartContextMenu)
--   7. the right-click menu on the car body
--   8. its options page exists (PZAPI.ModOptions "Roadworthy"); the page itself is a hand look
-- Each menu's rows and each wheel's slices are printed. Pictures rwl<v|z>_NN_<what>.png. grep "ZEDQA rwl".
-- The car and its key are taken away at the end.
local TAG = "rwl"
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
    local name = string.format("rwl%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step's fn may return "wait" to run again next frame (frames = the pause before its first run)
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = 0
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()

local function texName(t)
    local n = "none"
    pcall(function() if t then n = tostring(t:getName()) end end)
    return n
end
local function wheelSlices(label)
    local out = {}
    pcall(function()
        for _, s in ipairs(getPlayerRadialMenu(pn).slices or {}) do
            out[#out + 1] = tostring(s.text):gsub("\n", " ") .. " [" .. texName(s.texture) .. "]"
        end
    end)
    say(label .. ": " .. #out .. " slices: " .. table.concat(out, " | "))
    return out
end
local function closeWheel() pcall(function() getPlayerRadialMenu(pn):undisplay() end) end
local function menuRows(ctx)
    local names = {}
    pcall(function()
        local zm = getPlayerContextMenu(pn)._zedMenu
        if Z and zm and zm._levels and zm._levels[1] then
            for _, r in ipairs(zm._levels[1].rows or {}) do if r.def and r.def.name then names[#names + 1] = tostring(r.def.name) end end
        elseif ctx then
            for _, o in ipairs(ctx.options or {}) do names[#names + 1] = tostring(o.name) end
        end
    end)
    return names
end
local function closeMenu()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
    pcall(function() if S.ctx then S.ctx:setVisible(false) end end)
    S.ctx = nil
end
local function stripState()
    local s = "no strip"
    pcall(function()
        local ui = VSK.Dashboard.Strip.ui
        if ui then
            s = "strip shown " .. tostring(ui.shown) .. ", visible " .. tostring(ui:isVisible()) .. ", at " .. math.floor(ui:getX())
                .. "," .. math.floor(ui:getY()) .. " size " .. math.floor(ui:getWidth()) .. "x" .. math.floor(ui:getHeight())
        end
    end)
    local dash = "no game dashboard"
    pcall(function()
        local vd = getPlayerVehicleDashboard(pn)
        if vd then dash = "game dashboard visible " .. tostring(vd:isVisible()) .. " at " .. math.floor(vd:getX()) .. "," .. math.floor(vd:getY()) end
    end)
    return s .. "; " .. dash
end

step(20, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-RwVan" or w == "ZeD-Shots-RwZed")
    check(S.ok, "the game is a throwaway copy with the mods", tostring(w) .. ", ZeD " .. tostring(Z))
    check(RDO ~= nil and RDO.Belt ~= nil and RDO.Explain ~= nil, "Roadworthy is loaded")
    check(VSK ~= nil and VSK.Dashboard ~= nil and VSK.Menu ~= nil, "Vehicle Kit Library is loaded")
    if not S.ok then return end
    pcall(function() p:setGodMod(true) end)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
    pcall(function() if Z and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggle(0) end end)
    pcall(function() if Z and ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    -- 8. the options page
    local page = nil
    pcall(function() page = PZAPI.ModOptions:getOptions(RDO.Options.ID) end)
    check(page ~= nil, "Roadworthy's options page is registered", tostring(RDO.Options and RDO.Options.ID))
end)
-- the car, beside the character on the cleared drag strip (917,13037: where the KI5 truck stood)
step(10, function()
    if not S.ok then return end
    pcall(function() S.v = addVehicleDebug("Base.ModernCar", IsoDirections.N, nil, getCell():getGridSquare(917, 13037, 0)) end)
    check(S.v ~= nil, "a ModernCar spawned beside the character")
end)
step(90, function()
    local v = S.v
    if not v then return end
    pcall(function() v:repair() end)
    pcall(function() local g = v:getPartById("GasTank"); g:setContainerContentAmount(g:getContainerCapacity()) end)
    pcall(function()
        local it = v:getPartById("Battery"):getInventoryItem()
        pcall(function() it:setCurrentUsesFloat(1.0) end); pcall(function() it:setUsedDelta(1.0) end)
    end)
    pcall(function() if v:isKeysInIgnition() then v:setKeysInIgnition(false) end end)
    pcall(function() S.key = p:getInventory():AddItem(v:createVehicleKey()) end)
end)
step(30, function()
    if not S.v then return end
    pcall(function() S.v:enter(0, p); triggerEvent("OnEnterVehicle", p) end)
end)
step(60, function()
    if not S.v then return end
    check(p:getVehicle() == S.v, "the character sits in the driver's seat")
    S.t0 = getTimestampMs(); S.tries = 0
end)
-- the engine started the game's way (the key from the inventory), tried again every 4 s for 24 s
step(1, function()
    if not S.v or not p:getVehicle() then return end
    if S.v:isEngineRunning() then return end
    local since = getTimestampMs() - S.t0
    if since >= S.tries * 4000 and S.tries < 6 then
        S.tries = S.tries + 1
        pcall(function() ISVehicleMenu.onStartEngine(p) end)
    end
    if since < 24000 then return "wait" end
end)
step(90, function()
    if not S.v then return end
    check(S.v:isEngineRunning(), "the engine runs", "tries " .. tostring(S.tries))
    say("1. the dash: " .. stripState())
    shot("dash_running")
end)
-- 2. the driving-tips box
step(10, function()
    if not S.v then return end
    local ok, shown = pcall(function() return RDO.Explain.notify({ player = p }, "NeutralGas") end)
    say("2. the tips box asked for: " .. tostring(ok) .. ", shown " .. tostring(shown))
    check(ok and shown == true, "Roadworthy's tip is taken", tostring(shown))
    if Z then
        -- with ZeD (62fb8940e): ZeD's balloon out of the Messages note and a line under the mod's name, the mod's box unshown
        local M = ZeD.Messages
        local head = ZeD.ModSupport and ZeD.ModSupport.Roadworthy and ZeD.ModSupport.Roadworthy.head() or "Roadworthy"
        local line, balloon = false, false
        pcall(function()
            for _, it in ipairs(M.sources[head] and M.sources[head].items or {}) do
                if it.k == "notice" and it.key == "rdo explain NeutralGas" then line = true; S.tipText = it.text end
            end
            for _, t in ipairs(M.toasts or {}) do if t.source == head then balloon = true; S.toast = t end end
        end)
        check(line, "a line under " .. head .. " in Messages", tostring(S.tipText))
        check(balloon, "ZeD's balloon shows the tip")
        -- (Build 4f130a001, QA's two notes) a balloon whose head is its source shows its text alone (no "Roadworthy |"
        -- under "Roadworthy"), and the mod's first sentence gets its full stop
        local t = S.toast or {}
        say(string.format("2. the balloon: source %s, head %s, text %s", tostring(t.source), tostring(t.head), tostring(t.text)))
        check(t.head == nil or t.head == t.source, "the balloon's head is its source, so its body is the text alone", tostring(t.head))
        check(type(t.text) == "string" and t.text:find("^[^%.]+%.%s+%u") ~= nil, "the tip's two sentences are apart (a full stop after the first)", tostring(t.text))
        local again = nil
        pcall(function() again = RDO.Explain.notify({ player = p }, "NeutralGas") end)
        check(again == false, "the same tip again inside 30 s is held back (the mod's cooldown)", tostring(again))
    end
end)
step(30, function()
    if not S.v then return end
    local where = "none"
    pcall(function()
        local b = RDO.Explain.boxes[pn]
        if b then where = "shown " .. tostring(b.shown) .. " at " .. math.floor(b:getX()) .. "," .. math.floor(b:getY()) .. " size " .. math.floor(b:getWidth()) .. "x" .. math.floor(b:getHeight()) end
    end)
    say("the tips box: " .. where)
    if Z then check(not where:find("shown true", 1, true), "the mod's own box stays hidden with ZeD", where) end
    shot("tips_box")
    pcall(function() RDO.Explain.close(pn) end)
end)
-- 3. the wheel in the seat
step(10, function()
    if not S.v then return end
    pcall(function() ISVehicleMenu.showRadialMenu(p) end)
end)
step(45, function()
    if not S.v then return end
    local sl = wheelSlices("3. the wheel in the seat")
    local belt = false
    for _, s in ipairs(sl) do if s:find(getText("IGUI_RDO_Belt_Fasten"), 1, true) then belt = true end end
    check(belt, "the wheel has Roadworthy's seat belt slice")
    shot("wheel_in_seat")
end)
-- 4. the belt
step(10, function()
    closeWheel()
    if not S.v then return end
    pcall(function() RDO.Belt.toggle(p) end)
end)
step(150, function()
    if not S.v then return end
    local on = false
    pcall(function() on = RDO.Belt.isOn(p) end)
    check(on, "the seat belt fastens")
    say("4. after the belt: " .. stripState())
    shot("belt_fastened")
end)
-- out of the car, engine left running
step(10, function()
    if not S.v then return end
    pcall(function() RDO.Belt.set(p, false, true) end)
    pcall(function() S.v:exit(p); triggerEvent("OnExitVehicle", p) end)
end)
step(60, function()
    if not S.v then return end
    pcall(function() p:teleportTo(919.5, 13039.5, 0) end)
end)
-- 5. Mechanics
step(60, function()
    if not S.v then return end
    local ok, err = pcall(function() ISVehicleMenu.onMechanic(p, S.v) end)
    check(ok, "Mechanics opens", tostring(err or ""))
end)
-- (the character walks to the car first, then the window opens: wait for it, up to 20 s)
step(10, function()
    if not S.v then return end
    S.mt0 = S.mt0 or getTimestampMs()
    local up = false
    pcall(function()
        if Z then
            local w = ZeD_WorldWindow.getWindow(pn)
            up = ZeD_WorldWindow.isOpen(pn) and w ~= nil and w._activeTab == "vehicle"   -- (ZeD's Mechanics tab id)
        else
            local ui = getPlayerMechanicsUI(pn)
            up = ui ~= nil and ui:isVisible()
        end
    end)
    if not up and getTimestampMs() - S.mt0 < 20000 then return "wait" end
    check(up, "the Mechanics window is up", math.floor((getTimestampMs() - S.mt0) / 1000) .. " s")
end)
step(60, function()
    if not S.v then return end
    pcall(function()
        if not Z then
            local ui = getPlayerMechanicsUI(pn)
            for _, lst in ipairs({ ui.listbox, ui.bodyworklist }) do
                if lst and lst.items then
                    for _, it in ipairs(lst.items) do
                        local part = it.item and it.item.part
                        local id = part and part:getId()
                        if id == "RDO_Radiator" or id == "RDO_Ignition" or id == "GasTank" then say("5. the game's row " .. id .. ": " .. tostring(it.text)) end
                    end
                end
            end
        end
    end)
    if Z then
        -- ZeD's row names (the list and the card take the same partModel name)
        local w = ZeD_WorldWindow.getWindow(pn)
        local function zname(id)
            local ok, cm = pcall(ZeD.MechanicsTab._test.cardModel, w._mech, S.v:getPartById(id), p, S.v)
            return ok and cm and cm.p and cm.p.name or ("? " .. tostring(cm))
        end
        local want = RDO.MaintUI and RDO.MaintUI.plugsName and RDO.MaintUI.plugsName(S.v)
        local plugs, tank = zname("RDO_Ignition"), zname("GasTank")
        check(plugs == want, "ZeD's plugs row takes Roadworthy's name", plugs)
        check(tank:find("(", 1, true) ~= nil, "ZeD's gas tank row names the fuel", tank)
    end
    say("5. the plugs part's own name (what a list shows without Roadworthy's rename): " .. tostring(getText("IGUI_VehiclePartRDO_Ignition"))
        .. "; Roadworthy's name: " .. tostring(RDO.MaintUI and RDO.MaintUI.plugsName and RDO.MaintUI.plugsName(S.v)))
    shot("mechanics")
end)
-- the radiator picked: the game's list scrolled to its row (Roadworthy draws "95% Remaining" there), ZeD's card for it
step(10, function()
    if not S.v then return end
    local picked = false
    pcall(function()
        if Z then
            local w = ZeD_WorldWindow.getWindow(pn)
            if w and w._mech then w._mech.card = "RDO_Radiator"; picked = true end
        else
            local ui = getPlayerMechanicsUI(pn)
            for _, lst in ipairs({ ui.listbox, ui.bodyworklist }) do
                if lst and lst.items then
                    for i, it in ipairs(lst.items) do
                        local part = it.item and it.item.part
                        if part and part:getId() == "RDO_Radiator" then
                            lst.selected = i; picked = true
                            if lst.ensureVisible then lst:ensureVisible(i) end
                        end
                    end
                end
            end
        end
    end)
    check(picked, "the radiator is picked in Mechanics")
end)
step(60, function()
    if not S.v then return end
    local rad = S.v:getPartById("RDO_Radiator")
    if rad then say("5. the radiator holds " .. tostring(rad:getContainerContentAmount()) .. " of " .. tostring(rad:getContainerCapacity())) end
    shot("mechanics_radiator")
end)
-- ZeD only: the gas tank's card (its Engine: Gasoline row, 62fb8940e)
if Z then
    step(10, function()
        if not S.v then return end
        pcall(function() ZeD_WorldWindow.getWindow(pn)._mech.card = "GasTank" end)
    end)
    step(60, function()
        if not S.v then return end
        shot("mechanics_gastank")
    end)
end
-- 6. the part menus
for _, pid in ipairs({ "Engine", "RDO_Radiator", "GasTank" }) do
    step(10, function()
        if not S.v then return end
        closeMenu()
        local part = S.v:getPartById(pid)
        if not part then say("6. no part " .. pid .. " on this car"); S.skip = true; return end
        S.skip = nil
        local ok, err = pcall(function()
            if Z then
                ZeD.MechanicsTab._test.partContextMenu(part, p, nil, math.floor(SW / 2), math.floor(SH / 2))
            else
                local ui = getPlayerMechanicsUI(pn)
                ui:doPartContextMenu(part, math.floor(SW / 2), math.floor(SH / 2))
                S.ctx = ui.context
            end
        end)
        check(ok, "the " .. pid .. " part menu is asked for", tostring(err or ""))
    end)
    step(30, function()
        if not S.v or S.skip then return end
        local rows = menuRows(S.ctx)
        say("6. " .. pid .. " part menu: " .. #rows .. " rows: " .. table.concat(rows, " | "))
        shot("part_menu_" .. pid)
    end)
end
step(10, function()
    closeMenu()
    pcall(function() if Z and ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    pcall(function() local ui = getPlayerMechanicsUI(pn); if ui and ui:isVisible() then ui:close() end end)
end)
-- 7. the car body's right-click menu
step(30, function()
    if not S.v then return end
    local ok, err = pcall(function()
        local sx = isoToScreenX(pn, S.v:getX(), S.v:getY(), 0)
        local sy = isoToScreenY(pn, S.v:getX(), S.v:getY(), 0)
        local ctx = ISContextMenu.get(pn, sx, sy)
        ISVehicleMenu.FillMenuOutsideVehicle(pn, ctx, S.v, false)
        ctx:setVisible(true)
        S.ctx = ctx
    end)
    check(ok, "the car's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.v then return end
    local rows = menuRows(S.ctx)
    say("7. the car's right-click menu: " .. #rows .. " rows: " .. table.concat(rows, " | "))
    shot("car_right_click")
end)
step(10, function()
    closeMenu()
    pcall(function() if S.v then S.v:permanentlyRemove() end end)
    pcall(function() if S.key then p:getInventory():Remove(S.key) end end)
    say("the car and its key taken away")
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
        local ok, r = pcall(st.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
say("start (" .. #S.steps .. " steps)")
