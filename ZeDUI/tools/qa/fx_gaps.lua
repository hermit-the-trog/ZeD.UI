-- ZeDUI/tools/qa/fx_gaps.lua  (Dec 23 2026, QA; tag fx_gaps): punch 351 (a button stands 6 units clear of a line), points 1, 2 and 5 of
-- ZeDUI/qa/next_pair_20261223/to_press.md, in a save, single player, for the pair after 1.1.9 and 1.2.5.
--   1  an item's card at half width (Loot in the Character window) and wide (the Equip tab: the one place that shows a wide card; its
--      main button is Unequip there, not Equip). The marks, the main button and More: a click on the first and on the last dot of each
--      works, one dot outside on each of its four sides does nothing. The buttons are counted by a stand-in for that, then each is pressed
--      for real. The same with the controller: D-pad down the whole card, right along the buttons and the marks, A on each
--   2  a campfire's card with nineteen kinds of fuel, longer than the card: the wheel to the last row, then the D-pad. The row is whole,
--      its button puts the fuel in, by the middle and by its last dot
--   5  Maps: the mark tools open, a note typed and put on the map, at full card width, at half width and in full view
--   and in each of these the lines and the controls are measured as the game draws them (after gap_watch.lua, punch 351's own measure):
--      the least room between a control and a line beside it, 6 units or more. The heading row's buttons (5 over, 5 under: T.stripH, left
--      for the director's eye by 351) are told in a note and not judged.
-- Expected: on 1.1.9 and 1.2.5 the "lines, ..." checks fail (that is what 351 mends). The controller's walk down the wide card, its Up from
-- the star and its Up from the X of a card read on fail there too: point A5 of qa_read.md, mended by punch 353. With 353 in the build they
-- pass, on the Equip tab's own card as on every other (ZeD_ItemCard:gpDpad).
-- The mouse is a real one: this script prints "ZEDQA MOUSE ..." and key_post.ps1, started beside it, posts it to this game's window. Without
-- it one check fails and says so, and the parts with a mouse are skipped (each skip a FAIL). The note's letters go in by the game's own
-- queueCharEvent, one after the other, as the multiplayer scripts type; the keyboard itself is not in it.
-- zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first. Puts back what it changes: the marks, the hands, the things given, the favorites it sets
-- on fuel in reach, the campfire, the time of day (noon, for the map), the notes, the windows' places.
if not (RT and QAPAD) then error("fx_gaps: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_gaps")
Q.maxMs = 1080000
Q.maySkip = { "the fourth mark", "lines, " }
local P, IR, F, Det = QAPAD, ZeD.InventoryRenderer, ZeD.Input.Focus, ZeD.Input.Detector
local CW, WW, OC = ZeD_CharacterWindow, ZeD_WorldWindow, ZeD.ObjectCards
local p, pn, core = RT.p, RT.pn, getCore()
local NIL = {}
local S = { ok = false, off = false, held = {}, grid = {}, favs = {}, notes = {}, mx = 0, my = 0, wx = 0, wy = 0 }
local H = {}
local G = { on = false, depth = 0, saved = {}, clips = {}, lines = {}, things = {} }   -- the measure of the lines
local function say(s) Q.say(s) end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
-- S.ok: the part goes on; S.off: one turn of a loop has nothing to do (a control that is not there)
local function live() return S.ok and not S.off end
local function step(n, fn) Q.step(n, function() if live() then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not live() or cond() end, function(ok) if live() then fn(ok) end end)
end
-- the part cannot go on without this: a FAIL, and the rest of the part is left
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, tostring(S.name) .. ", set-up: " .. what, detail) end
    return ok and true or false
end
local function near(a, b, by) return math.abs(a - b) <= (by or 1) end
local function n0(v) return string.format("%d", math.floor((v or 0) + 0.5)) end
local function n1(v) return tostring(math.floor((v or 0) * 10 + 0.5) / 10) end
local function rectWords(r) return n0(r.x) .. "," .. n0(r.y) .. " " .. n0(r.w) .. "x" .. n0(r.h) end

-- ===================================================================== the posted mouse
function H.post(what) print("ZEDQA MOUSE " .. what .. string.format(" %d %d", S.mx, S.my)) end
function H.pointer() return "the pointer at " .. n0(getMouseX()) .. "," .. n0(getMouseY()) .. ", posted " .. n0(S.mx) .. "," .. n0(S.my) end
function H.there() return near(getMouseX(), S.mx, 2) and near(getMouseY(), S.my, 2) end
-- at() gives a place in screen px (or nil, nil and why there is none)
function H.go(what, at)
    step(1, function()
        local x, y, why = at()
        if not need(x ~= nil and y ~= nil, what .. ": there is a place to point at", why) then return end
        S.mx, S.my = math.floor(x + 0.5), math.floor(y + 0.5)
        H.post("MOVE")
    end)
    waitFor(1, 400, H.there, function(ok) need(ok, what .. ": the posted pointer is there", H.pointer()) end)
end
-- the pointer on one dot and no other: read back, and posted again a dot over when it stands beside it
function H.toDot(what, at)
    step(1, function()
        local x, y, why = at()
        if not need(x ~= nil and y ~= nil, what .. ": there is a dot to point at", why) then return end
        S.wx, S.wy, S.mx, S.my = x, y, x, y
        S.still, S.tries, S.postedAt = 0, 0, getTimestampMs()
        H.post("MOVE")
    end)
    waitFor(1, 1200, function()
        local dx, dy = S.wx - getMouseX(), S.wy - getMouseY()
        if dx == 0 and dy == 0 then S.still = S.still + 1; return S.still >= 3 end
        S.still = 0
        local now = getTimestampMs()
        if now - S.postedAt > 400 and S.tries < 12 then
            S.tries, S.postedAt = S.tries + 1, now
            if math.abs(dx) <= 4 and math.abs(dy) <= 4 then S.mx, S.my = S.mx + dx, S.my + dy else S.mx, S.my = S.wx, S.wy end
            H.post("MOVE")
        end
        return false
    end, function(ok) need(ok, what .. ": the posted pointer stands on that very dot", H.pointer() .. ", wanted " .. n0(S.wx) .. "," .. n0(S.wy)) end)
end
function H.down()
    step(2, function() S.held.L = true; H.post("DOWN L") end)
    waitFor(1, 400, function() return isMouseButtonDown(0) end, function(ok) need(ok, "the posted button goes down", H.pointer()) end)
end
function H.up()
    step(3, function() S.held.L = nil; H.post("UP L") end)
    waitFor(1, 400, function() return not isMouseButtonDown(0) end, function(ok) need(ok, "the posted button comes up", H.pointer()) end)
    step(8, function() end)
end
function H.noDouble()   -- (never the second half of a double-click)
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
        local c = w and w._mainContent
        if c then c._zedLastClick, c._emptyPress = nil, nil end
    end
end
function H.click(what, at)
    H.go(what, at)
    step(4, H.noDouble)
    H.down()
    H.up()
end
function H.midOf(r) return r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2) end
function H.zoneMid(panel, z) return panel:getAbsoluteX() + z.x + math.floor(z.w / 2), panel:getAbsoluteY() + z.y + math.floor(z.h / 2) end
-- the first and the last dot a press on r can land on (x >= r.x and x < r.x + r.w, as every card asks)
function H.dots(r)
    return math.ceil(r.x - 0.0001), math.ceil(r.y - 0.0001), math.ceil(r.x + r.w - 0.0001) - 1, math.ceil(r.y + r.h - 0.0001) - 1
end

-- ===================================================================== the stand-in controller on a window
function H.padOn(getW)
    step(1, function()
        if not need(P.on(), "the stand-in controller is on (none is plugged in)") then return end
        S.padIsOn = true
        Det.setLockedMode("gamepad")
        F.claimFocus(getW())
        P.jd.focus = getW()
    end)
    H.padSees(getW)
end
function H.padSees(getW)
    step(25, function()
        local w = getW()
        need(P.jd.focus == w and F.getFocusedWindow(pn) == w and Det.getMode(pn) == "gamepad", "the window has the controller",
            "mode " .. tostring(Det.getMode(pn)) .. ", with " .. tostring(P.jd.focus and P.jd.focus.Type))
    end)
end
-- after a menu was put away: the window has the controller again
function H.padAgain(getW)
    step(10, function()
        local w = getW()
        if F.getFocusedWindow(pn) ~= w then F.claimFocus(w) end
        if P.jd.focus ~= w then P.jd.focus = w end
    end)
    H.padSees(getW)
end
function H.padOff()
    P.up()
    for _, b in ipairs({ "A", "B", "X" }) do RT.pad(b, nil) end
    if not S.padIsOn then return end
    S.padIsOn = nil
    F.releaseFocus(pn)
    P.off()
    Det.setLockedMode("kbm")
end
-- a button tapped: the game's own road to the window, and ZeD's reading of the button beside it
function H.button(name)
    step(1, function() RT.pad(name, true); P.down(name) end)
    step(4, function() end)
    step(1, function() P.up(); RT.pad(name, false) end)
    step(5, function() RT.pad(name, nil) end)
    step(12, function() end)
end
function H.focusOn(getW, zone, pred, what)
    waitFor(2, 200, function() return F.focusWhere(getW(), zone, pred) and true or false end, function(ok) need(ok, "the controller goes to " .. what, zone) end)
    step(8, function() end)
