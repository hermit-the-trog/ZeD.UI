-- ZeDUI/tools/qa/p311_craft.lua  (Dec 10 2026, QA; Hermit: "Yes, run it"): punch 311, Crafting's speed, and 312's Crafting part.
-- After zedqa_prelude.lua, rt_kit.lua and p311_old.lua, on a throwaway save with many mods' recipes. The frame cap off.
--   first     the first opening of Crafting: when the list first has a row, when the pass ends, any frame with no row
--   speed     legs of 12 s with a full floor: shut / Crafting in Hand mode still and with items changing / at a bench /
--             Building; each on the shipped scan, then on the scan before 311 (p311_old.lua). Frame times by real frame.
--   agree     every row against a fresh logic of the game's own (the one its crafting window asks), Hand mode, beside a
--             table and at the bench
--   follow    knife and stick given and taken: how long the Make Stake row takes to follow
--   press     Show: Ready, Craft pressed and cancelled, then left to finish: the list never empties of the others
-- grep "ZEDQA p311".
local Q = RT.make("p311")
Q.maxMs = 1500000
local p, pn = RT.p, RT.pn
local CC = ZeD.CraftingCore
local new = CC.logicScan
local S = { built = {} }
pcall(function() p:setGodMod(true) end)
pcall(function() p:setInvisible(true) end)
local perf = getPerformance()

