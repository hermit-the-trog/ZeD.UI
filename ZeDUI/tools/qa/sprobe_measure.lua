-- ZeDUI/tools/qa/sprobe_measure.lua  (Dec 7 2026, QA; tag sprobe): Build's SUB probe for 1.0.25. The list probe
-- (lprobe) showed the list models rebuild only on their 3 s beat, yet hui6's heavy renderItemList frame comes every
-- 1 s standing. The hui scene (the hellscape's steps 1 and 2, the crates made tough, ZeD's windows up on Loot), then
-- 10 s standing with these timed through their tables (each timing includes what it calls):
--   ZeD.InventoryRenderer.renderItemList (the total), ZeD.ContainerControls.layout and .draw, ZeD.ReadMarks.compute,
--   ZeD.ItemMeter.ofStackNow, ZeD.InvTip.queued, ZeD.GridLayout.attach, ZeD.ContainerGates.seen,
--   ZeD.Atoms.truncateText
-- Lines:
--   HEAVY|t=..|frame=..ms|list=..ms|piece=ms/calls,...   every frame whose renderItemList total is over 8 ms
--   CC|t=..|char or world|frame=..                       each time a content panel's _cc.frame changes (a button-row build)
--   RATE|piece|ms/s=..|calls/s=..|ms/call=..             over the 10 s
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest sprobe.txt -Tag sprobe -Out sub_probe
-- Ends "ZEDQA sprobe DONE". grep "ZEDQA sprobe".
local tag = "sprobe"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
if not HELL then
    say("FAIL hell_kit.lua is not loaded (or refused this save)")
    local n0 = 0
    local function late() n0 = n0 + 1; if n0 < 5 then return end; Events.OnRenderTick.Remove(late); say("VERDICT FAIL 1"); say("DONE") end
    Events.OnRenderTick.Add(late)
    return
end
local K = HELL
local p = K.p()
local now = getTimestampMs
local REQ = "zedqa_wt_req.txt"
pcall(function() local w = getFileWriter(REQ, true, false); w:write("0|none\n"); w:close() end)
local fails = 0
local function check(ok, what, detail)
    if not ok then fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil) and (" | " .. tostring(detail)) or ""))
    return ok
end

-- ------------------------------------------------------------------ the timing
local LIST = "renderItemList"
local A = { on = false, t0 = 0, last = 0, cur = {}, tot = {}, frames = 0, heavy = 0, lines = 0 }
local active = {}
local undo = {}
local function timed(name, orig)
    return function(...)
        if not A.on or active[name] then return orig(...) end
        active[name] = true
        local t = now()
        local r1, r2, r3, r4, r5 = orig(...)
        local d = now() - t
        active[name] = nil
        local c = A.cur[name]
        if not c then c = { 0, 0 }; A.cur[name] = c end
        c[1] = c[1] + d; c[2] = c[2] + 1
        return r1, r2, r3, r4, r5
    end
