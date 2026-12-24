-- ZeDUI/tools/qa/mp_ow1_admin_alone.lua  (Dec 23 2026, QA; tag mp_o1al): on the admin's game, before the second player comes.
-- After rt_kit.lua, fx_pad.lua and mp_ow1_kit.lua; key_post.ps1 beside it on the admin's folder (mp_ow1.txt says how).
--   113   the server options window: Server tab, See server options, Change, with a posted mouse. It lies over ZeD's window, takes a
--         click on its third row and shuts with its own Close. Nothing in it is changed. Picture: zqa_ow1_options_window
--   228j / 266   with the stand-in controller: the chat window, Up to the window's box, A for its menu, Name color. On 1.1.9 and 1.2.5
--         it opens Options with the Personal text color row found, and the controller has to be in those Options. Picture: zqa_ow1_name_color
--   352   from punch 352 on Name color holds ZeD's colors itself: A opens them, Down moves on, B goes back to the menu; none is picked.
--         Picture: zqa_ow1_name_color_list
--   258   the Statistics card in a short window: Down reads it to its last line, Up back to its top. Picture: zqa_ow1_statistics_end
--   264   More tools, See server options with A: the card opens in the Character window and the controller comes along
--   264   the Log card: A on Next, then on Prev, puts the view and the controller on the page's first line. Picture: zqa_ow1_log_next
-- It writes forty lines of a made-up mod into the test server's log (twenty a minute is what the server keeps of one player's), so
-- that the log has two pages.
if not (RT and OW1) then error("mp_ow1_admin_alone: rt_kit.lua, fx_pad.lua and mp_ow1_kit.lua first") end
local K = OW1
local H = K.make("mp_o1al", 460000, true)
local Q = H.Q
local F, TC, C = RT.focus(), ZeD.TicketCards, ZeD.Chat
local MM = ZeD.MainMenu
local P = { opts = nil }
local function tr(k, ...) return ZeD.tr(k, ...) end
local function begins(s, w) return string.sub(tostring(s), 1, #w) == w end

function P.fill(from)
    local p = getPlayer()
    local x, y = math.floor(p:getX()), math.floor(p:getY())
    for i = from, from + 19 do
        ISLogSystem.sendLog(p, "QaTapLog", "[1][ISQaThing][" .. K.me .. "][" .. x .. "," .. y .. ",0][qa ow1 line " .. i .. "]")
    end
end
Q.step(5, function()
    P.fill(1)
    P.filledAt = K.now()
end)

-- ===================================================================== 113: the server options window
function P.optsShut()
    local ui = P.opts
    P.opts = nil
    if ui and K.place(ui) then
        if ui.hideTooltip then ui:hideTooltip() end
        ui:setVisible(false)
        ui:removeFromUIManager()
    end
end
H.part("server options window", P.optsShut)
K.open(H, "server")
K.tap(H, "server", "options", "See server options")
K.waitCard(H, "server", "srvopts", "the server options card")
H.step(10, function()
    P.before = ISServerOptions and ISServerOptions.instance
    P.scroll0 = K.tk("server").off
end)
K.click(H, "the card's Change button", function()
    local w, st = K.side("server")
    local z = K.find(st, "optchange")
    if not z then return nil end
    return K.at(w, z)
end, function()
    local w, st = K.side("server")
    K.press(w, K.find(st, "optchange"))
end)
H.waitFor(4, 300, function()
    local ui = ISServerOptions.instance
    return ui ~= nil and ui ~= P.before and K.place(ui) ~= nil
end, function(ok)
    P.opts = ok and ISServerOptions.instance or nil
    if not H.need(ok, "a press on Change opens the game's server options window", K.where("server")) then return end
end)
H.step(30, function()
    local ui, w = P.opts, RT.cw()
    local a, b = K.place(ui), K.place(w)
    Q.check(ui:isVisible() and a ~= nil and b ~= nil and a > b, "the server options window comes up in front of ZeD's window", "place " .. tostring(a) .. " over " .. tostring(b)
        .. (K.posted and ", by a posted mouse press" or ", by the window's own handlers"))
    local W, S = getCore():getScreenWidth(), getCore():getScreenHeight()
    local c = ui.cancel
    Q.check(ui:getX() >= 0 and ui:getY() >= 0 and c:getAbsoluteX() + c:getWidth() <= W and c:getAbsoluteY() + c:getHeight() <= S,
        "the whole server options window is on the screen, its Close button too", math.floor(ui:getX()) .. "," .. math.floor(ui:getY()) .. " " .. math.floor(ui:getWidth()) .. "x" .. math.floor(ui:getHeight()) .. " in " .. W .. "x" .. S)
    Q.check(#ui.datas.items > 20, "it lists the server's options", #ui.datas.items .. " rows")
    K.pic("options_window")
end)
H.step(90, function() end)
-- the third row, pressed where the window lies over ZeD's when it does
function P.row3()
    local d, w = P.opts.datas, RT.cw()
    local x0, x1 = d:getAbsoluteX(), d:getAbsoluteX() + d:getWidth() - 30
    local y = d:getAbsoluteY() + d.itemheight * 2.5
    local l, r = math.max(x0, w:getAbsoluteX()), math.min(x1, w:getAbsoluteX() + w:getWidth())
    P.over = r - l > 40 and y > w:getAbsoluteY() and y < w:getAbsoluteY() + w:getHeight()
    if P.over then return (l + r) / 2, y end
    return x0 + 60, y
end
K.click(H, "the window's third row", P.row3, function() P.opts.datas:onMouseDown(60, P.opts.datas.itemheight * 2.5) end)
H.step(10, function()
    local card = K.card("server")
    Q.check(P.opts.datas.selected == 3, "a click on its third row picks that row", "picked " .. tostring(P.opts.datas.selected) .. ", over ZeD's window: " .. tostring(P.over))
    Q.check(card ~= nil and card.kind == "srvopts" and K.place(P.opts) ~= nil and K.place(P.opts) > K.place(RT.cw()), "the click did nothing to ZeD's window behind it, which stays behind",
        K.where("server"))
end)
K.click(H, "the window's Close button", function()
    local c = P.opts.cancel
    return c:getAbsoluteX() + c:getWidth() / 2, c:getAbsoluteY() + c:getHeight() / 2
end, function() P.opts:onOptionMouseDown(P.opts.cancel, 0, 0) end)
H.waitFor(4, 200, function() return K.place(P.opts) == nil end, function(ok)
    Q.check(ok, "its Close button shuts it, and ZeD's card is still there", K.where("server"))
end)

-- ===================================================================== 228j and 266: the chat window's box by controller
function P.chatShut()
    P.optsShut()
    local m = MainScreen.instance
    if MM.pauseOpts and MM.pauseOpts.find then MM.pauseOpts.find:setText("") end
    if m and m.inGame and m:isVisible() then ZeD.openPauseScreen() end
    local menu = ZeD.WindowMenu and ZeD.WindowMenu.current
    if menu and menu.close then menu:close() end
    if C.win and C.win:isVisible() then C.win:close() end
end
function P.pauseUp() local m = MainScreen.instance; return m ~= nil and m.inGame == true and m:isVisible() end
function P.menu()
    local m = ZeD.WindowMenu and ZeD.WindowMenu.current
    local lv = m and m.win == C.win and m._levels and m._levels[#m._levels]
    if lv then return m, lv end
    return nil
end
function P.focusWord()
    local f = QAPAD.jd and QAPAD.jd.focus
    if f == nil then return "nothing" end
    if f == C.win then return "the chat window" end
    if f == MainScreen.instance then return "the pause screen" end
    if f == MM.pauseOpts then return "Options" end
    return tostring(f.Type)
end
H.part("chat window by controller", P.optsShut)
K.pad(H)
H.step(5, function() C.open(false, true) end)      -- (the wheel's Chat makes this call)
H.waitFor(10, 300, function() return C.win ~= nil and C.win:isVisible() and QAPAD.jd.focus == C.win end, function(ok)
    H.need(ok, "the chat window is open and has the controller", "the controller is on " .. P.focusWord())
end)
do
    local s = { n = 0, t = 0, seen = {} }
    H.waitFor(10, 3000, function()
        s.t = s.t + 1
        if s.t % 16 == 1 then
            if s.seen[#s.seen] ~= C.win.zone then s.seen[#s.seen + 1] = C.win.zone end
            if C.win.zone == "box" or s.n >= 80 then return true end
            s.n = s.n + 1
            QAPAD.dir("up")
        elseif s.t % 16 == 5 then
            QAPAD.up()
        end
        return false
    end, function()
        QAPAD.up()
        local ok = C.win.zone == "box"
        Q.check(ok, "Up goes from the chat lines over the tabs to the window's box", s.n .. " presses: " .. table.concat(s.seen, ", "))
        if not ok then H.ok = false end
    end)
end
K.tapPad(H, "A")
H.waitFor(4, 200, function() return P.menu() ~= nil end, function(ok)
    Q.check(ok, "A on the box opens its menu", "the controller is on " .. P.focusWord())
    if not ok then H.ok = false; return end
    local names, _, lv = {}, P.menu()
    P.want = tr("UI_ZeD_Chat_NameColor")
    for i, r in ipairs(lv.rows) do
        if r.def then
            names[#names + 1] = tostring(r.def.name)
            if r.def.name == P.want then P.rowI, P.kids = i, r.def.children ~= nil end
        end
    end
    H.need(P.rowI ~= nil, "the menu has Name color", table.concat(names, ", "))
end)
do
    local s = { n = 0, t = 0 }
    H.waitFor(6, 900, function()
        s.t = s.t + 1
        local _, lv = P.menu()
        if not lv then return true end
        if s.t % 16 == 1 then
            if lv.sel == P.rowI or s.n >= 20 then return true end
            s.n = s.n + 1
            QAPAD.dir("down")
        elseif s.t % 16 == 5 then
            QAPAD.up()
        end
        return false
    end, function()
        QAPAD.up()
        local _, lv = P.menu()
        if not H.need(lv ~= nil and lv.sel == P.rowI, "the D-pad reaches Name color", "on row " .. tostring(lv and lv.sel) .. " of the menu, wanted " .. tostring(P.rowI)) then return end
        -- (C.keepColor came with punch 352: with it Name color has its colors again on the released 42.23)
        local refused = ZeD.Compat.refuses("saveOptions")
        if C.keepColor then
            Q.check(P.kids == true and not refused, "352 Name color holds the colors itself again", "it has a list: " .. tostring(P.kids) .. ", the game counts as refusing to save options: " .. tostring(refused))
        end
        P.sel1, P.mine = lv.sel, P.color()
    end)
end
-- Name color goes one of two roads: its own list of colors (punch 352), or Options (1.1.9 and 1.2.5, and a game that refuses to save options)
function P.color()
    local c = C.myColor()
    return c and string.format("%.3f %.3f %.3f", c.r, c.g, c.b) or "none"
end
function P.level() local m = P.menu(); return m and #m._levels or 0 end
function P.list(n, fn) H.step(n, function() if P.kids then fn() end end) end
function P.opts2(n, fn) H.step(n, function() if not P.kids then fn() end end) end
K.tapPad(H, "A")
H.waitFor(10, 400, function()
    if P.kids then return P.level() == 2 end
    return P.pauseUp() and MM.pauseView == "options" and MM.pauseOpts ~= nil and MM.pauseOpts:isVisible()
end, function(ok)
    if P.kids then
        local _, lv = P.menu()
        local names = {}
        for _, r in ipairs(lv and P.level() == 2 and lv.rows or {}) do if r.def then names[#names + 1] = tostring(r.def.name) end end
        Q.check(ok and #names == #C.PALETTE and lv.sel ~= nil and QAPAD.jd.focus == ZeD.WindowMenu.current and not P.pauseUp(),
            "352 A on Name color opens its list of colors, all of them, with the controller in it, and no Options", #names .. " of " .. #C.PALETTE .. ": " .. table.concat(names, ", ") .. "; the controller is on "
            .. P.focusWord() .. ", the pause screen " .. tostring(P.pauseUp()))
        P.sel2 = lv and lv.sel
    else
        Q.check(ok, "A on Name color opens Options", "pause screen " .. tostring(P.pauseUp()) .. ", view " .. tostring(MM.pauseView))
    end
    if not ok then H.ok = false end
end)
P.list(30, function() K.pic("name_color_list") end)
P.list(90, function() end)
P.list(2, function() QAPAD.dir("down") end)
P.list(4, function() QAPAD.up() end)
P.list(10, function()
    local _, lv = P.menu()
    Q.check(P.level() == 2 and lv.sel == P.sel2 + 1, "352 Down goes on to the next color", "from row " .. tostring(P.sel2) .. " to " .. tostring(lv and lv.sel))
end)
P.list(2, function() QAPAD.down("B") end)
P.list(5, function() QAPAD.up() end)
P.list(10, function()
    local _, lv = P.menu()
    Q.check(P.level() == 1 and lv.sel == P.sel1 and QAPAD.jd.focus == ZeD.WindowMenu.current and P.color() == P.mine, "352 B goes back to the chat window's menu, on Name color, and no color was picked",
        "level " .. P.level() .. ", row " .. tostring(lv and lv.sel) .. " (Name color is " .. tostring(P.sel1) .. "), the controller is on " .. P.focusWord() .. ", his color " .. tostring(P.mine) .. " to " .. P.color())
end)
P.opts2(40, function()
    local o, rows, has = MM.pauseOpts, {}, false
    for _, r in ipairs(o._findCache and o._findCache.rows or {}) do
        if r.opt then
            rows[#rows + 1] = tostring(r.opt.name)
            if r.opt.name == "mpTextColor" then has = true end
        end
    end
    Q.check(has, "Options shows the Personal text color row, found", "Find holds '" .. tostring(o.find and o.find:getText()) .. "', rows: " .. table.concat(rows, ", "))
    K.pic("name_color")
end)
P.opts2(90, function()
    P.zone0, P.on0 = C.win.zone, P.focusWord()
    P.dir0 = nil
end)
P.opts2(2, function() QAPAD.dir("down") end)
P.opts2(4, function() QAPAD.up() end)
P.opts2(10, function() end)
P.opts2(6, function()
    -- (the same road for the wheel's ZeD setup hands the controller to the pause screen: padToPause in ZeD_DpadWheels.lua)
    local f = QAPAD.jd.focus
    Q.check(f ~= nil and f ~= C.win, "the controller is in the Options that came up, not in the chat window behind them",
        "it was on " .. P.on0 .. ", after Down on " .. P.focusWord() .. "; the chat window's place " .. tostring(P.zone0) .. " to " .. tostring(C.win.zone))
end)
H.part("chat window shut", P.chatShut)
H.waitFor(20, 400, function() return not P.pauseUp() end, function(ok)
    Q.check(ok, "put back: the pause screen is shut")
end)

-- ===================================================================== 258: the staff's Statistics card
H.part("Statistics card")
K.open(H, "admin")
K.tap(H, "admin", "more:statistics", "Statistics under More tools")
K.waitCard(H, "admin", "stats", "the Statistics card")
K.short(H, RT.ww, 0.55)
K.pad(H, RT.ww)
K.stand(H, RT.ww, "tk:back", "the card's back key")
H.step(10, function()
    local _, off, max, view = K.scroll(K.card("admin") and RT.ww()._adminTab)
    H.need(max > 60 and off <= 1, "the card is longer than its view and starts at its top", "view " .. math.floor(view) .. ", " .. math.floor(max) .. " more below, at " .. math.floor(off))
end)
do
    local function get() return RT.ww() end
    local function st() local _, s = K.side("admin"); return s and s.card and s or nil end
    local down = { get = get, st = st, dir = "down", max = 90, done = function(r) return not begins(r.id, "tk:") end }
    K.walk(H, down)
    H.step(20, function()
        local ok, words = K.covered(down)
        Q.check(ok, "Down reads the whole Statistics card, to its last line", words)
        K.pic("statistics_end")
    end)
    -- (two reads of the card's numbers go by: the view must not be pulled back)
    H.waitMs(2600)
    H.step(5, function()
        local _, off, max = K.scroll(st())
        Q.check(off >= max - 1, "its end stays in sight while the numbers are read again", math.floor(off) .. " of " .. math.floor(max))
    end)
    local up = { get = get, st = st, dir = "up", max = 90, done = function(r) return r.id == "tk:back" and r.off <= 1 end }
    K.walk(H, up)
    H.step(5, function()
        local ok, words = K.covered(up)
        Q.check(ok, "Up reads it back to its top", words)
    end)
end

-- ===================================================================== 264: a card opened in the other window
H.part("options from the Admin tab by controller")
K.open(H, "server")
K.open(H, "admin")
K.pad(H, RT.ww)
K.stand(H, RT.ww, "adm:b:more:options", "See server options under More tools")
K.tapPad(H, "A")
K.waitCard(H, "server", "srvopts", "the server options card, in the Character window")
H.step(20, function()
    local w = F.getFocusedWindow(RT.pn)
    Q.check(w == RT.cw() and QAPAD.jd.focus == RT.cw(), "the controller goes along to the card in the Character window", "it is on " .. (w == RT.cw() and "the Character window" or w == RT.ww() and "the World window" or "nothing")
        .. ", stop " .. K.on(RT.cw()))
end)
K.tapDir(H, "down")
K.tapDir(H, "down")
H.step(4, function()
    Q.check(begins(K.on(RT.cw()), "tk:opt:"), "Down there goes on to the options in the list", "on " .. K.on(RT.cw()))
end)

-- ===================================================================== 264: the Log card, Next and Prev
H.part("Log card")
H.waitFor(5, 9000, function() return K.now() - P.filledAt > 63000 end, function() P.fill(21) end)
H.waitMs(2500)
K.open(H, "admin")
K.tap(H, "admin", "sum:log", "the Log row")
K.waitCard(H, "admin", "log", "the Log card")
H.waitFor(5, 900, function() local pg = ZeD.Logs.page; return pg ~= nil and (pg.pages or 1) >= 2 and #(pg.rows or {}) > 5 end, function(ok)
    local pg = ZeD.Logs.page
    H.need(ok, "the log has two pages", tostring(pg and #(pg.rows or {})) .. " lines on the page, " .. tostring(pg and pg.pages) .. " pages")
end)
K.short(H, RT.ww, 0.7)
K.pad(H, RT.ww)
function P.turn(id, words, to)
    K.stand(H, RT.ww, "tk:" .. id, words)
    H.step(10, function()
        local t = K.tk("admin")
        P.off0, P.first0 = t.off, ZeD.Logs.page.rows[1].s
        H.need(t.off > 100, "the view is at the foot of the page", math.floor(t.off) .. " down")
    end)
    K.tapPad(H, "A")
    H.waitFor(4, 900, function()
        local pg, card = ZeD.Logs.page, K.card("admin")
        return pg ~= nil and (pg.page or 1) == to and card ~= nil and card.toTop == nil and pg.rows[1] ~= nil and pg.rows[1].s ~= P.first0
    end, function(ok) H.need(ok, words .. " with A brings page " .. to, "page " .. tostring(ZeD.Logs.page and ZeD.Logs.page.page)) end)
    H.step(20, function()
        local t, rows = K.tk("admin"), ZeD.Logs.page.rows
        local want, it = "tk:l:" .. tostring(rows[1].s), nil
        for _, i in ipairs(t.items) do if i.c and i.c.id == "l:" .. tostring(rows[1].s) then it = i end end
        local on = K.on(RT.ww())
        Q.check(on == want, words .. ": the controller lands on the new page's first line", "on " .. on .. ", the first line is " .. want)
        Q.check(it ~= nil and it.y >= t.off - 1 and it.y + it.rowH <= t.off + t.csh + 1 and t.off < P.off0, words .. ": the view goes up to that line",
            "view " .. math.floor(P.off0) .. " to " .. math.floor(t.off) .. ", the line at " .. tostring(it and math.floor(it.y)) .. " in a view of " .. math.floor(t.csh))
        P.second = rows[2] and "tk:l:" .. tostring(rows[2].s)
        if to == 2 then K.pic("log_next") end
    end)
    H.step(to == 2 and 90 or 5, function() end)
    K.tapDir(H, "down")
    H.step(4, function()
        Q.check(K.on(RT.ww()) == P.second, words .. ": Down goes on to its second line", "on " .. K.on(RT.ww()) .. ", wanted " .. tostring(P.second))
    end)
end
P.turn("lnext", "Next", 2)
P.turn("lprev", "Prev", 1)

H.finish(P.chatShut)
