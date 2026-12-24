-- ZeDUI/tools/qa/mp_ow1_kit.lua  (Dec 23 2026, QA; tag ow1k): what the mp_ow1 scripts share. It checks nothing itself ("setup" in
-- a list). On each game of a run after rt_kit.lua (and fx_pad.lua where a script uses the controller), again after "B join" or
-- "A rejoin", when the game's Lua has started over. It only defines the global OW1.
--
-- A script:
--   local H = OW1.make("mp_o1x", maxMs, down)   H.Q is rt_kit's queue; down: both windows are held open while the script runs
--   H.part("name", tidy)          one part begins: OW1.tidy(), then tidy(), and a part that stopped does not stop this one
--   H.step(n, fn), H.waitFor(n, max, cond, fn(ok))    as rt_kit's, left out once the part has stopped
--   H.need(ok, what, detail)      nothing while ok; else a FAIL named "set-up", and the rest of the part is left out
--   OW1.open(H, "server"|"admin")         the tab in front, on its list (no card, no queue)
--   OW1.reach(H, tab, id, words, go)      a row, a control or a button of the tab or its open card, scrolled until it lies
--                                         wholly in sight; then go(win, st, place, control)
--   OW1.tap(H, tab, id, words)            the same, and pressed there through the window's own mouse handlers
--   OW1.click(H, what, get, own)          a posted mouse press at get() (screen x, y). Needs key_post.ps1 on this game's folder;
--                                         without it a FAIL says so and own() stands in, so the rest is still looked at
--   OW1.pad(H, get)                       the stand-in controller on, and the pad given to the window get() returns
--   OW1.walk(H, o)                        the D-pad pressed one way, press after press, each read (see there)
--   OW1.pic(name)                         zqa_ow1_<name>.png, the whole screen (give the picture 30 frames before, 90 after)
if not RT then error("mp_ow1_kit: rt_kit.lua first") end
if not isClient() then error("mp_ow1_kit: this one is for the test server") end
local K = {}
OW1 = K
RT.p = getPlayer()
RT.pn = RT.p:getPlayerNum()
K.me = RT.p:getUsername()
K.BOB, K.ADMIN = "bob", "zedqa"            -- the two accounts mp_run.ps1 plays with
K.back = {}                                -- what tidy() puts back: by name
local TC = ZeD.TicketCards
local D = TC._D
local function now() return getTimestampMs() end
K.now = now

-- ===================================================================== readers
function K.side(tab)
    if tab == "server" then
        local w = RT.cw()
        return w, w and w._serverTab
    end
    local w = RT.ww()
    return w, w and w._adminTab
end
function K.shows(tab)
    local w, st = K.side(tab)
    return w ~= nil and st ~= nil and w:isVisible() and w._activeTab == tab and w._drawerOpen ~= false and not w.windowShaded
end
function K.card(tab)
    local _, st = K.side(tab)
    return st and st.card or nil
end
function K.tk(tab)
    local _, st = K.side(tab)
    return st and TC.qaState(st) or nil
end
function K.where(tab)
    local w, st = K.side(tab)
    if not w then return "no window" end
    return "tab " .. tostring(w._activeTab) .. ", card " .. tostring(st and st.card and st.card.kind) .. ", screen " .. tostring(st and st.screen)
        .. ", rolled " .. tostring(w.windowShaded == true)
end
local function inside(z, y, h) return z.y >= y - 1 and z.y + z.h <= y + h + 1 end
local function same(id, want) if type(want) == "function" then return want(id) == true end; return id == want end
-- a place that is drawn now and wholly in sight, by its id: the open list, the card's foot and rows, or the tab's own
function K.find(st, id)
    local t = TC.qaState(st)
    if t.popup then
        for _, z in ipairs(t.popup.zones or {}) do if same(z.id, id) then return z, z end end
        return nil
    end
    if st.card then
        for _, r in ipairs(t.footRects or {}) do if same(r.b.id, id) then return r, r.b end end
        for _, h in ipairs(t.hits or {}) do if h.c and same(h.c.id, id) and inside(h, t.csy or 0, t.csh or 0) then return h, h.c end end
        return nil
    end
    local sy, sh = st.sy or 0, t.sh or st.sh or 0
    for _, h in ipairs(t.listHits or {}) do if h.c and same(h.c.id, id) and inside(h, sy, sh) then return h, h.c end end
    for _, b in ipairs(st.btns or {}) do if same(b.id, id) and inside(b, sy, sh) then return b, b end end
    for _, h in ipairs(st.hits or {}) do
        if h.btn and same(h.btn.id, id) and inside(h, sy, sh) then return h, h.btn end
    end
    return nil
