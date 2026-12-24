-- ZeDUI/tools/qa/mp_rate_log.lua  (Dec 23 2026, QA; tag mp_rlog): on the admin's client, between the second player's scripts:
-- what the server's log says about that player and the limit of punch 341's rate-1 (twenty commands in any five seconds). After
-- rt_kit.lua and mp_rate_rules.lua, whose global ZEDQA_RATE_A says since when to count and which look this is.
-- general() in ZeD_ServerCore.lua writes "rate limit" for a player at the first command it drops and then at most once a
-- minute, with the number dropped so far; so a line always counts up to the command that made it write. What mp_left.txt
-- makes of that, look by look (each rate-1):
--   1  after he agreed and sent his ticket (mp_rate.lua): no line. With ten commands in five seconds there is one here
--   2  after the first 26 at once (mp_rate_edge.lua): one line, "1 dropped so far", not one a command
--   3  after the second 26, over a minute later: a second line, "7 dropped so far": the six of the first round and the first
--      of the second. With ten commands in five seconds it says 17 or more
-- It asks for the page as the Log card does (ZeD.Logs.ask); on look 2 the card itself is opened on the Admin tab and has to
-- show the line in words, with a picture for a person: zqa_mp_rlog_2_card.png.
-- What it puts back: the card shut, the Log's page dropped, the tab that was up before, the World window shut if it was.
if not RT then error("mp_rate_log: rt_kit.lua first") end
if not isClient() then error("mp_rate_log: this one is for the test server") end
local Q = RT.make("mp_rlog")
Q.maySkip = {}
Q.maxMs = 80000
local S, Lm = ZeD.ServerPart, ZeD.Logs
local TC, LC = ZeD.TicketCards, ZeD.LogCards
local G = ZEDQA_RATE_A or {}
ZEDQA_RATE_A = G
G.looks = (G.looks or 0) + 1
local look = G.looks
local WHO = "bob"
local R = { n = 0 }
local P = {}
local function now() return getTimestampMs() end
function P.down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = now() + 600000
end
do
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) P.down(RT.ww()); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() P.down(RT.ww()); return cond() end, fn) end
end

