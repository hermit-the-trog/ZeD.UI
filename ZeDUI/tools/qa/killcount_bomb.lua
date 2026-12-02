-- ZeDUI/tools/qa/killcount_bomb.lua  (Dec 2 2026, QA; tag kcb): IN GAME, with ZeD and KillCount, on the throwaway
-- copy Saves/Sandbox/ZeD-Shots-KcBomb only (killcount_side_run.ps1 -Only bomb makes and deletes it). Hermit, Dec 2:
-- "you should probably check the pipe bomb". Build's worry (da05a089e): a pipe bomb kill can land in ZeD's own
-- Explosion row and in the mod's tree too, so the Journal's Zombies Killed rows add up to more than the total.
-- A real bomb: three zombies on a square five east of the character (their health low, so the blast kills all),
-- a pipe bomb set there as a trap with the character as its thrower (IsoTrap(attacker, weapon, cell, square), as a
-- throw makes it), its fire off (no fire kills to muddle the count), then triggerExplosion. Before and after: the
-- game's count, ZeD's record (KillTracker: total, explosion, weapon rows), the mod's tree (each group and weapon) and
-- its explosion counter (AKCModData.ek), and ZeD's rows (ZeD.KillCount.view): what changed is logged.
-- Checks: the three die; the game's count and ZeD's Explosion row each go up three; the rows still add up to the
-- total (the double count, if it happens, fails here). A picture of the fold with the group the mod used open.
local TAG = "kcb"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("kcb_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = p and p:getPlayerNum() or 0
local md = p and p:getModData()
local CWm = ZeD_CharacterWindow
local function CW() return CWm and CWm.getWindow() end
local KC = ZeD and ZeD.KillCount

-- the mod's tree as flat "group/type" -> n, and "group" -> count
local function tree()
    local flat = {}
    local ok, t = pcall(KCShared.getLocalKills, p)
    if ok and type(t) == "table" and type(t.WeaponCategory) == "table" then
        for cat, s in pairs(t.WeaponCategory) do
            if type(s) == "table" then
                flat[tostring(cat)] = tonumber(s.count) or 0
                for wt, n in pairs(s.WeaponType or {}) do flat[tostring(cat) .. "/" .. tostring(wt)] = tonumber(n) or 0 end
            end
        end
    end
    return flat
end
-- ZeD's rows as the Journal draws them (K.view with a bare window table and ZeD's nine groups): group key -> count,
-- and the Not counted line
local ORDER = {}
for _, k in ipairs({ "Blunt", "SmallBlunt", "LongBlade", "SmallBlade", "Axe", "Spear", "Firearm", "Unarmed", "Other" }) do
    ORDER[#ORDER + 1] = { key = k, tr = "IGUI_perks_" .. k }
end
local function zedRows()
    local out, nc = {}, 0
    local ok, kc = pcall(KC.view, p, {}, ZeD.KillTracker.data(p), ZeD.KillTracker.total(p), ORDER)
    for _, r in ipairs(ok and kc and kc.rows or {}) do
        if r.kind == "group" then out[r.key] = r.count elseif r.kind == "line" then nc = r.count end
    end
    return out, nc
end
local function snap()
    local zk = ZeD.KillTracker.data(p) or {}
    local w = {}
    for k, n in pairs(zk.weapon or {}) do w[k] = n end
    local a = md.AKCModData or {}
    local rows, nc = zedRows()
    return { game = p:getZombieKills(), total = ZeD.KillTracker.total(p), explosion = zk.explosion or 0,
             fire = zk.fire or 0, weapon = w, tree = tree(), ek = a.ek or 0, fk = a.fk or 0, rows = rows, nc = nc }
end
local function rowsSum(kc)
    local sum, by, lines = 0, {}, {}
    for _, r in ipairs(kc and kc.rows or {}) do
        sum = sum + (r.count or 0)
        if r.kind == "group" then by[r.key] = r elseif r.kind == "line" then lines[#lines + 1] = r end
    end
    return sum, by, lines
end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-KcBomb")
    check(S.ok, "the game is the throwaway copy", tostring(w))
    check(KC ~= nil and KC.on(), "ZeD's KillCount support is on")
    if not (S.ok and KC and KC.on()) then S.ok = false; return end
    SandboxVars.KillCount = SandboxVars.KillCount or {}
    local sv = SandboxVars.KillCount
    if sv.shareOnServer == nil then sv.shareOnServer = true end
    if sv.keepTrackOfDead == nil then sv.keepTrackOfDead = true end
    if sv.includePostDeathUI == nil then sv.includePostDeathUI = true end
    if sv.MaxUpdateDelay == nil then sv.MaxUpdateDelay = 500 end
    if sv.doExport == nil then sv.doExport = false end
    pcall(function() p:setGodMod(true) end)
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            if e:getClass():getSimpleName() == "UIDebugConsole" and e:isVisible() then e:setVisible(false) end
        end
    end)
    pcall(function() getGameTime():setTimeOfDay(10.0) end)
    S.before = snap()
    say(string.format("before: game %d, ZeD total %d, explosion %d, fire %d; the mod's ek %d", S.before.game,
        S.before.total, S.before.explosion, S.before.fire, S.before.ek))
end)
-- three zombies on the bomb's square, their health low
step(10, function()
    if not S.ok then return end
    local px, py, pz = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    S.sq = getCell():getGridSquare(px + 5, py, pz)
    S.zs = {}
    local ok, err = pcall(function()
        local list = addZombiesInOutfit(px + 5, py, pz, 3, nil, 50)
        for i = 0, list:size() - 1 do
            local z = list:get(i)
            z:setHealth(0.2)
            S.zs[#S.zs + 1] = z
        end
    end)
    check(ok and #S.zs == 3 and S.sq ~= nil, "three zombies on the square five east", tostring(err or "") .. " " .. #S.zs)
end)
-- the bomb, thrown by him (the trap's attacker), its fire off
step(15, function()
    if not (S.ok and S.sq) then return end
    local ok, err = pcall(function()
        local bomb = instanceItem("Base.PipeBomb")
        local trap = IsoTrap.new(p, bomb, getCell(), S.sq)
        pcall(function() trap:setFireRange(0) end)
        pcall(function() trap:setFireStartingChance(0) end)
        pcall(function() trap:setFireStartingEnergy(0) end)
        S.sq:AddTileObject(trap)
        S.trap = trap
        say(string.format("bomb: power %s, range %s, fire range %s, attacker %s", tostring(trap:getExplosionPower()),
            tostring(trap:getExplosionRange()), tostring(trap:getFireRange()), tostring(trap:getAttacker() == p)))
        trap:triggerExplosion(false)
    end)
    check(ok, "the pipe bomb goes off with him as its thrower", tostring(err or ""))
end)
step(360, function()
    if not S.ok then return end
    local dead = 0
    for _, z in ipairs(S.zs or {}) do if z:isDead() or z:getHealth() <= 0 then dead = dead + 1 end end
    S.dead = dead
    S.after = snap()
    local b, a = S.before, S.after
    say(string.format("after: game %d (+%d), ZeD total %d (+%d), explosion %d (+%d), fire %d (+%d); the mod's ek %d (+%d)",
        a.game, a.game - b.game, a.total, a.total - b.total, a.explosion, a.explosion - b.explosion, a.fire, a.fire - b.fire,
        a.ek, a.ek - b.ek))
    for k, n in pairs(a.weapon) do
        if n ~= (b.weapon[k] or 0) then say("ZeD weapon row " .. k .. " +" .. (n - (b.weapon[k] or 0))) end
    end
    local moved = {}
    for k, n in pairs(a.tree) do
        local d = n - (b.tree[k] or 0)
        if d ~= 0 then moved[#moved + 1] = k .. " +" .. d end
    end
    table.sort(moved)
    say("the mod's tree: " .. (#moved > 0 and table.concat(moved, ", ") or "no change"))
    S.treeMoved = moved
    check(dead == 3, "the blast kills all three", dead .. " dead")
    check(a.game - b.game == dead, "the game's count goes up by the kills", "+" .. (a.game - b.game))
    check(a.explosion - b.explosion == dead, "ZeD's Explosion row goes up by the kills", "+" .. (a.explosion - b.explosion))
    -- ZeD's rows with the mod on
    local w = CW()
    if not CWm.isOpen() then CWm.toggle(pn) end
    w = CW()
    local kc = w and ZeD.JournalTab.gatherData(p, w).kc
    local sum, by, lines = rowsSum(kc)
    local extra = {}
    for _, l in ipairs(lines) do extra[#extra + 1] = l.label .. " " .. l.count end
    say("ZeD's rows: total " .. tostring(kc and kc.total) .. ", rows add to " .. sum .. (#extra > 0 and (", " .. table.concat(extra, ", ")) or ""))
    S.groupKey = nil
    for _, m in ipairs(moved) do
        local cat = m:match("^([^/]+) %+")
        if cat and by[cat] then S.groupKey = cat end
    end
    check(kc ~= nil and sum == kc.total, "after a bomb the rows add up to the total",
        "rows " .. sum .. ", total " .. tostring(kc and kc.total))
    -- (the first run passed the line above with the kills counted twice: the Not counted row shrank to make up for it.
    -- So the kills themselves: each bomb kill in one of ZeD's rows only, Explosion or the mod's group, not both)
    -- (ZeD's group rows, as drawn, before and after: Build 0613ade37 leaves an exploding weapon out of the mod's group)
    local groupUp, moved2 = 0, {}
    for k, n in pairs(a.rows) do
        local d = n - (b.rows[k] or 0)
        if d ~= 0 then groupUp = groupUp + d; moved2[#moved2 + 1] = k .. " +" .. d end
    end
    for k, n in pairs(b.rows) do if a.rows[k] == nil and n ~= 0 then groupUp = groupUp - n; moved2[#moved2 + 1] = k .. " gone" end end
    local shown = (a.explosion - b.explosion) + groupUp
    check(shown == dead, "each bomb kill shows once in ZeD's rows (Explosion or the mod's group, not both)",
        "Explosion +" .. (a.explosion - b.explosion) .. ", ZeD's group rows " .. (#moved2 > 0 and table.concat(moved2, ", ") or "unchanged")
        .. " for " .. dead .. " kills; Not counted " .. b.nc .. " -> " .. a.nc)
    check(a.nc == b.nc, "the Not counted by KillCount row is unchanged by the bomb", b.nc .. " -> " .. a.nc)
end)
-- the fold, with the group the mod used open
step(10, function()
    local w = CW()
    if not (S.ok and w) then return end
    for _, z in ipairs(w._tabStripPanel and w._tabStripPanel._hitZones or {}) do
        if z.id == "tab:journal" and w._activeTab ~= "journal" then w._tabStripPanel:onMouseDown(z.x + 2, z.y + 2) end
    end
end)
step(20, function()
    local w = CW()
    if not (S.ok and w) then return end
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local nh = math.min(math.floor(w:getHeight() * 1.5), sh - 200)
    w:setHeight(nh); w:setX(math.floor((sw - w:getWidth()) / 2)); w:setY(math.floor((sh - nh) / 3))
    w._anchorRightEdge = w:getX() + w:getWidth()
    -- (the World window, open over it after the blast, shut for the picture)
    pcall(function() if ZeD_WorldWindow.isOpen() then ZeD_WorldWindow.close() end end)
    w._journalSubTab = 1
    w._killsExpanded = true
    w._kcOpen = {}
    if S.groupKey then w._kcOpen[S.groupKey] = true end
    w._journalCache = nil
    pcall(function() w._journalScroll:setScrollPos(0) end)
end)
step(90, function() if S.ok then shot("journal_after_bomb") end end)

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
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
