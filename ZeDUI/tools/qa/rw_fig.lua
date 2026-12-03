-- ZeDUI/tools/qa/rw_fig.lua  (Dec 2 2026, QA; tag rwf): IN GAME, punch list 281's car drawing ("every part a spot",
-- Build 5723b35bf, spread 4f130a001): the Vehicle tab's figure with Roadworthy's column (RealisticDrivingOverhaul on) and without it
-- (ZeD alone). ONLY ON A THROWAWAY SAVE: rw_look_run.ps1 -Test rw_fig -Only zed (with Roadworthy) or -Only zednr (ZeD
-- alone), at 4K, 1080p or the Deck (-Mode windowed -Width -Height). The real cursor moves (release_check_mouse.ps1,
-- started by the runner).
-- On the drag strip, one car of each body the drawing has (one script per overlay picture, plus the cargo van and the
-- shuttle van), each in turn: the new parts get a spread of conditions (100, 60, 30, 8) and the last seat is taken
-- out (the missing part's red rim), the game's own Vehicle Mechanics inspects it, then:
--   1. the zoom: 2x at 4K, 1x below (the art stays even)
--   2. Roadworthy's column: its five parts each have a spot when the car has them; none when it doesn't
--   3. every new part the car has (the dash, the seats, the trunk lid, the taillights, Roadworthy's five) has a spot
--   4. the columns spread edge to edge, in line with the summary's Overall and its percentage (Build 4f130a001; a
--      trailer keeps the baked layout, centred), and nothing is cut by the pane's edges
--   5. the seats on the drawing are the car's own (a cargo van's two, a shuttle van's six)
--   6. the real cursor over each new part's spot lights that part; over a new part's row lights it too
-- Pictures rwf<r|n>_<w>x<h>_NN_<body>_<what>.png. grep "ZEDQA rwf". Each car and its key are taken away after.
local function say(s) print("ZEDQA rwf " .. tostring(s)) end
if ZEDQA_HOME then ZEDQA_HOME("rwf") end
local p = getPlayer()
local MT = ZeD and ZeD.MechanicsTab
local F = ZeD and ZeD.MechFigs
if not (p and MT and F and F.parts) then say("ERR the Vehicle tab or the new drawing (MechFigs.parts) is not loaded"); say("DONE"); return end
local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
local RDO_ON = RDO ~= nil and RDO.Fuel ~= nil
local passes, fails, nshot = 0, 0, 0
local NOMOUSE = false   -- set when the mouse helper does not answer: the cursor checks stop
local function check(ok, what, detail)
    if ok then passes = passes + 1 else fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail and detail ~= "" and (" | " .. tostring(detail)) or ""))
    return ok
end
local function shot(n)
    nshot = nshot + 1
    local name = string.format("rwf%s_%dx%d_%02d_%s", RDO_ON and "r" or "n", sw, sh, nshot, n)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function W() return ZeD_WorldWindow.getWindow() end
local function S() local w = W(); return w and MT.getState(w) end
if getGameSpeed() <= 0 then setGameSpeed(1) end
pcall(function() p:setGodMod(true) end)
-- (Dec 3 2026: on the character, as the other scripts do; the sandbox has no such option in 42.23 and the game
-- logged a Java exception for it, which marked the run FAIL)
pcall(function() p:setZombiesDontAttack(true) end)

-- ---- the real cursor (release_check_mouse.ps1 "move")
local function moveReq(x, y)
    pcall(function() local fw = getFileWriter("zedqa_click_done.txt", true, false); fw:write(""); fw:close() end)
    pcall(function() local f = getFileWriter("zedqa_click.txt", true, false); f:write("move " .. math.floor(x) .. " " .. math.floor(y)); f:close() end)
end
local function moved()
    local r = getFileReader("zedqa_click_done.txt", false)
    local l = r and r:readLine()
    if r then r:close() end
    return l ~= nil and l:find("done", 1, true) ~= nil
end

