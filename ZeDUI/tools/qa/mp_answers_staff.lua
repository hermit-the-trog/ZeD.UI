-- ZeDUI/tools/qa/mp_answers_staff.lua  (Dec 23 2026, QA; tag mp_ansst): on the admin's game, bob beside him. Punch 351, point 7: "On a server, the
-- staff's cards: Remove on a player's row, Pin on a post, Level Up on a skill." The rows grew by a few units, so their buttons moved.
-- After rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua. key_post.ps1 on the admin's folder gives it a real mouse.
--   Remove   the Player stats card: on a trait's row, and on a line of the user log
--   Level Up the Player stats card's skills (its + key), and the Player card's skills, which ask ZeD's server part
--   Pin      Rules and news: Pin on a post, then Unpin
-- Each button is pressed 3 dots inside its top left corner and 3 dots inside its bottom right one, and each press has to do its work;
-- 4 dots over the button nothing may happen (not tried on the Player card: the skill above has its own + there). The places are the ones the card drew the button at in that frame (its own hit zones),
-- brought into view first. The button's own drawing has to be at that same place, and the controller's stop for it too.
-- What it stages and takes away again: a trait and a log line on bob (Remove itself takes them), one post (its own Delete), four levels
-- of two skills (Level Down). God Mode for both is left on for the rest of the list; mp_answers_seen.lua ends it.
-- Pictures: zqa_mp_answers_staff_trait.png, _staff_trait_asks.png, _staff_log.png, _staff_skill.png, _staff_player_skill.png, _staff_pin.png.
if not ANS then error("mp_answers_staff: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local K, A = OW2, ANS
local M = K.make("mp_ansst", 660000)
local Q = M.Q
local TC, SC, AC, Cm = ZeD.TicketCards, ZeD.StatsCards, ZeD.AdminCards, ZeD.Community
local Y, DO = SC._Y, SC._Y.DO
local BOB = K.BOB
local IN, OFF = 3, 4          -- dots inside a corner, and dots over the button
local S = {}

local function st() return RT.ww()._adminTab end
local function tk() return K.qa("admin") or {} end
local function view() local c = st().card; return c and c.view or {} end
-- (a button's id is known once its row is staged: a text, or a function that gives it then)
local function idOf(id) return type(id) == "function" and id() or id end
local function hit(id)
    for _, h in ipairs(tk().hits or {}) do if h.c and tostring(h.c.id) == id then return h end end
    return nil
end
local function place(h)
    if not h then return "not drawn" end
    return string.format("%.0f,%.0f %.0f by %.0f", h.x, h.y, h.w, h.h)
end

-- ===================================================================== a card, a button in view, a press
local function cardsOff()
    local w = RT.ww()
    local s = w and w._adminTab
    for _ = 1, 6 do if s and s.card then TC.back(w, s) end end
end
local function tab()
    M.server("nolimits", {}, function(a) return a.ok == true end, function() end)
    M.step(2, function()
        local was = RT.isOpen()
        RT.pairOpen()
        M.later("the windows", function() cardsOff(); if not was then RT.pairShut() end end)
    end)
    M.waitFor(20, 600, function() return RT.worldTab("admin") end, function(ok) M.need(ok, M.P.name .. " set-up: the Admin tab opens") end)
    M.step(10, cardsOff)
    M.waitFor(10, 900, function() return K.card("admin") == nil and #K.stopIds("admin") > 0 and ZeD.Admin.live() end, function(ok)
        M.need(ok, M.P.name .. " set-up: the tab shows its list and has the server's answers", tostring(K.card("admin")) .. ", " .. tostring(ZeD.Admin.live()))
    end)
end
-- the Player card, and with stats the Player stats card over it, by the calls their row and button make
local function player(stats)
    tab()
    M.step(5, function()
        AC.openPlayer(RT.ww(), st(), BOB, "adm:tk:p:" .. BOB)
        if stats then SC.openStats(RT.ww(), st(), BOB, "tk:stats") end
    end)
    M.waitFor(10, 900, function()
        local c = st().card
        if not (c and tk().items) then return false end
        if stats then return c.kind == "pstats" and c.view ~= nil and c.view.char ~= nil end
        return c.kind == "player" and ZeD.Admin.cards[BOB] ~= nil and #(ZeD.Admin.cards[BOB].skills or {}) > 0
    end, function(ok) M.need(ok, M.P.name .. " set-up: the card is open and has bob on it", tostring(K.card("admin")) .. ", he is loaded here: " .. tostring(K.bob() ~= nil)) end)
end
local function show(what, id)
    M.waitFor(6, 600, function() return K.stopOf("admin", "tk:" .. tostring(idOf(id))) ~= nil end, function(ok)
        local want = "tk:" .. tostring(idOf(id))
        if not M.need(ok, what .. ": its button is on the card", want .. " is not among " .. K.stopIds("admin")) then return end
        local e = K.stopOf("admin", want)
        local v = e.scrollView
        if type(v) == "table" and not e.scrollFixed and (e.y < v.y + 20 or e.y + e.h > v.y + v.h - 20) then
            v.set(math.max(0, math.min(v.span, v.off + (e.y + e.h / 2) - (v.y + v.h / 2))))
        end
    end)
    M.waitFor(10, 300, function()
        local h, t = hit(idOf(id)), tk()
        return h ~= nil and h.y >= t.csy and h.y + h.h <= t.csy + t.csh
    end, function(ok) M.need(ok, what .. ": the whole button is in view", place(hit(idOf(id))) .. ", the list " .. tostring(tk().csy) .. " and " .. tostring(tk().csh) .. " on") end)
end
local WHERE = {
    tl = function(h) return math.ceil(h.x) + IN, math.ceil(h.y) + IN end,
    br = function(h) return math.floor(h.x + h.w) - 1 - IN, math.floor(h.y + h.h) - 1 - IN end,
    mid = function(h) return h.x + h.w / 2, h.y + h.h / 2 end,
    over = function(h) return h.x + h.w / 2, math.ceil(h.y) - OFF end,
}
local WORDS = { tl = "3 dots inside its top left corner", br = "3 dots inside its bottom right corner", mid = "in its middle", over = "4 dots over it" }
local function press(what, id, where)
    show(what, id)
    M.click(what .. " " .. WORDS[where], function()
        local h = hit(idOf(id))
        if not h then return nil, tostring(idOf(id)) .. " went" end
        local p = RT.ww()._drawerPanel
        local x, y = WHERE[where](h)
        S.at = "the button at " .. place(h) .. string.format(", pressed at %.0f,%.0f", x, y)
        return p:getAbsoluteX() + x, p:getAbsoluteY() + y, p
    end, { n = 6, after = 6 })
end
local function said() return tostring(S.at) .. ", " .. M.hand end
local function apart(a, b) return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y), math.abs(a.w - b.w), math.abs(a.h - b.h)) end
-- three places that have to be one: where the button is drawn, where it takes a press, where the controller stops for it
-- (every button is drawn through ZeD.Molecules.drawButton, which is listened to for a few frames)
local function stopThere(what, id)
    show(what, id)
    M.step(2, function()
        local mo = ZeD.Molecules
        local was = mo.drawButton
        S.drawn = {}
        mo.drawButton = function(panel, x, y, w, h, ...)
            S.drawn[#S.drawn + 1] = { x = x, y = y, w = w, h = h }
            return was(panel, x, y, w, h, ...)
        end
        M.later("the listening", function() mo.drawButton = was end)
    end)
    M.step(8, function()
        M.back("the listening")
        local e, h = K.stopOf("admin", "tk:" .. idOf(id)), hit(idOf(id))
        if not M.need(e ~= nil and h ~= nil, what .. ": it is drawn and has a stop") then return end
        local near = nil
        for _, d in ipairs(S.drawn) do if near == nil or apart(d, h) < apart(near, h) then near = d end end
        Q.check(near ~= nil and apart(near, h) <= 1.01, "351.7 " .. what .. ": it takes the press where it is drawn", "drawn at " .. place(near) .. ", pressed at " .. place(h))
        Q.check(apart(e, h) <= 1.01, "351.7 " .. what .. ": the controller's stop is there too", "the stop at " .. place(e) .. ", the button at " .. place(h))
    end)
end

-- a Remove that asks in the foot: over it nothing, each corner asks, Keep it keeps, Remove in the foot removes
local function removes(what, id, act, there, shot)
    stopThere(what, id)
    A.pic(M, "staff_" .. shot)
    press(what, id, "over")
    M.step(25, function() Q.check(tk().confirm == nil, "351.7 " .. what .. ": a press " .. WORDS.over .. " does nothing", said()) end)
    local function asks(where)
        press(what, id, where)
        M.waitFor(4, 240, function() return tk().confirm ~= nil end, function()
            local c = tk().confirm
            Q.check(c ~= nil and c.act == act, "351.7 " .. what .. ": a press " .. WORDS[where] .. " works, the foot asks", "it asks about " .. tostring(c and c.act) .. ", " .. said())
            if not (c and c.act == act) then M.P.off = true end
        end)
    end
    asks("tl")
    if shot == "trait" then A.pic(M, "staff_trait_asks") end
    M.stop(what .. ": Keep it", "admin", "tk:sno")
    M.waitFor(6, 240, function() return tk().confirm == nil end, function(ok)
        M.need(ok and there(), what .. ": Keep it leaves it alone", "still asking: " .. tostring(tk().confirm ~= nil) .. ", still there: " .. tostring(there()))
    end)
    asks("br")
    M.stop(what .. ": Remove in the foot", "admin", "tk:sgo")
    M.waitFor(10, 600, function() return not there() end, function() end)
    M.rest(2500)       -- (what the server says to it has come back by now)
    M.step(2, function() Q.check(not there() and tk().confirm == nil, "351.7 " .. what .. ": Remove in the foot takes it away, and it stays away", "still there: " .. tostring(there())) end)
end

-- ===================================================================== set-up: bob beside him, both safe
M.part("set-up", function()
    M.server("nolimits", {}, function(a) return a.ok == true end, function() end)
    M.server("time", { h = 12 }, function(a) return a.h ~= nil end, function() end)
    M.bobHere()
    M.step(2, function()
        A.god = {}
        for _, p in ipairs({ getPlayer(), K.bob() }) do
            if not p:isGodMod() then
                A.god[#A.god + 1] = p:getUsername()
                SendCommandToServer('/godmod "' .. p:getUsername() .. '" -true')
            end
        end
    end)
end)
Q.step(2, function() if not K.bob() then M.dead = "bob is not on this game's map" end end)

-- ===================================================================== Remove on a trait
local function traitRow()
    for i, x in ipairs(view().traits or {}) do if S.trait and x.id == S.trait.id then return i end end
    return nil
end
M.part("Remove on a trait", function()
    player(true)
    M.step(4, function()
        -- one he has not, with a picture (the card lists only those)
        for _, x in ipairs(Y.traitList(view(), true)) do
            local d = CharacterTraitDefinition.getCharacterTraitDefinition(x.type)
            if d and d:getTexture() then
                if S.trait == nil or string.find(string.lower(x.id), "outdoorsman", 1, true) then S.trait = x end
            end
        end
        if not M.need(S.trait ~= nil, "Remove on a trait set-up: there is a trait bob does not have") then return end
        M.later("the trait", function()
            local b = K.bob()
            if b and b:hasTrait(S.trait.type) then DO.removeTrait(b, S.trait.type) end
        end)
        DO.addTrait(view().char, S.trait.type)
        st().card.stale = true
    end)
    M.waitFor(10, 600, function() return traitRow() ~= nil end, function(ok)
        M.need(ok, "Remove on a trait set-up: bob has the trait and the card a row for it", S.trait.label .. ", rows: " .. #(view().traits or {}))
    end)
    M.rest(1500)
    removes("Remove on a trait's row", function() return "tr:" .. tostring(traitRow()) end, "rmtrait", function()
        local b = K.bob()
        return b ~= nil and b:hasTrait(S.trait.type)
    end, "trait")
end)

-- ===================================================================== Remove on a line of the user log
local LOG = "qa answers log line"
local function logRow()
    for i, l in ipairs(ZeD.Admin.logs[BOB] or {}) do if string.find(tostring(l.text), LOG, 1, true) then return i, l end end
    return nil
end
M.part("Remove on a log line", function()
    player(true)
    M.step(2, function()
        M.later("the log line", function()
            local _, l = logRow()
            if l then DO.removeLog(BOB, l) end
        end)
        if not logRow() then DO.addLog(BOB, LOG) end
    end)
    M.waitFor(10, 900, function() return logRow() ~= nil end, function(ok) M.need(ok, "Remove on a log line set-up: the line is in bob's log", #(ZeD.Admin.logs[BOB] or {}) .. " lines") end)
    removes("Remove on a log line's row", function() return "lg:" .. tostring((logRow())) end, "rmlog", function() return logRow() ~= nil end, "log")
end)

-- ===================================================================== Level Up
-- skills(): the card's list of { id, lv, name }; near: a word of the skill wished for; again(): the levels asked for anew
-- over: a press just over the + is tried too (the Player card's skills stand 2 units apart, so there it is the next skill's +)
local function levels(what, near, skills, again, shot, over)
    local L = {}
    local function lv()
        for _, s in ipairs(skills()) do if s.id == L.id then return s.lv end end
        return nil
    end
    local function up() return "su:" .. tostring(L.id) end
    -- (the card reads the server's word again: asked every three seconds until it comes)
    local function reach(n)
        return function()
            if lv() == n then return true end
            if K.now() - (L.asked or 0) > 3000 then L.asked = K.now(); again() end
            return false
        end
    end
    M.stop(what .. " set-up: All skills", "admin", "tk:allskills")
    M.step(20, function()
        for _, s in ipairs(skills()) do
            if s.lv == 0 and (L.id == nil or string.find(s.id, near, 1, true)) then L.id, L.name = s.id, s.name end
        end
        if not M.need(L.id ~= nil, what .. " set-up: there is a skill at level 0", #skills() .. " skills") then return end
        M.later("the levels", function()
            local b = K.bob()
            for _, s in ipairs(b and Y.skills(b) or {}) do
                if s.id == L.id then for _ = 1, 3 do if b:getPerkLevel(s.perk) > 0 then DO.level(b, s, -1) end end end
            end
        end)
    end)
    stopThere(what, up)
    A.pic(M, "staff_" .. shot)
    if over then
        press(what, up, "over")
        M.rest(1500)
        M.step(2, function() Q.check(lv() == 0, "351.7 " .. what .. ": a press " .. WORDS.over .. " does nothing", tostring(L.name) .. " is at " .. tostring(lv()) .. ", " .. said()) end)
    end
    for i, where in ipairs({ "tl", "br" }) do
        press(what, up, where)
        M.waitFor(6, 700, reach(i), function(ok)
            Q.check(ok, "351.7 " .. what .. ": a press " .. WORDS[where] .. " works, the skill goes from " .. (i - 1) .. " to " .. i, tostring(L.name) .. " is at " .. tostring(lv()) .. ", " .. said())
            if not ok then M.P.off = true end
        end)
        M.rest(1200)
    end
    for i = 1, 0, -1 do
        press(what .. ", put back by Level Down", function() return "sd:" .. tostring(L.id) end, (i == 1) and "tl" or "br")
        M.waitFor(6, 700, reach(i), function(ok) Q.check(ok, "351.7 " .. what .. ": Level Down beside it works too, back to " .. i, "at " .. tostring(lv()) .. ", " .. said()) end)
        M.rest(1200)
    end
end
M.part("Level Up on the Player stats card", function()
    player(true)
    levels("Level Up on the Player stats card", "Cooking", function() return view().skills or {} end, function() if st().card then st().card.stale = true end end, "skill", true)
end)
M.part("Level Up on the Player card", function()
    player(false)
    levels("Level Up on the Player card", "Fishing", function() return (ZeD.Admin.cards[BOB] or {}).skills or {} end, function() ZeD.Admin.loadCard(BOB, true) end, "player_skill", false)
end)

-- ===================================================================== Pin on a post
local POST = "qa answers post"
local function post()
    local news = Cm.view and Cm.view.news or {}
    for i = 1, news.n or 0 do if string.find(tostring(news[i].text), POST, 1, true) then return news[i] end end
    return nil
end
M.part("Pin on a post", function()
    tab()
    M.stop("Pin on a post set-up: Rules and news", "admin", "adm:tk:sum:cmedit")
    M.waitFor(10, 900, function() return K.card("admin") == "cmedit" and tk().items ~= nil end, function(ok) M.need(ok, "Pin on a post set-up: Rules and news is open", tostring(K.card("admin"))) end)
    M.step(4, function()
        M.later("the post", function() local p = post(); if p then Cm.del(p.id) end end)
        if not post() then Cm.post(POST, false, function(a) S.ans = a end) end
    end)
    M.waitFor(10, 900, function() return post() ~= nil end, function(ok)
        M.need(ok and not post().pin, "Pin on a post set-up: the post is on the card, not pinned", "the server's answer: " .. tostring(S.ans and (S.ans.err or S.ans.ok)))
    end)
    local function pin() return "cmpin:" .. tostring(post() and post().id) end
    stopThere("Pin on a post", pin)
    A.pic(M, "staff_pin")
    press("Pin on a post", pin, "over")
    M.rest(1500)
    M.step(2, function() Q.check(post() ~= nil and not post().pin, "351.7 Pin on a post: a press " .. WORDS.over .. " does nothing", said()) end)
    press("Pin on a post", pin, "tl")
    M.waitFor(6, 600, function() return post() ~= nil and post().pin == true end, function(ok)
        Q.check(ok, "351.7 Pin on a post: a press " .. WORDS.tl .. " works, the post is pinned", said())
        if not ok then M.P.off = true end
    end)
    M.rest(1000)
    press("Unpin on the same post", pin, "br")
    M.waitFor(6, 600, function() return post() ~= nil and not post().pin end, function(ok)
        Q.check(ok, "351.7 Unpin on the same post: a press " .. WORDS.br .. " works, the pin is off", said())
    end)
    M.rest(1000)
    press("Delete on the same post", function() return "cmdel:" .. tostring(post() and post().id) end, "br")
    M.waitFor(6, 240, function() return tk().confirm ~= nil end, function(ok) M.need(ok, "Delete on the same post asks first", said()) end)
    M.stop("Delete in the foot", "admin", "tk:cmyes")
    M.waitFor(6, 600, function() return post() == nil end, function(ok) Q.check(ok, "put back: the post is deleted by its own button", said()) end)
end)
M.finish()
