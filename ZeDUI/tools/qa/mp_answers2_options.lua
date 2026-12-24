-- ZeDUI/tools/qa/mp_answers2_options.lua  (Dec 23 2026, QA; tag mp_ans2op): on the second player's game (bob, no staff). Punch 352, point 5:
-- "The same once with a color picked in Options (Personal text color, Apply)." Its first half: the pause screen, Options, the page with
-- the Multiplayer heading, a press on the color's own box, a swatch of the palette, Apply, Back, back in the game; then he says something
-- and his name has the color. The second half comes after he has closed the game (mp_answers2_first.lua and the scripts after it).
-- After the four kits; the admin stands beside him (mp_answers2_stage.lua).
-- Every press is on the place the window itself drew: the page by its place in the list, the row by its option's own name, the swatch by
-- the color it is painted in. The pause screen is opened and shut by the game's own call for it, and a long page is scrolled by the script.
-- The color is a green, or an orange when he has the green already: no color made by chance can be either (mp_answers2_kit.lua).
-- What he had before goes into a small file of his folder first; mp_answers_back.lua, the last of the list, puts it back.
-- Puts back by itself: the pause screen, a change that was not applied, the chat window, both of ZeD's windows.
-- Pictures, in his own Screenshots: zqa_mp_answers2_options_palette.png (the open palette), _options_applied.png (the row after Apply),
-- _own_picked.png.
if not AN2 then error("mp_answers2_options: rt_kit.lua, mp_ow2_kit.lua, mp_answers_kit.lua and mp_answers2_kit.lua first") end
local K, A, B = OW2, ANS, AN2
local M = K.make("mp_ans2op", 330000)
local Q = M.Q
local C, MM = ZeD.Chat, ZeD.MainMenu
A.hold(M)
local S = {}
local function opts() return MM.pauseOpts end
local function pause() return MM.pause end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function words()
    local w = opts()
    return "pause screen " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm)
end
-- the page that holds the row, and the row's place on it
local function find()
    local w = opts()
    for i, p in ipairs(w:pages()) do
        for j, r in ipairs(w:rowsFor(p)) do
            if r.kind == "color" and r.opt and r.opt.name == "mpTextColor" then return i, j, r, p end
        end
    end
    return nil
end
local function same(e) return function() return e end end

