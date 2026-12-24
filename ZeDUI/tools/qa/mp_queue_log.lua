-- ZeDUI/tools/qa/mp_queue_log.lua  (Dec 23 2026, QA; tag mp_qlog): on the admin's client, right after mp_queue_21.lua on the
-- second player's: punch 350, what the Log card says when one command was dropped. It used to read "1 commands dropped so far";
-- there is a text for one now (UI_ZeD_Log_A_Rate1). After rt_kit.lua.
-- What it does: asks the server for the log's page (the Log card's own way, mp_rate_log.lua) until his "rate limit" line is
-- there, then opens the Log card on the Admin tab with the same filters and reads the row it draws.
-- What it checks: one line in the last ten minutes, and the row says "bob went over the rate limit, 1 command dropped so far".
-- Picture: zqa_mp_queue_log.png.
-- What it puts back: the card shut, the Log's page dropped, the tab that was up before, the World window shut if it was.
if not RT then error("mp_queue_log: rt_kit.lua first") end
if not isClient() then error("mp_queue_log: this one is for the test server") end
local Q = RT.make("mp_qlog")
Q.maySkip = {}
Q.maxMs = 80000
local S, Lm = ZeD.ServerPart, ZeD.Logs
local TC, LC = ZeD.TicketCards, ZeD.LogCards
local WHO, WORDS = "bob", "1 command dropped so far"
local SINCE = getTimestamp() - 600
local R, P = { n = 0 }, {}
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
function P.lines()
    local out, words = {}, {}
    for _, r in ipairs(Lm.page and Lm.page.rows or {}) do
        if r.what == "rate limit" and r.who == WHO and (r.t or 0) >= SINCE then
            out[#out + 1] = r
            words[#words + 1] = "\"" .. tostring(r.text) .. "\""
        end
    end
    return out, words
end
-- the page asked for, again when it did not come in three seconds or the line is not on it yet, five times at most
Q.waitFor(5, 1400, function()
    if not (S.available() and S.lg == true) then return false end
    if R.asked and Lm.page and Lm.page.qid == Lm.qid then
        if #P.lines() >= 1 then return true end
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
    local lines, words = P.lines()
    R.go = Q.check(came and #lines == 1 and string.match(tostring(lines[1].text), "(%d+) dropped so far") == "1", "set-up: the server's log has one rate limit line of his, for one command",
        "page " .. tostring(came) .. ", asked " .. R.n .. " times, refused " .. tostring(R.err) .. ", " .. #lines .. " lines" .. ((#words > 0) and (": " .. table.concat(words, ", ")) or ""))
    if not came or #lines == 0 then R.go = false; return end
    R.go = true   -- (more than one line: the card is read all the same)
    Lm.close()
    local w = RT.ww()
    R.tab0, R.opened = w and w._activeTab or nil, w == nil
    ZeD_WorldWindow.openTab(0, "admin")
end)
Q.waitFor(20, 900, function()
    local w = RT.ww()
    return not R.go or (w ~= nil and w._activeTab == "admin" and w._adminTab ~= nil and w._adminTab.tkZone ~= nil)
end, function(ok)
    if not R.go then return end
    local w = RT.ww()
    if not Q.check(ok, "set-up: the Admin tab is up", "tab " .. tostring(w and w._activeTab)) then R.go = false; return end
    local st = w._adminTab
    LC.qaOpen(w, st)
    -- (the filters as his presses would leave them, before the card's first read)
    if st.card then st.card.kindF, st.card.who, st.card.when, st.card.find = "admin", WHO, "hour", "rate limit" end
    R.card = st.card
end)
Q.waitFor(10, 1200, function()
    if not (R.go and R.card) then return true end
    local st = RT.ww() and RT.ww()._adminTab
    if not (st and st.card == R.card and Lm.page) then return false end
    for _, it in ipairs(TC.qaState(st).items or {}) do
        if it.k == "lline" and it.r.what == "rate limit" and it.r.who == WHO and it.lines then R.item = it; return true end
    end
    return false
end, function()
    if not R.go then return end
    local it = R.item
    local text, drawn = it and tostring(it.text) or "", {}
    -- (the lines it was cut into, joined again: what is drawn, not only what was meant)
    for _, l in ipairs(it and it.lines or {}) do drawn[#drawn + 1] = tostring(l) end
    drawn = string.gsub(table.concat(drawn, " "), "%s+", " ")
    Q.check(it ~= nil and string.find(text, WORDS, 1, true) ~= nil and string.find(drawn, WORDS, 1, true) ~= nil and string.find(text, "1 commands", 1, true) == nil,
        "350: the Log card's row says \"" .. WORDS .. "\"", "the text \"" .. text .. "\", drawn as \"" .. drawn .. "\"")
    Q.check(it ~= nil and string.find(text, WHO .. " ", 1, true) == 1 and string.find(text, "UI_ZeD", 1, true) == nil and string.find(text, "%1", 1, true) == nil,
        "350: the row names him and has no key or empty place in it", "\"" .. text .. "\"")
end)
Q.step(30, function() if R.item then getCore():TakeFullScreenshot("zqa_mp_queue_log.png") end end)
Q.waitMs(1500)
Q.step(1, function()
    if R.item then Q.say("MANUAL look at zqa_mp_queue_log.png: the Log card's row reads \"bob went over the rate limit, 1 command dropped so far\", whole and with nothing over it") end
end)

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