-- ---- the queue: step(n, fn) runs fn then waits n frames ("wait" from fn runs it again after n);
-- waitFor(n, max, cond, fn) waits n frames, then until cond (at most max frames), then runs fn
local Q, qi, wait, cur, waited = {}, 0, 0, nil, 0
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
local function waitFor(n, max, cond, fn) Q[#Q + 1] = { n = n, fn = fn, cond = cond, max = max } end

-- ---- the bodies: one car per overlay picture (a common script when there is one), plus both vans
local PREFER = { ["4door_"] = "Base.CarNormal", ["smallcar_"] = "Base.SmallCar", ["stationwagon_"] = "Base.CarStationWagon",
    ["suv_"] = "Base.SUV", ["van_"] = "Base.Van", ["offroad_"] = "Base.OffRoad", ["sportscar_"] = "Base.SportsCar",
    ["truck_"] = "Base.PickUpTruck", ["utilitytrailer_"] = "Base.Trailer", ["livestocktrailer_"] = "Base.Trailer_Livestock" }
-- (first 4K run: the scripts' short names missed the game's overlay list, keyed by full name, and only 4 bodies were
-- found: the list is read from ISCarMechanicsOverlay.CarList itself, as ZeD's overlayInfo does)
local OV = ISCarMechanicsOverlay
local bodies, byPre = {}, {}
local listed = {}
for name, props in pairs(OV and OV.CarList or {}) do listed[#listed + 1] = { name = name, pre = props.imgPrefix } end
table.sort(listed, function(a, b) return a.name < b.name end)
for _, e in ipairs(listed) do
    local low = e.name:lower()
    local exists = false
    pcall(function() exists = getScriptManager():getVehicle(e.name) ~= nil end)
    if exists and e.pre and F.unions[e.pre] and not low:find("burnt", 1, true) and not low:find("smashed", 1, true) then
        if not byPre[e.pre] or PREFER[e.pre] == e.name then byPre[e.pre] = e.name end
    end
end
local pres = {}
for pre in pairs(byPre) do pres[#pres + 1] = pre end
table.sort(pres)
for _, pre in ipairs(pres) do bodies[#bodies + 1] = { pre = pre, script = byPre[pre] } end
-- the shuttle van beside the cargo van (Build: "shuttle vans have six, cargo vans light the two front only")
pcall(function()
    local props = OV.CarList["Base.VanSeats"]
    if props and byPre["van_"] ~= "Base.VanSeats" then bodies[#bodies + 1] = { pre = props.imgPrefix, script = "Base.VanSeats" } end
end)
-- (Build 730cda5f1: the light bar on the police car, the step van's rear door on the van body)
for _, extra in ipairs({ "Base.CarLightsPolice", "Base.StepVan" }) do
    pcall(function()
        local props = OV.CarList[extra]
        if props and getScriptManager():getVehicle(extra) then bodies[#bodies + 1] = { pre = props.imgPrefix, script = extra } end
    end)
end
local names = {}
for _, b in ipairs(bodies) do names[#names + 1] = b.pre .. "=" .. b.script end
say(string.format("start: %dx%d, Roadworthy %s, %d bodies: %s", sw, sh, tostring(RDO_ON), #bodies, table.concat(names, ", ")))

local COND = { 100, 60, 30, 8 }
local function isNew(id) return F.parts[id] ~= nil end
local function layerOf(pre, id)
    local img = F.parts[id]
    return img and F.layers[pre .. img] or nil
end
local function zoneOf(s, id) for _, z in ipairs(s.figZones or {}) do if z.id == id then return z end end end
-- what figurePartAt picks at a point: the smallest spot there
-- (Build f918276c4: the smallest part box first, its 2 px margin only when the cursor is in no part box; zones carry
-- the part box as ix/iy/iw/ih, older ones not)
local function pickAt(s, x, y)
    local best, bestA, near, nearA
    for _, z in ipairs(s.figZones or {}) do
        if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then
            local ix, iy, iw, ih = z.ix or z.x, z.iy or z.y, z.iw or z.w, z.ih or z.h
            if x >= ix and y >= iy and x < ix + iw and y < iy + ih then
                local a = iw * ih
                -- (Build e080a3cee, punch 282: over a part's own pixels it counts at its real size)
                if z.rx and x >= z.rx and y >= z.ry and x < z.rx + z.rw and y < z.ry + z.rh then a = z.rw * z.rh end
                if not bestA or a < bestA then best, bestA = z.id, a end
            else
                local a = z.w * z.h
                if not nearA or a < nearA then near, nearA = z.id, a end
            end
        end
    end
    return best or near
end
-- a point inside the part's spot that picks it (not a smaller neighbour's)
-- (Build c2acc902c, punch 282: the old pick took the centre or the first odd-step point, which could sit on the part's
-- edge row, and the panel's fractional position then put the real cursor half a pixel into the neighbour's row. Now
-- every pixel is tried and the point nearest the centre whose 3 x 3 neighbours all pick the part wins.)
-- (QA, Dec 3 2026: the cursor goes to floor(panel + x) + 1, which lands on pixel x when the panel's corner is
-- fractional and on x + 1 when it is whole, so the point and its right, lower and lower-right neighbours must pick
-- the part. 3 x 3 asked for more than the cursor can miss by, and found no point on the Deck's two-pixel wagon bed.)
local function ownPoint(s, z)
    local cx, cy = z.x + z.w / 2, z.y + z.h / 2
    local bx, by, bd
    for y = z.y, z.y + z.h - 2 do
        for x = z.x, z.x + z.w - 2 do
            local d = (x - cx) * (x - cx) + (y - cy) * (y - cy)
            if not bd or d < bd then
                local all = true
                for oy = 0, 1 do
                    for ox = 0, 1 do
                        if all and pickAt(s, x + ox, y + oy) ~= z.id then all = false end
                    end
                end
                if all then bx, by, bd = x, y, d end
            end
        end
    end
    return bx, by
end

local B   -- the body in hand: { pre, script, v, key, newIds, seats, ... }
local function body(b)
    step(10, function()
        B = { pre = b.pre, script = b.script, tag = b.script:gsub("Base%.", "") }
        B.v = ZEDQA_CAR_SPAWN and ZEDQA_CAR_SPAWN(b.script, "rwf") or nil
        if not B.v then say("ERR " .. b.script .. ": no car (no clear spot)"); return end
        pcall(function() B.key = p:getInventory():AddItem(B.v:createVehicleKey()) end)
        -- the new parts the car has, a spread of conditions; the last seat out (its red rim)
        B.newIds, B.seats = {}, {}
        local n = 0
        for i = 0, B.v:getPartCount() - 1 do
            local pt = B.v:getPartByIndex(i)
            local id = pt:getId()
            if isNew(id) then
                B.newIds[#B.newIds + 1] = id
                if id:sub(1, 4) == "Seat" then B.seats[#B.seats + 1] = id end
                n = n + 1
                pcall(function() pt:setCondition(COND[(n - 1) % #COND + 1]) end)
            end
        end
        table.sort(B.newIds)
        table.sort(B.seats)
        if #B.seats > 0 then
            local last = B.v:getPartById(B.seats[#B.seats])
            pcall(function() last:setInventoryItem(nil) end)
            B.missingSeat = B.seats[#B.seats]
        end
        say(string.format("%s (%s): new parts %d: %s; seats %d; out: %s", B.tag, B.pre, #B.newIds, table.concat(B.newIds, ", "), #B.seats, tostring(B.missingSeat)))
    end)
    step(60, function()
        if not B.v then return end
        if not ZeD_WorldWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end
        ISVehicleMenu.onMechanic(p, B.v)
    end)
    local function onIt()
        local s = S()
        local e = s and s.vehicles and s.vehicles[s.idx]
        return B.v and MT.isInspected(B.v) and e and e.vehicle == B.v and W()._activeTab == "vehicle"
    end
    -- (Dec 2 2026 runs: 1 to 4 bodies a run were never reached, the character 4 to 11 tiles off with the walk dropped;
    -- after 20 s the queue is logged, the character set beside the car and the look asked for again)
    waitFor(30, 1200, onIt, function()
        if not B.v or onIt() then return end
        local q = {}
        pcall(function()
            local qa = ISTimedActionQueue.getTimedActionQueue(p)
            for _, a in ipairs(qa and qa.queue or {}) do q[#q + 1] = tostring(a.Type) end
        end)
        say(string.format("%s: not reached in 20 s (%.0f tiles off, queue: %s): set beside it and asked again", B.tag, B.v:DistTo(p), #q > 0 and table.concat(q, ", ") or "empty"))
        B.retried = true
        ISTimedActionQueue.clear(p)
        local x, y = B.v:getX() + 2.5, B.v:getY()
        p:setX(x); p:setY(y); p:setLastX(x); p:setLastY(y)
        ISVehicleMenu.onMechanic(p, B.v)
    end)
    waitFor(30, 2400, onIt, function()
        if not B.v then return end
        local s0 = S()
        local e0 = s0 and s0.vehicles and s0.vehicles[s0.idx]
        check(MT.isInspected(B.v) and e0 and e0.vehicle == B.v, B.tag .. ": inspected, the Vehicle tab on it", string.format("inspected %s, the tab on %s, %d vehicles listed, tab %s, the character %.0f tiles off",
            tostring(MT.isInspected(B.v)), tostring(e0 and e0.vehicle and e0.vehicle:getScriptName()), s0 and s0.vehicles and #s0.vehicles or -1, tostring(W() and W()._activeTab), B.v:DistTo(p)))
        moveReq(sw - 4, sh - 4)   -- the cursor off the window for the plain picture
    end)
    waitFor(5, 600, function() return NOMOUSE or moved() end, function() end)
    step(30, function()
        local s = S()
        if not (B.v and s and s.figClip) then say("ERR " .. B.tag .. ": no figure"); return end
        local T = ZeD.T
        local g = T.px(2)
        local c = s.figClip
        local scrollW = T.sp.scrollbarW
        local zones = s.figZones or {}
        -- 1. the zoom, from a new part's spot (its layer's width times the zoom, plus the frame's 2 px each side)
        local sc
        for _, z in ipairs(zones) do
            local L = layerOf(B.pre, z.id)
            if not sc and L and L.w > 0 then sc = (z.w - 2 * g) / L.w; B.refZ, B.refL = z, L end
        end
        local want = (sw >= 3000) and 2 or 1
        if sc then
            check(math.abs(sc - want) < 0.01, B.tag .. ": the drawing at " .. want .. "x", string.format("%.2fx (pane %d wide, the widest figure %s)", sc, c.w, tostring(F.maxW)))
        else
            say(B.tag .. ": no new part's spot to read the zoom from")
        end
        -- 2. Roadworthy's column
        local rdoHave, rdoSpots = 0, 0
        for _, id in ipairs(B.newIds) do if id:sub(1, 4) == "RDO_" then rdoHave = rdoHave + 1 end end
        for _, z in ipairs(zones) do if z.id:sub(1, 4) == "RDO_" then rdoSpots = rdoSpots + 1 end end
        if RDO_ON and B.pre:find("trailer", 1, true) == nil then
            check(rdoHave == 5 and rdoSpots == 5, B.tag .. ": Roadworthy's five parts each have a spot (the column)", rdoSpots .. " spots of " .. rdoHave .. " parts")
        else
            check(rdoSpots == 0, B.tag .. ": no Roadworthy column", rdoSpots .. " spots")
        end
        -- 3. every new part the car has, a spot
        local lost = {}
        for _, id in ipairs(B.newIds) do if not zoneOf(s, id) then lost[#lost + 1] = id end end
        check(#lost == 0, B.tag .. ": every new part has a spot (" .. #B.newIds .. ")", #lost > 0 and ("none for " .. table.concat(lost, ", ")) or "")
        -- 3b. (the director, Dec 2 2026: "empty trailer bed, empty truck bed, just a white blank square") every part the
        -- Vehicle tab lists (all but the game's nodisplay ones), a spot: the pickup's bed is TruckBedOpen and the
        -- utility trailer's TrailerTrunk, names neither the game's overlay nor MechFigs.parts knew
        local unseen, listed = {}, 0
        for i = 0, B.v:getPartCount() - 1 do
            local part = B.v:getPartByIndex(i)
            if (part:getCategory() or "Other") ~= "nodisplay" then
                listed = listed + 1
                if not zoneOf(s, part:getId()) then unseen[#unseen + 1] = part:getId() end
            end
        end
        check(#unseen == 0, B.tag .. ": every part in the list has a spot (" .. listed .. ")", #unseen > 0 and ("none for " .. table.concat(unseen, ", ")) or "")
        -- 4. centred, and nothing cut by the pane
        if sc and B.refZ then
            -- (Build 4f130a001, the director's follow-up: the columns spread across the box, the first flush left, the last
            -- flush right, so the edges line up with the summary's Overall and its percentage; a trailer, or a box too
            -- narrow, keeps the baked layout centred)
            local pad = T.px(10)   -- MechanicsTab's PAD
            local fx, fw = c.x + pad, (c.w - scrollW) - pad * 2
            local spread = MT.figSpread and MT.figSpread(F, B.pre, sc, fx, fw, rdoSpots > 0)
            if spread then
                local lo, hi
                for _, z in ipairs(zones) do
                    local l, r = z.x + g, z.x + z.w - g
                    if not lo or l < lo then lo = l end
                    if not hi or r > hi then hi = r end
                end
                local gl = {}
                for _, k in ipairs({ "rdo", "left", "car", "right" }) do if spread[k] then gl[#gl + 1] = k .. " " .. (spread[k] - fx) end end
                check(lo and math.abs(lo - fx) <= 1 and math.abs(hi - (fx + fw)) <= 1, B.tag .. ": the figure spread edge to edge, in line with the summary",
                    string.format("left edge %+d, right edge %+d px from the summary's (box %d wide; groups at %s)", math.floor(lo - fx), math.floor(hi - (fx + fw)), fw, table.concat(gl, ", ")))
            else
                local U = F.unions[B.pre]
                local core = F.cores and F.cores[B.pre]
                local use = (rdoSpots > 0 or not core) and U or core
                local ox = B.refZ.x + g - (B.refL.x - use.x) * sc
                local left = ox - c.x
                local right = (c.x + c.w - scrollW) - (ox + use.w * sc)
                check(math.abs(left - right) <= sc + 1, B.tag .. ": the baked layout centred in its pane (" .. ((use == U) and "with the column" or "the core") .. ")",
                    string.format("%d px left, %d px right", math.floor(left), math.floor(right)))
            end
            local cut = {}
            for _, z in ipairs(zones) do if z.x + g < c.x or z.x + z.w - g > c.x + c.w - scrollW then cut[#cut + 1] = z.id end end
            check(#cut == 0, B.tag .. ": no part cut by the pane's edges", table.concat(cut, ", "))
        end
        -- 5. the seats
        local seatSpots = {}
        for _, z in ipairs(zones) do if z.id:sub(1, 4) == "Seat" then seatSpots[#seatSpots + 1] = z.id end end
        table.sort(seatSpots)
        check(table.concat(seatSpots, ",") == table.concat(B.seats, ","), B.tag .. ": the seats drawn are the car's own (" .. #B.seats .. ")", table.concat(seatSpots, ", "))
        shot(B.tag .. "_figure")
        -- 6. what the cursor visits: each new part's spot, and one new part's row (Roadworthy's radiator, else the heater, else the first in view)
        B.hq, B.hi, B.miss, B.lit = {}, 0, {}, 0
        if NOMOUSE then return end
        local px, py = s.panel:getAbsoluteX(), s.panel:getAbsoluteY()
        -- (Build f918276c4: a hatch's trunk and its lid were one box; the lid, the trunk, the beds and the wagon's rear
        -- window beside its trunk are each visited too)
        local visit, seen = {}, {}
        for _, id in ipairs(B.newIds) do visit[#visit + 1] = id; seen[id] = true end
        for _, id in ipairs({ "TruckBed", "TruckBedOpen", "TrailerTrunk", "TrunkDoor", "TrunkDoorOpened", "DoorRear", "WindshieldRear" }) do
            if not seen[id] and B.v:getPartById(id) then visit[#visit + 1] = id; seen[id] = true end
        end
        for _, id in ipairs(visit) do
            local z = zoneOf(s, id)
            if z then
                local x, y = ownPoint(s, z)
                -- (Build c2acc902c: floor + 1 lands the cursor inside the pixel meant, the panel's corner being fractional)
                if x then B.hq[#B.hq + 1] = { kind = "spot", id = id, x = math.floor(px + x) + 1, y = math.floor(py + y) + 1, shot = (id == "RDO_Radiator" or (id == "Heater" and not RDO_ON)) }
                else B.miss[#B.miss + 1] = "spot:" .. id .. " (no point of its own: a smaller part covers it)" end
            end
        end
        local row
        for _, want2 in ipairs({ "RDO_Radiator", "Heater" }) do
            for _, r in ipairs(s.lastRows or {}) do
                local rc, cy = r.clip, r.y + math.floor(r.h / 2)
                if not row and r.part == want2 and (not rc or (cy >= rc.y and cy < rc.y + rc.h)) then row = r end
            end
        end
        if not row then
            for _, r in ipairs(s.lastRows or {}) do
                local rc, cy = r.clip, r.y + math.floor(r.h / 2)
                if not row and isNew(r.part) and (not rc or (cy >= rc.y and cy < rc.y + rc.h)) then row = r end
            end
        end
        if row then B.hq[#B.hq + 1] = { kind = "row", id = row.part, x = px + row.x + 20, y = py + row.y + math.floor(row.h / 2), shot = true }
        else say(B.tag .. ": no new part's row in view") end
    end)
    step(5, function()
        if not (B.v and B.hq) then return end
        if B.pending then
            if not moved() then
                B.pw = B.pw + 1
                if B.pw < 60 then return "wait" end
                -- (Dec 2 first 4K run: every move went unanswered and each waited 10 s, the character standing at the
                -- open hood for minutes. One miss now ends the cursor checks for the whole run.)
                say("ERR the mouse helper never answered (is release_check_mouse.ps1 watching mod_storage/zed_ui?): no cursor checks from here")
                NOMOUSE = true
                check(false, B.tag .. ": the cursor lights each new part", "no mouse helper")
                B.hq = {}
                B.pending = false
                return
            end
            if B.settle > 0 then B.settle = B.settle - 1; return "wait" end
            local s = S()
            local t = B.hq[B.hi]
            if s and s.hl == t.id then B.lit = B.lit + 1 else B.miss[#B.miss + 1] = t.kind .. ":" .. t.id .. " lit " .. tostring(s and s.hl) end
            if t.shot then shot(B.tag .. "_" .. t.kind .. "_" .. t.id) end
            B.pending = false
        end
        B.hi = B.hi + 1
        local t = B.hq[B.hi]
        if not t then
            if NOMOUSE then say(B.tag .. ": the cursor not checked (no mouse helper)"); return end
            check(#B.miss == 0, B.tag .. ": the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (" .. B.lit .. " of " .. #B.hq .. ")", table.concat(B.miss, "; "))
            return
        end
        moveReq(t.x, t.y)
        B.pending, B.pw, B.settle = true, 0, 4
        return "wait"
    end)
    step(10, function()
        pcall(function() if B.v then B.v:permanentlyRemove() end end)
        pcall(function() if B.key then p:getInventory():Remove(B.key) end end)
        B.v = nil
    end)
end
for _, b in ipairs(bodies) do body(b) end
step(10, function() moveReq(sw - 4, sh - 4) end)

local function tick()
    if wait > 0 then wait = wait - 1; return end
    if cur then
        waited = waited + 1
        local ok, done = pcall(cur.cond)
        if not (ok and done) and waited < cur.max then return end
        local ok2, err = pcall(cur.fn)
        if not ok2 then say("ERR " .. tostring(err)) end
        cur = nil
        return
    end
    qi = qi + 1
    local e = Q[qi]
    if not e then
        Events.OnTick.Remove(tick)
        say("end: " .. passes .. " pass, " .. fails .. " fail")
        say(fails == 0 and "VERDICT PASS" or ("VERDICT FAIL " .. fails))
        say("DONE")
        return
    end
    if e.cond then cur, waited, wait = e, 0, e.n; return end
    wait = e.n
    local ok, r = pcall(e.fn)
    if not ok then say("ERR " .. tostring(r)) end
    if ok and r == "wait" then qi = qi - 1 end
end
Events.OnTick.Add(tick)
