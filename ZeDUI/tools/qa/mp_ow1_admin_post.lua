-- ZeDUI/tools/qa/mp_ow1_admin_post.lua  (Dec 23 2026, QA; tag mp_o1po): on the admin's game, after mp_ow1_bob_write.lua on bob's
-- sent him a letter of nearly 2,000 characters and a ticket of nearly 1,000. After rt_kit.lua, fx_pad.lua and mp_ow1_kit.lua.
--   258   with the stand-in controller, in a short window: the letter read from its first line to its last and back up, and once more
--         from the card's back key, where the view may never jump back; the ticket's message the same on the staff's card. By
--         reading, that jump is a fault of 1.1.9 and 1.2.5, mended in punch 353 (B8): the back key's Down reads the letter on, and a
--         step before its end the focus moved onto the letter itself, whose first line was then brought back to the top of the view.
--         Pictures: zqa_ow1_letter_end, zqa_ow1_ticket_end
--   113   Reply, pressed with A: the letter is quoted under two empty lines. A line is written over it and X sends it;
--         mp_ow1_bob_reply.lua reads it on bob's side. Picture: zqa_ow1_reply_quote
-- It deletes the ticket and takes both letters out of the admin's own mail.
if not (RT and OW1) then error("mp_ow1_admin_post: rt_kit.lua, fx_pad.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1po", 330000, true)
local Q = H.Q
local TC, T, Ml, MS = ZeD.TicketCards, ZeD.Tickets, ZeD.Mail, ZeD.MailStore
local D = TC._D
local P = { SUBJ = "qa ow1 long letter" }
local function tr(k, ...) return ZeD.tr(k, ...) end
local function begins(s, w) return string.sub(tostring(s), 1, #w) == w end
function P.box(folder) local b = Ml.box(); return b and MS.load(b)[folder] or {} end
function P.msg(tab) for _, it in ipairs(K.tk(tab).items or {}) do if it.k == "msg" then return it end end; return nil end
-- the state of a tab while a card of this kind is open, else nil (a walk ends there)
function P.st(tab, kind) return function() local _, s = K.side(tab); return s and s.card and s.card.kind == kind and s or nil end end
local function left(r) return not begins(r.id, "tk:") end
local function atEnd(r) return left(r) or r.off >= r.max - 1 end

-- ===================================================================== 258: the long letter
H.part("long letter by controller")
H.waitFor(5, 4000, function()
    for i, m in ipairs(P.box("inbox")) do if m.from == K.BOB and m.subj == P.SUBJ then P.m, P.i = m, i; return true end end
    return false
end, function(ok) H.need(ok, "bob's long letter is in the admin's Inbox", #P.box("inbox") .. " letters, mail " .. tostring(Ml.state)) end)
K.open(H, "server")
K.tap(H, "server", "ml:inbox", "the Mail row")
K.waitCard(H, "server", "mlinbox", "the Inbox")
K.tap(H, "server", function(id) return id == "ml:inbox:" .. tostring(P.i) end, "bob's letter in the Inbox")
K.waitCard(H, "server", "mlread", "the letter")
K.short(H, RT.cw, 0.55)
K.pad(H, RT.cw)
K.stand(H, RT.cw, "tk:mlreply", "Reply")
H.step(5, function()
    local t = K.tk("server")
    P.it = P.msg("server")
    H.need(P.it ~= nil and P.it.h > t.csh + 40, "the letter is longer than its view", "the letter " .. tostring(P.it and math.floor(P.it.h)) .. ", the view " .. math.floor(t.csh))
end)
K.tapDir(H, "up")
H.step(4, function()
    local t = K.tk("server")
    P.it = P.msg("server")
    Q.check(K.on(RT.cw()) == P.it.stop and P.it.y >= t.off - 1 and P.it.y < t.off + t.csh, "Up from Reply goes to the letter, at its first line", "on " .. K.on(RT.cw()) .. ", the letter begins "
        .. math.floor(P.it.y - t.off) .. " down in the view")
end)
do
    local st = P.st("server", "mlread")
    local down = { get = RT.cw, st = st, dir = "down", max = 90, done = atEnd }
    K.walk(H, down)
    H.step(20, function()
        local ok, words = K.covered(down)
        Q.check(ok, "Down reads the long letter on to its last line", words)
        K.pic("letter_end")
    end)
    H.step(90, function() end)
    local up = { get = RT.cw, st = st, dir = "up", max = 90, done = function(r) return left(r) or r.off <= 1 end }
    K.walk(H, up)
    H.step(5, function()
        local ok, words = K.covered(up)
        Q.check(ok, "Up reads it back to its top", words)
    end)
    -- from the back key: the view goes down and never back up
    K.stand(H, RT.cw, "tk:back", "the letter's back key")
    H.step(10, function() K.tk("server").scroll:setScrollPos(0) end)
    local again = { get = RT.cw, st = st, dir = "down", max = 120, done = atEnd }
    K.walk(H, again)
    H.step(5, function()
        local back, at = 0, ""
        for i = 2, #again.R do
            local d = again.R[i - 1].off - again.R[i].off
            if d > back then back, at = d, "after press " .. (i - 1) .. " from " .. math.floor(again.R[i - 1].off) .. " to " .. math.floor(again.R[i].off) .. " of " .. math.floor(again.R[i].max) .. ", on " .. again.R[i].id end
        end
        local _, words = K.covered(again)
        Q.check(back <= 1, "read from the back key, the letter goes down press after press and never jumps back up", (back > 1 and ("it jumps back " .. at) or "no jump") .. "; " .. words)
    end)
end

-- ===================================================================== 113: Reply, with the letter quoted
H.step(5, K.tall)
H.step(15, function() end)
K.stand(H, RT.cw, "tk:mlreply", "Reply, again")
K.tapPad(H, "A")
K.waitCard(H, "server", "mlwrite", "the reply")
H.waitFor(20, 400, function() return D.fieldText(RT.cw(), "ml:text") ~= "" and D.fieldText(RT.cw(), "ml:to") ~= "" and D.fieldText(RT.cw(), "ml:subj") ~= "" end, function()
    local w = RT.cw()
    local to, subj, text = D.fieldText(w, "ml:to"), D.fieldText(w, "ml:subj"), D.fieldText(w, "ml:text")
    Q.check(to == K.BOB and subj == "Re: " .. P.SUBJ, "Reply fills in To and Subject", "to '" .. tostring(to) .. "', subject '" .. tostring(subj) .. "'")
    local lines, from = {}, 1
    while true do
        local at = string.find(text, "\n", from, true)
        lines[#lines + 1] = string.sub(text, from, (at or #text + 1) - 1)
        if not at then break end
        from = at + 1
    end
    local marked = 0
    for i = 4, #lines do if begins(lines[i], "> ") then marked = marked + 1 end end
    local last = lines[#lines]
    Q.check(lines[1] == "" and lines[2] == "" and lines[3] == tr("UI_ZeD_Mail_Wrote", K.BOB) and lines[4] == "> Dear admin, this one is long." and #lines > 6 and marked == #lines - 3
        and string.sub(last, -3) == "...", "the letter it answers is quoted under two empty lines, each line marked, cut short with three dots",
        #lines .. " lines, " .. marked .. " marked; line 3 '" .. tostring(lines[3]) .. "', line 4 '" .. tostring(lines[4]) .. "', the last '" .. last .. "'")
    P.quote = text
    P.sent0 = #P.box("sent")
end)
H.step(20, function() K.pic("reply_quote") end)
H.step(90, function()
    Q.check(begins(K.on(RT.cw()), "tk:"), "the controller is on the reply", "on " .. K.on(RT.cw()))
    D.setField(RT.cw(), "ml:text", "qa ow1 the corn is noted." .. tostring(P.quote))
end)
H.step(10, function() end)
K.tapPad(H, "X")
H.waitFor(4, 200, function() local c = K.card("server"); return c == nil or c.kind ~= "mlwrite" end, function(ok)
    Q.check(ok, "X sends the reply from anywhere on the card", K.where("server") .. ", on " .. K.on(RT.cw()))
    P.byX = ok
    if not ok then
        local w, st = K.side("server")
        local z = K.find(st, "mlsend")
        if z then K.press(w, z) end
    end
end)
H.waitFor(5, 2500, function()
    for _, m in ipairs(P.box("sent")) do if m.to == K.BOB and m.subj == "Re: " .. P.SUBJ then P.out = m; return true end end
    return false
end, function(ok) Q.check(ok, "the server took the reply", #P.box("outbox") .. " still in the Outbox, mail " .. tostring(Ml.state)) end)

-- ===================================================================== 258: the long ticket, on the staff's card
H.part("long ticket by controller")
K.open(H, "admin")
K.tap(H, "admin", "sum:tickets", "the Tickets row")
H.waitFor(10, 1500, function()
    for _, row in ipairs(T.queue and T.queue.rows or {}) do
        if row.author == K.BOB and begins(row.first, "qa ow1") then P.tid = row.id; return true end
    end
    return false
end, function(ok) H.need(ok, "bob's long ticket is in the queue", tostring(T.queue and #(T.queue.rows or {})) .. " tickets") end)
K.tap(H, "admin", function(id) return id == "t:" .. tostring(P.tid) end, "bob's ticket in the queue")
K.waitCard(H, "admin", "staff", "the ticket")
K.short(H, RT.ww, 0.5)
K.pad(H, RT.ww)
K.stand(H, RT.ww, function(id) return P.msg("admin") ~= nil and id == P.msg("admin").stop end, "his message")
H.step(5, function()
    local t = K.tk("admin")
    P.it = P.msg("admin")
    H.need(P.it.h > t.csh + 40, "his message is longer than its view", "the message " .. math.floor(P.it.h) .. ", the view " .. math.floor(t.csh))
end)
-- (Dec 24 2026: a ticket opens on its newest lines, and from punch 353 a message taller than the view stays where it was read to when
-- the controller comes to it. So it is read back to its first line here, then down to its last.)
do
    local up = { get = RT.ww, st = P.st("admin", "staff"), dir = "up", max = 90, done = function(r) return r.off <= P.it.y + 1 or left(r) end }
    K.walk(H, up)
    H.step(20, function()
        local last = up.R[#up.R]
        Q.check(last ~= nil and last.off <= P.it.y + 1, "Up reads his message back to its first line", tostring(up.n) .. " presses, the view begins at "
            .. math.floor(last and last.off or -1) .. ", the message at " .. math.floor(P.it.y) .. ", on " .. tostring(last and last.id))
    end)
end
K.stand(H, RT.ww, function(id) return P.msg("admin") ~= nil and id == P.msg("admin").stop end, "his message")
do
    -- (under the message come the answer, the notes and more: read on until the message's last line has been in sight)
    local foot = nil
    local down = { get = RT.ww, st = P.st("admin", "staff"), dir = "down", max = 90, done = function(r)
        if not foot and P.it.y + P.it.h <= r.off + r.view + 1 then foot = r end
        return foot ~= nil or left(r)
    end }
    K.walk(H, down)
    H.step(20, function()
        local far, last = 0, nil
        for _, r in ipairs(down.R) do
            if last then far = math.max(far, math.abs(r.off - last.off)) end
            last = r
        end
        Q.check(foot ~= nil and far <= last.view, "Down reads the long message to its last line", tostring(down.n) .. " presses, the view of " .. math.floor(last.view) .. " at " .. math.floor(last.off)
            .. ", the message ends at " .. math.floor(P.it.y + P.it.h) .. ", the longest step " .. math.floor(far) .. ", on " .. last.id)
        K.pic("ticket_end")
    end)
    H.step(90, function() end)
end

-- ===================================================================== put back
H.part("the ticket and the letters taken out")
H.step(3, function()
    if P.tid then T.openCard(P.tid) end
end)
H.waitFor(5, 700, function() return P.tid == nil or (T.card ~= nil and T.card.id == P.tid) end, function()
    if P.tid then T.delete(P.tid, function(a) P.del = a end) end
end)
H.waitFor(5, 900, function() return P.tid == nil or P.del ~= nil end, function()
    if P.tid then Q.check(P.del ~= nil and P.del.ok == true, "put back: his ticket is deleted", "ticket " .. tostring(P.tid) .. ", " .. tostring(P.del and P.del.err)) end
end)
H.waitMs(3000)
H.step(5, function()
    T.closeCard()
    T.closeQueue()
    local b, left0 = Ml.box(), 0
    for _, folder in ipairs({ "inbox", "sent" }) do
        for i = #P.box(folder), 1, -1 do
            local m = P.box(folder)[i]
            if string.find(tostring(m.subj), P.SUBJ, 1, true) then MS.remove(b, folder, m) end
        end
        for _, m in ipairs(P.box(folder)) do if string.find(tostring(m.subj), P.SUBJ, 1, true) then left0 = left0 + 1 end end
    end
    Q.check(left0 == 0, "put back: both letters are out of the admin's mail", left0 .. " left")
end)
K.open(H, "admin")
K.open(H, "server")
H.finish()
