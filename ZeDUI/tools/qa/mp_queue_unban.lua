-- ZeDUI/tools/qa/mp_queue_unban.lua  (Dec 23 2026, QA; tag mp_qunban): on the admin's client, punch 350: two unbans one right
-- after the other. The server takes one unban in a second and a half (AL.BAN_MS), and the second one used to be answered
-- "Wait 1 seconds, then try again". After rt_kit.lua; it needs nobody else on the server.
-- What it does: two names nobody holds are banned for good (as mp_admin.lua does; never an IP: every player here is
-- 127.0.0.1), then on the Admin tab's Bans card, with the mouse where the buttons are drawn, the first name's Unban and the
-- question's Unban, and 0.7 s after the answer the same for the second. (Inside the first half second the server would say 2
-- seconds, and rightly: a hand needs longer than that for the two presses.)
-- What it checks: the second one is refused, and what the World window's help line then shows is the sentence for one second,
-- whole enough to read "Wait 1 second, then try again"; the ban stays on the list; after that second the same presses lift it.
-- Picture: zqa_mp_queue_unban.png, the help line at the foot of the World window.
-- What it puts back: both bans lifted, the card shut, the tab that was up before, the World window shut if it was.
if not RT then error("mp_queue_unban: rt_kit.lua first") end
if not isClient() then error("mp_queue_unban: this one is for the test server") end
local Q = RT.make("mp_qunban")
Q.maySkip = {}
Q.maxMs = 150000
local M, AC, TC, S = ZeD.Admin, ZeD.AdminCards, ZeD.TicketCards, ZeD.ServerPart
local D = ZeD.Input and ZeD.Input.Detector
local NAMES = { "zedqa_queue1", "zedqa_queue2" }
local GAP = 700                     -- (ms from the first one's answer to the second press)
local R, P = { made = {} }, {}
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
function P.st() local w = RT.ww(); return w and w._adminTab end
function P.t() local st = P.st(); return st and TC.qaState(st) end
function P.held(name) for _, b in ipairs(M.bans or {}) do if b.user == name then return b end end return nil end
-- a press on the World window's tab, through its own handler
function P.click(r)
    local d = RT.ww()._drawerPanel
    d:onMouseDown(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2))
    if d.onMouseUp then d:onMouseUp(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2)) end
end
-- the row of a name on the Bans card, and its Unban where it is drawn; scrolled into view when it is not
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
-- the part of it that has room (as _drawHelpLine cuts it)
function P.shown()
    local w, T = RT.ww(), ZeD.T
    local grow = w.resizable and w:resizeWidgetHeight() or 0
    return ZeD.Atoms.truncateText(R.line or "", T.fontF2, w.width - grow - T.px(10) - T.px(10))
end

Q.step(5, function()
    R.can = Q.check(S.available() and M.live() and M.can("BanUnbanUser"), "set-up: the server part answers and he may ban", "there " .. tostring(S.available()) .. ", admin part " .. tostring(M.live()))
    if D then D.setLockedMode("kbm") end
    local w = RT.ww()
    R.tab0, R.opened = w and w._activeTab or nil, w == nil
    ZeD_WorldWindow.openTab(0, "admin")
end)
-- two bans, over the server's own second and a half apart
for i, name in ipairs(NAMES) do
    Q.step(5, function()
        if not R.can or P.held(name) then return end
        M.banTyped(name, "QA run", "perm", function(a) R.made[i] = a end)
    end)
    Q.waitFor(5, 700, function() return not R.can or P.held(name) ~= nil end, function(ok)
        local a = R.made[i]
        R.can = Q.check(ok and P.held(name) ~= nil, "set-up: " .. name .. " is banned", a and ("answered " .. tostring(a.ok) .. " " .. tostring(a.err)) or "no answer") and R.can
    end)
    Q.waitMs(1700)
end
Q.waitFor(10, 600, function() local w = RT.ww(); return w ~= nil and w._activeTab == "admin" and P.st() ~= nil and P.st().tkZone ~= nil end, function(ok)
    R.can = Q.check(ok, "set-up: the Admin tab is up") and R.can
    if R.can then AC.openBans(RT.ww(), P.st()); R.card = P.st().card end
end)

