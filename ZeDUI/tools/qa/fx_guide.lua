-- ZeDUI/tools/qa/fx_guide.lua  (Dec 22 2026, QA; tag fx_guide): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- Today's fixes of the survival guide, the photo studio, Hair and beard, the mail and the Ranch page, and today's two newest
-- changes: panels at rest that play their last drawing back, and clicks that reach a window under a see-through layer.
--   A  panels at rest (1.2 only: DrawTape.lua's DT.still): the belt, both tab strips, both container strips and the
--      controller's help line are drawn for real a few times a second, still take each click, and show each change in time.
--      Findings still-1 and still-2 (not mended when this was written: they fail until they are).
--   B  the see-through layer (ZeD_Window:pointerOn): c10-B3 and c16-B1 again, and findings click-1 and click-2 (not mended yet).
--   C  the studio and the guide: c39-B2, c40-S1, c40-S2, c40-B2.
--   D  Hair and beard: c28-B3, c28-S4 and finding guide-1 (not mended yet).
--   E  mail, one zone rule, the kept server notes, whose a function is: c30-S7, c30-B1, c30-B3, c30-B4, c22-B3, c25-B6, c39-S1.
--      These need a server in play, so the functions are asked with stand-ins. No file is read or written.
--   F  the Ranch page with two zones of one name: c01-B2. (On the stable line Check zone is not mended: that check fails there.)
-- It puts back: the hands, each thing given, the crate, the generator, the zones and the hen, the hair, the pins, the sort,
-- the theme and text size, the ammo option, the input mode, the pointer, the speed and the windows' places.
if not RT then error("fx_guide: rt_kit.lua first") end
local Q = RT.make("fx_guide")
Q.maxMs = 280000   -- (then the put-back: five minutes in all)
Q.maySkip = { "still panels at rest",   -- 1.2 only: the stable line draws these panels on every redraw
              "click by the engine" }   -- the game's own click could not be called from Lua: the tab is not pressed under a layer
local S = { pn = RT.pn, sw = {}, real = {}, c0 = {} }   -- everything the steps share
local H = {}                                            -- the helpers

-- ===================================================================== helpers: steps
function H.no() return false end
function H.fac() local R = ZeD.Refresh; return R and R.factor and R.factor() or 1 end   -- (performance mode stretches the clocks)
function H.now() return getTimestampMs() end
-- a set-up that failed is a failing check, and its part goes no further
function H.need(ok, words, detail)
    if not ok then Q.check(false, words, detail) end
    return ok and true or false
end
-- steps that run only while S[flag] holds
function H.part(flag)
    local P = {}
    function P.step(n, fn) Q.step(n, function() if S[flag] then fn() end end) end
    function P.wait(n, max, cond, fn)
        Q.waitFor(n, max, function() return not S[flag] or cond() end, function(ok) if S[flag] then fn(ok) end end)
    end
    function P.ms(ms)
        local st = {}
        P.wait(1, math.floor(ms / 3) + 900, function() st.t = st.t or H.now(); return H.now() - st.t >= ms end, function() end)
    end
    -- begin() at one redraw, over(redraws, ms) once the time is past
    function P.count(ms, begin, over)
        local st = {}
        P.wait(1, math.floor(ms / 3) + 900, function()
            local t = H.now()
            if not st.t then st.t, st.n = t, 0; begin(); return false end
            st.n = st.n + 1
            return t - st.t >= ms
        end, function() over(st.n or 0, H.now() - (st.t or 0)) end)
    end
    -- change() at one redraw, then the wait until look() says it shows: a check with the time it took
    function P.shows(words, limit, change, look, max)
        local st = {}
        P.step(1, function() st.go = change(); st.t = H.now() end)
        P.wait(1, max or 300, function() return not st.go or look() end, function(ok)
            local ms = H.now() - (st.t or 0)
            Q.check(st.go and ok and ms <= limit * H.fac(), words,
                (not st.go and "the change could not be made") or (ok and ("after " .. ms .. " ms, at most " .. limit * H.fac())) or ("not in " .. ms .. " ms"))
        end)
    end
    return P
end

-- ===================================================================== helpers: stand-ins, each put back by its name
-- own: the field is the table's own (its old value goes back); else it is its class's (nil goes back)
function H.unstand(name)
    local e = S.sw[name]
    if not e then return end
    S.sw[name] = nil
    e.t[e.k] = e.was
end
function H.stand(name, t, k, fn, own)
    H.unstand(name)
    local was = nil
    if own then was = t[k] end
    S.sw[name] = { t = t, k = k, was = was }
    t[k] = fn
end
function H.unstandAll()
    local l = {}
    for n in pairs(S.sw) do l[#l + 1] = n end
    for _, n in ipairs(l) do H.unstand(n) end
end
-- the pointer and the left button the mod's Lua reads
function H.mouseOn(x, y)
    S.mx, S.my = x, y
    if S.mouseWas then return end
    S.mdown = false
    local was = { getMouseX, getMouseY, isMouseButtonDown }
    S.mouseWas = was
    getMouseX = function() return S.mx end
    getMouseY = function() return S.my end
    isMouseButtonDown = function(b) if b == 0 then return S.mdown end; return was[3](b) end
end
function H.mouseOff()
    local was = S.mouseWas
    if was then getMouseX, getMouseY, isMouseButtonDown = was[1], was[2], was[3] end
    S.mouseWas, S.mdown = nil, false
end

-- ===================================================================== helpers: windows, zones, things
function H.cc() local w = RT.cw(); return w and w._mainContent end
-- (a side with no pin rolls up two seconds after the pointer leaves it)
function H.pinned() ZeD.Halves.setPin(RT.cw(), nil, true); ZeD.Halves.setPin(RT.ww(), nil, true) end
function H.zoneOf(el, id)
    for _, z in ipairs(el and el._hitZones or {}) do if z.id == id then return z end end
    return nil
end
-- a point of the zone that the strip's own test gives to it (an arrow may lie over its middle)
function H.spot(el, z)
    if not z then return nil end
    local x = z.x + math.floor(z.w / 2)
    for _, f in ipairs({ 0.5, 0.3, 0.7, 0.15, 0.85 }) do
        local y = z.y + math.floor(z.h * f)
        local at = el:hitZoneAt(x, y)
        if at and at.id == z.id then return x, y end
    end
    return nil
end
-- a zone of a strip pressed and let go in one step, as a quick click; true when it was there
function H.click(el, id)
    local x, y = H.spot(el, H.zoneOf(el, id))
    if not x then return false end
    el:onMouseDown(x, y)
    if el.onMouseUp then el:onMouseUp(x, y) end
    return true
end
function H.queueEmpty()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return not q or not q.queue or #q.queue == 0
end
function H.hands(p, s) S.p:setPrimaryHandItem(p); S.p:setSecondaryHandItem(s) end
-- the row of a thing in the Character window's list: the list is moved until the row shows (asked once a redraw)
function H.seekRow(item)
    local c = H.cc()
    if not c then return false end
    local x = H.spot(c, H.zoneOf(c, item))
    if x then return true end
    if c._scroll then
        local t = H.now()
        if t - (S.seekAt or 0) < 60 then return false end
        S.seekAt = t
        S.seekPos = (S.seekPos or -0.1) + 0.1
        if S.seekPos > 1.001 then S.seekPos = 0 end
        c._scroll:setScrollPos(math.min(1, S.seekPos))
    end
    return false
end
-- a free square beside the character, with none of S.used
function H.freeSq()
    local px, py, pz = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }) do
        local sq = getCell():getGridSquare(px + o[1], py + o[2], pz)
        local key = o[1] .. "," .. o[2]
        if sq and not (S.used and S.used[key]) and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then
            S.used = S.used or {}
            S.used[key] = true
            return sq
        end
    end
    return nil
end
function H.away(obj)
    local sq = obj and obj:getSquare()
    if not sq then return end
    sq:transmitRemoveItemFromSquare(obj)
    if obj:getObjectIndex() >= 0 then sq:RemoveTileObject(obj) end
end

-- ===================================================================== the start: windows open on Loot, empty hands, speed 1
Q.step(20, function()
    S.p = RT.p
    if ZEDQA_LAYOUT_SNAP then S.snap = ZEDQA_LAYOUT_SNAP() end
    S.pri, S.sec = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
    S.base, S.accent, S.size = ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize
    H.hands(nil, nil)
    local F = RT.focus()
    if F and F.releaseFocus then F.releaseFocus(S.pn) end
    S.hammer = RT.give("Base.Hammer")
    RT.pairOpen()
end)
Q.waitFor(30, 300, function()
    local c, w = RT.cw(), RT.ww()
    return c and w and c:isVisible() and w:isVisible() and c._tabStripPanel and w._actionTabStrip and #RT.tabs(c._tabStripPanel) > 0 and #RT.tabs(w._actionTabStrip) > 0
end, function(ok)
    S.open = H.need(ok and S.hammer ~= nil, "set-up: both windows open, a hammer in the bag", tostring(RT.cw()) .. " " .. tostring(RT.ww()))
    if S.open then H.pinned() end
    RT.charTab("loot")
    RT.worldTab("loot")
end)

