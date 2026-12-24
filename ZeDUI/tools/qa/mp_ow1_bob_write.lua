-- ZeDUI/tools/qa/mp_ow1_bob_write.lua  (Dec 23 2026, QA; tag mp_o1bw): on bob's game, after rt_kit.lua and mp_ow1_kit.lua: what the
-- admin's mp_ow1_admin_post.lua reads. A letter of nearly 2,000 characters (the most one holds) and a ticket of nearly 1,000, both in
-- numbered lines, so that a picture tells which part is in sight. And punch 136's plain player on his own game: which commands
-- his role would find on the Commands page (the page itself needs the game's debug mode, which bob has not).
-- mp_ow1_admin_post.lua deletes the ticket and the admin's copy of the letter; mp_ow1_bob_reply.lua takes his own out of Sent.
if not (RT and OW1) then error("mp_ow1_bob_write: rt_kit.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1bw", 130000, true)
local Q = H.Q
local S, Ml, MS, T, CC = ZeD.ServerPart, ZeD.Mail, ZeD.MailStore, ZeD.Tickets, ZeD.ConsoleCommands
local P = {}
function P.lines(n, words, most)
    local out = words
    for i = 1, n do
        local s = "\nLine " .. i .. ": the barn by the river still has two sacks of corn."
        if #out + #s > most then break end
        out = out .. s
    end
    return out
end
H.part("letter")
H.waitFor(5, 4000, function() return S.available() and Ml.state == "on" end, function(ok)
    H.need(ok, "his mail is on", "server part " .. tostring(S.present) .. ", mail " .. tostring(Ml.state) .. "/" .. tostring(Ml.why))
end)
H.step(5, function()
    P.text = P.lines(60, "Dear admin, this one is long.", 1900)
    P.m, P.err = Ml.write(K.ADMIN, "qa ow1 long letter", P.text)
    H.need(P.m ~= nil, "the letter is written", tostring(P.err))
end)
H.waitFor(5, 2500, function()
    for _, m in ipairs(MS.load(Ml.box()).sent) do if m == P.m then return true end end
    return false
end, function(ok) Q.check(ok, "set-up: the server took his long letter", #P.text .. " characters") end)
H.part("ticket")
H.step(5, function()
    P.words = P.lines(60, "qa ow1 a long ticket.", 980)
    P.asked = T.ask("QUESTION", false, P.words, function(a) P.a = a end)
end)
H.waitFor(5, 1200, function() return P.a ~= nil or P.asked ~= "sent" end, function()
    Q.check(P.a ~= nil and P.a.ok == true, "set-up: the server took his long ticket", #P.words .. " characters, " .. tostring(P.asked) .. ", ticket " .. tostring(P.a and P.a.id) .. ", " .. tostring(P.a and P.a.err))
end)
-- ===================================================================== 136, his own game
H.part("commands of a plain player")
H.step(5, function()
    local groups, n = CC.shown("")
    local names, has = {}, {}
    for _, g in ipairs(groups) do
        for _, c in ipairs(g.cmds) do
            names[#names + 1] = c.name
            has[c.name] = true
        end
    end
    P.staff = {}
    for _, bad in ipairs({ "kick", "kickuser", "banuser", "removezombies", "godmode", "setaccesslevel", "additem", "quit" }) do if has[bad] then P.staff[#P.staff + 1] = bad end end
    Q.check(n > 0 and #P.staff == 0 and has.say == true, "a plain player's Commands page would hold his own commands and none of the staff's (by its own call)",
        n .. ": " .. table.concat(names, ", ") .. (#P.staff > 0 and ("; staff's: " .. table.concat(P.staff, ", ")) or "") .. "; role " .. tostring(CC.myRole()))
end)
H.finish()