end
local ORDER = {}
local function wrapField(tbl, key, name)
    if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then say("NOTE no " .. name .. " to time"); return end
    local orig = rawget(tbl, key)
    undo[#undo + 1] = function() rawset(tbl, key, orig) end
    rawset(tbl, key, timed(name, tbl[key]))
    ORDER[#ORDER + 1] = name
end
local function wrapAll()
    wrapField(ZeD.InventoryRenderer, "renderItemList", LIST)
    wrapField(ZeD.ContainerControls, "layout", "CC.layout")
    wrapField(ZeD.ContainerControls, "draw", "CC.draw")
    wrapField(ZeD.ReadMarks, "compute", "ReadMarks.compute")
    wrapField(ZeD.ItemMeter, "ofStackNow", "ItemMeter.ofStackNow")
    wrapField(ZeD.InvTip, "queued", "InvTip.queued")
    wrapField(ZeD.GridLayout, "attach", "GridLayout.attach")
    wrapField(ZeD.ContainerGates, "seen", "ContainerGates.seen")
    wrapField(ZeD.Atoms, "truncateText", "Atoms.truncateText")
end

-- the two content panels, by their own names
local function findLabel(o, label, seen)
    if type(o) ~= "table" or seen[o] then return nil end
    seen[o] = true
    if rawget(o, "_zedLabel") == label then return o end
    local ch = rawget(o, "children")
    if type(ch) == "table" then
        for _, c in pairs(ch) do
            local f = findLabel(c, label, seen)
            if f then return f end
        end
    end
    return nil
end
local CON = {}
local ccWas = {}

local function frameEnd()
    local t = now()
    if A.on and A.last > 0 then
        local d = t - A.last
        A.frames = A.frames + 1
        for k, v in pairs(A.cur) do
            local s = A.tot[k]
            if not s then s = { 0, 0 }; A.tot[k] = s end
            s[1] = s[1] + v[1]; s[2] = s[2] + v[2]
        end
        local L = A.cur[LIST]
        if L and L[1] > 8 then
            A.heavy = A.heavy + 1
            local parts = {}
            for _, name in ipairs(ORDER) do
                if name ~= LIST then
                    local c = A.cur[name]
                    parts[#parts + 1] = name .. "=" .. (c and (c[1] .. "ms/" .. c[2]) or "0")
                end
            end
            A.lines = A.lines + 1
            if A.lines <= 200 then say("HEAVY|t=" .. (t - A.t0) .. "|frame=" .. d .. "ms|list=" .. L[1] .. "ms/" .. L[2] .. "|" .. table.concat(parts, ",")) end
        end
        for _, wk in ipairs({ "char", "world" }) do
            local c = CON[wk]
            local cc = c and rawget(c, "_cc")
            local fr = cc and rawget(cc, "frame")
            if fr ~= nil and fr ~= ccWas[wk] then
                A.lines = A.lines + 1
                if A.lines <= 200 then say("CC|t=" .. (t - A.t0) .. "|" .. wk .. "|frame=" .. tostring(fr)) end
            end
            ccWas[wk] = fr
        end
    end
    A.last = t
    A.cur = {}
end

-- ------------------------------------------------------------------ the phases (OnRenderTick)
local P = {}
local function ph(fn) P[#P + 1] = fn end
local function wait(n) P[#P + 1] = { frames = n } end
local E0 = K.errs()
local st0 = now()
pcall(function() p:setGodMod(true) end)
pcall(function() p:setInvisible(true) end)
pcall(function() p:setInvincible(true) end)
pcall(function() p:setZombiesDontAttack(true) end)
if ZEDQA_HOME then ZEDQA_HOME(tag) end
K.hx, K.hy = math.floor(p:getX()), math.floor(p:getY())
for step = 1, 2 do
    local jobs, ji = nil, 1
    ph(function()
        jobs = jobs or K.jobs(K.STEPS[step])
        local j = jobs[ji]
        if not j then say("staged step " .. step .. " (" .. K.STEPS[step].name .. ") at " .. math.floor((now() - st0) / 100) / 10 .. " s, live zombies " .. K.live()); return true end
        local n = math.min(j.per, j.left)
        local used = j.fn(n)
        j.left = j.left - used
        if j.left <= 0 then ji = ji + 1 end
        return false
    end)
end
ph(function()
    local n = 0
    for _, i in ipairs(K.CRATE_AT) do
        local o = K.crateOn(K.reach(i))
        if o then pcall(function() o:setMaxHealth(1000000); o:setHealth(1000000) end); n = n + 1 end
    end
    say("NOTE " .. n .. " crates made tough")
    return true
end)
wait(120)
-- ZeD's windows up on Loot, as hui's stand scene, and 2 s to settle
ph(function()
    pcall(function() getPlayerInventory(0):setVisible(false) end)
    pcall(function() getPlayerLoot(0):setVisible(false) end)
    K.openPair()
    return K.onTabs("loot", "loot")
end)
wait(120)
ph(function()
    CON.char = findLabel(K.CW(), "char content", {})
    CON.world = findLabel(K.WW(), "world content", {})
    say("NOTE content panels found: char " .. tostring(CON.char ~= nil) .. ", world " .. tostring(CON.world ~= nil))
    local rm = "?"
    pcall(function() rm = tostring(ZeD.Settings.readMarksOn()) end)
    local rmOn = "?"
    pcall(function() rmOn = tostring(ZeD.ReadMarks.on()) end)
    say("NOTE read marks: the setting " .. rm .. ", ZeD.ReadMarks.on() " .. rmOn)
    pcall(function() say("NOTE ContainerControls: REFRESH_MS " .. tostring(ZeD.ContainerControls.REFRESH_MS) .. ", EVENT_MS " .. tostring(ZeD.ContainerControls.EVENT_MS)) end)
    wrapAll()
    A.on = true; A.t0 = now(); A.last = 0
    return true
end)
ph(function() return now() - A.t0 >= 10000 end)
ph(function()
    A.on = false
    local secs = (now() - A.t0) / 1000
    say("SUMMARY|secs=" .. string.format("%.1f", secs) .. "|frames=" .. A.frames .. "|heavy list frames (over 8 ms)=" .. A.heavy)
    for _, name in ipairs(ORDER) do
        local s = A.tot[name] or { 0, 0 }
        say(string.format("RATE|%s|ms/s=%.2f|calls/s=%.1f|ms/call=%.3f", name, s[1] / secs, s[2] / secs, s[2] > 0 and s[1] / s[2] or 0))
    end
    for i = #undo, 1, -1 do pcall(undo[i]) end
    local e = K.errs() - E0
    check(e == 0, "no Lua error while probing", e .. " new")
    say("RESULT " .. (fails == 0 and "PASS" or ("FAIL " .. fails)))
    pcall(function() local w = getFileWriter(REQ, true, false); w:write("1|end\n"); w:close() end)
    return true
end)

local pi, waitN = 1, nil
local function tick()
    frameEnd()
    local f = P[pi]
    if not f then Events.OnRenderTick.Remove(tick); say("DONE"); return end
    if type(f) == "table" then
        waitN = (waitN or f.frames) - 1
        if waitN <= 0 then waitN = nil; pi = pi + 1 end
        return
    end
    local ok, done = pcall(f)
    if not ok then say("FAIL phase " .. pi .. ": " .. tostring(done)); done = true; fails = fails + 1 end
    if done then pi = pi + 1 end
end
say("probe starts; screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight())
Events.OnRenderTick.Add(tick)