M.part("352.5 a color picked in Options", function()
    M.step(2, function()
        S.was = C.myColor()
        if not M.need(S.was ~= nil and opts() ~= nil and pause() ~= nil, "set-up: he has a color, and ZeD's pause screen and Options are there") then return end
        S.e = B.pickOne(S.was)
        local w = A.write({ key = "none", r = S.was.r, g = S.was.g, b = S.was.b })
        if not M.need(w and not up(), "set-up: the color he has is noted, and nothing is paused", A.FILE) then return end
        sendClientCommand(getPlayer(), "ZeDQA", "god", {})
        local pair = RT.isOpen()
        if pair then RT.pairShut() end
        M.later("both windows", function() if pair then RT.pairOpen() end end)
        M.later("pause", function()
            local w2, o = opts(), MainScreen.instance.mainOptions
            if not up() then return end
            if w2.confirm then w2:setConfirm(false) end
            w2._palette = nil
            if w2:changedCount() > 0 then
                o:toUI()
                o.gameOptions.changed = false
                w2:snapshot()
            end
            ZeD.openPauseScreen()
        end)
        ZeD.openPauseScreen()
    end)
    M.waitFor(5, 300, function() return up() and MM.pauseView == "pause" and B.hit(pause, "options") ~= nil end, function(ok)
        M.need(ok, "set-up: the pause screen is up and has its Options button", words())
    end)
    M.step(30, function() end)
    B.go(M, "set-up: Options on the pause screen", pause, "options", function() MM.openOptions() end, function() return MM.pauseView == "options" and opts():isVisible() end)
    M.waitFor(5, 300, function() return MM.pauseView == "options" and opts():isVisible() and B.hit(opts, "back") ~= nil end, function(ok)
        M.need(ok, "set-up: Options is up", words())
    end)

    -- the page
    M.step(20, function()
        local w = opts()
        S.page, S.row = find()
        if not M.need(S.page ~= nil, "352.5: Options has a row for the Personal text color", #w:pages() .. " pages looked through") then return end
        S.title = tostring(w:pages()[S.page].title)
        if B.hit(opts, "page:" .. S.page) then return end
        -- (more pages than the list shows, other mods' pages among them: scrolled until this one is in sight)
        local one = nil
        for _, h in ipairs(w._hits or {}) do if string.find(tostring(h.id), w.kind .. ":page:", 1, true) == 1 then one = math.max(one or 0, h.h) end end
        w.pagesScroll = math.max(0, (S.page - 2) * (one or 0))
    end)
    B.press(M, "352.5: the page's name in Options", opts, function() return "page:" .. S.page end)
    M.waitFor(5, 300, function() return opts().pageIdx == S.page end, function(ok)
        M.need(ok, "352.5: a press on the page's name shows the page", S.title .. ", page " .. tostring(S.page) .. ", shown " .. tostring(opts().pageIdx) .. ", " .. M.hand)
    end)

    -- the row in sight, and its color box
    M.step(20, function()
        local w = opts()
        for _, s in ipairs(w._specs or {}) do
            if s.rowRef and s.rowRef.opt and s.rowRef.opt.name == "mpTextColor" then
                if s.ry < w.scroll then w.scroll = s.ry
                elseif s.ry + s.rh > w.scroll + w._list.h then w.scroll = s.ry + s.rh - w._list.h end
            end
        end
        S.box = function() return "r" .. S.row .. ":sw" end
    end)
    B.press(M, "352.5: the color's box on its row", opts, function() return S.box() end)
    M.waitFor(5, 300, function() return opts()._palette ~= nil and B.hit(opts, "pal:1") ~= nil end, function(ok)
        M.need(ok, "352.5: a press on the box opens the palette", words() .. ", " .. M.hand)
    end)

    -- the swatch: the window's own painting is listened to for one that has the color, and the press place around it is taken
    M.step(10, function()
        local w = opts()
        S.seen = 0
        w.drawRect = function(self, x, y, ww, hh, a, r, g, b)
            if self._palette and ww == hh and r then
                S.seen = S.seen + 1
                if A.same({ r = r, g = g, b = b }, S.e) then S.at = { x = self:getAbsoluteX() + x + ww / 2, y = self:getAbsoluteY() + y + hh / 2 } end
            end
            return ZeD_MMOptions.drawRect(self, x, y, ww, hh, a, r, g, b)
        end
        M.later("listening", function() opts().drawRect = nil end)
    end)
    M.waitFor(5, 240, function()
        if not S.at then return false end
        local w = opts()
        for _, h in ipairs(w._hits or {}) do
            local n = string.match(tostring(h.id), "^" .. w.kind .. ":pal:(%d+)$")
            if n and S.at.x >= h.x and S.at.x < h.x + h.w and S.at.y >= h.y and S.at.y < h.y + h.h then S.swatch = "pal:" .. n; return true end
        end
        return false
    end, function(ok)
        M.back("listening")
        M.need(ok, "352.5: the palette has a swatch in the color to pick", "looked for " .. A.rgb(S.e) .. " among " .. tostring(S.seen) .. " painted boxes")
    end)
    B.pic(M, "options_palette")
    B.press(M, "352.5: the swatch", opts, function() return S.swatch end)
    M.waitFor(5, 300, function()
        local _, _, r = find()
        return opts()._palette == nil and r ~= nil and A.same(r.control.backgroundColor, S.e)
    end, function(ok)
        local _, _, r = find()
        M.need(ok, "352.5: a press on a swatch puts its color on the row", "the row has " .. A.rgb(r and r.control.backgroundColor) .. ", pressed " .. A.rgb(S.e) .. ", " .. M.hand)
    end)

    -- Apply
    B.press(M, "352.5: Apply", opts, "apply")
    M.waitFor(5, 400, function() return A.same(C.myColor(), S.e) end, function(ok)
        Q.check(ok, "352.5: Apply gives him the color picked in Options", "he had " .. A.rgb(S.was) .. ", has " .. A.rgb(C.myColor()) .. ", picked " .. A.rgb(S.e) .. ", " .. M.hand)
        if not ok then M.P.off = true; return end
        M.need(A.write({ key = S.e.k, r = S.was.r, g = S.was.g, b = S.was.b }), "set-up: the pick is noted for the scripts after this one", A.FILE)
    end)
    M.step(20, function()
        local w = opts()
        -- (the color alone asks for no restart; an option of this folder that was off before could)
        if w.confirm then Q.say("note: Options asks something after Apply: " .. tostring(w.confirm)) end
        if w.confirm == "restart" then w:answerRestart() elseif w.confirm == "monitor" then w:answerMonitor(true) end
        local r = ZeD.Compat.fileReader("ZeD_chatcolor.txt")
        local line = r and r:readLine() or nil
        if r then r:close() end
        Q.say("note: ZeD's own file for the color, ZeD_chatcolor.txt, " .. (line and ("holds " .. line) or "is not there"))
    end)
    B.pic(M, "options_applied")

    -- back in the game
    B.go(M, "set-up: Back in Options", opts, "back", function() opts():back() end, function() return MM.pauseView == "pause" end)
    M.waitFor(5, 300, function() return MM.pauseView == "pause" end, function(ok)
        M.need(ok, "set-up: Back goes to the pause screen, with nothing to ask", words() .. ", " .. tostring(opts():changedCount()) .. " changed")
    end)
    M.step(10, function() ZeD.openPauseScreen() end)
    M.waitFor(10, 300, function() return not up() end, function(ok) M.need(ok, "set-up: he is back in the game", words()) end)
    M.rest(1500)

    -- what he sees of it himself
    A.chat(M)
    B.own(M, same("picked"), function() return S.e end)
end)
M.finish()