-- one name's two presses; after: the time the second of them waits for
local function unban(i, what, after)
    Q.waitFor(2, 500, function() R.hit = R.can and P.unbanOf(NAMES[i]) or nil; return not R.can or R.hit ~= nil end, function(ok)
        if not R.can then return end
        R.can = Q.check(ok, "set-up: " .. NAMES[i] .. " has its Unban on the Bans card, " .. what, ok and "" or "rows " .. #(M.bans or {}))
        if ok then P.click(R.hit) end
    end)
    Q.waitFor(1, 300, function() return not R.can or (P.yes() ~= nil and now() >= (after and after() or 0)) end, function()
        if not R.can then return end
        local r = P.yes()
        R.can = Q.check(r ~= nil, "set-up: the foot asks and has its Unban, " .. what)
        if not r then return end
        P.t().flashText = nil
        R.pressed = now()
        P.click(r)
    end)
    Q.waitFor(1, 900, function() return not R.can or (P.t().busy == nil and P.t().flashText ~= nil) end, function() R.answered = now() end)
end
unban(1, "the first")
Q.step(1, function()
    if not R.can then return end
    R.first = R.answered
    R.can = Q.check(P.t().flashText == ZeD.tr("UI_ZeD_Adm_Unbanned", NAMES[1]), "set-up: the first one is lifted", tostring(P.t().flashText) .. ", " .. (R.answered - R.pressed) .. " ms")
end)
unban(2, "right after", function() return (R.first or 0) + GAP end)
Q.step(4, function()
    if not R.can then return end
    local when = "pressed " .. (R.pressed - R.first) .. " ms after the first one's answer, itself answered in " .. (R.answered - R.pressed) .. " ms"
    local shown = P.shown()
    -- (later than this the server may rightly take it)
    Q.check(R.pressed - R.first < 1300, "set-up: the second came inside the server's second and a half", when)
    -- (its opening words only: what may follow them is not this item's, and mp_answers2_unban.lua reads the rest)
    Q.check(string.find(tostring(R.line), "Wait 1 second, then try again", 1, true) == 1, "350: the second unban right after the first is told to wait 1 second", "\"" .. tostring(R.line) .. "\", " .. when)
    Q.check(string.find(shown, "Wait 1 second, then try again", 1, true) == 1, "350: the help line has room for \"Wait 1 second, then try again\"", "it shows \"" .. shown .. "\"")
    Q.check(P.held(NAMES[2]) ~= nil, "350: the ban it was refused for is still there")
    getCore():TakeFullScreenshot("zqa_mp_queue_unban.png")
end)
Q.waitMs(1700)
Q.step(1, function()
    if R.can then Q.say("MANUAL look at zqa_mp_queue_unban.png: the line at the foot of the World window says \"Wait 1 second, then try again\"; the Bans card over it still lists " .. NAMES[2]) end
end)
unban(2, "after the wait")
Q.step(4, function()
    if not R.can then return end
    Q.check(R.line == ZeD.tr("UI_ZeD_Adm_Unbanned", NAMES[2]), "350: tried again after that second, it is lifted", "\"" .. tostring(R.line) .. "\"")
end)

-- ===================================================================== put back
Q.mark()
for _, name in ipairs(NAMES) do
    Q.waitMs(1700)
    Q.step(1, function() local b = P.held(name); if b then M.unban(b) end end)
end
Q.waitFor(10, 700, function() return not P.held(NAMES[1]) and not P.held(NAMES[2]) end, function(ok)
    Q.check(ok, "put back: neither name is banned by ZeD any more", #(M.bans or {}) .. " bans held")
    if ZeD.Help.take == R.wrap then ZeD.Help.take = R.take end
    if D then D.setLockedMode(nil) end
    local w = RT.ww()
    local st = P.st()
    if R.card and st and st.card == R.card then TC.back(w, st) end
    if R.tab0 and R.tab0 ~= "admin" then RT.worldTab(R.tab0)
    elseif R.opened and w then ZeD_WorldWindow.close(0) end
end)
Q.start()
