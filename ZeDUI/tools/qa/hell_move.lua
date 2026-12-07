-- ZeDUI/tools/qa/hell_move.lua  (Dec 7 2026, QA; tag hmv): moving about and moving things in the hellscape (run after
-- hell_s3.lua, in the worst world; hell_kit.lua must be loaded). The director, Dec 7: "Walk, run, drag and drop,
-- select multiple items and move. Try moving 100+ unique items by select and drag."
--   1. a quiet patch 12 to 20 tiles from home, still in the mess: the character there, a fresh crate beside it (east)
--      with 120 or more different light things, one of each (each its own row); the loose things in the character's
--      main inventory put on the ground at home, so the main inventory has room for them
--   2. walk: the game's own walk (ISWalkToTimedAction) to a square about 12 tiles off, both windows open on Loot
--   3. run: back to the patch at running speed, moved by the test in a straight line with the running pose on (the game's
--      walk-to cannot be made to run from a script: run_probe.lua)
--   4. select and drag out: the World window on the crate; a click on the first row, a Shift-click on the last (the
--      list scrolled so each row is on screen, as a player would); every row selected; the last row dragged onto the
--      Character window's list; the game at speed 3 while the transfers run; every thing ends in the main inventory
--   5. select and drag back: in the Character window each of those rows Ctrl-clicked (scrolled into view first), then
--      one dragged onto the World window's list; every thing back in the crate
-- Each part records its frames ("FRAME|move|<part>|..."). A FAIL: the walk or run not arriving, fewer rows selected
-- than shown, things not arriving, a Lua error. Pictures: hell_<size>_move_out.png and hell_<size>_move_back.png
-- while the transfers run. grep "ZEDQA hmv".
local TAG = "hmv"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function late(lines)
    local n0 = 0
    local function f()
        n0 = n0 + 1
        if n0 < 5 then return end
        Events.OnRenderTick.Remove(f)
        for _, l in ipairs(lines) do say(l) end
    end
    Events.OnRenderTick.Add(f)
end
if not HELL then say("FAIL hell_kit.lua is not loaded (or refused this save)"); late({ "VERDICT FAIL 1", "DONE" }); return end
local K = HELL
local R = K.R
local p = K.p()
local pn = 0
local S = { pass = 0, fail = 0, E0 = K.errs(), frames = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok
end
local H = {}
function H.cc() local w = K.CW(); return w and w._mainContent end
function H.wc() local w = K.WW(); return w and w._mainContent end
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
function H.where(it) local c = nil; pcall(function() c = it:getContainer() end); return c end
function H.queueEmpty()
    local q = nil
    pcall(function() q = ISTimedActionQueue.getTimedActionQueue(p) end)
    return not q or not q.queue or #q.queue == 0
end
-- scroll the list so the item's row sits a third of the way down (rt_inventory's reveal)
function H.reveal(c, item)
    local s = c and c._scroll
    local y = c and c._itemRenderYMap and c._itemRenderYMap[item]
    if not (s and y) then return end
    if not (s.visible and s.barSizeRatio and s.barSizeRatio > 0 and s.barSizeRatio < 1) then return end
    local vis = s.height
    local range = vis / s.barSizeRatio - vis
    if range <= 0 then return end
    local logical = y - s.y + math.floor(s.scrollPos * range)
    s:setScrollPos(math.max(0, math.min(1, (logical - math.floor(vis / 3)) / range)))
end
function H.withGlobals(over, fn)
    local was = {}
    for k, v in pairs(over) do was[k] = _G[k]; _G[k] = v end
    local ok, err = pcall(fn)
    for k, v in pairs(was) do _G[k] = v end
    return ok, err
end
function H.clickMods(c, item, ctrl, shift)
    local z = H.zone(c, item)
    if not z then return false end
    c._zedLastClick = nil
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    return H.withGlobals({ isCtrlKeyDown = function() return ctrl end, isShiftKeyDown = function() return shift end }, function()
        c:onMouseDown(x, y)
        c:onMouseUp(x, y)
    end)
end
function H.selCount(c)
    local n = 0
    for _ in pairs(c and c._selectedItems or {}) do n = n + 1 end
    return n
