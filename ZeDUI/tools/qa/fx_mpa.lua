-- ZeDUI/tools/qa/fx_mpa.lua  (Dec 22 2026, QA; tag fx_mpa): IN GAME, on QA's own test server, one player joined as its admin,
-- after rt_kit.lua and zedqa_pin_windows.lua. QARole_more.lua stands beside QARole.lua in the shim, on both sides, before the start.
-- The first of two. It makes everything and presses what only shows on a server; then the game is closed and joins again with
-- the same account (the server stays up), and fx_mpb.lua reads what was kept: the lines "KEEP <name>=<value>", kept on the
-- server by the helper's fxkeep.
-- What it presses: hud1-1, c42-B1 and 56 (a worn watch's alarm), c44-B6 and 36 (a quick note, the notebook in a worn bag),
-- c11-B2 and 35, 40, 74 (marks and notes on a paper map), c28-B3 and 29 (Cut hair, Stop, Done), c25-B1, c25-B2, c25-B5, c25-S1
-- and 61 (the chat line), c25-B7 (the console's command line), c30-B1, c30-B3 and 28, c30-B4, c30-S7, c51-B1 (letters),
-- c51-B2 (the log's ring), c52-B3 (no PZAPI on a server), c22-S2, c22-S3, c22-B3, c21-S4, c01-S1, c28-S7 (the belt and the
-- admin cards), c41-S1 (a trade window), c07-B1 and 41 (the bait of a rod). One finding is not mended yet and fails until it
-- is: hud1-1.
-- What it puts back: the letters it wrote, the away player "qabob", every function it stood in for, the pad's lock, the
-- windows, the chat line, the character seen again. The things asked for stay in the inventory: fx_mpb.lua needs them, and
-- the world is thrown away after the run.
if not RT then error("fx_mpa: rt_kit.lua first") end
if not isClient() then error("fx_mpa: this one is for the test server") end
local Q = RT.make("fx_mpa")
Q.maySkip = {}          -- (nothing may be skipped: all of it is on both lines of the mod)
Q.maxMs = 540000        -- (past nine minutes it goes to the put-back)
local S = { ans = {}, id = {}, missing = {}, keep = {}, undo = {} }   -- undo: the put-backs, each safe to run twice
local me = RT.p:getUsername()
local tr = function(k, ...) return ZeD.tr(k, ...) end

-- ===================================================================== the kit's additions
-- (both windows held down: on a run with no hand on the mouse the pointer may lie anywhere, and a pin can be gone)
local function down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = getTimestampMs() + 600000
end
function S.keepDown() down(RT.cw()); down(RT.ww()) end
do
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) S.keepDown(); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() S.keepDown(); return cond() end, fn) end
end

-- globals stood in for while fn runs, put back also when it throws
function S.with(set, fn)
    local old = {}
    for k, v in pairs(set) do old[k] = _G[k]; _G[k] = v end
    local ok, a, b = pcall(fn)
    for k in pairs(set) do _G[k] = old[k] end
    if not ok then error(a, 0) end
    return a, b
end

-- the helper's answers, the last one by command
S.onAnswer = function(module, command, args) if module == "ZeDQA" then S.ans[command] = args or {} end end
Events.OnServerCommand.Add(S.onAnswer)

-- The server asked again every second until good(answer), at most tries times (6); then fn(the last answer, or nil).
-- args: a table, or a function asked when the turn comes (nil from it leaves the whole question out).
function S.server(what, args, good, fn, tries)
    local st = { n = 0 }
    Q.waitFor(1, 900, function()
        if not st.args then
            local a = args
            if type(a) == "function" then
                a = a()
                if a == nil then st.out = true; return true end
            end
            st.args = a or {}
        end
        if S.deaf then return true end
        local now = getTimestampMs()
        if st.at then
            local a = S.ans[what]
            if a ~= nil then
                st.last = a
                if good == nil or good(a) then return true end
            end
            if now - st.at < 1000 then return false end
            if st.n >= (tries or 6) then return true end
        end
        st.n, st.at = st.n + 1, now
        S.ans[what] = nil
        sendClientCommand(RT.p, "ZeDQA", what, st.args)
        return false
    end, function() if not st.out then fn(st.last) end end)
end

function S.idle() return #ISTimedActionQueue.getTimedActionQueue(RT.p).queue == 0 end
function S.itemOf(ft)   -- in the main inventory
    local items = RT.p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if it:getFullType() == ft then return it end
    end
    return nil
