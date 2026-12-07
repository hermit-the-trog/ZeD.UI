-- ZeDUI/tools/qa/al_check.lua  (Dec 7 2026, QA; tag al): ZeD's support for bek's Atmospheric Looting
-- (Workshop 3849562887, mod id Atmospheric_Looting_by_bek; ModSupport/AtmosphericLooting.lua, punch list 300).
-- Run by al_run.ps1 (the mod copied into Zomboid/mods, a throwaway copy of the QA save, wt_drive.ps1 beside the
-- game for the real mouse and keyboard). Four crates go down beside the character (three things each) and a
-- duffel bag goes into his inventory, then Build's checks:
--   1. an unsearched crate: the "?" chip on its strip button, nothing listed, the empty line "Not searched.",
--      the weight line "Not searched", no Take all, Same type or To floor, Search in the band; picking it starts
--      no search;
--   2. Search with the real mouse (crate 1) and with the pad's A on the band's Search (crate 2): "Waiting to
--      search", then "Searching..." with a rising bar, then all three things listed and Take all back;
--   3. the mod's key (a real key press) searches the crate the World window shows (crate 3), not the one the
--      game's hidden loot page was left on (crate 4);
--   4. the mod's pad prompt in the world: its hook is in place (no pad is bound on this machine, so the prompt
--      itself cannot show);
--   5. a bag in his inventory, unsearched: "?" on its Character window strip button and Search in its band;
--   6. the game's own loot window never shows while a search starts or runs (watched every tick).
-- Takes the crates and the bag away afterwards. Shots zqa_al_<what>.png. Ends "ZEDQA al DONE".
local p = getPlayer()
local pn = p:getPlayerNum()
local S = ZeD.ModSupport and ZeD.ModSupport.AtmosphericLooting
local G = ZeD.ContainerGates
local CT = ZeD.ContainerControls
local AL = AL_bek_2026
local F = ZeD.Input and ZeD.Input.Focus
local Det = ZeD.Input and ZeD.Input.Detector
local REQ, ACK = "zedqa_wt_req.txt", "zedqa_wt_ack.txt"
local function say(s) print("ZEDQA al " .. tostring(s)) end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("zqa_al_" .. n .. ".png") end) end
local function ww() return ZeD_WorldWindow.getWindow(pn) end
local function cw() return ZeD_CharacterWindow.getWindow(pn) end
local fails = 0
local function check(label, ok, detail)
    if not ok then fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. label .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
end
local function ri(v) return math.floor((v or 0) + 0.5) end

-- ---------------------------------------------------------------- the driver (wt_drive.ps1)
local seq = 0
local function write(name, s) local w = getFileWriter(name, true, false); w:write(s); w:close() end
local function readLine(name)
    local l
    pcall(function() local r = getFileReader(name, false); if r then l = r:readLine(); r:close() end end)
    return l
end
pcall(function() write(REQ, "0|none\n") end)
local function send(op) seq = seq + 1; write(REQ, tostring(seq) .. "|" .. op .. "\n") end
local function ack()
    local l = readLine(ACK)
    if not l then return nil end
    local s, rest = l:match("^(%d+)|(.*)$")
    if tonumber(s) ~= seq then return nil end
    return rest
end

-- ---------------------------------------------------------------- the steps (a step returning "again" runs next tick too)
local Q = {}
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
local K = {}           -- the crates: { obj, sq, inv }
local bag, bagInv
local lootSeen = {}    -- what showed the game's loot page, by search
local watchName = nil  -- the search being watched for the loot page

local function lootUp()
    local pg = getPlayerLoot and getPlayerLoot(pn)
    if not pg then return false end
    local ok, v = pcall(function() return pg:isReallyVisible() end)
    if ok then return v and true or false end
    ok, v = pcall(function() return pg:getIsVisible() end)
    return ok and v and true or false
end
local function onTick()
    if watchName and lootUp() then lootSeen[watchName] = (lootSeen[watchName] or 0) + 1 end
end
Events.OnTick.Add(onTick)