-- his rate limit lines on the page that came, newest first, since the first script of the list
function P.lines()
    local out, words = {}, {}
    for _, r in ipairs(Lm.page and Lm.page.rows or {}) do
        if r.what == "rate limit" and r.who == WHO and (r.t or 0) >= (G.t0 or 0) then
            out[#out + 1] = r
            words[#words + 1] = "\"" .. tostring(r.text) .. "\""
        end
    end
    return out, words
end
-- the page asked for, again after three seconds with no page (a read that was refused or lost), five times at most
Q.waitFor(5, 1400, function()
    if not (S.available() and S.lg == true) then return false end
    if R.asked and Lm.page and Lm.page.qid == Lm.qid then
        -- (a line missing may still be on its way: read again, twice)
        if #P.lines() >= look - 1 or R.n >= 3 then return true end
        if now() - R.asked < 2000 then return false end
    elseif R.asked and now() - R.asked < 3000 then
        return false
    end
    if R.n >= 5 then return true end
    R.n, R.asked = R.n + 1, now()
    Lm.ask({ kind = "admin", who = WHO, when = "hour", find = "rate limit" }, function(a) R.err = a.err end)
    return false
end, function()
    local came = Lm.page ~= nil and Lm.page.qid == Lm.qid
    R.lines, R.words = P.lines()
    local all = #R.lines .. " lines since the run began" .. ((#R.words > 0) and (": " .. table.concat(R.words, ", ")) or "") .. "; look " .. look
    Q.check(came and G.t0 ~= nil and look <= 3, "set-up: the server's log can be read", "page " .. tostring(came) .. ", asked " .. R.n .. " times, refused " .. tostring(R.err) .. ", log here "
        .. tostring(S.lg) .. ", counting since " .. tostring(G.t0) .. ", look " .. look)
    if not came then return end
    if look == 1 then
        Q.check(#R.lines == 0, "rate-1 the server dropped nothing of his as he agreed and pressed Send", all)
    elseif look == 2 then
        Q.check(#R.lines == 1, "rate-1 the server's log has one rate limit line for the commands over the limit", all)
        local r = R.lines[1]
        if r then
            Q.check(string.match(tostring(r.text), "(%d+) dropped so far") == "1", "rate-1 the line is written at the first command dropped", "\"" .. tostring(r.text) .. "\"")
        end
    else
        Q.check(#R.lines == 2, "rate-1 over a minute later the next one dropped writes a second line", all)
        local n = R.lines[1] and tonumber(string.match(tostring(R.lines[1].text), "(%d+) dropped so far")) or nil
        -- (seven when nothing of his game's own slipped in between; a few more when it did)
        Q.check(#R.lines == 2 and n ~= nil and n >= 7 and n <= 10, "rate-1 that line counts the six the first round dropped, and its own", "it says " .. tostring(n))
    end
end)

-- ===================================================================== the card, on look 2
if look == 2 then
    Q.step(5, function()
        Lm.close()
        local w = RT.ww()
        R.tab0 = w and w._activeTab or nil
        R.opened = w == nil
        ZeD_WorldWindow.openTab(0, "admin")
    end)
    Q.waitFor(20, 900, function()
        local w = RT.ww()
        return w ~= nil and w._activeTab == "admin" and w._adminTab ~= nil and w._adminTab.tkZone ~= nil
    end, function(ok)
        local w = RT.ww()
        Q.check(ok, "set-up: the Admin tab is up", "tab " .. tostring(w and w._activeTab))
        if not ok then return end
        local st = w._adminTab
        LC.qaOpen(w, st)
        local card = st.card
        -- (the filters as his presses would leave them, before the card's first read)
        if card then card.kindF, card.who, card.when, card.find = "admin", WHO, "hour", "rate limit" end
        R.card = card
    end)
    Q.waitFor(10, 1200, function()
        if not R.card then return true end
        local w = RT.ww()
        local st = w and w._adminTab
        if not (st and st.card == R.card and Lm.page) then return false end
        for _, it in ipairs(TC.qaState(st).items or {}) do
            if it.k == "lline" and it.r.what == "rate limit" and it.r.who == WHO and it.lines then R.item = it; return true end
        end
        return false
    end, function()
        local it = R.item
        local text = it and tostring(it.text) or ""
        -- (in words: his name and the number, and neither the server's own text, which the card falls back on when it can't
        -- read a line, nor a translation's key or an empty place in it)
        local raw = nil
        for _, s in ipairs({ "general limit", "UI_ZeD", "%1" }) do if string.find(text, s, 1, true) then raw = s end end
        Q.check(it ~= nil and #it.lines > 0 and string.find(text, WHO .. " ", 1, true) == 1 and string.match(text, "%d+") == "1" and raw == nil,
            "rate-1 the Log card shows the line in words", "\"" .. text .. "\", tag " .. tostring(it and it.tag) .. ", card " .. tostring(R.card ~= nil)
            .. (raw and (", raw words in it: " .. raw) or ""))
    end)
    Q.step(10, function() getCore():TakeFullScreenshot("zqa_mp_rlog_2_card.png") end)
    Q.waitMs(1500)
    Q.step(1, function() Q.say("MANUAL look at zqa_mp_rlog_2_card.png: the Log card with the rate limit line, its words whole and nothing over them") end)
end

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    local w = RT.ww()
    local st = w and w._adminTab
    if R.card and st and st.card == R.card then TC.back(w, st) end
    Lm.close()
    if R.tab0 and R.tab0 ~= "admin" then RT.worldTab(R.tab0)
    elseif R.opened and w then ZeD_WorldWindow.close(0) end
end)
Q.start()
