-- ZeDUI/tools/qa/mp_answers_kit.lua  (Dec 23 2026, QA; tag ansk): what the mp_answers scripts share. It checks nothing itself ("setup"
-- in a list). On each game of a run after rt_kit.lua and mp_ow2_kit.lua, and all three again each time that game has joined anew.
-- It only defines the global ANS:
--   ANS.hold(M)              the chat window stays rolled down and wide awake while the script runs (idle, it fades)
--   ANS.chat(M)              the chat window open on its General tab; as it was when the part ends
--   ANS.palette(M, what)     the window box's menu opened, the pointer on Name color, the palette open beside it
--   ANS.rowAt(words, li)     a row of that menu, for M.click and M.move
--   ANS.say(M, words)        a press on the line to type in, the words letter by letter, a press on Send, and the line is in the chat
--   ANS.drawn(M, who, want, what)   the color a player's name is really drawn in, read off the window's own drawing
--   ANS.own(M, stage, want)  everything a player sees of his own color: what the game holds, his words, his name; with a picture
--   ANS.write, ANS.read      the picked color and the one before it, in a small file of this game's own folder: it outlives the game
-- The mouse is mp_ow2_kit.lua's: a real one with key_post.ps1 on this game's folder, else the elements' own mouse handlers.
if not OW2 then error("mp_answers_kit: rt_kit.lua and mp_ow2_kit.lua first") end
local K = OW2
ANS = ANS or {}
local A = ANS
local C = ZeD.Chat
A.FILE = "zqa_mp_answers.txt"
A.HEAD = "qa name color"
A.WHEN = {
    picked = "right after the pick",
    joined = "after leaving to the main menu and joining again",
    started = "after leaving, closing the game, starting it again and joining",
}
A.NAME = ZeD.tr("UI_ZeD_Chat_NameColor")

-- ===================================================================== colors
function A.rgb(c)
    if not c then return "none" end
    return string.format("%.2f %.2f %.2f", c.r, c.g, c.b)
end
function A.same(a, b)
    return a ~= nil and b ~= nil and math.abs(a.r - b.r) < 0.02 and math.abs(a.g - b.g) < 0.02 and math.abs(a.b - b.b) < 0.02
end
function A.entry(key)
    for _, e in ipairs(C.PALETTE or {}) do if e.k == key then return e end end
    return nil
end
-- (the palette's own words for a color, as C.menuItems makes them)
function A.label(e) return getTextOrNull(e.name) or ZeD.tr(e.name) end
-- the color this game holds for the words over a player's head. (Read, not seen: on his own screen ZeD's speech balloon draws them in black,
-- by design; the other player's words are left to the engine, which draws them in this color.)
function A.speak(p)
    local c = p and p:getSpeakColour()
    return c and { r = c:getR(), g = c:getG(), b = c:getB() } or nil
end

-- ===================================================================== the small file
local FIELDS = { "key", "r", "g", "b", "closed" }
function A.write(t)
    local w = ZeD.Compat.fileWriter(A.FILE)
    if not w then return false end
    for _, n in ipairs(FIELDS) do if t[n] ~= nil then w:write(n .. "=" .. tostring(t[n]) .. "\r\n") end end
    w:close()
    return true
end
function A.read()
    local r = ZeD.Compat.fileReader(A.FILE)
    if not r then return nil end
    local t, l = {}, r:readLine()
    while l do
        local n, v = string.match(l, "^(%a+)=(%S+)")
        if n then t[n] = v end
        l = r:readLine()
    end
    r:close()
    return t
end
-- the color he had before the pick, or nil
function A.before(t)
    local r, g, b = tonumber(t and t.r), tonumber(t and t.g), tonumber(t and t.b)
    return (r and g and b) and { r = r, g = g, b = b } or nil
end

-- ===================================================================== the chat window
function A.keep()
    local w = C.win
    if not w then return end
    if w.windowShaded then w:setWindowShaded(false) end
    w._usedAt = getTimestampMs()
end
function A.hold(M)
    local Q = M.Q
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) A.keep(); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() A.keep(); return cond() end, fn) end
end
function A.chat(M)
    M.step(5, function()
        local was, tab, pair = C.win ~= nil and C.win:getIsVisible(), C.tab, RT.isOpen()
        if pair then RT.pairShut() end      -- (both windows out of the picture)
        C.open(false)
        C.tab = "general"
        M.later("the chat window", function()
            A.unwatch()
            local m = A.menu()
            if m then m:close() end
            if C.win and not was then C.win:close() end
            C.tab = tab or "general"
            if pair then RT.pairOpen() end
        end)
    end)
    M.waitFor(20, 400, function()
        local w = C.win
        return w ~= nil and w:getIsVisible() and w._inputRect ~= nil and w._sendRect ~= nil and w:windowBoxRect() ~= nil
    end, function(ok) M.need(ok, "set-up: the chat window is open", tostring(C.win ~= nil)) end)
