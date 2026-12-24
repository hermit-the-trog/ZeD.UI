-- ZeDUI/tools/qa/mp_rate_edge.lua  (Dec 23 2026, QA; tag mp_redge): on the second player's client, after mp_rate.lua (he is in
-- and has agreed): the edge of punch 341's rate-1. The server takes twenty of one player's commands in any five seconds, drops
-- what is over that with no answer, and takes them again once the five seconds have passed. After rt_kit.lua.
-- The command is the mail's p_got, with no letter number in it: the one command with no limit of its own, so whether it got
-- through depends on the general limit alone. It changes nothing on the server, and it is answered each time it gets through;
-- one that was dropped gets no answer, and his game gives it up after ten seconds (REPLY_MS in ZeD_Tickets.lua).
-- What it judges (rate-1): of 26 sent within a moment 20 are answered (ten would answer 10, no limit at all 26), and one sent
-- after five quiet seconds is answered again. Which of them were dropped is not judged: the game does not promise that
-- commands sent in one moment arrive in their order.
-- mp_left.txt runs it twice, over a minute apart, with a look at the server's log after each (mp_rate_log.lua): the server
-- writes at most one line a minute, and only the second line can say how many it had dropped.
-- What it puts back: the function it stands in for and the two test hooks that hold his game's own asking. The last thing it
-- does is that one more command, answered: he leaves this script under no limit.
if not RT then error("mp_rate_edge: rt_kit.lua first") end
if not isClient() then error("mp_rate_edge: this one is for the test server") end
local Q = RT.make("mp_redge")
Q.maySkip = {}
Q.maxMs = 150000
local S, K, Cm, Tk = ZeD.ServerPart, ZeD.Tickets, ZeD.Community, ZeD.Tk
local G = ZEDQA_RATE_B or { n = 0 }
ZEDQA_RATE_B = G
G.n = G.n + 1
local SEND, TAKES = 26, 20          -- (the twenty is the punch's own number, not read from the build under test)
-- the modules of ZeD's server part: a command to one of these counts toward the limit (Srv.modules in ZeD_ServerCore.lua and
-- the server files' own lines), one to QA's helper or another mod does not
local COUNTS = { ZeD = true, ZeDT = true, ZeDA = true, ZeDC = true, ZeDM = true, ZeDP = true, ZeDX = true, ZeDL = true, ZeDDash = true }
local W = { sent = {} }             -- every ZeD command his game sends, but this script's own
local B = { asks = {} }             -- the burst: one { at, done, ok, err, rid } a command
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
    Q.check(S.available() and Cm.view ~= nil and not Cm.view.ask, "set-up: he is in and has nothing left to agree to", "server part " .. tostring(S.present) .. ", asked " .. tostring(Cm.view and Cm.view.ask))
end)
-- six quiet seconds, so nothing sent before counts; the second time also over a minute after the first drop
Q.waitFor(5, 6000, function()
    local t = now()
    if G.at and t - G.at < 63000 then return false end
    return t - (W.lastAt or W.startAt) >= 6000
end, function(ok)
    local t = now()
    B.go = ok
    Q.check(ok, "set-up: six seconds with nothing sent before the commands go", "round " .. G.n .. ", the last " .. (t - (W.lastAt or W.startAt)) .. " ms ago"
        .. (G.at and (", the first round " .. (t - G.at) .. " ms ago") or ""))
end)
-- two a drawn frame, well inside the five seconds
Q.waitFor(1, 400, function()
    if not B.go or #B.asks >= SEND then return true end
    for _ = 1, 2 do if #B.asks < SEND then B.asks[#B.asks + 1] = P.one() end end
    return #B.asks >= SEND
end, function()
    if not B.go then return end
    B.first, B.last = B.asks[1].at, B.asks[#B.asks].at
    -- (the second round has to come over a minute after this one's first drop, by the server's clock)
    if not G.at then G.at = B.last end
    Q.check(#B.asks == SEND and B.last - B.first < 3000, "set-up: " .. SEND .. " commands went out in a moment", #B.asks .. " in " .. (B.last - B.first) .. " ms")
end)
-- the five seconds over: one more, sent while the dropped ones still wait for an answer that will not come
Q.waitFor(1, 900, function() return not B.go or now() - B.last >= 5600 end, function()
    if not B.go then return end
    B.quietFor = now() - B.last
    B.after = P.one()
end)
Q.waitFor(1, 1400, function()
    if not B.go then return true end
    for _, e in ipairs(B.asks) do if not e.done then return false end end
    return B.after.done ~= nil
end, function()
    if not B.go then return end
    local got, lost, other, where = 0, 0, 0, {}
    for i, e in ipairs(B.asks) do
        if e.ok then got = got + 1
        elseif not e.done or (e.err == "fail" and e.rid == nil) then lost = lost + 1; where[#where + 1] = tostring(i)
        else other = other + 1 end
    end
    local n, names = P.others(B.first - 5000, B.last)
    -- (one or two would not spoil the count below, which allows for them)
    Q.check(n <= 2, "set-up: his game sent next to nothing of its own in that time", (n > 0) and (n .. ": " .. names) or "nothing")
    -- (a command of his own game's that slipped in took one of the twenty places)
    Q.check(got <= TAKES and got >= TAKES - n and got + lost == SEND, "rate-1 of " .. SEND .. " commands in a moment the server takes " .. TAKES .. " and drops the rest",
        got .. " answered, " .. lost .. " with no answer" .. (other > 0 and (", " .. other .. " refused") or "") .. ((lost > 0) and (" (number " .. table.concat(where, ", ") .. ")") or ""))
    Q.check(B.after.ok == true, "rate-1 after five quiet seconds a command is answered again", "sent " .. B.quietFor .. " ms after the last: "
        .. (B.after.done and ((B.after.ok and "answered" or tostring(B.after.err)) .. " in " .. (B.after.done - B.after.at) .. " ms") or "no answer"))
end)

-- ===================================================================== put back
Q.mark()
Q.step(1, function()
    if _G.sendClientCommand == W.send then _G.sendClientCommand = W.realSend end
    if W.held then ZeD.Claims.qaHold, ZeD.Mail.qaHold = W.claims, W.mail end
end)
-- (over five seconds after anything he sent, so this one can't be over the limit)
Q.waitFor(5, 900, function() return now() - (W.lastAt or W.startAt) >= 5600 end, function() B.end1 = P.one() end)
Q.waitFor(1, 800, function() return B.end1.done ~= nil end, function()
    Q.check(B.end1.ok == true, "put back: he is under no limit, the server answers him", B.end1.done and (B.end1.ok and "answered" or tostring(B.end1.err)) or "no answer")
end)
Q.start()
