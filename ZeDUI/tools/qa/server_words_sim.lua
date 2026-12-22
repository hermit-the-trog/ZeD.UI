-- ZeDUI/tools/qa/server_words_sim.lua  (Dec 22 2026): words not sent yet on the Server and Admin tabs' cards, no game running.
-- The harness is community_cards_sim.lua's own (read from that file up to its "-- every state" line, as mail_cards_sim.lua
-- does): the real card frame, ServerTab, AdminTab and every card file on Lua 5.1 stubs.
-- What it holds the cards to: what is typed on a card is there again when that card opens on the same thing, whichever way it
-- was left (B, the back bar, Cancel, Escape, a report from chat or a note taking its place), never on another ticket, and gone
-- once sent, also when the answer comes after the card was left; another world starts empty. Rules and news and a role ask
-- before leaving with changes, by B, the back bar and Cancel alike, with mouse and pad, never when nothing changed, and a card
-- asked for from outside goes over them and comes back. The question fits the drawer at every size.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/server_words_sim.lua
-- It prints FAIL lines and a last line "server_words_sim: N checks, M failed", and exits 1 if any failed.

local self = arg and arg[0] or ""
local dir = string.gsub(self, "server_words_sim%.lua$", "")
local f = assert(io.open(dir .. "community_cards_sim.lua", "r"))
local src = f:read("*a")
f:close()
local cut = string.find(src, "\n-- every state ---", 1, true)
assert(cut, "community_cards_sim.lua has no '-- every state' line")
local harness = string.gsub(string.sub(src, 1, cut), "community_cards_sim%%%.lua%$", "server_words_sim%%.lua$")

