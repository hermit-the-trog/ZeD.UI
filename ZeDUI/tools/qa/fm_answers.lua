-- ZeDUI/tools/qa/fm_answers.lua  (Dec 23 2026, QA; tag fm_answers): main menu only. Punch 352 points 1 and 2 (a name used
-- already asks first) and the main menu's part of punch 351 point 6 (every button on the screen at 1280x800 with Large text).
-- Both lines, once and unattended; no character, no kit. Start it with fm_answers.txt, which says how: at 1280x800.
--
-- Punch 351 point 6, at 1280x800 only (at any other size it is a SKIP): the Load, Mods (its list, Profiles and Load order) and
-- Options windows, the Sandbox and Looks pages, all with Large text. Each list is stepped from its top to its end, each tab
-- and page in turn. Every button of the foot band is inside the band, the window and the screen, as wide as its words need,
-- and stands on no other. Every control of the rows and panes is inside the window; the menu's own pointer is asked at its
-- middle and just inside its four corners what is there (asking presses nothing). Every row comes wholly into view, and no
-- control in it is cut by the list's edge. The questions the band asks are looked at too. Then the buttons are clicked.
-- Punch 352 point 2, Sandbox options, Presets, Save as preset: "QAfm My Rules" saved, then again with another day length. The
-- question names it, nothing is written while it stands, Escape and Cancel come back to the name as typed, Replace writes over
-- it. Again as "qafm my rules". Again with a controller: the hand is on Cancel, A and B are Cancel, right and A is Replace.
--   One file: the game's own list (getSandboxPresets) reads the folder Sandbox Presets anew at each call, so the script sees it.
-- Punch 352 point 1, New game, Looks, Outfits: the same with the outfit "QAfm Range day" and Random between the saves.
--
-- How it is pressed: the mouse by standing in for its place and its left button (as fm_left.lua), so the desk's own pointer
-- finds and presses what is drawn; the controller and Escape through the game's MainScreen. The names are put in the
-- field by the script, not typed on a keyboard.
-- Not really done: Play (Load, Looks), Accept and Back in Mods and Apply in Options reach a stand-in, as the real ones start a
-- game, may load the game's Lua again or save the options. No display, language or font setting is touched.
-- Puts back: the preset and the outfit (deleted by ZeD's own Delete, and by the game's calls when that failed), the
-- sandbox settings, the option (by Discard changes), the text size, the mouse, the controller flag, the note about mods, the
-- lightning, the main window. The look on New game's last page is another one than before (Random); the game keeps none of it.
-- Pictures, with the screen's size at the end: zqa_fm_answers_1_load, _2_load_delete, _3_mods, _4_mods_profiles, _5_mods_order,
-- _6_options, _7_options_back (its question has three answers), _8_sandbox, _9_sandbox_replace, _10_sandbox_replace_pad,
-- _11_looks, _12_looks_replace, _13_looks_replace_pad.
local TAG = "fm_answers"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.pointer and MM.openItems and MM.dropLive and MM.openMods and MM.openOptions and MM.activeWindow and MM.layout
    and ZeD.Compat and ZeD.Compat.newSandboxOptions and ZeD.applyTheme and CharacterCreationMain and getSandboxPresets and MainScreen and MainScreen.instance) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local W, H = getCore():getScreenWidth(), getCore():getScreenHeight()
local SIZE = W .. "x" .. H
local SMALL = W == 1280 and H == 800
local P351, P352A, P352B = "punch 351 point 6, ", "punch 352 point 1, ", "punch 352 point 2, "
local S = { pass = 0, fail = 0, skip = 0, stages = {}, si = 1, maxMs = 360000, start = getTimestampMs(), pics = 0, stands = {} }
local X = {}                                   -- the part that runs: X.over says it is left out from here on
local P = { x = 0, y = 0, down = false }       -- the mouse that is stood in for

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function skip(what, why) S.skip = S.skip + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
-- silent when it is so; when it is not, a failing line, and the rest of the part is left out
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
-- after(ms, fn): fn once that time has passed and three frames were drawn; waitFor(cond, most, fn): fn(met) as soon as
-- the condition holds, or when its time is up; C: a stage that is left out when the part's set-up failed
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not (S.dead or X.over) then fn(met) end end end
local function over(cond) return function() return S.dead or X.over or cond() end end
local function find(list, id) for _, h in ipairs(list or {}) do if h.id == id then return h end end return nil end
-- a stand-in: v at t[k] until putBack, which goes newest first
local function stand(t, k, v) S.stands[#S.stands + 1] = { t, k, rawget(t, k) }; t[k] = v end
local function putBack()
    for i = #S.stands, 1, -1 do
        local s = S.stands[i]
        S.stands[i] = nil
        s[1][s[2]] = s[3]
    end
end
local function part()
    after(150, function()
        P.down = false
        MM.forceGamepad = S.padWas
        putBack()
        X = { over = S.dead }
        if not S.dead then MM.ctx.open = nil end
    end)
end
local function shoot(name)
    after(300, C(function()
        local z = MM._life and MM._life.zap      -- (no lightning in the picture)
        if z then z.t0, z.nextAt = nil, 1e15 end
    end))
    after(250, C(function() S.pics = S.pics + 1; getCore():TakeFullScreenshot("zqa_fm_answers_" .. name .. "_" .. SIZE .. ".png") end))
    after(1300, function() end)
end

function P.on()
    if P.was then return end
    P.was = { getMouseX, getMouseY, isMouseButtonDown }
    getMouseX = function() return P.x end
    getMouseY = function() return P.y end
    isMouseButtonDown = function(b) return b == 0 and P.down end
end
function P.off()
    P.down = false
    if not P.was then return end
    getMouseX, getMouseY, isMouseButtonDown = P.was[1], P.was[2], P.was[3]
    P.was = nil
end

-- ----------------------------------------------------------------------------
-- The window that is up, and ways to press it
-- ----------------------------------------------------------------------------
local function win() return MM.activeWindow() end
-- the view is up, drawn, and the desk is not leaning in or out
local function up(view)
    local w = win()
    return MM.view == view and w ~= nil and w:isVisible() and MM._dip == nil and #(w._specs or {}) > 0 and MM.isUp(MainScreen.instance)
end
local function large()
    if SMALL and ZeD.currentSize ~= "large" then ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, "large") end
end
local function toMain()
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end
local function enter(view, title, go)
    after(60, C(function() large(); if not up(view) then go() end end))
    waitFor(over(function() return up(view) end), 15000, C(function(met) need(met, "set-up: " .. title .. " is up", "view " .. tostring(MM.view)) end))
    after(450, C(function() need(up(view), "set-up: " .. title .. " stays up", "view " .. tostring(MM.view)) end))
end
-- a click at the middle of the box where() gives: there, down, up. The interface looks at the mouse ten times a second.
-- soft: a button that is not there or dimmed is a SKIP, and the rest of the part is left out with it
local function click(what, where, soft)
    after(90, C(function()
        local h, why = where()
        local ok = h ~= nil and not h.disabled
        why = why or (h and "it is dimmed") or "it is not there"
        if not ok and soft then skip(what, why); X.over = true; return end
        if not need(ok, "set-up: " .. what .. " can be pressed", why) then return end
        P.x, P.y, P.id = math.floor(h.x + h.w / 2), math.floor(h.y + h.h / 2), h.id
    end))
    after(260, C(function() P.hot = MM.ctx.hot; P.down = true end))
    after(240, function() P.down = false end)
    after(240, function() end)