-- ------------------------------------------------------------- the frame meter (one per real frame, not the UI's 60)
local M = { on = false }
Events.OnRenderTick.Add(function()
    local t = getTimestampMs()
    if M.on and M.last then
        local d = t - M.last
        M.n = M.n + 1
        if d > M.worst then M.worst = d end
        local b = d > 2000 and 2000 or d
        M.h[b] = (M.h[b] or 0) + 1
        if d > 33 then M.slow[#M.slow + 1] = d end
    end
    M.last = t
end)
local function start() M.h, M.n, M.worst, M.slow, M.t0, M.last, M.on = {}, 0, 0, {}, getTimestampMs(), nil, true end
local function stop(name)
    M.on = false
    local ms = getTimestampMs() - M.t0
    local function pct(f)
        local want, seen = M.n * f, 0
        for b = 0, 2000 do seen = seen + (M.h[b] or 0); if seen >= want then return b end end
        return 2000
    end
    local o100 = 0
    for _, d in ipairs(M.slow) do if d > 100 then o100 = o100 + 1 end end
    table.sort(M.slow, function(a, b) return a > b end)
    local top = {}
    for i = 1, math.min(6, #M.slow) do top[i] = tostring(M.slow[i]) end
    Q.say(string.format("LEG %s: fps=%d frames=%d median=%dms p99=%dms worst=%dms over33=%d over100=%d slowest=%s",
        name, math.floor(M.n * 1000 / ms + 0.5), M.n, pct(0.5), pct(0.99), M.worst, #M.slow, o100, table.concat(top, ",")))
    return M.worst, o100
end

-- ------------------------------------------------------------- helpers
local function st() local w = RT.ww(); return w and w._craftState end
local function rows(pre) local w = RT.ww(); local c = w and w["_" .. (pre or "craft") .. "Cache"]; return c and c.recipes or nil end
local function wipe()   -- a scan from nothing, as a new window's
    local w = RT.ww()
    if not w then return end
    for _, pre in ipairs({ "craft", "build" }) do
        for _, k in ipairs({ "Logic", "LogicAt", "LogicNext", "LogicSeen", "LogicData", "LogicSig", "LogicBad", "LogicGap",
            "LogicChanged", "LogicShown", "LogicFullAt", "LogicSq", "LogicConts", "LogicSurface", "LogicList" }) do w["_" .. pre .. k] = nil end
        for _, rd in ipairs(rows(pre) or {}) do rd.fromLogic = nil end
    end
end
local function passDone(pre)
    local w = RT.ww()
    return w ~= nil and w["_" .. pre .. "LogicAt"] ~= nil and w["_" .. pre .. "LogicNext"] == nil
end
local churn = { on = false, t = 0 }
Events.OnTick.Add(function()
    if not churn.on then return end
    local t = getTimestampMs()
    if t - churn.t < 1500 then return end
    churn.t = t
    if churn.it then pcall(function() p:getInventory():Remove(churn.it) end); churn.it = nil
    else churn.it = p:getInventory():AddItem("Base.Plank") end
end)
local function use(old) wipe(); CC.logicScan = old and ZEDQA_oldLogicScan or new end

-- ------------------------------------------------------------- the place: a full floor
Q.step(5, function()
    RT.core:setFramerate(1)   -- (options.ini's uncappedFPS is not read back by the game: the menu's own call)
    Q.say("uncapped " .. tostring(perf:isFramerateUncapped()) .. ", screen " .. RT.core:getScreenWidth() .. "x" .. RT.core:getScreenHeight())
    if ZEDQA_P311_HOME then local h = ZEDQA_P311_HOME; p:setX(h[1]); p:setY(h[2]); p:setLastX(h[1]); p:setLastY(h[2]); return end
    ZEDQA_P311_HOME = { p:getX(), p:getY() }
    -- a knife and a stick carried for later; the floor: several hundred everyday things round him
    local want = { Food = true, Cooking = true, Tool = true, Material = true, Household = true, FirstAid = true, Electronics = true,
        CookingWeapon = true, ToolWeapon = true, Sewing = true, Junk = true, Ammo = true, Fishing = true, Gardening = true }
    local all = getScriptManager():getAllItems()
    local pick = {}
    for i = 0, all:size() - 1 do
        local s = all:get(i)
        local ok, cat, hid = pcall(function() return s:getDisplayCategory(), s:isHidden() end)
        if ok and cat and want[cat] and not hid then pick[#pick + 1] = s:getFullName() end
    end
    local made, at = 0, 0
    local x0, y0, z0 = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    local step = math.max(1, math.floor(#pick / 450))
    for i = 1, #pick, step do
        at = at + 1
        local sq = getCell():getGridSquare(x0 - 1 + at % 3, y0 - 1 + math.floor(at / 3) % 3, z0)
        local ok, it = pcall(function() return sq:AddWorldInventoryItem(pick[i], (at % 9) / 10 + 0.05, (math.floor(at / 9) % 9) / 10 + 0.05, 0) end)
        if ok and it then made = made + 1 end
    end
    Q.say("the floor: " .. made .. " things of " .. #pick .. " kinds to choose from; " .. tostring(CC.craftContainers(p):size()) .. " containers in reach")
end)
Q.waitMs(3000)

-- ------------------------------------------------------------- the first opening
Q.step(2, function()
    RT.pairOpen()
    if RT.worldTab("loot") then end
end)
Q.waitMs(1500)
Q.step(2, function()
    S.f = { t0 = getTimestampMs(), n = 0, empty = 0, max = 0 }
    start()
    S.obs = function()
        local w, s = RT.ww(), st()
        local f = S.f
        local c = s and s.filteredCache
        if not c then return end
        f.n = f.n + 1
        local ms = getTimestampMs() - f.t0
        if #c == 0 then f.empty = f.empty + 1; f.lastEmpty = ms
        elseif not f.first then f.first = ms end
        if #c ~= f.was then f.was = #c; f.log = (f.log or "") .. ms .. "ms:" .. #c .. " "; f.full = ms end
        if passDone("craft") and not f.pass then f.pass = ms end
    end
    Events.OnPreUIDraw.Add(S.obs)
    Q.check(RT.worldTab("craft"), "Crafting opens")
end)
Q.waitMs(9000)
Q.step(2, function()
    Events.OnPreUIDraw.Remove(S.obs)
    stop("first opening, 9 s")
    local r = rows() or {}
    local f = S.f
    Q.say(string.format("FIRST rows=%d show=%s: first row at %s ms, pass done at %s ms, list last changed at %s ms, frames with no row %d (last at %s ms)",
        #r, tostring(CC.showMode(st(), nil)), tostring(f.first), tostring(f.pass), tostring(f.full), f.empty, tostring(f.lastEmpty)))
    Q.say("FIRST list sizes " .. tostring(f.log))
end)

-- ------------------------------------------------------------- speed
local function leg(name, old, ch, tab, ms)
    Q.step(2, function() churn.on = false; if tab then RT.pairOpen(); RT.worldTab(tab) else RT.pairShut() end; use(old) end)
    Q.waitMs(1500)
    Q.step(1, function() churn.on = ch; start() end)
    Q.waitMs(ms or 12000)
    Q.step(1, function() S[name] = { stop(name) }; churn.on = false end)
end
leg("windows shut", false, false, nil)
leg("Loot open", false, false, "loot")
leg("Crafting hand still, 311", false, false, "craft")
leg("Crafting hand still, before", true, false, "craft")
leg("Crafting hand items changing, 311", false, true, "craft")
leg("Crafting hand items changing, before", true, true, "craft")
leg("Building items changing, 311", false, true, "build")
leg("Building items changing, before", true, true, "build")

-- ------------------------------------------------------------- at a bench
Q.step(5, function()
    use(false)
    RT.worldTab("craft")
    local names = { "Base.ES_Metalworkbench", "Base.Metalworkbench", "Base.Forge", "Base.ES_Forge_I", "Base.Pottery_Bench", "Base.ES_Pottery_Bench", "Base.Kiln_Small" }
    local infos = SpriteConfigManager.GetObjectInfoList()
    local byName = {}
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent then byName[tostring(parent:getScriptObjectFullType())] = info end
    end
    local px, py, pz = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for _, nm in ipairs(names) do
        local info = byName[nm]
        if info and not S.bench then
            for _, o in ipairs({ { 2, 0 }, { 0, 2 }, { -2, 0 }, { 0, -2 }, { 3, 1 }, { 1, 3 } }) do
                if not S.bench then
                    p:setBuildCheat(true)
                    pcall(function()
                        local b = ISBuildIsoEntity:new(p, info, 1, ISInventoryPaneContextMenu.getContainers(p))
                        b.buildCheat = true; b.player = pn
                        local sq = getCell():getGridSquare(px + o[1], py + o[2], pz)
                        b.sq = sq
                        if b:isValid(sq) then b:create(px + o[1], py + o[2], pz, false, nil) end
                        local ob = sq:getObjects()
                        for i = 0, ob:size() - 1 do
                            local x = ob:get(i)
                            local m = x
                            pcall(function() m = x:getMasterObject() or x end)
                            local ok, k = pcall(ZeD.Stations.classify, m, true)
                            if ok and k == "bench" then S.bench = m; S.benchName = nm end
                        end
                    end)
                    p:setBuildCheat(false)
                end
            end
        end
    end
    Q.check(S.bench ~= nil, "a bench built beside him", tostring(S.benchName))
    if S.bench then pcall(ZeD.Stations.open, p, S.bench) end
end)
Q.waitMs(2500)
Q.step(2, function()
    local c = ZeD.Stations.current(p)
    Q.check(c ~= nil and c.obj == S.bench, "the bench is bound in Crafting", c and c.name)
    Q.say("the bench lists " .. #(rows() or {}) .. " recipes")
end)
leg("Crafting bench, 311", false, false, "craft")
leg("Crafting bench, before", true, false, "craft")
leg("Crafting bench items changing, 311", false, true, "craft")
leg("Crafting bench items changing, before", true, true, "craft")

-- ------------------------------------------------------------- the answers against the game's own
local function agree(label, mk, surf)
    local r = rows() or {}
    local logic = mk()
    if surf then logic:setIsoObject(surf) end
    logic:setContainers(CC.craftContainers(p))
    local list = ArrayList.new()
    for _, rd in ipairs(r) do if rd.entry.recipe then list:add(rd.entry.recipe) end end
    local t = getTimestampMs()
    logic:setRecipes(list)
    local took = getTimestampMs() - t
    local n, bad, asked, cnt = 0, {}, 0, {}
    for _, rd in ipairs(r) do
        local rec = rd.entry.recipe
        if rec and rd.status ~= "station" then
            local ok, info = pcall(logic.getCachedRecipeInfo, logic, rec)
            if ok and info then
                n = n + 1
                local want = (not info:isValid()) and "locked" or (info:isCanPerform() and "craftable" or "missing")
                if rd.learned == false or rd.hasSkill == false then want = "locked" end
                cnt[want] = (cnt[want] or 0) + 1
                if rd.fromLogic then asked = asked + 1 end
                if want ~= rd.status then bad[#bad + 1] = rd.entry.name .. " shows " .. tostring(rd.status) .. ", the game " .. want end
            end
        end
    end
    Q.check(n > 0 and #bad == 0, "answers agree with the game's (" .. label .. ")", n .. " compared, " .. asked .. " asked; ready "
        .. (cnt.craftable or 0) .. ", missing " .. (cnt.missing or 0) .. ", locked " .. (cnt.locked or 0) .. "; differ " .. #bad
        .. "; the game's whole list took " .. took .. " ms in one go")
    for i = 1, math.min(8, #bad) do Q.say("  differ: " .. bad[i]) end
end
Q.step(2, function() use(false) end)
Q.waitFor(20, 2400, function() return passDone("craft") end, function(ok)
    Q.check(ok, "the pass at the bench ends")
    local c = ZeD.Stations.current(p)
    if c and c.obj then agree("at the bench", function() return HandcraftLogic.new(p, c.comp, c.obj) end) end
    pcall(ZeD.Stations.unbind, p)
end)
Q.waitMs(1500)
Q.step(2, function() use(false) end)
Q.waitFor(20, 3600, function() return passDone("craft") end, function(ok)
    Q.check(ok, "the pass by hand ends")
    local surf = CC.findHandSurface(p)
    Q.say("a table in reach: " .. tostring(surf ~= nil))
    agree("by hand" .. (surf and ", beside a table" or ""), function() return HandcraftLogic.new(p, nil, nil) end, surf)
    local sk, ln = 0, 0
    for _, rd in ipairs(rows() or {}) do
        if rd.hasSkill == false and rd.status == "locked" then sk = sk + 1 end
        if rd.learned == false and rd.status == "locked" then ln = ln + 1 end
        if (rd.hasSkill == false or rd.learned == false) and rd.status ~= "locked" then S.leak = rd.entry.name end
    end
    Q.check(sk > 0 and ln > 0 and not S.leak, "short of skill and not learned stay locked", sk .. " short of skill, " .. ln .. " not learned" .. (S.leak and (", " .. S.leak .. " not") or ""))
end)

-- ------------------------------------------------------------- the rows follow what he carries
local function row(name) for _, rd in ipairs(rows() or {}) do if rd.entry.name == name or rd.entry.name == "Base." .. name then return rd end end end
Q.step(2, function()
    -- (the floor's own sticks and knives would answer for him: far off the floor, 30 squares along)
    local x, y, z = p:getX() + 30, p:getY(), p:getZ()
    p:setX(x); p:setY(y); p:setLastX(x); p:setLastY(y)
end)
Q.waitMs(4000)
Q.step(2, function()
    local r = row("MakeStake")
    Q.check(r ~= nil, "Make Stake is in the list")
    Q.say("Make Stake with nothing: " .. tostring(r and r.status))
    S.k = RT.give("Base.HuntingKnife"); S.s = RT.give("Base.TreeBranch2")
    S.t = getTimestampMs()
end)
Q.waitFor(1, 1200, function() local r = row("MakeStake"); return r ~= nil and r.status == "craftable" end, function(ok)
    Q.check(ok and getTimestampMs() - S.t < 3000, "a stick and a knife picked up: Make Stake reads ready", (getTimestampMs() - S.t) .. " ms")
end)
Q.step(60, function() p:getInventory():Remove(S.s); S.t = getTimestampMs() end)
Q.waitFor(1, 1200, function() local r = row("MakeStake"); return r ~= nil and r.status == "missing" end, function(ok)
    Q.check(ok and getTimestampMs() - S.t < 3000, "the stick dropped: Make Stake reads missing", (getTimestampMs() - S.t) .. " ms")
end)

-- ------------------------------------------------------------- Craft pressed with Show: Ready
Q.step(10, function()
    RT.give("Base.TreeBranch2"); RT.give("Base.TreeBranch2"); RT.give("Base.Sheet"); RT.give("Base.Plank"); RT.give("Base.Saw")
    local s = st()
    S.show0 = s.show
    CC.setShow(s, "ready")
end)
Q.waitMs(4500)
Q.step(2, function()
    local s = st()
    S.ready0 = #(s.filteredCache or {})
    CC.openCraft(s, row("MakeStake") and row("MakeStake").entry.name)
end)
Q.waitMs(1500)
local function watch(label)
    S.min, S.tk = 9999, 0
    S.w2 = function() local n = #((st() or {}).filteredCache or {}); S.tk = S.tk + 1; if n < S.min then S.min = n end end
    Events.OnPreUIDraw.Add(S.w2)
end
local function count(ft) return p:getInventory():getItemCountRecurse(ft) end
Q.step(2, function()
    S.st0 = count("Base.Stake"); watch()
    ZeD.CraftingTab.startCraft(RT.ww(), st())
end)
Q.waitMs(800)
Q.step(2, function()
    Q.say("after the press: queue " .. tostring(#(ISTimedActionQueue.getTimedActionQueue(p).queue or {})))
    CC.cancelCraft(RT.ww(), p)
end)
Q.waitMs(3500)
Q.step(2, function()
    Events.OnPreUIDraw.Remove(S.w2)
    Q.check(count("Base.Stake") == S.st0, "Craft cancelled: nothing made", count("Base.Stake") .. " stakes")
    Q.check(S.min >= S.ready0 - 1 and S.min > 0, "Show: Ready keeps the other recipes through Craft and Cancel", S.ready0 .. " before, least " .. S.min .. " over " .. S.tk .. " frames")
    S.uses0 = CC.getCraftCount and CC.getCraftCount(p, st().selected, "ZeD_CraftCounts") or 0
    watch(); ZeD.CraftingTab.startCraft(RT.ww(), st())
    S.t = getTimestampMs()
end)
Q.waitFor(5, 2400, function() return count("Base.Stake") > S.st0 end, function(ok)
    Q.check(ok, "Craft left alone makes it", count("Base.Stake") .. " stakes, " .. (getTimestampMs() - S.t) .. " ms")
end)
Q.waitMs(3500)
Q.step(2, function()
    Events.OnPreUIDraw.Remove(S.w2)
    local r = row("MakeStake")
    Q.check(S.min > 0, "Show: Ready never empties while it is made", "least " .. S.min)
    Q.say("uses " .. tostring(S.uses0) .. " then " .. tostring(CC.getCraftCount and CC.getCraftCount(p, st().selected, "ZeD_CraftCounts")) .. "; Make Stake now " .. tostring(r and r.status) .. " with " .. count("Base.TreeBranch2") .. " sticks left")
end)
Q.mark()
Q.step(5, function() CC.logicScan = new; churn.on = false; CC.closeCraft(st()); if S.show0 then CC.setShow(st(), S.show0) end end)
Q.start()