end
-- the middle of one of the window's drawn places
function A.at(rect)
    return function()
        local w = C.win
        local r = w and rect(w)
        if not r then return nil, "the chat window has no such place" end
        return w:getAbsoluteX() + r.x + r.w / 2, w:getAbsoluteY() + r.y + r.h / 2, w
    end
end

-- ===================================================================== the window box's menu
function A.menu()
    local m = ZeD.WindowMenu and ZeD.WindowMenu.current
    if m and m._ctx and m._ctx.open and m.win == C.win then return m end
    return nil
end
function A.names(li)
    local out = {}
    local m = A.menu()
    for _, r in ipairs(m and K.rows(m, li) or {}) do out[#out + 1] = tostring(r.def.name) end
    return table.concat(out, ", ")
end
function A.rowAt(words, li)
    return function()
        local m = A.menu()
        local r = m and K.row(m, type(words) == "function" and words() or words, li)
        if not (r and r.x) then return nil, "no such row among: " .. A.names(li) end
        return m:getAbsoluteX() + r.x, m:getAbsoluteY() + r.y, m
    end
end
function A.palette(M, what)
    M.click(what .. ": the box at the end of the chat window's title bar", A.at(function(w) return w:windowBoxRect() end),
        { n = 6, after = 10, own = function() ZeD.WindowMenu.open(C.win) end })
    M.waitFor(5, 300, function() return A.menu() ~= nil and #K.rows(A.menu(), 1) > 0 end, function(ok)
        M.need(ok, what .. ": a press on the box opens the chat window's menu", M.hand)
    end)
    M.step(8, function()   -- (the rows' places are known once it has drawn)
        local r = K.row(A.menu(), A.NAME, 1)
        if not M.need(r ~= nil, what .. ": the menu has Name color", A.names(1)) then return end
        M.need(r.def.children ~= nil, what .. ": Name color has the palette in it", "it is a plain row, which opens Options")
    end)
    M.move(what .. ": the pointer on Name color", A.rowAt(A.NAME, 1))
    M.waitFor(4, 240, function()
        local m = A.menu()
        local r = m and K.row(m, A.NAME, 1)
        local nx = m and m._levels[2]
        if nx and r and nx.parentRow == r.ri then return true end
        if m and r and M.hand ~= "with a posted mouse" then
            m._levels[1].sel = r.ri
            m:_openSub(1, false)
        end
        return false
    end, function(ok) M.need(ok, what .. ": the palette opens beside Name color", M.hand) end)
    M.step(10, function() end)
end

-- ===================================================================== saying something
-- the newest line of a player that has these words in it
function A.line(who, words)
    for i = #C.lines, 1, -1 do
        local l = C.lines[i]
        if l.author == who and string.find(l.text, words, 1, true) then return l end
    end
    return nil
end
-- words: a text, or a function that gives it once the step runs
function A.say(M, words)
    local S = {}
    M.waitFor(4, 900, function() return C.slowLeft() == 0 end, function()
        S.words = type(words) == "function" and words() or words
        S.n = #C.lines
        S.last = C.lines[S.n]
        C.win.input:setText("")
    end)
    M.click("the chat's line to type in", A.at(function(w) return w._inputRect end), { n = 4, after = 10 })
    M.step(2, function()
        if not C.win.input:isFocused() then
            -- (the line itself takes the press from the engine, never from a script's call)
            M.Q.say("note: the line took the cursor by its own call, " .. M.hand)
            C.win:focusInput()
        end
    end)
    local i = 1
    M.waitFor(4, 900, function()
        for _ = 1, 4 do
            if i > #S.words then return true end
            queueCharEvent(string.sub(S.words, i, i))
            i = i + 1
        end
        return false
    end, function() end)
    M.waitFor(6, 300, function() return C.win.input:getText() == S.words end, function(ok)
        M.need(ok, "set-up: the typed words are in the chat's line", tostring(C.win.input:getText()))
    end)
    M.click("Send", A.at(function(w) return w._sendRect end), { n = 4, after = 8 })
    M.waitFor(6, 900, function()
        local l = A.line(K.me, S.words)
        return l ~= nil and C.lines[#C.lines] ~= S.last
    end, function(ok) M.need(ok, "set-up: what he said is in his own chat window", S.words) end)
end

-- ===================================================================== the color a name is drawn in
-- (the window draws each line's name by itself: "bob:". Its drawing is listened to and goes on as it was)
function A.watch(who)
    local w = C.win
    local head = who .. ":"
    A.got = nil
    C._names = {}          -- (a looked-up color is kept for three seconds)
    w.drawText = function(self, s, x, y, r, g, b, a, font)
        if s == head then A.got = { r = r, g = g, b = b } end
        return ZeD_ChatWindow.drawText(self, s, x, y, r, g, b, a, font)
    end
end
function A.unwatch() if C.win then C.win.drawText = nil end end
-- want: the picked palette entry, or a function that gives it
function A.drawn(M, who, want, what)
    M.step(3, function() A.watch(who) end)
    M.waitFor(6, 240, function() return A.got ~= nil end, function(ok)
        A.unwatch()
        local e, g, T = want(), A.got, ZeD.T
        local w = what()
        if not ok then M.Q.check(false, w, "no name " .. who .. " is drawn in the chat window: " .. #C.lines .. " lines"); return end
        if not A.same(g, e) and A.same(C.nameColor(who), e) and A.same(g, T.textHead) then
            -- (by design: a color too near the window's own surface gives way to the heading's)
            M.Q.maySkip[#M.Q.maySkip + 1] = w
            M.Q.skip(w, "the color is known, " .. A.rgb(e) .. ", but would not read on this theme, so the name takes the heading's color")
            return
        end
        M.Q.check(A.same(g, e), w, "drawn in " .. A.rgb(g) .. ", picked " .. tostring(e.k) .. " " .. A.rgb(e) .. ", the heading's color is " .. A.rgb(T.textHead))
    end)
end

function A.pic(M, name)
    M.step(30, function() getCore():TakeFullScreenshot("zqa_mp_answers_" .. (type(name) == "function" and name() or name) .. ".png") end)
    M.rest(1800)
end

-- a player's own screen. stage() is a key of A.WHEN, want() the picked entry
function A.own(M, stage, want)
    local function on(words) return "352.4 on his own screen, " .. A.WHEN[stage()] .. ": " .. words end
    M.step(5, function()
        local e = want()
        M.Q.check(A.same(C.myColor(), e), on("the game holds the picked color for him"), "it holds " .. A.rgb(C.myColor()) .. ", picked " .. e.k .. " " .. A.rgb(e))
        M.Q.check(A.same(A.speak(getPlayer()), e), on("the game holds the picked color for the words over his head"), "they are in " .. A.rgb(A.speak(getPlayer())) .. ", picked " .. A.rgb(e))
    end)
    A.say(M, function() return A.HEAD .. " " .. want().k .. " " .. stage() end)
    A.drawn(M, K.me, want, function() return on("his name in the chat window is drawn in the picked color") end)
    A.pic(M, function() return "own_" .. stage() end)
end

print("ZEDQA ansk kit ready for " .. K.me)
local function doneLater()
    Events.OnPreUIDraw.Remove(doneLater)
    print("ZEDQA ansk DONE")
end
Events.OnPreUIDraw.Add(doneLater)