-- ===================================================================== A. panels at rest
-- the five panels, asked anew each time (a window closed and opened again is a new object). id: their name in _stills
function H.panels()
    local c, w = RT.cw(), RT.ww()
    return { { n = "belt", el = ZeD.Belt.getHUD(S.pn), id = "belt" },
             { n = "Character tabs", el = c and c._tabStripPanel, id = "tabs" }, { n = "bag strip", el = c and c._containerStrip, id = "strip" },
             { n = "World tabs", el = w and w._actionTabStrip, id = "tabs" }, { n = "container strip", el = w and w._containerStrip, id = "strip" } }
end
-- the pointer away from all five, wherever the real one stands
function H.rest(on)
    for _, q in ipairs(H.panels()) do
        local el = q.el
        if el then
            if on then el.isMouseOver = H.no; el.getMouseX = function() return -100 end; el.getMouseY = function() return -100 end
            else el.isMouseOver, el.getMouseX, el.getMouseY = nil, nil, nil end
        end
    end
end
-- S.real[name] counts each draw for real; the originals go back with H.unstandAll
function H.countReal()
    local B = ZeD.Belt
    local was = B._drawAll
    S.real = { belt = 0 }
    H.stand("drawAll", B, "_drawAll", function(hud, ...) S.real.belt = S.real.belt + 1; return was(hud, ...) end, true)
    for i, q in ipairs(H.panels()) do
        if q.id ~= "belt" then
            local name, el = q.n, q.el
            local orig = el._drawNow
            S.real[name] = 0
            H.stand("now" .. i, el, "_drawNow", function(me, ...) S.real[name] = S.real[name] + 1; return orig(me, ...) end, true)
        end
    end
end
function H.copyReal() local t = {}; for k, v in pairs(S.real) do t[k] = v end; return t end
-- what a panel's last real draw put into a box, as one string; nil when nothing is kept. useY: its height counts too
function H.pic(el, id, b, useY)
    local r = el and el._stills and el._stills[id]
    if not (r and b) then return nil end
    local out = {}
    for i = 1, r.n do
        local o = r.ops[i]
        if o.x and o.x >= b.x - 2 and o.x < b.x + b.w + 2 and (not useY or (o.y and o.y >= b.y - 2 and o.y < b.y + b.h + 2)) then
            out[#out + 1] = table.concat({ tostring(o.k), tostring(o.s), tostring(o.t), tostring(o.x), tostring(o.y), tostring(o.w), tostring(o.h),
                tostring(o.r), tostring(o.g), tostring(o.b), tostring(o.a) }, ",")
        end
    end
    return table.concat(out, ";")
end
-- the belt and its first box of a kind (pred: more to ask of it)
function H.box(kind, pred)
    local hud = ZeD.Belt.getHUD(S.pn)
    for _, b in ipairs(hud and hud._boxes or {}) do if b.kind == kind and (not pred or pred(b)) then return hud, b end end
    return hud, nil
end
function H.boxPic(kind, pred) local hud, b = H.box(kind, pred); return H.pic(hud, "belt", b) end
function H.mainHand(b) return b.which == "p" end
function H.offHand(b) return b.which == "s" end
-- does the box show this picture
function H.showsTex(b, tex)
    local hud = ZeD.Belt.getHUD(S.pn)
    local r = hud and hud._stills and hud._stills.belt
    for i = 1, r and r.n or 0 do
        local o = r.ops[i]
        if o.t ~= nil and o.x and b and o.x >= b.x - 2 and o.x < b.x + b.w + 2 and (o.t == tex or tostring(o.t) == tostring(tex)) then return true end
    end
    return false
end
-- true once fn() has given the same answer, and not nil, for ms
function H.steady(key, fn, ms)
    local v, t, s = fn(), H.now(), S.std
    if v == nil or not s or s.key ~= key or s.v ~= v then S.std = { key = key, v = v, t = t }; return false end
    return t - s.t >= ms
end

local A = H.part("still")
Q.step(20, function()
    if not S.open then return end
    if not (ZeD.DrawTape and ZeD.DrawTape.still) then Q.skip("still panels at rest", "this line has no DrawTape.still"); return end
    local hud, c, w = ZeD.Belt.getHUD(S.pn), RT.cw(), RT.ww()
    if not H.need(hud and hud._drawn and hud._boxes and ZeD.Belt._drawAll and c._tabStripPanel._drawNow and c._containerStrip._drawNow
        and w._actionTabStrip._drawNow and w._containerStrip._drawNow, "still set-up: the belt and the four strips draw", "belt drawn: " .. tostring(hud and hud._drawn)) then return end
    S.still = true
    H.rest(true)
    H.countReal()
end)

-- before: each of them was drawn in full on every redraw (the belt alone made 180 calls)
A.ms(1500)
A.count(2000, function() S.c0 = H.copyReal(); ZeD.DrawTape.stillBad = nil end, function(n, ms)
    local bad, sec = tostring(ZeD.DrawTape.stillBad), ms / 1000
    local function line(name, most)
        local d = (S.real[name] or 0) - (S.c0[name] or 0)
        return d >= 1 and d <= most * sec and d < 0.6 * n, name .. " " .. d
    end
    local tail = " times in " .. n .. " redraws, " .. ms .. " ms; kept off the tape by: " .. bad
    local a1, w1 = line("belt", 12)
    Q.check(a1, "rest 1: the belt at rest is drawn for real a few times a second", w1 .. tail)
    local a2, w2 = line("Character tabs", 10)
    local a3, w3 = line("World tabs", 10)
    Q.check(a2 and a3, "rest 2: the tab strips at rest are drawn for real a few times a second", w2 .. ", " .. w3 .. tail)
    local a4, w4 = line("bag strip", 16)
    local a5, w5 = line("container strip", 16)
    Q.check(a4 and a5, "rest 3: the container strips at rest are drawn for real a few times a second", w4 .. ", " .. w5 .. tail)
end)

