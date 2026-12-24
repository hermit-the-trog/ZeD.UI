-- ZeDUI/tools/qa/mp_ow2_house.lua  (Dec 23 2026, QA; tag mp_ow2_house): on the admin's game with bob there, the mod Safehouse & Faction
-- Manager on (its own copy as Steam has it, nothing in it edited). S4 and S7, on 1.2 alone. The look of Dec 17 passed with one line of
-- the mod changed by hand, as it did not load on 42.23 as it was; its corrected copy (Dec 21 2026) says 42.16.0 there.
--   it loads on this game, the server's settings for it arrive, and ZeD's support is on
--   the Safehouse card: the VIP count beside the players, Add Player's own count, Make VIP pressed on a member's row, the mark
--   the VIP limit full (three, the mod's own number) and set by the server (its MaxVip setting, changed the admin's way): the fourth
--     member's button is gray with the reason; under the limit again it is not
--   punch 353, B9: with a limit of one the reason says "1 VIP" (1.2.5 says "1 VIPs": one FAIL there)
--   Highlight on and off, Remove VIP
-- The house is an empty one he claims, bob joins it by invitation, and QA's helper on the server adds three made-up members, so the
-- limit can fill with one other player there. After rt_kit.lua and mp_ow2_kit.lua, with mp_ow2_bob.lua on bob's game.
-- Pictures: zqa_ow2_s4_house.png, _s4_vip_full.png, _s4_vip_server.png, _s4_vip_one.png. Put back: the setting, the VIPs, the safehouse.
if not OW2 then error("mp_ow2_house: rt_kit.lua and mp_ow2_kit.lua first") end
local K = OW2
local M = K.make("mp_ow2_house", 780000)
local Q = M.Q
local C = ZeD.Claims
local W = { claimed = nil }
local SPOTS = { { 10795, 10030 }, { 10737, 10234 }, { 10650, 10267 }, { 10815, 10037 }, { 11900, 6900 }, { 8100, 11500 }, { 6300, 5300 }, { 10300, 12700 } }
local EXTRA = { "qa_carol", "qa_dave", "qa_erin" }
local function now() return K.now() end

-- ---------------------------------------------------------------- a house to claim
local tried = {}
local function indoors(r)
    local p = getPlayer()
    local cx, cy = math.floor(p:getX()), math.floor(p:getY())
    for d = 1, r do
        for dx = -d, d do
            for dy = -d, d do
                if math.abs(dx) == d or math.abs(dy) == d then
                    local sq = getCell():getGridSquare(cx + dx, cy + dy, 0)
                    local b = sq and sq:getBuilding()
                    if b and not SafeHouse.getSafeHouse(sq) and not tried[b:getID()] and sq:isFree(false) then
                        tried[b:getID()] = true
                        return cx + dx, cy + dy
                    end
                end
            end
        end
    end
    return nil
end
local function go(x, y) SendCommandToServer("/teleportto " .. x .. "," .. y .. ",0") end
local function claim()
    local st = { spot = 0, try = 9, step = "spot", at = 0 }
    M.waitFor(5, 16000, function()
        if W.claimed then return true end
        local t = now() - st.at
        if st.step == "spot" then
            if st.try >= 3 then
                st.spot, st.try = st.spot + 1, 0
                if not SPOTS[st.spot] then return true end
                go(SPOTS[st.spot][1], SPOTS[st.spot][2])
                st.at, st.step = now(), "look"
            else st.at, st.step = 0, "look" end
        elseif st.step == "look" and t > 5000 then
            local x, y = indoors(40)
            if not x then st.try, st.step = 9, "spot"; return false end
            st.try = st.try + 1
            go(x, y)
            st.at, st.step = now(), "check"
        elseif st.step == "check" and t > 4000 then
            C.claim = nil
            local a = C.claimCheck()
            st.said = a and a.lines[1]
            if a and a.ok then
                C.doClaim(function(ok) st.ok = ok end)
                st.at, st.step = now(), "wait"
            else st.step = "spot" end
        elseif st.step == "wait" then
            if st.ok and C.safe then W.claimed = true; return true end
            if t > 15000 then st.said = "the claim did not come back"; st.step = "spot" end
        end
        return false
    end, function()
        M.later("the safehouse", function() if C.safe and C.safe.isOwner then C.release(C.safe) end end)
        M.need(W.claimed == true, "S4 set-up: he claimed an empty house", "the last answer: " .. tostring(st.said))
    end)
end

-- ---------------------------------------------------------------- the card
local function items() return (K.qa("server") or {}).items or {} end
local function heading()
    for _, it in ipairs(items()) do
        if type(it.right) == "string" and string.find(it.right, "VIP ", 1, true) == 1 then return it.right end
    end
    return "no count"
end
local function row(who)
    for _, it in ipairs(items()) do if it.k == "member" and it.name == who then return it end end
    return nil
