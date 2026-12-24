-- ZeDUI/tools/qa/mp_answers2_unban.lua  (Dec 23 2026, QA; tag mp_ans2ub): on the admin's game; it needs nobody else on the server. Point A15 of
-- QA's read: "An unban that is refused says 'Your text is kept', and there is no text." The sentence is the tickets' own, lent to the
-- staff's cards: whoever writes a ticket too soon keeps what he wrote, whoever unbans too soon wrote nothing.
-- mp_queue_unban.lua makes the same refusal (the server takes one unban in a second and a half), but it asks for the tickets' whole
-- sentence, so it passes on the wrong words today and will fail once they are mended. This one reads what the sentence says.
-- What it does: two names nobody holds are banned (never an IP: every player here has the same one), then on the Admin tab's Bans card
-- the first name's Unban and the question's Unban, pressed where they are drawn through the card's own mouse handlers, and 0.7 seconds
-- after the answer the same for the second.
-- What it checks: the second is refused and its ban is still there; the World window's help line tells him to wait and to try again, and
-- says nothing about a text; after that wait the same presses lift it.
-- And C5 of the same read, the boxes ZeD fills itself: on the Rules and news card (with a message of the day and one post made here) Pin is
-- pressed again as soon as its answer is there, until the server refuses one, and the help line says nothing about a text; with half a post
-- typed it does say that the text is kept. On a role's card, whose Description holds the role's own words, "Set default for new user" is
-- answered by a stand-in as if the server were silent (nothing is sent). 1.1.9 and 1.2.5 fail the two that ask for no word of a text.
-- It also has the card answered as if the server were silent (by a stand-in, nothing is sent) and prints that sentence: the point on the
-- list speaks of a refusal alone, so those words are a line to look at and no check.
-- English only for the words: in another language that check is skipped. After rt_kit.lua.
-- Pictures, in the admin's Screenshots: zqa_mp_answers2_unban.png and _kept.png, the help line at the foot of the World window.
-- Puts back: both bans, the message of the day, the post, the card, the tab that was up before, the World window if it was shut.
if not RT then error("mp_answers2_unban: rt_kit.lua first") end
if not isClient() then error("mp_answers2_unban: this one is for the test server") end
local Q = RT.make("mp_ans2ub")
local WORDS = "A15 a refused unban says nothing about a text"
Q.maySkip = { WORDS, "353 C5" }
Q.maxMs = 190000
local M, AC, TC, SP = ZeD.Admin, ZeD.AdminCards, ZeD.TicketCards, ZeD.ServerPart
local CM = ZeD.Community            -- (the rules, the message of the day and the news)
local D = ZeD.Input and ZeD.Input.Detector
local NAMES = { "zedqa_words1", "zedqa_words2" }
local GAP = 700                     -- (ms from the first one's answer to the second's press: inside the server's second and a half)
local R, P = { made = {}, can = true }, {}
local function now() return getTimestampMs() end
local function ok2(ok, what, detail) if not ok then R.can = false; Q.check(false, what, detail) end return ok end
do   -- (the window held down: it rolls up when the pointer is elsewhere)
    local step, waitFor = Q.step, Q.waitFor
    local function down()
        local w = RT.ww()
        if not w then return end
        w._autoShaded = false
        if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
        w._outSince = now() + 600000
    end
    function Q.step(n, fn) step(n, function(ok) down(); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() down(); return cond() end, fn) end
end
-- (a step and a wait that are left out once a set-up has failed)
local function step(n, fn) Q.step(n, function() if R.can then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not R.can or cond() end, function(ok) if R.can then fn(ok) end end)
end

function P.st() local w = RT.ww(); return w and w._adminTab end
function P.t() local st = P.st(); return st and TC.qaState(st) end
function P.held(name) for _, b in ipairs(M.bans or {}) do if b.user == name then return b end end return nil end
function P.click(r)
    local d = RT.ww()._drawerPanel
    d:onMouseDown(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2))
    if d.onMouseUp then d:onMouseUp(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2)) end