end
-- the scroll that moves now, and how far it is: offset, last offset, view
function K.scroll(st)
    local t = TC.qaState(st)
    if st.card then return t.scroll, t.off or 0, math.max(0, (t.listH or 0) - (t.csh or 0)), t.csh or 0 end
    return st.scroll, st.off or 0, st.maxOff or 0, st.sh or t.sh or 0
end
function K.press(w, z)
    local x, y = math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2)
    w._drawerPanel:onMouseDown(x, y)
    w._drawerPanel:onMouseUp(x, y)
end
-- its middle on the screen
function K.at(w, z) return w._drawerPanel:getAbsoluteX() + z.x + z.w / 2, w._drawerPanel:getAbsoluteY() + z.y + z.h / 2 end
-- how far to the front a window lies (the last one drawn has the highest number)
function K.place(ui)
    for i, r in ipairs(RT.roots()) do if r.t == ui then return i end end
    return nil
end
function K.pic(name) getCore():TakeFullScreenshot("zqa_ow1_" .. name .. ".png") end
function K.down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = now() + 600000
end
function K.keepDown() K.down(RT.cw()); K.down(RT.ww()) end

-- ===================================================================== everything staged, put back
function K.tidy()
    K.noPad()
    if K.mouse then K.mouse = nil; print("ZEDQA MOUSE FREE") end
    K.tall()
    for _, tab in ipairs({ "server", "admin" }) do
        local _, st = K.side(tab)
        if st and st.tk then st.tk.popup = nil end
    end
end

-- ===================================================================== one script
function K.make(tag, maxMs, down)
    local Q = RT.make(tag)
    Q.maySkip = {}
    Q.maxMs = maxMs
    local H = { Q = Q, ok = true, dead = nil, name = "" }
    local function run(fn, arg)
        local ok, err = pcall(fn, arg)
        if not ok then
            H.ok = false
            Q.check(false, (H.name ~= "" and (H.name .. ": ") or "") .. "a step ran without an error", tostring(err))
        end
    end
    function H.step(n, fn)
        Q.step(n, function()
            if down then K.keepDown() end
            if H.ok then run(fn) end
        end)
    end
    function H.waitFor(n, max, cond, fn)
        Q.waitFor(n, max, function()
            if down then K.keepDown() end
            return (not H.ok) or cond()
        end, function(ok) if H.ok then run(fn, ok) end end)
    end
    -- real time
    function H.waitMs(ms)
        local s = {}
        H.waitFor(1, math.floor(ms / 3) + 900, function()
            s.t = s.t or now()
            return now() - s.t >= ms
        end, function() end)
    end
    function H.need(ok, what, detail)
        if ok then return true end
        Q.check(false, "set-up: " .. what, detail)
        H.ok = false
        return false
    end
    function H.part(name, tidy)
        Q.step(3, function()
            local ok, err = pcall(K.tidy)
            if not ok then Q.check(false, "put back: what the part before left", tostring(err)) end
            if tidy then
                ok, err = pcall(tidy)
                if not ok then Q.check(false, "put back: before " .. name, tostring(err)) end
            end
            H.ok, H.name = not H.dead, name
            Q.say("part: " .. name .. (H.dead and (" (left out: " .. H.dead .. ")") or ""))
        end)
    end
    -- the last thing of a script: the put-back, the verdict, DONE
    function H.finish(tidy)
        Q.mark()
        H.part("put back", tidy)
        Q.start()
    end
    return H
end

-- ===================================================================== the tabs
function K.open(H, tab)
    local s = { n = 0 }
    H.waitFor(3, 1500, function()
        s.n = s.n + 1
        if s.n % 4 ~= 0 then return false end
        if not K.shows(tab) then
            if s.n % 20 == 0 then
                if tab == "server" then ZeD_CharacterWindow.openTab(RT.pn, tab) else ZeD_WorldWindow.openTab(RT.pn, tab) end
            end
            return false
        end
        local w, st = K.side(tab)
        local t = TC.qaState(st)
        if t.popup then t.popup = nil; return false end
        if st.card then TC.back(w, st); return false end
        if st.screen == "tickets" then
            local r = st.barRects and st.barRects.back
            if r then K.press(w, r) end
            return false
        end
        return #(st.items or {}) > 0 and (t.sh or st.sh) ~= nil
    end, function(ok) H.need(ok, "the " .. (tab == "server" and "Server" or "Admin") .. " tab is in front, on its list", K.where(tab)) end)
