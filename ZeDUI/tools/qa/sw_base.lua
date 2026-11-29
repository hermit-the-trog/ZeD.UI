-- ZeDUI/tools/qa/sw_base.lua  (Nov 28 2026, QA; tag swb): the top-1,000 sweep's ZeD-OFF baseline (top1000/sweep.py).
-- In game with ZeD off (the save's mod list holds a sweep batch's mods and ZeDQAShim in place of ZeD_UI, through
-- zedqa_mods_run.ps1 -NoZeD and sw_base.txt). It does what a player does first and calls nothing of ZeD's: stands a
-- while, opens the game's own inventory pages, a right-click menu on the ground beside him (every mod's context hooks
-- run) and closes it, then stands again. Its one check: the game's Lua error count did not climb. Which mod threw is
-- read from console.txt afterwards (sweep.py parse: each STACK TRACE's "MOD:" frames), and compared with the same
-- batch's run WITH ZeD: an error that shows in both is the mod's own, not ZeD's. grep "ZEDQA swb".
local tag = "swb"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
if ZeD and ZeD_CharacterWindow then
    say("ERR ZeD-UI is loaded: this is the ZeD-off baseline")
    say("VERDICT FAIL 1")
    say("DONE")
    return
end
local S = { t = 0, fails = 0, passes = 0 }
local function check(ok, what, detail)
    if ok then S.passes = S.passes + 1; say("PASS " .. what .. (detail and (" | " .. tostring(detail)) or ""))
    else S.fails = S.fails + 1; say("FAIL " .. what .. (detail and (" | " .. tostring(detail)) or "")) end
    return ok
end
local function errs()
    local n = nil
    pcall(function() n = getLuaDebuggerErrorCount() end)
    return n
end
local function act(what, fn)
    local ok, err = pcall(fn)
    say("NOTE " .. what .. (ok and "" or (" (did not run: " .. tostring(err) .. ")")))
end
local function onTick()
    S.t = S.t + 1
    local p = getSpecificPlayer(0)
    -- (Nov 28 2026: in sw03 a mod held the game paused at the start and OnTick never fired: this runs on
    -- OnTickEvenPaused and puts the speed back to 1 while the game is paused, so the mods' own ticks run too)
    if S.t % 60 == 2 then
        local paused = false
        pcall(function() paused = isGamePaused() end)
        if paused then
            S.unpaused = (S.unpaused or 0) + 1
            pcall(function() local sc = UIManager.getSpeedControls(); if sc then sc:SetCurrentGameSpeed(1) end end)
            if S.unpaused <= 3 then say("NOTE the game was paused at tick " .. S.t .. ": speed put to 1") end
        end
    end
    if S.t == 1 then
        S.e0 = errs()
        local mods = {}
        pcall(function() local a = getActivatedMods(); for i = 0, a:size() - 1 do mods[#mods + 1] = tostring(a:get(i)) end end)
        say("NOTE mods on: " .. #mods .. ": " .. table.concat(mods, " "))
        say("NOTE Lua errors so far " .. tostring(S.e0))
    elseif S.t == 120 then
        act("the game's inventory pages shown", function()
            local inv, loot = getPlayerInventory(0), getPlayerLoot(0)
            if inv then inv:setVisible(true) end
            if loot then loot:setVisible(true) end
        end)
    elseif S.t == 240 then
        act("a right-click menu on the ground beside him", function()
            local sq = p and p:getCurrentSquare()
            local objs = {}
            if sq then for i = 0, sq:getObjects():size() - 1 do objs[#objs + 1] = sq:getObjects():get(i) end end
            S.menu = ISWorldObjectContextMenu.createMenu(0, objs, 400, 400, false)
        end)
    elseif S.t == 360 then
        act("the right-click menu closed", function()
            local m = getPlayerContextMenu(0)
            if m then m:hideAndChildren() end
        end)
    elseif S.t == 420 then
        -- (Nov 29 2026: sw18 ran out of Java memory in WorldMapRenderer while ZeD's Maps tab drew the map: the game's
        -- own world map opened here too, so a map that cannot be drawn with these mods shows with ZeD off as well)
        act("the game's own world map opened", function() ISWorldMap.ShowWorldMap(0) end)
    elseif S.t == 720 then
        act("the game's own world map closed", function()
            if ISWorldMap_instance then ISWorldMap_instance:close() end
        end)
    elseif S.t == 900 then
        local n = errs()
        if n == nil then say("NOTE this game has no Lua error counter")
        else check(n == S.e0, "with ZeD off: no new Lua error while he stood, the inventory showed and a right-click menu came and went", "errors at the start " .. tostring(S.e0) .. ", now " .. tostring(n)) end
        say("NOTE Lua errors at the end " .. tostring(n))
        S.ev.Remove(onTick)
        say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
        say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
        say("DONE")
    end
end
say("start")
S.ev = Events.OnTickEvenPaused or Events.OnTick
S.ev.Add(onTick)