end
-- a name's Unban on the Bans card where it is drawn; its row is scrolled into view when it is not
function P.unbanOf(name)
    local t = P.t()
    if not (t and t.items and not t.busy and not t.confirm) then return nil end
    for _, it in ipairs(t.items) do
        if it.k == "arow" and it.left == name and it.ctl then
            for _, h in ipairs(t.hits or {}) do
                if h.c == it.ctl and not h.c.disabled and h.y >= t.csy and h.y + h.h <= t.csy + t.csh then return h end
            end
            local maxOff = math.max(0, (t.listH or 0) - (t.csh or 0))
            if maxOff > 0 and it.y then t.scroll:setScrollPos(math.max(0, math.min(1, (it.y - t.csh / 3) / maxOff))) end
            return nil
        end
    end
    return nil
end
-- the Unban of the question at the card's foot
function P.yes()
    local t = P.t()
    if not (t and t.confirm) then return nil end
    for _, r in ipairs(t.footRects or {}) do if r.b and r.b.id == "cyes" and not r.b.disabled then return r end end
    return nil
end
-- what the World window's help line is given to show, each frame
R.take = ZeD.Help.take
R.wrap = function(win)
    local s = R.take(win)
    if win == RT.ww() then R.line = s end
    return s
end
ZeD.Help.take = R.wrap
local function quote(s) return "\"" .. tostring(s) .. "\"" end
local function aText(s) return string.find(string.lower(tostring(s)), "text", 1, true) ~= nil end

Q.step(5, function()
    if not ok2(SP.available() and M.live() and M.can("BanUnbanUser"), "set-up: the server part answers and he may ban", "there " .. tostring(SP.available()) .. ", admin part " .. tostring(M.live())) then return end
    if D then D.setLockedMode("kbm") end
    local w = RT.ww()
    R.tab0, R.opened = w and w._activeTab or nil, not (w ~= nil and w:getIsVisible())
    ZeD_WorldWindow.openTab(0, "admin")
end)
for i, name in ipairs(NAMES) do
    step(5, function() if not P.held(name) then M.banTyped(name, "QA run", "perm", function(a) R.made[i] = a end) end end)
    waitFor(5, 700, function() return P.held(name) ~= nil end, function(ok)
        local a = R.made[i]
        ok2(ok, "set-up: " .. name .. " is banned", a and ("answered " .. tostring(a.ok) .. " " .. tostring(a.err)) or "no answer")
    end)
    Q.waitMs(1700)
end
waitFor(10, 600, function() local w = RT.ww(); return w ~= nil and w._activeTab == "admin" and P.st() ~= nil and P.st().tkZone ~= nil end, function(ok)
    if not ok2(ok, "set-up: the Admin tab is up") then return end
    AC.openBans(RT.ww(), P.st())
    R.card = P.st().card
end)

