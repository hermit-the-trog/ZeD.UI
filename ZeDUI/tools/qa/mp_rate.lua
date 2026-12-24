-- ZeDUI/tools/qa/mp_rate.lua  (Dec 23 2026, QA; tag mp_rate): on the second player's client, as he joins a server whose rules
-- he has to agree to: punch 341, rate-1. The server takes twenty commands in any five seconds from one player in place of ten
-- (Tk.LIMITS.GENERAL_N; general() in ZeD_ServerCore.lua drops what is over it with no answer). His own game asks for most of
-- ten by itself as he agrees, so what he pressed in that moment got no answer and read as failed after ten seconds.
-- After rt_kit.lua, with the join screen still up (mp_rate_rules.lua on the admin's side set the rules before he joined).
-- What it does: four letters go into his Outbox first, as the desk at the main menu writes them, the way a player who wrote
-- while he was away joins: they go up one after another once he has agreed, and with them his game passes ten commands. The
-- Ask the admins card is filled in while the join screen still covers it, so that Send can be pressed inside the five
-- seconds. Then I agree is pressed where it is drawn, and Send, where it is drawn, as soon as ten commands have gone out.
-- Every command his game sends is counted at the game's own sendClientCommand, with its time.
-- (Three and a half seconds after he agreed and still short of ten, the script makes up the rest with a harmless command of
-- its own and says how many: his game leaves an ask out now and then, and with fewer than ten the press would prove nothing.)
-- What it judges (rate-1): the ticket is answered, the card says so and shuts, the ticket stands on his list, and nothing his
-- game asked for in those seconds ended without an answer. With ten commands in five seconds his press was the eleventh, and
-- each of these fails; a line of set-up says from the counted times that it would have been.
-- What it puts back: the two functions it stands in for, the letters it wrote, the field, the card, his window. If the join
-- screen could not be pressed he still agrees at the end, or the server would put him out after five minutes. The ticket is
-- deleted by mp_rate_back.lua on the admin's side.
if not RT then error("mp_rate: rt_kit.lua first") end
if not isClient() then error("mp_rate: this one is for the test server") end
local Q = RT.make("mp_rate")
Q.maySkip = {}
Q.maxMs = 200000
local S, K, Cm, Ml, MS, Tk = ZeD.ServerPart, ZeD.Tickets, ZeD.Community, ZeD.Mail, ZeD.MailStore, ZeD.Tk
local TC = ZeD.TicketCards
local D = TC._D
local tr = function(k, ...) return ZeD.tr(k, ...) end
local WORDS = "qa rate one: pressed right after the rules"   -- (mp_rate_back.lua finds the ticket by "qa rate one")
local ADMIN = "zedqa"                                        -- the account the runner's admin joins with
local LETTERS = 4
local WAIT_N = 10                                            -- what the server took before the mend
-- the modules of ZeD's server part: a command to one of these counts toward the limit (Srv.modules in ZeD_ServerCore.lua and
-- the server files' own lines), one to QA's helper or another mod does not
local COUNTS = { ZeD = true, ZeDT = true, ZeDA = true, ZeDC = true, ZeDM = true, ZeDP = true, ZeDX = true, ZeDL = true, ZeDDash = true }
local W = { sent = {}, req = {} }                            -- sent: { cmd, at }; req: { cmd, at, done, ok, err }
local R = { letters = {} }
local P = {}
local function now() return getTimestampMs() end

-- (the windows held down: they are not pinned in his game, and with the pointer anywhere they roll up)
function P.down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = now() + 600000
end
do
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) P.down(RT.cw()); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() P.down(RT.cw()); return cond() end, fn) end
end

