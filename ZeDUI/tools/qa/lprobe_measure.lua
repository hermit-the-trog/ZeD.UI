-- ZeDUI/tools/qa/lprobe_measure.lua  (Dec 7 2026, QA; tag lprobe): Build's list probe for 1.0.25 (on 798b87a08 the
-- standing list still rebuilds about once a second beside a full crate, hui6). The hui scene (the hellscape's steps 1
-- and 2, the crates made tough, ZeD's windows up on Loot), then 10 s standing. Every frame, for each panel in either
-- ZeD window that keeps list models (panel._modelCache, keyed by container), a line whenever an entry's t changes or
-- a new entry appears:
--   REBUILD|window|panel|new=..|cacheN=..|inv=..|type=..|parent=..|pastDue=..|diff=field:old>new,...
-- and a line when a panel's cache table is replaced (past 24 containers), and when an entry goes away. Measuring only.
-- Run: $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1 -Manifest lprobe.txt -Tag lprobe -Out list_probe
-- Ends "ZEDQA lprobe DONE". grep "ZEDQA lprobe".
local tag = "lprobe"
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

-- the fields Build named, compared between frames
local FIELDS = { "t", "due", "gen", "n", "w", "f1", "fl", "sortCol", "sortAsc", "cf", "ef", "ph", "sh", "wo", "isP", "gs", "gg", "sizeAt" }
local function str(v)
    if v == nil then return "nil" end
    local s = tostring(v)
    s = s:gsub("[\r\n|]", " ")
    if #s > 40 then s = s:sub(1, 40) .. "..." end
    return s
end
local function snap(c)
    local s = {}
    for _, f in ipairs(FIELDS) do s[f] = rawget(c, f) end
    return s
end
-- a container told apart: its type, what holds it, and its Java object
local function invInfo(inv)
    if type(inv) == "table" then return "shared-empty", "-", "-" end
    local ty, par = "?", "nil"
    pcall(function() ty = tostring(inv:getType()) end)
    pcall(function()
        local o = inv:getParent()
        if o then par = tostring(o:getClass():getSimpleName()) end
    end)
    pcall(function()
        local it = inv:getContainingItem()
        if it then par = par .. "+item:" .. tostring(it:getFullType()) end
    end)
    pcall(function()
        local g = inv:getSourceGrid()
        if g then par = par .. "@" .. g:getX() .. "," .. g:getY() end
    end)
    return ty, par, str(inv)
end

-- the panels that keep list models, found by walking each window's children
local function holders(win, out, seen)
    if type(win) ~= "table" or seen[win] then return end
    seen[win] = true
    if rawget(win, "_modelCache") ~= nil or rawget(win, "_modelCacheN") ~= nil then out[#out + 1] = win end
    local ch = rawget(win, "children")
    if type(ch) == "table" then for _, c in pairs(ch) do holders(c, out, seen) end end
end

local PR = { on = false, t0 = 0, lines = 0, cap = 600, prev = {}, tables = {}, counts = {}, frames = 0 }
local function line(s)
    PR.lines = PR.lines + 1
    if PR.lines <= PR.cap then say(s) elseif PR.lines == PR.cap + 1 then say("NOTE past " .. PR.cap .. " lines: the rest only counted") end
end
local function probeFrame()
    if not PR.on then return end
    PR.frames = PR.frames + 1
    local ms = now() - PR.t0
    for _, wk in ipairs({ { "char", K.CW() }, { "world", K.WW() } }) do
        local list = {}
        holders(wk[2], list, {})
        for _, pnl in ipairs(list) do
            local label = tostring(rawget(pnl, "_zedLabel") or "unnamed")
            local id = wk[1] .. "/" .. label
            local cache = rawget(pnl, "_modelCache")
            local cN = rawget(pnl, "_modelCacheN")
            if PR.tables[pnl] ~= nil and PR.tables[pnl] ~= cache then
                line("CACHE|ms=" .. ms .. "|" .. id .. "|the cache table was replaced|cacheN=" .. str(cN))
            end
            PR.tables[pnl] = cache
            local prev = PR.prev[pnl] or {}
            local cur = {}
            if type(cache) == "table" then
                for key, c in pairs(cache) do
                    if type(c) == "table" then
                        local s = snap(c)
                        cur[key] = s
                        local o = prev[key]
                        if o == nil or o.t ~= s.t then
                            local diff = {}
                            if o then
                                for _, f in ipairs(FIELDS) do
                                    if f ~= "t" and f ~= "due" and f ~= "sizeAt" and o[f] ~= s[f] then diff[#diff + 1] = f .. ":" .. str(o[f]) .. ">" .. str(s[f]) end
                                end
                            end
                            local ty, par, obj = invInfo(key)
                            local pastDue = "-"
                            if o and o.due and s.t then pastDue = tostring(s.t >= o.due) .. "(" .. tostring(s.t - o.due) .. "ms)" end
                            PR.counts[id] = (PR.counts[id] or 0) + 1
                            line("REBUILD|ms=" .. ms .. "|" .. id .. "|new=" .. tostring(o == nil) .. "|cacheN=" .. str(cN)
                                .. "|type=" .. ty .. "|parent=" .. par .. "|inv=" .. obj .. "|pastDue=" .. pastDue
                                .. "|diff=" .. (#diff > 0 and table.concat(diff, ",") or "none"))
                        end
                    end
                end
            end
            for key, _ in pairs(prev) do
                if cur[key] == nil then
                    local ty, par, obj = invInfo(key)
                    line("GONE|ms=" .. ms .. "|" .. id .. "|type=" .. ty .. "|parent=" .. par .. "|inv=" .. obj)
                end
            end
            PR.prev[pnl] = cur
        end
    end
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
    for _, wk in ipairs({ { "char", K.CW() }, { "world", K.WW() } }) do
        local list = {}
        holders(wk[2], list, {})
        local names = {}
        for _, pnl in ipairs(list) do names[#names + 1] = tostring(rawget(pnl, "_zedLabel") or "unnamed") end
        say("NOTE " .. wk[1] .. " window: " .. #list .. " panels keep list models (" .. table.concat(names, ", ") .. ")")
    end
    PR.on = true; PR.t0 = now()
    return true
end)
-- (the first frame logs every entry as new: that is the baseline)
ph(function() return now() - PR.t0 >= 10000 end)
ph(function()
    PR.on = false
    local parts = {}
    for id, n in pairs(PR.counts) do parts[#parts + 1] = id .. "=" .. n end
    say("SUMMARY|frames=" .. PR.frames .. "|lines=" .. PR.lines .. "|rebuild lines by panel (the first frame's baseline included): " .. table.concat(parts, ", "))
    say("shot " .. K.shot("lprobe_stand"))
    local e = K.errs() - E0
    check(e == 0, "no Lua error while probing", e .. " new")
    say("RESULT " .. (fails == 0 and "PASS" or ("FAIL " .. fails)))
    pcall(function() local w = getFileWriter(REQ, true, false); w:write("1|end\n"); w:close() end)
    return true
end)

local pi, waitN = 1, nil
local function tick()
    probeFrame()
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