local body = [==[
do
local D, Cl = TC._D, ZeD.Claims
local CC, MC, ML, MS = ZeD.ClaimCards, ZeD.MailCards, ZeD.Mail, ZeD.MailStore
local AZ, AU = ZeD.AdminZones, ZeD.AdminUsers
S.present, S.staff, S.admin, S.adm, S.cm = true, true, true, true, true
nowMs = 1793913240000
local W, H = 480, 800
local panels = { server = newPanel(W, H), admin = newPanel(W, H) }
local tab, win, st
local function use(name)
    tab, win = name, WINS[name]
    frame(tab, panels[tab], W, H)
    st = stOf(tab)
end
local function draw() frame(tab, panels[tab], W, H); frame(tab, panels[tab], W, H) end
local function stop(id)
    for _, e in ipairs(stops(tab)) do if e.id == id then return e end end
    return nil
end
local function press(id)
    draw()
    local e = stop(id)
    check("the stop is there: " .. id, e ~= nil)
    if e then e.onActivate(win) end
    draw()
end
local function text(key) return D.fieldText(win, key) end
local function typed(key, s)
    draw()
    local box = D.fieldOf(win, key)
    check("the box is there: " .. key, box ~= nil)
    if box then D.fieldInner(box):setText(s) end
    draw()
end
local function backBar()
    draw()
    local r = st.tk.barRects.back
    TABS[tab].onClick(win, r.x + 1, r.y + 1)
    draw()
end
local function bee()
    draw()
    local e = stops(tab)[1]
    if e and e.onCancel then e.onCancel(win) end
    draw()
end
local function foot(id)
    for _, r in ipairs(st.tk.footRects or {}) do if r.b.id == id then return r.b end end
    return nil
end
local function kind() return st.card and st.card.kind end
local function last(c)
    for i = #CLIENT, 1, -1 do if CLIENT[i].c == c then return CLIENT[i].a end end
    return nil
end
local function ack(c, extra)
    local a = last(c)
    check("the command went: " .. c, a ~= nil)
    local r = { ok = true, rid = a and a.rid }
    for k, v in pairs(extra or {}) do r[k] = v end
    S.routes["ZeDT"]("t_ack", r)
    draw()
end
local function ticket(id, can)
    return { id = id, kind = "BUG", st = can == false and "Closed" or "Open", status = "Open", author = "Kade_R", day = 3, can = can ~= false, thread = { n = 1, { who = "Aretha", text = "Hm" } }, notes = { n = 0 } }
end

-- ASK THE ADMINS ----------------------------------------------------------------------------
use("server")
press("srv:ask")
press("tk:k:BUG")
typed("ask", "The gate at the farm")
backBar()
check("the back bar leaves the card", kind() == nil)
press("srv:ask")
check("the back bar: the words are there on return", text("ask") == "The gate at the farm", text("ask"))
check("and what it is about", st.tk.ask.kind == "BUG", st.tk.ask.kind)
typed("ask", "The gate at the farm is stuck")
bee()
press("srv:ask")
check("B: the words are there on return", text("ask") == "The gate at the farm is stuck", text("ask"))
press("tk:cancel")
press("srv:ask")
check("Cancel: the words are there on return", text("ask") == "The gate at the farm is stuck", text("ask"))
-- a report from chat takes its place, then a note's Open
local REP = { who = "mike_d", n = 1, { who = "mike_d", text = "lol nope", t = "9:32", mark = true } }
TC.reportNext = REP
draw()
check("a report from chat opens its own card", kind() == "ask" and st.tk.ask.report == REP)
check("with none of the other's words", text("ask") == "", text("ask"))
typed("ask", "He keeps at it")
C.one[12], C.one[13] = ticket(12), ticket(13)
C.openId = 12
draw()
check("a note's Open takes its place", kind() == "mine" and st.card.id == 12)
backBar()
press("srv:ask")
check("the half-written ask is whole", text("ask") == "The gate at the farm is stuck", text("ask"))
TC.reportNext = REP
draw()
check("and so is the report, on the same player", text("ask") == "He keeps at it", text("ask"))
CLIENT = {}
press("tk:send")
ack("t_new", { id = 40 })
check("sent: the card closes", kind() == nil)
TC.reportNext = REP
draw()
check("sent words do not come back", text("ask") == "", text("ask"))
backBar()
-- sent, and left before the answer
press("srv:ask")
CLIENT = {}
press("tk:send")
bee()
check("left while it goes", kind() == nil)
ack("t_new", { id = 41 })
press("srv:ask")
check("the late answer clears them too", text("ask") == "" and st.tk.ask.kind == nil, text("ask"))
-- a new window (after a death): its boxes are not made yet
typed("ask", "Written before I died")
bee()
win._tkFields, panels.server = nil, newPanel(W, H)
press("srv:ask")
check("a new window's box gets the words", text("ask") == "Written before I died", text("ask"))
typed("ask", "")
bee()
press("srv:ask")
check("emptied by hand: empty on return", text("ask") == "", text("ask"))
bee()

-- MY TICKET, per ticket ---------------------------------------------------------------------
TC.openMine(win, st, 12)
typed("reply", "It was the blue pickup")
backBar()
TC.openMine(win, st, 13)
draw()
check("another ticket opens empty", text("reply") == "", text("reply"))
bee()
TC.openMine(win, st, 12)
draw()
check("the ticket has its words again", text("reply") == "It was the blue pickup", text("reply"))
CLIENT = {}
press("tk:psend")
ack("t_reply")
check("sent: the box is empty", text("reply") == "")
bee()
TC.openMine(win, st, 12)
draw()
check("and stays so", text("reply") == "", text("reply"))
-- the game numbers its own tickets: its 12 is not the server part's 12
typed("reply", "To the server part")
bee()
C.mine = { { id = 12, game = true, kind = "BUG", st = "Sent", text = "Old", last = "Old" } }
TC.openMine(win, st, 12, true)
check("the game's own ticket of that number opens empty", text("reply") == "", text("reply"))
bee()
TC.openMine(win, st, 12)
draw()
check("and the server part's has its words", text("reply") == "To the server part", text("reply"))
typed("reply", "Another world")
bee()
for _, fn in ipairs(EVENTS.OnGameStart.list) do pcall(fn) end
TC.openMine(win, st, 12)
draw()
check("another world starts with nothing kept", text("reply") == "", text("reply"))
bee()

-- A LETTER ----------------------------------------------------------------------------------
ML.qaHold, ML.qaLink, ML.state = true, true, "on"
local b = ML.box()
MS.receive(b, { id = 3, from = "Ned", to = "Aretha", subj = "supplies", text = "I have nails.", t = 1793900000, day = 11 })
MS.receive(b, { id = 5, from = "Ned", to = "Aretha", subj = "supplies", text = "And hinges.", t = 1793910000, day = 12 })
MC.openWrite(win, st)
typed("ml:to", "Rosa")
typed("ml:text", "Dear Rosa")
backBar()
local function reply(id)
    for _, m in ipairs(MS.load(b).inbox) do if m.id == id then MC._P.reply(win, st, m) end end
    draw()
end
reply(3)
local quote = text("ml:text")
check("a reply opens on its own words", text("ml:to") == "Ned" and string.find(quote, "I have nails", 1, true) ~= nil, quote)
bee()
check("a reply nobody typed in is not kept", TC.unsent == nil or TC.unsent["0:mail:3"] == nil)
reply(3)
typed("ml:text", quote .. "\nBring them Friday.")
bee()
reply(5)
check("the reply to another letter is its own", string.find(text("ml:text"), "And hinges", 1, true) ~= nil and not string.find(text("ml:text"), "Friday", 1, true), text("ml:text"))
bee()
reply(3)
check("the reply is there on return", text("ml:text") == quote .. "\nBring them Friday.", text("ml:text"))
press("tk:mlsend")
reply(3)
check("sent: the next reply starts over", text("ml:text") == quote, text("ml:text"))
bee()
MC.openWrite(win, st)
draw()
check("the letter to Rosa waited", text("ml:to") == "Rosa" and text("ml:text") == "Dear Rosa", text("ml:text"))
bee()
win._tkFields, panels.server = nil, newPanel(W, H)
MC.openWrite(win, st)
draw()
check("in a new window too, over the card's own seeds", text("ml:to") == "Rosa" and text("ml:text") == "Dear Rosa", text("ml:text"))
bee()

-- SAFEHOUSE AND FACTION ---------------------------------------------------------------------
local h = newSafe(6340, 5360, 20, 20, "Aretha")
h.title = "Motel"
Cl.qaHold = nil
Cl.refresh()
CC.openSafe(win, st)
typed("safeTitle", "Riverside Motel")
Cl.openNext = "wars"
draw()
check("a note's Open takes the safehouse card's place", kind() == "wars")
bee()
CC.openSafe(win, st)
draw()
check("the title typed is there on return, not saved", text("safeTitle") == "Riverside Motel" and foot("save") ~= nil and h.title == "Motel", text("safeTitle"))
bee()
check("B leaves, as the back bar", kind() == nil)
CC.openSafe(win, st)
draw()
check("and keeps them", text("safeTitle") == "Riverside Motel", text("safeTitle"))
press("tk:ecancel")
check("the foot's Cancel puts the old title back", text("safeTitle") == "Motel")
backBar()
h.title = "Hotel"
Cl.refresh()
CC.openSafe(win, st)
draw()
check("nothing typed: the title follows the game", text("safeTitle") == "Hotel", text("safeTitle"))
bee()
CC.openFaction(win, st)
typed("newFac", "Enterprise")
backBar()
CC.openFaction(win, st)
draw()
check("a new faction's name waits", kind() == "newfac" and text("newFac") == "Enterprise", text("newFac"))
D.fieldInner(D.fieldOf(win, "newFac")).onOtherKey(nil, Keyboard.KEY_ESCAPE)
CC.openFaction(win, st)
draw()
check("Escape keeps it too", text("newFac") == "Enterprise", text("newFac"))
bee()

-- a name typed beside a tag nobody touched: the tag follows the game, it is not held at what it was
do
    local fac = { id = "f", obj = {}, name = "Crows", tag = "CRW", owner = "Aretha", isOwner = true, manage = true, canTag = true, member = true, names = { "Aretha" }, color = { r = 1, g = 1, b = 1 }, showTag = true, pvp = false }
    local held, guard = Cl.fac, Cl.guard
    Cl.qaHold, Cl.fac, Cl.guard = true, fac, function() return nil end
    CC.openFaction(win, st)
    typed("facName", "Ravens")
    bee()
    fac.tag = "RVN"
    Cl.seq = (Cl.seq or 0) + 1
    CC.openFaction(win, st)
    draw()
    check("the faction's typed name waits", text("facName") == "Ravens", text("facName"))
    check("its tag, never typed in, is the game's now", text("facTag") == "RVN", text("facTag"))
    bee()
    Cl.qaHold, Cl.fac, Cl.guard = nil, held, guard
end

-- THE STAFF CARD ----------------------------------------------------------------------------
local ALL = {}
for _, g in ipairs(A2 and ZeD.Adm.GROUPS or {}) do for _, c in ipairs(g.caps) do ALL[c] = true; ZEDQA_CAPS[c] = true end end
A2.qaCaps = ALL
A2.qaHold = true
use("admin")
local function staff(id) TC.openStaff(win, st, id); C.card = ticket(id); C.seq = C.seq + 1; draw() end
staff(21)
typed("answer", "On my way")
typed("note", "Third time this week")
backBar()
staff(22)
check("another ticket's answer and note open empty", text("answer") == "" and text("note") == "", text("answer") .. "/" .. text("note"))
bee()
staff(21)
check("the ticket has both again", text("answer") == "On my way" and text("note") == "Third time this week", text("answer") .. "/" .. text("note"))
CLIENT = {}
press("tk:ans")
ack("t_answer")
check("the answer sent, the note stays", text("answer") == "" and text("note") == "Third time this week")
A2.openPlayerNext = "Kade_R"
draw()
check("a player card from outside", kind() == "player" and st.card.parent == nil)
bee()
staff(21)
check("the note waited, the sent answer did not come back", text("answer") == "" and text("note") == "Third time this week", text("answer") .. "/" .. text("note"))
bee()

-- A REASON, per player and act; the Bans card -------------------------------------------------
AC.openPlayer(win, st, "Kade_R", "x")
AC._P.openPart(win, st, st.card, "warn", "tk:wp")
typed("reason", "Took the shared generator")
backBar()
AC.openPlayer(win, st, "Kade_R", "x")
AC._P.openPart(win, st, st.card, "kick", "tk:f:reason")
draw()
check("a kick does not take the warning's reason", text("reason") == "", text("reason"))
AC._P.openPart(win, st, st.card, "warn", "tk:wp")
draw()
check("the warning has it", text("reason") == "Took the shared generator", text("reason"))
bee()
bee()
AC.openPlayer(win, st, "Rosa", "x")
AC._P.openPart(win, st, st.card, "warn", "tk:wp")
draw()
check("another player's does not", text("reason") == "", text("reason"))
bee()
bee()
-- the reason went, and Cancel or another part came before the answer
do
    local kick, loadCard = A2.kick, A2.loadCard
    local late
    A2.kick = function(_, _, cb) late = cb end
    A2.loadCard = function() end
    local function kickPart(user)
        AC.openPlayer(win, st, user, "x")
        AC._P.openPart(win, st, st.card, "kick", "tk:f:reason")
        draw()
    end
    -- (the part's own Kick, without the game's rows behind it: the item is built and its press run)
    local function send()
        local items = {}
        AC._P.kickPart(items, win, st, st.card)
        for _, it in ipairs(items) do
            for _, c in ipairs(it.ctls or {}) do if c.id == "kyes" then c.run(win) end end
        end
    end
    kickPart("Kade_R")
    typed("reason", "Kicked for this")
    send()
    bee()
    check("Cancel while a kick goes shuts the part", kind() == "player" and st.card.open == nil)
    late({ ok = true })
    AC._P.openPart(win, st, st.card, "kick", "tk:f:reason")
    draw()
    check("the reason that went does not come back", text("reason") == "", text("reason"))
    typed("reason", "Kicked again")
    send()
    AC._P.openPart(win, st, st.card, "ban", "tk:f:reason")
    typed("reason", "A ban half written")
    late({ ok = true })
    draw()
    check("the late answer leaves the ban being written alone", st.card.open == "ban" and text("reason") == "A ban half written", text("reason"))
    AC._P.openPart(win, st, st.card, "kick", "tk:f:reason")
    draw()
    check("and takes the kick's own words", text("reason") == "", text("reason"))
    -- left for another player's card: his card keeps his words, and the first one's are gone
    typed("reason", "Third")
    send()
    backBar()
    AC.openPlayer(win, st, "Rosa", "x")
    AC._P.openPart(win, st, st.card, "kick", "tk:f:reason")
    typed("reason", "For Rosa")
    late({ ok = true })
    draw()
    check("an answer for one player leaves another's words", st.card.open == "kick" and text("reason") == "For Rosa", text("reason"))
    bee()
    bee()
    -- refused: the words wait
    kickPart("Kade_R")
    check("the answered kick is empty", text("reason") == "", text("reason"))
    typed("reason", "Refused")
    send()
    backBar()
    late({ ok = false, err = "fail" })
    kickPart("Kade_R")
    check("a refusal keeps them", text("reason") == "Refused", text("reason"))
    bee()
    bee()
    A2.kick, A2.loadCard = kick, loadCard
end
AC.openBans(win, st)
typed("btarget", "xX_Torch")
typed("breason", "Burned the farm")
backBar()
AC.openBans(win, st)
draw()
check("the Bans card has its name and reason", text("btarget") == "xX_Torch" and text("breason") == "Burned the farm", text("btarget"))
bee()

-- the stats card's warning and log, an account's ban
local SC, U = ZeD.StatsCards, AU._U
SC.qaView = { Kade_R = { user = "Kade_R", role = "user", traits = {}, skills = {}, warn = 0 } }
SC.openStats(win, st, "Kade_R", "x")
SC.qaPart(win, st, "log")
typed("slog", "Seen near the bank")
SC.qaPart(win, st, "warn")
typed("sreason", "Shot at the trader")
backBar()
SC.openStats(win, st, "Kade_R", "x")
SC.qaPart(win, st, "warn")
draw()
check("the stats card's warning has its reason", text("sreason") == "Shot at the trader", text("sreason"))
SC.qaPart(win, st, "log")
draw()
check("and its log line", text("slog") == "Seen near the bank", text("slog"))
bee()
bee()
if U then
    U.qaRows = { { user = "mike_d", on = true, white = true, role = "user", sid = "76561198000000005", auth = "", warn = 0, susp = 0, kicks = 0 } }
    AU.qaOpen(win, st, "user", "mike_d")
    draw()
    local kindOf = stop("tk:ua:bansid") and "bansid" or "banip"
    press("tk:ua:" .. kindOf)
    typed("ureason", "Wall hacks")
    bee()
    check("B closes the ban, not the card", kind() == "user" and st.card.open == nil)
    press("tk:ua:" .. kindOf)
    check("the account's ban has its reason", text("ureason") == "Wall hacks", text("ureason"))
    bee()
    press("tk:upass")
    typed("upass", "hunter2")
    backBar()
    AU.openUser(win, st, "mike_d")
    st.card.open = "pass"
    draw()
    local leak = false
    for _, k in pairs(TC.unsent or {}) do for f2, v in pairs(k) do if v == "hunter2" then leak = true end end end
    check("a password is never kept", text("upass") == "" and not leak, text("upass"))
    st.card = nil
end

-- A ZONE ------------------------------------------------------------------------------------
local Z = AZ._Z
Z.qaZones, Z.qaSafes, Z.qaPlayer = {}, {}, PLAYER
AZ.open(win, st, "nonpvp")
draw()
local first = text("zname")
typed("zname", "The market")
AZ.qaArea(st, 1, 2, 30, 40)
backBar()
AZ.open(win, st, "nonpvp")
draw()
check("a zone half made: its name and corners", text("zname") == "The market" and st.card.area ~= nil and st.card.area.x2 == 30, text("zname"))
-- another card takes the place of it: the corners come back with the name
A2.openPlayerNext = "Kade_R"
draw()
bee()
AZ.open(win, st, "nonpvp")
draw()
check("a player card in its place: name and corners wait", text("zname") == "The market" and st.card.area ~= nil and st.card.area.x2 == 30, text("zname"))
do
    local real = NonPvpZone
    NonPvpZone = setmetatable({ addNonPvpZone = function() end }, { __index = real })
    press("tk:zadd")
    check("the zone goes in", st.card.add == nil)
    press("tk:zaddpvp")
    check("added: the next zone starts fresh", text("zname") ~= "The market" and st.card.area == nil, text("zname"))
    NonPvpZone = real
end
press("tk:zcancel")
bee()
AZ.open(win, st, "safe")
draw()
check("the other kind has its own", text("zname") ~= "The market" and st.card.area == nil, text("zname"))
bee()
bee()

-- RULES AND NEWS ----------------------------------------------------------------------------
M.qaHold, M.qaLink = true, true
local function view(over) M.setView(Q.view(over)) end
view()
local function edit() CM.openEdit(win, st); draw() end
local ASK = ZeD.tr("UI_ZeD_Server_AskLeave")
local function asks()
    draw()
    for _, x in ipairs(panels[tab].texts) do if x.s == ASK then return foot("stay") ~= nil and foot("drop") ~= nil end end
    return false
end
edit()
typed("cm:post", "Trading post moved")
bee()
check("nothing changed but a post: B leaves without asking", kind() == nil)
edit()
check("and the post waited", text("cm:post") == "Trading post moved", text("cm:post"))
for _, way in ipairs({ { "B", bee }, { "the back bar", backBar }, { "the back key on a pad", function() press("tk:back") end } }) do
    FOCUS.pad = way[1] == "the back key on a pad"
    typed("cm:motd", "New words " .. way[1])
    FOCUS.soon = {}
    way[2]()
    check(way[1] .. ": a changed message asks", kind() == "cmedit" and asks())
    local onStay = false
    for _, s in ipairs(FOCUS.soon) do if s.pred({ id = "tk:stay" }) then onStay = true end end
    check(way[1] .. ": the pad lands on Keep editing", onStay)
    if kind() ~= "cmedit" then edit() end
    bee()
    check(way[1] .. ": B on the question keeps editing", kind() == "cmedit" and not asks() and text("cm:motd") == "New words " .. way[1])
end
FOCUS.pad = false
backBar()
press("tk:stay")
check("Keep editing: the words are as they were", kind() == "cmedit" and foot("rsave") ~= nil and text("cm:motd") ~= Q.view().motd)
backBar()
press("tk:drop")
check("Discard changes leaves", kind() == nil)
edit()
check("and the card opens on what the server holds", text("cm:motd") == M.view.motd, text("cm:motd"))
check("the post still there", text("cm:post") == "Trading post moved", text("cm:post"))
typed("cm:motd", "Kept under")
A2.openPlayerNext = "Kade_R"
draw()
check("a player card asked for from chat goes over it", kind() == "player" and st.card.parent ~= nil and st.card.parent.kind == "cmedit")
bee()
check("and back on it nothing is lost", kind() == "cmedit" and text("cm:motd") == "Kept under", kind())
if kind() ~= "cmedit" then edit(); typed("cm:motd", "Kept under") end
backBar()
-- saved meanwhile: nothing left to ask
view({ motd = "Kept under" })
draw()
check("the question goes when nothing is unsaved", not asks() and kind() == "cmedit")
bee()
check("then B leaves", kind() == nil)

-- A ROLE ------------------------------------------------------------------------------------
A2.qaRoles = {
    { name = "user", pos = 1, color = { r = 1, g = 1, b = 1 }, desc = "Everyone", caps = {}, readOnly = true, defaults = { "defaultForNewUser" }, obj = {} },
    { name = "moderator", pos = 5, color = { r = 0.77, g = 0.56, b = 0.25 }, desc = "Keeps the peace.", caps = { KickUser = true }, defaults = {}, obj = {} } }
A2.qaAllCaps = { "KickUser", "AddItem" }
AC.openRoles(win, st)
AC.openRole(win, st, "moderator")
draw()
bee()
check("a role as it was: B leaves", kind() == "roles")
AC.openRole(win, st, "moderator")
draw()
st.card.d.caps.AddItem = true
A2.bump()
backBar()
check("a changed role: the back bar asks", kind() == "role" and asks())
if kind() ~= "role" then AC.openRole(win, st, "moderator"); st.card.d.caps.AddItem = true end
press(asks() and "tk:stay" or "tk:back")
if kind() ~= "role" then AC.openRole(win, st, "moderator"); st.card.d.caps.AddItem = true end
press("tk:rcancel")
check("Cancel asks as well", kind() == "role" and asks())
if kind() ~= "role" then AC.openRole(win, st, "moderator"); st.card.d.caps.AddItem = true; draw() end
A2.openBansNext = true
draw()
check("the Bans card from a note goes over it", kind() == "bans" and st.card.parent and st.card.parent.kind == "role")
bee()
check("and back on the role with its tick", kind() == "role" and st.card.d.caps.AddItem == true, kind())
if kind() == "role" then
    bee()
    draw()
    local b = foot("drop")
    if b then b.run(win); b.run(win) end      -- (two presses in one frame)
    draw()
end
check("Discard changes goes back to the roles", kind() == "roles")
AC.openRole(win, st, nil)
draw()
bee()
check("a new role with nothing in it: B leaves", kind() == "roles")
AC.openRole(win, st, nil)
typed("rname", "builder")
bee()
check("a new role with a name asks", kind() == "role" and asks())
if kind() == "role" then press("tk:drop") end
AC.openRole(win, st, "user")
typed("rdesc", "x")
bee()
check("a role that cannot be saved asks nothing", kind() == "roles", kind())
bee()

-- THE QUESTION AT EVERY SIZE ----------------------------------------------------------------
for _, prof in ipairs(PROFILES) do
    ZEDQA_ROOT, ZEDQA_LARGE = prof.root, prof.size == "large"
    ZeD.applyTheme("dark", "orange", prof.size)
    local p = newPanel(prof.w, prof.h)
    win._tkFields = nil
    for _, pad in ipairs({ false, true }) do
        FOCUS.pad = pad
        st.card = nil
        CM.openEdit(win, st)
        frame(tab, p, prof.w, prof.h)
        frame(tab, p, prof.w, prof.h)
        st.card.ask = not st.card.ask
        if TC.leave then TC.leave(win, st) end
        frame(tab, p, prof.w, prof.h)
        local name = prof.name .. (pad and " pad" or " mouse") .. " leaving"
        check(name .. ": asks", foot("stay") ~= nil and foot("drop") ~= nil)
        verify(name, tab, p, prof.w, prof.h)
    end
end
end
]==]

local chunk = assert(loadstring(harness .. "\n" .. body .. "\nprint(\"server_words_sim: \" .. checks .. \" checks, \" .. failed .. \" failed\")\nif failed > 0 then os.exit(1) end\n", "=server_words_sim"))
chunk()