end
-- press on the row, past the drag threshold, released over dst (rt_inventory's dragTo)
function H.dragTo(src, item, dst)
    local z = H.zone(src, item)
    if not z then return false, "the row is not on screen" end
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    src._zedLastClick = nil
    src:onMouseDown(x, y)
    local d = src._drag
    if not (d and d:isPending()) then return false, "the press began no drag" end
    d:checkThreshold(d.startX + 40, d.startY + 40)
    if not d:isActive() then pcall(function() d:cancel() end); return false, "the drag did not start" end
    local had = rawget(dst, "isMouseOver")
    dst.isMouseOver = function() return true end
    local ok, err = pcall(function() src:onMouseUpOutside(x, y) end)
    dst.isMouseOver = had
    return ok, ok and "dropped" or tostring(err)
end
-- the moves are over when every thing is where it should be, or the game's queue has stayed empty for 2 s running (the
-- queue can stand empty a moment between transfers, so one empty look is not the end), or 8 minutes pass
-- the run's pace in tiles a second (the walk-to walks about 2)
H.RUN_TPS = 4.5
-- (t0: when the drag dropped; H.emptySince is this helper's own note)
function H.settled(list, arrived, t0)
    local all = true
    for _, it in ipairs(list) do if not arrived(it) then all = false; break end end
    if all and H.queueEmpty() then H.emptySince = nil; return true end
    if H.queueEmpty() then H.emptySince = H.emptySince or getTimestampMs() else H.emptySince = nil end
    if H.emptySince and getTimestampMs() - H.emptySince > 2000 and getTimestampMs() - t0 > 3000 then H.emptySince = nil; return true end
    return getTimestampMs() - t0 > 480000
end
function H.near(x, y, r)
    for _ = 1, 60 do
        local dx, dy = ZombRand(2 * r + 1) - r, ZombRand(2 * r + 1) - r
        local sq = K.sq(x + dx, y + dy)
        local ok = false
        pcall(function() ok = sq and sq:isOutside() and sq:isFree(false) and sq:getTree() == nil and sq:getVehicleContainer() == nil end)
        if ok and math.max(math.abs(dx), math.abs(dy)) >= r - 3 then return sq end
    end
    return nil
end
function H.patch()
    -- a square with its east and west neighbours free too
    for _ = 1, 80 do
        local sq = K.ringSq(12, 20, true)
        if sq then
            local e, w = K.sq(sq:getX() + 1, sq:getY()), K.sq(sq:getX() - 1, sq:getY())
            local ok = false
            pcall(function() ok = e and w and e:isFree(false) and w:isFree(false) and e:getVehicleContainer() == nil and w:getVehicleContainer() == nil end)
            if ok then return sq end
        end
    end
    return nil
end
-- light things, one of each kind: every item script of 0.1 or less that the game can make, not obsolete
function H.kinds(want)
    local out, seen = {}, {}
    pcall(function()
        local all = getScriptManager():getAllItems()
        for i = 0, all:size() - 1 do
            if #out >= want then break end
            local s = all:get(i)
            local ok, full, wt, obs = pcall(function() return s:getFullName(), s:getActualWeight(), s:getObsolete() end)
            if ok and full and not seen[full] and not obs and wt and wt > 0 and wt <= 0.1
                and not tostring(full):find("Corpse", 1, true) and not tostring(full):find("Debug", 1, true) then
                seen[full] = true
                out[#out + 1] = full
            end
        end
    end)
    return out
end

-- ---------------------------------------------------------------------------- the phases
local P = {}
local W = {}
-- 1. the patch, the crate, the room
P[#P + 1] = function()
    pcall(function() p:setGodMod(true); p:setInvisible(true); p:setZombiesDontAttack(true) end)
    local sq = H.patch()
    if not check(sq ~= nil, "a quiet patch 12 to 20 tiles out, its east and west squares free") then return "stop" end
    W.px, W.py = sq:getX(), sq:getY()
    -- the loose things in the main inventory onto the ground at home (the bags, the worn and the held stay)
    local inv = p:getInventory()
    local home = K.sq(K.hx, K.hy)
    local moved, keep = 0, 0
    local items = inv:getItems()
    for i = items:size() - 1, 0, -1 do
        local it = items:get(i)
        local stay = false
        pcall(function() stay = it:isEquipped() or p:isEquipped(it) or instanceof(it, "InventoryContainer") or it:isWorn() end)
        if stay then keep = keep + 1
        else
            pcall(function() inv:Remove(it); home:AddWorldInventoryItem(it, ZombRand(90) / 100 + 0.05, ZombRand(90) / 100 + 0.05, 0); moved = moved + 1 end)
        end
    end
    say("the main inventory's loose things put on the ground at home: " .. moved .. " (kept " .. keep .. ")")
    K.moveTo(W.px + 0.5, W.py + 0.5)
    return true
end
P[#P + 1] = { frames = 30 }
-- (the hellscape fills his bags far past what he can carry, and an overloaded character cannot run: the bags' things
-- wait in a crate west of the patch while he moves, and go back into the same bags at the end)
P[#P + 1] = function()
    W.hold = K.crate(K.sq(W.px - 1, W.py))
    W.held = {}
    local hinv = W.hold and W.hold:getContainer()
    if not check(hinv ~= nil, "a holding crate west of the patch for the bags' things") then return "stop" end
    local n = 0
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local bag = items:get(i)
        if instanceof(bag, "InventoryContainer") then
            local bi = bag:getInventory()
            local list = bi:getItems()
            for j = list:size() - 1, 0, -1 do
                local it = list:get(j)
                pcall(function() bi:Remove(it); hinv:AddItem(it); W.held[#W.held + 1] = { it = it, bag = bi }; n = n + 1 end)
            end
        end
    end
    say(string.format("the bags' %d things into the holding crate; he carries %.1f of %.1f", n, p:getInventoryWeight(), p:getMaxWeight()))
    return true
end
function H.unhold()
    if not W.held then return 0 end
    local hinv = W.hold and W.hold:getContainer()
    local n = 0
    for _, h in ipairs(W.held) do
        pcall(function() if hinv then hinv:Remove(h.it) end; h.bag:AddItem(h.it); n = n + 1 end)
    end
    W.held = nil
    return n
end
P[#P + 1] = { frames = 60 }
P[#P + 1] = function()
    local e = K.sq(W.px + 1, W.py)
    W.crate = K.crate(e)
    if not check(W.crate ~= nil and W.crate:getContainer() ~= nil, "a fresh crate east of the patch") then return "stop" end
    W.inv = W.crate:getContainer()
    W.items = {}
    for _, full in ipairs(H.kinds(130)) do
        local it = nil
        pcall(function() it = W.inv:AddItem(full) end)
        if it then W.items[#W.items + 1] = it end
    end
    check(#W.items >= 100, "the crate holds 100 or more different things, one of each", #W.items .. " things, crate weight " .. string.format("%.1f", W.inv:getCapacityWeight()))
    say(string.format("the main inventory: %.1f of %.1f; the character carries %.1f of %.1f", p:getInventory():getCapacityWeight(),
        p:getInventory():getMaxWeight(), p:getInventoryWeight(), p:getMaxWeight()))
    K.openPair()
    return true
end
P[#P + 1] = function() return K.onTabs("loot", "loot") end
P[#P + 1] = { frames = 30 }
-- 2. walk, 3. run: the game's own walk to (W.tx, W.ty), set by pick() when the move starts
local function addMove(name, run, pick, what)
    P[#P + 1] = function()
        pick()
        W.t0 = getTimestampMs(); W.err = K.errs(); W.ran = 0
        W.dist = math.sqrt((p:getX() - (W.tx + 0.5)) ^ 2 + (p:getY() - (W.ty + 0.5)) ^ 2)
        W.last = getTimestampMs()
        -- (run_probe.lua, Dec 7: no call makes the game's walk-to run, as setRunning, setSprinting, setPathfindRunning
        -- and the IsRunning variable all leave it at about 2 tiles a second; running comes from the player's own keys.
        -- So the run is the test moving him at RUN_TPS in a straight line with the running pose on, the world going by
        -- at running speed, which is what the windows have to keep up with.)
        if not run then pcall(function() ISTimedActionQueue.add(ISWalkToTimedAction:new(p, K.sq(W.tx, W.ty))) end) end
        say("the " .. name .. ": from " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()) .. " to " .. W.tx .. "," .. W.ty)
        R.reset(); R.on = true
        return true
    end
    P[#P + 1] = function()
        local r = false
        if run then
            local now = getTimestampMs()
            local step = H.RUN_TPS * math.min(0.1, (now - W.last) / 1000)
            W.last = now
            local ex, ey = (W.tx + 0.5) - p:getX(), (W.ty + 0.5) - p:getY()
            local el = math.sqrt(ex * ex + ey * ey)
            if el > 0.05 then
                local k = math.min(1, step / el)
                pcall(function() p:faceLocation(W.tx + 0.5, W.ty + 0.5) end)
                pcall(function() p:setX(p:getX() + ex * k); p:setY(p:getY() + ey * k) end)
            end
            pcall(function() p:setRunning(true) end)
        end
        pcall(function() r = p:isRunning() or p:isSprinting() end)
        if r then W.ran = W.ran + 1 end
        local dx, dy = p:getX() - (W.tx + 0.5), p:getY() - (W.ty + 0.5)
        return math.sqrt(dx * dx + dy * dy) <= 1.6 or getTimestampMs() - W.t0 > 40000
    end
    P[#P + 1] = function()
        R.on = false
        local line = R.line(0, name, K.errs() - W.err)
        if line then say((line:gsub("FRAME|s0|", "FRAME|move|"))) end
        local dx, dy = p:getX() - (W.tx + 0.5), p:getY() - (W.ty + 0.5)
        local d = math.sqrt(dx * dx + dy * dy)
        local secs = (getTimestampMs() - W.t0) / 1000
        local speed = (W.dist - d) / math.max(0.1, secs)
        -- a run must cover ground at least a third faster than the walk did
        local fast = (not run) or (W.walkSpeed ~= nil and speed >= W.walkSpeed * 1.33)
        if not run then W.walkSpeed = speed end
        check(d <= 1.6 and fast, what, string.format("%.1f s, %.1f tiles a second%s, %.1f tiles off at the end, running in %d frames",
            secs, speed, run and string.format(" (the walk: %.1f)", W.walkSpeed or 0) or "", d, W.ran))
        pcall(function() p:setRunning(false) end)
        pcall(function() ISTimedActionQueue.clear(p) end)
        return true
    end
    P[#P + 1] = { frames = 20 }
end
addMove("walk", false, function()
    local sq = H.near(W.px, W.py, 12)
    W.tx, W.ty = sq and sq:getX() or (W.px + 10), sq and sq:getY() or W.py
end, "the character walks through the mess to a spot about 12 tiles off")
addMove("run", true, function() W.tx, W.ty = W.px, W.py end, "the character goes back to the crate at running speed with the running pose (moved by the test: the game's walk-to cannot run from a script)")
P[#P + 1] = function() K.moveTo(W.px + 0.5, W.py + 0.5); return true end
P[#P + 1] = { frames = 30 }
-- 4. the crate on the World window, select every row with a click and a Shift-click, drag onto the Character window
P[#P + 1] = function()
    K.openPair()
    pcall(function() ZeD_WorldWindow.selectContainer(W.inv, 200, pn) end)
    W.t0 = getTimestampMs()
    return true
end
P[#P + 1] = function()
    local wc = H.wc()
    return (wc ~= nil and wc._inventory == W.inv and #(wc._flatItems or {}) >= #W.items) or getTimestampMs() - W.t0 > 8000
end
P[#P + 1] = function()
    local wc = H.wc()
    W.rows = wc and wc._flatItems or {}
    if not check(wc ~= nil and wc._inventory == W.inv, "the World window shows the fresh crate", #W.rows .. " rows") then return "stop" end
    H.reveal(wc, W.rows[1])
    return true
end
P[#P + 1] = { frames = 3 }
P[#P + 1] = function() W.c1 = H.clickMods(H.wc(), W.rows[1], false, false); H.reveal(H.wc(), W.rows[#W.rows]); return true end
P[#P + 1] = { frames = 3 }
P[#P + 1] = function()
    local wc = H.wc()
    local c2 = H.clickMods(wc, W.rows[#W.rows], false, true)
    local n = H.selCount(wc)
    check(W.c1 and c2 and n == #W.rows, "a click on the first row and a Shift-click on the last select every row", n .. " of " .. #W.rows)
    W.nSel = n
    return true
end
P[#P + 1] = { frames = 3 }
P[#P + 1] = function()
    W.t0 = getTimestampMs(); W.err = K.errs()
    local ok, why = H.dragTo(H.wc(), W.rows[#W.rows], H.cc())
    check(ok, "the selection drags from the crate's list and drops on the Character window's list", why)
    if ZEDQA_SPEED then ZEDQA_SPEED(3) end
    R.reset(); R.on = true
    W.shot = false
    return true
end
P[#P + 1] = function()
    if not W.shot and getTimestampMs() - W.t0 > 2500 then W.shot = true; say("shot " .. K.shot("move_out")) end
    return H.settled(W.items, function(it) return H.where(it) == p:getInventory() end, W.t0)
end
P[#P + 1] = function()
    R.on = false
    if ZEDQA_SPEED then ZEDQA_SPEED(1) end
    local line = R.line(0, "drag_out", K.errs() - W.err)
    if line then say((line:gsub("FRAME|s0|", "FRAME|move|"))) end
    local inv, n = p:getInventory(), 0
    for _, it in ipairs(W.items) do if H.where(it) == inv then n = n + 1 end end
    check(n == #W.items, "every thing dragged arrives in the main inventory", string.format("%d of %d in %.1f s (at speed 3)", n, #W.items, (getTimestampMs() - W.t0) / 1000))
    W.out = n
    return true
end
P[#P + 1] = { frames = 30 }
-- 5. back: Ctrl-click each moved row in the Character window, then drag one onto the World window
P[#P + 1] = function()
    local cc = H.cc()
    pcall(function() local w = K.CW(); if w and w._showContainer then w:_showContainer(p:getInventory()) end end)
    for k in pairs(cc._selectedItems or {}) do cc._selectedItems[k] = nil end
    W.i = 0
    W.back = {}
    for _, it in ipairs(W.items) do if H.where(it) == p:getInventory() then W.back[#W.back + 1] = it end end
    W.miss = 0
    return true
end
P[#P + 1] = function()
    -- one row a frame: reveal on one frame, Ctrl-click on the next
    W.i = W.i + 1
    local k = math.floor((W.i + 1) / 2)
    if k > #W.back then return true end
    local cc = H.cc()
    local it = W.back[k]
    if math.fmod(W.i, 2) == 1 then H.reveal(cc, it)
    else if not H.clickMods(cc, it, true, false) then W.miss = W.miss + 1 end end
    return false
end
P[#P + 1] = function()
    local cc = H.cc()
    local n = H.selCount(cc)
    check(n == #W.back, "each moved row Ctrl-clicked in the Character window: all selected", n .. " of " .. #W.back .. " (" .. W.miss .. " rows not on screen at the click)")
    H.reveal(cc, W.back[#W.back])
    return true
end
P[#P + 1] = { frames = 3 }
P[#P + 1] = function()
    W.t0 = getTimestampMs(); W.err = K.errs()
    local ok, why = H.dragTo(H.cc(), W.back[#W.back], H.wc())
    check(ok, "the selection drags from the Character window and drops on the crate's list", why)
    if ZEDQA_SPEED then ZEDQA_SPEED(3) end
    R.reset(); R.on = true
    W.shot = false
    return true
end
P[#P + 1] = function()
    if not W.shot and getTimestampMs() - W.t0 > 2500 then W.shot = true; say("shot " .. K.shot("move_back")) end
    return H.settled(W.back, function(it) return H.where(it) == W.inv end, W.t0)
end
P[#P + 1] = function()
    R.on = false
    if ZEDQA_SPEED then ZEDQA_SPEED(1) end
    local line = R.line(0, "drag_back", K.errs() - W.err)
    if line then say((line:gsub("FRAME|s0|", "FRAME|move|"))) end
    local n = 0
    for _, it in ipairs(W.items) do if H.where(it) == W.inv then n = n + 1 end end
    check(n == #W.back and n > 0, "every thing dragged back is in the crate again", string.format("%d of %d in %.1f s (at speed 3)", n, #W.back, (getTimestampMs() - W.t0) / 1000))
    return true
end
P[#P + 1] = function()
    local e = K.errs() - S.E0
    check(e == 0, "no Lua error while moving", e .. " new")
    say("the bags' things back in their bags: " .. H.unhold())
    K.moveTo(K.hx + 0.5, K.hy + 0.5)
    return true
end

-- ---------------------------------------------------------------------------- the driver
local pi, waitN = 1, nil
local function finish()
    if W.held then say("the bags' things back in their bags: " .. H.unhold()) end
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
    say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
    say("DONE")
end
local function tick()
    R.tick()
    local ph = P[pi]
    if not ph then Events.OnRenderTick.Remove(tick); finish(); return end
    local done
    if type(ph) == "table" then
        waitN = (waitN or ph.frames) - 1
        done = waitN <= 0
        if done then waitN = nil end
    else
        local ok, r = pcall(ph)
        if not ok then
            check(false, "phase " .. pi .. " ran", tostring(r))
            Events.OnRenderTick.Remove(tick)
            if ZEDQA_SPEED then ZEDQA_SPEED(1) end
            finish()
            return
        end
        if r == "stop" then Events.OnRenderTick.Remove(tick); finish(); return end
        done = r
    end
    if done then pi = pi + 1 end
end
say("moves in the " .. tostring(K.STEPS[#K.STEPS].name) .. " world from home " .. K.hx .. "," .. K.hy)
Events.OnRenderTick.Add(tick)
