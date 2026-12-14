-- ZeDUI/tools/qa/collections/look_cards.lua  (Dec 14 2026, Build; tag lok): a few things of EVERY mod on, one at a time: it
-- goes into the inventory, its item card opens and draws, its right-click menu opens and draws. Says which card did not
-- open, what threw on the way and whose it was, and the slowest to open. (QA's smoke opens 40 cards, of the first mods.)
--   py -3 whole_run.py 10 --mem 8 --look look_cards --wait
local EACH, MOST = 4, 900
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local seen, faults, now = {}, 0, "start"
local f0 = ZeD.Safe.fault
ZeD.Safe.fault = function(key, msg)      -- (kept from safe mode while this looks)
    local k = tostring(key) .. " | " .. tostring(msg)
    faults = faults + 1
    if not seen[k] then seen[k] = true; say("FAULT " .. now .. " | " .. k) end
end
local p = getPlayer()
pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
local todo, per, mods = {}, {}, 0
local all = getScriptManager():getAllItems()
for i = 0, all:size() - 1 do
    local it, id, bad = all:get(i), nil, false
    pcall(function() id = it:getModID() end)
    pcall(function() bad = it:getObsolete() or it:isHidden() end)
    if id and id ~= "pz-vanilla" and not bad and (per[id] or 0) < EACH and #todo < MOST then
        if not per[id] then mods = mods + 1 end
        per[id] = (per[id] or 0) + 1
        todo[#todo + 1] = { it:getFullName(), id }
    end
end
say("things " .. #todo .. " of " .. mods .. " mods")
RT.pairOpen()
local function errN() return getLuaDebuggerErrorCount() end
local n, phase, wait, it, opened, none, t0, worst, menus, threw = 1, 0, 30, nil, 0, 0, 0, {}, 0, 0
local e0 = errN()
local function slow(ms, what) worst[#worst + 1] = { ms, what } end
local safe, over
local function tick()
    if over then return end
    if wait > 0 then wait = wait - 1; return end
    local d = todo[n]
    local w = RT.cw()
    local c = w and w._mainContent
    if phase == 0 then
        if not d then
            over = true
            Events.OnTickEvenPaused.Remove(safe)
            ZeD.Safe.fault = f0
            table.sort(worst, function(a, b) return a[1] > b[1] end)
            for i = 1, math.min(12, #worst) do say("SLOW " .. worst[i][1] .. " ms " .. worst[i][2]) end
            check(opened + none == #todo, "each thing opens its card", opened .. " opened, " .. none .. " could not be made, of " .. #todo)
            check(faults == 0, "no faults", faults)
            say("menus " .. menus .. ", other mods' errors on the way " .. (errN() - e0) .. " in " .. threw .. " things")
            say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
            say("DONE")
            return
        end
        now = d[2] .. " " .. d[1]
        it = nil
        pcall(function() it = p:getInventory():AddItem(d[1]) end)
        if not it then none = none + 1; say("NOT MADE " .. now); n = n + 1; wait = 1; return end
        if n % 50 == 1 then say("at " .. n) end
        phase, wait = 1, 2
    elseif phase == 1 then
        d.e = errN()
        t0 = getTimestampMs()
        RT.charTab("loot")
        c._selectedItems = { [it] = true }
        local ok, e = pcall(w._updateDrawer, c)
        if not ok then check(false, "the card of " .. now, e) end
        phase, wait = 2, 0
    elseif phase == 2 then                         -- (one frame on: the card has drawn for the first time)
        local ms = getTimestampMs() - t0
        if ms > 60 then slow(ms, now .. " card") end
        phase, wait = 3, 4
    elseif phase == 3 then
        if w._drawerItem == it then opened = opened + 1
        else
            local at = it:getContainer()
            say("NO CARD " .. now .. " | in " .. tostring(at and at:getType()) .. ", showing " .. tostring(w._drawerItem and w._drawerItem:getFullType()) .. ", picked " .. tostring(c._selectedItems and c._selectedItems[it]))
        end
        t0 = getTimestampMs()
        local ok, e = pcall(ISInventoryPaneContextMenu.createMenu, 0, true, { it }, 400, 400)
        if ok then menus = menus + 1 else say("MENU " .. now .. " | " .. tostring(e)) end
        phase, wait = 4, 0
    elseif phase == 4 then
        local ms = getTimestampMs() - t0
        if ms > 60 then slow(ms, now .. " menu") end
        phase, wait = 5, 3
    else
        pcall(function() getPlayerContextMenu(0):hideAndChildren() end)
        if errN() > d.e then threw = threw + 1; if threw <= 60 then say("ERR " .. now .. " | " .. (errN() - d.e)) end end
        c._selectedItems = {}
        pcall(w._updateDrawer, c)
        pcall(function() local at = it:getContainer(); if at then at:Remove(it) end end)
        n, phase, wait = n + 1, 0, 1
    end
end
safe = function()
    local ok, e = pcall(tick)
    if ok then return end
    check(false, "step " .. tostring(phase) .. " of " .. now, e)
    n, phase, wait = n + 1, 0, 1
    if fails > 40 then over = true; Events.OnTickEvenPaused.Remove(safe); ZeD.Safe.fault = f0; say("VERDICT FAIL"); say("DONE") end
end
Events.OnTickEvenPaused.Add(safe)