-- ===================================================================== what his game sends
W.realSend = _G.sendClientCommand
W.send = function(a, b, c, d)
    local module, command = b, c
    if type(a) == "string" then module, command = a, b end
    if COUNTS[tostring(module)] then W.sent[#W.sent + 1] = { cmd = tostring(command), at = now() } end
    if type(a) == "string" then return W.realSend(a, b, c) end
    return W.realSend(a, b, c, d)
end
_G.sendClientCommand = W.send
W.realAsk = K.requestOn
W.ask = function(module, cmd, args, cb)
    local e = { cmd = tostring(cmd), at = now() }
    W.req[#W.req + 1] = e
    return W.realAsk(module, cmd, args, function(a)
        e.done, e.ok, e.err, e.id, e.rid = now(), a.ok == true, a.err, a.id, a.rid
        if cb then cb(a) end
    end)
end
K.requestOn = W.ask

function P.within(t, ms)      -- how many went out in the ms before t
    local n = 0
    for _, e in ipairs(W.sent) do if e.at > t - ms and e.at <= t then n = n + 1 end end
    return n
end
function P.names(from, to)    -- the commands sent from .. to, in order, each with its time after he agreed
    local out = {}
    for _, e in ipairs(W.sent) do
        if e.at >= from and e.at <= to then out[#out + 1] = e.cmd .. " " .. tostring(e.at - (R.t0 or from)) end
    end
    return #out, table.concat(out, ", ")
end
-- the server's own count, done here over the times his game sent: which of them a limit of n drops
function P.dropped(n)
    local ring, at, out = {}, 1, {}
    for i, e in ipairs(W.sent) do
        local oldest = ring[at]
        if oldest and e.at - oldest < Tk.LIMITS.GENERAL_MS then
            out[i] = true
        else
            ring[at] = e.at
            at = (at >= n) and 1 or at + 1
        end
    end
    return out
end

-- ===================================================================== what is on his screen
function P.join()
    return (RT.find(function(t) return t.Type == "ZeD_JoinWindow" and not t.done end))
end
function P.foot(t, id)        -- a card's button in its foot, as drawn
    for _, r in ipairs(t and t.footRects or {}) do if r.b.id == id then return r end end
    return nil
end
function P.tab()              -- his window, when the Server tab shows, and that tab's state
    local w = RT.cw()
    local st = w and w._serverTab
    if st and w._drawerPanel and w._activeTab == "server" then return w, st end
    return nil, nil
end
function P.ask()              -- the card's own state while Ask the admins is up
    local w, st = P.tab()
    if st and st.card and st.card.kind == "ask" then return w, st, TC.qaState(st) end
    return nil, nil, nil
end
function P.press(panel, z)    -- a click in the middle of a drawn place
    local x, y = math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2)
    panel:onMouseDown(x, y)
    panel:onMouseUp(x, y)
end

-- ===================================================================== the set-up
Q.waitFor(5, 1800, function()
    local v = Cm.view
    local win = P.join()
    return S.available() and v ~= nil and v.ask == true and win ~= nil and P.foot(TC.qaState(win.joinSt), "agree") ~= nil
end, function(ok)
    local v = Cm.view
    R.asked = ok
    Q.check(ok, "set-up: the join screen is up and asks him to agree", "server part " .. tostring(S.present) .. ", asked " .. tostring(v and v.ask) .. ", rules "
        .. tostring(v and v.rules and v.rules.n) .. ", the screen " .. tostring(P.join() ~= nil))
    Q.check(Tk.LIMITS.GENERAL_MS == 5000, "set-up: the server counts five seconds", "GENERAL_N " .. tostring(Tk.LIMITS.GENERAL_N) .. ", GENERAL_MS " .. tostring(Tk.LIMITS.GENERAL_MS))
end)
Q.step(5, function()
    local box = Ml.box()
    if box then
        R.box = box
        R.old = #MS.load(box).outbox     -- (letters an earlier run left behind go up before these)
        for i = 1, LETTERS do
            local m = MS.queue(box, ADMIN, "qa rate letter " .. i, "Written before joining, letter " .. i .. " of " .. LETTERS .. ".")
            if m then R.letters[#R.letters + 1] = m end
        end
    end
    Q.check(#R.letters == LETTERS, "set-up: " .. LETTERS .. " letters wait in his Outbox", #R.letters .. " written, " .. tostring(R.old) .. " there before, mail " .. tostring(Ml.state) .. "/" .. tostring(Ml.why))
end)
Q.step(5, function()
    local w = RT.cw()
    R.wasOpen = w ~= nil
    R.tab0 = w and w._activeTab or nil
    ZeD_CharacterWindow.openTab(0, "server")
end)
-- the list scrolled until Ask the admins is whole in view
Q.waitFor(20, 900, function()
    local w, st = P.tab()
    if not st or not st.sh then return false end
    for _, b in ipairs(st.btns or {}) do
        if b.id == "ask" and not b.disabled and b.y >= st.sy and b.y + b.h <= st.sy + st.sh then return true end
    end
    if (st.maxOff or 0) > 0 then
        for _, it in ipairs(st.items or {}) do
            if it.k == "btn" and it.id == "ask" then st.scroll:setScrollPos(math.max(0, math.min(1, (it.y - math.floor(st.sh / 3)) / st.maxOff))) end
        end
    end
    return false
end, function(ok)
    local w, st = P.tab()
    if ok then
        for _, b in ipairs(st.btns) do if b.id == "ask" then P.press(w._drawerPanel, b); break end end
    end
    Q.check(ok, "set-up: Ask the admins stands on his Server tab", "tab " .. tostring(RT.cw() and RT.cw()._activeTab) .. ", buttons " .. tostring(st and #(st.btns or {})))
end)
-- the kind picked by a click on its chip, the words put in the field (as its text box holds them once typed)
Q.waitFor(5, 600, function()
    local w, st, t = P.ask()
    for _, h in ipairs(t and t.hits or {}) do if h.c and h.c.id == "k:QUESTION" then return true end end
    return false
end, function(ok)
    local w, st, t = P.ask()
    if not ok then return end
    for _, h in ipairs(t.hits) do if h.c and h.c.id == "k:QUESTION" then P.press(w._drawerPanel, h); break end end
end)
Q.waitFor(5, 600, function()
    local w, st, t = P.ask()
    if not t then return false end
    if D.fieldInner(D.fieldOf(w, "ask")) then return true end
    if (t.listH or 0) > (t.csh or 0) then t.scroll:setScrollPos(1) end       -- (the box is made when its place is first drawn)
    return false
end, function(ok)
    local w = P.ask()
    if ok and w then D.setField(w, "ask", WORDS) end
end)
Q.waitFor(5, 300, function()
    local w, st, t = P.ask()
    local z = P.foot(t, "send")
    return z ~= nil and not z.b.disabled
end, function(ok)
    local w, st, t = P.ask()
    local z = P.foot(t, "send")
    R.ready = ok and R.asked
    Q.check(ok, "set-up: the card is filled in and its Send can be pressed", "card " .. tostring(st and st.card and st.card.kind) .. ", kind " .. tostring(t and t.ask and t.ask.kind)
        .. ", words \"" .. tostring(w and D.fieldText(w, "ask")) .. "\", Send " .. (z and (z.b.disabled and ("gray: " .. tostring(z.b.why)) or "there") or "not drawn"))
end)
-- quiet first: his last hello is old enough that the next one goes at once (S.agreed holds it back otherwise), no dial-in is
-- under way, and nothing went out for a moment
Q.waitFor(5, 4000, function()
    if not R.ready then return true end
    local t = now()
    local last = W.sent[#W.sent]
    return S.helloAt ~= nil and t - S.helloAt > 6500 and not S.helloDue and not Ml.dialAt and Ml.state ~= "dialing" and (not last or t - last.at > 1500)
end, function(ok)
    if not R.ready then return end
    Q.check(ok, "set-up: his game is quiet before he agrees", "last hello " .. tostring(S.helloAt and (now() - S.helloAt)) .. " ms ago, mail " .. tostring(Ml.state) .. "/" .. tostring(Ml.why))
end)

-- ===================================================================== I agree, then Send
Q.step(1, function()
    local win = P.join()
    local z = win and P.foot(TC.qaState(win.joinSt), "agree") or nil
    R.win = win
    R.t0 = now()
    if z then P.press(win, z) end
    R.agreed = win ~= nil and win.done == true
    Q.check(R.agreed, "set-up: I agree, pressed where it is drawn, shuts the join screen", "the screen " .. tostring(win ~= nil) .. ", its button " .. tostring(z ~= nil))
    R.ready = R.ready and R.agreed
end)
Q.waitFor(1, 400, function()
    if not R.ready then return true end
    local t = now()
    local n = P.within(t, Tk.LIMITS.GENERAL_MS)
    -- (his game was slow with a letter, or left one of its own asks out: this script makes up the ten with a harmless one, the
    -- mail's p_got with no letter in it, so the press still says something. The set-up line says how many it made up)
    if n < WAIT_N and t - R.t0 >= 3500 and not R.made then
        R.made = WAIT_N - n
        for _ = 1, R.made do K.requestOn(ZeD.Ml.MOD, "p_got", { ids = { n = 0 } }, function() end) end
        return false
    end
    -- (a moment after the tenth: the game does not promise that two commands sent together arrive in their order)
    return (n >= WAIT_N and t - W.sent[#W.sent].at >= 200) or t - R.t0 >= 4400
end, function()
    if not R.ready then return end
    local w, st, t = P.ask()
    local z = P.foot(t, "send")
    R.press = now()
    R.before = P.within(R.press, Tk.LIMITS.GENERAL_MS)
    R.beforeN, R.beforeWords = P.names(R.t0, R.press)
    local from = #W.sent + 1
    if z then P.press(w._drawerPanel, z) end
    for i = from, #W.sent do if W.sent[i].cmd == "t_new" then R.at = i end end
    for _, e in ipairs(W.req) do if e.cmd == "t_new" then R.new = e end end
    Q.check(R.at ~= nil and R.new ~= nil, "set-up: Send, pressed where it is drawn, sends the ticket", (R.press - R.t0) .. " ms after he agreed; the card "
        .. tostring(st and st.card and st.card.kind) .. ", Send " .. (z and (z.b.disabled and "gray" or "there") or "not drawn"))
    R.ready = R.at ~= nil and R.new ~= nil
end)
-- (a command with no answer reads as failed after ten seconds: REPLY_MS in ZeD_Tickets.lua)
Q.waitFor(1, 900, function() return not R.ready or R.new.done ~= nil end, function()
    if not R.ready then return end
    local e = R.new
    local w, st = P.tab()
    local t = st and TC.qaState(st)
    local ten = P.dropped(WAIT_N)
    -- (the count first: without it the answer proves nothing)
    Q.check(R.before >= WAIT_N and ten[R.at] == true, "set-up: a server that takes ten commands in five seconds would have dropped his press", R.before
        .. " went out in the five seconds before it" .. (R.made and (", " .. R.made .. " of them this script's own") or "") .. " (command and ms after he agreed): " .. R.beforeWords)
    Q.check(e.ok == true, "rate-1 what he presses right after he agrees to the rules is answered (a ticket, through Send)",
        e.done and ((e.ok and ("answered, ticket #" .. tostring(e.id)) or ("not answered: " .. tostring(e.err))) .. ", " .. (e.done - e.at) .. " ms after the press") or "no answer yet")
    local said = t and t.flashText or nil
    local want = e.ok and tr("UI_ZeD_Tk_Sent", e.id) or nil
    Q.check(want ~= nil and said == want and st.card == nil, "rate-1 the card says the ticket is sent, and shuts", "it says \"" .. tostring(said) .. "\", card "
        .. tostring(st and st.card and st.card.kind) .. (e.ok and "" or (", as failed it reads \"" .. tostring(K.errText("fail")) .. "\"")))
end)
Q.waitFor(1, 400, function()
    if not (R.ready and R.new.ok) then return true end
    for _, row in ipairs(K.mine or {}) do if row.id == R.new.id then R.row = row; return true end end
    return false
end, function()
    if not R.ready then return end
    Q.check(R.row ~= nil, "rate-1 the ticket stands on his own list", "ticket " .. tostring(R.new.id) .. ", " .. #(K.mine or {}) .. " on the list, its words \"" .. tostring(R.row and R.row.last) .. "\"")
end)

-- ===================================================================== everything his game asked for in those seconds
-- (the ones without a request number, the hello and what comes with it, can't be told apart here: the mail and the list above
-- need them, and the server's log says whether anything at all was dropped, mp_rate_log.lua)
Q.waitFor(1, 1200, function()
    if not R.ready then return true end
    if now() - R.t0 < 6500 then return false end
    for _, e in ipairs(W.req) do if e.at >= R.t0 and e.at <= R.t0 + 6000 and not e.done then return false end end
    return true
end, function()
    if not R.ready then return end
    local bad, words = 0, {}
    for _, e in ipairs(W.req) do
        if e.at >= R.t0 and e.at <= R.t0 + 6000 then
            -- (an answer that says to wait is an answer: a letter waits its two seconds so)
            local lost = not e.done or (not e.ok and e.err == "fail")
            if lost then bad = bad + 1 end
            words[#words + 1] = e.cmd .. " " .. (e.at - R.t0) .. ": " .. (e.done and (e.ok and "ok" or tostring(e.err)) or "no answer")
        end
    end
    Q.check(bad == 0 and #words > 2, "rate-1 nothing his game asked for in those seconds is left without an answer", bad .. " of " .. #words .. " lost: " .. table.concat(words, ", "))
    local n, list = P.names(R.t0, R.t0 + 4999)
    local own = 0
    for _, e in ipairs(W.sent) do
        if e.at >= R.t0 and e.at <= R.t0 + 4999 and e.cmd ~= "p_send" and e.cmd ~= "t_new" and e.cmd ~= "t_filed" and e.cmd ~= "p_got" then own = own + 1 end
    end
    local most = 0
    for _, e in ipairs(W.sent) do if e.at >= R.t0 then most = math.max(most, P.within(e.at, Tk.LIMITS.GENERAL_MS)) end end
    -- (MANUAL lines, since those are the ones the runner copies into its report; nothing to do by hand, only the figures to read)
    Q.say("MANUAL the count: his game sent " .. n .. " commands in the five seconds after he agreed, " .. own .. " of them with no letter and no ticket"
        .. (R.made and (", " .. R.made .. " made up by this script") or "") .. ": " .. list)
    Q.say("MANUAL the count: the most in any five seconds from then on is " .. most .. ", so ten would have been " .. (most > WAIT_N and "too few" or "enough")
        .. "; this build says it takes " .. tostring(Tk.LIMITS.GENERAL_N))
end)
Q.waitFor(1, 6000, function()
    if not R.ready then return true end
    if Ml.state ~= "on" then return false end
    local d = MS.load(R.box)
    for _, m in ipairs(R.letters) do
        for _, x in ipairs(d.outbox) do if x == m then return false end end
    end
    return true
end, function(ok)
    if not R.ready then return end
    local d, up = MS.load(R.box), 0
    for _, m in ipairs(R.letters) do
        for _, x in ipairs(d.sent) do if x == m then up = up + 1 end end
    end
    Q.check(ok and up == #R.letters, "rate-1 the mail dialed in and his letters went up", up .. " of " .. #R.letters .. " sent, " .. #d.outbox .. " in the Outbox, mail "
        .. tostring(Ml.state) .. "/" .. tostring(Ml.why) .. ", stopped by " .. tostring(Ml.stopped))
end)

-- ===================================================================== put back
Q.mark()
Q.step(1, function()
    -- (asked still, for a press that did not land: the server puts out who leaves the rules unanswered for five minutes)
    local win = P.join()
    if win then
        win:press("agree")
        Q.say("NOTE the join screen was still up: he agrees through its own press")
    end
end)
Q.step(30, function()
    if K.requestOn == W.ask then K.requestOn = W.realAsk end
    if _G.sendClientCommand == W.send then _G.sendClientCommand = W.realSend end
    local w, st = P.ask()
    if w then
        D.setField(w, "ask", "")
        TC.back(w, st)
    end
    if R.box then
        local d = MS.load(R.box)
        for _, m in ipairs(R.letters) do
            MS.remove(R.box, "outbox", m)
            MS.remove(R.box, "sent", m)
        end
        for i = #d.inbox, 1, -1 do     -- (one the server sent back)
            local m = d.inbox[i]
            if m.returned and string.find(tostring(m.subj), "qa rate letter", 1, true) == 1 then MS.remove(R.box, "inbox", m) end
        end
    end
end)
Q.step(5, function()
    local w = RT.cw()
    if R.wasOpen and w and R.tab0 and R.tab0 ~= "server" then RT.charTab(R.tab0)
    elseif not R.wasOpen and w then ZeD_CharacterWindow.toggle(0) end
end)
Q.start()