end

-- the D-pad held one way, press after press, until the focus leaves the zone, stays where it is (and the view with it) or o.stop says so.
-- S.w.seq: the stops in their order; S.w.all: every stop seen on the way, with its place down the card
--   o = { win = fn, zone =, dir =, mine = fn(id, el), place = fn(f), view = fn, stop = fn(id) }
function H.walk(o)
    step(1, function() S.w = { seq = {}, all = {}, n = 0, phase = "read", at = getTimestampMs(), ticks = 0, same = 0 } end)
    waitFor(1, 9000, function() return H.walkTick(o) end, function(ok)
        P.up()
        if not ok then S.w.ended = "the time ran out in the walk (" .. S.w.n .. " presses, " .. S.w.phase .. ")" end
    end)
    step(10, function() end)
end
function H.walkTick(o)
    local K, w, now = S.w, o.win(), getTimestampMs()
    K.ticks = K.ticks + 1
    if K.phase == "held" then
        if K.ticks >= 4 and now - K.at >= 60 then P.up(); K.phase, K.at, K.ticks = "quiet", now, 0 end
        return false
    end
    if K.phase == "quiet" then
        if K.ticks >= 8 and now - K.at >= 130 then K.phase = "read" end
        return false
    end
    for _, f in ipairs(F.flatElements(w)) do
        if f.zone == o.zone and f.id ~= nil and o.mine(f.id, f.el) and not K.all[f.id] then K.all[f.id] = { k = o.place(f) + (f.h or 0) / 2, x = f.x } end
    end
    local z, e = F.getFocusedZone(w), F.getFocusedElement(w)
    local id = e and e.id
    if not (z and id ~= nil and z.zone == o.zone and o.mine(id, e)) then
        K.ended = "left for " .. tostring(z and z.zone) .. " " .. tostring(id)
        return true
    end
    local view = o.view() or 0
    if id ~= K.last then K.seq[#K.seq + 1] = id; K.same = 0
    elseif math.abs(view - K.view) > 0.0005 then K.same = 0
    else K.same = K.same + 1 end
    K.last, K.view = id, view
    if o.stop and o.stop(id) then K.ended = "at " .. tostring(id); return true end
    if K.same >= 2 then K.ended = "stayed on " .. tostring(id); return true end
    if K.n >= 90 then K.ended = "stopped after 90 presses"; return true end
    K.n = K.n + 1
    P.dir(o.dir)
    K.phase, K.at, K.ticks = "held", now, 0
    return false
end
-- the stops in rows, top to bottom (side by side is one row); short: only the rows down to the last one reached
function H.walkCheck(what, short)
    local K, ids, rows, rowOf = S.w, {}, {}, {}
    for id in pairs(K.all) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b)
        local A, B = K.all[a], K.all[b]
        if A.k ~= B.k then return A.k < B.k end
        return A.x < B.x
    end)
    for _, id in ipairs(ids) do
        local r = rows[#rows]
        if not r or K.all[id].k - r.k > ZeD.T.px(8) then r = { k = K.all[id].k, ids = {}, n = 0 }; rows[#rows + 1] = r end
        r.ids[#r.ids + 1] = tostring(id)
        rowOf[id] = #rows
    end
    local last, far, back, bad = 0, 0, {}, {}
    for _, id in ipairs(K.seq) do
        local r = rowOf[id] or 0
        if r ~= last then
            if r > 0 then rows[r].n = rows[r].n + 1 end
            if r < last then back[#back + 1] = tostring(id) end
        end
        last = r
        if r > far then far = r end
    end
    local never, twice = {}, {}
    for i = 1, short and far or #rows do
        if rows[i].n == 0 then never[#never + 1] = table.concat(rows[i].ids, "+") elseif rows[i].n > 1 then twice[#twice + 1] = table.concat(rows[i].ids, "+") end
    end
    if #never > 0 then bad[#bad + 1] = "never reached: " .. table.concat(never, ", ") end
    if #twice > 0 then bad[#bad + 1] = "reached twice: " .. table.concat(twice, ", ") end
    if #back > 0 then bad[#bad + 1] = "went back up to " .. table.concat(back, ", ") end
    local way = {}
    for i, id in ipairs(K.seq) do way[i] = tostring(id) end
    return check(#bad == 0 and #rows > 1, what, #K.seq .. " stops in " .. K.n .. " presses over " .. #rows .. " rows, " .. tostring(K.ended)
        .. (#bad > 0 and "; " .. table.concat(bad, "; ") or "") .. "; the way: " .. table.concat(way, " > "))
end

-- ===================================================================== the lines and the controls, as the game draws them
-- (gap_watch.lua's way: every thin line and every control of one redraw, where they stand and which panel drew them. Here only while a
-- check asks, for one window, and with what a panel's clip hides left out. Everything is given back right after.)
function G.put(t, k, fn) G.saved[#G.saved + 1] = { t = t, k = k, old = rawget(t, k) }; t[k] = fn end
function G.remove()
    G.on = false
    for i = #G.saved, 1, -1 do local s = G.saved[i]; s.t[s.k] = s.old end
    G.saved, G.clips = {}, {}
    if G.tapeWas ~= nil then ZeD.DrawTape.off, G.tapeWas = G.tapeWas, nil end
end
function G.root(e)
    local n = 0
    while e and e.parent and n < 40 do e, n = e.parent, n + 1 end
    return e
end
function G.at(e, x, y)
    local ax, ay = x, y
    pcall(function() ax, ay = e:getAbsoluteX() + x + (e:getXScroll() or 0), e:getAbsoluteY() + y + (e:getYScroll() or 0) end)
    return ax, ay
end
function G.line(e, x, y, w, h)
    local ax, ay = G.at(e, x, y)
    local c = G.clips[e]
    if c and (ay + h <= c.y or ay >= c.y + c.h or ax + w <= c.x or ax >= c.x + c.w) then return end
    G.lines[#G.lines + 1] = { x = ax, y = ay, w = w, h = h, up = h > w, e = e, clip = c ~= nil }
end
function G.thing(e, kind, x, y, w, h, words)
    if not (x and y and w and h) then return end
    local ax, ay = G.at(e, x, y)
    local c = G.clips[e]
    if c and (ay < c.y or ay + h > c.y + c.h) then return end   -- (half out of the view: its rows move under the band as the list goes)
    G.things[#G.things + 1] = { x = ax, y = ay, w = w, h = h, e = e, kind = kind, words = tostring(words or ""), clip = c ~= nil }
end
function G.thin(w, h) local u, l = ZeD.T.px(3), ZeD.T.px(18); return (h <= u and w >= l) or (w <= u and h >= l) end
function G.box(e, x, y, w, h, t)
    local T = ZeD.T
    if h <= T.px(46) and h >= T.px(12) and w >= T.px(12) and w <= T.px(420) then G.thing(e, "box", x, y, w, h)
    elseif w > T.px(18) and h > T.px(18) then
        G.line(e, x, y, w, t); G.line(e, x, y + h - t, w, t); G.line(e, x, y, t, h); G.line(e, x + w - t, y, t, h)
    end
end
-- fn run with what it draws inside left out
function G.under(fn, ...)
    G.depth = G.depth + 1
    local r = { pcall(fn, ...) }
    G.depth = G.depth - 1
    if not r[1] then error(r[2]) end
    return r[2], r[3], r[4], r[5], r[6], r[7]
end
function G.install(clips)
    local A, M, L, UI = ZeD.Atoms, ZeD.Molecules, ZeD.LeanDraw, ISUIElement
    G.saved, G.clips, G.lines, G.things, G.on, G.depth = {}, {}, {}, {}, false, 0
    local function rectOf(r0) return function(self, x, y, w, h, a, r, g, b)
        if G.on and G.depth == 0 and w and h and G.thin(w, h) and (a or 1) > 0.03 then G.line(self, x, y, w, h) end
        return r0(self, x, y, w, h, a, r, g, b)
    end end
    local function borderOf(b0) return function(self, x, y, w, h, a, r, g, b)
        if G.on and G.depth == 0 and w and h then G.box(self, x, y, w, h, 1) end
        return G.under(b0, self, x, y, w, h, a, r, g, b)
    end end
    local r0, b0, r1, b1 = UI.drawRect, UI.drawRectBorder, L and L.drawRect, L and L.drawRectBorder
    local R0, B0, R1, B1 = rectOf(r0), borderOf(b0), r1 and rectOf(r1), b1 and borderOf(b1)
    for _, c in pairs(_G) do
        if type(c) == "table" and c ~= UI and c ~= L and type(rawget(c, "derive") or c.derive) == "function" then
            local r, b = rawget(c, "drawRect"), rawget(c, "drawRectBorder")
            if r ~= nil and r == r1 then G.put(c, "drawRect", R1) elseif r ~= nil and r == r0 then G.put(c, "drawRect", R0) end
            if b ~= nil and b == b1 then G.put(c, "drawRectBorder", B1) elseif b ~= nil and b == b0 then G.put(c, "drawRectBorder", B0) end
        end
    end
    if r1 then G.put(L, "drawRect", R1) end
    if b1 then G.put(L, "drawRectBorder", B1) end
    G.put(UI, "drawRect", R0)
    G.put(UI, "drawRectBorder", B0)
    local frame0 = A.frame
    G.put(A, "frame", function(e, x, y, w, h, c, alpha, t)
        if G.on and G.depth == 0 and w and h and c then G.box(e, x, y, w, h, t or ZeD.T.hair or 1) end
        return G.under(frame0, e, x, y, w, h, c, alpha, t)
    end)
    -- the library's own drawers; place says the control's box, r is what the drawer answered (r[1] a tab's or a chip's width)
    local function watch(lib, name, kind, place)
        local f = lib[name]
        if not f then return end
        G.put(lib, name, function(...)
            if not G.on or G.depth > 0 then return G.under(f, ...) end
            local r = { G.under(f, ...) }
            local e, x, y, w, h, words = place(r, ...)
            G.thing(e, kind, x, y, w, h, words)
            return r[1], r[2], r[3], r[4], r[5], r[6]
        end)
    end
    watch(M, "drawButton", "button", function(r, e, x, y, w, h, text, v, pr, c, o)
        local ch = o and o.compact and (ZeD.T.buttonH - ZeD.T.px(4)) or h
        return e, x, y + (h and h > ch and math.floor((h - ch) / 2) or 0), w, ch, text
    end)
    watch(M, "drawIconButton", "icon button", function(r, e, x, y, size, icon, o) size = size or ZeD.T.buttonH; return e, x, y, size, size, o and (o.hint or o.id) end)
    watch(M, "drawTab", "tab", function(r, e, x, y, text) return e, x, y, r[1], ZeD.T.tabH, text end)
    watch(M, "drawPopupMenu", "select", function(r, e, x, y, w, h, label) return e, x, y, w, h, label end)
    watch(A, "drawFlagChip", "chip", function(r, e, x, y, kind, on, g, label) return e, x, y, r[1], ZeD.T.px(A.FLAG_CHIP_H or 22), label or kind end)
    watch(A, "drawCheckbox", "tick box", function(r, e, x, y) return e, x, y, ZeD.T.checkboxSz, ZeD.T.checkboxSz end)
    watch(A, "drawRadio", "radio button", function(r, e, x, y) local z = A.radioSize and A.radioSize() or ZeD.T.checkboxSz; return e, x, y, z, z end)
    for _, e in ipairs(clips or {}) do
        local set0, clr0 = e.setStencilRect, e.clearStencilRect
        G.put(e, "setStencilRect", function(self, x, y, w, h)
            local ax, ay = G.at(self, x, y)
            G.clips[self] = { x = ax, y = ay, w = w, h = h }
            return set0(self, x, y, w, h)
        end)
        G.put(e, "clearStencilRect", function(self) G.clips[self] = nil; return clr0(self) end)
    end
    if ZeD.DrawTape and ZeD.DrawTape.off ~= nil then G.tapeWas = ZeD.DrawTape.off; ZeD.DrawTape.off = true end   -- (what is kept draws no lines)
end
function G.over(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
-- one control against every line of its window: the room on each side that has a line within 40 units; none: nil
function G.sides(b, lines, o)
    local far, best = 40 * (ZeD.T.scale or 1), {}
    local function take(side, d, l) if d >= -1 and d < far and (not best[side] or d < best[side].d) then best[side] = { d = d, l = l } end end
    for _, l in ipairs(lines) do
        -- (a field's own frame, drawn right round it, is not a line beside it)
        local own = b.field and near(l.x, b.x, 2) and near(l.x + l.w, b.x + b.w, 2) and l.y >= b.y - 2 and l.y + l.h <= b.y + b.h + 2
            or b.field and l.up and l.y >= b.y - 2 and l.y + l.h <= b.y + b.h + 2 and l.x >= b.x - 2 and l.x + l.w <= b.x + b.w + 2
        if own then -- nothing
        elseif not l.up then
            if G.over(b.x, b.x + b.w, l.x, l.x + l.w) >= 0.6 * b.w then
                -- (a row of a list that goes on past its view stands near the head or the band by chance: only at that end of it)
                local free = b.clip and not l.clip
                if not free or o.atTop then take("above", b.y - (l.y + l.h), l) end
                if not free or o.atEnd then take("below", l.y - (b.y + b.h), l) end
            end
        elseif G.over(b.y, b.y + b.h, l.y, l.y + l.h) >= 0.6 * b.h then
            take("left", b.x - (l.x + l.w), l)
            take("right", l.x - (b.x + b.w), l)
        end
    end
    return best
end
-- o = { root = the window, rect = { x, y, w, h } on the screen, clips = panels, atTop, atEnd, heading = fn(control), extra = controls to add,
--       want = { kind, n } the least of a kind that must have been seen }
function H.gap(label, get)
    step(3, function()
        G.o = get()
        if not need(G.o ~= nil and G.o.rect ~= nil, "lines, " .. label .. ": it is up to be measured") then return end
        G.install(G.o.clips)
    end)
    step(14, function() G.lines, G.things, G.clips, G.depth = {}, {}, {}, 0; G.on = true end)
    waitFor(2, 120, function() return #G.things > 0 end, function()
        local o = get() or G.o
        local lines, things = G.lines, G.things
        G.remove()
        local ok, err = pcall(H.gapSay, label, o, lines, things)
        if not ok then check(false, "lines, " .. label .. ": the measure ran", tostring(err)) end
    end)
    Q.step(2, function() if #G.saved > 0 then G.remove() end end)
end
function H.gapSay(label, o, all, seen)
    local scale = ZeD.T.scale or 1
    local limit = math.floor(6 * scale + 0.001)   -- (whole dots: 6 units are 10.5 dots at 1.75, drawn as 10)
    local root = G.root(o.root)
    local lines, done = {}, {}
    for _, l in ipairs(all) do if G.root(l.e) == root then lines[#lines + 1] = l end end
    local n, kinds, judged, least, bad, head, boxes = 0, {}, 0, nil, {}, nil, 0
    for _, x in ipairs(o.extra or {}) do seen[#seen + 1] = x end
    for _, b in ipairs(seen) do
        local key = b.kind .. n0(b.x) .. "," .. n0(b.y) .. "," .. n0(b.w)
        local cx, cy = b.x + b.w / 2, b.y + b.h / 2
        if not done[key] and (b.field or G.root(b.e) == root) and cx >= o.rect.x and cx < o.rect.x + o.rect.w and cy >= o.rect.y and cy < o.rect.y + o.rect.h then
            done[key] = true
            local sides = G.sides(b, lines, o)
            local isHead = o.heading and o.heading(b)
            if b.kind ~= "box" then n = n + 1; kinds[b.kind] = (kinds[b.kind] or 0) + 1 end
            local any = false
            for side, g in pairs(sides) do
                local words = side .. " " .. n1(g.d / scale) .. " (" .. n1(g.d) .. " dots) " .. b.kind .. " \"" .. b.words .. "\" at " .. rectWords(b)
                if b.kind == "box" then if g.d < limit - 0.01 then boxes = boxes + 1 end
                elseif isHead then if not head or g.d < head.d then head = { d = g.d, words = words } end
                else
                    any = true
                    if not least or g.d < least.d then least = { d = g.d, words = words } end
                    if g.d < limit - 0.01 then bad[#bad + 1] = words end
                end
            end
            if any then judged = judged + 1 end
        end
    end
    local k = {}
    for name, c in pairs(kinds) do k[#k + 1] = c .. " " .. name end
    table.sort(k)
    local count = n .. " controls (" .. table.concat(k, ", ") .. "), " .. #lines .. " lines drawn, " .. judged .. " controls with one beside them"
    if head then say("NOTE lines, " .. label .. ": the heading row, by design 5 over and 5 under, its least: " .. head.words) end
    if boxes > 0 then say("NOTE lines, " .. label .. ": " .. boxes .. " small framed boxes that are no control of the library stand closer than 6 units to a line (not judged)") end
    if o.want then
        local got = kinds[o.want[1]] or 0
        check(got >= o.want[2], "lines, " .. label .. ": the measure sees its controls", got .. " of kind " .. o.want[1] .. ", " .. o.want[2] .. " wanted; " .. count)
    end
    if judged == 0 then Q.skip("lines, " .. label, "no line is drawn within 40 units of a control; " .. count); return end
    table.sort(bad)
    local more = #bad
    while #bad > 8 do bad[#bad] = nil end
    check(more == 0, "lines, " .. label .. ": every control stands 6 units or more clear of the lines beside it",
        count .. "; the least: " .. least.words .. (more > 0 and "; " .. more .. " too close: " .. table.concat(bad, "; ") or ""))
end

-- ===================================================================== lists, menus, pictures
function H.asList(inv)
    local md = p:getModData()
    md.ZeD_GridViews = md.ZeD_GridViews or {}
    local key = IR.containerKey(inv, p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (md.ZeD_GridViews[key] == nil) and NIL or md.ZeD_GridViews[key] end
    IR.setGridKey(key, false, p)
end
function H.reread() local cw, ww = RT.cw(), RT.ww(); if cw then cw._containerTimer = 30 end; if ww then ww._containerTimer = 30 end end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    if w._updateDrawer then w._updateDrawer(c) end
end
function H.vis(o)
    local v = false
    if o then pcall(function() v = o:isReallyVisible() end) end
    return v
end
-- the drawer has stopped growing (its drawn width the same five looks running)
function H.settled(w)
    local e = w and w._drawerEffW
    if e ~= S.effW then S.effW, S.effN = e, 0; return false end
    S.effN = (S.effN or 0) + 1
    return S.effN >= 5
end
function H.shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_gaps_" .. name .. ".png") end)
    step(45, function() end)
end
function H.menu() local v = getPlayerContextMenu(pn); return v and v._zedMenu or nil end
function H.menuUp() local m = H.menu(); return m ~= nil and m._ctx ~= nil and m._ctx.open and true or false end
function H.menuAway()
    local m, W = H.menu(), ZeD.WindowMenu and ZeD.WindowMenu.current
    if m and m._ctx and m._ctx.open then m:close() end
    if W and W._ctx and W._ctx.open then W:close() end
end
function H.rectOf(e) return { x = e:getAbsoluteX(), y = e:getAbsoluteY(), w = e:getWidth(), h = e:getHeight() } end

-- ===================================================================== the item's card
local ROW = { "fav", "protect", "unwanted", "zedmark" }                       -- the marks, left to right
local KEYS = { "fav", "protect", "unwanted", "zedmark", "MAIN", "MORE" }
local TOGGLE = { fav = 1, protect = 2, unwanted = 3 }
local WORD = { fav = "the star", protect = "the mark that keeps it out of recipes", unwanted = "the junk mark", zedmark = "the fourth mark (the flag)", MORE = "More" }
local KIND = {
    half = { name = "the half card", zone = "charItemCard", pre = "", main = "Equip" },
    wide = { name = "the wide card", zone = "charTabContent", pre = "equipcard:", main = "Unequip" },
}
function H.word(k, key) return key == "MAIN" and KIND[k].main or WORD[key] end
function H.card(k)
    local w = RT.cw()
    local c = nil
    if w then if k == "half" then c = w._itemCard else c = w._drawerPanel and w._drawerPanel._equipCard end end
    if c and c.item ~= nil and c.item == S.it and H.vis(c) then return c end
    return nil
end
function H.ready(k)
    local c = H.card(k)
    local there = c ~= nil and c._backBarRects ~= nil and c.toggleRects ~= nil and c.toggleRects[1] ~= nil and H.verb(c, "MORE") ~= nil
    return H.settled(RT.cw()) and there
end
function H.cardWords(k)
    local w, c = RT.cw(), H.card(k)
    return "tab " .. tostring(w and w._activeTab) .. ", drawer " .. n0(w and w._drawerEffW) .. ", card " .. (c and rectWords(H.rectOf(c)) or "none")
end
-- a button of the top bar: its box on the card, its place in the row, its id
function H.verb(c, key)
    for i, v in ipairs(c._lastHeaderVerbs or {}) do
        local r = c._backBarRects and c._backBarRects.verbs and c._backBarRects.verbs[i]
        if r and r.x and ((key == "MORE" and v.isMore) or (key == "MAIN" and v.primary)) then return r, i, tostring(v.id or v.label) end
    end
    return nil
end
-- a control's box on the screen, from the card's own hit places
function H.ctl(k, key)
    local c = H.card(k)
    if not c then return nil, "the card is not up" end
    local r = nil
    if key == "MAIN" or key == "MORE" then
        local q = H.verb(c, key)
        if q then r = { x = c:getAbsoluteX() + q.x, y = c:getAbsoluteY() + q.y, w = q.w, h = q.h } end
    elseif TOGGLE[key] then r = c.toggleRects and c.toggleRects[TOGGLE[key]]
    else r = c._markRects and c._markRects[key] end
    if r and r.x and r.w and r.w > 0 then return r end
    return nil, "the card draws no such control"
end
function H.ctlMid(k, key)
    local r, why = H.ctl(k, key)
    if not r then return nil, nil, why end
    return H.midOf(r)
end
function H.markOn(it, key)
    if TOGGLE[key] then return ZeD.ActionStrip.getState(it, key, pn) == true end
    return ZeD.ItemMarks ~= nil and ZeD.ItemMarks.allMine(p, { it }) == true
end
function H.marks(it)
    local t = {}
    for i, key in ipairs(ROW) do t[i] = H.markOn(it, key) and "1" or "0" end
    return table.concat(t)
end
-- (a mark can be the kind's and not this one thing's: each goes back as it was)
function H.marksBack()
    if not (S.it and S.marks0) then return end
    for i, key in ipairs(ROW) do
        local was = string.sub(S.marks0, i, i) == "1"
        if H.markOn(S.it, key) ~= was then
            if TOGGLE[key] then ZeD.ActionStrip.setState(S.it, key, was, pn) else ZeD.ItemMarks.toggle(p, { S.it }) end
        end
    end
end
-- what the card's buttons, its name and its X would do is written down and not done
function H.standIn(k)
    local c = H.card(k)
    S.calls, S.stood = {}, { c = c, back = rawget(c, "onBackClick") }
    c._dispatchHeaderVerb = function(_, label) S.calls[#S.calls + 1] = tostring(label) end
    c._startRename = function() S.calls[#S.calls + 1] = "the name (rename)" end
    c.onBackClick = function() S.calls[#S.calls + 1] = "the X" end
end
function H.standOut()
    if not S.stood then return end
    local c = S.stood.c
    c._dispatchHeaderVerb, c._startRename, c.onBackClick = nil, nil, S.stood.back
    S.stood = nil
end
function H.give(hand)
    S.it = RT.give("Base.Hammer")
    if not need(S.it ~= nil, "a hammer to look at") then return end
    S.marks0 = H.marks(S.it)
    if hand then p:setPrimaryHandItem(S.it) end
    H.reread()
end
function H.openHalf()
    step(1, function() H.give(false) end)
    step(30, function()
        local w = RT.cw()
        local c = w._mainContent
        c._selectedItems, c._lastClickedItem = { [S.it] = true }, S.it
        w._updateDrawer(c)
    end)
    waitFor(5, 900, function() return H.ready("half") end, function(ok)
        if not need(ok, "the hammer's card opens beside the list", H.cardWords("half")) then return end
        local c = H.card("half")
        need(c:getWidth() < ZeD.T.px(320), "it is the half card", n0(c:getWidth() / ZeD.T.scale) .. " units wide")
    end)
end
function H.slotZone()
    local w = RT.cw()
    for _, z in ipairs(w and w._equipSlotZones or {}) do
        if z.item == S.it and z.y >= 0 and z.y + z.h <= w._drawerPanel:getHeight() then return z end
    end
    return nil
end
-- the hammer's box, in sight or not
function H.handZone()
    for _, z in ipairs(RT.cw() and RT.cw()._equipSlotZones or {}) do if z.item == S.it then return z end end
    return nil
end
function H.openWide(pad)
    step(1, function() H.give(true); RT.charTab("equip") end)
    waitFor(20, 900, function()
        local w = RT.cw()
        if w._activeTab ~= "equip" or not H.settled(w) then return false end
        if H.slotZone() ~= nil then return true end
        -- (the hands' boxes stand under the figure: in a low window the tab has to be scrolled to them)
        local z = H.handZone()
        if z then w._drawerPanel:onMouseWheel(z.y < 0 and -1 or 1) end
        return false
    end, function(ok)
        local z = H.handZone()
        need(ok, "the hammer in his hand has its place on the Equip tab", "tab " .. tostring(RT.cw()._activeTab) .. ", " .. #(RT.cw()._equipSlotZones or {}) .. " slots, the hammer's "
            .. (z and ("at " .. n0(z.y) .. " to " .. n0(z.y + z.h) .. " of " .. n0(RT.cw()._drawerPanel:getHeight())) or "not among them"))
    end)
    if pad then
        H.focusOn(RT.cw, "charTabContent", function(e) return e.item == S.it end, "the hammer's slot")
        H.button("A")
    else
        H.click("the hammer's slot", function()
            local z = H.slotZone()
            if not z then return nil, nil, "its place is gone" end
            return H.zoneMid(RT.cw()._drawerPanel, z)
        end)
    end
    waitFor(5, 900, function() return H.ready("wide") end, function(ok)
        if not need(ok, "its card opens on the Equip tab", H.cardWords("wide") .. ", selected " .. tostring(RT.cw()._equipSelected)) then return end
        local c = H.card("wide")
        need(c:getWidth() >= ZeD.T.px(320), "it is the wide card", n0(c:getWidth() / ZeD.T.scale) .. " units wide")
    end)
end
function H.cardGap(k)
    H.gap(KIND[k].name, function()
        local c = H.card(k)
        if not c then return nil end
        local more = c._sb and c._sb.visible
        local most = more and math.max(0, (c._contentH or 0) - c:viewH()) or 0
        -- (the wide card's top bar is a heading row, 5 over and 5 under its buttons by T.stripH; the half card's smaller buttons stand 7 clear)
        local back, top = c._backBarRects and c._backBarRects.back, c:getAbsoluteY()
        return { root = RT.cw(), rect = H.rectOf(c), clips = { c }, atTop = (c._scrollPixels or 0) <= 0.5, atEnd = (c._scrollPixels or 0) >= most - 0.5,
            want = { "chip", ZeD.ItemMarks and 4 or 3 }, heading = k == "wide" and function(b) return back ~= nil and near(b.y - top, back.y, 2) end or nil }
    end)
end
-- the first and the last dot of each control, then one dot outside on each side
local DOTS = {
    { "the first dot (left, top)", true, function(x0, y0, x1, y1) return x0, y0 end },
    { "the last dot (right, bottom)", true, function(x0, y0, x1, y1) return x1, y1 end },
    { "one dot left of it", false, function(x0, y0, x1, y1) return x0 - 1, math.floor((y0 + y1) / 2) end },
    { "one dot right of it", false, function(x0, y0, x1, y1) return x1 + 1, math.floor((y0 + y1) / 2) end },
    { "one dot over it", false, function(x0, y0, x1, y1) return math.floor((x0 + x1) / 2), y0 - 1 end },
    { "one dot under it", false, function(x0, y0, x1, y1) return math.floor((x0 + x1) / 2), y1 + 1 end },
}
function H.edges(k)
    step(1, function() H.standIn(k) end)
    for ki, key in ipairs(KEYS) do
        Q.step(1, function()
            S.off = not S.ok
            if S.off then return end
            local r, why = H.ctl(k, key)
            if r then S.e = { bad = {}, n = 0, r = { x = r.x, y = r.y, w = r.w, h = r.h } }; return end
            S.off = true
            if key == "zedmark" and not ZeD.ItemMarks then Q.skip("the fourth mark on " .. KIND[k].name, "the Mark is 1.2's: this build draws three")
            else check(false, "punch 351 point 1, " .. KIND[k].name .. ": " .. H.word(k, key) .. " is on it", why) end
        end)
        for _, d in ipairs(DOTS) do
            H.toDot(KIND[k].name .. ", " .. H.word(k, key) .. ", " .. d[1], function()
                local r, why = H.ctl(k, key)
                if not r then return nil, nil, why end
                return d[3](H.dots(r))
            end)
            step(1, function() S.e.marks, S.e.calls = H.marks(S.it), #S.calls end)
            H.down()
            H.up()
            step(3, function()
                local marks, got, want = H.marks(S.it), {}, S.e.marks
                for i = S.e.calls + 1, #S.calls do got[#got + 1] = S.calls[i] end
                local wantCall = nil
                if d[2] then
                    if key == "MAIN" or key == "MORE" then local c = H.card(k); wantCall = c and select(3, H.verb(c, key)) or "?"
                    else want = string.sub(want, 1, ki - 1) .. (string.sub(want, ki, ki) == "1" and "0" or "1") .. string.sub(want, ki + 1) end
                end
                S.e.n = S.e.n + 1
                if marks ~= want or #got ~= (wantCall and 1 or 0) or (wantCall and got[1] ~= wantCall) or getMouseX() ~= S.wx or getMouseY() ~= S.wy then
                    S.e.bad[#S.e.bad + 1] = d[1] .. " at " .. n0(S.wx) .. "," .. n0(S.wy) .. ": marks " .. S.e.marks .. " to " .. marks .. ", pressed " .. (#got > 0 and table.concat(got, "+") or "nothing")
                        .. ((getMouseX() ~= S.wx or getMouseY() ~= S.wy) and " (" .. H.pointer() .. ")" or "")
                end
            end)
        end
        step(1, function()
            check(#S.e.bad == 0 and S.e.n == #DOTS, "punch 351 point 1, " .. KIND[k].name .. ": " .. H.word(k, key) .. " works on its first and its last dot, one dot outside does nothing",
                rectWords(S.e.r) .. ", " .. S.e.n .. " clicks" .. (#S.e.bad > 0 and "; " .. table.concat(S.e.bad, "; ") or ""))
        end)
    end
    Q.step(1, function() S.off = false; H.standOut(); H.marksBack() end)
end
-- More, then the main button, pressed for real; press(key) queues the press
function H.forReal(k, by, press, after)
    press("MORE")
    waitFor(1, 400, H.menuUp, function(ok) check(ok, "punch 351 point 1, " .. KIND[k].name .. ", " .. by .. ": More opens the item's menu", ok and "it is up" or "no menu") end)
    step(10, function() H.menuAway() end)
    step(20, function() end)
    if after then after() end
    press("MAIN")
    waitFor(1, 900, function() return (p:getPrimaryHandItem() == S.it) == (k == "half") end, function(ok)
        local h = p:getPrimaryHandItem()
        check(ok, "punch 351 point 1, " .. KIND[k].name .. ", " .. by .. ": " .. KIND[k].main .. (k == "half" and " puts the hammer in his hand" or " takes the hammer out of his hand"),
            "in the hand: " .. tostring(h and h:getFullType()))
    end)
    step(20, function() end)
end
-- the controller's stops of the card: which are its own, and where each stands down the card (what scrolls by its place in the whole body)
function H.raw(k, id) return string.sub(tostring(id), #KIND[k].pre + 1) end
function H.mine(k) return function(id) return KIND[k].pre == "" or string.find(tostring(id), KIND[k].pre, 1, true) == 1 end end
function H.scrollOf(k) local c = H.card(k); return c and c._scrollPixels or 0 end
function H.place(k)
    return function(f)
        local id = H.raw(k, f.id)
        if string.find(id, "verb_", 1, true) == 1 then return f.y + 1000000 end
        if string.find(id, "hverb_", 1, true) == 1 or string.find(id, "toggle_", 1, true) == 1 or id == "name_row" or id == "back" then return f.y end
        return f.y + H.scrollOf(k)
    end
end
function H.verbStop(k, key)
    return function(e)
        local c = H.card(k)
        local _, i = nil, nil
        if c then _, i = H.verb(c, key) end
        return i ~= nil and e.id == KIND[k].pre .. "hverb_" .. i
    end
end
-- right along one row of the card from its first stop, A on each: which = "hverb_" or "toggle_"
function H.along(k, which)
    local what = which == "hverb_" and "the top bar" or "the marks"
    step(1, function()
        local t = {}
        for _, f in ipairs(F.flatElements(RT.cw())) do
            if f.zone == KIND[k].zone and H.mine(k)(f.id) and string.find(H.raw(k, f.id), which, 1, true) == 1 then t[#t + 1] = { id = f.id, x = f.x } end
        end
        table.sort(t, function(a, b) return a.x < b.x end)
        S.row, S.at, S.bad = {}, {}, {}
        for i, e in ipairs(t) do S.row[i] = e.id end
        need(#S.row >= (which == "hverb_" and 2 or 3), KIND[k].name .. ": the controller has stops on " .. what, #S.row .. " stops")
    end)
    H.focusOn(RT.cw, KIND[k].zone, function(e) return e.id == S.row[1] end, "the first of " .. what)
    for i = 1, 7 do
        Q.step(1, function() S.off = not S.ok or i > #S.row end)
        step(2, function()
            local e = F.getFocusedElement(RT.cw())
            S.at[i] = tostring(e and e.id)
            S.e = { marks = H.marks(S.it), calls = #S.calls }
        end)
        H.button("A")
        step(3, function()
            local id = H.raw(k, S.at[i])
            local marks, call = H.marks(S.it), S.calls[#S.calls]
            local good = false
            if which == "hverb_" then
                local v = H.card(k) and H.card(k)._lastHeaderVerbs[tonumber(string.sub(id, 7)) or 0]
                good = v ~= nil and #S.calls == S.e.calls + 1 and call == tostring(v.id or v.label) and marks == S.e.marks
            else
                local at = 0
                for n, key in ipairs(ROW) do if id == "toggle_" .. key then at = n end end
                good = at > 0 and #S.calls == S.e.calls and marks == string.sub(S.e.marks, 1, at - 1) .. (string.sub(S.e.marks, at, at) == "1" and "0" or "1") .. string.sub(S.e.marks, at + 1)
            end
            if not good then S.bad[#S.bad + 1] = "A on " .. id .. ": marks " .. S.e.marks .. " to " .. marks .. ", pressed " .. (#S.calls > S.e.calls and tostring(call) or "nothing") end
        end)
        Q.step(1, function() S.off = not S.ok or i >= #S.row end)
        P.tapDir(step, "right")
    end
    Q.step(1, function() S.off = false end)
    step(1, function()
        local way, want = table.concat(S.at, " > "), {}
        for i, id in ipairs(S.row) do want[i] = tostring(id) end
        check(way == table.concat(want, " > ") and #S.bad == 0, "punch 351 point 1, " .. KIND[k].name .. ", controller: Right goes along " .. what .. ", each once, and A works on each",
            way .. (way ~= table.concat(want, " > ") and "; wanted " .. table.concat(want, " > ") or "") .. (#S.bad > 0 and "; " .. table.concat(S.bad, "; ") or ""))
        H.marksBack()
    end)
end
-- the wide card longer than its view and read to its foot, the controller on the X: Up takes the card back up
function H.upFromX()
    local what = "353 A5, the wide card read to its foot, controller: Up on the X takes the card back up and stays on the X (it fails on 1.1.9 and 1.2.5)"
    step(1, function() S.highWas = RT.cw():getHeight() end)
    waitFor(5, 600, function()   -- (the window is made lower, bit by bit, until the card has something to read on to)
        local c, w, least = H.card("wide"), RT.cw(), ZeD.T.minWinH or math.floor(S.highWas * 0.4)
        if not H.ready("wide") then return false end
        if c._sb and c._sb.visible and (c._contentH or 0) > c:viewH() + ZeD.T.px(12) then return true end
        if w:getHeight() > least then w:setHeight(math.max(least, math.floor(w:getHeight() * 0.85))) end
        return false
    end, function(ok)
        if ok then return end
        local c = H.card("wide")
        check(false, what .. ", set-up: the card is longer than its view in a low window", H.cardWords("wide") .. (c and ", its words " .. n0(c._contentH) .. " high in " .. n0(c:viewH()) or ""))
        S.off = true
    end)
    step(2, function()
        local c = H.card("wide")
        c._scrollPixels = c._contentH - c:viewH()
        c._sb:setScrollPos(1)
    end)
    step(10, function() end)
    H.focusOn(RT.cw, KIND.wide.zone, function(e) return e.id == KIND.wide.pre .. "back" end, "the X")
    step(2, function() S.readOn = H.scrollOf("wide") end)
    P.tapDir(step, "up")
    step(10, function()
        local z, e = F.getFocusedZone(RT.cw()), F.getFocusedElement(RT.cw())
        local now = H.scrollOf("wide")
        check(S.readOn > 4 and now < S.readOn - 1 and e ~= nil and e.id == KIND.wide.pre .. "back", what,
            "read " .. n0(S.readOn) .. " dots down, then " .. n0(now) .. "; on " .. tostring(z and z.zone) .. " " .. tostring(e and e.id))
    end)
    Q.step(1, function()
        S.off = false
        if S.highWas and RT.cw() then RT.cw():setHeight(S.highWas) end
        S.highWas = nil
    end)
    waitFor(20, 300, function() return H.ready("wide") end, function(ok) need(ok, "the card is up at its full height again", H.cardWords("wide")) end)
end
function H.padCard(k)
    step(1, function() H.standIn(k) end)
    H.focusOn(RT.cw, KIND[k].zone, H.verbStop(k, "MAIN"), KIND[k].main .. " on " .. KIND[k].name)
    H.walk({ win = RT.cw, zone = KIND[k].zone, dir = "down", mine = H.mine(k), place = H.place(k), view = function() return H.scrollOf(k) end })
    step(1, function()
        H.walkCheck("punch 351 point 1, " .. KIND[k].name .. ", controller: Down goes through every row of controls, each once, none passed over"
            .. (k == "wide" and " (353 A5: it fails on 1.1.9 and 1.2.5)" or ""))
    end)
    if k == "wide" then
        H.focusOn(RT.cw, KIND[k].zone, function(e) return e.id == KIND[k].pre .. "toggle_fav" end, "the star")
        P.tapDir(step, "up")
        step(10, function()
            local z, e = F.getFocusedZone(RT.cw()), F.getFocusedElement(RT.cw())
            local id = tostring(e and e.id)
            check(z ~= nil and z.zone == KIND[k].zone and H.mine(k)(id) and id ~= KIND[k].pre .. "toggle_fav",
                "353 A5, the wide card, controller: Up from the star goes on up the card (it fails on 1.1.9 and 1.2.5)", "on " .. tostring(z and z.zone) .. " " .. id)
        end)
    end
    if k == "wide" then H.upFromX() end
    H.along(k, "hverb_")
    H.along(k, "toggle_")
    step(1, function() H.standOut() end)
    H.forReal(k, "controller", function(key)
        H.focusOn(RT.cw, KIND[k].zone, H.verbStop(k, key), H.word(k, key))
        H.button("A")
    end, function() H.padAgain(RT.cw) end)
end

-- ===================================================================== the campfire's card
-- (plain fuel all of it and one of each, so no row stands for two things and none is one the card keeps for last; nothing that is used up
-- bit by bit, as napkins are: one press takes one napkin and the packet stays)
local FUEL = { "Base.Plank", "Base.TreeBranch2", "Base.UnusableWood", "Base.WoodenStick2", "Base.Firewood", "Base.Handle", "Base.Sheet", "Base.Twigs", "Base.Splinters",
    "Base.Pinecone", "Base.Chopsticks", "Base.TongueDepressor", "Base.CardDeck", "Base.GraphPaper", "Base.SheetPaper2", "Base.IndexCard", "Base.RippedSheets",
    "Base.DryFirestarterBlock", "Base.Money" }
function H.fire()
    local c = WW.getObjectCard(pn)
    if c and c.entry and c.entry.def and c.entry.def.id == "fire" and c.entry.t and c.entry.t.d and H.vis(c) then return c end
    return nil
end
function H.fires() return S.fireSq and CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq) or nil end
-- (minutes, from the game's own book of campfires)
function H.fuel()
    local lo = S.fireSq and SCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
    return lo and lo.fuelAmt or 0
end
function H.rows() local c = H.fire(); return c and c.entry.t.d.fuelRows or {} end
function H.fzone(fid) for _, z in ipairs(H.fire() and H.fire()._zones or {}) do if z.fid == fid then return z end end return nil end
function H.lastFid() return "fire:fuel:" .. #H.rows() end
-- the row of button z, top and foot, on the card
function H.rowOf(z)
    local h = OC.ui.pickH and OC.ui.pickH() or ZeD.T.px(26)
    local top = z.y - math.floor((h - z.h) / 2)
    return top, top + h
end
function H.whole(fid)
    local c, z = H.fire(), H.fzone(fid)
    if not (c and z) then return false, "no button " .. fid end
    local top, foot = H.rowOf(z)
    local v0, v1 = c._viewY, c._viewY + c._viewH
    return top >= v0 - 0.5 and foot <= v1 + 0.5, "row " .. fid .. " from " .. n0(top) .. " to " .. n0(foot) .. ", its button " .. n0(z.y) .. " to " .. n0(z.y + z.h)
        .. ", the list shows " .. n0(v0) .. " to " .. n0(v1) .. ", scrolled " .. n0(c._off) .. " of " .. n0((c._bodyH or 0) - c._viewH)
end
function H.openFire()
    step(1, function()
        -- everything of his own and in reach that burns is a favorite for a while: the game leaves those out of the fire's list, so the
        -- last row is one of the things given here and nothing of his is burnt
        local conts = ISInventoryPaneContextMenu.getContainers(p)
        for i = 0, conts:size() - 1 do
            local items = conts:get(i):getItems()
            for j = 0, items:size() - 1 do
                local it = items:get(j)
                if ISCampingMenu.isValidFuel(it) or ISCampingMenu.isValidTinder(it) then it:setFavorite(true); S.favs[#S.favs + 1] = it end
            end
        end
        S.mine = {}
        for _, ft in ipairs(FUEL) do local it = RT.give(ft); if it then S.mine[it] = true end end
        if not H.fires() then
            S.fireSq = S.free[1]
            SCampfireSystem.instance:addCampfire(S.fireSq)
        end
        H.reread()
    end)
    waitFor(20, 300, function() return H.fires() ~= nil and H.fires():getIsoObject() ~= nil end, function(ok)
        if not need(ok, "a campfire beside him") then return end
        local lo = H.fires()
        ISCampingMenu.onDisplayInfo(nil, p, lo:getIsoObject(), lo)
    end)
    waitFor(10, 900, function() return H.fire() ~= nil and #H.rows() >= 12 and H.settled(RT.ww()) end, function(ok)
        need(ok, "the campfire's card lists twelve kinds of fuel or more", #H.rows() .. " rows, card " .. tostring(H.fire() ~= nil))
    end)
    step(10, function()
        local c, w = H.fire(), RT.ww()
        if not c.scroll.visible then say("NOTE the list fits the card: the window is made lower"); w:setHeight(math.floor(w:getHeight() * 0.55)) end
    end)
    waitFor(20, 300, function() return H.fire() ~= nil and H.fire().scroll.visible and true or false end, function(ok)
        need(ok, "the list is longer than the card", #H.rows() .. " rows, the card " .. n0(H.fire() and H.fire():getHeight()) .. " dots high")
    end)
    step(5, function() say("the campfire's card: " .. #H.rows() .. " kinds, " .. n0(H.fire()._bodyH) .. " dots of list in " .. n0(H.fire()._viewH)) end)
end
function H.fireGap(label)
    H.gap(label, function()
        local c = H.fire()
        if not c then return nil end
        local top = c:getAbsoluteY()
        local back = H.fzone("oc:back")
        return { root = RT.ww(), rect = H.rectOf(c), clips = { c }, atTop = c.scroll.scrollPos <= 0.0005, atEnd = c.scroll.scrollPos >= 0.9995, want = { "button", 2 },
            heading = function(b) return back ~= nil and near(b.y - top, back.y, 2) end }
    end)
end
-- the last row's button pressed; the thing goes into the fire
function H.burn(what, press)
    step(1, function()
        local row = H.rows()[#H.rows()]
        S.row1, S.fuel0, S.nRows = row.item, H.fuel(), #H.rows()
        need(S.mine[row.item] == true and row.fits and not row.kept, what .. ": the last row is one of the things given", tostring(row.name) .. ", fits " .. tostring(row.fits) .. ", kept " .. tostring(row.kept))
        S.rowName = tostring(row.name)
    end)
    press()
    waitFor(2, 1800, function() return not p:getInventory():contains(S.row1) and H.fuel() > S.fuel0 + 0.001 end, function(ok)
        check(ok, what, S.rowName .. " in his things: " .. tostring(p:getInventory():contains(S.row1)) .. ", fuel " .. string.format("%.2f to %.2f minutes", S.fuel0, H.fuel()))
    end)
    waitFor(5, 1500, function() return #H.rows() == S.nRows - 1 end, function(ok) if not ok then say("NOTE the list still has " .. #H.rows() .. " rows") end end)
    step(20, function() end)
end

-- ===================================================================== the Maps tab
function H.unfolded() local w = RT.ww(); return w ~= nil and w._mapPopout ~= nil end
function H.mapPanel() local w = RT.ww(); if H.unfolded() then return w._mapPopout._contentPanel end return w and w._drawerPanel end
function H.mapReady()
    local w = RT.ww()
    local m = w and w._worldMapPanel
    return w ~= nil and H.settled(w) and w._activeTab == "maps" and #(w._mapToolZones or {}) > 0 and w._mapPopoutZone ~= nil and m ~= nil and H.vis(m) and (m._isPopoutMap == true) == H.unfolded()
end
function H.mapWords()
    local w = RT.ww()
    return "tab " .. tostring(w and w._activeTab) .. ", drawer " .. n0(w and w._drawerEffW) .. ", " .. #(w and w._mapToolZones or {}) .. " tools, no map or too dark: " .. tostring(w and w._mapBlocked)
end
function H.noteTool() for _, z in ipairs(RT.ww()._mapToolZones or {}) do if z.id == "text" then return z end end return nil end
function H.gridN() local n = 0; for _, z in ipairs(RT.ww()._mapToolZones or {}) do if z.isGrid then n = n + 1 end end return n end
function H.box() local w = RT.ww(); return w and w._mapTextEntry end
function H.mapClick(what, get)
    H.click(what, function()
        local z = get()
        if not z then return nil, nil, "it is not drawn" end
        return H.zoneMid(H.mapPanel(), z)
    end)
end
function H.mapGap(label)
    H.gap(label, function()
        local w, panel = RT.ww(), H.mapPanel()
        if not (panel and w._mapPopoutZone) then return nil end
        local top, z, te = panel:getAbsoluteY(), w._mapPopoutZone, H.box()
        local extra = {}
        if te and H.vis(te) then local r = H.rectOf(te); extra[1] = { x = r.x, y = r.y, w = r.w, h = r.h, e = te, kind = "field", words = "the note's box", field = true } end
        return { root = panel, rect = H.rectOf(panel), clips = { panel, w._worldMapPanel }, atTop = true, atEnd = true, extra = extra, want = { "icon button", #w._mapToolZones },
            heading = function(b) return near(b.y - top, z.y, 2) end }
    end)
end
function H.type(words)
    step(2, function()
        S.typed = 1
        if queueCharEvent then return end
        say("NOTE this game has no queueCharEvent: the words are set, not typed")
        H.box():setText(words)
        S.typed = #words + 1
    end)
    waitFor(3, 900, function()
        if S.typed > #words then return true end
        queueCharEvent(string.sub(words, S.typed, S.typed))
        S.typed = S.typed + 1
        return false
    end, function() end)
end
-- the tools opened, the note picked, typed and put on the map, all by the mouse; tag for the pictures
function H.mapDo(name, tag, words)
    step(1, function() RT.ww()._mapToolsExpanded, RT.ww()._mapActiveTool = false, nil end)
    H.mapClick("the arrow that opens the marks", function() return RT.ww()._mapDisclosureZone end)
    waitFor(3, 300, function() return RT.ww()._mapToolsExpanded == true and H.gridN() > 6 end, function(ok)
        check(ok, "punch 351 point 5, " .. name .. ": a click on the arrow opens the mark tools", H.gridN() .. " marks")
        need(ok, "the mark tools are open")
    end)
    H.shot(tag .. "_tools")
    H.mapGap("Maps, " .. name .. ", the mark tools open")
    H.mapClick("the note's tool", H.noteTool)
    waitFor(3, 300, function() return RT.ww()._mapActiveTool == "text" and H.vis(H.box()) end, function(ok)
        check(ok, "punch 351 point 5, " .. name .. ": a click on Aa takes the note in hand and opens its box", "in hand: " .. tostring(RT.ww()._mapActiveTool))
        need(ok, "the note's box is open")
    end)
    step(20, function() S.te0 = S.te0 or H.box():getText() end)
    H.click("the note's box", function() return H.midOf(H.rectOf(H.box())) end)
    waitFor(1, 200, function() return H.box():isFocused() end, function(ok)
        check(ok, "punch 351 point 5, " .. name .. ": a click in the note's box puts the cursor in it", rectWords(H.rectOf(H.box())))
        if not ok then H.box():focus() end
        H.box():setText("")
    end)
    H.type(words)
    waitFor(3, 300, function() return H.box():getText() == words end, function(ok)
        check(ok, "punch 351 point 5, " .. name .. ": the words typed stand in the box", tostring(H.box():getText()))
    end)
    H.shot(tag .. "_note")
    H.mapGap("Maps, " .. name .. ", the note's box open")
    step(1, function() S.words = ZeD.MapsTab.noteWords(RT.ww()); S.notes[#S.notes + 1] = S.words; S.marksN = ZeD.MapNotes.count() end)
    H.click("a place on the map", function()
        local m = RT.ww()._worldMapPanel
        return m:getAbsoluteX() + math.floor(m:getWidth() * 0.3), m:getAbsoluteY() + math.floor(m:getHeight() * 0.62)
    end)
    waitFor(3, 300, function() return ZeD.MapNotes.findByText(S.words) ~= nil end, function(ok)
        check(ok and S.words == words and ZeD.MapNotes.count() == S.marksN + 1, "punch 351 point 5, " .. name .. ": a click on the map puts the note there, one of it",
            "\"" .. tostring(S.words) .. "\", marks " .. S.marksN .. " to " .. ZeD.MapNotes.count())
    end)
    H.shot(tag .. "_placed")
    step(1, function() H.notesAway() end)
    H.mapClick("the note's tool again", H.noteTool)
    step(10, function() check(RT.ww()._mapActiveTool == nil, "punch 351 point 5, " .. name .. ": a second click on Aa puts the note away", "in hand: " .. tostring(RT.ww()._mapActiveTool)) end)
end
function H.notesAway()
    local N = ZeD.MapNotes
    for _, words in ipairs(S.notes) do
        for _ = 1, 3 do
            local sym, api = N.findByText(words)
            if sym then N.remove(sym, api) end
        end
    end
    S.notes = {}
end
function H.mapAway()
    local w = RT.ww()
    if not (w and S.map) then return end
    H.notesAway()
    local te = H.box()
    if te then pcall(function() te:unfocus() end); if S.te0 then te:setText(S.te0) end end
    if w._mapPopout then ZeD.MapsTab.closePopout(w, true) end
    te = H.box()
    if te and S.te0 then te:setText(S.te0) end
    S.te0 = nil
    w._mapToolsExpanded, w._mapActiveTool, w._mapActiveColor, w._mapNoteWords = S.map.open, nil, S.map.color, S.map.words
end

-- ===================================================================== a part of the test, from a clean start
function H.tidy()
    S.off = false
    if S.held.L then S.held.L = nil; H.post("UP L") end
    if #G.saved > 0 then G.remove() end
    H.padOff()
    H.menuAway()
    H.standOut()
    H.marksBack()
    S.it, S.marks0 = nil, nil
    H.mapAway()
    local ww = RT.ww()
    if S.cap and ww then ww._maxWinW, S.cap = S.cap.v, nil end
    ISTimedActionQueue.clear(p)
    if not S.started then return end
    RT.pairOpen()
    WW.closeObjectCard(pn)
    for _, w in ipairs({ RT.cw(), RT.ww() }) do H.clear(w) end
    CW.closeColumns(RT.cw())
    WW.closeColumns(RT.ww())
    RT.cw()._equipSelected = nil
    RT.charTab("loot")
    RT.worldTab("loot")
    p:setPrimaryHandItem(S.handP)
    p:setSecondaryHandItem(S.handS)
    RT.takeBack()
    for _, it in ipairs(S.favs) do it:setFavorite(false) end
    S.favs = {}
    ZEDQA_LAYOUT_DEFAULT(nil)
    H.reread()
end
function H.part(name, mouse)
    Q.step(3, function()
        H.tidy()
        S.ok, S.name = not S.dead, name
        if S.ok and mouse and not S.mouse then S.ok = false; Q.skip(name, "no posted mouse: key_post.ps1 does not run beside this game") end
        if S.ok then say("part: " .. name) end
    end)
    Q.step(60, function() end)
end

-- ===================================================================== set-up
Q.step(5, function()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    ZEDQA_HOME("fx_gaps")
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.inst = p:isTimedActionInstantCheat()
    S.handP, S.handS = p:getPrimaryHandItem(), p:getSecondaryHandItem()
    S.tod = getGameTime():getTimeOfDay()
    local md = p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.name = "the test"
    S.ok = true
end)
waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and cw._mainContent ~= nil and ww._mainContent ~= nil and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0
end, function(ok)
    if not need(ok, "both windows are open") then S.dead = true; return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    Det.setLockedMode("kbm")
    p:setTimedActionInstantCheat(true)
    S.near = ZeD.NearbyLoot.on()
    if S.near then ZeD.Settings.setNearbyLoot(false) end
    S.started = true
    H.asList(p:getInventory())
    getGameTime():setTimeOfDay(12)   -- (at night the map is too dark to read)
    local w = RT.ww()
    S.map = { open = w._mapToolsExpanded, color = w._mapActiveColor, words = w._mapNoteWords }
    local x, y, z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    S.free = {}
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and q:isFree(false) then S.free[#S.free + 1] = q end
    end
    if not need(#S.free >= 1, "a free square beside him", #S.free .. " free") then S.dead = true end
    say("screen " .. core:getScreenWidth() .. "x" .. core:getScreenHeight() .. ", scale " .. tostring(ZeD.T.scale) .. ", text " .. tostring(ZeD.currentSize)
        .. ", the 6 units are " .. math.floor(6 * (ZeD.T.scale or 1) + 0.001) .. " dots, the fourth mark " .. tostring(ZeD.ItemMarks ~= nil))
end)
-- is the posted mouse there at all? (ten seconds: key_post.ps1 looks for the game's window every few of them)
step(20, function()
    S.mx, S.my = math.floor(core:getScreenWidth() / 2), math.floor(core:getScreenHeight() / 3)
    H.post("MOVE")
end)
Q.waitFor(1, 900, function() return S.dead or H.there() end, function(ok)
    S.mouse = ok and not S.dead
    if not S.dead then
        check(S.mouse, "the posted mouse reaches this game (key_post.ps1 is not beside the game: start it with pwsh -File key_post.ps1 -Minutes 25)", H.pointer())
    end
end)

-- ===================================================================== point 1: the item's card
function H.byMouse(k)
    return function(key) H.click(H.word(k, key) .. " on " .. KIND[k].name, function() return H.ctlMid(k, key) end) end
end
H.part("punch 351 point 1, the half card, mouse", true)
H.openHalf()
H.shot("01_half_card")
H.cardGap("half")
H.edges("half")
H.forReal("half", "mouse", H.byMouse("half"))
H.shot("02_half_card_equipped")

H.part("punch 351 point 1, the half card, controller", false)
H.padOn(RT.cw)
H.openHalf()
H.padCard("half")

H.part("punch 351 point 1, the wide card, mouse", true)
H.openWide(false)
H.shot("03_wide_card")
H.cardGap("wide")
H.edges("wide")
H.forReal("wide", "mouse", H.byMouse("wide"))

H.part("punch 351 point 1, the wide card, controller", false)
H.padOn(RT.cw)
H.openWide(true)
H.padCard("wide")

-- ===================================================================== point 2: a list longer than its card
H.part("punch 351 point 2, the campfire, mouse", true)
H.openFire()
H.shot("04_fire_top")
H.fireGap("the campfire's card, the list at its top")
H.go("the middle of the list", function()
    local c = H.fire()
    return c:getAbsoluteX() + math.floor(c:getWidth() / 3), c:getAbsoluteY() + c._viewY + math.floor(c._viewH / 2)
end)
step(5, function()
    local c = H.fire()
    local was = c.onMouseWheel
    S.wh = { n = 0, got = 0, at = 0, c = c, pos = c.scroll.scrollPos }
    c.onMouseWheel = function(self, del) S.wh.got = S.wh.got + 1; return was(self, del) end
end)
-- a notch at a time, as a hand turns it, until the bar is at its end
waitFor(1, 9000, function()
    local now, c = getTimestampMs(), H.fire()
    if not c then return true end
    if now - S.wh.at < 300 then return false end
    if c.scroll.scrollPos >= 0.9995 or S.wh.n >= 90 then return true end
    S.wh.n, S.wh.at = S.wh.n + 1, now
    H.post("WHEEL -1")
    return false
end, function()
    S.wh.c.onMouseWheel = nil
    local c = H.fire()
    local ok, words = false, "the card is gone"
    if c then ok, words = H.whole(H.lastFid()) end
    local turned = c ~= nil and c.scroll.scrollPos >= 0.9995
    check(turned, "punch 351 point 2: the wheel takes the list to its end", S.wh.n .. " notches posted, " .. S.wh.got .. " came to the card, the bar at " .. tostring(c and c.scroll.scrollPos))
    check(turned and ok, "punch 351 point 2, wheel: the last row is whole, its line and all", words)
    if c and not turned then c.scroll:setScrollPos(1) end
end)
H.shot("05_fire_end")
H.fireGap("the campfire's card, the list at its end")
H.burn("punch 351 point 2, mouse: the last row's button puts its fuel in the fire", function()
    H.click("the last row's button", function()
        local z = H.fzone(H.lastFid())
        if not z then return nil, nil, "it is not drawn" end
        return H.zoneMid(H.fire(), z)
    end)
end)
step(5, function() H.fire().scroll:setScrollPos(1) end)
step(10, function() end)
H.burn("punch 351 point 2, mouse: so does the last dot of the button, right and bottom", function()
    H.toDot("the last dot of the last row's button", function()
        local c, z = H.fire(), H.fzone(H.lastFid())
        if not z then return nil, nil, "it is not drawn" end
        local _, _, x1, y1 = H.dots({ x = c:getAbsoluteX() + z.x, y = c:getAbsoluteY() + z.y, w = z.w, h = z.h })
        return x1, y1
    end)
    H.down()
    H.up()
end)

H.part("punch 351 point 2, the campfire, controller", false)
H.openFire()
H.padOn(RT.ww)
step(5, function()
    -- (the topmost stop of the card, and of two side by side the left one)
    local best = nil
    for _, f in ipairs(F.flatElements(RT.ww())) do
        if f.zone == "worldItemCard" and f.id ~= nil and (not best or f.y < best.y - 2 or (near(f.y, best.y, 2) and f.x < best.x)) then best = { id = f.id, x = f.x, y = f.y } end
    end
    S.first = best and best.id
    need(S.first ~= nil, "the card has stops for the controller")
    S.lastRow = H.lastFid()
end)
H.focusOn(RT.ww, "worldItemCard", function(e) return e.id == S.first end, "the top of the campfire's card")
H.walk({ win = RT.ww, zone = "worldItemCard", dir = "down", mine = function() return true end,
    place = function(f) return f.y + ((f.el and f.el.zone and f.el.zone.foot) and 1000000 or 0) end,
    view = function() local c = H.fire(); return c and c.scroll.scrollPos or 0 end,
    stop = function(id) return id == S.lastRow end })
step(1, function()
    H.walkCheck("punch 351 point 2, controller: Down goes through the campfire's list, each row once, none passed over", true)
    check(S.w.last == S.lastRow, "punch 351 point 2, controller: it comes to the last row", "on " .. tostring(S.w.last) .. ", the last is " .. S.lastRow)
    need(S.w.last == S.lastRow, "the controller is on the last row")
end)
step(20, function()
    local ok, words = H.whole(S.lastRow)
    check(ok, "punch 351 point 2, D-pad: the last row is whole, its line and all", words)
end)
H.shot("06_fire_controller")
H.burn("punch 351 point 2, controller: A on the last row puts its fuel in the fire", function() H.button("A") end)

-- ===================================================================== point 5: Maps
for _, M in ipairs({ { name = "full card width", tag = "07_maps_full_card", words = "Gap note one" }, { name = "half width", tag = "08_maps_half", words = "Gap note two", half = true },
        { name = "full view", tag = "09_maps_full_view", words = "Gap note three", view = true } }) do
    H.part("punch 351 point 5, Maps at " .. M.name, true)
    step(1, function()
        need(RT.give("Base.Pencil") ~= nil, "a pencil")
        if M.half then S.cap = { v = RT.ww()._maxWinW }; RT.ww()._maxWinW = ZeD.T.px(620) end
        WW.openTab(pn, "maps")
    end)
    waitFor(20, 1500, H.mapReady, function(ok)
        if not need(ok, "the Maps tab shows its map and its tools", H.mapWords()) then return end
        if M.view then return end
        local u = RT.ww()._drawerEffW / ZeD.T.scale
        need(near(u, M.half and 220 or 480, 3), "its card is at " .. M.name, n0(u) .. " units")
    end)
    if M.view then
        H.mapClick("Full view", function() return RT.ww()._mapPopoutZone end)
        waitFor(10, 900, function() return H.unfolded() and H.mapReady() end, function(ok)
            check(ok, "punch 351 point 5: a click on Full view opens the map in its own window", H.mapWords())
            need(ok, "the map is in full view")
        end)
        step(30, function() end)
    end
    H.mapDo(M.name, M.tag, M.words)
    if M.view then
        H.mapClick("the button that folds it back", function() return RT.ww()._mapPopoutZone end)
        waitFor(5, 300, function() return not H.unfolded() end, function(ok) check(ok, "punch 351 point 5, full view: a click on the same button folds it back", "still open: " .. tostring(not ok)) end)
    end
end

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    H.tidy()
    print("ZEDQA MOUSE FREE")
end)
Q.step(30, function()
    local lo = S.fireSq and SCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
    if lo then SCampfireSystem.instance:removeCampfire(lo) end
    local md = p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.near then ZeD.Settings.setNearbyLoot(true) end
    if S.inst ~= nil then p:setTimedActionInstantCheat(S.inst) end
    if S.tod then getGameTime():setTimeOfDay(S.tod) end
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
end)
Q.step(40, function()
    H.reread()
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_gaps") end
end)
Q.step(40, function()
    check(JoypadState.players[1] == nil and not H.menuUp() and p:getPrimaryHandItem() == S.handP and #G.saved == 0 and not (RT.ww() and RT.ww()._mapPopout) and H.fires() == nil,
        "put back: no controller, no menu, his own hands, the draw calls the mod's own, the map folded, no campfire", "controller " .. tostring(JoypadState.players[1] ~= nil) .. ", draw calls " .. #G.saved)
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
