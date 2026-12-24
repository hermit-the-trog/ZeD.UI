-- ZeDUI/tools/qa/mp_answers2_kit.lua  (Dec 23 2026, QA; tag ans2k): what the mp_answers2 scripts share. It checks nothing itself ("setup"
-- in a list). On each game of a run after rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua, and all four again each time that game has
-- joined anew. It only defines the global AN2:
--   AN2.color(code)            one of the 84 colors of Options' palette by its code, three digits of 0 to 5: { k, r, g, b }
--   AN2.pickOne(was)           the color to pick: another one than he has
--   AN2.hit(win, id)           a button of a menu window where the window drew it (its own press places), or nil and why
--   AN2.press(M, what, win, id, own)          a press on it. own: what stands in for the mouse when key_post.ps1 is not running
--   AN2.go(M, what, win, id, own, done)       the same for a way that is not under test: when the press does nothing, own() is called
--   AN2.over(M, stage, want)   the two things his own game holds: his color, and the color of the words over his head
--   AN2.own(M, stage, want)    those two, then he says something and his name in the chat window is read; with a picture
--   AN2.note()                 the picked color's code, the color before it and the stage, from mp_answers_kit.lua's small file
--   AN2.lost()                 why the kept color may be gone before the server had any part in it, for a check's details
-- How it tells the kept color from one made by chance: the server gives each new character a color with every channel between 0.47 and 1
-- (42.23.0), and both colors AN2.pickOne chooses from have a channel of 0. So one of them over a head is his, never luck.
if not ANS then error("mp_answers2_kit: rt_kit.lua, mp_ow2_kit.lua and mp_answers_kit.lua first") end
local K, A = OW2, ANS
AN2 = AN2 or {}
local B = AN2
local C = ZeD.Chat
B.HEAD = "qa options color"
B.WHEN = {
    picked = "right after Apply",
    started = "after leaving, closing the game, starting it again and joining",
    died = "after his character died and he made a new one",
}
-- (the point on the list each stage belongs to)
B.POINT = { picked = "352.5", started = "352.5", died = "A1" }

-- ===================================================================== colors
function B.color(code)
    code = tonumber(code)
    if not code then return nil end
    return { k = code, r = math.floor(code / 100) / 5, g = math.fmod(math.floor(code / 10), 10) / 5, b = math.fmod(code, 10) / 5 }
end
-- a green (0, 1, 0.4), or an orange (1, 0.6, 0) when he has the green already
function B.pickOne(was)
    local e = B.color(52)
    if A.same(was, e) then e = B.color(530) end
    return e
end
function B.note()
    local t = A.read()
    local e = t and B.color(t.key) or nil
    return e, A.before(t), (t and t.closed) and true or false, tostring(t and t.key)
end
function B.lost()
    return "the game holds " .. A.rgb(C.myColor()) .. " as his color, ZeD has " .. (C._kept and "a kept one" or "none kept") ..
        " and told the server " .. tostring(C._told or 0) .. " times"
end

-- ===================================================================== a menu window's own press places
function B.hit(win, id)
    local w = win()
    if not w then return nil, "the window is not there" end
    local want = tostring(w.kind) .. ":" .. (type(id) == "function" and tostring(id()) or id)
    for _, h in ipairs(w._hits or {}) do
        if h.id == want then
            if h.disabled or not h.fn then return nil, want .. " is drawn and takes no press" end
            return h
        end
    end
    return nil, want .. " is not drawn"
end
function B.at(win, id)
    return function()
        local h, why = B.hit(win, id)
        if not h then return nil, why end
        return h.x + h.w / 2, h.y + h.h / 2, win()
    end
end
-- (these windows look at the pointer ten times a second, so there are frames enough before and after)
function B.press(M, what, win, id, own)
    M.waitFor(8, 400, function() return B.hit(win, id) ~= nil end, function() end)
    M.click(what, B.at(win, id), { n = 8, after = 14, own = own or function()
        local h = B.hit(win, id)
        if h then h.fn() end
    end })
end
function B.go(M, what, win, id, own, done)
    B.press(M, what, win, id, own)
    M.waitFor(5, 400, done, function(ok)
        if ok then return end
        M.Q.say("note: " .. what .. ": the press did nothing, " .. M.hand .. "; the button's own call is made")
        own()
    end)
end

-- ===================================================================== looks
function B.pic(M, name)
    M.step(30, function() getCore():TakeFullScreenshot("zqa_mp_answers2_" .. (type(name) == "function" and name() or name) .. ".png") end)
    M.rest(1800)
end
function B.over(M, stage, want)
    M.step(5, function()
        local e, s = want(), stage()
        local on = B.POINT[s] .. " on his own screen, " .. B.WHEN[s] .. ": "
        M.Q.check(A.same(C.myColor(), e), on .. "the game holds the picked color for him", "picked " .. e.k .. " " .. A.rgb(e) .. "; " .. B.lost())
        M.Q.check(A.same(A.speak(getPlayer()), e), on .. "the game holds the picked color for the words over his head",
            "they are in " .. A.rgb(A.speak(getPlayer())) .. ", picked " .. A.rgb(e))
    end)
end
function B.own(M, stage, want)
    B.over(M, stage, want)
    A.say(M, function() return B.HEAD .. " " .. want().k .. " " .. stage() end)
    -- (the words he just said stand over his head for some seconds: the picture has them and his name in the window)
    A.drawn(M, K.me, want, function()
        return B.POINT[stage()] .. " on his own screen, " .. B.WHEN[stage()] .. ": his name in the chat window is drawn in the picked color"
    end)
    B.pic(M, function() return "own_" .. stage() end)
end

print("ZEDQA ans2k kit ready for " .. K.me)
local function doneLater()
    Events.OnPreUIDraw.Remove(doneLater)
    print("ZEDQA ans2k DONE")
end
Events.OnPreUIDraw.Add(doneLater)
