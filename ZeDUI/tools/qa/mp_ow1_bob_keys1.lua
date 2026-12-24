-- ZeDUI/tools/qa/mp_ow1_bob_keys1.lua  (Dec 23 2026, QA; tag mp_o1k1): punch 267, the rules screen a server shows on joining, by
-- its keys. On bob's game as he joins, after rt_kit.lua and mp_ow1_kit.lua, with key_post.ps1 running on his folder; the admin's
-- mp_rate_rules.lua wrote two rules, asked at joining, before he came.
-- Real keys posted to his window: Escape and Left pick Leave, Right picks I agree, Tab goes from one to the other, and none of them
-- answers. Then Enter with Leave picked. That leaves the server, so it is posted three seconds after this script's DONE, and the
-- list's next line, "B menu", is the check: it fails when his game does not come back to its main menu.
-- Picture: zqa_ow1_join_leave (bob's folder): the mark is on Leave.
if not (RT and OW1) then error("mp_ow1_bob_keys1: rt_kit.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1k1", 110000, false)
local Q = H.Q
local P = {}
function P.join() return (RT.find(function(t) return t.Type == "ZeD_JoinWindow" and not t.done end)) end
function P.paused() local m = MainScreen.instance; return m ~= nil and m.inGame == true and m:isVisible() end
function P.words()
    local w = P.join()
    return "picked " .. tostring(w and w.pick) .. ", marked " .. tostring(w and w._padId) .. ", the screen is up " .. tostring(w ~= nil) .. ", the pause screen " .. tostring(P.paused())
end
H.part("the rules screen's keys")
H.waitFor(5, 3000, function()
    local w = P.join()
    return w ~= nil and #(ZeD.TicketCards.qaState(w.joinSt).footRects or {}) == 2
end, function(ok) H.need(ok, "the rules screen is up as he joins", P.words()) end)
H.step(40, function()
    Q.check(P.join().pick == "agree", "it opens with I agree picked", P.words())
end)
-- key: the scan code; want: what is picked after it
function P.key(code, name, want, first)
    H.step(10, function() print("ZEDQA KEY " .. code) end)
    H.waitFor(4, 400, function() local w = P.join(); return w ~= nil and w.pick == want end, function(ok)
        if first and not ok then
            H.need(false, "a posted key reaches this game (key_post.ps1 has to run on bob's folder)", name .. ": " .. P.words())
            return
        end
        P.got = ok
    end)
    H.step(20, function()
        Q.check(P.got and P.join() ~= nil and P.join().pick == want and not P.paused(), name .. " picks " .. (want == "leave" and "Leave" or "I agree") .. " and answers nothing", P.words())
    end)
end
P.key(1, "Escape", "leave", true)
P.key(205, "Right", "agree")
P.key(203, "Left", "leave")
P.key(15, "Tab", "agree")
P.key(15, "Tab again", "leave")
P.key(205, "Right again", "agree")
P.key(1, "Escape again", "leave")
H.step(10, function()
    Q.check(P.join()._padId == "tk:leave", "the picked answer is marked", P.words())
    K.pic("join_leave")
end)
H.step(90, function() P.ready = P.join() ~= nil and P.join().pick == "leave" end)

-- ===================================================================== Enter, after DONE
function P.enter()
    if K.now() - P.at < 3000 then return end
    Events.OnPreUIDraw.Remove(P.enter)
    if P.ready then
        -- (Dec 24 2026: leaving a server ends at ZeD's Disconnected window, whose Exit goes to the main menu: "B menu" waits for that.
        -- The game has emptied every Lua event by then, so this hangs on the desk behind that window.)
        local pre, t = ZeD_LeftDesk.prerender, nil
        function ZeD_LeftDesk:prerender()
            pre(self)
            local now, LS = K.now(), ZeD.LeftScreen
            if not t then
                t = now
                print("ZEDQA mp_o1k1 after DONE: Enter pressed Leave, the Disconnected window is up and says: " .. tostring(LS.win and (LS.lines(LS.win.info or {}))))
            elseif t > 0 and now - t > 1500 and not P.shot then
                P.shot = true
                K.pic("join_left")
            elseif t > 0 and now - t > 4000 then
                t = -1
                ZeD_LeftDesk.prerender = pre
                print("ZEDQA mp_o1k1 after DONE: Exit pressed there")
                pcall(LS.exit)
            end
        end
        print("ZEDQA KEY 28")
        return
    end
    -- (no posted key came: that is a FAIL above. He leaves all the same, or the rest of the list would wait for him)
    local w = P.join()
    if w then w:press("leave") else getCore():quit() end
end
Q.mark()
Q.step(5, function()
    P.at = K.now()
    Events.OnPreUIDraw.Add(P.enter)
    if P.ready then Q.say("MANUAL nothing to do: Enter goes to Leave three seconds from here, and the line after this one says whether he left") end
end)
Q.start()