end
function K.reach(H, tab, id, words, go, max)
    local s = { n = 0, p = 0 }
    H.waitFor(4, max or 1500, function()
        local w, st = K.side(tab)
        if not (w and st) then return false end
        s.z, s.c = K.find(st, id)
        if s.z then
            s.w, s.st = w, st
            return true
        end
        s.n = s.n + 1
        if s.n % 5 ~= 0 or TC.qaState(st).popup then return false end
        local sc = K.scroll(st)
        if sc and sc.visible then
            sc:setScrollPos(s.p)
            s.p = s.p + 0.05
            if s.p > 1.001 then s.p = 0 end
        end
        return false
    end, function(ok)
        if H.need(ok, words .. " is there to press", K.where(tab)) then go(s.w, s.st, s.z, s.c) end
    end)
end
function K.tap(H, tab, id, words)
    K.reach(H, tab, id, words, function(w, st, z, c)
        if H.need(not c.disabled, words .. " can be pressed", "grayed: " .. tostring(c.why or c.help)) then K.press(w, z) end
    end)
end
-- a card of this kind is up and laid out
function K.waitCard(H, tab, kind, words, fn, max)
    H.waitFor(3, max or 900, function()
        local card, t = K.card(tab), K.tk(tab)
        return card ~= nil and card.kind == kind and t.items ~= nil and #t.items > 0 and t.csh ~= nil and D.cardData(card) ~= nil and D.cardData(card) ~= false
    end, function(ok)
        if H.need(ok, words .. " is open", K.where(tab)) and fn then fn(K.card(tab), K.tk(tab)) end
    end)
end

-- ===================================================================== a real mouse (key_post.ps1 beside the game)
function K.click(H, what, get, own)
    local s = {}
    H.step(4, function()
        local x, y = get()
        if not H.need(x ~= nil, what .. " has a place on the screen") then return end
        s.x, s.y, s.t = math.floor(x), math.floor(y), now()
        K.mouse = true
        print("ZEDQA MOUSE MOVE " .. s.x .. " " .. s.y)
    end)
    H.waitFor(6, 700, function()
        s.real = math.abs(getMouseX() - s.x) <= 3 and math.abs(getMouseY() - s.y) <= 3
        return s.real or now() - s.t > 5000
    end, function()
        if s.real then
            K.posted = true
        elseif not K.noPost then
            K.noPost = true
            H.Q.check(false, "set-up: a posted mouse reaches this game (key_post.ps1 has to run on its folder)", "pointer at " .. getMouseX() .. "," .. getMouseY() .. ", wanted " .. s.x .. "," .. s.y)
        end
    end)
    H.step(20, function()      -- (a few frames over it, as a hand does: a button that shows on hover is there by now)
        s.t = now()
        if s.real then print("ZEDQA MOUSE DOWN L " .. s.x .. " " .. s.y) end
    end)
    H.waitFor(2, 200, function() return not s.real or isMouseButtonDown(0) or now() - s.t > 2500 end, function()
        s.t = now()
        if s.real then print("ZEDQA MOUSE UP L " .. s.x .. " " .. s.y) elseif own then own() end
    end)
    H.waitFor(4, 200, function() return not s.real or not isMouseButtonDown(0) or now() - s.t > 2500 end, function() end)
    H.step(6, function() end)
end

-- ===================================================================== the stand-in controller
function K.pad(H, get)
    H.step(3, function()
        if not H.need(QAPAD ~= nil and QAPAD.on() == true, "the stand-in controller is on (one that is in use is left alone)") then return end
        ZeD.Input.Detector.setLockedMode(ZeD.Input.Detector.MODE_GAMEPAD)
        K.padIn = true
    end)
    if get then
        H.step(6, function()
            local F, w = RT.focus(), get()
            F.claimFocus(w)
            H.need(F.getFocusedWindow(RT.pn) == w, "the controller is on the window")
        end)
        H.step(6, function() end)
    end
end
function K.noPad()
    if not K.padIn then return end
    K.padIn = nil
    local F = RT.focus()
    if F then F.releaseFocus(RT.pn) end
    if QAPAD then QAPAD.off() end
    ZeD.Input.Detector.setLockedMode(nil)
