-- ZeDUI/tools/qa/mp_queue_21.lua  (Dec 23 2026, QA; tag mp_q21): on the second player's client, punch 350: exactly 21 commands
-- of his in five seconds. The server takes twenty and drops one, and the admin's Log card then has to say "1 command dropped so
-- far" (mp_queue_log.lua, right after this one). After rt_kit.lua.
-- The command is the mail's p_got with no letter number in it, as in mp_rate_edge.lua: the one command with no limit of its own.
-- It changes nothing on the server; one that gets through is answered, one that was dropped never is, and his game gives it up
-- after ten seconds. Before the 21 the shim's ZeDQA.nolimits clears what the server counted of him, so the number starts at one.
-- What it puts back: the function it stands in for and the two test hooks that hold his game's own asking. The last thing it
-- does is one more command, answered: he leaves this script under no limit.
if not RT then error("mp_queue_21: rt_kit.lua first") end
if not isClient() then error("mp_queue_21: this one is for the test server") end
local Q = RT.make("mp_q21")
Q.maySkip = {}
Q.maxMs = 90000
local S, K, Cm = ZeD.ServerPart, ZeD.Tickets, ZeD.Community
local SEND, TAKES = 21, 20          -- (the twenty is the punch's own number, not read from the build under test)
-- the modules of ZeD's server part, as in mp_rate_edge.lua: a command to one of these counts toward the limit
local COUNTS = { ZeD = true, ZeDT = true, ZeDA = true, ZeDC = true, ZeDM = true, ZeDP = true, ZeDX = true, ZeDL = true, ZeDDash = true }
local W = { sent = {} }             -- every ZeD command his game sends, but this script's own
local B = { asks = {} }             -- the 21: one { at, done, ok, err, rid } a command
local P = {}
local function now() return getTimestampMs() end

W.realSend = _G.sendClientCommand
W.send = function(a, b, c, d)
    local module, command = b, c
    if type(a) == "string" then module, command = a, b end
    if COUNTS[tostring(module)] then
        W.lastAt = now()
        if not B.sending then W.sent[#W.sent + 1] = { cmd = tostring(command), at = W.lastAt } end
    end
    if type(a) == "string" then return W.realSend(a, b, c) end
    return W.realSend(a, b, c, d)
end
_G.sendClientCommand = W.send
W.startAt = now()
W.onCmd = function(module, command) if module == "ZeDQA" and command == "nolimits" then W.cleared = true end end
Events.OnServerCommand.Add(W.onCmd)

function P.one()
    local e = { at = now() }
    B.sending = true
    K.requestOn(ZeD.Ml.MOD, "p_got", { ids = { n = 0 } }, function(a)
        e.done, e.ok, e.err, e.rid = now(), a.ok == true, a.err, a.rid
    end)
    B.sending = nil
    return e
end
function P.others(from, to)   -- his game's own commands in that time, by name
    local out = {}
    for _, e in ipairs(W.sent) do if e.at >= from and e.at <= to then out[#out + 1] = e.cmd end end
    return #out, table.concat(out, " ")
end

Q.step(5, function()
    W.claims, W.mail = ZeD.Claims.qaHold, ZeD.Mail.qaHold
    W.held = true
    -- (his game asks for its claims every thirty seconds, and mail may move: held while the count runs)
    ZeD.Claims.qaHold, ZeD.Mail.qaHold = true, true
    Q.check(S.available() and Cm.view ~= nil and not Cm.view.ask, "set-up: he is in and has nothing to agree to", "server part " .. tostring(S.present) .. ", asked " .. tostring(Cm.view and Cm.view.ask))
end)
Q.waitFor(5, 3000, function() return now() - (W.lastAt or W.startAt) >= 6000 end, function(ok)
    B.go = ok
    if ok then sendClientCommand(RT.p, "ZeDQA", "nolimits", {}) end
end)
Q.waitFor(2, 600, function() return not B.go or W.cleared == true end, function()
    B.go = Q.check(B.go and W.cleared == true, "set-up: after six quiet seconds the server's count of him is cleared", "the last command " .. (now() - (W.lastAt or W.startAt)) .. " ms ago, cleared " .. tostring(W.cleared))
end)
-- two a drawn frame, well inside the five seconds
Q.waitFor(1, 400, function()
    if not B.go or #B.asks >= SEND then return true end
    for _ = 1, 2 do if #B.asks < SEND then B.asks[#B.asks + 1] = P.one() end end
    return #B.asks >= SEND
end, function()
    if not B.go then return end
    B.first, B.last = B.asks[1].at, B.asks[#B.asks].at
    Q.check(#B.asks == SEND and B.last - B.first < 3000, "set-up: exactly " .. SEND .. " commands went out in a moment", #B.asks .. " in " .. (B.last - B.first) .. " ms")
end)
Q.waitFor(1, 1400, function()
    if not B.go then return true end
    for _, e in ipairs(B.asks) do if not e.done then return false end end
    return true
end, function()
    if not B.go then return end
    local got, lost, other = 0, 0, 0
    for _, e in ipairs(B.asks) do
        if e.ok then got = got + 1
        elseif not e.done or (e.err == "fail" and e.rid == nil) then lost = lost + 1
        else other = other + 1 end
    end
    local n, names = P.others(B.first - 5000, B.last)
    Q.check(n <= 2, "set-up: his game sent next to nothing of its own in that time", (n > 0) and (n .. ": " .. names) or "nothing")
    -- (a command of his own game's that slipped in took one of the twenty places)
    Q.check(lost >= 1 and got <= TAKES and got >= TAKES - n and got + lost == SEND, "350: of exactly 21 commands in a moment the server takes 20 and drops one",
        got .. " answered, " .. lost .. " with no answer" .. ((other > 0) and (", " .. other .. " refused") or "") .. ", " .. n .. " of his game's own")
end)

-- ===================================================================== put back
Q.mark()
Q.step(1, function()
    if _G.sendClientCommand == W.send then _G.sendClientCommand = W.realSend end
    if W.held then ZeD.Claims.qaHold, ZeD.Mail.qaHold = W.claims, W.mail end
    Events.OnServerCommand.Remove(W.onCmd)
end)
-- (over five seconds after anything he sent, so this one can't be over the limit)
Q.waitFor(5, 900, function() return now() - (W.lastAt or W.startAt) >= 5600 end, function() B.end1 = P.one() end)
Q.waitFor(1, 800, function() return B.end1.done ~= nil end, function()
    Q.check(B.end1.ok == true, "put back: he is under no limit, the server answers him", B.end1.done and (B.end1.ok and "answered" or tostring(B.end1.err)) or "no answer")
end)
Q.start()
