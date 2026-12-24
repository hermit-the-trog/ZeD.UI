-- ZeDUI/tools/qa/mp_ow2_bob.lua  (Dec 23 2026, QA; tag mp_ow2_bob): the second player's side of the mp_ow2 lists, on bob's game, started
-- with "B+" after rt_kit.lua and mp_ow2_kit.lua. It plays bob while the admin's scripts run: it answers Yes to a medical check and to a
-- trade, and answers what those scripts ask of his game (OW2.tell, sent by QA's helper on the server):
--   mark  "<x> <y>"   how many of the players' map marks he sees there:            mark_re  a = that number
--   trade             is a trade open on his screen:                              trade_re  a = "open" or "none", b = its last word
--   car   <id>        the name he reads on that car, and may he name it himself: car_re    a = the name or "no name", b = "true" or "false"
--   chat  <words>     the lines in his chat window with these words in them:      chat_re   a = how many, b = the last of them
--   invite            he answers Yes to the invitation that waits:               invite_re a = "yes" or "none"
--   end               he is done
-- Its own checks: each question names who asks, and he was told to stop.
if not OW2 then error("mp_ow2_bob: rt_kit.lua and mp_ow2_kit.lua first") end
local K = OW2
local M = K.make("mp_ow2_bob", 2400000)
local Q = M.Q
local W = { t0 = K.now(), last = {}, seen = {}, n = { medic = 0, trade = 0 } }

-- the kinds of question, each answered with its own Yes, half a second after it came up (a player reads it first)
local function questions()
    for _, kind in ipairs({ "medic", "trade" }) do
        local q = K.request(kind)
        if q and W.seen[q] == nil then W.seen[q] = K.now() end
        if q and W.seen[q] and K.now() - W.seen[q] > 500 then
            W.seen[q] = false
            W.n[kind] = W.n[kind] + 1
            local who = q.requester:getUsername()
            Q.check(who ~= K.me and string.find(tostring(q.text), q.requester:getDisplayName(), 1, true) ~= nil,
                "bob: the question for a " .. (kind == "medic" and "medical check" or "trade") .. " names who asks", tostring(q.text))
            q:press(q.yes)
        end
    end
end

local answer = {}
function answer.mark(a)
    local x, y = string.match(tostring(a), "^(%-?[%d%.]+) (%-?[%d%.]+)$")
    x, y = tonumber(x), tonumber(y)
    local api, n = ZeD.MapNotes.api(), 0
    for i = 0, api:getSymbolCount() - 1 do
        local s = api:getSymbolByIndex(i)
        if ZeD.MapNotes.isMark(s) and math.abs(s:getWorldX() - x) < 3 and math.abs(s:getWorldY() - y) < 3 then n = n + 1 end
    end
    return n
end
function answer.trade()
    local s = ZeD.Trade.get(getPlayer())
    if s then W.trade = s end
    local said = W.trade and (W.trade.blocking or W.trade.blocking2) or nil
    return (s and not s.released) and "open" or "none", tostring(said)
end

function answer.car(a)
    local v = getVehicleById(tonumber(a) or -1)
    if not v then return "no car", "false" end
    if not ZeD.Names then return "no names on this build", "false" end
    return ZeD.Names.car(v) or "no name", tostring(ZeD.Names.mayNameCar(getPlayer(), v))
end
function answer.chat(a)
    local n, last = 0, nil
    for _, l in ipairs(ZeD.Chat.lines) do
        if string.find(tostring(l.text), tostring(a), 1, true) then n, last = n + 1, l.text end
    end
    return n, last
end
function answer.invite()
    local inv = (ZeD.Claims.invites or {})[1]
    if not inv then return "none" end
    ZeD.Claims.answer(inv, true)
    return "yes"
end

local bad = false
M.part("bob plays along", function()
    M.waitFor(5, 400000, function()
        if K.now() - W.t0 > 2300000 then return true end
        local ok, err = pcall(function()
            questions()
            for word, fn in pairs(answer) do
                local h = K.heard[word]
                if h and h.at ~= W.last[word] and h.from ~= K.me then
                    W.last[word] = h.at
                    local a, b = fn(h.a)
                    K.tell(word .. "_re", a, b)
                    Q.say("asked " .. word .. " " .. tostring(h.a) .. ": " .. tostring(a) .. " " .. tostring(b))
                end
            end
        end)
        if not ok and not bad then
            bad = true
            Q.check(false, "bob: his side ran without an error", tostring(err))
        end
        return K.heard["end"] ~= nil
    end, function()
        Q.check(K.heard["end"] ~= nil, "bob: he was told when it was over", "asked for a medical check " .. W.n.medic .. " times, for a trade " .. W.n.trade .. " times")
    end)
end)
M.finish()