local function queueTypes()
    local q = ISTimedActionQueue.queues and ISTimedActionQueue.queues[p]
    local names = {}
    for _, a in ipairs((q and q.queue) or {}) do names[#names + 1] = tostring(a.Type) end
    return table.concat(names, " ")
end
local function searchFor()
    local q = ISTimedActionQueue.queues and ISTimedActionQueue.queues[p]
    for _, a in ipairs((q and q.queue) or {}) do
        if a.Type == "AL_bek_2026_SearchContainerAction" then return a.container end
    end
    return nil
end
local function content(w) return w and w._mainContent end
local function bandSpecs(w)
    local c = content(w)
    local cc = c and c._cc
    local ids, byId = {}, {}
    for _, h in ipairs((cc and cc.hits) or {}) do
        local id = h.spec and h.spec.id or h.key
        ids[#ids + 1] = tostring(id)
        byId[tostring(id)] = h
    end
    return table.concat(ids, ","), byId, c
end
local function show(inv)
    local w = ww()
    if not w then return false end
    w._viewedContainer = nil
    return ZeD_WorldWindow.selectContainer(inv, 90, pn)
end
local function crateName(i) return "crate " .. i end

-- the place a crate goes: a free square next to the character
local function placeCrate(dx, dy, things)
    local sq0 = p:getCurrentSquare()
    local sq = getCell():getGridSquare(sq0:getX() + dx, sq0:getY() + dy, sq0:getZ())
    if not sq then return nil end
    local names = { "carpentry_01_16", "carpentry_01_17", "carpentry_01_18", "carpentry_01_19" }
    for n = 0, 7 do names[#names + 1] = "trashcontainers_01_" .. n end
    for _, name in ipairs(names) do
        local spr = getSprite(name)
        if spr then
            local o = IsoObject.new(sq, name, nil, false)
            sq:AddTileObject(o)
            pcall(function() o:createContainersFromSpriteProperties() end)
            local inv = o:getContainer()
            if inv then
                pcall(function() inv:setExplored(true) end)
                for _, t in ipairs(things) do pcall(function() inv:AddItem(t) end) end
                return { obj = o, sq = sq, inv = inv, sprite = name }
            end
            pcall(function() sq:transmitRemoveItemFromSquare(o) end); pcall(function() sq:RemoveTileObject(o) end)
        end
    end
    return nil
end

-- ---------------------------------------------------------------- set up
step(5, function()
    if getGameSpeed() <= 0 then setGameSpeed(1) end
    say("start: the mod " .. tostring(AL ~= nil) .. " (SearchAPI " .. tostring(AL and AL.SearchAPI ~= nil) .. "), ZeD's support "
        .. tostring(S ~= nil) .. ", the mod on " .. tostring(AL and AL.SearchAPI and AL.SearchAPI.isEnabled()))
    say("words: empty '" .. ZeD.tr("UI_ZeD_Search_EmptyNot") .. "', not searched '" .. ZeD.tr("UI_ZeD_Search_NotSearched")
        .. "', waiting '" .. ZeD.tr("UI_ZeD_Search_Waiting") .. "', searching '" .. ZeD.tr("UI_ZeD_Search_Searching")
        .. "', button '" .. ZeD.tr("UI_ZeD_Search_Search") .. "'")
    if not (S and AL and AL.SearchAPI) then return end
    if not (ZeD_CharacterWindow.isOpen() and ZeD_WorldWindow.isOpen()) then ZeD_CharacterWindow.toggleBothPaired(0) end
    pcall(function() ISTimedActionQueue.clear(p) end)
    local fills = {
        { "Base.Hammer", "Base.TinnedBeans", "Base.WaterBottle" },
        { "Base.Pencil", "Base.Battery", "Base.Socks_Ankle" },
        { "Base.TinnedBeans", "Base.Pencil", "Base.Battery" },
        { "Base.Hammer", "Base.Battery", "Base.Pencil" },
    }
    local spots = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 1 } }
    for i, f in ipairs(fills) do K[i] = placeCrate(spots[i][1], spots[i][2], f) end
    local got = {}
    for i = 1, 4 do got[#got + 1] = K[i] and K[i].sprite or "none" end
    say("crates down: " .. table.concat(got, ", "))
    bag = p:getInventory():AddItem("Base.Bag_DuffelBag")
    bagInv = bag and bag:getInventory()
    if bagInv then for _, t in ipairs({ "Base.Pencil", "Base.TinnedBeans" }) do bagInv:AddItem(t) end end
    local w = ww(); if w then w._containerTimer = 30 end
    local c = cw(); if c then c._containerTimer = 30 end
    pcall(function() ISInventoryPage.dirtyUI() end)
end)
step(75, function()
    if not (S and K[1]) then return end
    local w = ww()
    local n = 0
    for _, e in ipairs((w and w._containers) or {}) do
        for i = 1, 4 do if K[i] and e.inventory == K[i].inv then n = n + 1 end end
    end
    check("the four crates are on the World strip", n == 4, n)
    for i = 1, 4 do
        if K[i] then check(crateName(i) .. " starts unsearched (the mod's own answer)", not AL.isContainerSearched(K[i].inv, p)) end
    end
    show(K[1].inv)
end)

-- ---------------------------------------------------------------- 1. an unsearched crate
step(30, function()
    if not (S and K[1]) then return end
    local inv = K[1].inv
    local at = S.badged[inv]
    check("1 crate 1: the ? chip on its strip button", at ~= nil and getTimestampMs() - at < 2000, at)
    local g = G.get(inv, p)
    check("1 crate 1: unsearched", g ~= nil and g.mode == "unsearched", g and g.mode)
    check("1 crate 1: lists nothing", G.count(inv, p) == 0, G.count(inv, p))
    check("1 crate 1: the empty line", G.emptyText(inv, p) == ZeD.tr("UI_ZeD_Search_EmptyNot"), G.emptyText(inv, p))
    check("1 crate 1: the weight line", G.status(inv, p) == ZeD.tr("UI_ZeD_Search_NotSearched"), G.status(inv, p))
    local ids, by = bandSpecs(ww())
    check("1 crate 1: no Take all, Same type or To floor", not (by.take or by.same or by.floor), ids)
    check("1 crate 1: Search in the band", by["al:search"] ~= nil, ids)
    check("1 crate 1: one Search in the band (not the mod's own as well)", not (by["al:search"] and by["obj:AL_bek_2026_Search"]), ids)
    check("1 crate 1: showing it started no search", searchFor() == nil, queueTypes())
    shot("1_unsearched")
end)

-- ---------------------------------------------------------------- 2 and 6. searches, watched (crate i looked up when the steps run)
local function invOf(i) return K[i] and K[i].inv or nil end
local function watchSearch(name, i, startFn)
    local W = { saw = {}, prog = {} }
    step(5, function()
        if not (S and invOf(i)) then return end
        show(invOf(i))
    end)
    step(25, function()
        local inv = invOf(i)
        if not (S and inv) then return end
        watchName = name
        W.t0 = getTimestampMs()
        W.how = startFn(inv)
    end)
    step(1, function()
        local inv = invOf(i)
        if not (S and inv and W.t0) then return end
        if W.how == "driver" and not W.acked then W.acked = ack() end
        local g = G.get(inv, p)
        if g then
            W.saw[g.mode] = (W.saw[g.mode] or 0) + 1
            if g.mode == "searching" and g.band and g.band.progress then W.prog[#W.prog + 1] = g.band.progress end
            if g.mode == "waiting" and not W.waitShot then W.waitShot = true; shot("2_" .. name .. "_waiting") end
            if g.mode == "searching" and not W.midShot and (W.saw.searching or 0) > 30 then W.midShot = true; shot("2_" .. name .. "_searching") end
        end
        W.searchedInv = W.searchedInv or searchFor()
        if S.isSearched(p, inv) then W.ms = getTimestampMs() - W.t0; return end
        if getTimestampMs() - W.t0 > 30000 then return end
        return "again"
    end)
    step(40, function()
        local inv = invOf(i)
        if not (S and inv and W.t0) then return end
        watchName = nil
        local rise, last = #W.prog >= 2, -1
        for _, v in ipairs(W.prog) do if v < last then rise = false end; last = v end
        check("2 " .. name .. ": the search went through", W.ms ~= nil, W.ms and (W.ms .. " ms") or "not searched after 30 s")
        if W.how == "driver" then check("2 " .. name .. ": the driver did the input", W.acked == "ok", W.acked) end
        if W.how == "none" then check("2 " .. name .. ": the input could be given", false, W.why) end
        check("2 " .. name .. ": 'Waiting to search' or 'Searching...' showed", (W.saw.waiting or 0) + (W.saw.searching or 0) > 0,
            "waiting " .. (W.saw.waiting or 0) .. " ticks, searching " .. (W.saw.searching or 0))
        check("2 " .. name .. ": 'Searching...' with a rising bar", (W.saw.searching or 0) > 0 and rise,
            #W.prog .. " samples, " .. string.format("%.2f", W.prog[1] or -1) .. " to " .. string.format("%.2f", W.prog[#W.prog] or -1))
        local other = W.searchedInv and W.searchedInv ~= inv
        if other then for j = 1, 4 do if K[j] and K[j].inv == W.searchedInv then other = crateName(j) end end end
        check("2 " .. name .. ": the mod searched this crate", W.searchedInv == inv, W.searchedInv == nil and "no search seen" or tostring(other))
        check("2 " .. name .. ": all three listed after", G.get(inv, p) == nil and G.count(inv, p) == 3, G.count(inv, p))
        local ids, by = bandSpecs(ww())
        check("2 " .. name .. ": Take all back, Search gone", by.take ~= nil and by["al:search"] == nil, ids)
        local at = S.badged[inv]
        check("2 " .. name .. ": the ? chip gone", at == nil or getTimestampMs() - at > 500, at)
        check("6 " .. name .. ": the game's loot window never showed", (lootSeen[name] or 0) == 0, (lootSeen[name] or 0) .. " ticks")
        shot("2_" .. name .. "_after")
    end)
    return W
end

-- 2a. the real mouse on the band's Search (crate 1)
local Wm = watchSearch("mouse", 1, function(inv)
    local _, by, c = bandSpecs(ww())
    local h = by["al:search"]
    if not (h and c) then return "none" end
    send("click " .. ri(c:getAbsoluteX() + h.x + h.w / 2) .. " " .. ri(c:getAbsoluteY() + h.y + h.h / 2))
    return "driver"
end)
step(1, function() if Wm.t0 and S then check("2 mouse: ZeD started the mod's search from its band", S.lastStart.inv == invOf(1) and S.lastStart.how == "search" and S.lastStart.ok, S.lastStart.how) end end)

-- 2b. the pad's A on the band's Search (crate 2), the controller's mode locked on
local function padLock(on)
    pcall(function()
        if on then Det.setLockedMode(Det.MODE_GAMEPAD or "gamepad") else Det.setLockedMode(Det.MODE_KBM or "kbm"); Det.setLockedMode(nil) end
    end)
end
local Wp = watchSearch("pad", 2, function(inv)
    if not (F and F.dispatchJoypadDown and F.claimFocus) then return "none" end
    padLock(true)
    local w = ww()
    if w and w._focusFresh then pcall(w._focusFresh, w) end
    local hit
    for zi, z in ipairs((w and w._focusRing) or {}) do
        for ei, e in ipairs(z.elements or {}) do
            local c = content(w)
            local h = e.ccIdx and c and c._cc and c._cc.hits and c._cc.hits[e.ccIdx]
            if z.zone == "worldCtl" and h and h.spec and h.spec.id == "al:search" then hit = { zi = zi, ei = ei, z = z, e = e } end
        end
    end
    if not hit then padLock(false); return "none" end
    F.claimFocus(w)
    local id = hit.e.id
    if not (F.focusWhere and F.focusWhere(w, hit.z.zone, function(x) return x.id == id end)) then
        w._focusIdx = hit.zi; hit.z.focusedElementIdx = hit.ei
    end
    local fe = F.getFocusedElement and F.getFocusedElement(w)
    say("pad: the focus on " .. tostring(fe and (fe.promptA or fe.id)))
    F.dispatchJoypadDown(w, Joypad.AButton)
    if F.qaButton then pcall(F.qaButton, "A", false, pn) end
    return "pad"
end)
step(1, function()
    if Wp.t0 and S then check("2 pad: ZeD started the mod's search from its band", S.lastStart.inv == invOf(2) and S.lastStart.how == "search" and S.lastStart.ok, S.lastStart.how) end
    if F.qaButton then pcall(F.qaButton, "A", nil, pn) end
    pcall(function() F.releaseFocus(pn) end)
    padLock(false)
end)

-- 3. the mod's key (a real key press): crate 3 on show, the game's hidden loot page left on crate 4
local keyName
local Wk = watchSearch("key", 3, function(inv)
    local code
    pcall(function() code = getCore():getKey("AL_bek_2026Search") end)
    pcall(function() keyName = Keyboard.getKeyName(code) end)
    if not keyName then pcall(function() keyName = getKeyName(code) end) end
    local pg = getPlayerLoot(pn)
    if K[4] then pcall(function() pg:setNewContainer(K[4].inv) end) end
    say("key: the mod's key " .. tostring(code) .. " (" .. tostring(keyName) .. "); the game's loot page on crate 4 before it: "
        .. tostring(pg and K[4] and pg.inventory == K[4].inv))
    if not keyName then return "none" end
    send("key " .. keyName .. " 80")
    return "driver"
end)
step(1, function()
    if not (Wk.t0 and S) then return end
    check("3 key: ZeD put the loot page on what the World window shows as the key went down", S.keySynced ~= nil and S.keySynced >= Wk.t0, S.keySynced)
    check("3 key: crate 4 (where the page was left) still unsearched", K[4] and not AL.isContainerSearched(K[4].inv, p))
end)

-- 4. the mod's world prompt on the pad
step(1, function()
    if not S then return end
    check("4 the mod's pad prompt hook is in place (ISButtonPrompt.getBestInteractButtonAction)",
        AL.controllerInteractSearchHooked == true and type(ISButtonPrompt.getBestInteractButtonAction) == "function",
        "no pad is bound here, so the prompt itself cannot show; joypad bind " .. tostring(p:getJoypadBind()))
end)

-- 5. a bag he wears, never searched (the duffel bag loose in his inventory is not a strip container, as in the game)
local worn
step(5, function()
    if not S then return end
    local c = cw(); if c then c._containerTimer = 30 end
end)
step(45, function()
    if not S then return end
    local w = cw()
    if w and w._focusFresh then pcall(w._focusFresh, w) end
    local st, names = nil, {}
    for _, z in ipairs((w and w._focusRing) or {}) do
        for _, e in ipairs(z.elements or {}) do
            if z.zone == "charContainerStrip" and e.inventory and e.inventory ~= p:getInventory() then
                local un = not AL.isContainerSearched(e.inventory, p)
                names[#names + 1] = tostring(e.inventory:getType()) .. (un and "?" or "")
                if un and not st then st = e end
            end
        end
    end
    say("bags on the Character window strip (? = unsearched): " .. table.concat(names, ", "))
    check("5 bag: a worn bag on the Character window strip is unsearched", st ~= nil)
    worn = st and st.inventory
    if st and st.onActivate then pcall(st.onActivate, w, st) end
end)
step(30, function()
    if not (S and worn) then return end
    local at = S.badged[worn]
    check("5 bag: the ? chip on its Character window button", at ~= nil and getTimestampMs() - at < 2000, at)
    local c = content(cw())
    check("5 bag: on show in the Character window", c and c._inventory == worn)
    local ids, by = bandSpecs(cw())
    check("5 bag: Search in its band", by["al:search"] ~= nil, ids)
    check("5 bag: one Search in its band", not (by["al:search"] and by["obj:AL_bek_2026_Search"]), ids)
    check("5 bag: lists nothing", G.count(worn, p) == 0, G.count(worn, p))
    shot("5_bag")
    -- (the main inventory back on show)
    local w = cw()
    if w then w._activeContainer = 1; w._viewedContainer = nil; if c then c._inventory = p:getInventory() end end
end)

-- ---------------------------------------------------------------- put back
step(5, function()
    pcall(function() ISTimedActionQueue.clear(p) end)
    for i = 1, 4 do
        local k = K[i]
        if k then
            pcall(function() k.inv:removeAllItems() end)
            pcall(function() k.sq:transmitRemoveItemFromSquare(k.obj) end)
            pcall(function() k.sq:RemoveTileObject(k.obj) end)
        end
    end
    if bag then pcall(function() p:getInventory():DoRemoveItem(bag) end) end
    local w = ww(); if w then w._containerTimer = 30 end
    local c = cw(); if c then c._containerTimer = 30 end
    pcall(function() ISInventoryPage.dirtyUI() end)
    say("crates and bag taken away")
end)
step(10, function()
    Events.OnTick.Remove(onTick)
    if not S then check("ZeD's support loaded with the mod on", false) end
    say("RESULT " .. (fails == 0 and "PASS" or ("FAIL " .. fails)))
    pcall(function() write(REQ, tostring(seq + 1) .. "|end\n") end)
    say("DONE")
end)

local qi, wait = 1, nil
local function tick()
    local s = Q[qi]
    if not s then Events.OnTick.Remove(tick); return end
    wait = (wait or s.n) - 1
    if wait > 0 then return end
    local ok, r = pcall(s.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(r)) end
    if ok and r == "again" then wait = 1; return end
    wait = nil
    qi = qi + 1
end
Events.OnTick.Add(tick)