end
local function vipButton(who)
    local r = row(who)
    for _, a in ipairs(r and r.acts or {}) do if a.id == "vip:" .. who then return a end end
    return nil
end
local function begins(words) return string.find(heading(), words, 1, true) == 1 end
-- a member's row opened, where his VIP button is (it opens one row at a time, and none here is opened twice running)
local function openRow(what, who)
    M.stop(what .. ": " .. who .. "'s row", "server", "tk:m:" .. who, { dx = 40 })
    M.waitFor(6, 300, function() return vipButton(who) ~= nil end, function(ok)
        M.need(ok, what .. ": " .. who .. "'s row opens with a VIP button", "the row: " .. tostring(row(who) ~= nil) .. ", " .. M.hand)
    end)
end
local function vip(what, who, heads)
    openRow(what, who)
    M.stop(what .. ": the VIP button", "server", "tk:vip:" .. who)
    M.waitFor(10, 900, function() return begins(heads) end, function(ok)
        Q.check(ok, what .. ": the heading reads " .. heads, heading() .. ", his mark: " .. tostring(row(who) and row(who).mark) .. ", " .. M.hand)
        if not ok then M.P.off = true end
    end)
end
-- the server's own setting for the mod, changed as the game's Sandbox options window does it
local function maxVip(what, n)
    M.step(2, function()
        local o = getSandboxOptions():newCopy()
        o:getOptionByName("GeneralMod.MaxVip"):parse(tostring(n))
        o:sendToServer()
    end)
    M.waitFor(20, 900, function() return SandboxVars.GeneralMod.MaxVip == n end, function(ok)
        M.need(ok, what .. " set-up: the server's new setting reaches this game", tostring(SandboxVars.GeneralMod.MaxVip))
    end)
end