end
-- the stop the controller stands on
function K.on(w)
    local F = RT.focus()
    local e = F and F.getFocusedWindow(RT.pn) == w and F.getFocusedElement(w)
    return e and tostring(e.id) or "nothing"
end
-- the controller put on a stop, to begin from there (the presses after it are what is looked at). id: a string or a test
function K.stand(H, get, id, words)
    H.waitFor(4, 400, function()
        local F, w = RT.focus(), get()
        if not w then return false end
        F.claimFocus(w)
        for _, z in ipairs(w._focusRing or {}) do
            if F.focusWhere(w, z.zone, function(e) return e.id ~= nil and same(tostring(e.id), id) end) then return true end
        end
        return false
    end, function(ok)
        H.need(ok, "the controller stands on " .. words, "it is on " .. K.on(get()))
    end)
    H.step(6, function() end)
end
-- a button of the controller, held a few frames, let go, a few frames of quiet
function K.tapPad(H, name)
    H.step(2, function() QAPAD.down(name) end)
    H.step(5, function() QAPAD.up() end)
    H.step(10, function() end)
end
function K.tapDir(H, dir)
    H.step(2, function() QAPAD.dir(dir) end)
    H.step(4, function() QAPAD.up() end)
    H.step(10, function() end)
end
-- the D-pad pressed o.dir again and again, each press read once it has settled: o.R[n] = { id, off, max, view }
--   get()     the window       st()   its tab's state       max   presses at most
--   done(r)   true: this press was the last (asked after each)
--   stay      how many presses in a row may do nothing before the walk is over (2)
function K.walk(H, o)
    local s = { phase = "read", n = 0, t = 0, same = 0 }
    o.R = {}
    H.waitFor(4, (o.max or 100) * 40, function()
        s.t = s.t + 1
        if s.phase == "down" then
            if s.t >= 4 then QAPAD.up(); s.phase, s.t = "quiet", 0 end
            return false
        end
        if s.phase == "quiet" then
            if s.t >= 9 then s.phase = "read" end
            return false
        end
        local w, st = o.get(), o.st()
        if not (w and st) then return true end
        local _, off, max, view = K.scroll(st)
        local r, was = { id = K.on(w), off = off, max = max, view = view }, o.R[#o.R]
        o.R[#o.R + 1] = r
        if was and was.id == r.id and math.abs(was.off - r.off) < 1 then s.same = s.same + 1 else s.same = 0 end
        if o.done and o.done(r) then return true end
        if s.same >= (o.stay or 2) or s.n >= (o.max or 100) then return true end
        s.n = s.n + 1
        QAPAD.dir(o.dir)
        s.phase, s.t = "down", 0
        return false
    end, function()
        QAPAD.up()
        o.n = s.n
    end)
end
-- was the whole list in sight on the way? from the top to the last line, no press past more than a view
function K.covered(o)
    local R, far, last = o.R, 0, nil
    for _, r in ipairs(R) do
        if last then far = math.max(far, math.abs(r.off - last.off)) end
        last = r
    end
    if not last then return false, "no press was read" end
    local down = o.dir == "down"
    local ends = down and last.off >= last.max - 1 or (not down and last.off <= 1)
    return ends and far <= last.view, string.format("%d presses, the view of %d ends at %d of %d, the longest step %d, on %s", o.n or 0, math.floor(last.view),
        math.floor(last.off), math.floor(last.max), math.floor(far), last.id)
end

-- ===================================================================== a shorter window, so that a list is longer than its view
function K.short(H, get, part)
    H.step(3, function()
        local w = get()
        if not H.need(w ~= nil, "the window is there to make shorter") then return end
        K.tallW, K.tallH = w, w:getHeight()
        w:setHeight(math.floor(K.tallH * part))
    end)
    H.step(12, function() end)
end
function K.tall()
    if K.tallW then K.tallW:setHeight(K.tallH) end
    K.tallW, K.tallH = nil, nil
end

-- (DONE with the next drawn frame, as rt_kit.lua does it: a DONE said while the file loads is not counted)
local function done()
    Events.OnPreUIDraw.Remove(done)
    print("ZEDQA ow1k ready: " .. tostring(K.me) .. ", screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight() .. ", controller " .. tostring(QAPAD ~= nil))
    print("ZEDQA ow1k DONE")
end
Events.OnPreUIDraw.Add(done)
