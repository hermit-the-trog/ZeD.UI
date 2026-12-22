-- ZeDUI/tools/qa/rt_kit.lua  (Nov 18 2026, QA): the shared kit of the ZeD release test (release_test.txt).
-- The director, Nov 18 2026: "We're not releasing the next beta until you build a new test." The old main run grew
-- one feature at a time since October and 26 of its 85 scripts checked nothing (pictures only). This test is new:
--   * every check prints PASS or FAIL, and ANY FAIL makes the script's own last line "ZEDQA <tag> VERDICT FAIL n",
--     which zedqa_run.ps1 scores as a FAIL (a FAIL line used to score only as a warning);
--   * no pictures (the gallery runs take pictures), and nothing tests a window the game draws itself;
--   * every script checks what ZeD ships, the way a player reaches it (mouse, and the pad where ZeD has a pad path);
--   * RT.bounds(Q, label) measures every ZeD window and pop-out on screen (the game's own list of windows): each must
--     sit fully inside the screen (4K and a true 1280x800 Deck window). What ZeD draws inside a window or on a thin
--     layer (an item card by the pointer, a list, the Options window) is not on that list: name it, the third word.
-- Run it first in release_test.txt (after zedqa_prelude.lua). It only defines the global RT. grep "ZEDQA rtk".
--
-- A script:
--   local Q = RT.make("rt_inv")               -- tag (unique in the manifest)
--   Q.step(n, fn)                             -- after n drawn frames, run fn once
--   Q.waitFor(n, max, cond, fn)               -- after n frames, every frame until cond() (at most max), then fn(ok)
--   Q.waitMs(ms)                              -- real time
--   Q.check(ok, what, detail)                 -- PASS / FAIL line; a FAIL is counted
--   Q.skip(what, why)                         -- a check that cannot run here, said plainly (not a FAIL)
--   Q.maySkip = { "Hair and beard", ... }     -- the skips this script may make, each by its first words: any other
--                                                skip is a FAIL (a part of ZeD that is gone looked like "not here")
--   Q.mark()                                  -- the put-back starts here (a run too long jumps to it)
--   Q.start()                                 -- adds the verdict and DONE, starts the queue
-- Helpers: RT.cw(), RT.ww(), RT.pairOpen(), RT.charTab(id), RT.worldTab(id), RT.tabs(win) (the tab ids on a strip),
-- RT.pad(button, state) / RT.padDir(dir, w) / RT.padDown(Joypad.AButton, w) through FocusManager, RT.padWalk(Q, w, zone,
-- opts) (every stop of a list, down and up), RT.give(ft) / RT.takeBack() (things given are taken back at the end),
-- RT.bounds(Q, label, named), RT.menuOnScreen(Q, m, label), RT.find(pred) (a visible UI root whose lua table passes pred).

-- (Dec 22 2026, QA's bug hunt p4-S2: the runner looks at the save, a script bumped by hand did not. The scripts set the
-- time of day, place televisions and write on the map: only the QA save, a picture save or a test server may take that.)
do
    local okW, world = pcall(function() return getWorld():getWorld() end)
    world = tostring(world)
    local client = false
    pcall(function() client = isClient() and true or false end)
    if not (client or (okW and (world == "ZeD-QA" or world:find("ZeD-Shots-", 1, true) == 1))) then
        RT = nil
        print("ZEDQA rtk FAIL the world is " .. world .. ", not ZeD-QA or a ZeD-Shots- save: the kit does not load here")
        error("rt_kit.lua: not in the world " .. world)
    end
end

RT = RT or {}
RT.p = getPlayer()
RT.pn = RT.p and RT.p:getPlayerNum() or 0
RT.core = getCore()
RT.given = RT.given or {}
local function say(s) print("ZEDQA rtk " .. tostring(s)) end

-- (the HUD held up while a script runs, see the foot of this file)
local function holdHud(on)
    if ZeD and type(ZeD.HudFade) == "table" and type(ZeD.HudFade.hold) == "function" then pcall(ZeD.HudFade.hold, "qa_rt", on) end
end

-- ===================================================================== the queue
-- A wait is counted in drawn frames, and never shorter than those frames take at the interface's own 60 a second: on a
-- faster one the count alone ran out before a notice of 4 seconds had left (Dec 22 2026, the bug hunt, p3-S1 and p4-S1).
-- 15 ms and not 16.7, so a run at 60 waits as it always did.
local FRAME_MS = 15
function RT.make(tag)
    local Q = { tag = tag, list = {}, qi = 1, wait = nil, t0 = getTimestampMs(), maxMs = 1200000, pass = 0, fail = 0, skips = 0, v = {} }
    function Q.say(s) print("ZEDQA " .. Q.tag .. " " .. tostring(s)) end
    function Q.step(n, fn) Q.list[#Q.list + 1] = { n = n, fn = fn } end
    function Q.waitFor(n, max, cond, fn) Q.list[#Q.list + 1] = { n = n, fn = fn, cond = cond, max = max } end
    function Q.waitMs(ms)
        local st = {}
        Q.waitFor(1, math.floor(ms / 3) + 900, function()
            st.t = st.t or getTimestampMs()
            return getTimestampMs() - st.t >= ms
        end, function() end)
    end
    function Q.check(ok, what, detail)
        if ok then Q.pass = Q.pass + 1 else Q.fail = Q.fail + 1 end
        Q.say((ok and "PASS " or "FAIL ") .. tostring(what) .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
        return ok and true or false
    end
    function Q.skip(what, why)
        Q.skips = Q.skips + 1
        Q.say("SKIP " .. tostring(what) .. " (" .. tostring(why) .. ")")
        if not Q.maySkip then return end
        for _, words in ipairs(Q.maySkip) do if string.find(tostring(what), words, 1, true) == 1 then return end end
        Q.check(false, "nothing is skipped that this script may not skip (Q.maySkip)", what)
    end
    function Q.mark() Q.backAt = #Q.list + 1 end
    function Q.tick()
        local s = Q.list[Q.qi]
        if not s then Events.OnPreUIDraw.Remove(Q.tick); return end
        local now = getTimestampMs()
        if Q.backAt and Q.qi < Q.backAt and now - Q.t0 > Q.maxMs then
            Q.check(false, "the script finished in time", "jumped to the put-back at step " .. Q.qi)
            Q.qi, Q.wait = Q.backAt, nil
            return
        end
        if not s.started then
            s.from = s.from or now
            Q.wait = (Q.wait or s.n) - 1
            if Q.wait > 0 or now - s.from < (s.n - 1) * FRAME_MS then return end
            Q.wait = nil
            s.started = true
        end
        local res = true
        if s.cond then
            s.left = (s.left or s.max) - 1
            s.asked = s.asked or now
            local okc, done = pcall(s.cond)
            res = (okc and done) and true or false
            if not res and (s.left > 0 or getTimestampMs() - s.asked < (s.max - 1) * FRAME_MS) then return end
        end
        Q.qi = Q.qi + 1
        local ok, err = pcall(s.fn, res)
        if not ok then Q.check(false, "step " .. (Q.qi - 1) .. " ran without an error", tostring(err)) end
    end
    function Q.start()
        Q.step(2, function() RT.takeBack() end)
        Q.step(2, function()
            Q.say(string.format("end: %d pass, %d fail, %d skipped", Q.pass, Q.fail, Q.skips))
            -- (zedqa_run.ps1 scores "VERDICT FAIL" as the script's FAIL. A release test script that checked nothing is one too)
            local v = (Q.fail > 0) and ("FAIL " .. Q.fail) or ("PASS " .. Q.pass)
            if Q.pass + Q.fail == 0 and string.find(Q.tag, "rt_", 1, true) == 1 then v = "FAIL 0 (no check ran)" end
            Q.say("VERDICT " .. v .. ((Q.skips > 0) and (", " .. Q.skips .. " skipped") or ""))
            holdHud(false)
            Q.say("DONE")
        end)
        holdHud(true)
        Events.OnPreUIDraw.Add(Q.tick)
        Q.say("start (" .. #Q.list .. " steps)")
    end
    return Q
end

-- ===================================================================== windows and tabs
function RT.cw() local w = nil; pcall(function() w = ZeD_CharacterWindow.getWindow(RT.pn) end); return w end
function RT.ww() local w = nil; pcall(function() w = ZeD_WorldWindow.getWindow(RT.pn) end); return w end
function RT.isOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(RT.pn) end); return o end
function RT.pairOpen() if not RT.isOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, RT.pn) end end
function RT.pairShut() if RT.isOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, RT.pn) end end
function RT.charStrip() local w = RT.cw(); return w and w._tabStripPanel end
function RT.worldStrip() local w = RT.ww(); return w and w._actionTabStrip end
-- the tab ids a strip offers now (its hit zones "tab:<id>")
function RT.tabs(strip)
    local out = {}
    for _, z in ipairs(strip and strip._hitZones or {}) do
        local id = type(z.id) == "string" and z.id:match("^tab:(.+)$")
        if id then out[#out + 1] = id end
    end
    return out
end
-- a tab pressed through the strip's own mouse handler (as a click does); true when the window is on that tab after it
function RT.goTab(win, strip, tab)
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab or (tab ~= "loot" and win._drawerOpen == false) then strip:onMouseDown(z.x + 2, z.y + 2) end
            return win._activeTab == tab
        end
    end
    return false
end
function RT.charTab(id) local w = RT.cw(); return (w and RT.goTab(w, w._tabStripPanel, id)) and true or false end
function RT.worldTab(id) local w = RT.ww(); return (w and RT.goTab(w, w._actionTabStrip, id)) and true or false end

-- ===================================================================== the pad (FocusManager's own presses)
-- the pad's buttons through FocusManager's QA hook: state true (down), false (up), nil (the hook let go). Press one
-- over a few frames: Q.step(1, RT.pad("A", true)) ... Q.step(4, RT.pad("A", false)) ... Q.step(4, RT.pad("A", nil)).
function RT.focus() return ZeD and ZeD.Input and ZeD.Input.Focus or nil end
function RT.pad(button, state)
    local F = RT.focus()
    if not (F and F.qaButton) then return false end
    return pcall(F.qaButton, button, state, RT.pn) and true or false
end
-- a D-pad step on window w (default: the Character window) through FocusManager's own dispatch
function RT.padDir(dir, w)
    local F = RT.focus()
    w = w or RT.cw()
    if not (F and F.dispatchJoypadDir and w) then return false end
    return pcall(F.dispatchJoypadDir, w, dir) and true or false
end
function RT.padDown(button, w)
    local F = RT.focus()
    w = w or RT.cw()
    if not (F and F.dispatchJoypadDown and w) then return false end
    return pcall(F.dispatchJoypadDown, w, button) and true or false
end

-- ===================================================================== the pad: one zone walked Down, then Up
-- RT.padWalk(Q, w, zone, opts) queues one wait that walks the D-pad through one zone of window w: from the first
-- stop Down until the focus stops changing, then Up until it stops again, each press through RT.padDir
-- (FocusManager's own dispatch, the move a real press runs). Two checks, Down and Up. Each fails when a stop on
-- the list was never landed on, was landed on out of its turn (top to bottom going Down, the same backwards going
-- Up), or when a press passed over a stop lying between the stop it left and the stop it landed on.
--   w     the window, or a function giving it when the walk starts (RT.cw, RT.ww)
--   zone  the zone's name as FocusManager has it ("charMainInv", "charTabContent", "worldTabContent", ...)
--   opts  only(s)        which of the zone's stops are on the list (s.el is the stop itself, s.id its id);
--                        default: every stop Focus.flatElements gives for the zone. A zone with stops side by
--                        side needs it (one Down walk takes one column): name the column's rows.
--         first(el, ei)  the stop to start from; default: the topmost stop on the list
--         loose = true   for a zone with stops side by side and no list given: the walk takes whatever column
--                        the first stop heads, and only a stop passed over fails (not one never landed on)
--         when()         asked when the walk's turn comes: false leaves the walk out, with no line (an empty
--                        tab slot, the Loot tab with no drawer)
--         label          the check's first words (a string, or a function giving one)
--         gap            drawn frames between presses (3); max: presses each way (60; a longer list is judged
--                        as far as the walk got); stub = true: press through the window's own onJoypadDirDown /
--                        onJoypadDirUp (ZeD_Window's stubs, Focus.padTarget in the path) and not RT.padDir
-- Call it while the queue is built (as Q.step), with the input mode held on the pad; the window must be open when
-- its turn comes. A press the view keeps (FocusManager's padScroll) is not the end: the walk goes on while the
-- focused stop's view moves. The focus and the last move are put back as found; the views' scroll is not.
local function padView(w, el)
    local v = el and el.scrollView
    if type(v) == "function" then
        local ok, r = pcall(v, w, el)
        v = ok and r or nil
    end
    if type(v) == "table" then return v end
    return nil
end
local function padKey(zone, id, ei)
    if id == nil then id = "#" .. tostring(ei) end
    return tostring(zone) .. "|" .. tostring(id)
end
-- where the pad is on w: the zone, the stop's key, how far the stop's view is scrolled, and whether the stop has
-- its own D-pad handler
local function padAt(F, w)
    local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
    if not (z and el) then return nil end
    local v = padView(w, el)
    return { zone = z.zone, key = padKey(z.zone, el.id, z.focusedElementIdx or 1), off = v and v.off or 0, own = el.onDpadDir ~= nil }
end
-- the zone's stops as Focus.flatElements has them, top to bottom. A row its view has scrolled out of sight counts
-- at the view's edge (FocusManager's own rule in _handleSpatialNav), so a foot fixed under a long list sorts after
-- the list's rows. vk: the view the stop scrolls with ("" for none, and for a stop fixed outside it).
local function padStops(F, w, zone)
    local out = {}
    for _, f in ipairs(F.flatElements(w)) do
        if f.zone == zone then
            local el = f.el
            local v = (el and not el.scrollFixed) and padView(w, el) or nil
            local a = f.y
            if v and type(el.y) == "number" then
                local top = (v.y or 0) + (f.y - el.y)
                a = math.max(top, math.min(f.y, top + (v.h or 0) - 0.01))
            end
            out[#out + 1] = { key = padKey(zone, f.id, f.ei), id = f.id, el = el, a = a, x = f.x, y = f.y, w = f.w or 0, h = f.h or 0,
                vk = v and tostring(v.key) or "" }
        end
    end
    table.sort(out, function(p, q)
        if p.a ~= q.a then return p.a < q.a end
        if p.y ~= q.y then return p.y < q.y end
        return p.x < q.x
    end)
    return out
end
function RT.padWalk(Q, w, zone, opts)
    opts = opts or {}
    local gap, cap = opts.gap or 3, opts.max or 60
    local st = { phase = "start", f = 0, n = 0, seq = { down = {}, up = {} }, ends = {}, over = { down = {}, up = {} }, capped = {} }
    local function sameKey(key) return function(e, ei) return padKey(zone, e.id, ei) == key end end
    local function press(W, dir)
        if not opts.stub then return RT.padDir(dir, W) end
        local fn = W[(dir == "down") and "onJoypadDirDown" or "onJoypadDirUp"]
        if not fn then return false end
        return pcall(fn, W, { player = RT.pn }) and true or false
    end
    -- the start: the window takes the pad, the list is read, the focus goes to the first stop. An error's words, or nil.
    local function begin(F)
        local W = w
        if type(W) == "function" then W = W() end
        if not (F and F.flatElements and F.focusWhere and W and W:isVisible()) then return "no window open, or no FocusManager" end
        st.W, st.idx0, st.nav0, st.el0 = W, W._focusIdx, W._navLast, {}
        for zi, z in ipairs(W._focusRing or {}) do st.el0[zi] = z.focusedElementIdx end
        if F.getFocusedWindow(RT.pn) ~= W then F.claimFocus(W) end
        if F.getFocusedWindow(RT.pn) ~= W then return "the window did not take the pad" end
        st.all, st.by, st.want, st.pos = padStops(F, W, zone), {}, {}, {}
        for _, s in ipairs(st.all) do
            if st.by[s.key] then return "two stops of the zone share the id " .. tostring(s.id) end
            st.by[s.key] = s
            if opts.only == nil or opts.only(s) then
                st.want[#st.want + 1] = s
                st.pos[s.key] = #st.want
            end
        end
        if #st.want == 0 then return "no stop to walk (" .. #st.all .. " in the zone)" end
        if not F.focusWhere(W, zone, opts.first or sameKey(st.want[1].key)) then return "the first stop could not be focused" end
        local at = padAt(F, W)
        if not (at and st.pos[at.key]) then return "the walk does not start on a stop of the list" end
        st.top, st.last, st.seen = st.pos[at.key], at, { [at.key] = true }
        st.seq.down[1] = at.key
        st.phase = "down"
        return nil
    end
    -- a stop lying wholly between the stop left and the stop landed on, in the left stop's column (stops that
    -- scroll together, or that do not scroll: their places at the start still say who lies between)
    local function passed(dir, fromKey, toKey)
        local a, c = st.by[fromKey], st.by[toKey]
        if not (a and c and a.vk == c.vk) then return nil end
        for _, b in ipairs(st.all) do
            if b ~= a and b ~= c and b.vk == a.vk and b.x < a.x + a.w and b.x + b.w > a.x then
                if dir == "down" and b.y >= a.y + a.h and b.y + b.h <= c.y then return b end
                if dir == "up" and b.y + b.h <= a.y and b.y >= c.y + c.h then return b end
            end
        end
        return nil
    end
    -- every gap frames: read where the last press landed, then press again. True when the walk is over.
    local function step(F)
        local W, dir = st.W, st.phase
        if st.pressed then
            st.pressed = false
            local at = padAt(F, W)
            local why = nil
            if not at then why = "the focus was lost"
            elseif at.zone ~= zone then why = "left for " .. tostring(at.zone)
            elseif at.key ~= st.last.key then
                if st.seen[at.key] then why = "came round to " .. at.key
                else
                    local b = passed(dir, st.last.key, at.key)
                    if b then st.over[dir][#st.over[dir] + 1] = st.last.key .. " to " .. at.key .. " past " .. b.key end
                    st.seen[at.key] = true
                    st.seq[dir][#st.seq[dir] + 1] = at.key
                    st.last = at
                end
            elseif at.off ~= st.last.off then st.last = at   -- (the view kept the press and scrolled: not the end)
            else why = st.last.own and "stayed (the stop has its own D-pad handler)" or "stayed" end
            if not why and st.n >= cap then why = "stopped after " .. cap .. " presses"; st.capped[dir] = true end
            if why then
                st.ends[dir] = why
                if not at or at.key ~= st.last.key then F.focusWhere(W, zone, sameKey(st.last.key)) end
                if dir == "up" then return true end
                st.phase, dir = "up", "up"
                st.seen, st.n = { [st.last.key] = true }, 0
                st.seq.up[1] = st.last.key
                W._navLast = nil   -- (each Up is the picker's own: no "back the way you came" from the last Down)
            end
        end
        st.n = st.n + 1
        if not press(W, dir) then st.err = "the D-pad " .. dir .. " press threw (or the window has no stub for it)"; return true end
        st.pressed = true
        return false
    end
    Q.waitFor(1, 2 * (cap + 2) * gap + 30, function()
        local F = RT.focus()
        if st.phase == "start" then
            if opts.when and not opts.when() then st.left = true; return true end
            local okB, e = pcall(begin, F)
            if not okB or e then st.err = tostring(e); return true end
            return false
        end
        st.f = st.f + 1
        if st.f < gap then return false end
        st.f = 0
        local okS, done = pcall(step, F)
        if not okS then st.err = tostring(done); return true end
        return done
    end, function(ok)
        if st.left then return end
        local W, lb = st.W, opts.label
        if type(lb) == "function" then lb = lb() end
        lb = tostring(lb or zone)
        if W then   -- the focus and the last move as found
            W._focusIdx, W._navLast = st.idx0, st.nav0
            for zi, z in ipairs(W._focusRing or {}) do if st.el0[zi] then z.focusedElementIdx = st.el0[zi] end end
        end
        if st.err or not ok then
            Q.check(false, lb .. ": the D-pad walk of " .. zone .. " ran", st.err or ("not over in its frames, " .. st.phase .. " press " .. st.n))
            return
        end
        -- far: the last stop of the list Down reached (Up starts there; a capped Down is judged that far)
        local far = st.top
        for _, k in ipairs(st.seq.down) do if st.pos[k] and st.pos[k] > far then far = st.pos[k] end end
        for _, dir in ipairs({ "down", "up" }) do
            local lo, hi = st.top, far
            if dir == "down" and not st.capped.down then hi = #st.want end
            if dir == "up" and st.capped.up then
                lo = far
                for _, k in ipairs(st.seq.up) do local p = st.pos[k]; if p and p >= st.top and p < lo then lo = p end end
            end
            local got, seen = {}, {}
            for _, k in ipairs(st.seq[dir]) do
                local p = st.pos[k]
                if p and p >= lo and p <= hi then got[#got + 1] = k; seen[k] = true end
            end
            local never, nNever, order, j = {}, 0, nil, 0
            for i = lo, hi do
                local k = st.want[(dir == "down") and i or (hi + lo - i)].key
                if not seen[k] then
                    nNever = nNever + 1
                    if nNever <= 6 then never[#never + 1] = k end
                else
                    j = j + 1
                    if not order and got[j] ~= k then order = tostring(got[j]) .. " came where " .. k .. " was next" end
                end
            end
            local bad = {}
            if opts.loose then nNever, order = 0, nil end   -- (no list to hold the walk to: only a stop passed over fails)
            if nNever > 0 then bad[#bad + 1] = nNever .. " never landed on: " .. table.concat(never, ", ") end
            if order then bad[#bad + 1] = "out of turn: " .. order end
            if #st.over[dir] > 0 then bad[#bad + 1] = "passed over: " .. table.concat(st.over[dir], "; ") end
            if #bad > 0 then   -- (the way it went, each stop with its place at the start)
                local way, cut = {}, #zone + 2
                for i, kk in ipairs(st.seq[dir]) do
                    local s = st.by[kk]
                    way[i] = kk:sub(cut) .. (s and ("@" .. tostring(math.floor(s.y))) or "")
                end
                bad[#bad + 1] = "the way: " .. table.concat(way, " > ")
            end
            Q.check(#bad == 0, lb .. ": D-pad " .. dir .. (opts.loose and (" passes over no stop of " .. zone) or (" lands on every stop of " .. zone .. " in turn")),
                #got .. " of " .. (hi - lo + 1) .. " stops in " .. (#st.seq[dir] - 1) .. " moves, ended: " .. tostring(st.ends[dir])
                .. ((#bad > 0) and ("; " .. table.concat(bad, "; ")) or ""))
        end
    end)
end

-- ===================================================================== things
function RT.give(ft)
    local it = nil
    pcall(function() it = RT.p:getInventory():AddItem(ft) end)
    if it then
        pcall(function() it:getModData().ZeDQA_spawned = true end)
        RT.given[#RT.given + 1] = it
    end
    return it
end
function RT.takeBack()
    for _, it in ipairs(RT.given) do
        pcall(function() if RT.p:getPrimaryHandItem() == it then RT.p:setPrimaryHandItem(nil) end end)
        pcall(function() if RT.p:getSecondaryHandItem() == it then RT.p:setSecondaryHandItem(nil) end end)
        -- (one that lies on the ground has no container: its world thing goes from its square)
        pcall(function()
            local wi = it:getWorldItem()
            local sq = wi and wi:getSquare()
            if sq then sq:transmitRemoveItemFromSquare(wi) end
            if wi then it:setWorldItem(nil) end
        end)
        pcall(function() local c = it:getContainer(); if c then c:Remove(it) end end)
    end
    RT.given = {}
end

-- ===================================================================== on screen
-- is a UI root ZeD's? its lua table's Type or class name says ZeD, or ZeD marked it
function RT.isZeD(t)
    if type(t) ~= "table" then return false end
    if t._zed or t.zed or t._zedOwned then return true end
    local ty = tostring(t.Type or "")
    return ty:find("ZeD", 1, true) ~= nil or ty:find("Zed", 1, true) ~= nil
end
function RT.roots()
    local out = {}
    pcall(function()
        local ui = UIManager.getUI()
        for i = 0, ui:size() - 1 do
            local e = ui:get(i)
            local t = nil
            pcall(function() t = e:getTable() end)
            out[#out + 1] = { e = e, t = t }
        end
    end)
    return out
end
function RT.find(pred)
    for _, r in ipairs(RT.roots()) do
        local vis = false
        pcall(function() vis = r.e:isVisible() end)
        if vis and r.t and pred(r.t, r.e) then return r.t, r.e end
    end
    return nil
end
-- where an element is drawn, in screen px; nil when it is not up
function RT.rectOf(el)
    local r = nil
    pcall(function()
        if el and el:isReallyVisible() then r = { x = el:getAbsoluteX(), y = el:getAbsoluteY(), w = el:getWidth(), h = el:getHeight() } end
    end)
    return r
end
local function rectWords(x, y, w, h) return string.format("%d,%d %dx%d", math.floor(x), math.floor(y), math.floor(w), math.floor(h)) end
-- every visible ZeD root fully on screen (1 px slack); a full-screen layer is skipped. named: the thing the check is
-- about when it is no root of its own (an element, or a function giving one or its { x, y, w, h } in screen px): it is
-- measured too, and a named thing that is not up fails. With nothing seen at all the check fails: it measured nothing.
function RT.bounds(Q, label, named)
    local W, H = RT.core:getScreenWidth(), RT.core:getScreenHeight()
    local seen, bad = 0, {}
    local function off(x, y, w, h) return x < -1 or y < -1 or x + w > W + 1 or y + h > H + 1 end
    for _, r in ipairs(RT.roots()) do
        local vis = false
        pcall(function() vis = r.e:isVisible() end)
        if vis and RT.isZeD(r.t) then
            local x, y, w, h = r.e:getX(), r.e:getY(), r.e:getWidth(), r.e:getHeight()
            if w > 2 and h > 2 and not (w >= W - 2 and h >= H - 2) then
                seen = seen + 1
                if off(x, y, w, h) then bad[#bad + 1] = tostring(r.t.Type) .. " " .. rectWords(x, y, w, h) end
            end
        end
    end
    local words = ""
    if named ~= nil then
        local r = named
        if type(r) == "function" then
            local ok, got = pcall(r)
            r = ok and got or nil
        end
        if type(r) == "table" and r.getAbsoluteX then r = RT.rectOf(r) end
        if type(r) ~= "table" or type(r.x) ~= "number" or (r.w or 0) <= 0 or (r.h or 0) <= 0 then bad[#bad + 1] = "nothing to measure: it is not up"
        else
            words = ", its own box " .. rectWords(r.x, r.y, r.w, r.h)
            if off(r.x, r.y, r.w, r.h) then bad[#bad + 1] = "its own box " .. rectWords(r.x, r.y, r.w, r.h) end
        end
    elseif seen == 0 then bad[#bad + 1] = "nothing of ZeD's was up to measure" end
    return Q.check(#bad == 0, "on screen (" .. tostring(label) .. "): every ZeD window and pop-up inside " .. W .. "x" .. H,
        (#bad == 0) and (seen .. " seen" .. words) or table.concat(bad, "; "))
end
-- a right-click menu of ZeD's: the strip is a root of its own; the list draws on a layer as big as the screen, so its
-- levels are measured (all of them; #levels when they fit, else what sticks out)
function RT.levelsOnScreen(m)
    local W, H = RT.core:getScreenWidth(), RT.core:getScreenHeight()
    local bad = {}
    for i, lv in ipairs(m and m._levels or {}) do
        if lv.x < -1 or lv.y < -1 or lv.x + lv.w > W + 1 or lv.y + lv.h > H + 1 then bad[#bad + 1] = "level " .. i .. " at " .. rectWords(lv.x, lv.y, lv.w, lv.h) end
    end
    local n = #(m and m._levels or {})
    return n > 0 and #bad == 0, (#bad > 0) and table.concat(bad, "; ") or (n .. " levels inside " .. W .. "x" .. H)
end
function RT.menuOnScreen(Q, m, label)
    if not m then return Q.check(false, "on screen (" .. tostring(label) .. "): the menu", "no menu is up") end
    if not m._levels then return RT.bounds(Q, label, m) end
    local ok, words = RT.levelsOnScreen(m)
    return Q.check(ok, "on screen (" .. tostring(label) .. "): every level of the list", words)
end

-- (Dec 4 2026, QA: punch 285, the HUD fading when left alone. A script leaves the player "alone" for seconds between
-- its steps, and a faded belt lets a press through to the world, so the kit holds the HUD up with Build's QA hook:
-- while any ZeD.HudFade.hold is on, every player's HUD is woken every frame. rt_hud.lua lets it go for the fade's own
-- checks and puts it back; hud_fade.lua lets it go for its whole run. Each script takes it at its start and lets it go
-- at its end, so a game left open after a run fades as it should; taken here too, for a script with no queue of the kit's.)
holdHud(true)
say("kit ready: player " .. tostring(RT.pn) .. ", screen " .. RT.core:getScreenWidth() .. "x" .. RT.core:getScreenHeight())
-- (Nov 18 2026, the first run: a DONE printed while the chunk still loads comes before the bridge's "run #n ok=true"
-- line, and the runner does not count it; so DONE waits for the next drawn frame)
local function doneLater()
    Events.OnPreUIDraw.Remove(doneLater)
    say("DONE")
end
Events.OnPreUIDraw.Add(doneLater)