M.part("S4 S7 Safehouse & Faction Manager", function()
    M.step(2, function()
        local on, l = false, getActivatedMods()
        for i = 0, l:size() - 1 do if string.find(tostring(l:get(i)), "GeneralMod", 1, true) then on = true end end
        local info = getModInfoByID("GeneralMod")
        local least = info and info:getVersionMin() and info:getVersionMin():toString() or "none"
        M.need(on and GeneralMod ~= nil and GeneralMod.setVip ~= nil and SandboxVars.GeneralMod ~= nil, "S4: the mod loads on this version of the game, with the server's settings for it",
            "on " .. tostring(on) .. ", its own code " .. tostring(GeneralMod ~= nil) .. ", its settings " .. tostring(SandboxVars.GeneralMod ~= nil) .. "; the game is "
            .. getCore():getGameVersion():toString() .. ", the mod asks for " .. least .. " or later")
        M.need(ZeD.ModSupport ~= nil and ZeD.ModSupport.GeneralMod ~= nil, "S4: ZeD's support for it is on", "1.2 alone has it")
    end)
    M.ground(true)
    claim()
    M.bobHere()
    M.step(2, function() C.invite("safe", K.BOB) end)
    M.rest(3000)
    M.ask("invite", nil, function(h) M.need(h ~= nil and h.a == "yes", "S4 set-up: the second player has the invitation and takes it", h and h.a or "bob's game did not answer") end)
    M.server("ow2members", { names = table.concat(EXTRA, ",") }, function(a) return (a.n or 0) >= 4 end, function(a)   -- (the game keeps the owner off this list)
        M.need(a ~= nil and (a.n or 0) >= 4, "S4 set-up: the server has four in the house beside its owner", a and tostring(a.n) or "no answer")
    end)
    M.step(2, function() C.rename("QA house") end)   -- (a new title sends the house out again, its members with it)
    M.waitFor(20, 1200, function() return C.safe ~= nil and #C.safe.names >= 5 end, function(ok)
        M.need(ok, "S4 set-up: this game knows all five", C.safe and table.concat(C.safe.names, ", ") or "no house")
    end)

    M.step(3, function() RT.pairOpen() end)
    M.waitFor(20, 600, function() return RT.charTab("server") and #K.stopIds("server") > 0 end, function(ok) M.need(ok, "S4 set-up: the Server tab opens") end)
    M.stop("S4: Safehouse", "server", "srv:tk:sum:safe", { n = 20 })
    M.waitFor(10, 900, function() return K.card("server") == "safe" and row(K.BOB) ~= nil end, function(ok)
        M.need(ok, "S4: the Safehouse card opens with its members", tostring(K.card("server")) .. ", " .. M.hand)
    end)
    M.step(3, function()
        Q.check(begins("VIP 0/3") and string.find(heading(), "5", 8, true) ~= nil, "S4: the card's heading has the VIPs beside the count of players", heading())
        local add = nil
        for _, it in ipairs(items()) do for _, c in ipairs({ it, it.c or {} }) do
            if type(c.text) == "string" and string.find(c.text, getText("IGUI_SafehouseUI_AddPlayer"), 1, true) == 1 then add = c end
        end end
        Q.say("note: Add Player reads " .. tostring(add and add.text) .. ", gray " .. tostring(add and add.disabled))
    end)
    vip("S4: Make VIP", K.BOB, "VIP 1/3")
    M.step(2, function() Q.check(row(K.BOB) ~= nil and string.find(tostring(row(K.BOB).mark), "VIP", 1, true) ~= nil, "S4: a VIP has the mod's word on his row", tostring(row(K.BOB) and row(K.BOB).mark)) end)
    M.shot("s4_house")
    vip("S4: Make VIP, the second", EXTRA[1], "VIP 2/3")
    vip("S4: Make VIP, the third", EXTRA[2], "VIP 3/3")
    openRow("S4: the fourth", EXTRA[3])
    local function gray(what, n)
        local b = vipButton(EXTRA[3])
        -- (one has words of its own since punch 353, B9; 1.2.5 has not got them and says "1 VIPs")
        local one = n == 1 and getTextOrNull("UI_ZeD_Sfm_VipFullOne", n) ~= nil
        local why = ZeD.tr(one and "UI_ZeD_Sfm_VipFullOne" or "UI_ZeD_Sfm_VipFull", n)
        Q.check(b ~= nil and b.disabled == true and b.why == why, what, b and ("gray " .. tostring(b.disabled) .. ", the reason: " .. tostring(b.why)) or "no button")
    end
    M.step(3, function() gray("S4: with the limit full the next member's Make VIP is gray and says how many are allowed", 3) end)
    M.shot("s4_vip_full")

    M.step(2, function()
        M.later("the server's setting", function()
            local o = getSandboxOptions():newCopy()
            o:getOptionByName("GeneralMod.MaxVip"):parse("5")
            o:sendToServer()
        end)
    end)
    maxVip("S4: the server's limit", 2)
    M.waitFor(10, 900, function() return begins("VIP 3/2") end, function(ok) Q.check(ok, "S4: with the server's limit at two the heading counts to two", heading()) end)
    M.step(3, function() gray("S4: and the gray button says two", 2) end)
    M.shot("s4_vip_server")
    vip("S4: Remove VIP", EXTRA[1], "VIP 2/2")
    vip("S4: Remove VIP, the next", EXTRA[2], "VIP 1/2")
    openRow("S4: the fourth again", EXTRA[3])
    maxVip("353 B9: the server's limit", 1)
    M.waitFor(10, 900, function() return begins("VIP 1/1") end, function(ok) Q.check(ok, "353 B9 with the server's limit at one the heading counts to one", heading()) end)
    M.step(3, function()
        gray("353 B9 with a limit of one the gray button gives the reason in its own words", 1)
        local b = vipButton(EXTRA[3])
        Q.check(b ~= nil and b.why ~= nil and not string.find(tostring(b.why), "1 VIPs", 1, true), "353 B9 the reason does not say 1 VIPs (look at zqa_ow2_s4_vip_one)", tostring(b and b.why))
    end)
    M.shot("s4_vip_one")
    maxVip("S4: the server's limit, two again", 2)
    M.waitFor(10, 900, function() return begins("VIP 1/2") end, function(ok) M.need(ok, "S4 set-up: the heading counts to two again", heading()) end)
    M.step(3, function()
        local b = vipButton(EXTRA[3])
        Q.check(b ~= nil and not b.disabled, "S4: under the limit again the button can be pressed", b and tostring(b.disabled) or "no button")
    end)
    vip("S4: Remove VIP from the second player", K.BOB, "VIP 0/2")
    M.step(2, function() Q.check(row(K.BOB) ~= nil and row(K.BOB).mark == nil, "S4: and the word leaves his row", tostring(row(K.BOB) and row(K.BOB).mark)) end)

    -- the border on the ground
    M.step(2, function() W.was = GeneralMod.Highlight and GeneralMod.Highlight.isEnabled(getPlayer()) and true or false end)
    for i = 1, 2 do
        M.stop("S4: Highlight, press " .. i, "server", "tk:border", { after = 20 })
        M.step(3, function()
            local on = GeneralMod.Highlight.isEnabled(getPlayer()) and true or false
            Q.check(on == ((i == 1) ~= W.was), "S4: Highlight pressed " .. (i == 1 and "once turns the border over" or "again puts it back"), tostring(on) .. ", " .. M.hand)
        end)
    end
    M.step(2, function()
        local win, _, f = K.tabOf("server")
        for _ = 1, 5 do if win and win[f] and win[f].card then ZeD.TicketCards.back(win, win[f]) end end
        M.back("the server's setting")
        M.back("the safehouse")
    end)
    M.waitFor(10, 900, function() return C.safe == nil and SandboxVars.GeneralMod.MaxVip == 5 end, function(ok)
        Q.check(ok, "put back: the house is released and the server's limit is five again", tostring(C.safe and C.safe.title) .. ", " .. tostring(SandboxVars.GeneralMod.MaxVip))
    end)
end)
M.finish()
