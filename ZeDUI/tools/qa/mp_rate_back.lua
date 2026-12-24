-- ZeDUI/tools/qa/mp_rate_back.lua  (Dec 23 2026, QA; tag mp_rbk): on the admin's client, the last script of mp_left.txt
-- (punch 341, rate-1): everything the other scripts left on the server is put back. After rt_kit.lua and mp_rate_rules.lua,
-- whose global ZEDQA_RATE_A holds what stood on the rules card before.
-- It writes the rules, the message and the two ticks back as they were, deletes the second player's ticket from the staff's
-- list (the game's own row goes with it), takes his four letters out of the admin's Inbox and looks that he is not muted.
-- Safe to run on its own a second time.
-- Every check is a put-back: nothing of ZeD's is judged here.
if not RT then error("mp_rate_back: rt_kit.lua first") end
if not isClient() then error("mp_rate_back: this one is for the test server") end
local Q = RT.make("mp_rbk")
Q.maySkip = {}
Q.maxMs = 110000
local S, Cm, K = ZeD.ServerPart, ZeD.Community, ZeD.Tickets
local G = ZEDQA_RATE_A or {}
local WHO, WORDS = "bob", "qa rate one"        -- (the first words of the ticket mp_rate.lua sends)
local P = {}
local T = {}

function P.edit() return Cm.view and Cm.view.edit or nil end
function P.same()
    local v, e, b = Cm.view, P.edit(), G.before
    if not (v and e and b) then return false end
    if (e.ask == true) ~= b.ask or (e.reask == true) ~= b.reask or (v.motd or "") ~= b.motd or (v.appeal or "") ~= b.appeal then return false end
    if (v.rules and v.rules.n or 0) ~= b.rules.n then return false end
    for i = 1, b.rules.n do if v.rules[i].text ~= b.rules[i].text then return false end end
    return true
end
function P.words()
    local v, e = Cm.view, P.edit()
    if not (v and e) then return "no view for staff" end
    return tostring(v.rules and v.rules.n) .. " rules, ask " .. tostring(e.ask) .. ", again " .. tostring(e.reask)
end

-- ===================================================================== the rules
P.st = { n = 0 }
Q.waitFor(5, 2000, function()
    local st = P.st
    if st.ok or not G.before then return true end
    local t = getTimestampMs()
    if st.busy or (st.again and t < st.again) then return false end
    if not P.edit() then return false end
    if st.n >= 5 then return true end
    st.n, st.busy = st.n + 1, true
    local b = G.before
    Cm.save({ motd = b.motd, appeal = b.appeal, ask = b.ask, reask = b.reask, base = P.edit().base, rules = b.rules }, function(a)
        st.busy, st.ans = nil, a
        st.ok = a.ok == true
        st.again = getTimestampMs() + 3500
        if a.err == "stale" then Cm.get() end
    end)
    return false
end, function()
    local a = P.st.ans
    Q.check(P.st.ok == true, "put back: the rules card is saved as it was", (G.before and "" or "nothing was kept to put back; ") .. (a and ("ok " .. tostring(a.ok) .. ", " .. tostring(a.err)) or "no answer")
        .. ", " .. P.st.n .. " tries")
end)
Q.waitFor(5, 900, P.same, function(ok)
    Q.check(ok, "put back: the rules, the message and the ticks read as before the run", P.words())
    if ok then G.before = nil; G.done = true end
end)

-- ===================================================================== his ticket
Q.step(5, function() if S.available() then K.openQueue({ status = "All", newest = true, page = 1 }) end end)
-- (the staff's list, and the game's own list read against it, so the record knows its row in the game. By the clock, not by
-- frames: with the game's list still out after fifteen seconds the ticket is deleted without it, and ZeD takes the row out later)
Q.waitFor(5, 1200, function()
    T.from = T.from or getTimestampMs()
    for _, row in ipairs(K.queue and K.queue.rows or {}) do
        if row.author == WHO and string.find(tostring(row.first), WORDS, 1, true) == 1 then T.id = row.id end
    end
    if getTimestampMs() - T.from >= 15000 then return true end
    return T.id ~= nil and K.list ~= nil and K.sync == nil and not K.wantSync
end, function()
    -- (with no list at all nobody can say that nothing is left)
    Q.check(K.queue ~= nil and K.queue.rows ~= nil, "put back: the staff's list of tickets came", tostring(K.queue and K.queue.n) .. " on it")
    if not T.id then
        Q.say("NOTE no ticket of his stands on the staff's list: nothing to delete")
        return
    end
    K.openCard(T.id)
end)
Q.waitFor(5, 700, function() return T.id == nil or (K.card ~= nil and K.card.id == T.id) end, function()
    if not T.id then return end
    T.game = K.card and K.card.gameId or nil
    K.delete(T.id, function(a) T.ans = a end)
end)
Q.waitFor(5, 900, function() return T.id == nil or T.ans ~= nil end, function()
    if not T.id then return end
    Q.check(T.ans ~= nil and T.ans.ok == true, "put back: the ticket he sent is deleted", "ticket " .. tostring(T.id) .. ", its row in the game " .. tostring(T.game) .. ", "
        .. (T.ans and ("ok " .. tostring(T.ans.ok) .. ", " .. tostring(T.ans.err)) or "no answer"))
end)
-- (the game's row goes a moment later, with the next read of its list)
Q.waitMs(5000)
Q.step(5, function() K.closeCard(); K.closeQueue() end)

-- ===================================================================== his letters, in the admin's own mail
Q.step(5, function()
    local MS, box = ZeD.MailStore, ZeD.Mail.box()
    if not box then return end
    local function mine(m) return string.find(tostring(m.subj), "qa rate letter", 1, true) == 1 end
    local d, n = MS.load(box), 0
    for i = #d.inbox, 1, -1 do
        local m = d.inbox[i]
        if mine(m) then MS.remove(box, "inbox", m); n = n + 1 end
    end
    local left = 0
    for _, m in ipairs(MS.load(box).inbox) do if mine(m) then left = left + 1 end end
    Q.check(left == 0, "put back: none of his letters stays in the admin's Inbox", n .. " taken out")
end)

-- ===================================================================== and he may speak
Q.step(5, function()
    Q.check(not ZeD.Admin.isMuted(WHO), "put back: he is not muted")
end)
Q.mark()
Q.start()