-- (guards: a panel played back must keep its click places. It would pass on the old code too)
A.wait(1, 400, function()
    local same, was = S.prev ~= nil, S.prev or {}
    for n, v in pairs(S.real) do if was[n] ~= v then same = false end end
    S.prev = H.copyReal()
    return same
end, function(ok)
    local dead, n = {}, 0
    for _, q in ipairs(H.panels()) do
        for _, z in ipairs((q.id == "belt") and q.el._boxes or q.el._hitZones or {}) do
            local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
            local at
            if q.id == "belt" then at = q.el:boxAt(x, y) else at = q.el:hitZoneAt(x, y) end
            n = n + 1
            if not at then dead[#dead + 1] = q.n .. " " .. tostring(z.id or z.kind) end
        end
    end
    Q.check(ok and n > 10 and #dead == 0, "rest 4: in a redraw that was played back every box and zone of the five panels takes a point",
        not ok and "no redraw in 400 was played back for all five" or (n .. " places" .. (#dead > 0 and (", dead: " .. table.concat(dead, ", ")) or "")))
end)

-- (guard) every tab of a strip pressed with the strip at rest: it opens at once and the next redraw shows it lit
function H.tabWalk(which, words)
    local st = {}
    A.wait(1, 4000, function()
        local w, t = (which == "World tabs") and RT.ww() or RT.cw(), H.now()
        local strip = (which == "World tabs") and w._actionTabStrip or w._tabStripPanel
        if not st.ids then
            st.ids, st.i, st.bad, st.gone, st.worst, st.done, st.at = {}, 0, {}, {}, 0, 0, t
            for _, id in ipairs(RT.tabs(strip)) do if id ~= "loot" then st.ids[#st.ids + 1] = id end end
            st.ids[#st.ids + 1] = "loot"
            return false
        end
        if not st.z then
            if t - st.at < 250 then return false end
            st.i = st.i + 1
            local id = st.ids[st.i]
            if not id then return true end
            local z = H.zoneOf(strip, "tab:" .. id)
            local x, y = H.spot(strip, z)
            if not x then st.gone[#st.gone + 1] = id; return false end
            st.z = { x = z.x, y = z.y, w = z.w, h = z.h }
            st.had, st.pic, st.n, st.at = S.real[which], H.pic(strip, "tabs", st.z, true), 0, t
            strip:onMouseDown(x, y)
            local open = w._activeTab == id and ((id == "loot") == not w._drawerOpen)
            if not open then st.bad[#st.bad + 1] = id .. " did not open (" .. tostring(w._activeTab) .. ")" end
            return false
        end
        st.n = st.n + 1
        if S.real[which] > st.had and H.pic(strip, "tabs", st.z, true) ~= st.pic then
            st.worst, st.done, st.at, st.z = math.max(st.worst, st.n), st.done + 1, t, nil
        elseif st.n > 4 and t - st.at > 300 then
            st.bad[#st.bad + 1] = st.ids[st.i] .. " not drawn lit after " .. (t - st.at) .. " ms"
            st.at, st.z = t, nil
        end
        return false
    end, function(ok)
        Q.check(ok and st.done >= 2 and #st.bad == 0, words, (st.done or 0) .. " tabs, the slowest after " .. (st.worst or 0) .. " redraws"
            .. ((#(st.gone or {}) > 0) and (", gone at their turn: " .. table.concat(st.gone, ", ")) or "")
            .. ((#(st.bad or {}) > 0) and ("; " .. table.concat(st.bad, "; ")) or ""))
    end)
end
H.tabWalk("Character tabs", "rest 5: each tab of the Character window opens at rest and shows lit at once")
H.tabWalk("World tabs", "rest 6: each tab of the World window opens at rest and shows lit at once")

-- (guards from here on: what changes must still show in time on a belt and strips that play their last drawing back)
function H.key2(b) return b.n == 2 end
function H.pressBox(hud, b)
    local x, y = b.x + math.floor(b.w / 2), b.y + math.floor(b.h / 2)
    hud:onMouseDown(x, y)
    hud:onMouseUp(x, y)
end
A.shows("rest 7: a speed key of the belt pressed at rest sets the speed and lights at once", 300, function()
    local hud, b = H.box("speed", H.key2)
    if not b then return false end
    S.had, S.pic0 = S.real.belt, H.pic(hud, "belt", b)
    H.pressBox(hud, b)
    return true
end, function() return ZeD.Belt.speedNow() == 2 and S.real.belt > S.had and H.boxPic("speed", H.key2) ~= S.pic0 end)
A.step(1, function()
    local hud, b = H.box("speed", function(q) return q.n == 1 end)
    if b then H.pressBox(hud, b) end
end)
A.wait(2, 60, function() return ZeD.Belt.speedNow() == 1 end, function(ok) if not ok and ZEDQA_SPEED then ZEDQA_SPEED(1) end end)

A.shows("rest 8: a hammer taken into the main hand shows on the belt at once", 300, function()
    local _, b = H.box("hand", H.mainHand)
    S.tex, S.had = S.hammer:getTex(), S.real.belt
    if not b or not S.tex or H.showsTex(b, S.tex) then return false end
    H.hands(S.hammer, nil)
    return true
end, function() local _, b = H.box("hand", H.mainHand); return S.real.belt > S.had and H.showsTex(b, S.tex) end)
A.step(20, function() local hud, b = H.box("hand", H.mainHand); if b then H.pressBox(hud, b) end end)
A.wait(1, 700, function() return S.p:getPrimaryHandItem() == nil end, function(ok) S.away, S.t0 = ok, H.now() end)
A.wait(1, 60, function() local _, b = H.box("hand", H.mainHand); return b and not H.showsTex(b, S.tex) end, function(ok)
    Q.check(S.away and ok, "rest 9: a click on the main hand's box puts the hammer away, and the box shows it empty at once",
        S.away and ("empty on the belt after " .. (H.now() - S.t0) .. " ms") or "the hammer stayed in the hand")
    H.hands(nil, nil)
end)

-- a thing that wears, in the main hand, and one that runs down, in the off hand
A.step(5, function()
    S.torch = RT.give("Base.HandTorch")
    S.hammer:setCondition(S.hammer:getConditionMax())
    if S.torch then S.torch:setCurrentUsesFloat(1.0) end
    H.hands(S.hammer, S.torch)
end)
A.wait(10, 400, function() return H.steady("hands", function()
    local a, b = H.boxPic("hand", H.mainHand), H.boxPic("hand", H.offHand)
    return a and b and (a .. b) or nil
end, 600) end, function(ok) S.hold = ok and S.torch ~= nil end)
A.shows("rest 10: a hammer that wears down in the hand shows it on the belt in time", 1200, function()
    S.pic0 = H.boxPic("hand", H.mainHand)
    S.hammer:setConditionNoSound(2)
    return S.hold and S.pic0 ~= nil and S.hammer:getCondition() == 2
end, function() return H.boxPic("hand", H.mainHand) ~= S.pic0 end)
A.shows("rest 11: a flashlight that runs down in the hand shows it on the belt in time", 1200, function()
    S.pic0 = H.boxPic("hand", H.offHand)
    if S.torch then S.torch:setCurrentUsesFloat(0.2) end
    return S.hold and S.pic0 ~= nil
end, function() return H.boxPic("hand", H.offHand) ~= S.pic0 end)

-- the rounds on the belt (the option is off for a new player)
function H.rounds(s)
    local hud, b = H.box("ammo")
    local r = hud and hud._stills and hud._stills.belt
    for i = 1, (b and r) and r.n or 0 do
        local o = r.ops[i]
        if o.s == s and o.x and o.x >= b.x and o.x < b.x + b.w then return true end
    end
    return false
end
A.step(5, function()
    S.hammer:setCondition(S.hammer:getConditionMax())
    S.ammoWas = ZeD.Settings.ammoBoxOption:getValue()
    ZeD.Settings.ammoBoxOption:setValue(2)
    S.gun = RT.give("Base.Pistol")
    if S.gun then
        S.gun:setContainsClip(true)
        S.gun:setRoundChambered(false)
        S.gun:setCurrentAmmoCount(5)
    end
    H.hands(S.gun, nil)
end)
A.wait(5, 300, function() return H.rounds("5") end, function(ok) S.five = ok end)
A.shows("rest 12: a round loaded into the pistol in the hand shows on the belt in time", 500, function()
    if S.five then S.gun:setCurrentAmmoCount(6) end
    return S.five
end, function() return H.rounds("6") end)

-- two bags in the hands
function H.bagZone(bag)
    local w = RT.cw()
    local inv = bag and bag:getInventory()
    for i, c in ipairs(w and w._containers or {}) do
        if c.inventory == inv then return H.zoneOf(w._containerStrip, "cnt:" .. i), i end
    end
    return nil, nil
end
A.step(5, function()
    H.hands(nil, nil)
    ZeD.Settings.ammoBoxOption:setValue(S.ammoWas or 1)
    S.ammoWas = nil
    S.bagA, S.bagB = RT.give("Base.Bag_Schoolbag"), RT.give("Base.Bag_Satchel")
    S.sortWas = RT.cw()._containerSortMode or "dist"
    RT.cw()._containerSortMode = "dist"
    if S.bagA and S.bagB then
        S.bagA:getInventory():AddItem("Base.Hammer")
        H.hands(S.bagA, S.bagB)
    end
end)
A.wait(5, 300, function() return S.bagB and H.bagZone(S.bagA) and H.bagZone(S.bagB) end, function(ok)
    S.bags = H.need(ok, "rest 13 set-up: both bags in the hands stand on the strip", tostring(S.bagA) .. " " .. tostring(S.bagB))
end)
A.ms(300)
A.step(1, function()
    local w = RT.cw()
    local _, i = H.bagZone(S.bagA)
    S.had = S.real["bag strip"]
    S.one = i ~= nil and H.click(w._containerStrip, "cnt:" .. i) and w._viewedContainer == i and not w._mainVisible
end)
A.ms(300)
A.step(1, function()
    local w = RT.cw()
    local drawn = S.real["bag strip"] - S.had
    local two = H.click(w._containerStrip, "main_toggle") and w._viewedContainer == nil and w._mainVisible == true
    if S.bags then
        Q.check(S.one and drawn >= 1 and two, "rest 13: a bag on the strip pressed at rest shows alone, and the button over it brings the main inventory back",
            "bag " .. tostring(S.one) .. ", main " .. tostring(two) .. ", " .. drawn .. " real draws between")
    end
    H.click(w._containerStrip, "wt_sort")
end)
function H.above(a, b) local za, zb = H.bagZone(a), H.bagZone(b); return za and zb and za.y < zb.y end
A.wait(2, 300, function() return S.bags and RT.cw()._sortedMode == "wt" and H.above(S.bagA, S.bagB) end, function(ok) S.wt = ok end)
A.shows("rest 14: a bag filled goes to the top of a strip sorted by weight in time", 900, function()
    if S.wt then for _ = 1, 3 do S.bagB:getInventory():AddItem("Base.Hammer") end end
    return S.wt
end, function() return H.above(S.bagB, S.bagA) end)
A.step(1, function()
    RT.cw()._containerSortMode = S.sortWas
    S.sortWas = nil
    H.hands(nil, nil)
end)

-- a crate beside the character
function H.contZone(pred)
    local w = RT.ww()
    for _, z in ipairs(w and w._containerStrip and w._containerStrip._hitZones or {}) do
        local c = type(z.id) == "number" and w._containers[z.id]
        if c and pred(c) then return z end
    end
    return nil
end
function H.isCrate(c) return S.crateInv ~= nil and c ~= nil and c.inventory == S.crateInv end
function H.crateZone() return H.contZone(H.isCrate) end
A.shows("rest 15: a crate put down beside the character comes onto the World strip in time", 1000, function()
    local sq = H.freeSq()
    if not sq then return false end
    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    S.crate, S.crateInv = o, o:getContainer()
    if S.crateInv then S.crateInv:setExplored(true) end
    return S.crateInv ~= nil
end, function() return H.crateZone() ~= nil end)
A.ms(300)
-- (a list that was the Floor alone shows the first container that comes into reach by itself: the Floor first)
A.step(1, function()
    local z = H.contZone(function(c) return c.isFloor end)
    if z then H.click(RT.ww()._containerStrip, z.id) end
end)
A.ms(300)
A.step(1, function()
    local w, z = RT.ww(), H.crateZone()
    local before = H.isCrate(w._containers[w._activeContainer])
    S.had = S.real["container strip"]
    S.one = not before and z ~= nil and H.click(w._containerStrip, z.id) and H.isCrate(w._containers[w._activeContainer])
end)
A.step(1, function()
    Q.check(S.one and S.real["container strip"] > S.had, "rest 16: the crate's button pressed at rest shows the crate, drawn so in the next redraw",
        "shown " .. tostring(S.one) .. ", real draws " .. (S.real["container strip"] - S.had))
end)
A.step(1, function()
    H.away(S.crate)
    S.crate, S.crateInv = nil, nil
    RT.ww()._containerTimer = 30   -- (read again in the next redraw)
end)

-- the theme and the text size: all five in the very next redraw
function H.notDrawn()
    local miss = {}
    for n, v in pairs(S.had) do if (S.real[n] or 0) <= v then miss[#miss + 1] = n end end
    return table.concat(miss, ", ")
end
A.step(30, function()
    S.had = H.copyReal()
    S.ok1 = pcall(ZeD.applyTheme, (S.base == "light") and "dark" or "light", nil, nil)
end)
A.step(1, function()
    S.miss1, S.had = H.notDrawn(), H.copyReal()
    S.ok2 = pcall(ZeD.applyTheme, nil, nil, (S.size == "large") and "small" or "large")
end)
A.step(1, function()
    S.miss2 = H.notDrawn()
    pcall(ZeD.applyTheme, S.base, S.accent, S.size)
    Q.check(S.ok1 and S.ok2 and S.miss1 == "" and S.miss2 == "", "rest 17: a new theme and a new text size are on all five panels in the next redraw",
        "theme, not drawn: " .. (S.miss1 ~= "" and S.miss1 or "none") .. "; size, not drawn: " .. (S.miss2 ~= "" and S.miss2 or "none"))
end)

-- a key that walks leaves the panels at rest, any other key draws all five
A.wait(90, 900, function()
    local t = H.now()
    if S.keyAt then
        local long, drawn = t - S.keyAt > 55, {}
        for _, n in ipairs(S.walk) do if S.real[n] > S.had[n] then drawn[#drawn + 1] = n end end
        S.keyAt = nil
        if long and #drawn > 0 then return false end   -- (one long redraw: the tapes ran out by themselves; again)
        S.walked = table.concat(drawn, ", ")
        return true
    end
    local list, hud, key = {}, ZeD.Belt.getHUD(S.pn), getCore():getKey("Forward")
    for _, q in ipairs(H.panels()) do
        local r = q.id ~= "strip" and q.el._stills and q.el._stills[q.id]   -- (the container strips have a clock of their own)
        if r and r.till - t >= 60 and (q.n ~= "belt" or t - (hud._provAt or 0) < 900) then list[#list + 1] = q.n end
    end
    if #list < 2 or not key or key <= 0 then return false end
    S.walk, S.had, S.keyAt = list, H.copyReal(), t
    triggerEvent("OnKeyPressed", key)
    return false
end, function() S.had = H.copyReal(); triggerEvent("OnKeyPressed", 100) end)   -- (100: a key no keyboard here has, bound to nothing)
A.step(1, function()
    local miss = H.notDrawn()
    Q.check(S.walked == "" and miss == "", "rest 18: a walking key leaves the panels at rest alone, another key draws all five at once",
        S.walked == nil and "no redraw with two panels at rest came" or (table.concat(S.walk, ", ") .. " at rest; drawn by the walking key: "
            .. (S.walked ~= "" and S.walked or "none") .. "; not drawn by the other: " .. (miss ~= "" and miss or "none")))
end)

-- finding still-1 (fails until it is mended). Before today the words stood still. A menu hangs over the World strip: the strip
-- itself is not under the pointer for the game, but the pointer lies inside its place
A.step(5, function()
    local strip = RT.ww()._actionTabStrip
    local x, y = H.spot(strip, H.zoneOf(strip, "tab:loot"))
    S.words, S.asked = {}, false
    S.hx, S.hy = x or -100, y or -100
    strip.getMouseX = function() return S.hx end
    strip.getMouseY = function() return S.hy end
    local set, take, vis = ZeD.Help.set, ZeD.Help.take, ZeD.CookingTab.visible
    H.stand("helpSet", ZeD.Help, "set", function(el, text)
        if el == RT.ww()._actionTabStrip and text then S.words[tostring(text)] = true end
        return set(el, text)
    end, true)
    H.stand("helpTake", ZeD.Help, "take", function(win)
        if win == RT.ww() and S.takes then
            S.takes = S.takes + 1
            if win._helpText and S.words[win._helpText] then S.hits = S.hits + 1 end
        end
        return take(win)
    end, true)
    -- (finding still-2: the Cooking tab's own look goes on only when it is asked; before, at every redraw)
    H.stand("visible", ZeD.CookingTab, "visible", function(win) S.asked = true; return vis(win) end, true)
end)
A.ms(400)
A.step(1, function() S.takes, S.hits, S.looks, S.reds, S.t0, S.asked = 0, 0, 0, 0, H.now(), false end)
A.wait(1, 1500, function()
    S.reds = S.reds + 1
    if S.asked then S.looks = S.looks + 1 end
    S.asked = false
    return H.now() - S.t0 >= 2000
end, function()
    Q.check(S.takes > 20 and S.hits >= 0.95 * S.takes, "still-1 (open): the words in the World window's foot line stand still while a menu hangs over its tab strip",
        "there in " .. S.hits .. " of " .. S.takes .. " redraws")
    Q.check(S.reds > 20 and S.looks >= 0.5 * S.reds, "still-2 (open): whether the Cooking tab shows is asked at every redraw, not only when the strip is drawn for real",
        "asked in " .. S.looks .. " of " .. S.reds .. " redraws")
    H.unstand("helpSet"); H.unstand("helpTake"); H.unstand("visible")
    S.takes = nil
end)

-- before: with the controller in a window its help line, all the prompts and their widths, was drawn anew on every redraw
function H.padOn(w)
    local md = S.p:getModData().ZeD_Gamepad
    S.padLock = { was = md and md.inputModeLock }
    ZeD.Input.Detector.setLockedMode("gamepad")
    RT.focus().claimFocus(w)
end
function H.padOff()
    if not S.padLock then return end
    local was, D = S.padLock.was, ZeD.Input.Detector
    S.padLock = nil
    RT.focus().releaseFocus(S.pn)
    D.setLockedMode(nil)
    if was == "kbm" or was == "gamepad" then D.setLockedMode(was) end
end
A.step(3, function() H.padOn(RT.cw()) end)
A.ms(1000)
A.count(1500, function()
    local was = ZeD_Window._drawPadLine
    S.lines = 0
    H.stand("padLine", ZeD_Window, "_drawPadLine", function(p) if p.win == RT.cw() then S.lines = S.lines + 1 end; return was(p) end, true)
end, function(n)
    H.unstand("padLine")
    local c = RT.cw()
    local inside = c:_padInside()
    H.padOff()
    Q.check(inside and S.lines >= 1 and S.lines < 0.5 * n, "rest 19: with the controller resting in the Character window its help line is drawn for real a few times a second",
        S.lines .. " times in " .. n .. " redraws" .. (inside and "" or "; the window did not take the controller"))
end)

-- ===================================================================== B. a layer over the whole screen
-- the game picks the element for a click by its place, and hands it on past a layer that takes no clicks (the first tour's).
-- before: the pins and boxes asked isMouseOver, which says no under any layer: they were dead under a see-through one; the two
-- cards took a click whatever lay over them (c10-B3, c16-B1), and with that mended this morning they were dead under one too
local B = H.part("click")
-- a full-screen layer with nothing on it; solid: it takes the clicks
function H.layerOff()
    local q = S.layer
    S.layer = nil
    if q then q:setVisible(false); q:removeFromUIManager() end
end
function H.layerOn(solid)
    H.layerOff()
    local q = ISPanel:new(0, 0, getCore():getScreenWidth(), getCore():getScreenHeight())
    q:initialise()
    q.background = false
    q.onMouseDown = function() end
    q.onMouseUp = function() end
    q:addToUIManager()
    if not solid then q.javaObject:setConsumeMouseEvents(false) end
    q:setAlwaysOnTop(true)
    S.layer = q
end
-- the pointer brought to a place (place() gives screen x and y), the button down and up again, the pointer gone
function H.clickAt(place)
    B.step(2, function()
        local x, y = place()
        S.at = x ~= nil
        if x then H.mouseOn(x, y) end
    end)
    B.step(8, function() S.mdown = S.at end)
    B.step(8, function() S.mdown = false end)
    B.step(8, function() H.mouseOff() end)
end
-- a click as the game gives it to the element that takes it, from the top down; the element that took it
function H.engineClick(x, y)
    local ui, list, took = UIManager.getUI(), {}, nil
    for i = ui:size() - 1, 0, -1 do list[#list + 1] = ui:get(i) end
    for pass = 1, 2 do
        for _, e in ipairs(list) do
            if e:isVisible() and e.isOverElement and e.onConsumeMouseButtonDown and e:isOverElement(x, y) then
                local ex, ey, t = x - e:getX(), y - e:getY(), nil
                if pass == 1 then t = e:onConsumeMouseButtonDown(0, ex, ey) else t = e:onConsumeMouseButtonUp(0, ex, ey) end
                if t then
                    if pass == 1 then took = e end
                    break
                end
            end
        end
    end
    return took
end
function H.mid(el, r) return el:getAbsoluteX() + r.x + math.floor(r.w / 2), el:getAbsoluteY() + r.y + math.floor(r.h / 2) end
H.at = {
    pin = function() local w = RT.cw(); local r = w and ZeD.Halves.pinRect(w, "right"); if r then return H.mid(w, r) end end,
    menu = function() local w = RT.cw(); local r = w and w:windowBoxRect(); if r then return H.mid(w, r) end end,
    close = function() local w = RT.ww(); local r = w and w:closeRect(); if r then return H.mid(w, r) end end,
    item = function()
        local c = RT.cw() and RT.cw()._itemCard
        local r = c and c._backBarRects and c._backBarRects.back
        if r then return H.mid(c, r) end
    end,
    object = function()
        local c = ZeD_WorldWindow.getObjectCard(S.pn)
        for _, l in ipairs({ c and c._lastZones or {}, c and c._zones or {} }) do
            for _, z in ipairs(l) do if z.fid == "oc:back" then return H.mid(c, z) end end
        end
    end,
    tab = function(id)
        local el = RT.cw() and RT.cw()._tabStripPanel
        local x, y = H.spot(el, H.zoneOf(el, "tab:" .. id))
        if x then return el:getAbsoluteX() + x, el:getAbsoluteY() + y end
    end,
}
-- the row that stands for a thing in the Character list: its stack's first thing
function H.rowOf(item)
    for rep, s in pairs(H.cc() and H.cc()._stacks or {}) do
        for _, it in ipairs(s.items or {}) do if it == item then return rep end end
    end
    return item
end
function H.pressRow(item)
    local c, row = H.cc(), H.rowOf(item)
    local x, y = H.spot(c, H.zoneOf(c, row))
    if not x then return false end
    c._zedLastClick = nil   -- (never a double-click: that would use the thing)
    c:onMouseDown(x, y)
    c:onMouseUp(x, y)
    S.row = row
    return true
end
function H.genOpen()
    local c = ZeD_WorldWindow.getObjectCard(S.pn)
    local e = c and c.entry
    return e ~= nil and e.def ~= nil and e.def.id == "generator" and H.at.object() ~= nil
end
function H.itemOpen()
    local w = RT.cw()
    return w ~= nil and w._drawerItem ~= nil and w._drawerItem == S.row and H.at.item() ~= nil
end
Q.step(20, function()
    H.rest(false)
    H.unstandAll()
    if not S.open then return end
    S.click = true
    RT.charTab("loot")
    RT.worldTab("loot")
    H.pinned()
    local sq = H.freeSq()
    if sq then
        S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq)
        S.gen:setConnected(false)
        S.gen:setFuel(60)
        S.gen:setCondition(90)
    end
end)
B.wait(20, 300, function() return H.seekRow(H.rowOf(S.hammer)) end, function() H.pressRow(S.hammer) end)
B.step(5, function() if S.gen then ISWorldObjectContextMenu.onInfoGenerator(nil, S.gen, S.pn) end end)
B.wait(10, 300, function() return H.genOpen() and H.itemOpen() end, function(ok)
    S.click = H.need(ok, "layer set-up: the hammer's card open in the Character window, a generator's in the World window",
        "item card " .. tostring(H.itemOpen()) .. ", object card " .. tostring(H.genOpen()))
end)

B.step(20, function() H.layerOn(true) end)
for _, k in ipairs({ "pin", "menu", "item", "object", "close" }) do H.clickAt(H.at[k]) end
B.step(3, function()
    local x, y = H.at.tab("health")
    S.took = x and H.engineClick(x, y) or nil
    S.engine = S.took ~= nil and S.took == S.layer.javaObject
end)
B.step(40, function()
    local did, c, w, m = {}, RT.cw(), RT.ww(), ZeD.WindowMenu.current
    if not ZeD.Halves.isPinned(c, "both") then did[#did + 1] = "the pin" end
    if m then did[#did + 1] = "the window box"; m:close() end
    if not H.itemOpen() then did[#did + 1] = "the item card's X" end
    if not H.genOpen() then did[#did + 1] = "the generator card's X" end
    if not (w and w:isVisible()) then did[#did + 1] = "the World window's close box" end
    if c._activeTab ~= "loot" then did[#did + 1] = "a tab" end
    Q.check(#did == 0, "layer 1: a click on a solid layer over the screen reaches no pin, box, card or tab under it (c10-B3, c16-B1)",
        (#did > 0) and ("pressed through it: " .. table.concat(did, ", ")) or ("the tab was pressed by the game's own click: " .. tostring(S.engine)))
    ZeD.Halves.setPin(c, nil, true)
    H.layerOn(false)
end)

-- the same through a see-through one
H.clickAt(H.at.pin)
B.step(1, function()
    local c = RT.cw()
    Q.check(not ZeD.Halves.isPinned(c, "both"), "layer 2: a click through a see-through layer lets the Character window's pin go", "pinned " .. tostring(ZeD.Halves.isPinned(c, "both")))
    ZeD.Halves.setPin(c, nil, true)
end)
H.clickAt(H.at.menu)
B.wait(1, 60, function() return ZeD.WindowMenu.current ~= nil end, function(ok)
    Q.check(ok, "layer 3: a click through a see-through layer opens the window box's menu", tostring(ZeD.WindowMenu.current))
    if ZeD.WindowMenu.current then ZeD.WindowMenu.current:close() end
end)
B.step(10, function() S.had = { H.itemOpen(), H.genOpen() } end)
H.clickAt(H.at.item)
B.step(5, function()
    Q.check(S.had[1] and RT.cw()._drawerItem == nil, "layer 4: a click through a see-through layer closes the item card by its X (c10-B3)",
        "open before " .. tostring(S.had[1]) .. ", after " .. tostring(RT.cw()._drawerItem ~= nil))
end)
H.clickAt(H.at.object)
B.step(5, function()
    Q.check(S.had[2] and not H.genOpen(), "layer 5: a click through a see-through layer closes the generator's card by its X (c16-B1)",
        "open before " .. tostring(S.had[2]) .. ", after " .. tostring(H.genOpen()))
    ZeD_WorldWindow.closeObjectCard(S.pn)
end)
-- (guard: the game itself always handed a tab its click)
B.step(20, function()
    if not S.engine then Q.skip("click by the engine", "no element took the click over the tab under the solid layer"); return end
    local x, y = H.at.tab("health")
    local took = x and H.engineClick(x, y)
    local c = RT.cw()
    Q.check(took == c.javaObject and c._activeTab == "health" and c._drawerOpen == true, "layer 6: the game hands a click past a see-through layer to a tab of the Character window",
        "on " .. tostring(c._activeTab))
end)
H.clickAt(H.at.close)
B.wait(1, 60, function() local w = RT.ww(); return not (w and w:isVisible()) end, function(ok)
    Q.check(ok, "layer 7: a click through a see-through layer closes the World window by its close box", ok and "closed" or "still open")
    if ok then ZeD_WorldWindow.open(S.pn) end
    RT.charTab("loot")
end)

-- finding click-2 (fails until it is mended; the tour before today did it too): a row picked up and let go where it was
B.wait(40, 300, function() return H.seekRow(H.rowOf(S.hammer)) end, function() end)
B.step(3, function()
    local c, inv = H.cc(), S.p:getInventory()
    local x, y = H.spot(c, H.zoneOf(c, H.rowOf(S.hammer)))
    local went, n = false, 0
    if x then
        ISTimedActionQueue.clear(S.p)
        H.mouseOn(c:getAbsoluteX() + x, c:getAbsoluteY() + y)
        c._zedLastClick = nil
        c:onMouseDown(x, y)
        local d = c._drag
        if d and d:isPending() then d:checkThreshold(d.startX + 40, d.startY + 40); went = d:isActive() end
        c:onMouseUp(x, y)
        local q = ISTimedActionQueue.getTimedActionQueue(S.p)
        n = q and q.queue and #q.queue or 0
        ISTimedActionQueue.clear(S.p)
        H.mouseOff()
    end
    Q.check(went and n == 0 and S.hammer:getContainer() == inv, "click-2 (open): under a see-through layer a thing dragged a little and let go on its own row is not put on the ground",
        went and (n .. " actions queued by the release") or "the drag did not start")
    H.layerOff()
end)

-- finding click-1 (fails until it is mended). before: a hidden window was not under the pointer for the game, so it took nothing
B.step(5, function()
    local w, c = RT.cw(), H.cc()
    c._selectedItems, c._lastClickedItem = {}, nil
    w._updateDrawer(c)
    ZeD.Halves.setPin(w, nil, true)
end)
B.step(20, function()
    S.win = RT.cw()
    local x, y = H.at.pin()
    S.hid = x ~= nil and ISUIHandler.allUIVisible ~= false
    if not S.hid then return end
    ISUIHandler.toggleUI()
    H.mouseOn(x, y)
end)
B.ms(150)
B.step(1, function() S.mdown = S.hid end)
B.ms(250)
B.step(1, function() S.mdown = false end)
B.ms(250)
B.step(1, function()
    H.mouseOff()
    local gone = S.hid and not S.win:isVisible()
    if ISUIHandler.allUIVisible == false then ISUIHandler.toggleUI() end
    local pinned = ZeD.Halves.isPinned(S.win, "both")
    Q.check(gone and pinned, "click-1 (open): with the interface hidden a click where the Character window's pin was leaves the window pinned",
        gone and (pinned and "pinned" or "let go by a click on nothing") or "the interface was not hidden")
    ZeD.Halves.setPin(S.win, nil, true)
end)

-- ===================================================================== C. the studio, the guide's book and its simple window
-- a key as the keyboard gives it: to the open windows first, to the game only when none of them takes it
function H.key(key)
    if not UIManager.onKeyPress(key) then triggerEvent("OnKeyStartPressed", key) end
    if not UIManager.onKeyRelease(key) then triggerEvent("OnKeyPressed", key) end
end
-- the pause and speed keys pressed over what is open: which of them set the game going, and how many were pressed
function H.speedKeys()
    local core, ran, n = getCore(), {}, 0
    for _, id in ipairs({ "PAUSE", "NORMAL_SPEED", "FAST_FORWARD_X1" }) do
        local key = core:getKey(KeybindId[id])
        if key and key > 0 and key ~= Keyboard.KEY_ESCAPE then
            n = n + 1
            H.key(key)
            if getGameSpeed() ~= 0 then ran[#ran + 1] = id; setGameSpeed(0) end
        end
    end
    return ran, n
end
Q.step(30, function()
    H.mouseOff()
    H.layerOff()
    setGameSpeed(1)
    getGameTime():setMultiplier(1)
    ZeD.Studio.open(S.p)
end)
-- before: both took Escape alone, so the let-go of a speed key went on to the game and it ran behind them
Q.step(10, function()
    local open, still, ran, n = ZeD.Studio.isOpen(), getGameSpeed() == 0, {}, 0
    if open then ran, n = H.speedKeys() end
    ZeD.Studio.close()
    Q.check(open and still and n > 0 and #ran == 0, "c39-B2 the pause and speed keys do not run the game behind the photo studio",
        "open " .. tostring(open) .. ", paused " .. tostring(still) .. ", " .. n .. " keys, run by: " .. ((#ran > 0) and table.concat(ran, ", ") or "none"))
end)
Q.step(10, function() ZeD.GuideBook.open(S.pn) end)
Q.waitFor(10, 400, function() return ZeD.GuideBook.isOpen(S.pn) and ZeD.Text.wordsEpoch() ~= nil end, function(ok)
    local open, still, ran, n = ZeD.GuideBook.isOpen(S.pn), getGameSpeed() == 0, {}, 0
    if open then ran, n = H.speedKeys() end
    Q.check(open and still and n > 0 and #ran == 0, "c39-B2 the pause and speed keys do not run the game behind the open book",
        "open " .. tostring(open) .. ", paused " .. tostring(still) .. ", " .. n .. " keys, run by: " .. ((#ran > 0) and table.concat(ran, ", ") or "none"))
    if open then ZeD.GuideBook.books[S.pn]:onJoypadDown(Joypad.Start, nil) end
end)
-- before: Start on the paused game was Play, and the book stayed open over the running game
Q.step(3, function()
    local open, speed = ZeD.GuideBook.isOpen(S.pn), getGameSpeed()
    if open then ZeD.GuideBook.close(S.pn) end
    Q.check(not open and speed == 1, "c39-B2 Start on the controller shuts the open book, and then the game runs", "open " .. tostring(open) .. ", speed " .. tostring(speed))
end)

-- before: an introduction, words or rules page was measured, wrapped and drawn from its words on every redraw
Q.step(10, function()
    S.draws, S.page = 0, nil
    for _, k in ipairs({ "drawIntroPage", "drawFlowPage", "drawRulesPage" }) do
        local was = ZeD_GuideBook[k]
        H.stand(k, ZeD_GuideBook, k, function(...) S.draws = S.draws + 1; return was(...) end, true)
    end
    local bk = ZeD.GuideBook.open(S.pn)
    for i, p in ipairs(bk.pages) do if p.kind == "rules" then S.page = p; bk:goToPage(i); break end end
end)
Q.waitFor(10, 300, function() return S.page ~= nil and S.page._drawn ~= nil end, function(ok)
    S.kept, S.draws = ok, 0
    getCore():TakeFullScreenshot("zqa_fx_guide_1_book_rules")   -- (to look at: the page as drawn from its kept list)
end)
Q.step(40, function()
    for _, k in ipairs({ "drawIntroPage", "drawFlowPage", "drawRulesPage" }) do H.unstand(k) end
    ZeD.GuideBook.close(S.pn)
    Q.check(S.kept and S.draws <= 2, "c40-S2 the open pages of the book are drawn from what was kept, not worked out on every redraw",
        S.draws .. " times in 40 redraws" .. (S.page and "" or ", no rules page found"))
end)
-- before: every opening laid all the book's topics out again, in the one redraw it opened in
Q.step(10, function()
    local was = ZeD.GuideBook.paginate
    S.laid = 0
    H.stand("paginate", ZeD.GuideBook, "paginate", function(...) S.laid = S.laid + 1; return was(...) end, true)
    ZeD.GuideBook.open(S.pn)
end)
Q.step(10, function()
    H.unstand("paginate")
    local n = #(ZeD.GuideBook.books[S.pn].pages or {})
    ZeD.GuideBook.close(S.pn)
    Q.check(S.laid == 0 and n > 10, "c40-S2 the book opened again keeps the pages it had", S.laid .. " times laid out, " .. n .. " pages")
end)

-- before: the chosen topic was wrapped anew on every redraw of the simple window
Q.step(10, function() S.gw = ZeD.Guide.openWindow(S.pn) end)
Q.waitFor(10, 300, function() return S.gw._g ~= nil and ZeD.Text.wordsEpoch() ~= nil end, function(ok)
    local was = ZeD_GuideWindow.buildTopic
    S.built = 0
    H.stand("buildTopic", ZeD_GuideWindow, "buildTopic", function(...) S.built = S.built + 1; return was(...) end, true)
end)
Q.step(40, function()
    H.unstand("buildTopic")
    Q.check(S.gw._g ~= nil and S.built <= 2, "c40-S1 the simple guide keeps the chosen topic's lines, not worked out on every redraw", S.built .. " times in 40 redraws")
    S.gw._findField.input:setText("line")
end)
-- the topics the simple window lists, and those that do not show the words looked for
function H.found(words)
    local n, wrong = 0, {}
    for _, r in ipairs(S.gw._g and S.gw._g.rows or {}) do
        if r.topic then
            n = n + 1
            local text = r.topic.text:gsub("<[^>]*>", " ")
            local seen = string.lower(r.topic.title .. " " .. text)
            if not seen:find(words, 1, true) then wrong[#wrong + 1] = tostring(r.topic.title) end
        end
    end
    return n, wrong
end
-- before: the game's own tags were searched too: "line" gave nearly every topic, for its <LINE> breaks
Q.waitFor(10, 200, function() return S.gw.find == "line" end, function(ok) S.ok1 = ok end)
Q.step(10, function()
    local n, wrong = H.found("line")
    Q.check(S.ok1 and n > 0 and #wrong == 0, "c40-B2 Find in the simple guide lists the topics whose words show it, not those with a tag of that name",
        "line: " .. n .. " topics, " .. #wrong .. " of them without it" .. (wrong[1] and (" (" .. wrong[1] .. ")") or ""))
    S.gw._findField:clear()
    S.gw.find, S.gw.listScroll = "", 0
    S.gw:close()
end)

-- ===================================================================== D. Hair and beard (the Info tab)
local D = H.part("hair")
function H.hb() return ZeD.HairBeard.state(RT.cw()) end
function H.hbZone(kind, pred)
    for _, z in ipairs(H.hb().zones or {}) do
        if z.item and z.item.kind == kind and (not pred or pred(z.item)) then return z end
    end
    return nil
end
function H.aCut(it) local r = it.row; return r ~= nil and r.grp == "Cut" and r.ok and not r.out and not r.instant end
Q.step(20, function()
    if not S.open then return end
    local hv = S.p:getHumanVisual()
    S.hairWas, S.tiedWas = hv:getHairModel(), hv:getNonAttachedHair()
    -- (a long one, so there are many cuts to choose from)
    if S.tiedWas then hv:setNonAttachedHair(nil) end
    hv:setHairModel(S.p:isFemale() and "Long2" or "Fabian")
    S.p:resetModel()
    RT.cw()._identityCache = nil
    S.hair = true
    RT.charTab("identity")
    H.hb().wantScroll = true   -- (the section comes into view, as a make-up item's Make Up option asks it)
end)
D.wait(5, 600, function() return H.hbZone("parts") ~= nil and H.hb().av ~= nil and H.hb().av.desc ~= nil end, function(ok)
    S.hair = H.need(ok, "guide-1 set-up: the Info tab shows Hair and beard with its figures", "tab " .. tostring(RT.cw()._activeTab))
    if not S.hair then return end
    S.desc = H.hb().av.desc
    RT.charTab("health")
end)
-- before: each showing of the section made one more stand-in person, and the game keeps every one until the world is left
D.wait(2, 200, function() return H.hb().av == nil end, function(ok)
    S.gone = ok
    RT.charTab("identity")
    H.hb().wantScroll = true
end)
D.wait(5, 600, function() return H.hbZone("parts") ~= nil and H.hb().av ~= nil and H.hb().av.desc ~= nil end, function(ok)
    Q.check(ok and S.gone and H.hb().av.desc == S.desc, "c28-S4 the Info tab shown again uses the stand-in person it had for the heads", tostring(S.desc) .. " and " .. tostring(H.hb().av and H.hb().av.desc))
    ZeD.HairBeard.setPart(RT.cw(), "hair")
    local broken = RT.give("Base.Scissors")
    if broken then broken:setConditionNoSound(0) end   -- (no condition left: the game marks it broken)
end)

-- finding guide-1 (fails until it is mended; what c28-S2 left). The game's menu asks for unbroken scissors once a style. before:
-- the asking went to the game and came back into Lua for each thing with that tag; now each question tests each of them again
D.step(20, function()
    local was = ISCharacterScreen.hairMenu
    S.asks, S.tests = 0, 0
    H.stand("hairMenu", ISCharacterScreen, "hairMenu", function(self, button)
        local inv = self.char:getInventory()   -- (the read's own inventory, a table)
        local orig, mine = inv.containsTagEvalRecurse, {}
        inv.containsTagEvalRecurse = function(me, tag, test)
            S.asks = S.asks + 1
            if test == nil then return orig(me, tag) end
            mine[test] = mine[test] or function(it) S.tests = S.tests + 1; return test(it) end
            return orig(me, tag, mine[test])
        end
        return was(self, button)
    end, true)
    local st = H.hb()
    st.readAt, st.readKey = nil, nil   -- (read again at the next draw)
end)
D.wait(1, 200, function() return S.asks > 0 end, function()
    H.unstand("hairMenu")
    Q.check(S.asks >= 5 and S.tests >= 1 and S.tests <= 3, "guide-1 (open): with a broken pair carried one reading of the hair menu looks at it once, not once for every style",
        S.asks .. " styles asked for scissors, the pair was looked at " .. S.tests .. " times")
    RT.give("Base.Scissors")
end)

-- before: a cut that was stopped said "Done: hair is now ..." with the hair unchanged
D.wait(20, 900, function() return H.hbZone("row", H.aCut) ~= nil end, function(ok)
    local z = ok and H.hbZone("row", H.aCut) or nil
    S.model, S.key = S.p:getHumanVisual():getHairModel(), z and z.item.row.key
    if z then ZeD.IdentityTab.onClick(RT.cw(), z.x + 2, z.y + 2) end
end)
D.step(5, function()
    local b = H.hb().btn
    S.live = S.key ~= nil and H.hb().sel == S.key and b ~= nil and b.on == true
    if S.live then ZeD.IdentityTab.onClick(RT.cw(), b.x + 2, b.y + 2) end
end)
D.wait(1, 400, function()
    local b = H.hb().btn
    return not S.live or (ISTimedActionQueue.hasActionType(S.p, "ISCutHair") and b ~= nil and b.stop)
end, function(ok)
    S.cutting = S.live and ok
    local b = H.hb().btn
    if S.cutting then ZeD.IdentityTab.onClick(RT.cw(), b.x + 2, b.y + 2) end
end)
D.step(20, function()
    local st = H.hb()
    local same = S.p:getHumanVisual():getHairModel() == S.model
    Q.check(S.cutting and same and st.busy == nil and st.done == nil, "c28-B3 a haircut stopped halfway does not say it is done",
        not S.live and "no cut could be picked and started" or ("cutting " .. tostring(S.cutting) .. ", hair as it was " .. tostring(same) .. ", says " .. tostring(st.done)))
    ISTimedActionQueue.clear(S.p)
    RT.charTab("loot")
end)

-- ===================================================================== E. functions that need a server in play, asked with stand-ins
-- a set of text files in memory, for the mod's two file calls: f[name] = { its lines }
function H.disk(f)
    local d = {}
    function d.reader(name)
        local lines, i = f[name], 0
        if not lines then return nil end
        return { readLine = function() i = i + 1; return lines[i] end, close = function() end }
    end
    function d.writer(name)
        local parts = {}
        return { write = function(_, s) parts[#parts + 1] = s end, close = function()
            local out = {}
            for line in table.concat(parts):gmatch("([^\n]*)\n") do out[#out + 1] = line end
            f[name] = out
        end }
    end
    return d
end
-- before: with the list of mailboxes lost the next mailbox took number 1 and wrote over the letters in it
Q.step(10, function()
    H.unstandAll()
    local MS = ZeD.MailStore
    local letters = { "ZeD mail 1", "i|3|Ned|QA|1|2|0|s|words" }
    local f = { [MS.fileOf(1)] = letters }
    H.stand("mail io", MS, "io", H.disk(f), true)
    H.stand("mail boxes", MS, "_boxes", nil, true)
    local b = MS.box("qa-server", "qa-user", "QA")
    local kept = f[MS.fileOf(1)] == letters
    H.unstandAll()
    Q.check(b ~= nil and b.n == 2 and kept, "c30-S7 a new mailbox takes no number whose file has letters in it", "number " .. tostring(b and b.n) .. ", the old letters " .. (kept and "still there" or "gone"))
end)
-- before: a letter waiting in the Outbox was headed "nil" (it has no From)
Q.step(2, function()
    local m = { to = "Ned", subj = "s", text = "words", t = getTimestamp() }
    local who = "no message"
    for _, it in ipairs(ZeD.TicketCards.kinds.mlread.items(RT.ww(), {}, {}, { kind = "mlread", folder = "outbox", m = m }, m)) do
        if it.k == "msg" then who = tostring(it.who) end
    end
    Q.check(who ~= "nil" and who ~= "no message", "c30-B1 a letter waiting to be sent is not headed nil",
        (who == "nil" and "headed nil") or (who == "no message" and "the card has no letter on it") or ("a heading of " .. #who .. " letters"))   -- (the name itself stays out of the log)
end)
-- before: Back went to the row with the letter's own number, so to another row or to none
Q.step(2, function()
    local function letter(id) return { id = id, from = "Ned", to = "QA", t = 1, day = 0, read = true, subj = "s" .. id, text = "words" } end
    local box = { n = 99, t = 0, key = "qa", user = "qa", server = "QA", data = { inbox = { letter(7), letter(5), letter(2) }, outbox = {}, sent = {}, got = {} } }
    local card, third = nil, nil
    H.stand("mail io", ZeD.MailStore, "io", H.disk({}), true)
    H.stand("mail box", ZeD.Mail, "_box", box, true)
    H.stand("push", ZeD.AdminCards._F, "push", function(_, _, c) card = c end, true)
    for _, it in ipairs(ZeD.TicketCards.kinds.mlinbox.items(RT.ww(), {}, {}, { kind = "mlinbox" }, box)) do
        if it.k == "arow" then third = it end
    end
    if third then third.c.run(RT.ww()) end
    H.unstandAll()
    local want = third and ("tk:" .. third.c.id)
    Q.check(card ~= nil and card.m == box.data.inbox[3] and card.from == want, "c30-B3 Back from a letter goes to the row it was opened from",
        "back to " .. tostring(card and card.from) .. ", its row " .. tostring(want))
end)
-- before: a reported letter could be reported again, and each press filed another ticket
Q.step(2, function()
    local sp = ZeD.ServerPart
    H.stand("sp available", sp, "available", function() return true end, true)
    H.stand("sp frozen", sp, "frozen", false, true)
    H.stand("sp cm", sp, "cm", true, true)
    local fresh = ZeD.MailCards._P.reportWhy({ from = "Ned" }, {})
    local again = ZeD.MailCards._P.reportWhy({ from = "Ned", reported = "12" }, {})
    H.unstandAll()
    Q.check(fresh == nil and type(again) == "string", "c30-B4 a letter reported once can not be reported again", "first time " .. tostring(fresh or "yes") .. ", then: " .. tostring(again))
end)
-- before: the form let a safe zone one tile wide through, which the game's own window refuses
Q.step(2, function()
    local AZ = ZeD.AdminZones
    H.stand("can", ZeD.Admin, "can", function() return true end, true)
    H.stand("form", ZeD.AdminCards._F, "text", function() return "QA" end, true)
    H.stand("safes", AZ._Z, "qaSafes", {}, true)
    H.stand("who", AZ._Z, "qaPlayer", S.p, true)
    local thin = AZ._P.addWhy(RT.ww(), { add = "safe", area = { x1 = 100, y1 = 100, x2 = 100, y2 = 103 } })
    local wide = AZ._P.addWhy(RT.ww(), { add = "safe", area = { x1 = 100, y1 = 100, x2 = 103, y2 = 103 } })
    H.unstandAll()
    Q.check(thin == ZeD.tr("UI_ZeD_Adm_ZoneTooSmall") and wide == nil, "c22-B3 a safe zone one tile wide is too small, one of four by four is not", "one wide: " .. tostring(thin) .. "; four: " .. tostring(wide or "all right"))
end)
-- before: a line break in one server's line wrote a line of another server's into the file
Q.step(2, function()
    local Cm = ZeD.Community
    local d = H.disk({})
    H.stand("reader", ZeD.Compat, "fileReader", d.reader, true)
    H.stand("writer", ZeD.Compat, "fileWriter", d.writer, true)
    H.stand("key", Cm, "serverKey", function() return "qa:1" end, true)
    H.stand("now", Cm, "keptNow", nil, true)
    Cm.keep("x\n1.2.3.4:16261|words")
    local mine, other = Cm.kept("qa:1"), Cm.kept("1.2.3.4:16261")
    H.unstandAll()
    Q.check(mine ~= nil and other == nil, "c25-B6 a server's appeal line is kept as one line, under its own address", "its own: " .. tostring(mine) .. "; the other's: " .. tostring(other))
end)
-- before: every question read the whole list of mods again, several calls into the game for each mod
Q.step(2, function()
    local ask, fn = getModInfoByID, ISInventoryPaneContextMenu.createMenu
    local path = getFilenameOfClosure and getFilenameOfClosure(fn)   -- (with no file to go by it would not look at the mods at all)
    S.asks = 0
    ZeD.StepAside.ownerOfFn(fn)
    H.stand("mod info", _G, "getModInfoByID", function(...) S.asks = S.asks + 1; return ask(...) end, true)
    for _ = 1, 20 do ZeD.StepAside.ownerOfFn(fn) end
    H.unstandAll()
    Q.check(path ~= nil and S.asks == 0, "c39-S1 asked whose a function is twenty times, the mods are read no more than once",
        S.asks .. " mods read again" .. (path and "" or "; the function has no file"))
end)

-- ===================================================================== F. two zones of one name on the Ranch page
local F = H.part("pens")
function H.standing(zone)
    local all = DesignationZoneAnimal.getAllZones()
    for i = 0, all:size() - 1 do if all:get(i) == zone then return true end end
    return false
end
function H.press(r) RT.ww()._drawerPanel:onMouseDown(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2)) end
-- the page of the zone with this key is up, drawn, and lists the hen (its row, else what the page lists from)
function H.onPage(key)
    local w = RT.ww()
    local st, r = ZeD.AnimalsTab.getState(w), w._animalsRosterZones and w._animalsRosterZones[1]
    if key == nil or st.view ~= "zone" or st.zoneName ~= key or w._animalsZoneRemoveBtn == nil then return false end
    return (r and r.animal or ZeD.AnimalsAlertPoller.getAnimalsInZone(key, S.pn)[1]) == S.hen
end
Q.step(10, function()
    if S.gen then H.away(S.gen); S.gen:remove(); S.gen = nil end
    if not S.open then return end
    local x, y, free = math.floor(S.p:getX()), math.floor(S.p:getY()), true
    for dx = -13, 0 do
        for dy = -5, 1 do if DesignationZoneAnimal.getZone(x + dx, y + dy, 0) then free = false end end
    end
    if not H.need(free and math.floor(S.p:getZ()) == 0, "c01-B2 set-up: no zone lies west of the character, outdoors on the ground", "at " .. x .. "," .. y) then return end
    S.za = DesignationZoneAnimal.new("QA Twin", x - 12, y - 4, 0, x - 8, y, true)
    S.zb = DesignationZoneAnimal.new("QA Twin", x - 5, y - 4, 0, x - 1, y, true)
    S.hen = addAnimal(getCell(), x - 3, y - 2, 0, "hen", AnimalDefinitions.getDef("hen"):getBreeds():get(0))
    if S.hen then S.hen:addToWorld() end
    S.pens = true
    RT.worldTab("animals")
    ZeD.AnimalsTab.switchSubmode(RT.ww(), "ranch")
end)
F.wait(60, 900, function()
    local AP, t = ZeD.AnimalsAlertPoller, H.now()
    if t - (S.cacheAt or 0) > 500 then S.cacheAt = t; AP.refreshCache(S.pn) end
    local a, b = AP.getSummaryOf(S.za, S.pn), AP.getSummaryOf(S.zb, S.pn)
    S.ka, S.kb = a and a.key, b and b.key
    return a ~= nil and b ~= nil and #(b.animals or {}) == 1
end, function(ok)
    S.pens = H.need(ok and S.hen ~= nil and S.kb ~= S.ka, "c01-B2 set-up: both zones named QA Twin are counted, a hen in the second", "keys " .. tostring(S.ka) .. ", " .. tostring(S.kb))
end)
-- (mended on the 1.2 line. On the stable line WorldRoutes.zone still goes by the name: there it fails until it is mended)
F.step(5, function() ZeD.WorldRoutes.zone(S.p, S.zb) end)
F.wait(5, 200, function() return H.onPage(S.kb) end, function(ok)
    Q.check(ok, "c01-B2 Check zone opens the page of the zone it was asked on, not of the other with its name",
        "page " .. tostring(ZeD.AnimalsTab.getState(RT.ww()).zoneName) .. ", want " .. tostring(S.kb))
    ZeD.AnimalsTab.switchSubmode(RT.ww(), "ranch")
end)
-- before: both cards carried the bare name, so either opened the first zone's page, and Remove took the first zone away
F.wait(10, 400, function()
    local w, t = RT.ww(), H.now()
    local clip = w._animalsOvClip
    for _, z in ipairs(w._animalsZoneCardZones or {}) do
        local y = z.y + math.floor(z.h / 2)
        if z.zoneName == S.kb and clip and y >= clip.y and y < clip.y + clip.h then S.card = { x = z.x, y = z.y, w = z.w, h = z.h }; return true end
    end
    if w._animalsScroll and t - (S.penAt or 0) > 60 then
        S.penAt = t
        S.penPos = (S.penPos or -0.1) + 0.1
        if S.penPos > 1.001 then S.penPos = 0 end
        w._animalsScroll:setScrollPos(math.min(1, S.penPos))
    end
    return false
end, function(ok) if ok then H.press(S.card) end end)
F.wait(5, 200, function() return H.onPage(S.kb) end, function(ok)
    S.page2 = ok
    Q.check(ok, "c01-B2 the second zone's card opens its own page with its hen", (S.card and "" or "no card with its key; ") .. "page " .. tostring(ZeD.AnimalsTab.getState(RT.ww()).zoneName) .. ", want " .. tostring(S.kb))
    if ok then H.press(RT.ww()._animalsZoneRemoveBtn) end
end)
F.wait(3, 120, function() return not S.page2 or RT.ww()._animalsRemoveYes ~= nil end, function(ok)
    if S.page2 and ok then H.press(RT.ww()._animalsRemoveYes) end
end)
F.step(10, function()
    local a, b = H.standing(S.za), H.standing(S.zb)
    Q.check(S.page2 and a and not b, "c01-B2 Remove zone on the second zone's page takes that zone and leaves the other", "first there " .. tostring(a) .. ", second there " .. tostring(b))
end)

-- ===================================================================== the put-back: each step on its own, so an error in one leaves the rest to run
Q.mark()
Q.step(2, function()
    H.mouseOff()
    H.layerOff()
    if ISUIHandler.allUIVisible == false then ISUIHandler.toggleUI() end
    H.unstandAll()
end)
Q.step(1, function() H.rest(false) end)
Q.step(1, function() H.padOff() end)
Q.step(1, function()
    if ZeD.Studio.isOpen() then ZeD.Studio.close() end
    if ZeD.GuideBook.isOpen(S.pn) then ZeD.GuideBook.close(S.pn) end
    local g = ZeD.Guide.get(S.pn)
    if g and g:isReallyVisible() then g:close() end
end)
Q.step(1, function()
    ISTimedActionQueue.clear(S.p)
    setGameSpeed(1)
    getGameTime():setMultiplier(1)
end)
Q.step(1, function()
    if S.ammoWas then ZeD.Settings.ammoBoxOption:setValue(S.ammoWas) end
    if S.sortWas and RT.cw() then RT.cw()._containerSortMode = S.sortWas end
    if ZeD.currentBase ~= S.base or ZeD.currentAccent ~= S.accent or ZeD.currentSize ~= S.size then ZeD.applyTheme(S.base, S.accent, S.size) end
end)
Q.step(1, function()
    if ZeD.WindowMenu.current then ZeD.WindowMenu.current:close() end
    ZeD_WorldWindow.closeObjectCard(S.pn)
end)
Q.step(1, function() if S.crate then H.away(S.crate) end end)
Q.step(1, function() if S.gen then H.away(S.gen); S.gen:remove() end end)
Q.step(1, function() if S.hen then S.hen:removeFromWorld(); S.hen:removeFromSquare() end end)
Q.step(1, function()
    if not S.za then return end
    for _, z in ipairs({ S.za, S.zb }) do if H.standing(z) then DesignationZoneAnimal.removeZone(z, true) end end
    ZeD.AnimalsAlertPoller.refreshCache(S.pn)
    local w = RT.ww()
    if w then ZeD.AnimalsTab.switchSubmode(w, "ranch") end   -- (it ends a question left open and the zone's light on the ground)
end)
Q.step(1, function()
    if S.hairWas == nil then return end
    local hv = S.p:getHumanVisual()
    hv:setHairModel(S.hairWas)
    if S.tiedWas then hv:setNonAttachedHair(S.tiedWas) end
    S.p:resetModel()
    if RT.cw() then RT.cw()._identityCache = nil end
end)
Q.step(1, function() H.hands(S.pri, S.sec) end)
Q.step(2, function()
    local w = RT.ww()
    if not (w and w:isVisible()) then ZeD_WorldWindow.open(S.pn) end
    RT.pairOpen()
end)
Q.waitFor(30, 200, function() return RT.cw() and RT.ww() and #RT.tabs(RT.charStrip()) > 0 and #RT.tabs(RT.worldStrip()) > 0 end, function()
    RT.charTab("loot")
    RT.worldTab("loot")
end)
Q.step(5, function() if ZEDQA_LAYOUT_BACK and S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_guide") end end)
Q.start()