end
local function button(id) return function() local w = win(); return find(w._hits, w.kind .. ":" .. id) end end
-- a row of the menu that is open, by its words
local function menuRow(words)
    return function()
        if not MM.ctx.open then return nil, "no menu is open" end
        for i, it in ipairs(MM.openItems() or {}) do
            if type(it) == "table" and it.text == words() then return find(MM.root.drop._hits, "drop:" .. MM.ctx.open .. ":" .. i), "its row is not drawn" end
        end
        return nil, "no row " .. words()
    end
end
local function escape() after(200, C(function() MainScreen.instance:onKeyRelease(Keyboard.KEY_ESCAPE) end)); after(200, function() end) end
local function pad(name) after(280, C(function() MainScreen.instance:onJoypadDown(Joypad[name], nil) end)); after(200, function() end) end
local function where() return "pointer on " .. tostring(P.hot) .. " at " .. P.x .. "," .. P.y end

-- ----------------------------------------------------------------------------
-- Punch 351 point 6: what is on the screen, whole, and answers where it is drawn
-- ----------------------------------------------------------------------------
local SCREEN = { x = 0, y = 0, w = W, h = H }
local PLACES = { { 0.5, 0.5 }, { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }
local G = { ctx = { wasDown = false } }        -- a pointer of the script's own, for asking only
local function within(a, b) return a.x >= b.x - 0.5 and a.y >= b.y - 0.5 and a.x + a.w <= b.x + b.w + 0.5 and a.y + a.h <= b.y + b.h + 0.5 end
local function place(h) return math.floor(h.x) .. "," .. math.floor(h.y) .. " " .. math.floor(h.w + 0.5) .. " by " .. math.floor(h.h + 0.5) end
local function whole(w) return { x = w:getAbsoluteX(), y = w:getAbsoluteY(), w = w.width, h = w.height } end
local function put(list, s)
    for _, o in ipairs(list) do if o == s then return end end
    list[#list + 1] = s
end
local function some(list)
    local t = {}
    for i = 1, math.min(6, #list) do t[i] = list[i] end
    return table.concat(t, "; ") .. (#list > 6 and ("; and " .. (#list - 6) .. " more") or "")
end
-- a sheet: what was seen of one window
local function sheet(title)
    return { title = title, page = "", band = {}, ctl = {}, row = {}, ids = {}, n = 0, off = 0, asked = 0, rows = {}, total = 0, seen = 0, states = 0, room = W }
end

-- the foot band as it stands: the page's buttons, or a question's answers and its field
function G.band(R, state)
    local T, w = ZeD.T, win()
    local box, tube = whole(w), MM.layout()
    local at = state or (R.page ~= "" and R.page) or "its buttons"
    if not (within(box, SCREEN) and within(box, { x = tube.tx, y = tube.ty, w = tube.tw, h = tube.th })) then
        put(R.band, "the window (" .. place(box) .. ") runs off the monitor (" .. tube.tx .. "," .. tube.ty .. " " .. tube.tw .. " by " .. tube.th .. ")")
    end
    local strip = { x = box.x, y = box.y + (w._bandY or 0), w = box.w, h = w._bandH or 0 }
    local list, first = {}, w.width
    for _, b in ipairs(w._specs) do
        if b.band then
            local r = { x = box.x + b.x, y = box.y + b.y, w = b.w, h = b.h, name = tostring(b.text) }
            if not (within(r, strip) and within(r, SCREEN)) then put(R.band, at .. ": " .. r.name .. " (" .. place(r) .. ") runs off the band (" .. place(strip) .. ")") end
            local wide = ZeD.Molecules.buttonW(b.text)
            if b.w < wide - 0.5 then put(R.band, at .. ": " .. r.name .. " is " .. b.w .. " wide, its words need " .. wide) end
            for _, o in ipairs(list) do
                if r.x < o.x + o.w and o.x < r.x + r.w and r.y < o.y + o.h and o.y < r.y + r.h then put(R.band, at .. ": " .. r.name .. " stands on " .. o.name) end
            end
            list[#list + 1] = r
            first = math.min(first, b.x)
        end
    end
    if #list == 0 then put(R.band, at .. ": no button at all") end
    local e = w.confirm and ((w.field and w.field:isVisible() and w.field) or (w.renameEntry and w.renameEntry:isVisible() and w.renameEntry)) or nil
    if e and (e.x < 0 or e.x + e.width > first) then put(R.band, at .. ": the name's field (" .. e.x .. " to " .. (e.x + e.width) .. ") runs under the buttons (from " .. first .. ")") end
    R.states = R.states + 1
    if first < R.room then R.room, R.tight = first, at .. ", " .. #list .. " buttons" end
    return first, T
end
-- the question's words as the band draws them: cut to the room its buttons leave
function G.words()
    local T, w = ZeD.T, win()
    local first = w.width
    for _, b in ipairs(w._specs) do if b.band then first = math.min(first, b.x) end end
    return ZeD.Atoms.truncateText(tostring(w._bandAsk or ""), T.fontF2, math.max(0, first - T.px(8) * 2 - T.px(6) * 2))
end

local function top(hits, x, y)
    for i = #hits, 1, -1 do
        local h = hits[i]
        if x >= h.x and x < h.x + h.w and y >= h.y and y < h.y + h.h then return h end
    end
    return nil
end
-- the menu's own pointer at the control's middle and corners. A smaller control that lies on it (a row's tick box) and
-- the list's scroll bar over a row's end are fine.
function G.ask(R, w, h, at)
    local panels = { MM.root.drop, w, MM.root.bar, MM.root.icons, MM.root }
    for _, p in ipairs(PLACES) do
        P.x, P.y = math.floor(h.x + 1 + (h.w - 3) * p[1]), math.floor(h.y + 1 + (h.h - 3) * p[2])
        local t = top(w._hits, P.x, P.y)
        if t and t.id ~= h.id and not within(t, h) and not string.find(tostring(t.id), "track$") then put(R.ctl, at .. tostring(h.id) .. " lies under " .. tostring(t.id) .. " at " .. P.x .. "," .. P.y)
        else
            local want = t and not t.disabled and t.id or nil
            G.ctx.hot, G.ctx.ranAt, G.ctx.wasDown = want, getTimestampMs(), false
            MM.pointer(G.ctx, panels)
            if G.ctx.hot ~= want then put(R.ctl, at .. tostring(h.id) .. " at " .. P.x .. "," .. P.y .. ": the pointer finds " .. tostring(G.ctx.hot or "nothing")) end
        end
        R.asked = R.asked + 1
    end
end
function G.controls(R, w)
    local box, at = whole(w), R.page ~= "" and (R.page .. ", ") or ""
    for _, h in ipairs(w._hits) do
        local id = tostring(h.id)
        if h.w > 0 and h.h > 0 and not (within(h, box) and within(h, SCREEN)) then put(R.ctl, at .. id .. " (" .. place(h) .. ") runs off the window (" .. place(box) .. ")") end
        if not h.disabled and (h.fn or h.drag) and h.w >= 5 and h.h >= 5 then G.ask(R, w, h, at) end
        if not R.ids[at .. id] then
            R.ids[at .. id] = true
            R.n = R.n + 1
            if h.disabled then R.off = R.off + 1 end
        end
    end
    -- the page's own line in the page list, and the open tab, whole
    if w._pagesBox and w.pageIdx then
        local own, tall = find(w._hits, w.kind .. ":page:" .. w.pageIdx), 0
        for _, h in ipairs(w._hits) do if string.find(tostring(h.id), "^" .. w.kind .. ":page:") then tall = math.max(tall, h.h) end end
        if not own or own.h < tall - 0.5 then put(R.ctl, at .. "its line in the page list is " .. (own and (own.h .. " of " .. tall .. " tall") or "not there")) end
    end
    if w.kind == "mods" and w.page == "list" then
        for _, t in ipairs((w:tabList())) do
            local own = t[1] == w.filter and find(w._hits, "mods:tab:" .. t[1])
            local wide = ZeD.TM:MeasureStringX(ZeD.T.fontF2, t[2])
            if t[1] == w.filter and (not own or own.w < wide) then put(R.ctl, at .. "the open tab is cut: " .. (own and own.w or 0) .. " wide, its words " .. wide) end
        end
    end
end
-- the list's rows: each comes wholly into view, and then nothing in it is cut by the list's edge. A long list of mods is
-- jumped over in its middle (jump): only rows wholly in view are counted there. The Mods window names only rows in sight.
function G.rows(R, w, jump)
    local l = w._list
    if not l then return end
    local sight = w.kind == "mods"
    local ax, ay = w:getAbsoluteX(), w:getAbsoluteY()
    local x0, x1, y0, y1 = ax + l.x, ax + l.x + l.w, ay + l.y, ay + l.y + l.h
    for _, s in ipairs(w._specs) do
        if s.listRow and s.ry and s.rh then
            local key = R.page .. " " .. tostring(s.id)
            local a = y0 + s.ry - w.scroll
            local b = a + s.rh
            local st = R.rows[key]
            if not st and (not sight or (b > y0 and a < y1 and (not jump or (a >= y0 - 0.5 and b <= y1 + 0.5)))) then
                st = { tall = {} }
                R.rows[key] = st
                R.total = R.total + 1
            end
            st = st or { tall = {} }
            if a >= y0 - 0.5 and a < y1 then st.head = true end
            if b <= y1 + 0.5 and b > y0 then st.foot = true end
            local all = a >= y0 - 0.5 and b <= y1 + 0.5
            if not st.seen and (all or (s.rh > l.h and st.head and st.foot)) then st.seen = true; R.seen = R.seen + 1 end
            if all then
                local tall = 0
                for _, h in ipairs(w._hits) do
                    local mx, my = h.x + h.w / 2, h.y + h.h / 2
                    if mx > x0 and mx < x1 and my > a and my < b and not string.find(tostring(h.id), "track$") then
                        tall = math.max(tall, h.h)
                        if h.x < x0 - 0.5 or h.x + h.w > x1 + 0.5 then put(R.row, key .. ": " .. tostring(h.id) .. " runs out of the list at the side") end
                        if s.rowRef then
                            -- (what is drawn past the list's edge has its box cut there: shorter than elsewhere)
                            local id = tostring(h.id)
                            local was = st.tall[id]
                            if h.y < a - 0.5 or h.y + h.h > b + 0.5 then put(R.row, key .. ": " .. id .. " (" .. place(h) .. ") runs out of its row (" .. math.floor(a) .. " to " .. math.floor(b) .. ")") end
                            if was and math.abs(was - h.h) > 1 then put(R.row, key .. ": " .. id .. " is cut by the list's edge, " .. math.min(was, h.h) .. " of " .. math.max(was, h.h) .. " tall") end
                            st.tall[id] = math.max(was or 0, h.h)
                        end
                    end
                end
                if not s.rowRef and tall < s.rh - 0.5 then put(R.row, key .. ": its place to press is " .. tall .. " of " .. s.rh .. " tall") end
            end
        end
    end
end
-- every page that stops(window) names ({ its name, fn that shows it }), each list from its top to its end; pane: the pane
-- at the right instead of the list. A list of mods past eight steps goes on at its end. A hundred seconds at most a window.
local STEPS_MOST = 8
local function walk(R, stops, pane)
    local f, box = pane and "dscroll" or "scroll", pane and "_detail" or "_list"
    local st = { i = 0 }
    waitFor(over(function()
        local w = win()
        st.list = st.list or stops(w)
        if not st.on then
            st.i = st.i + 1
            local p = st.list[st.i]
            if not p then return true end
            R.page, st.on, st.n, st.k, st.last = p[1], true, 0, 0, nil
            p[2](w)
            w[f] = 0
            return false
        end
        st.n = st.n + 1
        if st.n < 3 then return false end        -- (drawn afresh)
        st.n = 0
        local at = w[f] or 0
        if st.last == nil then G.band(R) end
        G.controls(R, w)
        st.k = st.k + 1
        local long = w.kind == "mods" and not pane and st.k >= STEPS_MOST
        if not pane then G.rows(R, w, long) end
        if not w[box] or at == st.last then st.on = false; return false end
        st.last = at
        if st.k == STEPS_MOST + 1 and at - (st.from or at) > w[box].h then R.jumped = (R.jumped or 0) + 1 end
        st.from = at
        w[f] = at + (long and 1000000 or math.max(20, math.floor(w[box].h * 0.6)))
        return false
    end), 100000, C(function(met)
        if not met then put(R.row, "out of time on page " .. tostring(st.i) .. " of " .. #(st.list or {})) end
        local w = win()
        w[f] = 0
        if st.list and st.list[1] then st.list[1][2](w) end
        R.page = ""
    end))
end
local function one() return { { "", function() end } } end
local function tell(R)
    after(60, C(function()
        check(R.states > 0 and #R.band == 0, P351 .. R.title .. ": every button of the foot band is on the screen and whole",
            R.states .. " states of the band, the fullest leaves " .. math.floor(R.room) .. " free (" .. tostring(R.tight) .. ")" .. (#R.band > 0 and ("; " .. some(R.band)) or ""))
        check(R.n > 0 and #R.ctl == 0, P351 .. R.title .. ": every control is on the screen and answers the pointer where it is drawn",
            R.n .. " controls, " .. R.off .. " of them dimmed, asked at " .. R.asked .. " places" .. (#R.ctl > 0 and ("; " .. some(R.ctl)) or ""))
        local miss = {}
        for k, st in pairs(R.rows) do if not st.seen then miss[#miss + 1] = k end end
        if #miss > 0 then put(R.row, "never wholly in view: " .. some(miss)) end
        if R.total == 0 then skip(P351 .. R.title .. ": its rows", "the list has none")
        else check(#R.row == 0, P351 .. R.title .. ": every row comes wholly into view, nothing in it cut", R.seen .. " of " .. R.total .. " rows" .. (R.jumped and (", the middle of " .. R.jumped .. " long lists not looked at") or "") .. (#R.row > 0 and ("; " .. some(R.row)) or "")) end
    end))
end
-- the menu that is open: its rows on the screen, one place each
local function menuWhole(title)
    after(60, C(function()
        local n, live, bad, tube = 0, #MM.dropLive(), {}, MM.layout()
        for _, h in ipairs(MM.root.drop._hits or {}) do
            if h.inDrop and h.fn and not h.disabled then
                n = n + 1
                if not (within(h, SCREEN) and within(h, { x = tube.tx, y = tube.ty, w = tube.tw, h = tube.th })) then bad[#bad + 1] = place(h) end
            end
        end
        check(MM.ctx.open ~= nil and #bad == 0 and (n >= live or (MM.ctx.dropScrollMax or 0) > 0) and n > 0, P351 .. title .. ": its rows are on the screen",
            n .. " of " .. live .. " rows in sight" .. ((MM.ctx.dropScrollMax or 0) > 0 and ", it scrolls" or "") .. (#bad > 0 and ("; off it: " .. some(bad)) or ""))
    end))
end
local function works(ok, what, detail) check(ok, P351 .. what, (detail and (tostring(detail) .. ", ") or "") .. where()) end

-- ----------------------------------------------------------------------------
-- The desk is up
-- ----------------------------------------------------------------------------
local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
waitFor(deskUp, 30000, function() end)
after(1500, function() end)             -- (it may only have begun to wake: asked again after a moment)
waitFor(deskUp, 30000, function(met)
    S.errs = getLuaDebuggerErrorCount()
    if not (met and MM.root.loadWin and MM.root.newWin and MM.root.modsWin and MM.root.optsWin and MM.root.sandWin and MM.root.looksWin and MM.root.drop) then
        S.dead = true
        check(false, "set-up: the main menu's desk is up", "view " .. tostring(MM.view) .. ", waking " .. tostring(MM.waking))
        return
    end
    toMain()
    S.nag = not getCore():isModsPopupDone()
    if S.nag then getCore():setModsPopupDone(true) end
    S.size, S.padWas = ZeD.currentSize, MM.forceGamepad
    P.on()
    large()
    note("text size " .. tostring(ZeD.currentSize) .. " (it was " .. tostring(S.size) .. "), scale " .. tostring(ZeD.T.scale))
    if not SMALL then skip(P351 .. "the Load, Mods and Options windows, the Sandbox and Looks pages", "this run is " .. SIZE .. ": start it with -Width 1280 -Height 800") end
end)
after(400, function() end)

-- ----------------------------------------------------------------------------
-- Punch 351 point 6: Load, Mods, Options
-- ----------------------------------------------------------------------------
if SMALL then
    -- Load
    local R = sheet("Load")
    part()
    enter("load", "Load", function() MM.showView("load") end)
    after(300, C(function() need(#(win().saves or {}) > 0, "set-up: there are saves in the list", #(win().saves or {})) end))
    walk(R, one)
    shoot("1_load")
    click("Load: a save's row", function()
        local w = win()
        for _, h in ipairs(w._hits) do
            local key = string.match(tostring(h.id), "^load:save:(.+)$")
            if key and key ~= w.sel then X.key = key; return h end
        end
        return nil, "no second save in the list"
    end)
    after(60, C(function() works(win().sel == X.key, "Load: a click on a save picks it", "picked " .. tostring(win().sel)) end))
    click("Load: Delete", button("delete"))
    after(60, C(function()
        X.saves = #win().saves
        works(win().confirm == "delete", "Load: Delete asks first", "question " .. tostring(win().confirm))
        if win().confirm then G.band(R, "Delete's question"); note("Load, Delete's question as drawn: " .. G.words()) end
    end))
    shoot("2_load_delete")
    click("Load: Cancel under Delete's question", button("confirm:no"))
    after(60, C(function() works(win().confirm == false and #win().saves == X.saves, "Load: Cancel shuts the question, the save stays", #win().saves .. " saves") end))
    click("Load: More", button("more"))
    menuWhole("Load, More")
    click("Load: Rename in More", menuRow(function() return ZeD.tr("UI_ZeD_Saves_RenameFile") end))
    after(60, C(function()
        works(win().confirm == "rename" and win().renameEntry:isVisible(), "Load: More opens, its Rename asks for the name", "question " .. tostring(win().confirm))
        if win().confirm then G.band(R, "Rename") end
    end))
    click("Load: Cancel under Rename", button("confirm:no"))
    after(60, C(function() works(win().confirm == false, "Load: Cancel leaves Rename") end))
    tell(R)
    part()
    after(60, C(function()
        if not need(up("load"), "set-up: Load is still up", "view " .. tostring(MM.view)) then return end
        if win().confirm then win():setConfirm(false) end
        stand(win(), "play", function() X.played = (X.played or 0) + 1 end)
    end))
    click("Load: Play", button("play"), true)
    after(60, C(function() works(X.played == 1, "Load: Play is reached by a click (a stand-in, no game starts)", tostring(X.played or 0) .. " times") end))
    part()
    after(60, C(function() need(up("load"), "set-up: Load is still up", "view " .. tostring(MM.view)) end))
    click("Load: Back", button("back"))
    after(300, C(function() works(MM.view == "main", "Load: Back goes to the main window", "view " .. tostring(MM.view)) end))
    part()
    after(60, function() if not S.dead then toMain() end end)

    -- Mods: the list with its tabs, Profiles, Load order
    local function mods(page)
        enter("mods", "Mods", function() MM.openMods() end)
        after(200, C(function()
            local w = win()
            if w.confirm then w:setConfirm(false) end
            if w.page == "profiles" then w:leaveProfiles() elseif w.page ~= "list" then w:leaveOrder(false) end
            stand(w, "accept", function() X.accepted = (X.accepted or 0) + 1 end)
            if page then X.page = page end
        end))
        after(300, function() end)
    end
    local M = sheet("Mods, the list")
    part()
    mods()
    walk(M, function(w)
        local t = {}
        for _, k in ipairs(w._tabOrder or { "all" }) do t[#t + 1] = { "tab " .. k, function(o) if o.filter ~= k then o.filter = k end end } end
        return t
    end)
    walk(M, one, true)
    shoot("3_mods")
    click("Mods: the second tab", function()
        X.tab = (win()._tabOrder or {})[2]
        return find(win()._hits, "mods:tab:" .. tostring(X.tab))
    end)
    after(60, C(function() works(win().filter == X.tab, "Mods: a tab opens with a click", "on " .. tostring(win().filter)) end))
    click("Mods: the first tab", function() return find(win()._hits, "mods:tab:" .. tostring(win()._tabOrder[1])) end)
    after(60, C(function() works(win().filter == win()._tabOrder[1], "Mods: and the first again", "on " .. tostring(win().filter)) end))
    tell(M)
    part()
    mods()
    click(P351 .. "Mods: a click on a row", function()
        local w = win()
        for _, h in ipairs(w._hits) do
            local id = string.match(tostring(h.id), "^mods:row:(.+)$")
            if id and id ~= w.sel then X.key = id; return h end
        end
        return nil, "no second mod in the list"
    end, true)
    after(60, C(function() works(win().sel == X.key, "Mods: a click on a mod picks it", "picked " .. tostring(win().sel)) end))
    part()
    mods()
    click(P351 .. "Mods: New folder", button("fnew"), true)
    after(60, C(function()
        works(win().confirm == "fnew" and win().field:isVisible(), "Mods: New folder asks for its name", "question " .. tostring(win().confirm))
        if win().confirm then local N = sheet(""); G.band(N, "New folder"); check(#N.band == 0, P351 .. "Mods: New folder's name and answers are on the screen", some(N.band)) end
    end))
    click("Mods: Cancel under New folder", button("confirm:no"))
    after(60, C(function() works(win().confirm == false, "Mods: Cancel leaves New folder") end))
    local F = sheet("Mods, Profiles")
    part()
    mods()
    click(P351 .. "Mods: Profiles", button("profiles"), true)
    after(200, C(function() works(win().page == "profiles", "Mods: Profiles opens with a click", "page " .. tostring(win().page)); need(win().page == "profiles", "set-up: Profiles is up") end))
    walk(F, one)
    walk(F, one, true)
    shoot("4_mods_profiles")
    click("Profiles: New", button("new"))
    after(60, C(function()
        works(win().confirm == "save" and win().field:isVisible(), "Mods, Profiles: New asks for its name", "question " .. tostring(win().confirm))
        if win().confirm then G.band(F, "New profile") end
    end))
    click("Profiles: Cancel under New", button("confirm:no"))
    after(60, C(function() works(win().confirm == false, "Mods, Profiles: Cancel leaves New") end))
    click("Profiles: More", button("more"))
    menuWhole("Mods, Profiles, More")
    escape()
    click("Profiles: Back", button("back"))
    after(200, C(function() works(win().page == "list", "Mods, Profiles: Back goes to the list", "page " .. tostring(win().page)) end))
    tell(F)
    local O = sheet("Mods, Load order")
    part()
    mods()
    click(P351 .. "Mods: Load order", button("order"), true)
    after(300, C(function() works(win().page == "order", "Mods: Load order opens with a click", "page " .. tostring(win().page)); need(win().page == "order", "set-up: Load order is up") end))
    walk(O, one)
    shoot("5_mods_order")
    click("Load order: Back", button("back"))
    after(200, C(function() works(win().page == "list", "Mods, Load order: Back goes to the list", "page " .. tostring(win().page) .. ", question " .. tostring(win().confirm)) end))
    tell(O)
    part()
    mods()
    click("Mods: Accept", button("accept"))
    after(60, C(function() works(X.accepted == 1, "Mods: Accept is reached by a click (a stand-in, nothing is loaded again)", tostring(X.accepted or 0) .. " times") end))
    click("Mods: Back", button("back"))
    after(60, C(function() works(X.accepted == 2, "Mods: Back is reached by a click (with nothing changed it goes out through Accept: the same stand-in)", tostring(X.accepted or 0) .. " times") end))
    part()
    after(60, function() if not S.dead then toMain() end end)

    -- Options. The setting that is ticked: one the game only reads in play, and Discard changes takes it back.
    local QUIET = { "showItemModInfo", "showCraftingXP", "timedActionGameSpeedReset", "dropItemsOnSquareCenter", "autoDrink" }
    local Q = sheet("Options")
    -- a row by what it is: the row, its page and its place on the page
    local function rowWhere(is)
        local w = win()
        for i, p in ipairs(w:pages()) do
            if not p.heading then for j, r in ipairs(w:rowsFor(p)) do if not r.moot and is(r) then return r, i, j end end end
        end
        return nil
    end
    local function quiet()
        for _, name in ipairs(QUIET) do
            local r, i, j = rowWhere(function(o) return o.kind == "tick" and o.opt ~= nil and o.opt.name == name end)
            if r then return r, i, j, name end
        end
        return nil
    end
    -- the row's page shown and the row brought to the middle of the list
    local function bring(get, what)
        after(60, C(function()
            large()
            local r, i, j, name = get()
            if not need(r ~= nil, "set-up: " .. what) then return end
            X.r, X.j, X.name = r, j, name
            win().pageIdx, win().scroll = i, 0
        end))
        after(200, C(function()
            local w = win()
            for _, s in ipairs(w._specs) do if s.rowRef == X.r then w.scroll = math.max(0, math.floor(s.ry - w._list.h / 2)) end end
        end))
        after(200, function() end)
    end
    local function pages(w)
        local t = {}
        for i, p in ipairs(w:pages()) do if not p.heading then t[#t + 1] = { tostring(p.title), function(o) o.pageIdx = i end } end end
        return t
    end
    local function options() enter("options", "Options", function() MM.openOptions() end) end
    local function ticked() return X.r.control.selected[1] == true end
    local function tick(what)
        bring(quiet, "a setting to tick that does nothing at the menu")
        after(60, C(function() X.was = ticked() end))
        click(what, function() return find(win()._hits, "options:r" .. X.j .. ":t1") end)
        after(200, C(function()
            local d, a = find(win()._specs, "discard"), find(win()._specs, "apply")
            works(ticked() ~= X.was and d ~= nil and a ~= nil and not d.disabled and not a.disabled, "Options: a click on a tick box takes, Discard changes and Apply wake", X.name .. " " .. tostring(X.was) .. " to " .. tostring(ticked()))
        end))
    end
    part()
    options()
    walk(Q, pages)
    click("Options: the second page", function()
        for i, p in ipairs(win():pages()) do if i > 1 and not p.heading then X.i = i; return find(win()._hits, "options:page:" .. i) end end
        return nil
    end)
    after(60, C(function() works(win().pageIdx == X.i, "Options: a page opens with a click", "page " .. tostring(win().pageIdx)) end))
    shoot("6_options")
    bring(function() return rowWhere(function(r) return r.kind == "combo" and not r.zedStyle and not (r.control and r.control.disabled) end) end, "a row with a list box")
    click("Options: a list box", function() return find(win()._hits, "options:r" .. X.j .. ":box") end)
    after(60, C(function() works(MM.ctx.open == "combo", "Options: a list box opens with a click", "menu " .. tostring(MM.ctx.open)) end))
    menuWhole("Options, a list box")
    escape()
    after(60, C(function() check(MM.ctx.open == nil and MM.view == "options", P351 .. "Options: Escape shuts the list box, nothing is changed", "menu " .. tostring(MM.ctx.open) .. ", changed " .. tostring(win():anyChanged())) end))
    part()
    options()
    tick("Options: a tick box")
    after(60, C(function() stand(win(), "apply", function() X.applied = (X.applied or 0) + 1 end) end))
    click("Options: Apply", button("apply"))
    after(60, C(function() works(X.applied == 1, "Options: Apply is reached by a click (a stand-in, nothing is saved)", tostring(X.applied or 0) .. " times"); putBack() end))
    click("Options: Discard changes", button("discard"))
    after(100, C(function()
        works(win().confirm == "discard", "Options: Discard changes asks", "question " .. tostring(win().confirm))
        if win().confirm then G.band(Q, "Discard's question") end
    end))
    click("Options: Keep editing", button("confirm:no"))
    after(100, C(function() works(win().confirm == false and ticked() ~= X.was, "Options: Keep editing keeps the change") end))
    click("Options: Discard changes again", button("discard"))
    click("Options: Discard changes in its question", button("confirm:yes"))
    after(300, C(function()
        local r = quiet()
        works(MM.view == "options" and win().confirm == false and not win():anyChanged() and r ~= nil and (r.control.selected[1] == true) == X.was,
            "Options: Discard changes takes the change back, the window stays", X.name .. " " .. tostring(r and r.control.selected[1]))
    end))
    part()
    options()
    tick("Options: the tick box again")
    click("Options: Back with a change", button("back"))
    after(100, C(function()
        works(win().confirm == "back" and find(win()._specs, "confirm:apply") ~= nil, "Options: Back with a change asks, with three answers", "question " .. tostring(win().confirm))
        if win().confirm then G.band(Q, "Back's question"); note("Options, Back's question as drawn: " .. G.words()) end
    end))
    shoot("7_options_back")
    click("Options: Discard changes under Back's question", button("confirm:yes"))
    after(300, C(function() works(MM.view == "main" and ticked() == X.was, "Options: Discard changes under Back's question leaves, the setting as it was", "view " .. tostring(MM.view) .. ", " .. X.name .. " " .. tostring(ticked())) end))
    part()
    tell(Q)
    after(60, function()
        if S.dead then return end
        local w = MM.root.optsWin
        if MM.view == "options" and w:anyChanged() then w:discard() end
        toMain()
    end)
end

-- ----------------------------------------------------------------------------
-- The way through New game: playstyle Sandbox, place, Sandbox options, traits, Looks
-- ----------------------------------------------------------------------------
local STEPS = { newgame = true, spawn = true, world = true, sandbox = true, traits = true, looks = true }
-- one step on (or back) each time a page has settled; asked again after four seconds, in case it was not taken
local function stepper(step)
    local at, t0, t1
    return function()
        local now = getTimestampMs()
        if MM.view ~= at then at, t0, t1 = MM.view, now, nil end
        if MM._dip or now - t0 < 500 or (t1 and now - t1 < 4000) then return end
        t1 = now
        local w = win()
        if w and w.confirm and w.setConfirm then w:setConfirm(false) end
        step(at, w)
    end
end
local function goTo(view, title)
    local go = stepper(function(at, w)
        if at == "newgame" then
            for k, d in ipairs(w:items()) do if d.mode == "Sandbox" then w.sel = k end end
            w:next()
        elseif STEPS[at] and w.next then w:next()
        else MM.showView("newgame") end
    end)
    after(200, C(large))
    waitFor(over(function() if up(view) then return true end; go(); return false end), 45000, C(function(met) need(met, "set-up: New game comes to " .. title, "view " .. tostring(MM.view)) end))
    after(700, C(function() need(up(view), "set-up: " .. title .. " stays up", "view " .. tostring(MM.view)) end))
end
local function goHome()
    local go = stepper(function(at, w)
        if STEPS[at] and w and w.back then w:back() else toMain() end
    end)
    waitFor(function() if S.dead or MM.view == "main" then return true end; go(); return false end, 40000, function() end)
end

local function sand() return MainScreen.instance.sandOptions end
local function looks() return MainScreen.instance.charCreationMain end
local function mark(it) return (tostring(it):gsub("%s+" .. string.char(171) .. "$", "")) end      -- (the mark of the one in use, off a menu row's words)

-- what the two saves differ in: the files, the page's list, what is in the file, the button that opens the menu
local D2 = { pt = P352B .. "Sandbox options", view = "sandbox", menu = "presets", name = "QAfm My Rules", other = "qafm my rules" }
local D1 = { pt = P352A .. "Looks", view = "looks", menu = "outfits", name = "QAfm Range day" }
function D2.save() return ZeD.tr("UI_ZeD_Sandbox_SavePreset") end
function D2.del() return ZeD.tr("UI_ZeD_Sandbox_DeletePreset", D2.name) end
function D2.ask() return ZeD.tr("UI_ZeD_Sandbox_AskReplace", D2.name) end
function D1.save() return ZeD.tr("UI_ZeD_Looks_SaveOutfit") end
function D1.del() return ZeD.tr("UI_ZeD_Looks_DeleteOutfit", D1.name) end
function D1.ask() return ZeD.tr("UI_ZeD_Looks_AskReplaceOutfit", D1.name) end
-- all of them, and those that carry the name (whatever the capitals)
function D2.files()
    local all, own, l = {}, {}, getSandboxPresets()
    for i = 1, (l and l:size() or 0) do
        local n = tostring(l:get(i - 1))
        all[#all + 1] = n
        if string.lower(n) == string.lower(D2.name) then own[#own + 1] = n end
    end
    return own, all
end
function D1.files()
    local all, own = {}, {}
    for n, _ in pairs(CharacterCreationMain.readSavedOutfitFile()) do
        all[#all + 1] = tostring(n)
        if string.lower(tostring(n)) == string.lower(D1.name) then own[#own + 1] = tostring(n) end
    end
    return own, all
end
function D2.listed()
    local n, s = 0, sand()
    for _, p in ipairs(s.presets or {}) do if p.userDefined and string.lower(tostring(p.name)) == string.lower(D2.name) then n = n + 1 end end
    local p = s.presets[s.presetList.selected]
    return n, p and p.userDefined and tostring(p.name) or nil
end
function D1.listed()
    local n, l = 0, looks().savedBuilds
    for _, o in ipairs(l.options) do if string.lower(tostring(o)) == string.lower(D1.name) then n = n + 1 end end
    return n, l.options[l.selected] and tostring(l.options[l.selected]) or nil
end
-- what is in the file, read anew
function D2.inside()
    local own = D2.files()
    if #own == 0 then return nil end
    local o = ZeD.Compat.newSandboxOptions()
    if not (o and o:loadPresetFile(own[1])) then return "not to be read" end
    return D2.opt .. " " .. tostring(o:getOptionByName(D2.opt):getValueAsString())
end
function D1.inside() return CharacterCreationMain.readSavedOutfitFile()[D1.name] end
-- another state on the page, so that a write shows
function D2.change()
    after(60, C(function()
        local c = sand().controls[D2.opt]
        c.selected = c.selected % #c.options + 1
        if c.onChange then c.onChange(c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
        win():refreshDiff(true)
        local o = ZeD.Compat.newSandboxOptions()
        sand():settingsFromUI(o)
        D2.want = D2.opt .. " " .. tostring(o:getOptionByName(D2.opt):getValueAsString())
    end))
end
function D1.change()
    after(60, C(function() MM.forceGamepad = S.padWas end))
    click("Looks: Random", button("random"))
end

local function short(s) s = tostring(s); return #s > 60 and (string.sub(s, 1, 60) .. "...") or s end
local function state(D)
    local own, all = D.files()
    local n, picked = D.listed()
    return "band " .. tostring(win().confirm) .. ", in the file: " .. (#own > 0 and table.concat(own, " and ") or "none of the name") .. " (" .. #all .. " in all), in the list " .. n .. ", picked " .. tostring(picked)
end
-- the page is there without a question, on the mouse
local function ready(D)
    after(60, C(function()
        if not need(up(D.view), "set-up: the page is still up", "view " .. tostring(MM.view)) then return end
        if win().confirm then win():setConfirm(false) end
    end))
end
-- the menu's row Save, then the band with its field
local function saveRow(D)
    click(D.pt .. ", its menu", button(D.menu))
    after(60, C(function() X.menu = MM.ctx.open end))
    click(D.pt .. ", Save in its menu", menuRow(D.save))
    after(60, C(function() need(win().confirm == "save" and win().field:isVisible(), D.pt .. ": the menu's Save asks for a name", "menu " .. tostring(X.menu) .. ", band " .. tostring(win().confirm)) end))
end
local function name(D, which) after(100, C(function() win().field:setText(which) end)); after(200, function() end) end
-- Return in the field, as the game's own text box tells it
local function enterKey() after(150, C(function() win().field.onCommandEntered(win().field) end)); after(350, function() end) end
-- the question stands: its words, its answers, and nothing written yet
local function asks(D, how)
    after(250, C(function()
        local w = win()
        if not need(w.confirm == "replace", D.pt .. ", " .. how .. ": a name used already asks first", state(D)) then return end
        local no, yes, words = find(w._specs, "confirm:no"), find(w._specs, "confirm:yes"), G.words()
        check(w._bandAsk == D.ask() and string.find(words, D.name, 1, true) ~= nil and no ~= nil and yes ~= nil and yes.text == ZeD.tr("UI_ZeD_Traits_Replace") and no.text == getText("UI_btn_cancel"),
            D.pt .. ", " .. how .. ": the question names it, with Cancel and Replace", "as drawn: " .. words .. " [" .. tostring(no and no.text) .. "] [" .. tostring(yes and yes.text) .. "]")
        check(D.inside() == D.v, D.pt .. ", " .. how .. ": nothing is written while the question stands", short(D.inside()))
    end))
end
-- back at the name as it was typed, nothing written
local function backAt(D, how, typed)
    after(300, C(function()
        local w = win()
        local text = w.field:isVisible() and w.field:getText() or nil
        check(w.confirm == "save" and text == typed, D.pt .. ", " .. how .. " goes back to the name as it was typed", "band " .. tostring(w.confirm) .. ", the field says " .. tostring(text))
        check(D.inside() == D.v and #(D.files()) == 1, D.pt .. ", " .. how .. " writes nothing", short(D.inside()))
        -- (on from here also when it did not: the name asked for again by the window's own call)
        if w.confirm ~= "save" then w:setConfirm("save"); note("the band was opened again by the script, to go on") end
        w.field:setText(typed)
    end))
    after(200, function() end)
end
local function replaced(D, how)
    after(500, C(function()
        local own, all = D.files()
        local n, picked = D.listed()
        local now = D.inside()
        check(win().confirm == false and now ~= nil and now ~= D.v and (D.want == nil or now == D.want), D.pt .. ", " .. how .. ": Replace writes over it", short(D.v) .. " before, " .. short(now) .. " now")
        check(#own == 1 and own[1] == D.name and n == 1 and picked == D.name, D.pt .. ", " .. how .. ": there is still one, under its first spelling", state(D))
        if D == D2 then note("the folder Sandbox Presets as the game lists it now: " .. (#all > 0 and table.concat(all, ", ") or "empty")) end
        D.v = now
    end))
end

local function rounds(D, pic)
    -- a first save asks nothing
    part()
    ready(D)
    after(60, C(function() need(#(D.files()) == 0, "set-up: no " .. D.name .. " there yet", state(D)) end))
    D.change()
    saveRow(D)
    name(D, D.name)
    click(D.pt .. ", Save", button("confirm:yes"))
    after(500, C(function()
        D.v = D.inside()
        local n, picked = D.listed()
        need(check(win().confirm == false and #(D.files()) == 1 and n == 1 and picked == D.name and D.v ~= nil and (D.want == nil or D.v == D.want),
            D.pt .. ": a new name is saved with no question", state(D) .. ", " .. short(D.v)), "set-up: something to write over")
        D.saved = not X.over
    end))
    -- the mouse and Escape, the same name
    local function round(how, typed, first)
        part()
        ready(D)
        after(30, C(function() need(D.saved, "set-up: " .. how .. " needs the first save") end))
        D.change()
        saveRow(D)
        name(D, typed)
        if first then click(D.pt .. ", Save", button("confirm:yes")) else enterKey() end
        asks(D, how)
        if first then
            after(60, C(function()
                check(win().focusId == "confirm:no", D.pt .. ", " .. how .. ": the hand is on Cancel", "on " .. tostring(win().focusId))
                if SMALL then local N = sheet(""); G.band(N, "Replace"); check(#N.band == 0, P351 .. D.view .. ": the question's answers are on the screen and whole", some(N.band)) end
            end))
            shoot(pic .. "_replace")
            escape()
            backAt(D, how .. ", Escape", typed)
            enterKey()
            after(150, C(function() need(win().confirm == "replace", "set-up: the question again", "band " .. tostring(win().confirm)) end))
        end
        click(D.pt .. ", Cancel", button("confirm:no"))
        backAt(D, how .. ", Cancel", typed)
        enterKey()
        after(150, C(function() need(win().confirm == "replace", "set-up: the question again", "band " .. tostring(win().confirm)) end))
        click(D.pt .. ", Replace", button("confirm:yes"))
        replaced(D, how)
    end
    round("the same name", D.name, true)
    if D.other then round("other capitals", D.other, false) end
    -- the controller
    part()
    ready(D)
    after(30, C(function() need(D.saved, "set-up: the controller's round needs the first save") end))
    D.change()
    after(200, C(function() MM.forceGamepad = true end))
    pad("YButton")
    after(100, C(function() need(MM.ctx.open == D.menu, D.pt .. ", controller: Y opens the menu", "menu " .. tostring(MM.ctx.open)) end))
    local t0
    waitFor(over(function()
        local now = getTimestampMs()
        if t0 and now - t0 < 170 then return false end
        t0 = now
        local it = MM.dropLive()[MM.ctx.dropFocus or 1]
        if it and it.text == D.save() then return true end
        MainScreen.instance:onJoypadDirDown(nil)
        return false
    end), 8000, C(function(met) need(met, D.pt .. ", controller: the D-pad comes to Save in the menu", "menu " .. tostring(MM.ctx.open)) end))
    pad("AButton")
    after(100, C(function() need(win().confirm == "save", D.pt .. ", controller: A on Save asks for a name", "band " .. tostring(win().confirm)) end))
    name(D, D.name)
    pad("AButton")
    asks(D, "controller")
    after(60, C(function() check(win().focusId == "confirm:no", D.pt .. ", controller: the hand is on Cancel", "on " .. tostring(win().focusId)) end))
    shoot((pic:gsub("^%d+", function(n) return tostring(tonumber(n) + 1) end)) .. "_replace_pad")
    pad("AButton")
    backAt(D, "controller, A on Cancel", D.name)
    after(60, C(function() win().focusId = "confirm:yes" end))     -- (the hand on Save, where the band puts it)
    pad("AButton")
    after(150, C(function() need(win().confirm == "replace", "set-up: the question again", "band " .. tostring(win().confirm)) end))
    pad("BButton")
    backAt(D, "controller, B", D.name)
    after(60, C(function() win().focusId = "confirm:yes" end))
    pad("AButton")
    after(150, C(function() need(win().confirm == "replace", "set-up: the question again", "band " .. tostring(win().confirm)) end))
    after(200, C(function() MainScreen.instance:onJoypadDirRight(nil) end))
    after(200, C(function() need(win().focusId == "confirm:yes", D.pt .. ", controller: right goes from Cancel to Replace", "on " .. tostring(win().focusId)) end))
    pad("AButton")
    replaced(D, "controller")
    -- the menu lists it once; ZeD's own Delete takes it away
    part()
    ready(D)
    after(30, C(function()
        if #(D.files()) == 0 then X.over = true; return end      -- (nothing was saved: said above)
        local n, picked = D.listed()
        need(picked == D.name, "set-up: the saved one is the picked one", state(D))
    end))
    click(D.pt .. ", its menu", button(D.menu))
    after(100, C(function()
        local n = 0
        for _, it in ipairs(MM.openItems() or {}) do if type(it) == "table" and it.text and string.lower(mark(it.text)) == string.lower(D.name) then n = n + 1 end end
        check(n == 1, D.pt .. ": the menu lists it once", n .. " rows")
    end))
    if SMALL then menuWhole(D.pt == D1.pt and "Looks, Outfits" or "Sandbox, Presets") end
    click(D.pt .. ", Delete in its menu", menuRow(D.del))
    after(100, C(function() need(win().confirm == "delete", "set-up: Delete asks", "band " .. tostring(win().confirm)) end))
    click(D.pt .. ", Delete", button("confirm:yes"))
    after(400, C(function() check(#(D.files()) == 0 and (D.listed()) == 0, "put back: " .. D.name .. " is deleted by ZeD's own Delete", state(D)) end))
end

-- ----------------------------------------------------------------------------
-- Sandbox options
-- ----------------------------------------------------------------------------
part()
goTo("sandbox", "Sandbox options")
after(100, C(function()
    local s = sand()
    S.sb = { sel = s.presetList.selected, options = ZeD.Compat.newSandboxOptions(), page = win().pageIdx }
    s:settingsFromUI(S.sb.options)
    -- the setting that tells one save from the next: the day's length, or the first list box with three choices
    local best
    for _, p in ipairs(win():pages()) do
        for _, r in ipairs(win():rowsFor(p)) do
            if r.kind == "combo" and r.name and not win():rowDisabled(r) and #(r.control.options or {}) >= 3 and (not best or r.name == "DayLength") then best = r.name end
        end
    end
    D2.opt = best
    need(best ~= nil, "set-up: a sandbox setting with three choices")
end))
if SMALL then
    local R = sheet("Sandbox options")
    walk(R, function(w)
        local t = {}
        for i, p in ipairs(w:pages()) do t[#t + 1] = { tostring(p.title), function(o) o.pageIdx = i end } end
        return t
    end)
    shoot("8_sandbox")
    tell(R)
    part()
    ready(D2)
    click("Sandbox: the second page", function() return find(win()._hits, "sandbox:page:2") end)
    after(60, C(function() works(win().pageIdx == 2, "Sandbox: a page opens with a click", "page " .. tostring(win().pageIdx)) end))
    local function bring(kind)
        after(60, C(function()
            local w = win()
            for i, p in ipairs(w:pages()) do
                for j, r in ipairs(w:rowsFor(p)) do
                    if r.kind == kind and not w:rowDisabled(r) and (kind ~= "combo" or #(r.control.options or {}) >= 2) then X.r, X.j, w.pageIdx, w.scroll = r, j, i, 0; return end
                end
            end
            need(false, "set-up: a sandbox row of the kind " .. kind)
        end))
        after(200, C(function()
            local w = win()
            for _, s in ipairs(w._specs) do if s.rowRef == X.r then w.scroll = math.max(0, math.floor(s.ry - w._list.h / 2)) end end
        end))
        after(200, function() end)
    end
    bring("combo")
    click("Sandbox: a list box", function() return find(win()._hits, "sandbox:r" .. X.j .. ":box") end)
    after(60, C(function() works(MM.ctx.open == "combo", "Sandbox: a list box opens with a click", "menu " .. tostring(MM.ctx.open)) end))
    menuWhole("Sandbox, a list box")
    click("Sandbox: another choice in it", function()
        X.i = X.r.control.selected == 1 and 2 or 1
        return find(MM.root.drop._hits, "drop:combo:" .. X.i)
    end)
    after(60, C(function() works(X.r.control.selected == X.i, "Sandbox: a choice is taken with a click", "choice " .. tostring(X.r.control.selected)) end))
    part()
    ready(D2)
    bring("entry")
    click("Sandbox: a number", function() return find(win()._hits, "sandbox:r" .. X.j .. ":num") end)
    after(60, C(function() works(win()._cellRow == X.r and win().cell:isVisible(), "Sandbox: a number opens in its row with a click") end))
    escape()
    after(60, C(function() check(win()._cellRow == nil and MM.view == "sandbox", P351 .. "Sandbox: Escape shuts the number", "view " .. tostring(MM.view)) end))
end
rounds(D2, "9_sandbox")
local function sandBack()
    if not S.sb then return end
    local s = sand()
    s.presetList.selected = math.min(S.sb.sel, #s.presets)
    s:onPresetChange()
    if S.sb.options then s:settingsToUI(S.sb.options) end
    local w = MM.root.sandWin
    w.pageIdx, w.scroll = S.sb.page, 0
    w:refreshDiff(true)
    S.sb = nil
end
part()
after(100, function() if not S.dead then sandBack() end end)
if SMALL then
    ready(D2)
    click("Sandbox: Next", button("next"))
    waitFor(over(function() return up("traits") end), 12000, C(function(met) works(met, "Sandbox: Next goes on to the traits", "view " .. tostring(MM.view)) end))
end

-- ----------------------------------------------------------------------------
-- Looks
-- ----------------------------------------------------------------------------
part()
goTo("looks", "Looks")
if SMALL then
    local R = sheet("Looks")
    walk(R, one)
    shoot("11_looks")
    tell(R)
    part()
    ready(D1)
    click("Looks: a list box", function()
        for _, h in ipairs(win()._hits) do if string.find(tostring(h.id), "^looks:r%d+:box$") and not h.disabled then return h end end
        return nil
    end)
    after(60, C(function() works(MM.ctx.open == "combo", "Looks: a list box opens with a click", "menu " .. tostring(MM.ctx.open)) end))
    menuWhole("Looks, a list box")
    escape()
    click("Looks: the pose", button("pose"))
    after(60, C(function() works(MM.ctx.open == "pose", "Looks: the pose opens with a click", "menu " .. tostring(MM.ctx.open)) end))
    menuWhole("Looks, the pose")
    escape()
    for _, t in ipairs({ { "turnL", "turn left" }, { "turnR", "turn right" } }) do
        after(60, C(function() local m = win()._model; X.dir = m and tostring(m:getDirection()) end))
        click("Looks: " .. t[2], button(t[1]))
        after(60, C(function() local m = win()._model; works(m ~= nil and tostring(m:getDirection()) ~= X.dir, "Looks: " .. t[2] .. " turns the figure", tostring(X.dir) .. " to " .. tostring(m and m:getDirection())) end))
    end
    after(60, C(function() stand(win(), "play", function() X.played = (X.played or 0) + 1 end) end))
    click("Looks: Play", button("play"))
    after(60, C(function() works(X.played == 1, "Looks: Play is reached by a click (a stand-in, no game starts)", tostring(X.played or 0) .. " times") end))
end
rounds(D1, "12_looks")
if SMALL then
    part()
    ready(D1)
    click("Looks: Back", button("back"))
    waitFor(over(function() return up("traits") end), 12000, C(function(met) works(met, "Looks: Back goes to the traits", "view " .. tostring(MM.view)) end))
    after(300, C(function() win():back() end))
    waitFor(over(function() return up("sandbox") end), 12000, C(function(met) need(met, "set-up: back at Sandbox options", "view " .. tostring(MM.view)) end))
    after(500, C(function() X.from = MM.view end))
    click("Sandbox: Back", button("back"))
    waitFor(over(function() return MM.view ~= "sandbox" end), 12000, C(function(met) works(met, "Sandbox: Back leaves the page", "view " .. tostring(MM.view)) end))
end
part()
goHome()

-- ----------------------------------------------------------------------------
-- Everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(100, function()
    P.down = false
    X = {}
    if S.dead then return end
    putBack()
    MM.forceGamepad, MM.ctx.open = S.padWas, nil
    local w = win()
    if w and w.confirm and w.setConfirm then w:setConfirm(false) end
    if MM.view == "options" and w:anyChanged() then w:discard() end
    -- what is left of the preset and the outfit, by the game's own calls
    for _, n in ipairs((D2.files())) do deleteSandboxPreset(n); S.left = (S.left and (S.left .. ", ") or "") .. n; if sand() then sand():loadPresets() end end
    local own = D1.files()
    if #own > 0 then
        local b = CharacterCreationMain.readSavedOutfitFile()
        for _, n in ipairs(own) do b[n] = nil; S.left = (S.left and (S.left .. ", ") or "") .. n end
        CharacterCreationMain.writeSaveFile(b)
        if looks() then
            local names = {}
            for k, _ in pairs(b) do names[#names + 1] = k end
            table.sort(names)
            looks().savedBuilds.options, looks().savedBuilds.selected = names, 0
        end
    end
    if S.left then note("deleted by the game's own calls, as ZeD's Delete did not come to it: " .. S.left) end
    sandBack()
end)
goHome()
after(500, function()
    if S.dead then return end
    P.off()
    if S.size and ZeD.currentSize ~= S.size then ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, S.size) end
    local z = MM._life and MM._life.zap
    if z then z.nextAt = 0 end
    if S.nag then getCore():setModsPopupDone(false) end
end)
waitFor(function() return S.dead or deskUp() end, 5000, function() end)
after(500, function()
    if not S.dead then
        check(MM.view == "main" and deskUp() and #(D2.files()) == 0 and #(D1.files()) == 0 and ZeD.currentSize == S.size and P.was == nil,
            "put back: the main window, the text size, the mouse, no preset and no outfit of the script's", "view " .. tostring(MM.view) .. ", text " .. tostring(ZeD.currentSize) .. ", presets left " .. #(D2.files()) .. ", outfits left " .. #(D1.files()))
        note("to look at it in the test's own game folder: the folder Sandbox Presets holds no file whose name starts with QAfm")
        note(S.pics .. " pictures of " .. (SMALL and 13 or 4) .. ", " .. SIZE .. ", " .. S.skip .. " skipped")
    end
    if S.errs then note("Lua errors while it ran: " .. (getLuaDebuggerErrorCount() - S.errs) .. " lines in the game's list") end
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s")
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", "view " .. tostring(MM.view))
        S.si, S.t0 = S.tail, nil
        return
    end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages, " .. SIZE .. ")")
