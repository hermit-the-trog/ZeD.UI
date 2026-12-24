-- ZeDUI/tools/qa/mp_queue_claim.lua  (Dec 23 2026, QA; tag mp_qclaim): on the admin's client, punch 350: two vehicle claims one
-- right after the other. The server takes one claim a second from a player (CLAIM_MS), and the second one used to be answered
-- "Wait 1 seconds, then try again". After rt_kit.lua; it needs nobody else on the server, and the shim's ZeDQA.carspawn.
-- What it does: vehicle claims are turned on (Server extras, off on a new server), two cars are put beside him on the open
-- strip mp_b7_dash_stage.lua uses, and on the World window's Vehicle tab, with the mouse where things are drawn: Claim on the
-- first car, the second car's tab, Claim on that, all inside the second.
-- What it checks: the first is claimed, the second is refused, and the words over his head are the sentence for one second,
-- "Wait 1 second, then try again."; after the second the same press claims it.
-- Pictures: zqa_mp_queue_claim_1.png with the windows out of the way for that moment (at 1280 by 800 they may lie over his
-- head), and _2.png with them back.
-- What it puts back: his claims let go, the cars taken away, Server extras as they were, him where he stood, the tab and window.
if not RT then error("mp_queue_claim: rt_kit.lua first") end
if not isClient() then error("mp_queue_claim: this one is for the test server") end
local Q = RT.make("mp_qclaim")
Q.maySkip = {}
Q.maxMs = 170000
local E, Ex, S = ZeD.Extras, ZeD.Ex, ZeD.ServerPart
local D = ZeD.Input and ZeD.Input.Detector
local p = RT.p
local SITE = { x = 925, y = 13040 }
local R, P = { ids = {}, said = {}, saved = {}, seen = {} }, {}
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
function P.near(x, y) return math.abs(p:getX() - x) < 3 and math.abs(p:getY() - y) < 3 end
function P.goTo(x, y) SendCommandToServer("/teleportto " .. x .. "," .. y .. ",0") end
function P.car(id)
    local it = getCell():getVehicles():iterator()
    while it:hasNext() do
        local v = it:next()
        if v:getId() == id then return v end
    end
    return nil
end
-- the Vehicle tab's own state, a thing drawn on it and a press there
function P.s() local w = RT.ww(); return w and w._mech end
function P.shown() local s = P.s(); local e = s and s.vehicles and s.vehicles[s.idx or 1]; return e and e.id end
function P.tabOf(id)
    local s = P.s()
    for i, e in ipairs(s and s.vehicles or {}) do if e.id == id then return s.byId and s.byId["mech:veh:" .. i] end end
    return nil
end
function P.claimBtn(id)
    if P.shown() ~= id then return nil end
    local z = P.s().byId and P.s().byId["mech:xclaim"]
    if z and not z.disabled then return z end
    return nil
end
function P.click(z) RT.ww()._drawerPanel:onMouseDown(z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)) end
function P.saidSince(t) for _, e in ipairs(R.said) do if e.at >= t then return e end end return nil end

R.tap = function(module, command, args)
    if module == "ZeDQA" and command == "carspawn" then R.spawned = args or {} end
