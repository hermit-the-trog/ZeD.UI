-- ZeDUI/tools/qa/v12_spec.lua  (Dec 10 2026, QA; 1.2): the checks some sets get besides v12_smoke.lua (v12_run.ps1 puts it
-- after it). "none" (no other mod): leaving Crafting in the middle of its once-a-second refresh and coming straight back
-- keeps every recipe, and the worst frame while it refreshes. "rows", "storage", "guns", "cards": 500 things on him, the
-- frame rate and the worst frame with the list open, the row marks' longest reading 2 ms or less, and opening it.
-- The rest of wt/v12/ZeDUI/qa/V12_CHECKS.md (drags, pads, riding, a mod's own windows) is by hand or with its own script.
-- grep "ZEDQA vsp".
local Q = RT.make("vsp")
local p = RT.p
local V = ZEDQA_V12 or { set = "none", mods = {} }
local M = { on = false }
local function frame()
    local t = getTimestampMs()
    if M.on and M.last then
        local d = t - M.last
        M.n, M.sum = M.n + 1, M.sum + d
        if d > M.worst then M.worst = d end
        if d > 50 then M.over = M.over + 1 end
    end
    M.last = t
end
Events.OnRenderTick.Add(frame)
local function measure() M.n, M.sum, M.worst, M.over, M.last, M.on = 0, 0, 0, 0, nil, true end
local function told(label)
    M.on = false
    if M.n > 0 then Q.say(string.format("FPS %s: %d, worst %d ms, %d over 50", label, math.floor(M.n * 1000 / math.max(1, M.sum)), M.worst, M.over)) end
end
local function recipes()
    local n = 0
    pcall(function() n = #RT.ww()._craftCache.recipes end)
    return n
end
Q.step(2, function() ZEDQA_FRESH_STOPS = nil; RT.core:setFramerate(1); RT.pairOpen(); RT.charTab("loot"); RT.worldTab("loot") end)

if V.set == "none" then
    Q.step(10, function() RT.worldTab("craft") end)
    Q.waitFor(10, 3000, function() return recipes() > 0 end, function() end)
    Q.waitMs(4000)
    Q.step(1, function()
        Q.first = recipes()
        Q.check(Q.first > 100, "Crafting lists its recipes", Q.first)
        measure()
    end)
    Q.waitMs(6000)
    Q.step(1, function() told("Crafting, six refreshes") end)
    for i = 1, 12 do
        -- (a wait of its own each time, so some leave in the middle of a pass)
        Q.waitMs(900 + i * 37)
        Q.step(1, function() RT.worldTab(i % 2 == 0 and "build" or "loot") end)
        Q.waitMs(i % 3 == 0 and 2500 or 60)
        Q.step(1, function() RT.worldTab("craft") end)
        Q.step(3, function()
            local n = recipes()
            if n ~= Q.first then Q.check(false, "Crafting keeps its list when left and opened again (" .. i .. ")", n .. " of " .. Q.first) end
        end)
        Q.waitMs(1600)
        Q.step(1, function()
            local n = recipes()
            Q.check(n == Q.first, "the list is whole after the refresh (" .. i .. ")", n .. " of " .. Q.first)
        end)
    end
elseif V.set == "rows" or V.set == "storage" or V.set == "guns" or V.set == "cards" then
    local function fill()
        local want = {}
        for _, id in ipairs(V.mods) do want[id] = true end
        local all = getScriptManager():getAllItems()
        local n, i, size = #RT.given, 0, all:size()
        -- the mods' own first, then the game's, every seventh
        while i < size and n < 200 do
            local it = all:get(i)
            local ok = false
            pcall(function() ok = want[it:getModID()] and not it:getObsolete() and not it:isHidden() end)
            if ok and RT.give(it:getFullName()) then n = n + 1 end
            i = i + 1
        end
        i = 0
        while i < size * 7 and n < 500 do
            local it = all:get((i * 7) % size)
            local ok = false
            pcall(function() ok = not it:getObsolete() and not it:isHidden() end)
            if ok and RT.give(it:getFullName()) then n = n + 1 end
            i = i + 1
        end
        return n
    end
    Q.step(5, function()
        pcall(function() p:setUnlimitedCarry(true) end)
        RT.pairShut()
        Q.say("things on him: " .. tostring(fill()))
        if ZeD.RowMarks then ZeD.RowMarks._worst = 0 end
    end)
    Q.waitMs(2500)
    Q.step(1, function() measure(); RT.pairOpen() end)
    Q.waitMs(1500)
    Q.step(1, function() told("500 things, the windows opening"); measure() end)
    Q.waitMs(5000)
    Q.step(1, function()
        told("500 things, the list open")
        local R = ZeD.RowMarks
        if R and R.on() then
            Q.check((R._worst or 0) <= 2, "the row marks' longest reading is 2 ms or less", tostring(R._worst) .. " ms, " .. tostring(R._reads) .. " readings")
        end
        pcall(function() RT.core:TakeFullScreenshot("v12_" .. V.set .. "_500.png") end)
    end)
    Q.waitMs(2000)
end
Q.mark()
Q.step(2, function()
    Events.OnRenderTick.Remove(frame)
    ZEDQA_FRESH_STOPS = true
    RT.worldTab("loot")
end)
Q.start()
