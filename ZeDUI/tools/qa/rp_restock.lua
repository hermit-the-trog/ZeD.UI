-- ZeDUI/tools/qa/rp_restock.lua  (Nov 28 2026, QA; tag rp_restock): in game, on the QA save with ZeD + Loadouts, built
-- on rt_kit.lua (run it first: rp_restock.txt). Two pictures for the director's 1.0 visual report, full-screen shots
-- (getCore():TakeFullScreenshot) saved to Zomboid/Screenshots as rp_<name>.png:
--   rp_restock_step  a restock under way: its step in the thought bubble over his head, naming the thing it gets
--                    next, where it is and the count ("SCREWDRIVER, CRATE, 1 OF 1"; Hermit, Nov 28 2026: "name the
--                    next item"; Loadouts' ZeD_RestockLine on
--                    ZeD's ZeD.ActionBar.addLine; Hermit, Nov 28 2026, "Yes, number one": the to-do pinned at the
--                    screen's left edge is gone)
--   rp_restock_done  the list done: the small bubble with the green check over his head (ZeD.Bubbles.noteIcon,
--                    Hermit, Nov 28 2026), the thought bubble's line gone and no action Done bubble under it
-- The staging is rt_inventory.lua 8m's: a loadout made for the picture (ZeD.Lists) asks for one thing he lacks, which
-- waits in a crate beside him; applied and restocked the Casual way (ZeD.Restock.start). Both windows are shut for the
-- pictures, and he is set on open ground with the crate behind him, so nothing stands in front of him. Each picture waits for the bubble to draw the restock's own line (the
-- action bar layer's drawn state, ZeD.ActionBar.verboseText, against ZeD.RestockLine.line) for 3 frames; a state that
-- never shows is a FAIL and no picture is taken.
-- NEVER: a real loadout or list touched, anything kept.
-- Put back: the restock stopped if it still runs, the run, the applied loadout, home, trip and the list ids as found, the
-- list deleted, the Loadouts and Restock switches as found, the thing taken away, the crate taken away, the loose things
-- set in the crate given back, the windows as found. grep "ZEDQA rp_restock".

if not RT then
    print("ZEDQA rp_restock ERR the kit (rt_kit.lua) did not run first")
    print("ZEDQA rp_restock VERDICT FAIL 1")
    print("ZEDQA rp_restock DONE")
    return
end

local Q = RT.make("rp_restock")
local S = { shots = {}, shed = {} }
local H = {}
S.p, S.pn = RT.p, RT.pn
-- (the crate behind him on screen first, so it never stands in front of him)
S.RING1 = { { -1, 0 }, { 0, -1 }, { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }

-- a step that does nothing once the part was skipped or failed (the put-back steps use Q.step itself)
local function step(n, fn) Q.step(n, function() if S.off then return end; fn() end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() if S.off then return true end; return cond() end,
        function(ok) if S.off then return end; fn(ok) end)
end

-- ===================================================================== small things (rp_pics' and rt_inventory's)
function H.loadOpt()
    local LO = ZeDLoadouts
    if type(LO) == "table" and LO.loadoutsOption then return LO end
    return ZeD.Settings
end
function H.where(it) local c = nil; pcall(function() c = it:getContainer() end); return c end
function H.sq(dx, dy)
    local h = S.spot or S.home
    return getCell():getGridSquare(math.floor(h.x) + dx, math.floor(h.y) + dy, math.floor(h.z))
end
function H.goTo(x, y, z)
    pcall(function()
        S.p:setX(x); S.p:setY(y); S.p:setZ(z)
        S.p:setLastX(x); S.p:setLastY(y); S.p:setLastZ(z)
    end)
end
-- (Nov 28 2026, QA: the first take had a hen house of the QA save in front of his legs) open ground for the picture: his
-- square and the squares in front of him on screen (+x, +y) and beside him all free, so nothing stands before him
S.OPEN = { { 0, 0 }, { -3, -3 }, { -4, 0 }, { 0, -4 }, { -6, -2 }, { -2, -6 }, { 4, -4 }, { -4, 4 }, { -6, -6 } }
S.CLEAR = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 }, { 1, 2 }, { 2, 2 }, { -1, 0 }, { 0, -1 }, { -1, 1 }, { 1, -1 } }
-- (Nov 28 2026, QA: the second take found no spot: grass and weeds are objects too. Open is walkable, no tree, no
-- vehicle, nothing solid; the crate's own squares still use H.isFree)
function H.open(sq)
    local good = false
    pcall(function()
        good = sq ~= nil and sq:getFloor() ~= nil and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil
    end)
    return good
end
-- a square a crate can stand on: open, nothing lying there
function H.crateOk(sq)
    local none = false
    pcall(function() none = sq:getWorldObjects():size() == 0 end)
    return H.open(sq) and none
end
function H.openSpot()
    local h = S.home
    for _, o in ipairs(S.OPEN) do
        local all = true
        for i, c in ipairs(S.CLEAR) do
            local sq = getCell():getGridSquare(math.floor(h.x) + o[1] + c[1], math.floor(h.y) + o[2] + c[2], math.floor(h.z))
            local crate = (c[1] == -1 and c[2] == 0) or (c[1] == 0 and c[2] == -1)
            if not ((crate and H.crateOk(sq)) or (not crate and H.open(sq))) then all = false; break end
        end
        if all then return { x = math.floor(h.x) + o[1] + 0.5, y = math.floor(h.y) + o[2] + 0.5, z = h.z, dx = o[1], dy = o[2] } end
    end
    return nil
end
function H.isFree(sq)
    local good = false
    pcall(function()
        good = sq ~= nil and sq:getFloor() ~= nil and sq:isFree(false) and not sq:HasTree()
            and sq:getObjects():size() <= 1 and sq:getWorldObjects():size() == 0 and sq:getVehicleContainer() == nil
    end)
    return good
end
function H.mkCrate()
    for _, o in ipairs(S.RING1) do
        local sq = H.sq(o[1], o[2])
        if sq and ((S.spot and H.crateOk(sq)) or H.isFree(sq)) then
            local c = nil
            pcall(function()
                local obj = IsoObject.new(getCell(), sq, "carpentry_01_16")
                obj:createContainersFromSpriteProperties()
                sq:AddTileObject(obj)
                local inv = obj:getContainer()
                if inv then pcall(function() inv:setExplored(true) end); c = { obj = obj, inv = inv } end
            end)
            if c then return c end
        end
    end
    return nil
end
function H.removeObj(obj)
    if not obj then return end
    local sq = nil
    pcall(function() sq = obj:getSquare() end)
    pcall(function() local ct = obj:getContainer(); if ct then ct:removeAllItems() end end)
    if sq then
        pcall(function() sq:transmitRemoveItemFromSquare(obj) end)
        pcall(function() if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end end)
        pcall(function() sq:RecalcProperties() end)
    end
end
function H.objLeft(obj)
    local idx = -1
    if obj then pcall(function() idx = obj:getObjectIndex() end) end
    return idx >= 0
end
function H.removeItem(it)
    if not it then return end
    pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
end
function H.load()
    local load, most = 0, 0
    pcall(function() load, most = S.p:getInventoryWeight(), S.p:getMaxWeight() end)
    return load or 0, most or 0
end
-- (Casual restock takes nothing past what he can carry: loose things, not held, worn or on the belt, wait in the crate)
function H.shed()
    local need = 0
    pcall(function() need = S.item:getUnequippedWeight() or 0 end)
    local load0, most = H.load()
    if load0 + need > most then
        local inv = S.p:getInventory()
        local loose = {}
        pcall(function()
            local items = inv:getItems()
            for i = 0, items:size() - 1 do loose[#loose + 1] = items:get(i) end
        end)
        for _, it in ipairs(loose) do
            if H.load() + need <= most then break end
            local keep = true
            pcall(function() keep = S.p:isEquipped(it) or (it:getAttachedSlot() or -1) > -1 end)
            if not keep then
                pcall(function() inv:Remove(it); S.crate.inv:AddItem(it) end)
                if H.where(it) == S.crate.inv then S.shed[#S.shed + 1] = it end
            end
        end
    end
    return H.load() + need <= most
end
function H.unshed()
    local inv = S.p:getInventory()
    for _, it in ipairs(S.shed) do
        if H.where(it) == S.crate.inv then pcall(function() S.crate.inv:Remove(it); inv:AddItem(it) end) end
    end
    S.shed = {}
end
-- what the thought bubble over his head draws this frame (the layer's own drawn state) against the restock's line
function H.bubble()
    local AB = ZeD.ActionBar
    local layer = AB and AB._layers and AB._layers[S.pn]
    local st = layer and layer._drawSt
    if not st then return nil end
    local ok, L1, _, L2 = pcall(AB.verboseText, st)
    if not ok then return nil end
    return { st = st, L1 = L1, L2 = L2 }
end
function H.shows()
    local AB, RL = ZeD.ActionBar, ZeD.RestockLine
    local job = RL and RL.line(S.pn)
    local b = H.bubble()
    if not (job and b) then return false, job, b end
    local want2 = (job.line and job.line ~= "") and AB.lineText(job.line) or nil
    local shows = (b.st.jobLine ~= nil and b.L2 == want2)
        or (b.st.phase == "job" and b.L1 == AB.lineText(job.head or "") and (want2 == nil or b.L2 == want2))
    return shows, job, b
end
function H.said(job, b)
    return "line " .. tostring(job and job.head) .. " / " .. tostring(job and job.line) .. " (" .. tostring(job and job.tone)
        .. "); bubble " .. tostring(b and b.L1) .. " / " .. tostring(b and b.L2)
end

-- ===================================================================== the picture
-- want() holds for 3 frames running (a step lasts about a second), then Zomboid/Screenshots/rp_<name>.png
-- (giveUp() true: the state is past, stop waiting, a FAIL; Nov 28 2026: a step picture that waited out let the done
-- note fade before the done picture looked for it)
function H.shot(name, what, want, max, giveUp)
    local st = { n = 0 }
    waitFor(1, max, function()
        local ok = false
        pcall(function() ok = want() and true or false end)
        if ok then st.n = st.n + 1 else st.n = 0 end
        if st.n >= 3 then return true end
        local past = false
        if giveUp then pcall(function() past = giveUp() and true or false end) end
        if past then st.past = true; return true end
        return false
    end, function(ok)
        local _, job, b = H.shows()
        if st.past and st.n < 3 then ok = false end
        if Q.check(ok, "picture rp_" .. name .. ": " .. what .. " (on screen 3 frames)", H.said(job, b) .. (st.past and "; the run ended first" or "")) then
            local file = "rp_" .. name .. ".png"
            local okS, e = pcall(function() getCore():TakeFullScreenshot(file) end)
            if okS then
                S.shots[#S.shots + 1] = file
                Q.say("PICTURE Zomboid/Screenshots/" .. file .. " | " .. what)
            else
                Q.check(false, "picture " .. file .. " taken", tostring(e))
            end
        end
    end)
end

-- ===================================================================== setup
Q.step(2, function()
    if getGameSpeed() <= 0 then pcall(ZEDQA_SPEED or setGameSpeed, 1) end
    S.home = { x = S.p:getX(), y = S.p:getY(), z = S.p:getZ() }
    S.pairWas = RT.isOpen()
    pcall(function() S.p:StopAllActionQueue() end)
    pcall(function() ISTimedActionQueue.clear(S.p) end)
    pcall(function() S.instWas = S.p:isTimedActionInstantCheat() and true or false end)
    pcall(function() S.p:setTimedActionInstantCheat(false) end)
    local L, R, St = ZeD.Lists, ZeD.Restock, H.loadOpt()
    if not (L and L.create and R and R.start and ZeD.RestockLine and ZeD.ActionBar and ZeD.ActionBar.lineFor and St and St.loadoutsOption and St.restockOption) then
        Q.check(false, "ZeD.Lists, ZeD.Restock, the over-head line and their switches are loaded (ZeD + Loadouts)")
        S.off = true
        return
    end
    Q.say("as found: at " .. math.floor(S.home.x) .. "," .. math.floor(S.home.y) .. "," .. math.floor(S.home.z) .. ", screen "
        .. RT.core:getScreenWidth() .. "x" .. RT.core:getScreenHeight() .. ", windows " .. (S.pairWas and "open" or "shut"))
end)
step(4, function()
    local L, R, St = ZeD.Lists, ZeD.Restock, H.loadOpt()
    local inv = S.p:getInventory()
    for _, ft in ipairs({ "Base.Screwdriver", "Base.Hammer", "Base.Saw", "Base.Scissors", "Base.Twine" }) do
        local have = true
        pcall(function() have = inv:getCountTypeRecurse(ft) > 0 end)
        if not S.type and not have then S.type = ft end
    end
    if not Q.check(S.type ~= nil, "a kind of thing he lacks is found") then S.off = true; return end
    S.spot = H.openSpot()
    if S.spot then
        H.goTo(S.spot.x, S.spot.y, S.spot.z)
        Q.say("open ground for the pictures: " .. S.spot.dx .. "," .. S.spot.dy .. " from where he stood")
    else
        Q.say("NOTE no open ground near him: the pictures are taken where he stands")
    end
    S.crate = H.mkCrate()
    if not Q.check(S.crate ~= nil, "a crate beside him") then S.off = true; return end
    pcall(function() S.item = S.crate.inv:AddItem(S.type) end)
    local s = L.store(S.p)
    local a = R.applied(S.p)
    S.rs = { load = St.loadoutsOption:getValue(), mode = St.restockOption:getValue(), loadout = a.loadout, home = s.home,
        trip = s.trip, nextId = s.nextId, run = R.runs[S.pn] }
    pcall(function() St.loadoutsOption:setValue(2) end)
    pcall(function() St.restockOption:setValue(2) end)   -- (Casual)
    local l = L.create(S.p, "loadout", "zedqa restock")
    S.rs.id = l and l.id
    if l then L.addLine(S.p, l.id, { type = S.type, unit = "n", amount = 1 }) end
    if not Q.check(l ~= nil and S.item ~= nil, "a loadout asks for a " .. S.type .. " the crate holds") then S.off = true; return end
    if not H.shed() then
        Q.skip("rp_restock_step and rp_restock_done", "he carries too much even with his loose things set in the crate")
        S.off = true
        return
    end
    -- (both windows shut: nothing in front of him)
    RT.pairShut()
end)
step(20, function()
    local R = ZeD.Restock
    R.setLoadout(S.p, S.rs.id)
    S.run = R.start(S.p, "restock")
    Q.check(S.run ~= nil, "the restock starts")
    if not S.run then S.off = true end
end)
H.shot("restock_step", "a restock under way: the thought bubble over his head names the thing, where it is and the count", function()
    local ok, job = H.shows()
    local nm = nil
    pcall(function() nm = S.item:getDisplayName() end)
    return ok and job and job.tone ~= "good" and nm ~= nil and job.line ~= nil and string.find(job.line, nm, 1, true) == 1
end, 600, function() return S.run and S.run.done end)
H.shot("restock_done", "the list done: the green check over his head, the thought bubble's line gone", function()
    local check = false
    for _, n in ipairs((ZeD.Bubbles and ZeD.Bubbles._notes and ZeD.Bubbles._notes[S.pn]) or {}) do
        if n.kind == "check" then check = true end
    end
    -- (Hermit, Nov 28 2026: "The check is enough": no action Done bubble under it, ZeD.ActionBar._ends[pn])
    local AB = ZeD.ActionBar
    local layer = AB._layers and AB._layers[S.pn]
    local st = layer and layer._drawSt
    local ended = (AB._ends and AB._ends[S.pn] ~= nil) or (st ~= nil and st.phase == "done")
    return check and not ended and ZeD.RestockLine.line(S.pn) == nil
end, 1500)
waitFor(4, 900, function() return ZeD.ActionBar.lineFor(S.pn) == nil end, function(ok)
    local c = H.where(S.item)
    Q.check(ok and c ~= nil and c:isInCharacterInventory(S.p), "the " .. tostring(S.type) .. " came to him, then the line went")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    local L, R, St = ZeD.Lists, ZeD.Restock, H.loadOpt()
    if S.rs then
        pcall(function() if S.run and not S.run.done then R.stop(S.p, nil) end end)
        pcall(function() R.runs[S.pn] = S.rs.run end)
        pcall(function() R.setLoadout(S.p, S.rs.loadout) end)
        pcall(function() if S.rs.id then L.delete(S.p, S.rs.id) end end)
        pcall(function() local s = L.store(S.p); s.home, s.trip, s.nextId = S.rs.home, S.rs.trip, S.rs.nextId end)
        pcall(function() St.loadoutsOption:setValue(S.rs.load) end)
        pcall(function() St.restockOption:setValue(S.rs.mode) end)
    end
    pcall(function() S.p:StopAllActionQueue() end)
    pcall(function() S.p:setTimedActionInstantCheat(S.instWas) end)
    H.removeItem(S.item)
    if S.crate then H.unshed(); H.removeObj(S.crate.obj) end
    if S.spot then H.goTo(S.home.x, S.home.y, S.home.z) end
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.step(10, function()
    local left = S.crate and H.objLeft(S.crate.obj)
    local held = S.item and S.p:getInventory():containsRecursive(S.item)
    Q.check(not left and not held, "put back: the crate and the " .. tostring(S.type) .. " are taken away", "crate left " .. tostring(left) .. ", thing kept " .. tostring(held))
    local St = H.loadOpt()
    if S.rs and St then
        Q.check(St.loadoutsOption:getValue() == S.rs.load and St.restockOption:getValue() == S.rs.mode, "put back: the Loadouts and Restock switches as found")
    end
    Q.check(RT.isOpen() == (S.pairWas and true or false), "put back: the windows as found")
    local dx, dy = 99, 99
    pcall(function() dx, dy = math.abs(S.p:getX() - S.home.x), math.abs(S.p:getY() - S.home.y) end)
    Q.check(dx < 0.6 and dy < 0.6, "put back: he stands where he stood", math.floor(S.p:getX()) .. "," .. math.floor(S.p:getY()))
    Q.say("pictures: " .. #S.shots .. " in Zomboid/Screenshots: " .. table.concat(S.shots, " "))
end)
Q.start()
