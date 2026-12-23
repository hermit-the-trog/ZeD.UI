-- ZeDUI/tools/qa/fx_mpb.lua  (Dec 22 2026, QA; tag fx_mpb): IN GAME, on QA's own test server, after fx_mpa.lua has run, the game was
-- closed and has joined again with the same account (the server stays up between the two). After rt_kit.lua and
-- zedqa_pin_windows.lua, with the same QARole_more.lua in the shim. Nothing is pressed here.
-- The second of two. It asks the server for what fx_mpa.lua kept (its lines "KEEP <name>=<value>") and looks at the same things on
-- this freshly loaded client, which has only what the server had: what stayed on the first client alone is gone now.
-- What it checks: c42-B1 and 56 (the worn watch's alarm), c44-B6 and 36 (the quick note), c11-B2 and 35, 40, 74 (the marks and the
-- note on a paper map), c28-B3 and 29 (the hair).
-- What it puts back: the watch's alarm is turned off, the character is seen again. The things themselves stay: the world is
-- thrown away after the run.
if not RT then error("fx_mpb: rt_kit.lua first") end
if not isClient() then error("fx_mpb: this one is for the test server") end
local Q = RT.make("fx_mpb")
Q.maySkip = {}          -- (nothing may be skipped)
Q.maxMs = 240000        -- (past four minutes it goes to the put-back)
local S = { ans = {}, undo = {}, keep = {} }
local me = RT.p:getUsername()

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

-- ===================================================================== set-up: the helper, the character kept whole, what was kept
S.server("fxping", {}, function(a) return a.ok == true end, function(a)
    S.deaf = not (a and a.ok == true)
    Q.check(not S.deaf, "set-up: QA's helper on the server answers (QARole_more.lua beside QARole.lua, on both sides)", a and tostring(a.bad) or "no answer")
end, 12)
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
S.server("fxkept", {}, function(a) return a.bad == nil end, function(a)
    S.keep = a or {}
    local names = {}
    for _, k in ipairs({ "watch", "note", "map", "hair" }) do
        if S.keep[k] ~= nil then names[#names + 1] = k .. " " .. tostring(S.keep[k]) end
    end
    Q.check(#names == 4, "set-up: fx_mpa.lua kept the watch, the note, the map and the hair on this server", (#names == 0) and "nothing kept" or table.concat(names, ", "))
end)

-- a thing kept by its number; the first of its type when the number is another one now
function S.thing(name, ft)
    local inv, id = RT.p:getInventory(), S.keep[name]
    if id == nil then return nil end
    return inv:getItemWithIDRecursiv(id) or inv:getFirstTypeRecurse(ft)
end
S.kinds = { { "watch", "Base.WristWatch_Left_DigitalBlack" }, { "note", "Base.Notebook" }, { "map", "Base.MuldraughMap" } }
Q.waitFor(30, 700, function()
    for _, k in ipairs(S.kinds) do if S.keep[k[1]] ~= nil and S.thing(k[1], k[2]) == nil then return false end end
    return true
end, function()
    S.it = {}
    for _, k in ipairs(S.kinds) do
        S.it[k[1]] = S.thing(k[1], k[2])
        if S.keep[k[1]] ~= nil and S.it[k[1]] == nil then Q.check(false, "set-up: he still carries what fx_mpa.lua made", "no " .. k[2] .. ", kept as number " .. tostring(S.keep[k[1]])) end
    end
end)

-- ===================================================================== after the rejoin
function S.alarmWords(set, h, m) return (set and "on" or "off") .. " at " .. tostring(h) .. ":" .. tostring(m) end
-- before: the presses on the wrist changed the first client's copy alone, so the alarm was off again after a rejoin
S.server("fxwatch", function() return S.it.watch and { id = S.it.watch:getID() } or nil end, function(a) return a.found == true end, function(a)
    local it, k = S.it.watch, S.keep
    Q.check(it:isAlarmSet() and it:getHour() == k.watchH and it:getMinute() == k.watchM, "c42-B1 (56) the alarm set on the worn watch is still set after a rejoin",
        "set for " .. tostring(k.watchH) .. ":" .. tostring(k.watchM) .. ", here " .. S.alarmWords(it:isAlarmSet(), it:getHour(), it:getMinute())
        .. ", on the server " .. ((a and a.found) and S.alarmWords(a.set, a.h, a.m) or "no answer"))
    if it:isAlarmSet() then
        it:setAlarmSet(false)
        it:syncAlarmClock()
    end
end)

-- before: nothing was written with the notebook in a bag, on the client or on the server
S.server("fxnote", function() return S.it.note and { id = S.it.note:getID(), page = 1 } or nil end, function(a) return a.found == true end, function(a)
    local here = tostring(S.it.note:seePage(1))
    Q.check(here == S.keep.noteText, "c44-B6 (36) the quick note is still in the notebook after a rejoin",
        "wanted \"" .. tostring(S.keep.noteText) .. "\", here \"" .. here .. "\", on the server \"" .. tostring(a and a.text) .. "\"")
end)

-- the player's own marks of a paper map, read through a map of its own that is never shown (as fx_mpa.lua reads them)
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
            out[#out + 1] = { id = tostring(note and s:getTranslatedText() or s:getSymbolID()), ink = ZeD.MapNotes.inkOf(s), x = s:getWorldX(), y = s:getWorldY() }
        end
    end
    return out
end
function S.markIn(list, id) for _, m in ipairs(list) do if m.id == id then return m end end return nil end
Q.step(10, function()
    if not S.it.map then return end
    local list, words = S.readMarks(S.it.map), {}
    for _, m in ipairs(list) do words[#words + 1] = m.id .. " in ink " .. tostring(m.ink) .. " at " .. math.floor(m.x) .. "," .. math.floor(m.y) end
    local text = (#words == 0) and "no marks on it" or table.concat(words, "; ")
    local star, target, note = S.markIn(list, "Star"), S.markIn(list, "Target"), S.markIn(list, "qa second words")
    -- before: the marks stayed in the first client's copy, and the map came back from the server without them
    Q.check(star ~= nil and target ~= nil and target.ink == 4 and note ~= nil, "c11-B2 (35) the marks and the note put on a paper map are on it after a rejoin", text)
    -- before: the same
    Q.check(star ~= nil and star.ink == 1 and S.markIn(list, "House") == nil and note ~= nil and S.markIn(list, "qa first words") == nil,
        "c11-B2 (40) a mark's new color, a mark erased and a note's new words are so after a rejoin", text)
end)

S.server("fxhair", function() return S.keep.hair ~= nil and {} or nil end, function(a) return a.hair ~= nil end, function(a)
    local here = tostring(RT.p:getHumanVisual():getHairModel())
    Q.check(here == S.keep.hair, "c28-B3 (29) the new hair is still his after a rejoin", "cut to " .. tostring(S.keep.hair) .. ", here " .. here .. ", on the server " .. tostring(a and a.hair))
end)

Q.mark()
Q.step(5, function()
    for i = #S.undo, 1, -1 do
        local ok, err = pcall(S.undo[i])
        if not ok then Q.check(false, "end: put-back " .. i, tostring(err)) end
    end
    Events.OnServerCommand.Remove(S.onAnswer)
end)
Q.step(20, function() end)
Q.start()
