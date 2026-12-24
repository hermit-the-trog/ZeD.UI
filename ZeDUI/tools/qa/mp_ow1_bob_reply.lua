-- ZeDUI/tools/qa/mp_ow1_bob_reply.lua  (Dec 23 2026, QA; tag mp_o1br): punch 113, on bob's game, after rt_kit.lua and
-- mp_ow1_kit.lua: the admin's reply came down with his own letter quoted in it, and he opens it by clicks (the window's own
-- mouse handlers). Picture: zqa_ow1_reply_read (bob's folder): the answer on top, "bob wrote:" and the marked lines under it.
-- Then the letters of this list go out of his mail, which is kept on this computer from run to run.
if not (RT and OW1) then error("mp_ow1_bob_reply: rt_kit.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1br", 90000, true)
local Q = H.Q
local Ml, MS = ZeD.Mail, ZeD.MailStore
local P = { SUBJ = "qa ow1 long letter" }
function P.box(folder) local b = Ml.box(); return b and MS.load(b)[folder] or {} end
H.part("the reply")
H.waitFor(5, 2500, function()
    for i, m in ipairs(P.box("inbox")) do if m.from == K.ADMIN and m.subj == "Re: " .. P.SUBJ then P.m, P.i = m, i; return true end end
    return false
end, function(ok) if not Q.check(ok, "the admin's reply came down to bob", #P.box("inbox") .. " letters, mail " .. tostring(Ml.state)) then H.ok = false end end)
H.step(5, function()
    local text = tostring(P.m.text)
    local a = string.find(text, "qa ow1 the corn is noted.", 1, true)
    local b = string.find(text, ZeD.tr("UI_ZeD_Mail_Wrote", K.BOB), 1, true)
    local c = string.find(text, "\n> Dear admin, this one is long.\n> Line 1:", 1, true)
    Q.check(a == 1 and b ~= nil and c ~= nil and b > a and c > b, "it holds the answer first and his own letter quoted under it", #text .. " characters: answer at " .. tostring(a) .. ", who wrote at "
        .. tostring(b) .. ", the quote at " .. tostring(c))
end)
K.open(H, "server")
K.tap(H, "server", "ml:inbox", "the Mail row")
K.waitCard(H, "server", "mlinbox", "the Inbox")
K.tap(H, "server", function(id) return id == "ml:inbox:" .. tostring(P.i) end, "the reply in the Inbox")
K.waitCard(H, "server", "mlread", "the reply", function(card, t)
    local it = nil
    for _, i in ipairs(t.items) do if i.k == "msg" then it = i end end
    Q.check(card.m == P.m and it ~= nil and it.text == P.m.text, "opened from the Inbox, the reply shows whole", tostring(it and #tostring(it.text)) .. " of " .. #tostring(P.m.text) .. " characters")
end)
H.step(30, function() K.pic("reply_read") end)
H.step(90, function() end)
H.finish(function()
    local _, st = K.side("server")
    for _ = 1, 4 do if st and st.card then ZeD.TicketCards.back(RT.cw(), st) end end
    local b, left = Ml.box(), 0
    if not b then return end
    for _, folder in ipairs({ "inbox", "sent", "outbox" }) do
        for i = #P.box(folder), 1, -1 do
            local m = P.box(folder)[i]
            if string.find(tostring(m.subj), P.SUBJ, 1, true) then MS.remove(b, folder, m) end
        end
        for _, m in ipairs(P.box(folder)) do if string.find(tostring(m.subj), P.SUBJ, 1, true) then left = left + 1 end end
    end
    Q.check(left == 0, "put back: the letters of this list are out of his mail", left .. " left")
end)
