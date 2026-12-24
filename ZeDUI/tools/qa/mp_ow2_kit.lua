-- ZeDUI/tools/qa/mp_ow2_kit.lua  (Dec 23 2026, QA; tag ow2k): what the mp_ow2 scripts share. It checks nothing itself ("setup" in a
-- list). On each game of a run after rt_kit.lua, and both again after "A rejoin" or "B join". It only defines the global OW2.
-- The server needs mp_ow2_server.lua beside it: mp_run.ps1 -ServerLua "<this folder>\mp_ow2_server.lua".
--
-- A script:
--   local M = OW2.make("mp_ow2_x")          M.Q is rt_kit's queue
--   M.part("name", function() ... end)      one part: everything the part before it staged is put back first, and a part that
--                                           stops (M.need) does not stop the next one
--   M.step(n, fn), M.waitFor(n, max, cond, fn(ok))    as rt_kit's, left out once the part has stopped
--   M.need(ok, what, detail)                nothing while ok; else a FAIL, and the rest of the part is left out
--   M.later(name, fn), M.back(name)         a put-back: at the part's end at the latest, or now
--   M.move(what, at), M.click(what, at, o)  the pointer to a place, a press there. at() gives x, y on the screen and the element
--                                           that takes the press. With key_post.ps1 running on this game's folder the mouse is a
--                                           real one, posted to the window; with none, the element's own mouse handlers are
--                                           called, and M.hand says which it was (it goes into the checks' details)
--   M.stop(what, tab, id, o)                a click on a stop of the open card, by its id: tab "server" (Character window) or
--                                           "admin" (World window); a stop under the fold is scrolled into sight first
--   M.type(words)                           the words typed, letter after letter, into the field that has the cursor
--   M.server(what, args, good, fn)          QA's helper on the server asked until good(answer), then fn(answer or nil)
--   M.want(user, type)                      a thing asked of the server until it is in the inventory (this player's own)
--   M.ground(bob)                           open ground at noon, this player in God Mode; bob: he stands beside him too
--   M.shot(name)                            zqa_ow2_<name>.png after 30 drawn frames; the script then waits past the game's stop
--   M.finish()                              the put-backs, the verdict, DONE
if not RT then error("mp_ow2_kit: rt_kit.lua first") end
if not isClient() then error("mp_ow2_kit: this one is for the test server") end
if OW2 and OW2.off then OW2.off() end
local K = { ans = {}, heard = {}, poster = nil }
OW2 = K
RT.p = getPlayer()
RT.pn = RT.p:getPlayerNum()
K.me = RT.p:getUsername()
K.BOB = "bob"               -- the second player's account: mp_client2.ps1
local function now() return getTimestampMs() end
K.now = now
function K.bob() return getPlayerFromUsername(K.BOB) end

-- ===================================================================== the server's helper and the other game's words
function K.onAnswer(module, command, args)
    if module ~= "ZeDQA" then return end
    K.ans[command] = args or {}
    if command == "ow2tell" and args and args.word then
        K.heard[args.word] = { a = args.a, b = args.b, from = args.from, at = now() }
    end
end
Events.OnServerCommand.Add(K.onAnswer)
function K.off() Events.OnServerCommand.Remove(K.onAnswer) end
-- said to both games (a and b: a word or a number each)
function K.tell(word, a, b) sendClientCommand(getPlayer(), "ZeDQA", "ow2tell", { word = word, a = a, b = b }) end

-- ===================================================================== readers
function K.down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = now() + 600000
end
function K.itemOf(ft, p)
    local items = (p or getPlayer()):getInventory():getItems()
    for i = 0, items:size() - 1 do
        if items:get(i):getFullType() == ft then return items:get(i) end
    end
    return nil
end
function K.byId(id) return id and getPlayer():getInventory():getItemWithIDRecursiv(id) or nil end
-- the question on the screen that another player's request opened: "medic" or "trade"
function K.request(kind)
    return RT.find(function(t)
        return t.Type == "ZeD_Prompt" and t.requester ~= nil and t.yes ~= nil and not t._dead and (t.target ~= nil) == (kind == "medic")
    end)
end
-- the right-click menu that is up, or nil
function K.menu()
    local v = getPlayerContextMenu(RT.pn)
    local m = v and v._zedMenu
    if m and m._ctx and m._ctx.open then return m end
    return nil
end
function K.menuShut()
    local m = K.menu()
    if m then m:close() end
end
-- the rows of a list-look menu's level li: { def, x, y (its middle on the screen), ri }
function K.rows(m, li)
    local out = {}
    local lv = m and m._levels and m._levels[li or 1]
    if not lv then return out end
    for ri, r in ipairs(lv.rows or {}) do
        if r.def and not r.def.heading then
            local z = nil
            for _, h in ipairs(m._hitZones or {}) do if h.id == "row:" .. (li or 1) .. ":" .. ri then z = h end end
            out[#out + 1] = { def = r.def, ri = ri, x = z and (z.x + z.w / 2), y = z and (z.y + z.h / 2) }
        end
    end
    return out
end
-- the row whose name begins with these words
function K.row(m, words, li)
    for _, r in ipairs(K.rows(m, li)) do
        if string.find(tostring(r.def.name), words, 1, true) == 1 then return r end
    end
    return nil
end
function K.tabOf(tab)
    if tab == "admin" then return RT.ww(), ZeD.AdminTab, "_adminTab" end
    return RT.cw(), ZeD.ServerTab, "_serverTab"
end
function K.card(tab)
    local win, _, f = K.tabOf(tab)
    local st = win and win[f]
    return st and st.card and st.card.kind or nil
end
function K.qa(tab)
    local win, _, f = K.tabOf(tab)
    local st = win and win[f]
    return st and ZeD.TicketCards.qaState(st) or nil
end
function K.stopOf(tab, id)
    local win, B = K.tabOf(tab)
    if not win then return nil end
    for _, e in ipairs(B.buildFocusables(win) or {}) do if e.id == id then return e, win end end
    return nil
end
function K.stopIds(tab)
    local win, B = K.tabOf(tab)
    local out = {}
    for _, e in ipairs(win and B.buildFocusables(win) or {}) do out[#out + 1] = tostring(e.id) end
    return table.concat(out, " ")
end

-- ===================================================================== one script
function K.make(tag, maxMs)
    local Q = RT.make(tag)
    Q.maySkip = {}
    Q.maxMs = maxMs or 480000
    local M = { Q = Q, P = { ok = true }, undo = {}, dead = nil, hand = "no press yet" }
    do   -- (both windows held down: they roll up when the pointer is elsewhere, and bob's are not pinned)
        local step, waitFor = Q.step, Q.waitFor
        local function down() K.down(RT.cw()); K.down(RT.ww()) end
        function Q.step(n, fn) step(n, function(ok) down(); return fn(ok) end) end
        function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() down(); return cond() end, fn) end
    end

    function M.later(name, fn) M.undo[#M.undo + 1] = { name = name, fn = fn } end
    function M.back(name)
        for i = #M.undo, 1, -1 do
            local u = M.undo[i]
            if u.name == name then
                table.remove(M.undo, i)
                local ok, err = pcall(u.fn)
                if not ok then Q.check(false, "put back: " .. name, err) end
                return
            end
        end
    end
    function M.backAll() while #M.undo > 0 do M.back(M.undo[#M.undo].name) end end
    -- (a step that throws leaves the rest of its part out)
    local function run(fn, arg)
        local P = M.P
        P.ok, P.off = false, false
        fn(arg)
        P.ok = not P.off
    end
    function M.part(name, fn)
        Q.step(2, function()
            M.backAll()
            K.menuShut()
            M.P = { ok = not M.dead, name = name }
            if M.dead then Q.check(false, name .. ": looked at", "left out: " .. M.dead) end
        end)
        fn()
    end
    function M.step(n, fn) Q.step(n, function() if M.P.ok then run(fn) end end) end
    function M.waitFor(n, max, cond, fn)
        Q.waitFor(n, max, function() return not M.P.ok or cond() end, function(ok) if M.P.ok then run(fn, ok) end end)
    end
    function M.need(ok, what, detail)
        if ok then return true end
        Q.check(false, what, detail)
        M.P.off = true
        return false
    end
    -- real time, for a thing that takes its own time
    function M.rest(ms)
        local C = {}
        M.waitFor(1, 6000, function()
            C.t = C.t or now()
            return now() - C.t >= ms
        end, function() end)
    end

    -- ---------------------------------------------------------------- the mouse
    local function say(s) print("ZEDQA MOUSE " .. s) end
    -- (no key_post.ps1: the pointer's place stood in for while the element's own handler runs)
    local function stood(x, y, fn)
        local gx, gy = getMouseX, getMouseY
        getMouseX = function() return x end
        getMouseY = function() return y end
        local ok, err = pcall(fn)
        getMouseX, getMouseY = gx, gy
        if not ok then error(err, 0) end
    end
    M.stood = stood
    local function there(C) return math.abs(getMouseX() - C.x) <= 2 and math.abs(getMouseY() - C.y) <= 2 end
    local function goTo(C, what, at, n)
        M.step(n or 4, function()
            C.real, C.x = nil, nil
            local x, y, el = at()
            if not M.need(x ~= nil, what .. ": there is a place for the pointer", y) then return end
            C.x, C.y, C.el, C.t = math.floor(x), math.floor(y), el, now()
            if K.poster ~= false then say("MOVE " .. C.x .. " " .. C.y) end
        end)
        M.waitFor(2, 700, function() return K.poster == false or there(C) or now() - C.t > 5000 end, function()
            C.real = K.poster ~= false and there(C)
            if C.real then K.poster = true
            elseif K.poster == nil then
                K.poster = false
                Q.say("note: no posted mouse on this game (key_post.ps1 is not running): the elements' own mouse handlers are called")
            end
            M.hand = C.real and "with a posted mouse" or "by its own mouse handlers"
        end)
    end
    function M.move(what, at, n) goTo({}, what, at, n) end
    -- o: button "L" or "R", n: frames before, after: frames after, own(): what stands in for the press with no posted mouse
    function M.click(what, at, o)
        o = o or {}
        local C, b = {}, o.button or "L"
        local code = (b == "R") and 1 or 0
        goTo(C, what, at, o.n)
        M.step(6, function()
            C.t = now()
            if C.real then say("DOWN " .. b .. " " .. C.x .. " " .. C.y)
            elseif not o.own then
                local lx, ly = C.x - C.el:getAbsoluteX(), C.y - C.el:getAbsoluteY()
                stood(C.x, C.y, function()
                    if b == "R" then C.el:onRightMouseDown(lx, ly) else C.el:onMouseDown(lx, ly) end
                end)
            end
        end)
        M.waitFor(1, 200, function() return not C.real or isMouseButtonDown(code) or now() - C.t > 2000 end, function() end)
        M.step(6, function()
            C.t = now()
            if C.real then say("UP " .. b .. " " .. C.x .. " " .. C.y)
            elseif o.own then o.own()
            else
                local lx, ly = C.x - C.el:getAbsoluteX(), C.y - C.el:getAbsoluteY()
                stood(C.x, C.y, function()
                    if b == "R" then
                        if C.el.onRightMouseUp then C.el:onRightMouseUp(lx, ly) end
                    elseif C.el.onMouseUp then C.el:onMouseUp(lx, ly) end
                end)
            end
        end)
        M.waitFor(o.after or 6, 200, function() return not C.real or not isMouseButtonDown(code) or now() - C.t > 2000 end, function() end)
    end
    -- the left button held from one place to another (both on from()'s element) and let go there, or where letGo() says
    function M.drag(what, from, to, letGo)
        local C, H = {}, {}
        goTo(C, what, from, 3)
        M.step(6, function()
            C.t = now()
            if C.real then say("DOWN L " .. C.x .. " " .. C.y); return end
            local gx, gy, gd = getMouseX, getMouseY, isMouseButtonDown
            H.x, H.y, H.down = C.x, C.y, true
            getMouseX = function() return H.x end
            getMouseY = function() return H.y end
            isMouseButtonDown = function(b) if b == 0 then return H.down end; return gd(b) end
            M.later("drag", function() getMouseX, getMouseY, isMouseButtonDown = gx, gy, gd end)
            C.el:onMouseDown(C.x - C.el:getAbsoluteX(), C.y - C.el:getAbsoluteY())
        end)
        M.waitFor(1, 200, function() return not C.real or isMouseButtonDown(0) or now() - C.t > 2000 end, function() end)
        local function go(x, y)
            if C.real then say("MOVE " .. x .. " " .. y)
            else
                local dx, dy = x - H.x, y - H.y
                H.x, H.y = x, y
                C.el:onMouseMove(dx, dy)
            end
        end
        local function along(at)
            M.step(2, function()
                H.k, H.x0, H.y0 = 0, H.x1 or C.x, H.y1 or C.y
                local x, y = at()
                if M.need(x ~= nil, what .. ": there is a place to go to", y) then H.x1, H.y1 = math.floor(x), math.floor(y) end
            end)
            M.waitFor(3, 300, function()
                H.k = H.k + 1
                local f = math.min(1, H.k / 20)
                go(math.floor(H.x0 + (H.x1 - H.x0) * f), math.floor(H.y0 + (H.y1 - H.y0) * f))
                return H.k >= 22
            end, function() C.t = now() end)
            M.waitFor(4, 400, function() return not C.real or (math.abs(getMouseX() - H.x1) <= 2 and math.abs(getMouseY() - H.y1) <= 2) or now() - C.t > 3000 end, function() end)
        end
        along(to)
        if letGo then along(letGo) end
        M.step(6, function()
            C.t = now()
            if C.real then say("UP L " .. H.x1 .. " " .. H.y1); return end
            H.down = false
            local lx, ly = H.x1 - C.el:getAbsoluteX(), H.y1 - C.el:getAbsoluteY()
            -- (let go over another window, the game tells that window and not this one)
            if not letGo then C.el:onMouseUp(lx, ly) end
        end)
        M.waitFor(8, 200, function() return not C.real or not isMouseButtonDown(0) or now() - C.t > 2000 end, function() end)
        M.step(2, function() M.back("drag") end)
    end
    -- the pointer kept at a place while the script reads what it lights. el: the element that asks where the pointer is. With no
    -- posted mouse its place is stood in for until M.back("pointer")
    function M.hold(what, at)
        M.step(2, function() M.back("pointer") end)
        local C = {}
        goTo(C, what, at, 3)
        M.step(1, function()
            if C.real then return end
            local el, gx, gy = C.el, getMouseX, getMouseY
            local over = el and rawget(el, "pointerOver")
            getMouseX = function() return C.x end
            getMouseY = function() return C.y end
            if el and el.pointerOver then el.pointerOver = function() return true end end
            M.later("pointer", function()
                getMouseX, getMouseY = gx, gy
                if el then el.pointerOver = over end
            end)
        end)
    end

    -- ---------------------------------------------------------------- right-click menus
    -- the right-click menu's look, put back at the part's end: 2 the list, 1 the strip
    function M.look(look)
        M.step(2, function()
            local o = ZeD.Settings.contextStyleOption
            local was = o:getValue()
            if was ~= look then
                o:setValue(look)
                M.later("menu look", function() o:setValue(was) end)
            end
        end)
    end
    -- both of ZeD's windows are shut first (they could lie over the place). look: M.look's, the list with none named.
    -- at(): the place on the screen; own(): what opens the menu with no posted mouse.
    -- soft: a menu that does not come is a line in the log and not a fail
    function M.openMenu(what, at, own, look, soft)
        look = look or 2
        M.look(look)
        M.step(3, function()
            if RT.isOpen() then RT.pairShut() end
        end)
        M.waitFor(20, 300, function() return not RT.isOpen() end, function() end)
        M.click(what, at, { button = "R", n = 10, after = 10, own = own })
        M.waitFor(5, 300, function() return K.menu() ~= nil and (look == 1 or #K.rows(K.menu()) > 0) end, function(ok)
            if soft then Q.say("note: " .. what .. ": the menu is up: " .. tostring(ok) .. ", " .. M.hand); return end
            M.need(ok, what .. ": the right-click opens the menu", M.hand)
        end)
        M.step(8, function() end)   -- (the rows' places are known once it has drawn)
    end
    -- the menu the game makes for a square, asked for with no mouse
    function M.squareMenu(sq, x, y)
        local objs, l = {}, sq:getObjects()
        for i = 0, l:size() - 1 do objs[#objs + 1] = l:get(i) end
        ISWorldObjectContextMenu.createMenu(RT.pn, objs, x, y, false)
    end
    -- the right-click menu on the second player
    function M.bobMenu(what, look)
        local function at()
            local b = K.bob()
            if not b then return nil, "the second player is not here" end
            return isoToScreenX(RT.pn, b:getX(), b:getY(), b:getZ()), isoToScreenY(RT.pn, b:getX(), b:getY(), b:getZ())
        end
        M.openMenu(what, at, function()
            local x, y = at()
            M.squareMenu(K.bob():getCurrentSquare(), x, y)
        end, look)
    end
    -- the pointer on a row until its submenu is open
    function M.sub(what, words, li)
        M.move(what, function() return M.rowAt(words, li) end)
        M.waitFor(4, 240, function()
            local m = K.menu()
            local r = m and K.row(m, words, li)
            local nx = m and m._levels[li + 1]
            if nx and r and nx.parentRow == r.ri then return true end
            if m and r and M.hand ~= "with a posted mouse" then
                m._levels[li].sel = r.ri
                m:_openSub(li, false)
            end
            return false
        end, function(ok) M.need(ok, what .. ": the pointer on " .. words .. " opens its submenu", M.hand) end)
        M.step(8, function() end)
    end
    -- a row of the open menu, by the words it begins with: its place on the screen, for M.click and M.move
    function M.rowAt(words, li)
        local m = K.menu()
        local r = m and K.row(m, words, li)
        if not (r and r.x) then
            local names = {}
            for _, x in ipairs(K.rows(m, li)) do names[#names + 1] = tostring(x.def.name) end
            return nil, "no row " .. words .. " among: " .. table.concat(names, ", ")
        end
        return m:getAbsoluteX() + r.x, m:getAbsoluteY() + r.y, m
    end
    function M.row(what, words, li)
        M.click(what, function() return M.rowAt(words, li) end, { n = 4, after = 8 })
    end

    function M.stop(what, tab, id, o)
        o = o or {}
        -- (Dec 24 2026: right after the tab comes up its list has no height yet and a scroll is not taken: the press then went under
        -- the screen. So the row is brought into view until it lies there, and a row that never does is said to be out of sight.)
        local at, last, same = "?", nil, 0
        M.waitFor(o.n or 6, 200, function()
            local e, win = K.stopOf(tab, id)
            if not (e and win._drawerPanel) then return false end
            for _, r in ipairs((K.qa(tab) or {}).footRects or {}) do if "tk:" .. tostring(r.b.id) == id then return true end end
            local v = e.scrollView
            if type(v) == "table" and not e.scrollFixed and (e.y < v.y or e.y + e.h > v.y + v.h) then
                same = (last == e.y) and same + 1 or 0
                if v.span > 0 and same >= 5 then return true end      -- (a row taller than its view goes no further)
                last = e.y
                at = tostring(math.floor(e.y)) .. ", the view " .. tostring(math.floor(v.y)) .. " and " .. tostring(math.floor(v.h)) .. " tall, span " .. tostring(math.floor(v.span or 0))
                v.set(math.max(0, math.min(v.span, v.off + (e.y + e.h / 2) - (v.y + v.h / 2))))
                return false
            end
            at = tostring(math.floor(e.y)) .. ", no view of its own"
            -- (the Admin page's own list gives its stops no view: it is scrolled by its scroll bar)
            local st = win._adminTab
            if tab ~= "admin" then st = win._serverTab end
            if type(v) ~= "table" and st and not st.card and st.scroll and st.scroll.visible and st.sy and (st.scroll.height or 0) > 0
                and (e.y < st.sy or e.y + e.h > st.sy + st.scroll.height) then
                local sh, off, tall = st.scroll.height, st.off or 0, 0
                for _, it in ipairs(st.items or {}) do tall = math.max(tall, (it.y or 0) + (it.h or 0)) end
                local span = st.maxOff or math.max(0, tall - sh)
                at = tostring(math.floor(e.y)) .. ", the list " .. tostring(math.floor(st.sy)) .. " and " .. tostring(math.floor(sh)) .. " tall, at " .. tostring(math.floor(off)) .. " of " .. tostring(math.floor(span))
                same = (last == e.y) and same + 1 or 0
                if span > 0 and same >= 5 then return true end
                last = e.y
                if span > 0 then st.scroll:setScrollPos(math.max(0, math.min(1, (off + (e.y + e.h / 2) - (st.sy + sh / 2)) / span))) end
                return false
            end
            return win._drawerPanel:getAbsoluteY() + e.y + e.h / 2 < getCore():getScreenHeight()
                or e.scrollFixed ~= nil
        end, function(ok)
            local e, win = K.stopOf(tab, id)
            if not M.need(e ~= nil and win._drawerPanel ~= nil, what .. ": its button is on the card", id .. " is not among " .. K.stopIds(tab)) then return end
            M.need(ok, what .. ": its row can be brought into view", "it lies at " .. at)
        end)
        M.click(what, function()
            local e, win = K.stopOf(tab, id)
            if not e then return nil, id .. " went" end
            -- (a foot button is said to lie under a long list, for the controller: its drawn place is in footRects)
            local y = e.y
            for _, r in ipairs((K.qa(tab) or {}).footRects or {}) do if "tk:" .. tostring(r.b.id) == id then y = r.y end end
            local p = win._drawerPanel
            return p:getAbsoluteX() + e.x + math.min(e.w / 2, o.dx or 9999), p:getAbsoluteY() + y + e.h / 2, p
        end, { n = 8, after = o.after })
    end
    -- the back bar of the open card
    function M.backBar(what, tab)
        M.click(what, function()
            local win = K.tabOf(tab)
            local r = (K.qa(tab) or {}).barRects
            r = r and r.back
            if not r then return nil, "no back bar" end
            local p = win._drawerPanel
            return p:getAbsoluteX() + r.x + math.min(r.w / 2, 40), p:getAbsoluteY() + r.y + r.h / 2, p
        end)
    end
    -- the field: pressed where it is drawn, then the words, then read back
    function M.field(what, tab, key, words)
        M.stop(what, tab, "tk:f:" .. key, { dx = 30, after = 12 })
        M.step(4, function()
            local win = K.tabOf(tab)
            local D = ZeD.TicketCards._D
            local e = D.fieldInner(D.fieldOf(win, key))
            if not M.need(e ~= nil, what .. ": the field is there", key) then return end
            if not e:isFocused() then
                -- (the box itself takes the click from the engine, never from a script's call)
                Q.say("note: " .. key .. " took the cursor by its own call, " .. M.hand)
                e:focus()
            end
        end)
        M.type(words)
        M.waitFor(6, 300, function()
            local win = K.tabOf(tab)
            return string.find(ZeD.TicketCards._D.fieldText(win, key), words, 1, true) ~= nil
        end, function(ok)
            local win = K.tabOf(tab)
            M.need(ok, what .. ": the typed words are in the field", ZeD.TicketCards._D.fieldText(win, key))
        end)
    end
    function M.type(words)
        local i = 1
        M.waitFor(4, 900, function()
            for _ = 1, 4 do
                if i > #words then return true end
                queueCharEvent(string.sub(words, i, i))
                i = i + 1
            end
            return false
        end, function() end)
    end

    -- ---------------------------------------------------------------- the server
    function M.server(what, args, good, fn, tries)
        local st = { n = 0 }
        M.waitFor(1, 1200, function()
            local a = K.ans[what]
            if st.at then
                if a ~= nil then
                    st.last = a
                    if good == nil or good(a) then return true end
                end
                if now() - st.at < 1000 then return false end
                if st.n >= (tries or 6) then return true end
            end
            if not st.args then
                st.args = args
                if type(args) == "function" then st.args = args() end
                st.args = st.args or {}
            end
            st.n, st.at = st.n + 1, now()
            K.ans[what] = nil
            sendClientCommand(getPlayer(), "ZeDQA", what, st.args)
            return false
        end, function() fn(st.last) end)
    end
    -- the other game's script asked for something, and its answer (the word with "_re"); again every 3 seconds, at most four times
    function M.ask(word, a, fn)
        local st = { n = 0 }
        M.waitFor(1, 1500, function()
            local h = K.heard[word .. "_re"]
            if st.at and h and h.at >= st.t0 then st.got = h; return true end
            if st.at and now() - st.at < 3000 then return false end
            if st.n >= 4 then return true end
            st.n, st.at = st.n + 1, now()
            st.t0 = st.t0 or now()
            K.tell(word, type(a) == "function" and a() or a)
            return false
        end, function() fn(st.got) end)
    end
    function M.want(ft, what)
        local st = { n = 0 }
        M.waitFor(2, 1200, function()
            if K.itemOf(ft) then return true end
            if st.at and now() - st.at < 4000 then return false end
            if st.n >= 3 then return true end
            st.n, st.at = st.n + 1, now()
            SendCommandToServer('/additem "' .. K.me .. '" "' .. ft .. '" 1')
            return false
        end, function() M.need(K.itemOf(ft) ~= nil, (what or M.P.name) .. " set-up: the server gave " .. ft) end)
    end

    -- ---------------------------------------------------------------- the ground: noon, open sky, bob beside him
    function M.ground(bob)
        M.server("ow2ping", {}, function(a) return a.ok == true end, function(a)
            if not a then M.dead = "QA's helper on the server does not answer" end
            M.need(a ~= nil, "set-up: QA's helper on the server answers", "mp_run.ps1 wants -ServerLua with mp_ow2_server.lua")
        end, 12)
        M.step(2, function()
            SendCommandToServer('/godmod "' .. K.me .. '" -true')
            sendClientCommand(getPlayer(), "ZeDQA", "god", {})
            getPlayer():setGodMod(true)
        end)
        M.server("time", { h = 12 }, function(a) return a.h ~= nil end, function() end)
        local got = {}
        for _, to in ipairs({ { 10600, 9800 }, { 10605, 10000 }, { 10610, 10400 }, { 10590, 9400 }, { 10650, 9900 } }) do
            local st = {}
            M.waitFor(2, 700, function()
                if got.at then return true end
                local p = getPlayer()
                local near = math.abs(p:getX() - to[1]) < 4 and math.abs(p:getY() - to[2]) < 4
                if not st.at then
                    st.at = now()
                    if not near then SendCommandToServer("/teleportto " .. to[1] .. "," .. to[2] .. ",0") end
                    return false
                end
                local sq = p:getCurrentSquare()
                if now() - st.at > 1500 and sq and near then
                    if sq:getBuilding() == nil and sq:isFree(false) then got.at = to; return true end
                    st.no = st.no or now()
                    if now() - st.no > 1500 then return true end
                end
                return now() - st.at > 7000
            end, function() end)
        end
        M.waitFor(20, 1500, function()
            local h = getGameTime():getTimeOfDay()
            return h > 10 and h < 16 and not getPlayer():tooDarkToRead()
        end, function(ok)
            local p = getPlayer()
            if not (got.at and ok) then M.dead = "no open ground in daylight" end
            M.need(got.at ~= nil and ok, "set-up: he stands on open ground in daylight",
                math.floor(p:getX()) .. "," .. math.floor(p:getY()) .. ", the clock at " .. string.format("%.1f", getGameTime():getTimeOfDay()))
        end)
        if bob then M.bobHere() end
    end
    function M.bobHere()
        local st = { n = 0 }
        M.waitFor(5, 1800, function()
            local b, p = K.bob(), getPlayer()
            if b and st.at and now() - st.at > 1500 and math.abs(b:getX() - p:getX()) < 1.9 and math.abs(b:getY() - p:getY()) < 1.9 then return true end
            if st.at and now() - st.at < 4000 then return false end
            if st.n >= 5 then return true end
            st.n, st.at = st.n + 1, now()
            SendCommandToServer('/teleport "' .. K.BOB .. '" "' .. K.me .. '"')
            return false
        end, function(ok)
            local b = K.bob()
            M.need(ok and b ~= nil, "set-up: the second player stands beside him", b and string.format("%.1f, %.1f away", b:getX() - getPlayer():getX(), b:getY() - getPlayer():getY()) or "he is not on this game's map")
        end)
    end

    function M.shot(name)
        M.step(30, function() getCore():TakeFullScreenshot("zqa_ow2_" .. name .. ".png") end)
        M.rest(1800)
    end

    function M.finish()
        Q.mark()
        Q.step(3, function()
            M.backAll()
            K.menuShut()
            if K.poster then say("FREE") end
        end)
        Q.start()
    end
    return M
end

print("ZEDQA ow2k kit ready for " .. K.me)
local function doneLater()
    Events.OnPreUIDraw.Remove(doneLater)
    print("ZEDQA ow2k DONE")
end
Events.OnPreUIDraw.Add(doneLater)
