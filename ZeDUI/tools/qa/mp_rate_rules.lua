-- ZeDUI/tools/qa/mp_rate_rules.lua  (Dec 23 2026, QA; tag mp_rrul): on the admin's client, before the second player joins, the
-- set-up of mp_left.txt (punch 341, rate-1: the server takes twenty commands in five seconds from one player). After rt_kit.lua.
-- It writes two rules and turns "ask at joining" on, through the call the rules card makes, so the player who joins next has
-- something to agree to. What stood there before is kept in the global ZEDQA_RATE_A for mp_rate_back.lua, the last script of
-- the list, which puts it back, and so is the time: mp_rate_log.lua counts the log's lines from here on.
-- Every check is set-up: nothing of ZeD's is judged here.
if not RT then error("mp_rate_rules: rt_kit.lua first") end
if not isClient() then error("mp_rate_rules: this one is for the test server") end
local Q = RT.make("mp_rrul")
Q.maySkip = {}
Q.maxMs = 90000
local S, Cm = ZeD.ServerPart, ZeD.Community
local G = ZEDQA_RATE_A or {}
ZEDQA_RATE_A = G
G.looks = 0
G.t0 = getTimestamp()       -- (whole seconds, as a line of the log holds its time; the server runs on this same computer)
local P = {}
local RULES = { "QA rate rule one: be kind to the other survivors.", "QA rate rule two: no griefing the farms." }

function P.edit() return Cm.view and Cm.view.edit or nil end
function P.copyRules(v)
    local r = { n = 0 }
    for i = 1, (v and v.rules and v.rules.n or 0) do
        r.n = r.n + 1
        r[r.n] = { id = v.rules[i].id, text = v.rules[i].text }
    end
    return r
end
function P.words()
    local v, e = Cm.view, P.edit()
    if not (v and e) then return "no view for staff" end
    return tostring(v.rules and v.rules.n) .. " rules, ask " .. tostring(e.ask) .. ", again " .. tostring(e.reask) .. ", save number " .. tostring(e.base)
end

Q.waitFor(5, 1400, function() return S.available() and S.cm == true and P.edit() ~= nil and P.edit().base ~= nil end, function(ok)
    P.ready = ok
    Q.check(ok, "set-up: the admin's game holds the rules card's view", P.words() .. ", server part " .. tostring(S.present))
    if not ok then return end
    local v, e = Cm.view, P.edit()
    -- (a second run in the same game keeps what the first one found)
    if not G.before then
        G.before = { motd = v.motd or "", appeal = v.appeal or "", ask = e.ask == true, reask = e.reask == true, rules = P.copyRules(v) }
    end
    P.can = Cm.canRules()
    Q.check(P.can, "set-up: the admin may write the rules")
end)

-- saved, and saved again when the server says to wait or that its save number has moved on
P.st = { n = 0 }
Q.waitFor(5, 1800, function()
    local st = P.st
    if not (P.ready and P.can) or st.ok then return true end
    local t = getTimestampMs()
    if st.busy or (st.again and t < st.again) then return false end
    if st.n >= 5 then return true end
    st.n, st.busy = st.n + 1, true
    Cm.save({ motd = G.before.motd, appeal = G.before.appeal, ask = true, reask = true, base = P.edit().base,
        rules = { n = 2, { text = RULES[1] }, { text = RULES[2] } } }, function(a)
        st.busy, st.ans = nil, a
        st.ok = a.ok == true
        st.again = getTimestampMs() + 3500
        if a.err == "stale" then Cm.get() end
    end)
    return false
end, function()
    local a = P.st.ans
    Q.check(P.st.ok == true, "set-up: two rules are saved, with the question at joining on", (a and ("ok " .. tostring(a.ok) .. ", " .. tostring(a.err)) or "no answer")
        .. ", " .. P.st.n .. " tries")
end)
Q.waitFor(5, 900, function()
    local v, e = Cm.view, P.edit()
    return v ~= nil and e ~= nil and e.ask == true and v.rules ~= nil and v.rules.n == 2 and v.rules[1].text == RULES[1]
end, function(ok)
    Q.check(ok, "set-up: the admin's view shows both rules, asked at joining", P.words())
end)
Q.mark()
Q.start()