-- one name's two presses. from(): the second of them waits for that time
local function unban(i, what, from)
    waitFor(2, 500, function() R.hit = P.unbanOf(NAMES[i]); return R.hit ~= nil end, function(ok)
        if ok2(ok, "set-up: " .. NAMES[i] .. " has its Unban on the Bans card, " .. what, #(M.bans or {}) .. " bans held") then P.click(R.hit) end
    end)
    waitFor(1, 300, function() return P.yes() ~= nil and now() >= (from and from() or 0) end, function()
        local r = P.yes()
        if not ok2(r ~= nil, "set-up: the card's foot asks and has its Unban, " .. what) then return end
        P.t().flashText = nil
        R.pressed = now()
        P.click(r)
    end)
    waitFor(1, 900, function() return P.t().busy == nil and P.t().flashText ~= nil end, function(ok)
        R.answered = now()
        ok2(ok, "set-up: the card has an answer, " .. what)
    end)
end
unban(1, "the first")
step(1, function()
    R.first = R.answered
    ok2(not P.held(NAMES[1]) or P.t().flashText == ZeD.tr("UI_ZeD_Adm_Unbanned", NAMES[1]), "set-up: the first one is lifted", quote(P.t().flashText))
end)
unban(2, "right after", function() return (R.first or 0) + GAP end)
step(4, function()
    local when = "pressed " .. (R.pressed - R.first) .. " ms after the first one's answer, itself answered in " .. (R.answered - R.pressed) .. " ms"
    -- (later than this the server may rightly take it)
    if not ok2(R.pressed - R.first < 1300, "set-up: the second came inside the server's second and a half", when) then return end
    if not ok2(P.t().flashText ~= ZeD.tr("UI_ZeD_Adm_Unbanned", NAMES[2]) and P.held(NAMES[2]) ~= nil, "set-up: the second unban is refused, its ban is still there", quote(P.t().flashText) .. ", " .. when) then return end
    Q.check(true, "set-up: the second unban is refused, its ban is still there", when)
    R.said = R.line
    local lang = "?"
    pcall(function() lang = tostring(Translator.getLanguage():name()) end)
    if lang ~= "EN" then
        Q.skip(WORDS, "the game runs in " .. lang .. " and the words are read in English; the line is " .. quote(R.said))
    else
        local low = string.lower(tostring(R.said))
        Q.check(R.said ~= nil and not aText(R.said), WORDS, "the World window's help line is " .. quote(R.said))
        Q.check(string.find(low, "wait %d+ second") ~= nil and string.find(low, "try again", 1, true) ~= nil,
            "A15 a refused unban still says how long to wait and to try again", quote(R.said))
    end
    getCore():TakeFullScreenshot("zqa_mp_answers2_unban.png")
end)
Q.waitMs(1700)

-- the sentence for no answer at all, by a stand-in for the server: a line to look at
waitFor(2, 500, function() R.hit = P.unbanOf(NAMES[2]); return R.hit ~= nil end, function(ok) if ok then P.click(R.hit) end end)
waitFor(1, 300, function() return P.yes() ~= nil end, function(ok)
    if not ok then Q.say("note: the sentence for no answer was not looked at: the card did not ask"); return end
    local real = M.unban
    M.unban = function(_, cb) cb({ ok = false, err = "fail" }) end
    P.t().flashText = nil
    local good, err = pcall(P.click, P.yes())
    M.unban = real
    if not good then Q.say("note: the sentence for no answer was not looked at: " .. tostring(err)); return end
    R.silent = true
end)
step(4, function()
    if not R.silent then return end
    local s = P.t().flashText
    if aText(s) then Q.say("MANUAL an unban the server gives no answer to says " .. quote(s) .. ": the same talk of a text. The point on the list names the refusal alone, so it is for Build to say whether this one goes with it")
    else Q.say("note: an unban the server gives no answer to says " .. quote(s)) end
end)

unban(2, "after the wait")
step(4, function()
    Q.check(P.t().flashText == ZeD.tr("UI_ZeD_Adm_Unbanned", NAMES[2]), "A15 tried again after that wait, the ban is lifted", quote(P.t().flashText))
end)

-- ===================================================================== C5: the boxes that hold words ZeD put there itself
-- (a set-up of its own: what fails above leaves this out, what fails here leaves out nothing above)
-- a button of the open card where it is drawn, by its id; its row is scrolled into view when it is not
function P.ctl(id)
    local t = P.t()
    if not (t and t.items and not t.busy and not t.confirm) then return nil end
    for _, h in ipairs(t.hits or {}) do
        if h.c and h.c.id == id and not h.c.disabled and h.y >= t.csy and h.y + h.h <= t.csy + t.csh then return h end
    end
    local maxOff = math.max(0, (t.listH or 0) - (t.csh or 0))
    for _, it in ipairs(t.items) do
        for _, c in ipairs(it.ctls or {}) do
            if c.id == id and maxOff > 0 and it.y then t.scroll:setScrollPos(math.max(0, math.min(1, (it.y + (c.dy or 0) - t.csh / 3) / maxOff))) end
        end
    end
    return nil
end
function P.box(key) return TC._D.fieldOf(RT.ww(), key) end
function P.boxText(key) local b = P.box(key); return b and tostring(b:getText()) or "" end
function P.home()
    local w, st = RT.ww(), P.st()
    for _ = 1, 4 do if st.card then TC.back(w, st) end end
end
-- the board as it stood, with this message of the day
function P.board(motd)
    local b, e = R.board, CM.view.edit
    return { motd = motd, appeal = b.appeal, ask = b.ask, reask = b.reask, base = e.base, rules = b.rules }
end
local function kept(what, wanted, extra)
    local lang = "?"
    pcall(function() lang = tostring(Translator.getLanguage():name()) end)
    if lang ~= "EN" then Q.skip("353 C5 " .. what, "the game runs in " .. lang .. " and the words are read in English; the line is " .. quote(R.line)); return end
    Q.check(R.line ~= nil and aText(R.line) == wanted, "353 C5 " .. what, "the World window's help line is " .. quote(R.line) .. extra)
end

step(5, function()
    P.home()
    local v = CM.view
    if not ok2(CM.live() and v.edit ~= nil and CM.canRules() and CM.canNews() and not CM.frozen(), "set-up: he may write the rules and the news", "live " .. tostring(CM.live())) then return end
    local b = { motd = v.motd or "", appeal = v.appeal or "", ask = v.edit.ask == true, reask = v.edit.reask == true, rules = { n = v.rules.n } }
    for i = 1, v.rules.n do b.rules[i] = { id = v.rules[i].id, text = v.rules[i].text } end
    R.board = b
    if b.motd == "" then CM.save(P.board("ZeD QA: the message of the day"), function(a) R.saved = a end) end
    CM.post("ZeD QA: a post to pin", false, function(a) R.posted = a end)
end)
waitFor(5, 900, function()
    if not (R.posted and R.posted.ok and CM.view.motd ~= "") then return false end
    for i = 1, CM.view.news.n or 0 do if CM.view.news[i].id == R.posted.id then return true end end
    return false
end, function(ok)
    if ok2(ok, "set-up: the server has a message of the day and a post", "the post " .. tostring(R.posted and (R.posted.err or R.posted.ok)) .. ", the message " .. tostring(R.saved and (R.saved.err or R.saved.ok))) then
        ZeD.CommunityCards.openEdit(RT.ww(), P.st())
    end
end)
-- (Dec 24 2026: a card makes a text box when it is first drawn, and at 1280x800 the News part lies under the view: brought into view here)
local function shown(key)
    if P.box(key) then return true end
    local t = P.t()
    local maxOff = math.max(0, (t.listH or 0) - (t.csh or 0))
    for _, it in ipairs(t.items or {}) do
        if it.key == key and maxOff > 0 and it.y then t.scroll:setScrollPos(math.max(0, math.min(1, (it.y - t.csh / 3) / maxOff))) end
    end
    return false
end
waitFor(10, 400, function() return P.st().card ~= nil and P.st().card.kind == "cmedit" and shown("cm:motd") and shown("cm:post") and P.t().hits ~= nil end, function(ok)
    ok2(ok and P.boxText("cm:motd") ~= "" and P.boxText("cm:post") == "", "set-up: the Rules and news card holds the message of the day in its box, and nothing is typed for a new post", quote(P.boxText("cm:motd")) .. ", " .. quote(P.boxText("cm:post")))
end)
-- Pin, and again as soon as it is answered, until one comes inside the server's half second
local function pins(what)
    step(1, function() R.pins, R.refused = 0, nil end)
    waitFor(1, 900, function()
        local t = P.t()
        if t.busy then return false end
        if R.pins > 0 and t.flashText ~= nil and t.flashText ~= ZeD.tr("UI_ZeD_Cm_PinnedDone") and t.flashText ~= ZeD.tr("UI_ZeD_Cm_Unpinned") then R.refused = t.flashText; return true end
        if R.pins >= 12 then return true end
        local h = P.ctl("cmpin:" .. tostring(R.posted.id))
        if h then t.flashText, R.pins = nil, R.pins + 1; P.click(h) end
        return false
    end, function() ok2(R.refused ~= nil, "set-up: the server refuses a Pin pressed too soon, " .. what, R.pins .. " presses") end)
end
pins("nothing typed")
step(4, function()
    local low = string.lower(tostring(R.line))
    ok2(string.find(low, "wait", 1, true) ~= nil or aText(R.line), "set-up: the refusal is in the help line", quote(R.line))
    kept("with nothing typed on the Rules and news card, a Pin pressed too soon says nothing about a text (look at zqa_mp_answers2_kept)", false, ", after " .. R.pins .. " presses")
    getCore():TakeFullScreenshot("zqa_mp_answers2_kept.png")
end)
Q.waitMs(1800)
step(5, function() TC._D.setField(RT.ww(), "cm:post", "ZeD QA: half a post") end)
pins("half a post typed")
step(4, function()
    kept("with half a post typed there, the same refusal says that the text is kept", true, ", the box holds " .. quote(P.boxText("cm:post")))
    Q.check(P.boxText("cm:post") == "ZeD QA: half a post", "353 C5 and the half post is still in its box", quote(P.boxText("cm:post")))
end)
step(3, function()
    TC._D.setField(RT.ww(), "cm:post", "")
    P.home()
    for _, r in ipairs(M.roles()) do
        local new = false
        for _, d in ipairs(r.defaults) do if d == "defaultForNewUser" then new = true end end
        if not R.role and r.desc ~= "" and not new then R.role = r.name end
    end
    if ok2(R.role ~= nil and M.can("RolesWrite"), "set-up: a role with a description, not the one new players get", #M.roles() .. " roles") then AC.openRole(RT.ww(), P.st(), R.role) end
end)
waitFor(4, 600, function()
    local c = P.st().card
    if not (c and c.kind == "role" and P.box("rdesc") ~= nil and P.boxText("rdesc") ~= "") then return false end
    R.hit = P.ctl("def")
    return R.hit ~= nil
end, function(ok)
    if not ok2(ok, "set-up: the card of the role " .. tostring(R.role) .. " has its words in the box and its button for new players") then return end
    -- (the stand-in stays until the put-back: that role must never become the one new players get)
    R.defaultRole = M.defaultRole
    M.defaultRole = function(_, cb) cb({ ok = false, err = "fail" }) end
    P.t().flashText = nil
    local good, err = pcall(P.click, R.hit)
    ok2(good and P.t().flashText ~= nil, "set-up: the button's press has an answer", tostring(err))
end)
step(4, function() kept("with nothing typed on a role's card, no answer from the server (a stand-in) says nothing about a text", false, ", the box holds " .. quote(P.boxText("rdesc"))) end)

-- ===================================================================== put back
Q.mark()
Q.waitMs(3200)   -- (the server takes a save of the board once in three seconds, a post's own once in half a second)
Q.step(1, function()
    if R.defaultRole then M.defaultRole = R.defaultRole end
    if P.st() and P.st().card and P.st().card.kind == "cmedit" then TC._D.setField(RT.ww(), "cm:post", "") end
    if R.posted and R.posted.ok then CM.del(R.posted.id, function(a) R.gone = a end) end
end)
Q.waitFor(10, 600, function() return not (R.posted and R.posted.ok) or R.gone ~= nil end, function()
    if R.posted and R.posted.ok and not (R.gone and R.gone.ok) then Q.check(false, "put back: the post is off the board", tostring(R.gone and R.gone.err)) end
    if R.board and CM.view and CM.view.motd ~= R.board.motd then CM.save(P.board(R.board.motd), function(a) R.back = a end) end
end)
Q.waitFor(10, 600, function() return not R.board or CM.view.motd == R.board.motd end, function(ok)
    if not ok then Q.check(false, "put back: the message of the day is what it was", quote(CM.view.motd) .. ", " .. tostring(R.back and (R.back.err or R.back.ok))) end
end)
for _, name in ipairs(NAMES) do
    Q.waitMs(1700)
    Q.step(1, function() local b = P.held(name); if b then M.unban(b) end end)
end
Q.waitFor(10, 700, function() return not P.held(NAMES[1]) and not P.held(NAMES[2]) end, function(ok)
    if not ok then Q.check(false, "put back: neither name is banned by ZeD any more", #(M.bans or {}) .. " bans held") end
    if ZeD.Help.take == R.wrap then ZeD.Help.take = R.take end
    if D then D.setLockedMode(nil) end
    local w, st = RT.ww(), P.st()
    for _ = 1, 4 do if R.card and st and st.card then TC.back(w, st) end end
    if R.opened and w then ZeD_WorldWindow.close(0)
    elseif R.tab0 and R.tab0 ~= "admin" then RT.worldTab(R.tab0) end
end)
Q.start()