end
-- (a thing by its number, in a bag or not: on a client the object itself may be replaced by the server's)
function S.byId(id) return id and RT.p:getInventory():getItemWithIDRecursiv(id) or nil end
function S.it(ft) return S.byId(S.id[ft]) end

-- a thing asked of the server, at most three times four seconds apart, until it is in the inventory
function S.want(ft)
    local st = { n = 0 }
    Q.waitFor(2, 900, function()
        local it = S.itemOf(ft)
        if it then S.id[ft] = it:getID(); return true end
        local now = getTimestampMs()
        if st.at and now - st.at < 4000 then return false end
        if st.n >= 3 then return true end
        st.n, st.at = st.n + 1, now
        SendCommandToServer('/additem "' .. me .. '" "' .. ft .. '" 1')
        return false
    end, function() if not S.id[ft] then S.missing[#S.missing + 1] = ft end end)
end

-- Calls counted: ready() asked once, on() puts the counting in and gives back what takes it out, and after at least 60 drawn
-- frames and ms (1.2 seconds) fn(the frames counted). ready's answer: true; false, a failing check; nil, left out (its own
-- set-up has failed already).
function S.count(what, ready, on, fn, ms)
    local st = { f = 0 }
    Q.waitFor(1, 900, function()
        if not st.tried then
            st.tried = true
            local r = ready()
            st.out = r == nil
            if not r then return true end
            st.off = on()
            S.undo[#S.undo + 1] = function() if st.off then st.off(); st.off = nil end end
            st.at = getTimestampMs()
            return false
        end
        if not st.at then return true end
        st.f = st.f + 1
        return st.f >= 60 and getTimestampMs() - st.at >= (ms or 1200)
    end, function()
        if st.off then st.off(); st.off = nil end
        if st.out then return end
        if not st.at then Q.check(false, what .. " set-up: ready to count"); return end
        fn(st.f)
    end)
end

function S.keepIt(name, value)
    S.keep[name] = value
    Q.say("KEEP " .. name .. "=" .. tostring(value))
end
function S.mid(z) return z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2) end

-- ===================================================================== set-up: the helper, God Mode, noon, open ground, the things
S.server("fxping", {}, function(a) return a.ok == true end, function(a)
    S.deaf = not (a and a.ok == true)
    Q.check(not S.deaf, "set-up: QA's helper on the server answers (QARole_more.lua beside QARole.lua, on both sides)", a and tostring(a.bad) or "no answer")
    if S.deaf then return end
    Q.check(a.srv == true, "set-up: ZeD's own part runs on the server", tostring(a.srv))
    -- before: shared/ZeD/ModOptionsOwners.lua made an empty PZAPI on a server too, where the game has none
    Q.check(a.pz == false, "c52-B3 the server has no PZAPI table", "it has one: " .. tostring(a.pz))
end, 12)

-- (mp_open.lua's way: the command, the helper on the server's own object, the client's own object, and a tick that keeps him
-- whole. Invisible too, so no zombie comes near while a card is open)
S.whole = function()
    S.wholeN = (S.wholeN or 0) + 1
    if S.wholeN % 60 ~= 0 then return end
    local p = getPlayer()
    if p then p:setGodMod(true); p:getBodyDamage():RestoreToFullHealth() end
end
Q.step(2, function()
    SendCommandToServer('/godmod "' .. me .. '" -true')
    sendClientCommand(RT.p, "ZeDQA", "god", {})
    RT.p:setGodMod(true)
    if not ZEDQA_KEEPWHOLE then
        Events.OnTick.Add(S.whole)
        S.undo[#S.undo + 1] = function() Events.OnTick.Remove(S.whole) end
    end
    S.wasInvisible = RT.p:isInvisible()
    RT.p:setInvisible(true)
    sendPlayerExtraInfo(RT.p)
    S.undo[#S.undo + 1] = function()
        RT.p:setInvisible(S.wasInvisible)
        sendPlayerExtraInfo(RT.p)
    end
end)
Q.waitFor(30, 600, function()
    if RT.p:isGodMod() then return true end
    local now = getTimestampMs()
    if not S.godAt or now - S.godAt > 1500 then
        S.godAt = now
        SendCommandToServer('/godmod "' .. me .. '" -true')
    end
    return false
end, function(ok) Q.say("god mode " .. tostring(ok) .. ", invisible " .. tostring(RT.p:isInvisible())) end)
S.server("time", { h = 12 }, function(a) return a.h ~= nil end, function(a) Q.say("the server's clock: " .. tostring(a and a.h)) end)

-- open ground: the five spots of mp_open.lua, one after the other until one is free and under the sky
for _, spot in ipairs({ { 10600, 9800 }, { 10605, 10000 }, { 10610, 10400 }, { 10590, 9400 }, { 10650, 9900 } }) do
    local st, to = {}, spot
    Q.waitFor(2, 450, function()
        if S.ground then return true end
        local now = getTimestampMs()
        if not st.at then
            st.at = now
            SendCommandToServer("/teleportto " .. to[1] .. "," .. to[2] .. ",0")
            return false
        end
        local sq = RT.p:getCurrentSquare()
        if now - st.at > 1500 and sq and math.abs(RT.p:getX() - to[1]) < 4 and math.abs(RT.p:getY() - to[2]) < 4 then
            if sq:getBuilding() == nil and sq:isFree(false) then S.ground = to; return true end
            st.no = st.no or now
            if now - st.no > 1500 then return true end
        end
        return now - st.at > 6000
    end, function() end)
end
Q.waitFor(30, 1500, function()
    local h = getGameTime():getTimeOfDay()
    return h > 10 and h < 16 and not RT.p:tooDarkToRead()
end, function(ok)
    Q.check(S.ground ~= nil and ok, "set-up: he stands on open ground in daylight",
        math.floor(RT.p:getX()) .. "," .. math.floor(RT.p:getY()) .. ", the clock at " .. string.format("%.1f", getGameTime():getTimeOfDay()))
end)

S.things = { "Base.WristWatch_Left_ClassicBlack", "Base.WristWatch_Left_DigitalBlack", "Base.Bag_Schoolbag", "Base.Notebook", "Base.Pencil",
    "Base.RedPen", "Base.Eraser", "Base.MuldraughMap", "Base.Scissors", "Base.Hat_BaseballCap", "Base.FishingRod" }
for _, ft in ipairs(S.things) do S.want(ft) end
Q.step(5, function()
    Q.check(#S.missing == 0, "set-up: the things asked of the server are in the inventory",
        (#S.missing == 0) and (#S.things .. " of " .. #S.things) or ("not there: " .. table.concat(S.missing, ", ")))
end)

-- the pair open and the pad's lock as it is now
Q.step(5, function()
    local md = RT.p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock
    RT.pairOpen()
end)
Q.waitFor(30, 300, function() return RT.isOpen() and #RT.tabs(RT.charStrip()) > 0 and #RT.tabs(RT.worldStrip()) > 0 end, function(ok)
    Q.check(ok, "set-up: both windows open with their tabs", table.concat(RT.tabs(RT.charStrip()), " ") .. " | " .. table.concat(RT.tabs(RT.worldStrip()), " "))
end)

-- ===================================================================== a worn watch's alarm: hud1-1, c42-B1 (56)
function S.alarmWords(set, h, m) return (set and "on" or "off") .. " at " .. tostring(h) .. ":" .. tostring(m) end
function S.watchWords() local it = S.byId(S.watch); return it and S.alarmWords(it:isAlarmSet(), it:getHour(), it:getMinute()) or "no watch" end

-- the watch ft put on (another one taken off first) and the full watch popped up over the belt's small one by a press on it
function S.watchOn(ft, name)
    Q.step(5, function()
        S.watch = nil
        local it, worn = S.it(ft), ZeD.Watch._wornWatch(RT.p)
        if not it then return end
        if worn and worn:getID() ~= it:getID() then ISTimedActionQueue.add(ISUnequipAction:new(RT.p, worn, 50)) end
        ISTimedActionQueue.add(ISWearClothing:new(RT.p, it))
    end)
    Q.waitFor(10, 1200, function()
        if not S.id[ft] then return true end
        local inst, worn = ZeD.Watch.getInstance(), ZeD.Watch._wornWatch(RT.p)
        return S.idle() and worn ~= nil and worn:getID() == S.id[ft] and inst ~= nil and inst._item ~= nil and inst._item:getID() == S.id[ft]
    end, function(ok)
        if ok then S.watch = S.id[ft] end
        if not S.watch then Q.check(false, name .. " set-up: the watch is on his wrist", ft .. ", its number " .. tostring(S.id[ft])) end
    end)
    Q.step(10, function()
        local inst = ZeD.Watch.getInstance()
        if not S.watch or #(inst._hit or {}) > 0 then return end
        local hud = ZeD.Belt.getHUD(RT.pn)
        for _, b in ipairs(hud and hud._boxes or {}) do
            if b.kind == "watch" then
                local x, y = S.mid(b)
                hud:onMouseDown(x, y)
                return
            end
        end
    end)
    Q.step(12, function() end)
end
-- a key of the worn watch: a click on the full watch, else handed on as the belt's small watch hands its own on
function S.watchPress(id)
    local inst = ZeD.Watch.getInstance()
    for _, r in ipairs(inst and inst._hit or {}) do
        if r.id == id then
            local x, y = S.mid(r)
            if inst:onMouseDown(x, y) then return "clicked" end
        end
    end
    ZeD.Watch.act(id)
    return "by the small watch"
end

S.watchOn("Base.WristWatch_Left_ClassicBlack", "hud1-1")
Q.step(5, function()
    if not S.watch then return end
    S.was = S.watchWords()
    S.how = S.watchPress("alarm")
end)
Q.step(10, function()
    if not S.watch then return end
    local it = S.byId(S.watch)
    -- (not mended yet.) before, and now: armed at -1:-1, a time the clock never shows
    Q.check(it:isAlarmSet() and it:getHour() >= 0 and it:getMinute() >= 0, "hud1-1 the Alarm key on a watch with hands nobody has set arms it at a time that comes",
        "it was " .. S.was .. ", now " .. S.watchWords() .. " (" .. S.how .. ")")
    S.watchPress("alarm")
end)

S.watchOn("Base.WristWatch_Left_DigitalBlack", "c42-B1")
Q.step(5, function()
    if not S.watch then return end
    local it = S.byId(S.watch)
    S.was, S.a0, S.h0 = S.watchWords(), it:isAlarmSet() and true or false, it:getHour()
    S.how = S.watchPress("alarm")
end)
S.server("fxwatch", function() return S.watch and { id = S.watch } or nil end, function(a) return a.found == true and a.set == (not S.a0) end, function(a)
    local it = S.byId(S.watch)
    -- before: the press changed this client's copy alone, the server's stayed as it was
    Q.check(a ~= nil and a.found == true and it:isAlarmSet() == (not S.a0) and a.set == (not S.a0), "c42-B1 the Alarm key of the worn watch reaches the server",
        "it was " .. S.was .. ", here " .. S.watchWords() .. " (" .. S.how .. "), on the server " .. (a and a.found and S.alarmWords(a.set, a.h, a.m) or "no answer"))
end)
-- the setting opened, and the hour stepped on until it is another one and far from noon, so nothing rings while the tests run
Q.step(5, function() if S.watch then S.watchPress("set"); S.steps, S.stepF = 0, 0 end end)
Q.waitFor(10, 700, function()
    if not S.watch then return true end
    local it = S.byId(S.watch)
    local h = it:getHour()
    if S.steps > 0 and it:isAlarmSet() and h ~= S.h0 and (h < 9 or h > 20) then return true end
    S.stepF = S.stepF + 1
    if S.stepF < 6 then return false end
    S.stepF = 0
    if S.steps >= 30 then return true end
    S.steps = S.steps + 1
    S.how = S.watchPress("setup")
    return false
end, function() if S.watch then S.watchPress("set") end end)
S.server("fxwatch", function() return S.watch and { id = S.watch } or nil end, function(a)
    local it = S.byId(S.watch)
    return a.found == true and a.set == true and a.h == it:getHour() and a.m == it:getMinute()
end, function(a)
    local it = S.byId(S.watch)
    -- before: the hour set on the wrist stayed on this client
    Q.check(a ~= nil and a.found == true and it:isAlarmSet() and a.set == true and a.h == it:getHour() and a.m == it:getMinute(),
        "c42-B1 an hour set on the worn watch is the server's too", "here " .. S.watchWords() .. " after " .. S.steps .. " steps (" .. S.how .. "), on the server "
        .. (a and a.found and S.alarmWords(a.set, a.h, a.m) or "no answer"))
    -- (kept as this client has it, whatever the server said: fx_mpb.lua sees after the rejoin which of the two was right)
    if it:isAlarmSet() then S.keepIt("watch", S.watch); S.keepIt("watchH", it:getHour()); S.keepIt("watchM", it:getMinute()) end
end)

-- ===================================================================== a quick note, the notebook in a worn bag: c44-B6 (36)
function S.jrZone(id)
    local w = RT.cw()
    for _, z in ipairs(w and w._jrZones or {}) do if z.id == id then return z end end
    return nil
end
-- a button of the Journal's Notebooks page: a click on the drawer where it stands, or its own work when it is scrolled out of view
function S.jrPress(id)
    local w, z = RT.cw(), S.jrZone(id)
    if not (z and z.fn) then return nil end
    local x, y = S.mid(z)
    local c = w._jr and w._jr.clip
    if c and x >= c.x and x < c.x + c.w and y >= c.y and y < c.y + c.h then
        w._drawerPanel:onMouseDown(x, y)
        w._drawerPanel:onMouseUp(x, y)
        return "clicked"
    end
    z.fn()
    return "out of view, its own work"
end
Q.step(5, function()
    local bag = S.it("Base.Bag_Schoolbag")
    if bag then ISTimedActionQueue.add(ISWearClothing:new(RT.p, bag)) end
end)
Q.waitFor(10, 1000, function()
    local bag = S.it("Base.Bag_Schoolbag")
    return not bag or (S.idle() and RT.p:isEquippedClothing(bag))
end, function()
    local bag, nb = S.it("Base.Bag_Schoolbag"), S.it("Base.Notebook")
    if bag and nb and nb:getContainer() == RT.p:getInventory() then
        ISTimedActionQueue.add(ISInventoryTransferUtil.newInventoryTransferAction(RT.p, nb, RT.p:getInventory(), bag:getInventory()))
    end
end)
Q.waitFor(10, 1000, function()
    local nb = S.it("Base.Notebook")
    local c = nb and nb:getContainer()
    return not nb or (S.idle() and c ~= nil and c ~= RT.p:getInventory())
end, function()
    local bag, nb = S.it("Base.Bag_Schoolbag"), S.it("Base.Notebook")
    S.note = bag ~= nil and nb ~= nil and RT.p:isEquippedClothing(bag) and nb:getContainer() == bag:getInventory()
    if not S.note then
        Q.check(false, "c44-B6 set-up: the notebook lies in the bag on his back", "bag " .. tostring(bag) .. ", notebook in " .. tostring(nb and nb:getContainer()))
        return
    end
    RT.pairOpen()
end)
Q.step(20, function() if S.note then RT.charTab("journal") end end)
Q.step(30, function()
    if not S.note then return end
    local w = RT.cw()
    for _, z in ipairs(w._journalTabZones or {}) do
        if z.page == 2 then
            local x, y = S.mid(z)
            w._drawerPanel:onMouseDown(x, y)
            w._drawerPanel:onMouseUp(x, y)
            break
        end
    end
    if (w._journalSubTab or 1) ~= 2 then ZeD.JournalTab.setPage(w, 2) end
end)
Q.waitFor(30, 400, function() return not S.note or S.jrZone("book:" .. S.id["Base.Notebook"]) ~= nil end, function(ok)
    if not S.note then return end
    S.note = ok
    if not ok then
        Q.check(false, "c44-B6 set-up: the notebook stands on the Journal's Notebooks page", "tab " .. tostring(RT.cw()._activeTab) .. ", page " .. tostring(RT.cw()._journalSubTab)
            .. ", " .. #(RT.cw()._jrZones or {}) .. " places to press")
        return
    end
    S.jrPress("book:" .. S.id["Base.Notebook"])
end)
Q.step(15, function()
    if not S.note then return end
    S.noteText = "fx note " .. tostring(ZombRand(10000, 99999))
    RT.cw()._jrNote:setText(S.noteText)
end)
Q.step(10, function()
    if not S.note then return end
    S.noteHow = S.jrPress("write")
    if not S.noteHow then
        S.note = false
        Q.check(false, "c44-B6 set-up: Write can be pressed", "there: " .. tostring(S.jrZone("write") ~= nil) .. ", too dark " .. tostring(RT.p:tooDarkToRead()) .. ", " .. tostring(RT.cw()._jr.msg))
    end
end)
Q.waitFor(20, 1200, function()
    if not S.note then return true end
    local nb = S.it("Base.Notebook")
    return S.idle() and RT.cw()._jrNote:getText() == "" and nb ~= nil and nb:seePage(1) == S.noteText
end, function(ok)
    if not S.note then return end
    local nb = S.it("Base.Notebook")
    -- before: the client handed the write to the server, which knows no such action and turned it down: nothing was written
    Q.check(ok, "c44-B6 a quick note is written with the notebook in the bag on his back", S.noteHow .. ", page 1 reads \"" .. tostring(nb and nb:seePage(1))
        .. "\", the box still holds \"" .. tostring(RT.cw()._jrNote:getText()) .. "\", its line: " .. tostring(RT.cw()._jr.msg))
end)
S.server("fxnote", function() return S.note and { id = S.id["Base.Notebook"], page = 1 } or nil end, function(a) return a.text == S.noteText end, function(a)
    Q.check(a ~= nil and a.text == S.noteText, "c44-B6 the note is on the server's copy of the page", "wanted \"" .. S.noteText .. "\", the server has \"" .. tostring(a and a.text) .. "\"")
    local nb = S.it("Base.Notebook")
    if nb and nb:seePage(1) == S.noteText then S.keepIt("note", S.id["Base.Notebook"]); S.keepIt("noteText", S.noteText) end
end)
Q.waitFor(10, 900, function() return S.idle() end, function()
    local w = RT.cw()
    if w and w._jrNote then w._jrNote:setText("") end
end)

-- ===================================================================== marks and notes on a paper map: c11-B2 (35, 40)
-- the World window, the unfolded paper's content, the map on it
function S.map()
    local w = RT.ww()
    local pop = w and w._mapPopout
    return w, pop and pop._contentPanel, w and w._worldMapPanel
end
-- a click on a tool of the row over the map: takes it up, or puts it down when it is in hand
function S.mapTool(id)
    local w, c = S.map()
    for _, z in ipairs(w._mapToolZones or {}) do
        if z.id == id and not z.isGrid then
            local x, y = S.mid(z)
            c:onMouseDown(x, y)
            c:onMouseUp(x, y)
            return
        end
    end
end
function S.mapInk(idx)
    local w, c = S.map()
    for _, z in ipairs(w._mapColorZones or {}) do
        if z.idx == idx then
            local x, y = S.mid(z)
            c:onMouseDown(x, y)
            c:onMouseUp(x, y)
            return
        end
    end
end
-- a click on the map itself, at a part of its width and height (the map hears a real click before the panel under it does)
function S.mapPress(fx, fy)
    local _, _, mp = S.map()
    local x, y = math.floor(mp:getWidth() * fx), math.floor(mp:getHeight() * fy)
    mp:onMouseDown(x, y)
    mp:onMouseUp(x, y)
end
-- this map's mark with that symbol, or its note with those words
function S.mark(id)
    local _, _, mp = S.map()
    local api = mp and ZeD.MapNotes.panelAPI(mp)
    for i = 0, (api and api:getSymbolCount() or 0) - 1 do
        local s = api:getSymbolByIndex(i)
        if ZeD.MapNotes.isMark(s) then
            if s:isText() then
                if s:getTranslatedText() == id then return s end
            elseif s:getSymbolID() == id then return s end
        end
    end
    return nil
end
-- a right-click on a mark and a press on a row of the menu it opens
function S.mapMenu(sym, name)
    if not sym then return end
    local _, _, mp = S.map()
    mp:onRightMouseDown(mp.mapAPI:worldToUIX(sym:getWorldX(), sym:getWorldY()), mp.mapAPI:worldToUIY(sym:getWorldX(), sym:getWorldY()))
    local ctx = getPlayerContextMenu(RT.pn)
    local opt = ctx and ctx:getOptionFromName(name)
    if opt and opt.onSelect then opt.onSelect(opt.target, opt.param1, opt.param2) end
    if ctx then ctx:hideAndChildren() end
end
-- the player's own marks of a paper map, read through a map of its own that is never shown (as ZeD.MapNotes.api does for
-- the world's): the list, and the symbols it was read from
function S.readMarks(item)
    local ui = {}
    ui.javaObject = UIWorldMap.new(ui)
    ui.mapAPI = ui.javaObject:getAPIv3()
    ui.mapAPI:setMapItem(item)
    local api, out = ui.mapAPI:getSymbolsAPIv2(), {}
    for i = 0, api:getSymbolCount() - 1 do
        local s = api:getSymbolByIndex(i)
        if s and s:isUserDefined() == true then
            local note = s:isText()
            out[#out + 1] = { id = tostring(note and s:getTranslatedText() or s:getSymbolID()), note = note, ink = ZeD.MapNotes.inkOf(s), x = s:getWorldX(), y = s:getWorldY() }
        end
    end
    return out, api
end
-- the paper folded away, if it is still up
function S.paperShut()
    local w = RT.ww()
    if w and w._mapPopout and w._mapPaperItem then ZeD.MapsTab.closePopout(w) end
end
S.undo[#S.undo + 1] = S.paperShut
function S.userMarks(api)
    local n = 0
    for i = 0, api:getSymbolCount() - 1 do if api:getSymbolByIndex(i):isUserDefined() == true then n = n + 1 end end
    return n
end
function S.markIn(list, id) for _, m in ipairs(list or {}) do if m.id == id then return m end end return nil end
function S.markWords(list)
    local out = {}
    for _, m in ipairs(list or {}) do out[#out + 1] = m.id .. " in ink " .. tostring(m.ink) .. " at " .. math.floor(m.x) .. "," .. math.floor(m.y) end
    return (#out == 0) and "none" or table.concat(out, "; ")
end
-- what is on the open map now: the four marks this part makes and changes
function S.mapNow()
    local out = {}
    for _, id in ipairs({ "Star", "House", "Target", "qa first words", "qa second words" }) do
        local s = S.mark(id)
        if s then out[#out + 1] = { id = id, ink = ZeD.MapNotes.inkOf(s), x = s:getWorldX(), y = s:getWorldY() } end
    end
    return out
end

Q.waitFor(5, 900, function() return S.idle() end, function()
    local it = S.it("Base.MuldraughMap")
    if not it then return end
    RT.pairOpen()
    ISInventoryPaneContextMenu.onCheckMap(it, RT.pn)
end)
Q.waitFor(20, 1000, function()
    if not S.id["Base.MuldraughMap"] then return true end
    local w, c, mp = S.map()
    return w ~= nil and c ~= nil and mp ~= nil and w._mapPaperItem ~= nil and w._mapPaperItem:getID() == S.id["Base.MuldraughMap"]
        and mp._paperItem ~= nil and mp._paperRevealed == true and mp._paperViewSet == true
end, function(ok)
    S.paper = ok and S.id["Base.MuldraughMap"] ~= nil
    if not S.paper then Q.check(false, "c11-B2 set-up: Read Map shows the paper map in ZeD's window", "no map to press on") end
end)
-- (a part of it, some frames after the one before, only while the paper is up)
function S.paperStep(n, fn)
    Q.step(n, function()
        if not S.paper then return end
        local _, c, mp = S.map()
        if not (c and mp) then
            S.paper = false
            Q.check(false, "c11-B2 set-up: the paper map stays up while it is marked", "it was put away")
            return
        end
        fn()
    end)
end
-- a star in red, a house and a target, and a note
S.paperStep(40, function() S.mapTool("star") end)
S.paperStep(10, function() S.mapInk(4) end)
S.paperStep(10, function() S.mapPress(0.3, 0.4) end)
S.paperStep(8, function() S.mapTool("house") end)
S.paperStep(8, function() S.mapPress(0.5, 0.4) end)
S.paperStep(8, function() S.mapTool("target") end)
S.paperStep(8, function() S.mapPress(0.7, 0.4) end)
S.paperStep(8, function() S.mapTool("text") end)
S.paperStep(15, function()
    local w = S.map()
    if w._mapTextEntry then w._mapTextEntry:setText("qa first words") end
end)
S.paperStep(5, function() S.mapPress(0.5, 0.7) end)
S.paperStep(8, function() S.mapTool("text") end)   -- (put down)
S.paperStep(15, function()
    local now = S.mapNow()
    local star = S.markIn(now, "Star")
    S.paper = #now == 4 and star ~= nil and star.ink == 4 and S.markIn(now, "qa first words") ~= nil
    if not S.paper then
        local w = S.map()
        Q.check(false, "c11-B2 set-up: a red star, a house, a target and a note put on the paper", S.markWords(now) .. " | in hand " .. tostring(w._mapActiveTool)
            .. ", ink " .. tostring(w._mapActiveColor) .. ", " .. #(w._mapToolZones or {}) .. " tools")
    end
end)
-- the star another color, the house gone, the note's words changed
S.paperStep(5, function() S.mapMenu(S.mark("Star"), tr("UI_ZeD_Map_ChangeColor")) end)
S.paperStep(12, function() S.mapMenu(S.mark("House"), getText("ContextMenu_Delete")) end)
S.paperStep(12, function() S.mapMenu(S.mark("qa first words"), getText("IGUI_Map_EditNote")) end)
S.paperStep(15, function()
    local w = S.map()
    if w._mapTextEntry then w._mapTextEntry:setText("qa second words") end
end)
S.paperStep(5, function() S.mapPress(0.5, 0.7) end)
S.paperStep(15, function()
    local now = S.mapNow()
    local star = S.markIn(now, "Star")
    S.paper = #now == 3 and star ~= nil and star.ink == 1 and S.markIn(now, "Target") ~= nil and S.markIn(now, "qa second words") ~= nil
    if not S.paper then Q.check(false, "c11-B2 set-up: the star recolored, the house erased, the note's words changed", S.markWords(now)) end
    S.paperShut()
end)
Q.step(5, function() S.paperShut() end)   -- (a set-up that failed half way left it up)
-- What the server has: it sends the map back once, and that takes the place of this client's copy of the marks. (Once
-- only, and nothing is erased after it: the game's lists made before it no longer know the marks.)
Q.step(100, function()
    if not S.paper then return end
    local it = S.it("Base.MuldraughMap")
    local here, api = S.readMarks(it)
    S.hereMarks, S.echoApi = here, api
    S.ans.fxmap = nil
    if not S.deaf then sendClientCommand(RT.p, "ZeDQA", "fxmap", { id = it:getID() }) end
end)
Q.waitFor(10, 700, function() return not S.paper or S.deaf or (S.ans.fxmap ~= nil and S.userMarks(S.echoApi) == 0) end, function() end)
Q.step(20, function()
    if not S.paper then return end
    local come = S.ans.fxmap ~= nil and S.ans.fxmap.found == true and S.userMarks(S.echoApi) == 0
    local got = come and S.readMarks(S.it("Base.MuldraughMap")) or {}
    local words = (come and "" or "no answer from the server; ") .. "here " .. S.markWords(S.hereMarks) .. " | on the server " .. S.markWords(got)
    local star, target, note, first = S.markIn(got, "Star"), S.markIn(got, "Target"), S.markIn(got, "qa second words"), S.markIn(got, "qa first words")
    -- before: no change was ever sent, the marks stayed in this client's copy, and the server's word wiped them
    Q.check(come and star ~= nil and target ~= nil and target.ink == 4, "c11-B2 (35) marks put on a paper map are on the server's copy", words)
    Q.check(come and star ~= nil and star.ink == 1, "c11-B2 (40) a mark recolored on a paper map is on the server's copy", words)
    Q.check(come and target ~= nil and S.markIn(got, "House") == nil, "c11-B2 (40) a mark erased on a paper map is gone from the server's copy too", words)
    Q.check(come and note ~= nil and first == nil, "c11-B2 (40) a note's changed words are on the server's copy", words)
    S.keepIt("map", S.id["Base.MuldraughMap"])
end)

-- ===================================================================== Cut hair, Stop and Done: c28-B3 (29)
function S.hairNow() return tostring(RT.p:getHumanVisual():getHairModel()) end
function S.hairState() return ZeD.HairBeard.state(RT.cw()) end
function S.hairWord(style)
    local k = "IGUI_Hair_" .. tostring(style)
    local s = getText(k)
    return (s == k) and tostring(style) or s
end
-- the tab scrolled so that the Cut button stands in the upper part of the view
function S.hairScroll()
    local w = RT.cw()
    local st, sc, view = S.hairState(), w._identityScroll, w._identityGridScrollZone
    if not (st.cutRect and sc and sc.visible and view) then return end
    local maxOff = math.max(1, view.h / math.max(0.01, sc.barSizeRatio) - view.h)
    local off = math.floor(sc.scrollPos * maxOff)
    sc:setScrollPos(math.max(0, math.min(1, (off + st.cutRect.y - view.y - math.floor(view.h / 6)) / maxOff)))
end
-- the first style the scissors can cut the hair to, picked: a click on its row, or as the pad's mark picks it when it is out of view
function S.hairPick()
    local w, st, row = RT.cw(), S.hairState(), nil
    for _, r in ipairs(st.rows or {}) do if r.grp == "Cut" and r.ok then row = r; break end end
    if not row then return nil end
    if st.sel ~= row.key then
        for _, z in ipairs(st.zones or {}) do
            if z.item.kind == "row" and z.item.row.key == row.key then
                local x, y = S.mid(z)
                w._drawerPanel:onMouseDown(x, y)
                w._drawerPanel:onMouseUp(x, y)
                break
            end
        end
    end
    if st.sel ~= row.key then
        for _, e in ipairs(ZeD.HairBeard.focusables(w)) do if e.id == "hb:row:" .. row.key then e.onFocus() end end
    end
    return row
end
-- a click on the button beside Hair and Beard: what it was then (Cut, Stop, or grey)
function S.hairButton()
    local w, b = RT.cw(), S.hairState().btn
    if not b then return "not in view" end
    local was = (b.stop and "Stop") or (b.on and "Cut") or "grey"
    local x, y = S.mid(b)
    w._drawerPanel:onMouseDown(x, y)
    w._drawerPanel:onMouseUp(x, y)
    return was
end
function S.actionNow()
    local a = ISTimedActionQueue.getTimedActionQueue(RT.p).queue[1]
    return a and tostring(a.Type) or "none"
end
-- one cut begun: the style picked, then Cut pressed
function S.hairBegin()
    Q.step(12, function()
        S.row = nil
        if not S.hair then return end
        S.row = S.hairPick()
        if not S.row then S.hair = false; Q.check(false, "c28-B3 set-up: a style the scissors can cut", #(S.hairState().rows or {}) .. " rows, hair " .. S.hairNow()) end
    end)
    Q.step(10, function()
        if not S.hair then return end
        S.hairHow = S.hairButton()
        if S.hairHow ~= "Cut" then S.hair = false; Q.check(false, "c28-B3 set-up: the Cut button can be pressed", S.hairHow .. ", picked " .. tostring(S.hairState().sel)) end
    end)
end

Q.waitFor(5, 900, function() return S.idle() end, function()
    local sc = S.it("Base.Scissors")
    if not sc then return end
    S.long = RT.p:isFemale() and "Long2" or "Fabian"   -- (the style of the game's own debug row that grows the hair)
    if S.hairNow() ~= S.long then ISTimedActionQueue.add(ISCutHair:new(RT.p, S.long, sc, 10)) end
end)
Q.waitFor(5, 900, function() return not S.long or (S.idle() and S.hairNow() == S.long) end, function(ok)
    S.hair = ok and S.long ~= nil and not RT.p:isTimedActionInstant()
    if not S.hair then
        Q.check(false, "c28-B3 set-up: long hair to cut, and actions that take their time", "hair " .. S.hairNow() .. ", wanted " .. tostring(S.long) .. ", instant " .. tostring(RT.p:isTimedActionInstant()))
        return
    end
    RT.pairOpen()
end)
Q.step(20, function() if S.hair then RT.charTab("identity") end end)
Q.step(45, function()
    if not S.hair then return end
    ZeD.HairBeard.setPart(RT.cw(), "hair")
    S.hairState().readAt = nil
end)
Q.step(10, function() if S.hair then S.hairScroll() end end)

-- Stop while the cut runs
S.hairBegin()
Q.waitFor(5, 500, function() return not S.hair or (S.actionNow() == "ISCutHair" and S.hairState().busy ~= nil and S.hairState().busy.seen == true) end, function(ok)
    if not S.hair then return end
    S.cutOn = ok
    if not ok then Q.check(false, "c28-B3 set-up: the cut runs", "doing " .. S.actionNow()) end
end)
Q.step(30, function() if S.hair and S.cutOn then S.hairHow = S.hairButton() end end)
Q.step(15, function()
    if not (S.hair and S.cutOn) then return end
    local st = S.hairState()
    -- before: Stop was answered with "Done: hair is now ..." and the style he had all along
    Q.check(S.hairHow == "Stop" and st.busy == nil and st.done == nil and S.hairNow() == S.long, "c28-B3 (29) Stop while the hair is cut: the button is free and nothing is said to be done",
        "pressed " .. S.hairHow .. ", busy " .. tostring(st.busy ~= nil) .. ", says " .. tostring(st.done) .. ", hair " .. S.hairNow())
end)

-- Stop while the hat comes off, before the cut has begun
Q.waitFor(5, 600, function() return not S.hair or S.idle() end, function()
    S.hat = S.hair and S.it("Base.Hat_BaseballCap") or nil
    if S.hat then ISTimedActionQueue.add(ISWearClothing:new(RT.p, S.hat)) end
end)
Q.waitFor(10, 900, function() return not S.hat or (S.idle() and RT.p:getClothingItem_Head() ~= nil) end, function(ok)
    if not S.hair then return end
    S.hatOn = ok and S.hat ~= nil
    if not S.hatOn then Q.check(false, "c28-B3 set-up: a hat on his head", tostring(RT.p:getClothingItem_Head())) end
end)
S.hairBegin()
Q.step(4, function()
    if not (S.hair and S.hatOn) then return end
    S.hatDoing = S.actionNow()
    S.hairHow = S.hairButton()
end)
Q.step(12, function()
    if not (S.hair and S.hatOn) then return end
    local st = S.hairState()
    -- before: the same, "Done: hair is now ..." after a cut that never began
    Q.check(S.hatDoing == "ISUnequipAction" and S.hairHow == "Stop" and st.busy == nil and st.done == nil and S.hairNow() == S.long,
        "c28-B3 (29) Stop while the hat comes off: the button is free at once and nothing is said to be done",
        "doing " .. S.hatDoing .. ", pressed " .. S.hairHow .. ", busy " .. tostring(st.busy ~= nil) .. ", says " .. tostring(st.done) .. ", hair " .. S.hairNow())
end)

-- a whole cut
Q.waitFor(5, 600, function() return not S.hair or S.idle() end, function() end)
S.hairBegin()
Q.waitFor(20, 1800, function() return not S.hair or (S.hairState().busy == nil and S.idle()) end, function(ok)
    if not S.hair then return end
    local st = S.hairState()
    local want = tr("UI_ZeD_Hair_DoneHair", S.hairWord(S.row.style))
    -- before: on a server the new look comes a moment after the action's end, so the line named the old style
    Q.check(ok and st.done == want and S.hairNow() == S.row.style, "c28-B3 (29) after a cut the green line names the new style",
        "says " .. tostring(st.done) .. ", wanted " .. want .. ", hair " .. S.hairNow())
end)
S.server("fxhair", function() return S.hair and S.row and {} or nil end, function(a) return a.hair == S.row.style end, function(a)
    if S.hairNow() == S.row.style then S.keepIt("hair", S.row.style) end
    if not (a and a.hair == S.row.style) then Q.check(false, "c28-B3 set-up: the server has the new hair", "wanted " .. tostring(S.row.style) .. ", the server has " .. tostring(a and a.hair)) end
end)

-- ===================================================================== the chat line: c25-B2, c25-S1, c25-B1 (61), c25-B5
local C, jd = ZeD.Chat, { id = -1, player = RT.pn }   -- (jd: a pad that is not there; its number says so and nothing is read from it)
-- how many lines of the chat hold these words
function S.said(text)
    local n = 0
    for _, ln in ipairs(C.lines) do if string.find(tostring(ln.text), text, 1, true) then n = n + 1 end end
    return n
end
S.undo[#S.undo + 1] = function()
    local k = ZeD.Keyboard and ZeD.Keyboard.instance
    if k and k:isVisible() then k:hide() end
    setPlayerButtonsActive(RT.pn, true)
    setJoypadIgnoreAim(RT.pn, false)
    setJoypadIgnoreAimUntilCentered(RT.pn, false)
    if S.realKeys then doKeyPress = S.realKeys; S.realKeys = nil end
    doKeyPress(true)
    local w = C.win
    if w then
        w.isMouseOver = nil
        w.input:setText("")
        w:close()
    end
    -- (a chat window that was pinned when the script came is pinned again)
    if S.chatPinned then
        S.chatPinned = nil
        w = C.open(false)
        if w then w:setPinned(true) end
    end
end
Q.waitFor(5, 600, function() return S.idle() end, function() RT.pairShut() end)
Q.step(20, function()
    local w = C.open(false)
    if w and w.pinned then
        S.chatPinned = true
        w:close()
        w = C.open(false)
    end
    S.chat = w ~= nil and w:getIsVisible() == true
    if not S.chat then Q.check(false, "c25 set-up: ZeD's chat window opens", tostring(w)); return end
    C.tab, C.keep = "general", nil
end)

-- the pointer rests on the pin, then presses it (the real pointer cannot be moved: what the window asks of it is stood in for)
Q.step(25, function()
    if not S.chat then return end
    local w = C.win
    local r = w:pinRect()
    if not r then Q.check(false, "c25-B2 set-up: the chat window has a pin", "none"); return end
    local mx, my = w:getAbsoluteX() + r.x + math.floor(r.w / 2), w:getAbsoluteY() + r.y + math.floor(r.h / 2)
    local held, loose, pinned, words, after = false, nil, nil, nil, nil
    local function press()
        held = true
        w:update()
        held = false
        w:update()
    end
    w.isMouseOver = function() return true end
    local ok, err = pcall(S.with, { getMouseX = function() return mx end, getMouseY = function() return my end,
        isMouseButtonDown = function(b) return held and b == 0 end }, function()
        w:update()
        loose = w._updHelp
        press()
        pinned = w.pinned
        w:update()
        words = w._updHelp
        press()
        after = w.pinned
    end)
    w.isMouseOver = nil
    if not ok then error(err, 0) end
    -- before: the help line had the words of the other windows' pin ("rolls up ..."), a function of ZeD's own having taken the
    -- place of the one with the chat's words
    Q.check(loose == tr("UI_ZeD_Chat_HelpPin") and pinned == true and words == tr("UI_ZeD_Chat_HelpUnpin") and after ~= true,
        "c25-B2 the chat window's pin says what it does here", "loose: " .. tostring(loose) .. " | pinned " .. tostring(pinned) .. ": " .. tostring(words) .. " | pressed again: " .. tostring(after))
end)

-- before: the tabs' list was made again on every drawn frame, and with it the server's factions were walked
S.count("c25-S1", function() return S.chat == true and C.win ~= nil end, function()
    local realT, realF, inside = C.tabsShown, Faction.getPlayerFaction, 0
    S.asked = 0
    C.tabsShown = function(p)
        inside = inside + 1
        local ok, r = pcall(realT, p)
        inside = inside - 1
        if not ok then error(r, 0) end
        return r
    end
    Faction.getPlayerFaction = function(p)
        if inside > 0 then S.asked = S.asked + 1 end
        return realF(p)
    end
    return function() C.tabsShown = realT; Faction.getPlayerFaction = realF end
end, function(frames)
    Q.check(S.asked >= 1 and S.asked * 3 <= frames, "c25-S1 the open chat window does not walk the factions on every frame", S.asked .. " times in " .. frames .. " frames")
end)

-- the pad: A on the line to type in opens the keyboard; its keys; Accept sends
function S.kbOpen()
    local w = C.win
    w.input:setText("")
    w.zone = "input"
    jd.focus, jd.lastfocus = w, w
    w:onJoypadDown(Joypad.AButton, jd)
end
function S.kbUp()
    local k = ZeD.Keyboard and ZeD.Keyboard.instance
    return k ~= nil and C.win ~= nil and k:isVisible() == true and k.textEntryBox == C.win.input
end
-- the keys along g h j: which of them are pressed
function S.kbType(h)
    local k = ZeD.Keyboard.instance
    k:onJoypadDown(Joypad.AButton, jd)
    k:onJoypadDirRight()
    if h then k:onJoypadDown(Joypad.AButton, jd) end
    k:onJoypadDirRight()
    k:onJoypadDown(Joypad.AButton, jd)
end
Q.step(5, function() if S.chat then S.kbOpen() end end)
Q.step(10, function()
    if not S.chat then return end
    S.kb = S.kbUp()
    if not S.kb then Q.check(false, "c25-B1 set-up: A on the line opens the controller's keyboard", tostring(ZeD.Keyboard and ZeD.Keyboard.instance)); return end
    S.kbType(true)
end)
Q.waitFor(10, 400, function() return not S.kb or C.win.input:getText() == "ghj" end, function(ok)
    if not S.kb then return end
    if not ok then
        S.kb = false
        Q.check(false, "c25-B1 set-up: g, h and j typed with the pad's keys", "the line reads \"" .. tostring(C.win.input:getText()) .. "\"")
        ZeD.Keyboard.instance:hide()
        return
    end
    S.n0 = S.said("ghj")
    local k = ZeD.Keyboard.instance
    for i = 1, 7 do k:onJoypadDirRight() end   -- (the row's last key: Accept)
    k:onJoypadDown(Joypad.AButton, jd)
end)
Q.waitFor(10, 600, function() return not S.kb or S.said("ghj") > S.n0 end, function(ok)
    if not S.kb then return end
    -- before: Accept only put the keyboard away; the words stayed in the line and nothing on a pad could send them
    Q.check(ok and C.win.input:getText() == "" and not S.kbUp(), "c25-B1 (61) Accept on the controller's keyboard sends the chat line",
        "lines with it " .. S.n0 .. " then " .. S.said("ghj") .. ", the line reads \"" .. tostring(C.win.input:getText()) .. "\", keyboard up " .. tostring(S.kbUp()))
    if S.kbUp() then ZeD.Keyboard.instance:hide() end
end)
-- its Back key, and B: put away, nothing sent, the words kept
Q.waitFor(10, 700, function() return not S.kb or C.slowLeft() == 0 end, function() if S.kb then S.kbOpen() end end)
Q.step(10, function() if S.kb and S.kbUp() then S.kbType(false) end end)
Q.waitFor(10, 400, function() return not S.kb or C.win.input:getText() == "gj" end, function(ok)
    if not S.kb then return end
    S.back = { typed = ok, up = S.kbUp() }
    if not S.back.up then return end
    local k = ZeD.Keyboard.instance
    k:onJoypadDirDown()
    k:onJoypadDirDown()
    for i = 1, 4 do k:onJoypadDirRight() end   -- (the last row's last key: Back)
    k:onJoypadDown(Joypad.AButton, jd)
end)
Q.step(60, function()
    if not S.kb then return end
    local b = S.back
    b.ok = b.typed and b.up and not S.kbUp() and C.win.input:getText() == "gj" and S.said("gj") == 0
    b.words = "Back: keyboard up " .. tostring(S.kbUp()) .. ", the line reads \"" .. tostring(C.win.input:getText()) .. "\", sent " .. S.said("gj")
    if S.kbUp() then ZeD.Keyboard.instance:hide() end
    S.kbOpen()
end)
Q.step(10, function() if S.kb and S.kbUp() then S.kbType(false) end end)
Q.waitFor(10, 400, function() return not S.kb or C.win.input:getText() == "gj" end, function(ok)
    if not S.kb then return end
    S.back.typed2, S.back.up2 = ok, S.kbUp()
    if not S.back.up2 then return end
    -- (B itself is down while it is pressed: the pad is not there, so that one answer is stood in for)
    S.with({ JoypadButton = setmetatable({ B = { isDown = function() return true end } }, { __index = JoypadButton }) }, function()
        ZeD.Keyboard.instance:onJoypadDown(Joypad.BButton, jd)
    end)
end)
Q.step(60, function()
    if not S.kb then return end
    local b = S.back
    local ok = b.typed2 and b.up2 and not S.kbUp() and C.win.input:getText() == "gj" and S.said("gj") == 0
    Q.check(b.ok and ok, "c25-B1 (61) its Back key and B put the keyboard away, send nothing and keep the words", b.words
        .. " | B: keyboard up " .. tostring(S.kbUp()) .. ", the line reads \"" .. tostring(C.win.input:getText()) .. "\", sent " .. S.said("gj"))
    if S.kbUp() then ZeD.Keyboard.instance:hide() end
    C.win.input:setText("")
    C.win.input:unfocus()
end)

-- a command sent with Send: the Enter that may have sent it is kept from the game for a moment, as after a chat line
Q.waitFor(10, 700, function() return not S.chat or (C.slowLeft() == 0 and C._keysBackIn == nil) end, function()
    if not S.chat then return end
    local w = C.win
    S.keys = {}
    w.input:setText("/players")
    S.realKeys = doKeyPress
    doKeyPress = function(on)
        S.keys[#S.keys + 1] = on
        return S.realKeys(on)
    end
    local x, y = S.mid(w._sendRect)
    w:onMouseDown(x, y)
end)
Q.waitFor(5, 400, function() return not S.chat or #S.keys >= 2 end, function()
    if not S.chat then return end
    if S.realKeys then doKeyPress = S.realKeys; S.realKeys = nil end
    local said = {}
    for _, on in ipairs(S.keys) do said[#said + 1] = tostring(on) end
    -- before: a command left the game's keys on, so the Enter that sent it reached the game as a key
    Q.check(S.keys[1] == false and S.keys[#S.keys] == true and C.win.input:getText() == "", "c25-B5 a command from the chat line keeps its Enter from the game, as a chat line does",
        "the game's keys: " .. ((#said == 0) and "never asked" or table.concat(said, ", ")) .. "; the line reads \"" .. tostring(C.win.input:getText()) .. "\"")
end)
Q.step(5, function() if C.win then C.win.input:setText(""); C.win:close() end end)

-- ===================================================================== the console's command line: c25-B7
local DC = ZeD.DebugConsole
function S.conPress(id)
    local w = DC.win
    for _, r in ipairs(w._bandRects or {}) do
        if r.id == id then
            local x, y = S.mid(r)
            w:onMouseDown(x, y)
            w:onMouseUp(x, y)
            return true
        end
    end
    return false
end
function S.conSays() local s = DC.win._cStatus; return s and tostring(s.text) or "nothing" end
Q.step(10, function()
    S.con = DC.exists() == true
    if not S.con then Q.check(false, "c25-B7 set-up: ZeD's console is here (a client started with -debug)", "debug " .. tostring(isDebugEnabled())); return end
    S.conWas = DC.isOpen()
    DC.open()
    S.undo[#S.undo + 1] = function()
        if not S.con then return end
        S.con = false
        if DC.win and DC.win.chat then DC.win.chat:setText(""); DC.win:setPage("log") end
        if not S.conWas then DC.close() end
    end
end)
Q.step(30, function()
    if not S.con then return end
    local w = DC.win
    for _, r in ipairs(w._stripHits or {}) do
        if r.page == "cmds" then
            local x, y = S.mid(r)
            w:onMouseDown(x, y)
            w:onMouseUp(x, y)
            break
        end
    end
end)
Q.step(15, function()
    if not S.con then return end
    if DC.win.page ~= "cmds" or not DC.win.chat then
        Q.check(false, "c25-B7 set-up: the console's Commands page opens", "page " .. tostring(DC.win.page) .. ", its line " .. tostring(DC.win.chat))
        S.conSkip = true
        return
    end
    S.n1, S.n2 = S.said("Players connected"), S.said("Unknown command")
    DC.win.chat:setText("players")
end)
Q.step(10, function() if S.con and not S.conSkip then S.conHit = S.conPress("csend") end end)
Q.waitFor(10, 600, function() return not S.con or S.conSkip or S.said("Players connected") > S.n1 or S.said("Unknown command") > S.n2 end, function()
    if not S.con or S.conSkip then return end
    -- before: the line went without its slash, the server dropped its first letter and answered "Unknown command layers"
    Q.check(S.conHit and S.conSays() == tr("UI_ZeD_Console_CmdSent", "players") and DC.win.chat:getText() == "" and S.said("Players connected") > S.n1 and S.said("Unknown command") == S.n2,
        "c25-B7 a command typed without its slash reaches the server whole", "says " .. S.conSays() .. ", players lines " .. S.n1 .. " then " .. S.said("Players connected")
        .. ", unknown command lines " .. S.n2 .. " then " .. S.said("Unknown command"))
    DC.win.chat:setText("hello there")
end)
Q.step(10, function() if S.con and not S.conSkip then S.conHit = S.conPress("csend") end end)
Q.step(10, function()
    if not S.con or S.conSkip then return end
    -- before: the page said Sent and the words were gone
    Q.check(S.conHit and S.conSays() == tr("UI_ZeD_Console_CmdNotSent") and DC.win.chat:getText() == "hello there", "c25-B7 words that are no command are not sent, and stay in the line",
        "says " .. S.conSays() .. ", the line reads \"" .. tostring(DC.win.chat:getText()) .. "\"")
end)
Q.step(5, function()
    if not S.con then return end
    if DC.win.chat then DC.win.chat:setText("") end
    DC.win:setPage("log")
    if not S.conWas then DC.close() end
end)

-- ===================================================================== the server's ring: c51-B2
-- before: an account at its share took the place of its own oldest line, and the very next line of anybody else was written
-- over it
S.server("fxring", {}, function(a) return a.ok ~= nil end, function(a)
    Q.check(a ~= nil and a.ok == true and (a.marker or 0) > 0, "c51-B2 a busy account's newest line in the log outlives the next line",
        a and ("its line at " .. tostring(a.marker) .. ", the next one at " .. tostring(a.next) .. " of " .. tostring(a.n) .. ", " .. tostring(a.why or a.bad)) or "no answer")
end)

-- ===================================================================== letters: c51-B1, c30-S7, c30-B3 (28), c30-B4, c30-B1
local M, MS, TC = ZeD.Mail, ZeD.MailStore, ZeD.TicketCards
local Fo, Det = RT.focus(), ZeD.Input.Detector
S.stamp = "qa" .. tostring(ZombRand(10000, 99999))
function S.subj(words) return S.stamp .. " " .. words end
function S.letters(folder) return MS.load(M.box())[folder] end
-- the letters of this run in the Inbox
function S.mine()
    local n = 0
    for _, m in ipairs(S.letters("inbox")) do if string.find(tostring(m.subj), S.stamp, 1, true) == 1 then n = n + 1 end end
    return n
end
function S.quiet() return M.sending == nil and #(M.gotQ or {}) == 0 and #S.letters("outbox") == 0 end
function S.lettersOff()
    M.qaHold = nil
    local b = M.box()
    if not b then return end
    for _, folder in ipairs({ "inbox", "outbox", "sent" }) do
        local list = MS.load(b)[folder]
        for i = #list, 1, -1 do
            local m = list[i]
            if m and string.find(tostring(m.subj), S.stamp, 1, true) then MS.remove(b, folder, m) end
        end
    end
end
S.undo[#S.undo + 1] = S.lettersOff
S.undo[#S.undo + 1] = function() if not S.deaf then sendClientCommand(RT.p, "ZeDQA", "fxboxoff", {}) end end

-- the pad: A on the stop with this id, pressed and let go; part: the name of the flag that says this part still runs
function S.padAt(w)
    local e = w and Fo.getFocusedElement(w)
    return e and tostring(e.id) or "nothing"
end
function S.padA(part, win, zone, id, what)
    local st = {}
    Q.waitFor(8, 250, function()
        if not S[part] then return true end
        local w = win()
        if not w then return false end
        if Fo.getFocusedWindow(RT.pn) ~= w then Fo.claimFocus(w) end
        if Fo.soonPending(w) then return false end   -- (a card's own landing is still to come: it would move the pad again)
        st.ok = Fo.focusWhere(w, zone, function(e) return e.id == id end) ~= nil
        return st.ok
    end, function()
        if not S[part] then return end
        if not st.ok then
            S[part] = false
            Q.check(false, what .. " set-up: the pad finds the stop " .. id, "it is on " .. S.padAt(win()))
            return
        end
        RT.pad("A", true)
        RT.padDown(Joypad.AButton, win())
    end)
    Q.step(6, function() if st.ok then RT.pad("A", false) end end)
    Q.step(6, function() if st.ok then RT.pad("A", nil) end end)
end
function S.padOff()
    RT.pad("A", nil)
    Fo.releaseFocus(RT.pn)
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
end
S.undo[#S.undo + 1] = S.padOff
-- every open card of a tab put away
function S.cardsOff(win, st)
    for _ = 1, 6 do if st and st.card then TC.back(win, st) end end
end
S.undo[#S.undo + 1] = function()
    local cw, ww = RT.cw(), RT.ww()
    if cw then S.cardsOff(cw, cw._serverTab) end
    if ww then S.cardsOff(ww, ww._adminTab) end
end
function S.srv() local w = RT.cw(); return w and w._serverTab end
function S.card() local st = S.srv(); return st and st.card or {} end

Q.waitFor(10, 4200, function() return M.live() and M.state == "on" and M.box() ~= nil end, function(ok)
    S.mail = ok
    if not ok then Q.check(false, "c30 set-up: the server keeps mail and this client dialed in", "keeps mail " .. tostring(M.live()) .. ", dial-in " .. tostring(M.state) .. " " .. tostring(M.why)) end
end)
S.server("nolimits", {}, function(a) return a.ok == true end, function(a) Q.say("the reports' limits off: " .. tostring(a and a.ok)) end)

-- the list of mail boxes lost while a letter file is still there; two files that live in this step alone
Q.step(5, function()
    if not S.mail then return end
    local old = "ZeD mail 1\ni|7|qacarol|" .. me .. "|1|0|1|qa kept|a letter\n"
    local files = { ["ZeD_mail_1.txt"] = old }
    local kept = { io = MS.io, boxes = MS._boxes, draft = MS._draft, box = M._box }
    local n
    local ok, err = pcall(function()
        MS.io = {
            reader = function(name)
                local s = files[name]
                if not s then return nil end
                local lines, from, i = {}, 1, 0
                while true do
                    local at = string.find(s, "\n", from, true)
                    if not at then break end
                    lines[#lines + 1] = string.sub(s, from, at - 1)
                    from = at + 1
                end
                return { readLine = function() i = i + 1; return lines[i] end, close = function() end }
            end,
            writer = function(name)
                local out = {}
                return { write = function(_, s) out[#out + 1] = s end, close = function() files[name] = table.concat(out) end }
            end,
        }
        MS._boxes, M._box = nil, nil
        local b = M.box()
        n = b and b.n
    end)
    MS.io, MS._boxes, MS._draft, M._box = kept.io, kept.boxes, kept.draft, kept.box
    if not ok then error(err, 0) end
    -- before: number 1 was given out again and its file, with the letter in it, written over
    Q.check(n == 2 and files["ZeD_mail_1.txt"] == old, "c30-S7 a mail box made while the list is lost leaves the letters already there alone",
        "the new box is number " .. tostring(n) .. ", the old file " .. ((files["ZeD_mail_1.txt"] == old) and "as it was" or "written over"))
end)

-- an away player's full box: the oldest letter is from somebody else, the rest are this player's; one more is sent
S.server("fxbox", function() return S.mail and {} or nil end, function(a) return a.ok == true end, function(a)
    S.boxed = a ~= nil and a.ok == true
    if not S.boxed then
        Q.check(false, "c51-B1 set-up: an away player with a full mail box", a and tostring(a.why or a.bad) or "no answer")
        return
    end
    M.write("qabob", S.subj("to bob"), "a letter")
end)
Q.waitFor(10, 900, function() return not S.boxed or S.quiet() end, function(ok)
    if not S.boxed or ok then return end
    S.boxed = false
    Q.check(false, "c51-B1 set-up: the letter to him went out", #S.letters("outbox") .. " in the Outbox, stopped by " .. tostring(M.stopped))
end)
S.server("fxboxread", function() return S.boxed and { subj = S.subj("to bob") } or nil end, function(a) return a.new == true end, function(a)
    local max = ZeD.Ml.L.INBOX_MAX
    -- before: the oldest letter went, whoever had written it, so one player could push everybody's letters out of another's box
    Q.check(a ~= nil and a.new == true and a.n == max and a.carol == 1, "c51-B1 a sender with a box full of his letters pushes out his own oldest, not somebody else's",
        a and (tostring(a.n) .. " letters of at most " .. max .. ", from somebody else " .. tostring(a.carol) .. ", the new one there " .. tostring(a.new)) or "no answer")
end)
S.server("fxboxoff", function() return S.mail and {} or nil end, function(a) return a.ok == true end, function() end)

-- three letters to himself, then the Server tab with the pad
Q.step(5, function()
    if not S.mail then return end
    for i = 1, 3 do M.write(me, S.subj("letter " .. i), "a letter of the test") end
end)
Q.waitFor(10, 1800, function() return not S.mail or (S.quiet() and S.mine() >= 3) end, function(ok)
    if not S.mail then return end
    if not ok then
        S.mail = false
        Q.check(false, "c30-B3 set-up: three letters came", S.mine() .. " in the Inbox, " .. #S.letters("outbox") .. " in the Outbox, stopped by " .. tostring(M.stopped))
        return
    end
    RT.pairOpen()
end)
Q.step(45, function()
    if not S.mail then return end
    Det.setLockedMode("gamepad")
    RT.charTab("server")
end)
Q.step(60, function() end)
S.padA("mail", RT.cw, "charTabContent", "srv:tk:ml:inbox", "c30-B3")
S.back3 = {}
-- the second letter read, B
S.padA("mail", RT.cw, "charTabContent", "tk:ml:inbox:2", "c30-B3")
Q.step(25, function()
    if not S.mail then return end
    S.back3.read = tostring(S.card().kind) .. " " .. tostring(S.card().m and S.card().m.subj)
    RT.padDown(Joypad.BButton, RT.cw())
end)
Q.step(30, function()
    if not S.mail then return end
    local at = S.padAt(RT.cw())
    -- before: Back went by the letter's own number and not its place in the list: another row, or none
    Q.check(S.back3.read == "mlread " .. S.subj("letter 2") and at == "tk:ml:inbox:2", "c30-B3 (28) B from a letter goes back to that letter's row",
        "read " .. S.back3.read .. " on row 2, back on " .. at)
end)
-- the first one read, and another comes while it is
S.padA("mail", RT.cw, "charTabContent", "tk:ml:inbox:1", "c30-B3")
Q.step(25, function()
    if not S.mail then return end
    S.back3.read = tostring(S.card().kind) .. " " .. tostring(S.card().m and S.card().m.subj)
    M.write(me, S.subj("letter 4"), "a letter of the test")
end)
Q.waitFor(10, 900, function() return not S.mail or (S.quiet() and S.mine() >= 4) end, function(ok)
    if S.mail and not ok then S.mail = false; Q.check(false, "c30-B3 set-up: a fourth letter came", S.mine() .. " in the Inbox") end
end)
Q.step(20, function() if S.mail then RT.padDown(Joypad.BButton, RT.cw()) end end)
Q.step(30, function()
    if not S.mail then return end
    local at = S.padAt(RT.cw())
    -- before: the same
    Q.check(S.back3.read == "mlread " .. S.subj("letter 3") and at == "tk:ml:inbox:2", "c30-B3 (28) B finds the row that a new letter pushed down while it was read",
        "read " .. S.back3.read .. " on row 1, back on " .. at)
end)
-- the third row's letter deleted: the pad lands on the row now in its place
S.padA("mail", RT.cw, "charTabContent", "tk:ml:inbox:3", "c30-B3")
Q.step(25, function() if S.mail then S.back3.read = tostring(S.card().kind) .. " " .. tostring(S.card().m and S.card().m.subj) end end)
S.padA("mail", RT.cw, "charTabContent", "tk:mldel", "c30-B3")
S.padA("mail", RT.cw, "charTabContent", "tk:mlyes", "c30-B3")
Q.step(30, function()
    if not S.mail then return end
    local at = S.padAt(RT.cw())
    -- before: the same
    Q.check(S.back3.read == "mlread " .. S.subj("letter 2") and S.card().kind == "mlinbox" and S.mine() == 3 and at == "tk:ml:inbox:3",
        "c30-B3 (28) after Delete the pad is on the row now in that place", "deleted " .. S.back3.read .. " on row 3, " .. S.mine() .. " left, now on " .. at .. " of " .. tostring(S.card().kind))
end)

-- the newest letter reported once
function S.footBtn(id)
    local st = S.srv()
    for _, r in ipairs(st and TC.qaState(st).footRects or {}) do if r.b.id == id then return r.b end end
    return nil
end
S.padA("mail", RT.cw, "charTabContent", "tk:ml:inbox:1", "c30-B4")
Q.step(25, function()
    if not S.mail then return end
    local b, SP = S.footBtn("mlrep"), ZeD.ServerPart
    S.rep = S.card().kind == "mlread" and b ~= nil and not b.disabled
    if not S.rep then
        Q.check(false, "c30-B4 set-up: a letter that can be reported", "card " .. tostring(S.card().kind) .. ", Report " .. (b and tostring(b.why) or "not there") .. ", reports on "
            .. tostring(SP.available()) .. " " .. tostring(SP.cm) .. ", frozen " .. tostring(SP.frozen))
    end
end)
S.padA("rep", RT.cw, "charTabContent", "tk:mlrep", "c30-B4")
S.padA("rep", RT.cw, "charTabContent", "tk:mlryes", "c30-B4")
Q.waitFor(10, 900, function() return not S.rep or TC.qaState(S.srv()).busy == nil end, function() end)
Q.step(10, function()
    if not S.rep then return end
    local b, m, t = S.footBtn("mlrep"), S.card().m, TC.qaState(S.srv())
    -- before: the mark was written and never read: Report stayed live, and each press filed one more ticket
    Q.check(b ~= nil and m ~= nil and m.reported ~= nil and b.disabled and b.why == tr("UI_ZeD_Mail_Reported", m.reported), "c30-B4 a letter reported once cannot be reported again",
        "ticket " .. tostring(m and m.reported) .. ", Report " .. (b and (b.disabled and ("grey: " .. tostring(b.why)) or "live") or "not there") .. ", the card says " .. tostring(t.flashText))
end)
Q.step(5, function() if S.mail and S.card().kind == "mlread" then RT.padDown(Joypad.BButton, RT.cw()) end end)

-- one that waits in the Outbox
Q.waitFor(20, 900, function() return not S.mail or S.quiet() end, function(ok)
    S.wait = S.mail and ok
    if not S.wait then return end
    M.qaHold = true
    M.write(me, S.subj("waiting"), "a letter that waits")
end)
Q.step(20, function() end)
S.padA("wait", RT.cw, "charTabContent", "tk:ml:outbox:1", "c30-B1")
Q.step(25, function()
    if not S.wait then return end
    local msg
    for _, it in ipairs(TC.qaState(S.srv()).items or {}) do if it.k == "msg" then msg = it end end
    -- before: the block over its words was headed "nil"
    Q.check(S.card().kind == "mlread" and msg ~= nil and msg.who == me, "c30-B1 a letter waiting in the Outbox is headed with one's own name", "headed \"" .. tostring(msg and msg.who) .. "\"")
    RT.padDown(Joypad.BButton, RT.cw())
end)
Q.step(30, function()
    if not S.wait then return end
    local at = S.padAt(RT.cw())
    -- before: an Outbox row was never found again
    Q.check(at == "tk:ml:outbox:1", "c30-B3 (28) B from a letter in the Outbox goes back to its row", "back on " .. at)
end)
Q.step(5, function()
    if M.box() then S.lettersOff() end
    if RT.cw() then S.cardsOff(RT.cw(), S.srv()) end
    S.padOff()
end)

-- ===================================================================== the belt and the admin cards: calls counted, not time
-- before (c22-S2): the belt asked the server's setting, his safety and the zone he stands in again on every drawn frame
Q.step(10, function()
    RT.pairOpen()
    Det.setLockedMode("kbm")   -- (as with the mouse: with a pad the windows ask for more on every frame. S.padOff puts it back)
end)
Q.step(40, function() S.n = 0 end)
S.count("c22-S2", function()
    local hud = ZeD.Belt.getHUD(RT.pn)
    return hud ~= nil and hud:getIsVisible()
end, function()
    local T, was = ZeD.ServerTab, ZeD.ServerTab.pvpState
    T.pvpState = function(p) S.n = S.n + 1; return was(p) end
    return function() T.pvpState = was end
end, function(frames)
    Q.check(S.n >= 1 and S.n * 3 <= frames, "c22-S2 the belt does not ask about PvP on every frame", S.n .. " times in " .. frames .. " drawn frames")
end)

-- the Admin tab, by the mouse; its stops pressed by their ids (what a click and the pad's A both come to)
function S.adm() local w = RT.ww(); return w and w._adminTab end
function S.admCard() local st = S.adm(); return st and st.card or {} end
function S.admPress(part, id, what)
    local hit
    Q.waitFor(8, 250, function()
        if not S[part] then return true end
        local w = RT.ww()
        for _, e in ipairs(w and ZeD.AdminTab.buildFocusables(w) or {}) do if e.id == id then hit = e; return true end end
        return false
    end, function()
        if not S[part] then return end
        if not hit then
            S[part] = false
            Q.check(false, what .. " set-up: the Admin tab has the stop " .. id, "tab " .. tostring(RT.ww() and RT.ww()._activeTab) .. ", card " .. tostring(S.admCard().kind))
            return
        end
        hit.onActivate(RT.ww())
    end)
end
-- the card of this kind up, else the part's checks are left out with one that fails
function S.admUp(part, kind, what, more)
    Q.waitFor(8, 250, function() return not S[part] or (S.admCard().kind == kind and (more == nil or more())) end, function(ok)
        if not S[part] or ok then return end
        S[part] = false
        Q.check(false, what .. " set-up: the card opens", "card " .. tostring(S.admCard().kind) .. ", its line: " .. tostring(ZeD.TicketCards.qaState(S.adm()).flashText))
    end)
end
function S.admHome() Q.step(5, function() if S.adm() then S.cardsOff(RT.ww(), S.adm()) end end) end
function S.admFoot(id)
    for _, r in ipairs(ZeD.TicketCards.qaState(S.adm()).footRects or {}) do if r.b.id == id then return r.b end end
    return nil
end

Q.step(5, function()
    S.admin = RT.worldTab("admin")
    if not S.admin then Q.check(false, "c01-S1 set-up: the World window has the Admin tab", table.concat(RT.tabs(RT.worldStrip()), " ")) end
    S.zones, S.clim, S.extra = S.admin, S.admin, S.admin
end)
Q.waitFor(60, 400, function() return not S.admin or (S.adm() ~= nil and #(S.adm().items or {}) > 0) end, function()
    if S.adm() then S.cardsOff(RT.ww(), S.adm()) end
    S.n = 0
end)
Q.step(20, function() end)
-- before: the safehouses, the factions and the tools' rows were read and built again on every drawn frame
S.count("c01-S1", function()
    if not S.admin then return nil end
    return S.adm() ~= nil and S.adm().card == nil and S.adm().screen == nil
end, function()
    local was = ZeD.tr
    ZeD.tr = function(k, ...)
        if k == "UI_ZeD_Adm_MoreTools" then S.n = S.n + 1 end
        return was(k, ...)
    end
    return function() ZeD.tr = was end
end, function(frames)
    Q.check(S.n >= 1 and S.n * 3 <= frames, "c01-S1 the Admin tab's rows are not built again on every frame", S.n .. " times in " .. frames .. " drawn frames")
end)

-- Zone editor, Add a safe zone. The Add button is never pressed
S.admPress("zones", "adm:b:more:zones", "c22-B3")
S.admUp("zones", "zones", "c22-B3")
S.admPress("zones", "tk:zaddsafe", "c22-B3")
S.admUp("zones", "zones", "c22-B3", function()
    local D, sc = ZeD.TicketCards._D, ZeD.TicketCards.qaState(S.adm()).scroll
    if S.admCard().add ~= "safe" then return false end
    if D.fieldOf(RT.ww(), "zowner") == nil and sc and sc.visible then sc:setScrollPos(1) end   -- (a box is made when it is drawn)
    return D.fieldOf(RT.ww(), "zowner") ~= nil and D.fieldText(RT.ww(), "zname") ~= ""
end)
Q.step(5, function()
    if not S.zones then return end
    ZeD.TicketCards._D.setField(RT.ww(), "zowner", me)
    -- (the corners as Corner here and Other corner here give them, three steps apart in one line)
    local x, y = math.floor(RT.p:getX()), math.floor(RT.p:getY())
    ZeD.AdminZones.qaArea(S.adm(), x, y, x, y + 3)
end)
Q.step(15, function()
    if not S.zones then return end
    local b = S.admFoot("zadd")
    -- before: the area was measured as the other kind of zone is, and Add zone was live where the game's own window is gray
    Q.check(b ~= nil and b.disabled == true and b.why == tr("UI_ZeD_Adm_ZoneTooSmall"), "c22-B3 a safe zone one tile wide is too small, as in the game's own window",
        "Add zone " .. (b and (b.disabled and ("gray: " .. tostring(b.why)) or "live") or "not there"))
    local x, y = math.floor(RT.p:getX()), math.floor(RT.p:getY())
    ZeD.AdminZones.qaArea(S.adm(), x - 5, y - 5, x + 5, y + 5)
    S.n = 0
end)
Q.step(15, function() end)
-- before: every safehouse was read two or three times over on every drawn frame while a zone was being added
S.count("c22-S3", function()
    if not S.zones then return nil end
    return S.admCard().add == "safe" and S.admCard().area ~= nil
end, function()
    local was = SafeHouse.getSafehouseList
    SafeHouse.getSafehouseList = function() S.n = S.n + 1; return was() end
    return function() SafeHouse.getSafehouseList = was end
end, function(frames)
    Q.check(S.n >= 1 and S.n * 3 <= frames, "c22-S3 adding a safe zone does not read every safehouse on every frame", S.n .. " times in " .. frames .. " drawn frames")
end)
Q.step(5, function()
    if S.zones and S.admCard().add then ZeD.TicketCards._D.setField(RT.ww(), "zowner", "") end   -- (or the card keeps his name for next time)
end)
S.admPress("zones", "tk:zcancel", "c22-S3")
S.admHome()

-- the climate card: nothing is applied
S.admPress("clim", "adm:b:more:climate", "c21-S4")
S.admUp("clim", "climate", "c21-S4")
Q.waitFor(10, 600, function()
    if not S.clim then return true end
    local it, v = nil, S.slide or { f = 0, new = 0 }
    for _, x in ipairs(ZeD.TicketCards.qaState(S.adm()).items or {}) do if x.k == "aslide" and x.dn and x.dn.run then it = x; break end end
    if not it then return false end
    if v.it == it then
        v.f = v.f + 1
        if v.run ~= it.dn.run then v.new = v.new + 1 end
    end
    v.it, v.run = it, it.dn.run
    S.slide = v
    return v.f >= 40
end, function(ok)
    if not S.clim then return end
    -- before: each slider's two buttons got new functions on every drawn frame
    Q.check(ok and S.slide.new == 0, "c21-S4 a slider's buttons on the climate card keep their functions from frame to frame",
        S.slide and (S.slide.new .. " new ones in " .. S.slide.f .. " frames") or "no slider on the card")
end)
S.admHome()

-- the server extras: nothing is saved
S.admPress("extra", "adm:tk:sum:extras", "c28-S7")
S.admUp("extra", "extras", "c28-S7")
Q.step(20, function() S.n = 0 end)
-- before: the card made five new tables of default settings two or three times on every drawn frame, for their names alone
S.count("c28-S7", function()
    if not S.extra then return nil end
    return S.admCard().kind == "extras" and ZeD.Extras.set ~= nil
end, function()
    local X, was = ZeD.Ex, ZeD.Ex.defaults
    X.defaults = function() S.n = S.n + 1; return was() end
    return function() X.defaults = was end
end, function(frames)
    Q.check(S.n * 3 <= frames, "c28-S7 the open extras card does not make the default settings again on every frame", S.n .. " times in " .. frames .. " drawn frames")
end)
S.admHome()
Q.step(5, function() S.padOff() end)

-- ===================================================================== a trade's list: c41-S1
-- (a trade with himself: the card opens as it does for two, nothing goes on the offer and nothing is sent)
local TR = ZeD.Trade
S.undo[#S.undo + 1] = function() local s = TR.get(RT.p); if s then s:finish() end end
Q.step(10, function()
    S.trade = TR.open(RT.p, RT.p, false) == true and TR.get(RT.p) ~= nil
    if not S.trade then Q.check(false, "c41-S1 set-up: the trade card opens", "can open " .. tostring(TR.canOpen(RT.p))) end
    S.n = 0
end)
Q.step(40, function() end)
S.count("c41-S1", function()
    if not S.trade then return nil end
    return TR.get(RT.p) ~= nil
end, function()
    local s = TR.get(RT.p)
    s.rebuild = function(self) S.n = S.n + 1; return TR.Session.rebuild(self) end
    return function() s.rebuild = nil end
end, function(frames)
    -- before: the whole main inventory was gone through again four times a second, changed or not
    Q.check(S.n >= 1 and S.n <= 6, "c41-S1 a trade card left alone goes through the inventory about once a second", S.n .. " times in 3 seconds (" .. frames .. " drawn frames)")
end, 3000)
Q.step(5, function() local s = TR.get(RT.p); if s then s:finish() end end)

-- ===================================================================== the bait of a catch: c07-B1 (41)
-- (no water here: the landing's own function is run on a stand-in line with nothing on the hook, then the server takes the
-- bait off as it does after a catch, with the game's own word for it)
local L = ZeD.FishingLog
Q.step(20, function()
    local rod = S.it("Base.FishingRod")
    local P = Fishing.States.PickupFish
    S.fish = rod ~= nil and rod:getContainer() == RT.p:getInventory() and P._zedOrigStart ~= nil
    if not S.fish then
        Q.check(false, "c07-B1 set-up: a rod in the inventory and ZeD's note of each landing", "rod " .. tostring(rod) .. ", the note in place " .. tostring(P._zedOrigStart ~= nil))
        return
    end
    local md = RT.p:getModData()
    local kept = md[L.KEY]
    S.undo[#S.undo + 1] = function() if not S.fishBack then S.fishBack = true; md[L.KEY] = kept end end
    md[L.KEY] = nil
    rod:getModData().fishing_Lure = "Base.Worm"
    local x, y = RT.p:getX(), RT.p:getY()
    local hook = { lure = "Base.Worm", getX = function() return x end, getY = function() return y end, grabFish = function() return nil end }
    P.start({ manager = { player = RT.p, tensionUI = { setVisible = function() end }, changeState = function() end,
        fishingRod = { rodItem = rod, consumeLure = function() end, bobber = hook } } })
    S.trip0 = L.data(RT.p).trip ~= nil
end)
S.server("fxbait", function() return S.fish and { id = S.id["Base.FishingRod"] } or nil end, function(a) return a.found ~= nil end, function(a)
    S.bare = a and (a.bad or (a.found and a.bare))
end, 1)
Q.waitFor(5, 400, function()
    if not S.fish then return true end
    local tr0 = L.data(RT.p).trip
    return tr0 ~= nil and tr0.baits["Base.Worm"] ~= nil
end, function()
    if not S.fish then return end
    local tr0 = L.data(RT.p).trip
    local n = tr0 and tr0.baits["Base.Worm"]
    -- before: the client looked at the hook at once, a moment before the server's word: the bait was never counted
    Q.check(S.trip0 and n == 1, "c07-B1 (41) the bait a catch used up is counted on this trip", "counted " .. tostring(n) .. ", the landing noted " .. tostring(S.trip0)
        .. ", the server took it off: " .. tostring(S.bare) .. ", on the hook here now: " .. tostring(S.it("Base.FishingRod"):getModData().fishing_Lure))
end)

-- ===================================================================== what the second script reads, then the put-back
S.server("fxkeep", function() return S.keep end, function(a) return a.ok == true end, function(a)
    local names = {}
    for _, k in ipairs({ "watch", "note", "map", "hair" }) do if S.keep[k] ~= nil then names[#names + 1] = k end end
    Q.check(a ~= nil and a.ok == true, "set-up: the server keeps what the second script reads", "kept: " .. table.concat(names, ", ") .. (a and a.bad and (", " .. tostring(a.bad)) or ""))
end)

Q.mark()
Q.step(5, function()
    for i = #S.undo, 1, -1 do
        local ok, err = pcall(S.undo[i])
        if not ok then Q.say("put-back " .. i .. ": " .. tostring(err)) end
    end
    Events.OnServerCommand.Remove(S.onAnswer)
    RT.pairShut()
end)
Q.step(20, function() end)
Q.start()