end
Events.OnServerCommand.Add(R.tap)
-- the words over his head: ZeD's own call, read as it goes by
R.say = E.say
R.wrap = function(text, good)
    R.said[#R.said + 1] = { at = now(), text = text, good = good }
    return R.say(text, good)
end
E.say = R.wrap

Q.step(5, function()
    R.can = Q.check(S.available() and E.live(), "set-up: the server part answers with its extras", "there " .. tostring(S.available()) .. ", extras " .. tostring(E.set ~= nil))
    if D then D.setLockedMode("kbm") end
    local w = RT.ww()
    R.tab0, R.opened = w and w._activeTab or nil, w == nil
    R.x0, R.y0 = math.floor(p:getX()), math.floor(p:getY())
    if not R.can then return end
    R.was = Ex.clean(E.set)
    local set = Ex.clean(E.set)
    set.vc.on, set.vc.per = true, 5
    E.save(set, function(a) R.saved = a end)
    P.goTo(SITE.x, SITE.y)
end)
Q.waitFor(5, 2400, function()
    return not R.can or (E.claimsOn() and P.near(SITE.x, SITE.y) and getCell():getGridSquare(SITE.x - 3, SITE.y, 0) ~= nil and getCell():getGridSquare(SITE.x + 3, SITE.y, 0) ~= nil)
end, function(ok)
    if not R.can then return end
    R.can = Q.check(ok, "set-up: vehicle claims are on, and he is at the open strip", "claims " .. tostring(E.claimsOn()) .. " (saved " .. tostring(R.saved.ok) .. " " .. tostring(R.saved.err) .. "), at "
        .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
end)
Q.waitMs(2000)
for i, dx in ipairs({ 3, -3 }) do
    Q.step(5, function()
        R.spawned = nil
        if R.can then sendClientCommand(p, "ZeDQA", "carspawn", { x = SITE.x + dx, y = SITE.y, z = 0, script = "Base.CarNormal" }) end
    end)
    Q.waitFor(5, 700, function() return not R.can or (R.spawned ~= nil and R.spawned.veh ~= nil and P.car(R.spawned.veh) ~= nil) end, function(ok)
        if not R.can then return end
        R.ids[i] = R.spawned and R.spawned.veh
        R.can = Q.check(ok, "set-up: car " .. i .. " stands beside him", "the server made it " .. tostring(R.spawned and R.spawned.ok) .. ", number " .. tostring(R.ids[i]))
    end)
end
-- (the tab is there only once the window has seen a car, so it is asked for until it is up)
Q.waitFor(20, 900, function()
    local w = RT.ww()
    if not R.can then return true end
    if not (w and w._activeTab == "vehicle") then ZeD_WorldWindow.openTab(0, "vehicle"); return false end
    return P.tabOf(R.ids[1]) ~= nil and P.tabOf(R.ids[2]) ~= nil
end, function(ok)
    if R.can then R.can = Q.check(ok, "set-up: the Vehicle tab is up with a tab for each car", "tab " .. tostring(RT.ww() and RT.ww()._activeTab) .. ", " .. #((P.s() or {}).vehicles or {}) .. " cars") end
end)
-- each car's tab once, so what the server says of it is there before the presses that count
for _, i in ipairs({ 2, 1 }) do
    Q.step(25, function() if R.can and P.shown() ~= R.ids[i] then P.click(P.tabOf(R.ids[i])) end end)
    Q.waitFor(5, 700, function() return not R.can or P.claimBtn(R.ids[i]) ~= nil end, function(ok)
        if R.can then R.can = Q.check(ok, "set-up: car " .. i .. " has its Claim button, not gray", "shown " .. tostring(P.shown()) .. ", why gray " .. tostring(ZeD.ExtrasCards.claimWhy(E.car(P.car(R.ids[i]))))) end
    end)
end
Q.waitMs(1100)

-- the presses that count
Q.step(5, function() if R.can then R.t1 = now(); P.click(P.claimBtn(R.ids[1])) end end)
Q.step(4, function() if R.can then P.click(P.tabOf(R.ids[2])) end end)
Q.waitFor(1, 40, function() return not R.can or P.claimBtn(R.ids[2]) ~= nil end, function(ok)
    if not R.can then return end
    R.t2 = now()
    R.can = Q.check(ok and R.t2 - R.t1 < 800, "set-up: Claim on the second car is pressed inside the second", (R.t2 - R.t1) .. " ms after the first")
    if ok then P.click(P.claimBtn(R.ids[2])) end
end)
Q.waitFor(1, 900, function() return not R.can or #R.said >= 2 end, function() if R.can then R.clock = p:getHaloTimerCount() end end)
Q.step(1, function()
    if not R.can then return end
    local all = {}
    for _, e in ipairs(R.said) do all[#all + 1] = "\"" .. tostring(e.text) .. "\" at " .. (e.at - R.t1) .. " ms" end
    all = table.concat(all, ", ")
    Q.check(R.said[1] ~= nil and R.said[1].text == ZeD.tr("UI_ZeD_Ex_ClaimedNow"), "set-up: the first car is claimed", all)
    local e = R.said[2]
    Q.check(e ~= nil and e.text == ZeD.tr("UI_ZeD_Ex_Err_wait1", 1) and e.text == "Wait 1 second, then try again." and not e.good,
        "350: the second claim right after the first says \"Wait 1 second, then try again.\" over his head", all)
    R.hid = {}
    for _, w in ipairs({ RT.ww() or false, RT.cw() or false }) do
        if w and w:isVisible() then R.hid[#R.hid + 1] = w; w:setVisible(false) end
    end
end)
-- the game shows one such line at a time: "Claimed." first, this one when its time is up, and then the note's clock jumps back up
Q.waitFor(1, 1500, function()
    if not R.can or ZeD.Settings.haloBubbleOn() then return true end
    local c, was = p:getHaloTimerCount(), R.clock
    R.clock = c
    return c > was + 5
end, function(ok)
    if R.can then Q.say("note: the line came up over his head " .. (ok and R.said[2] and ((now() - R.said[2].at) .. " ms after the server's answer") or "at a time this script could not tell")) end
end)
Q.step(10, function() if R.can then getCore():TakeFullScreenshot("zqa_mp_queue_claim_1.png") end end)
Q.step(3, function()
    for _, w in ipairs(R.hid or {}) do w:setVisible(true) end
    R.hid = nil
end)
Q.step(6, function() if R.can then getCore():TakeFullScreenshot("zqa_mp_queue_claim_2.png") end end)
Q.waitMs(1500)
Q.step(1, function()
    if R.can then Q.say("MANUAL look at zqa_mp_queue_claim_1.png (the windows out of the way) and _2.png (as it stood): over his head \"Wait 1 second, then try again.\"") end
end)
-- (car 2's tab is still up, and the server's word on it may be older than the first claim)
Q.waitFor(5, 700, function() return not R.can or P.claimBtn(R.ids[2]) ~= nil end, function(ok)
    if not R.can then return end
    R.can = Q.check(ok, "set-up: the second car can be claimed again", "shown " .. tostring(P.shown()))
    R.t3 = now()
    if ok then P.click(P.claimBtn(R.ids[2])) end
end)
Q.waitFor(1, 900, function() return not R.can or P.saidSince(R.t3) ~= nil end, function()
    if not R.can then return end
    local e = P.saidSince(R.t3)
    Q.check(e ~= nil and e.text == ZeD.tr("UI_ZeD_Ex_ClaimedNow"), "350: tried again after that second, it is claimed", e and tostring(e.text) or "nothing said")
end)

-- ===================================================================== put back
Q.mark()
Q.step(1, function()
    for _, w in ipairs(R.hid or {}) do w:setVisible(true) end
    if E.say == R.wrap then E.say = R.say end
    Events.OnServerCommand.Remove(R.tap)
end)
for _ = 1, 2 do
    Q.waitMs(1200)
    Q.step(1, function() if E.claimsOn() then E.mineRows, E.mineAt = nil, nil; E.mine() end end)
    Q.waitFor(5, 300, function() return not E.claimsOn() or E.mineRows ~= nil end, function()
        local r = E.mineRows and E.mineRows[1]
        if r then E.release(r.key) end
    end)
end
Q.waitMs(1200)
Q.step(1, function() if E.claimsOn() then E.mineRows, E.mineAt = nil, nil; E.mine() end end)
Q.waitFor(5, 300, function() return not E.claimsOn() or E.mineRows ~= nil end, function()
    R.left = E.mineRows and #E.mineRows or 0
    for _, id in pairs(R.ids) do sendClientCommand(p, "vehicle", "remove", { vehicle = id }) end
    if R.was then E.save(R.was) end
    if R.x0 then P.goTo(R.x0, R.y0) end
    if D then D.setLockedMode(nil) end
    local w = RT.ww()
    if R.tab0 and R.tab0 ~= "vehicle" then RT.worldTab(R.tab0)
    elseif R.opened and w then ZeD_WorldWindow.close(0) end
end)
Q.waitFor(20, 900, function() return R.was == nil or (Ex.same(Ex.clean(E.set), R.was) and P.near(R.x0, R.y0)) end, function(ok)
    Q.check(ok and R.left == 0, "put back: no claims of his left, Server extras as they were, him where he stood", R.left .. " claims, claims on " .. tostring(E.claimsOn()) .. ", at "
        .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
end)
Q.start()
