-- ZeDUI/tools/qa/fx_world.lua  (Dec 22 2026, QA; tag fx_world): IN GAME, single player, after zedqa_prelude.lua and
-- rt_kit.lua. It presses today's fixes to the stations, the object cards, the animal alerts and the Animals tab. It
-- runs on both lines (1.2 and the stable one); what only 1.2 has says SKIP on the stable line.
-- What it presses, each at things staged beside the character on the strip:
--   the campfire's card   what All fuel and Light may burn (N1), and the card's mouse: another window over it, a layer
--                         that lets clicks through, a tap shorter than a frame, the game paused, a foot button that lies
--                         over the scroll bar's strip, a button that fails (c16-B1, c16-B2, c16-B3, c15-S1, animals2-4)
--   two generators        a pour kept while he looks at the next one (c15-B3)
--   a trough              three presses put three carrots in (c16-B4)
--   the placement card    the right end of the turn slider (c15-B4)
--   a washer and a dryer  where the pad lands after the arrows and Close (animals1-2)
--   an herb drying rack   a mod's own station window (c50-B7, 1.2 only), an Add button under the band (c19-B1)
--   nine stoves           the station list's last row by the pad (c20-B2), a full oven's own window (c19-B3)
--   a hen house, three zones and three ewes, a cockerel   hens counted inside (c01-B1), two zones of one name (c01-B2),
--                         the rename box (c02-B7, c02-B8), the animal page (c02-B3, c02-B4, c02-B6), the Butcher list
--                         (c02-B2, c02-S2), what the help button reads (c21-S2), Grab Eggs and the arrows (animals1-3)
--   drawing a zone        a window over the ground, and ZeD's own belt over it (N10, animals2-2)
-- Open when this was written (a FAIL is expected until Build mends them): animals2-4, animals1-2, animals1-3, animals2-2;
-- on the stable line also Check zone of two zones with one name (c01-B2).
-- What it puts back: everything it stages (objects, animals, zones, items and the eggs taken), the windows' places,
-- heights and tabs, the look style, his Husbandry, the instant cheat, his hands, the pad's lock, game speed 1, where he
-- stood. grep "ZEDQA fx_world".

if not RT then error("fx_world: rt_kit.lua first") end
local Q = RT.make("fx_world")
Q.maySkip = { "c50-B7" }   -- (the game's hook for a mod's own station window is used by 1.2 only)
Q.maxMs = 270000

local S = {
    p = RT.p, pn = RT.pn, undo = {}, used = {}, staged = {}, words = {},
    fake = { x = -1, y = -1, down = false }, atMs = 0, atN = 0,
    sw = getCore():getScreenWidth(), sh = getCore():getScreenHeight(),
}
local H = {}
local P = { ok = true }      -- (the part that runs now: its own things, and ok = false once its set-up failed)
local RING = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
local NEAR = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 },
    { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 }, { 3, 0 }, { -3, 0 } }

-- ===================================================================== parts, steps, what to put back
-- (what a part changed goes back in the order last in, first out: at the start of the next part, or in the put-back)
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then Q.check(false, "put back: " .. name, err) end
            return
        end
    end
end
function H.isLater(name)
    for _, u in ipairs(S.undo) do if u.name == name then return true end end
    return false
end
function H.backAll()
    while #S.undo > 0 do H.back(S.undo[#S.undo].name) end
end
local function part(fn)
    Q.step(2, function() H.backAll(); P = { ok = not S.dead } end)
    fn()
end
-- (a set-up that failed, or a step that threw, is said once, and the part's later steps do nothing)
local function run(fn, arg)
    local t = P
    t.ok, t.off = false, false
    fn(arg)
    t.ok = not t.off
end
local function step(n, fn) Q.step(n, function() if P.ok then run(fn) end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not P.ok or cond() end, function(ok) if P.ok then run(fn, ok) end end)
end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, what, detail)
    P.off = true
    return false
end

-- ===================================================================== small helpers
function H.nothing() end
function H.speed(n) ZEDQA_SPEED(n) end
function H.sq(dx, dy) return getCell():getGridSquare(S.hx + dx, S.hy + dy, 0) end
function H.key(sq) return sq:getX() .. "," .. sq:getY() end
function H.isFree(sq)
    return sq ~= nil and sq:getFloor() ~= nil and not S.used[H.key(sq)] and sq:isFree(false) and not sq:HasTree()
        and sq:getObjects():size() <= 4 and sq:getSpecialObjects():size() == 0 and sq:getWorldObjects():size() == 0
        and sq:getVehicleContainer() == nil
end
-- a free square of the list, kept for the part (H.takeObj gives it back)
function H.freeSq(list)
    for _, o in ipairs(list) do
        local sq = H.sq(o[1], o[2])
        if H.isFree(sq) then S.used[H.key(sq)] = true; return sq end
    end
    return nil
end
function H.put(x, y)
    local p = S.p
    p:setX(x); p:setY(y); p:setZ(0)
    p:setLastX(x); p:setLastY(y); p:setLastZ(0)
end
function H.home() H.put(S.hx + 0.5, S.hy + 0.5) end
function H.queueN()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return q and #q.queue or 0
end
function H.stop() ISTimedActionQueue.clear(S.p) end
function H.hands() S.p:setPrimaryHandItem(S.hand1); S.p:setSecondaryHandItem(S.hand2) end
function H.objOn(sq, cls)
    local l = sq and sq:getObjects()
    for i = 0, (l and l:size() or 0) - 1 do
        if instanceof(l:get(i), cls) then return l:get(i) end
    end
    return nil
end
function H.countIn(cont, ft)
    local n, l = 0, cont:getItems()
    for i = 0, l:size() - 1 do if l:get(i):getFullType() == ft then n = n + 1 end end
    return n
end
-- a staged object off its square, what is in it first
function H.takeObj(o)
    if not o then return end
    S.staged[o] = true
    for i = 0, o:getContainerCount() - 1 do o:getContainerByIndex(i):removeAllItems() end
    local sq = o:getSquare()
    if not sq then return end
    S.used[H.key(sq)] = nil
    sq:transmitRemoveItemFromSquare(o)
    if o:getObjectIndex() >= 0 then sq:RemoveTileObject(o) end
    if instanceof(o, "IsoGenerator") then o:remove() end
end
function H.heightBack()
    local w = RT.ww()
    if w and S.winH then w:setY(S.winY); w:setHeight(S.winH) end
end
-- (the calls of t[k] counted until H.back(name))
function H.count(name, t, k)
    local was, c = t[k], { n = 0 }
    t[k] = function(...) c.n = c.n + 1; return was(...) end
    H.later(name, function() t[k] = was end)
    return c
end

-- ===================================================================== the object card up in the World window
function H.card() return ZeD_WorldWindow.getObjectCard(S.pn) end
function H.entry() local c = H.card(); return c and c.entry or nil end
function H.kind() local e = H.entry(); return e and e.def and e.def.id or nil end
function H.t() local e = H.entry(); return e and e.t or nil end
function H.closeCard() ZeD_WorldWindow.closeObjectCard(S.pn) end
-- (a button's zone as drawn last, by its id)
function H.zone(fid)
    local c = H.card()
    for _, z in ipairs(c and c._zones or {}) do if z.fid == fid then return z end end
    return nil
end
function H.verb(id)
    local t = H.t()
    for _, v in ipairs(t and t.verbs or {}) do if v.id == id then return v end end
    return nil
end
-- the World window's drawer slides open for about a quarter of a second, and all that is drawn in it moves along: a
-- place on the screen counts once the drawer has stood still for six frames
function H.still()
    local w = RT.ww()
    local dp, now = w._drawerPanel, getTimestampMs()
    local at = dp:getAbsoluteX() .. " " .. dp:getAbsoluteY() .. " " .. dp:getWidth() .. " " .. dp:getHeight() .. " " .. w:getX() .. " " .. w:getWidth()
    if at ~= S.at or now - S.atMs > 200 then S.at, S.atN = at, 0 end
    S.atMs, S.atN = now, S.atN + 1
    return S.atN > 6
end
-- a button pressed as the card's own release presses it (runZone; before today's fixes the same call was in place)
function H.press(fid)
    local c, z = H.card(), H.zone(fid)
    if not (c and z and z.run) then return false end
    if c.runZone then c:runZone(z) else ZeD.ObjectCards.ownRun(c.entry, S.p, z.run, c, S.p) end
    return true
end
-- the middle of a button on the screen
function H.at(fid)
    local c, z = H.card(), H.zone(fid)
    if not z then return nil, nil end
    return math.floor(c:getAbsoluteX() + z.x + z.w / 2), math.floor(c:getAbsoluteY() + z.y + z.h / 2)
end

-- ===================================================================== the pointer
-- (a stand-in for the mouse while a check needs one: the place, the left button, and the World window's own "the mouse
-- is over me", which only the real one sets)
function H.mouse(x, y, down)
    if not H.isLater("mouse") then
        local gx, gy, gd, w = getMouseX, getMouseY, isMouseButtonDown, RT.ww()
        getMouseX = function() return S.fake.x end
        getMouseY = function() return S.fake.y end
        isMouseButtonDown = function(b)
            if b == 0 then return S.fake.down == true end
            return gd(b)
        end
        w.isMouseOver = function() return false end
        H.later("mouse", function()
            getMouseX, getMouseY, isMouseButtonDown = gx, gy, gd
            w.isMouseOver = nil
        end)
    end
    S.fake.x, S.fake.y, S.fake.down = x, y, down
end
-- one click: the pointer there, the button down, up again, then after(how often a button ran; -1 when there is no
-- place to click). P.runs is the counter of the card's bench below
function H.click(where, after)
    step(2, function()
        P.cx, P.cy = where()
        if P.cx then P.runs.n, P.runs.fid = 0, nil; H.mouse(P.cx, P.cy, false) end
    end)
    step(3, function() if P.cx then H.mouse(P.cx, P.cy, true) end end)
    step(3, function() if P.cx then H.mouse(P.cx, P.cy, false) end end)
    step(4, function()
        H.back("mouse")
        after(P.cx and P.runs.n or -1)
    end)
end
-- a tap down and up between two drawn frames: down once a frame is drawn, up again in the same turn of the game, after
-- the mod's own watch over the button (both run on OnRenderTick, this one was added later)
function H.tapDown() if S.tap == 1 then S.fake.down = true; S.tap = 2 end end
function H.tapUp() if S.tap == 2 then S.fake.down = false; S.tap = nil end end
-- the square of the ground under a point of the screen, nil when it is not loaded
function H.sqAt(x, y)
    return getCell():getGridSquare(math.floor(screenToIsoX(S.pn, x, y, 0)), math.floor(screenToIsoY(S.pn, x, y, 0)), 0)
end
-- (a layer over the whole screen does not count; all = true: every one there, that too, by its type)
function H.under(x, y, all)
    local names = {}
    for _, r in ipairs(RT.roots()) do
        local e = r.e
        if e:isVisible() then
            local ex, ey, ew, eh = e:getX(), e:getY(), e:getWidth(), e:getHeight()
            local layer = ew >= S.sw - 2 and eh >= S.sh - 2
            if (all or not layer) and x >= ex and y >= ey and x < ex + ew and y < ey + eh then names[#names + 1] = tostring(r.t and r.t.Type or "?") end
        end
    end
    return names[1] and table.concat(names, ", ") or nil
end
-- (inside one of the two big windows)
function H.onBig(x, y)
    for _, w in ipairs({ RT.cw(), RT.ww() }) do
        local wx, wy = w:getAbsoluteX(), w:getAbsoluteY()
        if x >= wx and y >= wy and x < wx + w:getWidth() and y < wy + w:getHeight() then return true end
    end
    return false
end
-- a point of the ground: nothing of the interface lies there and its square is loaded
function H.groundPoint()
    for _, fy in ipairs({ 0.5, 0.62, 0.4, 0.7, 0.3 }) do
        for _, fx in ipairs({ 0.5, 0.4, 0.6, 0.3, 0.7, 0.2, 0.8 }) do
            local x, y = math.floor(S.sw * fx), math.floor(S.sh * fy)
            if not H.under(x, y) and H.sqAt(x, y) then return x, y end
        end
    end
    return nil, nil
end

-- ===================================================================== the drawer
-- a press on one of the drawer's drawn boxes, through the drawer's own mouse handler
function H.tap(r)
    if not r then return false end
    RT.ww()._drawerPanel:onMouseDown(math.floor(r.x + r.w / 2), math.floor(r.y + r.h / 2))
    return true
end
-- the words the drawer draws, kept from here to H.back("words")
function H.listen()
    local dp = RT.ww()._drawerPanel
    local own, base = rawget(dp, "drawText"), dp.drawText
    S.words = {}
    dp.drawText = function(self, s, x, y, r, g, b, a, font)
        S.words[#S.words + 1] = { s = tostring(s), y = y }
        return base(self, s, x, y, r, g, b, a, font)
    end
    H.later("words", function() dp.drawText = own end)
end
-- was this word drawn (between y1 and y2 when given)? The text size's letter case does not matter
function H.said(word, y1, y2)
    local low = string.lower(word)
    for _, e in ipairs(S.words) do
        if string.lower(e.s) == low and (not y1 or (e.y >= y1 and e.y < y2)) then return true end
    end
    return false
end

-- ===================================================================== the pad
function H.padOn()
    local md = S.p:getModData().ZeD_Gamepad
    local was = md and md.inputModeLock
    ZeD.Input.Detector.setLockedMode("gamepad")
    RT.focus().claimFocus(RT.ww())
    H.later("pad", function()
        RT.pad("A", nil)
        RT.pad("B", nil)
        RT.focus().releaseFocus(S.pn)
        ZeD.Input.Detector.setLockedMode(nil)
        if was == "kbm" or was == "gamepad" then ZeD.Input.Detector.setLockedMode(was) end
    end)
end
-- one button on the World window: arm() puts the focus where the press belongs and says if it could
function H.btn(name, code, arm)
    step(2, function() if arm() then RT.pad(name, true); RT.padDown(code, RT.ww()) end end)
    step(4, function() RT.pad(name, false) end)
    step(4, function() RT.pad(name, nil) end)
end
function H.focusId(zone, id)
    return RT.focus().focusWhere(RT.ww(), zone, function(el) return el.id == id end) ~= nil
end
function H.padZone()
    local z = RT.focus().getFocusedZone(RT.ww())
    return z and z.zone or nil
end

-- ===================================================================== the set-up
Q.step(1, function()
    ZEDQA_HOME("fx_world")
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    H.speed(1)
end)
Q.step(45, function()
    local gone = {}
    if not RT.ww() then gone[#gone + 1] = "the World window" end
    if not RT.cw() then gone[#gone + 1] = "the Character window" end
    for _, k in ipairs({ "ObjectCards", "Stations", "StationMachine", "StationPopout", "AnimalsTab", "AnimalsAlertPoller", "AnimalsData" }) do
        if not ZeD[k] then gone[#gone + 1] = "ZeD." .. k end
    end
    if not RT.focus() then gone[#gone + 1] = "the pad's focus" end
    S.dead = #gone > 0
    Q.check(not S.dead, "set-up: both windows are up and the parts of the mod this presses are there", S.dead and table.concat(gone, ", ") or "all of them")
    if S.dead then return end
    local p, w = S.p, RT.ww()
    S.snap = ZEDQA_LAYOUT_SNAP()
    S.winY, S.winH, S.tabWas = w:getY(), w:getHeight(), w._activeTab
    S.px, S.py, S.pz = p:getX(), p:getY(), p:getZ()
    S.hx, S.hy = math.floor(S.px), math.floor(S.py)
    S.hand1, S.hand2 = p:getPrimaryHandItem(), p:getSecondaryHandItem()
    S.instWas = p:isTimedActionInstantCheat()
    p:setTimedActionInstantCheat(false)     -- (the pours, the walks and the loads are real ones)
    S.had = {}
    local l = p:getInventory():getItems()
    for i = 0, l:size() - 1 do S.had[l:get(i)] = true end
    S.before = H.around(12)
    H.home()
end)

-- ===================================================================== the campfire's card, and the card's own mouse
local function partFire()
    local function back() return H.at("oc:back") end
    step(1, function()
        P.runs = { n = 0 }
        H.home()
        local sq = H.freeSq(RING)
        if not need(sq ~= nil, "N1 set-up: a free square beside him for the campfire", "none within one tile") then return end
        local maxWas = getCampingFuelMax
        getCampingFuelMax = function() return 100000 end     -- (room on the fire for all the fuel in reach, so All fuel is lit)
        H.later("fuelMax", function() getCampingFuelMax = maxWas end)
        SCampfireSystem.instance:addCampfire(sq)
        P.sq = sq
        H.later("fire", function()
            H.closeCard()
            H.stop()
            local lo = SCampfireSystem.instance:getLuaObjectOnSquare(sq)
            if lo then SCampfireSystem.instance:removeCampfire(lo) end
            S.used[H.key(sq)] = nil
        end)
        P.clip, P.mag = RT.give("Base.RecipeClipping"), RT.give("Base.CookingMag1")
        for _, ft in ipairs({ "Base.SheetPaper2", "Base.SheetPaper2", "Base.Twigs", "Base.Matches" }) do RT.give(ft) end
        local call = ZeD.ObjectCards.call
        local rec = P.clip and call(P.clip, "getLearnedRecipes")
        need(P.mag ~= nil and rec ~= nil and call(rec, "isEmpty") == false, "N1 set-up: a recipe clipping that teaches a recipe, and a magazine",
            "clipping " .. tostring(P.clip) .. ", recipes " .. tostring(rec) .. ", magazine " .. tostring(P.mag))
    end)
    waitFor(5, 1200, function()
        P.lo = CCampfireSystem.instance:getLuaObjectOnSquare(P.sq)
        return P.lo ~= nil and P.lo:getIsoObject() ~= nil
    end, function(ok)
        if not need(ok, "N1 set-up: the campfire is in the world", "none on its square") then return end
        ISCampingMenu.onDisplayInfo(nil, S.p, P.lo:getIsoObject(), P.lo)
    end)
    waitFor(5, 600, function() return H.kind() == "fire" and H.t().d ~= nil and H.zone("fire:fuelall") ~= nil and H.still() end, function(ok)
        if not need(ok, "N1 set-up: the campfire's card is up with All fuel on it", tostring(H.kind())) then return end
        local d = H.t().d
        local fuel, light = {}, {}
        for _, r in ipairs(d.fuelRows) do fuel[r.fullType] = r.kept end
        for _, r in ipairs(d.lightRows) do if r.tinderType then light[r.tinderType] = r.kept end end
        -- N1 (before: the row of a recipe clipping said it is plain fuel, kept = false)
        Q.check(fuel["Base.RecipeClipping"] == true, "N1: the campfire keeps a recipe clipping off the plain fuel", "kept " .. tostring(fuel["Base.RecipeClipping"]))
        -- N1 (before: Light listed the clipping and the magazine with the plain tinder, kept = false for both)
        Q.check(light["Base.RecipeClipping"] == true and light["Base.CookingMag1"] == true, "N1: Light keeps a recipe clipping and a magazine apart from the plain tinder",
            "clipping " .. tostring(light["Base.RecipeClipping"]) .. ", magazine " .. tostring(light["Base.CookingMag1"]))
        -- N1 (before: All fuel queued the clipping too)
        H.press("fire:fuelall")
        local n, burnt = 0, {}
        local q = ISTimedActionQueue.getTimedActionQueue(S.p)
        for _, a in ipairs(q and q.queue or {}) do
            if a.Type == "ISAddFuelAction" then
                n = n + 1
                if a.item == P.clip or a.item == P.mag then burnt[#burnt + 1] = a.item:getFullType() end
            end
        end
        H.stop()
        Q.check(n >= 2 and #burnt == 0, "N1: All fuel puts the paper and the twigs on and leaves the clipping and the magazine",
            n .. " pieces queued, of them " .. (#burnt > 0 and table.concat(burnt, ", ") or "nothing he keeps"))
    end)
    -- the card's own mouse: its Close button, with the run of every button counted and not done
    step(4, function()
        local OC, runs = ZeD.ObjectCards, P.runs
        local was = OC.ownRun
        OC.ownRun = function()
            runs.n = runs.n + 1
            runs.fid = H.card()._pressFid
        end
        H.later("ownRun", function() OC.ownRun = was end)
    end)
    H.click(back, function(n)
        if not need(n == 1, "card mouse set-up: a click on the card's Close button runs it once", "ran " .. n .. " times") then return end
        -- c15-S1 (before: the press was still open while its button ran, so a button that failed ran again every frame)
        Q.check(P.runs.fid == nil, "c15-S1: the press is over before its button runs", "press still open: " .. tostring(P.runs.fid))
    end)
    -- c16-B1 (before: a click on another window that lies over the card pressed the card's button too)
    step(1, function()
        local x, y = back()
        if not x then return end
        local pan = ISPanel:new(x - 40, y - 40, 80, 80)
        pan:initialise()
        pan:addToUIManager()
        H.later("cover", function() pan:setVisible(false); pan:removeFromUIManager() end)
    end)
    step(5, H.nothing)
    H.click(back, function(n)
        H.back("cover")
        Q.check(n == 0, "c16-B1: a click on a window over the card leaves the card's button alone", "ran " .. n .. " times")
    end)
    -- c16-B1, the other side (a guard: right before and after): a layer that hands clicks on, such as the first tour's or
    -- a mod's overlay, does not make the card dead
    step(1, function()
        local pan = ISPanel:new(0, 0, S.sw, S.sh)
        pan.background = false
        pan:initialise()
        pan:addToUIManager()
        pan:setWantMouseEvents(false)
        H.later("cover", function() pan:setVisible(false); pan:removeFromUIManager() end)
    end)
    step(5, H.nothing)
    H.click(back, function(n)
        H.back("cover")
        Q.check(n == 1, "c16-B1 (guard): under a see-through layer over the whole screen the card's button still works", "ran " .. n .. " times")
    end)
    -- c16-B3 (before: a tap shorter than one drawn frame was never seen by the card)
    step(2, function()
        P.cx, P.cy = back()
        P.runs.n = 0
        if not P.cx then return end
        H.mouse(P.cx, P.cy, false)
        Events.OnPostUIDraw.Add(H.tapDown)
        Events.OnRenderTick.Add(H.tapUp)
        H.later("tap", function()
            Events.OnPostUIDraw.Remove(H.tapDown)
            Events.OnRenderTick.Remove(H.tapUp)
            S.tap, S.fake.down = nil, false
        end)
    end)
    for _ = 1, 3 do
        step(6, function() if P.cx and P.runs.n == 0 then S.tap = 1 end end)
    end
    step(6, function()
        H.back("tap")
        H.back("mouse")
        Q.check(P.runs.n >= 1, "c16-B3: a tap shorter than a drawn frame presses the card's button", "ran " .. P.runs.n .. " times in up to 3 taps")
    end)
    -- animals2-4 (open: the card's buttons still act under the cover "Paused: look only until the game plays")
    step(1, function()
        P.px, P.py = back()
        H.speed(0)
        H.later("speed", function() H.speed(1) end)
    end)
    step(12, H.nothing)
    H.click(function() return P.px, P.py end, function(n) P.paused = n; H.back("speed") end)
    step(12, H.nothing)
    H.click(back, function(n)
        Q.check(P.paused == 0 and n == 1, "animals2-4 (open): the card's buttons wait while the game is paused and work again after",
            "ran " .. tostring(P.paused) .. " times paused, " .. n .. " after")
    end)
    -- c16-B2 (before: the right end of the foot's last button lies over the strip of the scroll bar, and a click there
    -- moved the list and pressed nothing)
    step(1, function() RT.ww():setHeight(ZeD.T.px(300)); H.later("height", H.heightBack) end)
    step(10, function()
        local c = H.card()
        local last = nil
        for _, z in ipairs(c and c._zones or {}) do
            if z.foot and (not last or z.x + z.w > last.x + last.w) then last = z end
        end
        P.last = last
        local right = last and last.x + last.w - 3 or -1
        if not need(last ~= nil and c.scroll.visible and right >= c.scroll.x, "c16-B2 set-up: in a low window the card scrolls and its last button reaches over the bar's strip",
            "button's right end " .. math.floor(right) .. ", bar from " .. math.floor(c and c.scroll.x or -1) .. ", scrolls " .. tostring(c and c.scroll.visible)) then return end
        P.px, P.py = math.floor(c:getAbsoluteX() + right), math.floor(c:getAbsoluteY() + last.y + last.h / 2)
        P.pos = c.scroll.scrollPos
    end)
    H.click(function() return P.px, P.py end, function(n)
        local pos = H.card() and H.card().scroll.scrollPos or -1
        Q.check(n == 1 and pos == P.pos, "c16-B2: the right end of the foot's last button presses it, and the list stays where it is",
            "ran " .. n .. " times, list from " .. string.format("%.2f", P.pos) .. " to " .. string.format("%.2f", pos))
    end)
end
part(partFire)

-- ===================================================================== two generators: a pour stays known
local function partGens()
    -- (the button of the can given here: his own cans can be on the list too)
    local function canFid()
        local t = H.t()
        for i, c in ipairs(t and t.d and t.d.cans or {}) do
            if c.item == P.can then return "gen:can:" .. i end
        end
        return "none"
    end
    step(2, function()
        local my = P
        my.gens = {}
        H.home()
        H.later("gens", function()
            H.closeCard()
            H.stop()
            H.hands()
            for _, g in ipairs(my.gens) do H.takeObj(g) end
        end)
        for i = 1, 2 do
            local sq = H.freeSq(RING)
            if not need(sq ~= nil, "c15-B3 set-up: two free squares beside him for the generators", (i - 1) .. " found") then return end
            local g = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq)
            my.gens[i] = g
            g:setConnected(false)
            g:setFuel(1)
            g:setCondition(90)
        end
        my.can = RT.give("Base.PetrolCan")
        local fc = my.can and my.can:getFluidContainer()
        if not need(fc ~= nil, "c15-B3 set-up: a petrol can", "none") then return end
        if fc:getAmount() > 0 then fc:adjustAmount(2) else fc:addFluid(Fluid.Petrol, 2) end
        ISWorldObjectContextMenu.onInfoGenerator(nil, my.gens[1], S.pn)
    end)
    waitFor(5, 900, function() return H.kind() == "generator" and H.zone("oc:next") ~= nil and H.zone(canFid()) ~= nil end, function(ok)
        if not need(ok, "c15-B3 set-up: the first generator's card is up with the can and the arrows", tostring(H.kind()) .. ", next " .. tostring(H.zone("oc:next") ~= nil) .. ", " .. canFid()) then return end
        H.press(canFid())
    end)
    step(8, function()
        local t = H.t()
        if not need(t ~= nil and t.queued ~= nil and H.queueN() > 0, "c15-B3 set-up: the pour is under way", H.queueN() .. " actions queued") then return end
        H.press("oc:next")
    end)
    step(40, function()
        P.other = H.t() ~= nil and H.t().obj == P.gens[2]
        H.press("oc:prev")
    end)
    -- c15-B3 (before: the arrows there and back gave the card a new table, so it said nothing of the pour that still
    -- ran and lit Add fuel again; a press there started over)
    step(15, function()
        local t, v = H.t(), H.verb("fuel")
        local left = H.queueN()
        Q.check(P.other and t ~= nil and t.obj == P.gens[1] and t.queued ~= nil and t.d.busy == true and v ~= nil and v.enabled == false and left > 0,
            "c15-B3: after the arrows to the next generator and back the card still knows its pour",
            "next was the other one " .. tostring(P.other) .. ", pour known " .. tostring(t and t.queued ~= nil) .. ", busy " .. tostring(t and t.d.busy)
            .. ", Add fuel lit " .. tostring(v and v.enabled) .. ", " .. left .. " actions left")
    end)
end
part(partGens)

-- ===================================================================== a trough: three presses, three carrots
local function partTrough()
    local ft = "Base.Carrots"
    local function row()
        local t = H.t()
        for i, g in ipairs(t and t.d and t.d.feedRows or {}) do
            if g.item:getFullType() == ft then return "trough:feed:" .. i end
        end
        return "none"
    end
    step(2, function()
        H.home()
        local sq = H.freeSq(RING)
        if not need(sq ~= nil, "c16-B4 set-up: a free square beside him for the trough", "none") then return end
        P.sq = sq
        SFeedingTroughSystem.instance:addTrough(sq, FeedingTroughDef.simple, false, -1, -1)
        H.later("trough", function()
            H.closeCard()
            H.stop()
            local o = H.objOn(sq, "IsoFeedingTrough")
            if o and o:getContainer() then o:getContainer():removeAllItems() end
            local lo = SFeedingTroughSystem.instance:getLuaObjectOnSquare(sq)
            if lo then lo:removeIsoObject() end
            o = H.objOn(sq, "IsoFeedingTrough")
            if o then sq:transmitRemoveItemFromSquare(o) end
            S.used[H.key(sq)] = nil
        end)
    end)
    waitFor(5, 600, function()
        P.o = H.objOn(P.sq, "IsoFeedingTrough")
        return P.o ~= nil and P.o:getContainer() ~= nil
    end, function(ok)
        if not need(ok, "c16-B4 set-up: the trough is in the world", tostring(P.o)) then return end
        P.o:getContainer():AddItem(ft)
        P.had = H.countIn(S.p:getInventory(), ft)
        for _ = 1, 3 do RT.give(ft) end
        ISFeedingTroughMenu.onInfo(P.o, S.p)
    end)
    waitFor(5, 600, function() return H.kind() == "trough" and H.zone(row()) ~= nil end, function(ok)
        if not need(ok, "c16-B4 set-up: the trough's card is up with the carrots to add", tostring(H.kind()) .. ", " .. row()) then return end
        H.press(row())
    end)
    for _ = 1, 2 do step(4, function() H.press(row()) end) end
    -- c16-B4 (before: each press emptied his queue first, so only the last carrot got there)
    waitFor(4, 1500, function() return H.queueN() == 0 end, function(ok)
        local there, carried = H.countIn(P.o:getContainer(), ft), H.countIn(S.p:getInventory(), ft) - P.had
        Q.check(ok and there == 4 and carried == 0, "c16-B4: three quick presses of Add put three carrots in the trough beside the one there",
            there .. " in the trough, " .. carried .. " of 3 still carried" .. (ok and "" or ", still moving"))
    end)
end
part(partTrough)

-- ===================================================================== the placement card: the turn slider's right end
local function partTurn()
    step(2, function()
        H.home()
        local sq = H.freeSq(RING)
        if not need(sq ~= nil, "c15-B4 set-up: a free square beside him for the hammer", "none") then return end
        local it = sq:AddWorldInventoryItem("Base.Hammer", 0.5, 0.5, 0)
        P.it = it
        H.later("hammer", function()
            H.closeCard()
            local wi = it and it:getWorldItem()
            if wi then
                sq:transmitRemoveItemFromSquare(wi)
                wi:removeFromWorld()
                wi:removeFromSquare()
                it:setWorldItem(nil)
            end
            S.used[H.key(sq)] = nil
        end)
        if not need(it ~= nil and it:getWorldItem() ~= nil, "c15-B4 set-up: a hammer on the ground", tostring(it)) then return end
        ZeD.ObjectCards.open(S.p, "place3d", it:getWorldItem())
    end)
    waitFor(5, 600, function() return H.kind() == "place3d" and H.zone("p3:turn:z") ~= nil and H.still() end, function(ok)
        if not need(ok, "c15-B4 set-up: the placement card is up with its turn sliders", tostring(H.kind())) then return end
        local c = H.card()
        c._followId, c._jumpTo = nil, "p3:turn:z"      -- (the slider scrolled into view, as the pad's step onto it does)
    end)
    step(6, function()
        local c, z = H.card(), H.zone("p3:turn:z")
        if not need(z ~= nil and z.drag ~= nil, "c15-B4 set-up: the slider for the turn on the ground can be dragged", tostring(z)) then return end
        P.was = P.it:getWorldZRotation()
        P.x, P.y = math.floor(c:getAbsoluteX() + z.x + z.w - 2), math.floor(c:getAbsoluteY() + z.y + z.h / 2)
        H.mouse(P.x, P.y, false)
    end)
    step(3, function() H.mouse(P.x, P.y, true) end)
    -- c15-B4 (before: the right end gave 360, which is 0, and the slider's block jumped to the left end)
    step(4, function()
        local got = P.it:getWorldZRotation()
        H.mouse(P.x, P.y, false)
        Q.check(math.floor(got + 0.5) == 359, "c15-B4: the turn slider pulled to its right end stays there, at 359 degrees",
            string.format("%.0f before, %.0f after", P.was, got))
    end)
    step(3, function() H.back("mouse") end)
end
part(partTurn)

-- ===================================================================== a washer and a dryer: the pad's way back
function H.laundryTile(cls)
    for i = 0, 47 do
        local name = "appliances_laundry_01_" .. i
        local spr = getSprite(name)
        local props = spr and spr:getProperties()
        if props and props:has("IsoType") and props:get("IsoType") == cls then return name end
    end
    return nil
end
local function partLaundry()
    local GEARS = "obj:ZeDLaundry"
    local function gearsUp()
        local cc = RT.ww()._mainContent and RT.ww()._mainContent._cc
        for _, h in ipairs(cc and cc.hits or {}) do if h.key == GEARS then return true end end
        return false
    end
    local function onGears() return H.focusId("worldCtl", "worldCtl:" .. GEARS) end
    step(2, function()
        local my = P
        my.objs = {}
        H.home()
        H.later("laundry", function()
            H.closeCard()
            for _, o in ipairs(my.objs) do H.takeObj(o) end
            RT.ww()._containersDirty = true
        end)
        for i, cls in ipairs({ "IsoClothingWasher", "IsoClothingDryer" }) do
            local tile, sq = H.laundryTile(cls), H.freeSq(RING)
            if not need(tile ~= nil and sq ~= nil, "animals1-2 set-up: a washer and a dryer beside him", cls .. ": tile " .. tostring(tile) .. ", square " .. tostring(sq ~= nil)) then return end
            local o
            if i == 1 then o = IsoClothingWasher.new(getCell(), sq, getSprite(tile)) else o = IsoClothingDryer.new(getCell(), sq, getSprite(tile)) end
            my.objs[i] = o
            o:createContainersFromSpriteProperties()
            sq:AddSpecialObject(o)
            if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
        end
        my.cont = my.objs[1]:getContainer()
        if not need(my.cont ~= nil, "animals1-2 set-up: the washer has a drum", "no container") then return end
        my.cont:setExplored(true)
        my.cont:AddItem("Base.Tshirt_WhiteTINT")
        RT.worldTab("loot")
        RT.ww()._containersDirty = true
    end)
    step(20, function() ZeD_WorldWindow.selectContainer(P.cont, 120, S.pn) end)
    waitFor(5, 900, gearsUp, function(ok)
        if not need(ok, "animals1-2 set-up: the washer's list has the gears button", "not drawn") then return end
        H.padOn()
    end)
    H.btn("A", Joypad.AButton, onGears)
    waitFor(5, 300, function() return H.kind() == "laundry" and H.zone("oc:next") ~= nil end, function(ok)
        need(ok, "animals1-2 set-up: A on the gears opens the washer's card with the arrows", tostring(H.kind()) .. ", next " .. tostring(H.zone("oc:next") ~= nil))
    end)
    H.btn("B", Joypad.BButton, function() return true end)
    step(15, function()
        -- (a guard: right before and after)
        need(H.kind() == nil and H.padZone() == "worldCtl", "animals1-2 set-up: with no arrow pressed, B closes the card and the pad is on the gears again",
            "card " .. tostring(H.kind()) .. ", pad on " .. tostring(H.padZone()))
    end)
    H.btn("A", Joypad.AButton, onGears)
    waitFor(5, 300, function() return H.kind() == "laundry" and H.zone("oc:next") ~= nil end, function(ok)
        if not need(ok, "animals1-2 set-up: A on the gears opens the card again", tostring(H.kind())) then return end
        H.press("oc:next")
    end)
    step(20, function() H.press("oc:prev") end)
    step(15, H.nothing)
    H.btn("B", Joypad.BButton, function() return H.kind() == "laundry" end)
    -- animals1-2 (open: the tables the arrows step to do not have the way back, so the pad lands on the item list)
    step(15, function()
        Q.check(H.kind() == nil and H.padZone() == "worldCtl", "animals1-2 (open): after the arrows to the dryer and back, B lands on the gears that opened the card",
            "card " .. tostring(H.kind()) .. ", pad on " .. tostring(H.padZone()))
    end)
end
part(partLaundry)

-- ===================================================================== stations in the Craft tab
function H.craft() return RT.ww()._craftState end
-- the drawn boxes of a kind in the Craft tab
function H.boxes(kind)
    local out, st = {}, H.craft()
    for _, z in ipairs(st and st.zones or {}) do if z.type == kind then out[#out + 1] = z end end
    return out
end
-- an entity built beside him with the game's own build code (as rt_cards.lua builds its rack): what is new there
function H.findInfo(full)
    local infos = SpriteConfigManager.GetObjectInfoList()
    for i = 0, infos:size() - 1 do
        local info = infos:get(i)
        local parent = info:getScript() and info:getScript():getParent()
        if parent and tostring(parent:getScriptObjectFullType()) == full then return info end
    end
    return nil
end
function H.objsAt(cx, cy, r)
    local set = {}
    for y = cy - r, cy + r do
        for x = cx - r, cx + r do
            local sq = getCell():getGridSquare(x, y, 0)
            local l = sq and sq:getObjects()
            for i = 0, (l and l:size() or 0) - 1 do set[l:get(i)] = true end
        end
    end
    return set
end
function H.around(r) return H.objsAt(S.hx, S.hy, r) end
function H.build(full, offsets)
    local info = H.findInfo(full)
    if not info then return nil, "the game has no " .. full end
    for _, o in ipairs(offsets) do
        local sq = H.sq(o[1], o[2])
        if H.isFree(sq) then
            local x, y = sq:getX(), sq:getY()
            local before = H.objsAt(x, y, 2)
            local cheat = S.p:isBuildCheat()
            S.p:setBuildCheat(true)
            local okB, err = pcall(function()
                local b = ISBuildIsoEntity:new(S.p, info, 1, ISInventoryPaneContextMenu.getContainers(S.p))
                b.buildCheat = true
                b.player = S.pn
                b.sq = sq
                if b:isValid(sq) then b:create(x, y, 0, false, nil) end
            end)
            S.p:setBuildCheat(cheat)
            if not okB then return nil, tostring(err) end
            local new = {}
            for obj in pairs(H.objsAt(x, y, 2)) do if not before[obj] then new[#new + 1] = obj end end
            if #new > 0 then return new end
        end
    end
    return nil, "no room beside him"
end
-- the game's own station windows shut (OpenWindow on a station ZeD takes opens none; one a mod's hook left up goes)
function H.closeStationWindows()
    local pl = ISEntityUI.players and ISEntityUI.players[S.pn]
    local up = {}
    for _, w in pairs(pl and pl.windows or {}) do if w and w.instance then up[#up + 1] = w.instance end end
    for _, inst in ipairs(up) do if inst.close then inst:close() else inst:removeFromUIManager() end end
end

-- ===================================================================== an herb drying rack
local function partRack()
    local ST = ZeD.Stations
    local function mid(z) return z.y + z.h / 2 end
    step(2, function()
        local my = P
        my.objs = {}
        H.home()
        ST.unbind(S.p)
        H.later("rack", function()
            H.stop()
            ST.unbind(S.p)
            H.closeStationWindows()
            for _, o in ipairs(my.objs) do H.takeObj(o) end
            RT.worldTab("loot")
        end)
        local objs, why = H.build("Base.Herb_Drying_Rack", RING)
        my.objs = objs or {}
        for _, o in ipairs(my.objs) do
            local m = ST.call(o, "getMasterObject") or o
            if not my.rack and ST.classify(m, true) == "machine" then my.rack = m end
        end
        if not need(my.rack ~= nil, "c19-B1 set-up: an herb drying rack built beside him", tostring(why or (#my.objs .. " objects, none a machine"))) then return end
        -- c50-B7 (before: a station whose script names a function of a mod's own to open it opened in the Craft tab, and
        -- the mod's window never came). The function is planted for one call
        if ZeD.CardWindows then
            local was, n = ISEntityUI.GetCustomOpenWindowFunc, 0
            ISEntityUI.GetCustomOpenWindowFunc = function() return function() n = n + 1 end end
            local okO, err = pcall(ISEntityUI.OpenWindow, S.p, my.rack)
            ISEntityUI.GetCustomOpenWindowFunc = was
            Q.check(okO and n == 1 and ST.current(S.p) == nil, "c50-B7: a station with a mod's own window opens that window",
                okO and ("the mod's window opened " .. n .. " times, the Craft tab took the station " .. tostring(ST.current(S.p) ~= nil)) or err)
            ST.unbind(S.p)
        else
            Q.skip("c50-B7: a station with a mod's own window opens that window", "1.2 only")
        end
    end)
    step(4, function()
        for _, k in ipairs({ "Basil", "Chamomile", "Chives", "Cilantro", "Marigold", "MintHerb", "Oregano", "Parsley", "Rosemary", "Sage", "Thyme" }) do
            RT.give("Base." .. k)
        end
        ISEntityUI.OpenWindow(S.p, P.rack)
    end)
    waitFor(10, 900, function() return RT.ww()._activeTab == "craft" and #H.boxes("mAdd") >= 8 and H.still() end, function(ok)
        if not need(ok, "c19-B1 set-up: the Craft tab shows the rack with the herbs to add", tostring(RT.ww()._activeTab) .. ", " .. #H.boxes("mAdd") .. " rows with Add") then return end
        RT.ww():setHeight(ZeD.T.px(320))
        H.later("height", H.heightBack)
    end)
    -- (the view at its top, then at its end: how far a row moves between the two says where to scroll to)
    step(12, function() H.craft().scroll:setScrollPos(0) end)
    step(5, function()
        P.top = H.boxes("mAdd")[1]
        H.craft().scroll:setScrollPos(1)
    end)
    step(5, function()
        local sc, list = H.craft().scroll, H.boxes("mAdd")
        local span = P.top and list[1] and P.top.y - list[1].y or 0
        local want = sc.y - ZeD.T.px(ST.BAND_H) / 2      -- (the middle of the band over the rows)
        local pos = nil
        for _, z in ipairs(list) do
            local at = (mid(z) + span - want) / math.max(1, span)
            if not pos and at >= 0 and at <= 1 then pos = at end
        end
        if not need(sc.visible and span > 0 and pos ~= nil, "c19-B1 set-up: in a low window a row of the rack goes under the band",
            "scrolls " .. tostring(sc.visible) .. ", by " .. math.floor(span) .. " px, " .. #list .. " rows") then return end
        sc:setScrollPos(pos)
    end)
    step(5, function()
        local sc, band = H.craft().scroll, ZeD.T.px(ST.BAND_H)
        local under, seen = nil, nil
        for _, z in ipairs(H.boxes("mAdd")) do
            if not under and mid(z) >= sc.y - band + 2 and mid(z) < sc.y - 2 then under = z end
            if not seen and z.y >= sc.y + 2 and z.y + z.h <= sc.y + sc.height - 2 then seen = z end
        end
        if not need(under ~= nil and seen ~= nil, "c19-B1 set-up: one row lies under the band and one in sight", "under it " .. tostring(under ~= nil) .. ", in sight " .. tostring(seen ~= nil)) then return end
        -- c19-B1 (before: a press on the band added the herb of the row that had scrolled under it)
        H.stop()
        H.tap(under)
        local n = H.queueN()
        H.stop()
        Q.check(n == 0, "c19-B1: a press on the station's band does not add the row scrolled under it", n .. " actions queued")
        H.tap(seen)
        n = H.queueN()
        H.stop()
        Q.check(n > 0, "c19-B1 (guard): Add on a row in sight adds it", n .. " actions queued")
    end)
end
part(partRack)

-- ===================================================================== nine stoves
local function partStoves()
    local ST = ZeD.Stations
    local function focused()
        local el = RT.focus().getFocusedElement(RT.ww())
        return el and el.id or nil
    end
    local function pop() return ZeD.StationPopout.get(S.pn) end
    step(2, function()
        local my = P
        my.stoves = {}
        H.home()
        ST.unbind(S.p)
        H.later("stoves", function()
            ZeD.StationPopout.close(S.p)
            ST.unbind(S.p)
            for _, o in ipairs(my.stoves) do H.takeObj(o) end
            RT.worldTab("loot")
        end)
        local spr = getSprite("appliances_cooking_01_0")
        for _ = 1, 9 do
            local sq = spr and H.freeSq(NEAR)
            if sq then
                local o = IsoStove.new(getCell(), sq, spr)
                my.stoves[#my.stoves + 1] = o
                o:createContainersFromSpriteProperties()
                sq:AddSpecialObject(o)
                if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
            end
        end
        if not need(#my.stoves >= 8, "c20-B2 set-up: eight or nine stoves around him", #my.stoves .. " set down") then return end
        ST.open(S.p, my.stoves[1])
    end)
    waitFor(10, 600, function() return RT.ww()._activeTab == "craft" and #H.boxes("stationDropdown") > 0 end, function(ok)
        if not need(ok, "c20-B2 set-up: the nearest stove is open in the Craft tab, with the station select", tostring(RT.ww()._activeTab)) then return end
        H.padOn()
    end)
    H.btn("A", Joypad.AButton, function() return H.focusId("worldTabContent", "craft:stDrop") end)
    waitFor(5, 300, function() return H.craft().stDropdownOpen == true and #(H.craft()._stRows or {}) >= 10 end, function(ok)
        local rows = H.craft()._stRows or {}
        if not need(ok, "c20-B2 set-up: A opens the station list with ten rows or more", "open " .. tostring(H.craft().stDropdownOpen) .. ", " .. #rows .. " rows") then return end
        P.last = rows[#rows]
        P.lastId = ST.rowFocusId("craft", P.last)
        P.downs = 0
        -- (the list's stops are its drawn rows, and it is drawn a frame after A: the mark went out to the tabs then)
        local on = tostring(focused())
        Q.check(on:sub(1, 9) == "craft:st:", "c20-B2 A on the Station box puts the mark on the list it opens", "on " .. on)
    end)
    -- c20-B2 (before: Down on the ninth row shown went nowhere, so the rows below it could not be reached with the pad)
    waitFor(3, 420, function()
        if focused() == P.lastId then return true end
        P.f = (P.f or 0) + 1
        if P.f % 5 == 0 and P.downs < 60 then P.downs = P.downs + 1; RT.padDir("down", RT.ww()) end
        return false
    end, function(ok)
        P.reached = ok
        P.stopped = focused()
    end)
    H.btn("A", Joypad.AButton, function() return P.reached == true end)
    step(6, function()
        local cur = ST.current(S.p)
        Q.check(P.reached and cur ~= nil and cur.key == P.last.st.key, "c20-B2: the D-pad reaches the last row of a long station list, and A picks it",
            "after " .. P.downs .. " presses on " .. tostring(P.stopped) .. " (last " .. tostring(P.lastId) .. "), bound " .. tostring(cur and cur.key))
        H.back("pad")
        H.craft().stDropdownOpen = false
    end)
    -- the full oven in its own window, in the Simple look (one row a thing inside)
    step(5, function()
        local look, cur = ZeD.Settings.lookStyleOption, ST.current(S.p)
        local cont = cur and cur.obj and cur.obj:getContainer()
        if not need(look ~= nil and cont ~= nil, "c19-B3 set-up: a stove is bound", tostring(cur and cur.key)) then return end
        local was = look:getValue()
        look:setValue(2)
        H.later("look", function() look:setValue(was) end)
        for _ = 1, 45 do cont:AddItem("Base.Spoon") end
        H.padOn()
        P.dn, P.f2 = 0, 0
    end)
    -- st-2: without power the station box and the button to its own window are the only stops in the tab; what is
    -- inside has none, and lay under the window's foot for good
    waitFor(5, 200, function() return H.focusId("worldTabContent", "craft:stDrop") end, function(ok)
        need(ok, "st-2 set-up: the mark is on the Station box", tostring(focused()))
    end)
    waitFor(3, 500, function()
        local sc = H.craft().scroll
        if sc and sc.visible and sc.scrollPos >= 0.999 then return true end
        P.f2 = P.f2 + 1
        if P.f2 % 5 == 0 and P.dn < 70 then P.dn = P.dn + 1; RT.padDir("down", RT.ww()) end
        return false
    end, function(ok)
        local sc = H.craft().scroll
        Q.check(ok, "st-2 in the Craft tab the D-pad reads a full oven's list to its end", P.dn .. " presses, at " .. tostring(sc and sc.scrollPos) .. ", on " .. tostring(focused()))
        H.back("pad")
        if sc then sc:setScrollPos(0) end
    end)
    waitFor(12, 300, function() return #H.boxes("popout") > 0 end, function(ok)
        if not need(ok, "c19-B3 set-up: the stove's view has the button to its own window", "not drawn") then return end
        H.tap(H.boxes("popout")[1])
    end)
    waitFor(5, 300, function() return pop() ~= nil and pop():isVisible() and pop().state.scroll ~= nil end, function(ok)
        need(ok, "c19-B3 set-up: the stove is in its own window", tostring(pop()))
    end)
    step(15, function()
        local w = pop()
        if not need(w ~= nil and w:isVisible(), "c19-B3 set-up: the stove's window stays up", tostring(w)) then return end
        local y, h, sc = w:getY(), w:getHeight(), w.state.scroll
        -- c19-B3 (before: with 45 things in it the window was taller than the screen, its title bar above the top edge)
        Q.check(y >= 0 and y + h <= S.sh and sc.visible == true, "c19-B3: the own window of an oven with 45 things in it stays on the screen and scrolls",
            "from " .. math.floor(y) .. " to " .. math.floor(y + h) .. " of " .. S.sh .. ", scrolls " .. tostring(sc.visible))
        w.getMouseX, w.getMouseY = function() return -1 end, function() return -1 end     -- (the wheel is asked with the pointer on no knob)
        H.later("popMouse", function() w.getMouseX, w.getMouseY = nil, nil end)
        for _ = 1, 80 do if sc.scrollPos < 0.999 then w:onMouseWheel(1) end end
        P.wheel = sc.scrollPos
        sc:setScrollPos(0)
        P.n = 0
        -- (the window as with the controller on it: without it there is no mark, and the list does not follow it)
        ZeD.StationPopout.qaJoy = true
        H.later("popJoy", function() ZeD.StationPopout.qaJoy = nil end)
    end)
    -- c19-B3 (before: neither the wheel nor the D-pad moved what is inside)
    waitFor(2, 200, function()
        local sc = pop() and pop().state.scroll
        if not sc or sc.scrollPos >= 0.999 or P.n >= 60 then return true end
        P.n = P.n + 1
        pop():onJoypadDirDown()
        return false
    end, function()
        local at = pop() and pop().state.scroll.scrollPos or -1
        Q.check(P.wheel >= 0.999 and at >= 0.999, "c19-B3: the wheel and the D-pad both reach the last thing in it",
            string.format("the wheel to %.2f, the D-pad to %.2f in %d presses", P.wheel, at, P.n))
        H.back("popJoy")
        H.back("popMouse")
    end)
end
part(partStoves)

-- ===================================================================== a hen house, three zones, three ewes, a cockerel
function H.animals()
    local out, it = {}, getCell():getAnimals():iterator()
    while it:hasNext() do
        local a = it:next()
        if a then out[#out + 1] = a end
    end
    return out
end
function H.spawn(kind, x, y, list)
    local a = addAnimal(getCell(), x, y, 0, kind, AnimalDefinitions.getDef(kind):getBreeds():get(0))
    if not a then return nil end
    a:getModData().ZeDQA_spawned = true
    list[#list + 1] = a
    a:setDebugStress(0)
    local b = a:getBehavior()
    if b then b:setBlockMovement(true) end
    return a
end
-- an animal out of the game, off its perch first when it sits in a hen house
function H.animalAway(a)
    local h = a:getHutch()
    if h then
        h:tryFindAndRemoveAnimalFromNestBox(a)
        h:removeAnimal(a)
    end
    for _, x in ipairs(H.animals()) do
        if x == a then a:removeFromWorld(); a:removeFromSquare() end
    end
end
-- the squares a hen house takes, its entry and the one beside it: all free?
function H.hutchRoom(dx, dy)
    for _, o in ipairs({ { 0, 0 }, { 1, 0 }, { 0, -1 }, { 1, -1 }, { 0, 1 }, { 1, 1 } }) do
        if not H.isFree(H.sq(dx + o[1], dy + o[2])) then return false end
    end
    return true
end
function H.hutchOn(dx, dy)
    local def, sq = HutchDefinitions.hutchs.hutchhen, H.sq(dx, dy)
    local h = IsoHutch.new(sq, true, def.baseSprite, def, nil)
    h:transmitCompleteItemToClients()
    return sq
end
-- the hen house on that square, its doors shut and its floor clean
function H.hutchAt(sq)
    local h = H.objOn(sq, "IsoHutch")
    h = h and (h:getHutch() or h) or nil
    if h then
        if h:isOpen() then h:toggleDoor() end
        if h:isEggHatchDoorOpen() then h:toggleEggHatchDoor() end
        h:setHutchDirt(0)
    end
    return h
end
-- the eggs in its boxes; take = true: each one out of the game
function H.eggs(h, take)
    local n = 0
    for b = 0, h:getMaxNestBox() do
        local nb = h:getNestBox(b)
        local has = nb and nb:getEggsNb() or 0
        n = n + has
        for _ = 1, take and has or 0 do nb:removeEgg(0) end
    end
    return n
end
function H.hutchOff(h)
    H.eggs(h, true)
    h:removeHutch()
end
-- the script's own zones (their names start with ZQ), one of a run that was cut short too
function H.ownZones()
    local out, all = {}, DesignationZoneAnimal.getAllZones()
    for i = 0, all:size() - 1 do
        local z = all:get(i)
        if string.sub(tostring(z:getName()), 1, 3) == "ZQ " then out[#out + 1] = z end
    end
    return out
end
function H.zonesOff()
    for _, z in ipairs(H.ownZones()) do DesignationZoneAnimal.removeZone(z, true) end
end
function H.animalsTab()
    if not RT.worldTab("animals") then ZeD_WorldWindow.openTab(S.pn, "animals") end
end

local function partRanch()
    local AT, AP = ZeD.AnimalsTab, ZeD.AnimalsAlertPoller
    local function st() return AT.getState(RT.ww()) end
    local function refresh() AP.refreshCache(S.pn) end
    -- a zone's card on the overview (the cards stand in the order of the poller's list)
    local function cardOf(zone)
        for i, z in ipairs(AP.getZoneList(S.pn)) do
            if z == zone then return (RT.ww()._animalsZoneCardZones or {})[i] end
        end
        return nil
    end
    -- an animal's drawn row in one of the tab's lists
    local function rowOf(list, a)
        for _, r in ipairs(list or {}) do if r.animal == a then return r end end
        return nil
    end
    local function sub(id)
        for _, z in ipairs(RT.ww()._animalsSubmodeZones or {}) do if z.id == id then return z end end
        return nil
    end
    local function back() return H.tap(RT.ww()._animalsBreadcrumbZone) end
    local function page() return st().submode .. " " .. st().view .. " " .. tostring(st().zoneName) end
    local function boxHas()
        local e = RT.ww()._animalsRenameEntry
        return e ~= nil and e:isFocused() == true
    end
    -- the next few checks start from the overview, also when the ones before them could not be made
    local function chapter()
        Q.step(2, function()
            P.ok = P.base == true
            if P.ok then AT.switchSubmode(RT.ww(), "ranch") end
        end)
        Q.step(10, H.nothing)
    end

    step(2, function()
        local my, w = P, RT.ww()
        local dp, ov = w._drawerPanel, w._animalsOverviewState
        local gx, gy = rawget(dp, "getMouseX"), rawget(dp, "getMouseY")
        my.animals, my.hutches, my.spots = {}, {}, {}
        H.home()
        H.zonesOff()
        H.later("ranch", function()
            H.stop()
            H.closeCard()
            dp.getMouseX, dp.getMouseY = gx, gy
            AT.switchSubmode(w, "ranch")
            w._animalsOverviewState = ov
            for _, sq in ipairs(my.spots) do S.used[H.key(sq)] = nil end
            for _, a in ipairs(my.animals) do H.animalAway(a) end
            for _, h in ipairs(my.hutches) do H.hutchOff(h) end
            H.zonesOff()
            AP.refreshCache(S.pn)
            H.home()
            RT.worldTab("loot")
        end)
        -- (the page's own pointer is off it, wherever the mouse lies: nothing on it is hovered)
        dp.getMouseX, dp.getMouseY = function() return -1 end, function() return -1 end
        -- (the hen house first: a zone looks for the hen houses on its squares when it is made)
        for _, o in ipairs({ { 4, -4 }, { 4, -5 }, { 5, -4 }, { 5, -5 }, { 4, -3 } }) do
            if not my.at and H.hutchRoom(o[1], o[2]) then my.at = o end
        end
        if not need(my.at ~= nil, "c01-B1 set-up: free ground for a hen house", "none of the five places") then return end
        my.hsq = H.hutchOn(my.at[1], my.at[2])
    end)
    Q.waitMs(800)
    step(2, function()
        local my, w = P, RT.ww()
        my.hutches[1] = H.hutchAt(my.hsq)
        if not need(my.hutches[1] ~= nil, "c01-B1 set-up: the hen house stands", "none on its square") then return end
        my.hen = H.spawn("hen", 0, 0, my.animals)
        if not need(my.hen ~= nil, "c01-B1 set-up: a hen", "none made") then return end
        my.hen:getData():setPreferredHutchPosition(0)
        my.hutches[1]:addAnimalInside(my.hen)
        local function zone(name, x1, y1, x2, y2)
            return DesignationZoneAnimal.new(name, S.hx + x1, S.hy + y1, 0, S.hx + x2, S.hy + y2, true)
        end
        my.coop = zone("ZQ Coop", 2, -8, 9, -1)
        my.z1 = zone("ZQ Twin", -8, -8, -3, -3)
        my.z2 = zone("ZQ Twin", -8, 1, -3, 6)
        my.ewe1 = H.spawn("ewe", S.hx - 6, S.hy - 6, my.animals)
        my.ewe2 = H.spawn("ewe", S.hx - 6, S.hy + 3, my.animals)
        if not need(my.ewe1 ~= nil and my.ewe2 ~= nil, "c01-B2 set-up: a ewe for each of the two zones with one name", tostring(my.ewe1) .. ", " .. tostring(my.ewe2)) then return end
        -- (a high window, and the two sections not asked for shut, so every card is in sight)
        w:setY(40)
        w:setHeight(math.min(1900, S.sh - 80))
        H.later("height", H.heightBack)
        w._animalsOverviewState = { alertsExpanded = true, zonesExpanded = true, totalsExpanded = false, nearExpanded = false }
        AT.switchSubmode(w, "ranch")
        H.animalsTab()
    end)
    step(40, function()
        P.hen:getStats():set(CharacterStat.HUNGER, 0.9)
        refresh()
    end)
    waitFor(8, 300, function() return RT.ww()._activeTab == "animals" and cardOf(P.coop) ~= nil and cardOf(P.z1) ~= nil and cardOf(P.z2) ~= nil and H.still() end, function(ok)
        local w = RT.ww()
        local clip, low = w._animalsOvClip, 0
        for _, z in ipairs({ P.coop, P.z1, P.z2 }) do
            local c = cardOf(z)
            if c and c.y + c.h > low then low = c.y + c.h end
        end
        if not need(ok and clip ~= nil and low <= clip.y + clip.h, "c01-B1 set-up: the Animals tab shows the three zones' cards",
            tostring(w._activeTab) .. ", " .. page() .. ", " .. #(w._animalsZoneCardZones or {}) .. " cards, the lowest to " .. math.floor(low)) then return end
        P.base = true
        P.key2 = AP.getSummaryOf(P.z2, S.pn).key
        -- c01-B1 (before: 0: a bird shut in a hen house was in none of the lists)
        local n = AP.getSummaryOf(P.coop, S.pn).count
        Q.check(n == 1, "c01-B1: the zone's card counts the hen inside the hen house", n .. " counted, " .. P.hutches[1]:getAnimalInside():size() .. " inside")
        -- c01-B1 (before: a hungry hen in there had no alert)
        local row = rowOf(w._animalsAlertZones, P.hen)
        local btn = row and row.btn
        Q.check(btn ~= nil and not btn.ok and btn.why == ZeD.tr("UI_ZeD_Animals_OutOfReach"), "c01-B1: the hungry hen inside has an alert, its button greyed with the reason",
            row and ("button lit " .. tostring(btn and btn.ok) .. ", says " .. tostring(btn and btn.why)) or "no alert of hers")
        H.tap(cardOf(P.coop))
    end)
    step(10, function()
        local rows = RT.ww()._animalsRosterZones or {}
        -- c01-B1 (before: an empty list)
        Q.check(st().view == "zone" and #rows == 1 and rowOf(rows, P.hen) ~= nil, "c01-B1: the zone's page lists the hen inside", page() .. ", " .. #rows .. " rows")
        if not need(st().view == "zone" and RT.ww()._animalsZoneHelpZone ~= nil, "c21-S2 set-up: the zone's page shows its help button", page()) then return end
        P.note = H.count("note", ZeD.WorldRoutes, "zoneNoteLead")
    end)
    step(40, function()
        H.back("note")
        -- c21-S2 (before: read and cleaned up again on every drawn frame of the page)
        Q.check(P.note.n == 0, "c21-S2: the help button's line is not worked out while nothing points at the button", P.note.n .. " times in 40 frames")
    end)

    -- two zones of one name
    chapter()
    step(1, function() AnimalContextMenu.onCheckZone(P.z2, S.p) end)
    step(10, function()
        -- c01-B2, the world menu's Check zone (before: the page of the first zone of that name. On the stable line it still is)
        Q.check(st().view == "zone" and st().zoneName == P.key2, "c01-B2" .. (ZeD.CardWindows and "" or " (open)") .. ": Check zone on the second of two zones with one name opens its own page",
            page() .. ", its own is " .. tostring(P.key2))
    end)
    chapter()
    step(1, function() H.tap(cardOf(P.z2)) end)
    step(10, function()
        local rows = RT.ww()._animalsRosterZones or {}
        -- c01-B2 (before: the second card opened the first zone's page, with the first zone's ewe)
        Q.check(st().view == "zone" and #rows == 1 and rows[1].animal == P.ewe2, "c01-B2: the card of the second zone opens its own page with its own ewe",
            page() .. ", " .. #rows .. " rows, the first zone's ewe there " .. tostring(rowOf(rows, P.ewe1) ~= nil))
        if not need(st().view == "zone", "c02-B7 set-up: a zone's page is open", page()) then return end
        -- (the pad's way in: Rename from the menu on the zone's card)
        AT.zoneAct(RT.ww(), "rename", false, "animals:zonecard:" .. tostring(st().zoneName))
        if not need(RT.ww()._animalsRenaming == true and RT.ww()._animalsRenameEntry ~= nil, "c02-B7 set-up: Rename opens the name's box", tostring(RT.ww()._animalsRenaming)) then return end
        RT.ww()._animalsRenameEntry:setText("ZQ Coop")
    end)
    step(5, function()
        AT.zoneAct(RT.ww(), "save", false)
        -- c02-B7 (before: handled as a save: back to the overview, the name typed lost)
        Q.check(st().view == "zone" and RT.ww()._animalsRenaming == true and P.z2:getName() == "ZQ Twin", "c02-B7: Save with a name another zone has keeps the box open",
            page() .. ", box open " .. tostring(RT.ww()._animalsRenaming) .. ", its name " .. tostring(P.z2:getName()))
    end)
    step(5, function()
        local had = boxHas()
        H.tap(RT.ww()._animalsRenameCancelBtn)
        -- c02-B8 (before: the hidden box kept the keyboard, and no key did anything until a click)
        Q.check(had and not boxHas(), "c02-B8: Cancel takes the keyboard from the name's box", "had it before " .. tostring(had) .. ", after " .. tostring(boxHas()))
    end)
    chapter()
    step(1, function() H.tap(cardOf(P.z2)) end)
    step(10, function()
        local w = RT.ww()
        H.tap(w._animalsZoneRenameBtn or w._animalsZoneNameZone)
        if not need(st().view == "zone" and w._animalsRenaming == true, "c01-B2 set-up: Rename on the second zone's page opens the box", page() .. ", box open " .. tostring(w._animalsRenaming)) then return end
        w._animalsRenameEntry:setText("ZQ Second")
    end)
    step(5, function()
        H.tap(RT.ww()._animalsRenameSaveBtn)
        -- c01-B2 (before: the first zone of that name got the new one)
        Q.check(P.z2:getName() == "ZQ Second" and P.z1:getName() == "ZQ Twin", "c01-B2: Rename on the second zone's page renames that zone",
            "the first is " .. tostring(P.z1:getName()) .. ", the second " .. tostring(P.z2:getName()))
    end)

    -- a ewe in no zone, at Husbandry 3
    chapter()
    step(1, function()
        local my, p, perk = P, S.p, Perks.Husbandry
        local xp = p:getXp()
        local lvl, was = p:getPerkLevel(perk), xp:getXP(perk)
        H.later("husbandry", function()
            p:setPerkLevelDebug(perk, lvl)
            xp:setXPToLevel(perk, lvl)
            local gap = was - xp:getXP(perk)
            if math.abs(gap) > 0.001 then xp:AddXPNoMultiplier(perk, gap) end
        end)
        p:setPerkLevelDebug(perk, 3)
        local sq = H.freeSq(RING)
        if not need(sq ~= nil and p:getPerkLevel(perk) == 3, "c02-B4 set-up: Husbandry 3 and a free square beside him", "Husbandry " .. tostring(p:getPerkLevel(perk)) .. ", square " .. tostring(sq ~= nil)) then return end
        my.spots[#my.spots + 1] = sq
        my.ewe3 = H.spawn("ewe", sq:getX(), sq:getY(), my.animals)
    end)
    step(40, function()
        refresh()
        AnimalContextMenu.onAnimalInfo(P.ewe3, S.p)
    end)
    step(12, function()
        if not need(st().view == "animal" and st().animalRef == P.ewe3 and st().zoneName == nil, "c02-B4 set-up: the Info of a ewe in no zone opens her page", page()) then return end
        H.listen()
    end)
    step(4, function()
        H.back("words")
        local vit, breed = H.said(ZeD.tr("UI_ZeD_Animals_HdrVitals")), H.said(ZeD.tr("UI_ZeD_Animals_HdrBreeding"))
        -- c02-B4 (before: the head Breeding stood there with nothing under it)
        Q.check(vit and not breed, "c02-B4: at Husbandry 3 her page has no empty Breeding section", "Vitals drawn " .. tostring(vit) .. ", Breeding drawn " .. tostring(breed))
        P.ewe3:getStats():set(CharacterStat.HUNGER, 0.9)
        P.ewe3:setDebugStress(50)
    end)
    waitFor(5, 300, function()
        local src = AT._srcCache
        return src ~= nil and src.animal == P.ewe3 and #src.list > 0
    end, function() H.listen() end)
    step(4, function()
        H.back("words")
        local src = AT._srcCache
        local list = src and src.animal == P.ewe3 and src.list or {}
        local line = table.concat(list, ", ")
        -- c02-B3 (before: the line began with an arrow's three bytes, drawn as three odd letters)
        Q.check(#list > 0 and H.said(line), "c02-B3: the line of what troubles her has nothing odd in front of it", #list .. " things: " .. line)
        back()
        -- c02-B6 (before: to the page of a zone there is none of, blank for a frame)
        Q.check(st().view == "overview", "c02-B6: Back from an animal in no zone goes to the overview", page())
    end)

    -- the Butcher list
    chapter()
    step(1, function()
        local my, sq = P, H.freeSq(RING)
        if not need(sq ~= nil, "c02-B2 set-up: a free square beside him for a cockerel", "none") then return end
        my.spots[#my.spots + 1] = sq
        my.cock = H.spawn("cockerel", sq:getX(), sq:getY(), my.animals)
    end)
    step(40, function()
        refresh()
        H.tap(sub("butcher"))
    end)
    step(20, function()
        if not need(st().submode == "butcher" and P.cock ~= nil and rowOf(RT.ww()._animalsButcherZones, P.cock) ~= nil, "c02-B2 set-up: the Butcher list has the cockerel's row",
            page() .. ", " .. #(RT.ww()._animalsButcherZones or {}) .. " rows") then return end
        P.t0 = getTimestampMs()
        P.weighed = H.count("weigh", ZeD.AnimalsData, "getWeight")
    end)
    step(40, function()
        local n, ms, all = P.weighed.n, getTimestampMs() - P.t0, #AP.getAllAnimals(S.pn)
        H.back("weigh")
        -- c02-S2 (before: every animal weighed and the list sorted on every drawn frame, so 40 times here. Now each half
        -- second, and once more when a minute's count is in)
        Q.check(n > 0 and n <= all * (math.floor(ms / 500) + 2), "c02-S2: the Butcher list is not weighed and sorted on every frame",
            n .. " weighings of " .. all .. " animals in 40 frames, " .. ms .. " ms")
        H.listen()
    end)
    step(4, function()
        H.back("words")
        local r = rowOf(RT.ww()._animalsButcherZones, P.cock)
        local y1, y2 = r and r.y or 0, r and r.y + r.h or 0
        local fe, bo = H.said(ZeD.tr("UI_ZeD_Animals_ProdFeathers"), y1, y2), H.said(ZeD.tr("UI_ZeD_Animals_ProdBone"), y1, y2)
        -- c02-B2 (before: the list knew no cockerel, only a rooster, which the game has none of: it said bone)
        Q.check(fe and not bo, "c02-B2: a cockerel is listed with feathers and no bone, as a hen is", "feathers " .. tostring(fe) .. ", bone " .. tostring(bo))
    end)

    -- Grab Eggs, and the arrows to the next hen house and back
    chapter()
    step(1, function()
        local my, off = P, nil
        H.animalAway(my.hen)
        for _, d in ipairs({ 3, 4, 5, -3, -4 }) do
            if not off and H.hutchRoom(my.at[1] + d, my.at[2]) then off = d end
        end
        if not need(off ~= nil, "animals1-3 set-up: free ground for a second hen house near the first", "none") then return end
        my.hsq2 = H.hutchOn(my.at[1] + off, my.at[2])
        H.eggs(my.hutches[1], true)      -- (one the hen laid meanwhile)
        for b, n in ipairs({ 4, 2, 2 }) do
            local nb = my.hutches[1]:getNestBox(b - 1)
            for _ = 1, n do nb:addEgg(instanceItem("Base.Egg")) end
        end
    end)
    Q.waitMs(800)
    step(2, function()
        local my, h = P, P.hutches[1]
        my.hutches[2] = H.hutchAt(my.hsq2)
        if not need(my.hutches[2] ~= nil, "animals1-3 set-up: the second hen house stands", "none on its square") then return end
        if not h:isEggHatchDoorOpen() then h:toggleEggHatchDoor() end
        local e = h:getEntrySq()
        H.put(e:getX() + 1.5, e:getY() + 0.5)
        H.stop()
    end)
    step(5, function() ISHutchMenu.onInfo(P.hutches[1], S.p) end)
    waitFor(5, 600, function()
        local t = H.t()
        return H.kind() == "hutch" and t.obj == P.hutches[1] and t.d ~= nil and #t.d.free == 3 and H.zone("oc:next") ~= nil and H.zone("oc:verb:eggs") ~= nil
    end, function(ok)
        local t = H.t()
        if not need(ok, "animals1-3 set-up: the hen house's card is up with three boxes of eggs and the arrows",
            tostring(H.kind()) .. ", " .. tostring(t and t.d and t.d.free and #t.d.free) .. " boxes, next " .. tostring(H.zone("oc:next") ~= nil)) then return end
        H.press("oc:verb:eggs")
        need(H.queueN() > 0 and t.eggChain ~= nil and #t.eggChain == 2, "animals1-3 set-up: Grab Eggs begins with one box and keeps two for later",
            H.queueN() .. " actions queued, " .. tostring(t.eggChain and #t.eggChain) .. " boxes kept")
    end)
    step(5, function() H.press("oc:next") end)
    step(15, function()
        P.other = H.t() ~= nil and H.t().obj == P.hutches[2]
        H.press("oc:prev")
        P.busyAt = getTimestampMs()
    end)
    -- animals1-3 (open: the arrows there and back give the card a new table, and the boxes still to empty are forgotten.
    -- Over when the boxes are empty, or when he has stood idle for two and a half seconds: the card looks four times a
    -- second whether he is idle and starts on the next box)
    waitFor(15, 1000, function()
        if H.queueN() > 0 then P.busyAt = getTimestampMs() end
        return H.eggs(P.hutches[1]) == 0 or getTimestampMs() - P.busyAt > 2500
    end, function()
        local left, t = H.eggs(P.hutches[1]), H.t()
        Q.check(P.other and left == 0, "animals1-3 (open): after the arrows to the next hen house and back Grab Eggs still empties all three boxes",
            left .. " of 8 eggs left in the boxes, next was the other one " .. tostring(P.other) .. ", back on the first " .. tostring(t ~= nil and t.obj == P.hutches[1]))
    end)
end
part(partRanch)

-- ===================================================================== drawing a zone
local function partDraw()
    local AT = ZeD.AnimalsTab
    local function phase()
        local zc = RT.ww()._zoneCreate
        return zc and zc.active and zc.phase or "none"
    end
    step(2, function()
        local w = RT.ww()
        H.home()
        H.later("draw", function()
            AT.endZoneDraw()
            AT.switchSubmode(w, "ranch")
            RT.worldTab("loot")
        end)
        AT.switchSubmode(w, "ranch")
        H.animalsTab()
    end)
    waitFor(20, 300, function() return RT.ww()._activeTab == "animals" and RT.ww()._animalsAddZoneBtn ~= nil and H.still() end, function(ok)
        if not need(ok, "N10 set-up: the Animals tab has its Create zone button", tostring(RT.ww()._activeTab)) then return end
        H.tap(RT.ww()._animalsAddZoneBtn)
    end)
    step(8, function()
        if not need(phase() == "idle", "N10 set-up: Create zone waits for the first corner", phase()) then return end
        P.x, P.y = H.groundPoint()
        if not need(P.x ~= nil, "N10 set-up: a point of open ground on the screen", "none") then return end
        local box = ISCollapsableWindow:new(P.x - 120, P.y - 80, 240, 160)
        box:initialise()
        box:addToUIManager()
        H.later("box", function() box:setVisible(false); box:removeFromUIManager() end)
        P.box = box
        H.mouse(P.x, P.y, false)
    end)
    step(6, function()
        if not need(P.box:isPointOver(P.x, P.y), "N10 set-up: nothing lies over the test window", tostring(H.under(P.x, P.y, true))) then return end
        H.mouse(P.x, P.y, true)
    end)
    step(4, function()
        local got = phase()
        H.mouse(P.x, P.y, false)
        -- N10 (before: drawing: a press on any window but the two big ones began a zone on the ground behind it)
        Q.check(got == "idle", "N10: a press on another window starts no zone on the ground behind it", "phase " .. got)
        H.back("box")
    end)
    step(8, function() H.mouse(P.x, P.y, true) end)
    step(4, function()
        P.got = phase()
        H.mouse(P.x, P.y, false)
    end)
    step(5, function()
        -- N10, the other side (a guard: right before and after)
        Q.check(P.got == "drawing" and phase() == "idle", "N10 (guard): a press on open ground still starts one, and one square alone is no zone", P.got .. ", then " .. phase())
        local hud = ZeD.Belt and ZeD.Belt.getHUD(S.pn)
        local up = hud ~= nil and hud:getIsVisible()
        for _, f in ipairs({ 0.5, 0.35, 0.65, 0.2, 0.8 }) do
            if up and not P.bx then
                local x, y = math.floor(hud:getAbsoluteX() + hud:getWidth() * f), math.floor(hud:getAbsoluteY() + hud:getHeight() / 2)
                if H.sqAt(x, y) and not H.onBig(x, y) then P.bx, P.by = x, y end
            end
        end
        if not need(P.bx ~= nil, "animals2-2 set-up: the belt is up, clear of the two windows", "belt up " .. tostring(up)) then return end
        H.mouse(P.bx, P.by, false)
    end)
    step(6, function() H.mouse(P.bx, P.by, true) end)
    step(4, function()
        local got = phase()
        H.mouse(P.bx, P.by, false)
        -- animals2-2 (open: a press on one of ZeD's own pieces with no title bar still starts one: the belt here, as when
        -- a thing is dragged off it, and the pop-outs of a radio, a seat and the watch the same way)
        Q.check(got == "idle", "animals2-2 (open): a press on ZeD's own belt starts no zone on the ground behind it", "phase " .. got)
    end)
    step(5, function() H.back("mouse") end)
end
part(partDraw)

-- ===================================================================== everything back
Q.mark()
Q.step(2, function()
    H.backAll()
    H.speed(1)
    if S.dead or not S.had then return end
    local p = S.p
    local inv = p:getInventory()
    H.stop()
    p:setTimedActionInstantCheat(S.instWas)
    local extra, l = {}, inv:getItems()
    for i = 0, l:size() - 1 do if not S.had[l:get(i)] then extra[#extra + 1] = l:get(i) end end
    for _, it in ipairs(extra) do
        p:removeFromHands(it)
        inv:Remove(it)
    end
    H.hands()
    -- (what the animals dropped)
    for o in pairs(H.around(12)) do
        if not S.before[o] and instanceof(o, "IsoWorldInventoryObject") then
            local sq = o:getSquare()
            if sq then sq:transmitRemoveItemFromSquare(o); o:removeFromWorld(); o:removeFromSquare() end
        end
    end
    H.put(S.px, S.py)
    ZEDQA_LAYOUT_BACK(S.snap, "fx_world")
    RT.worldTab(S.tabWas or "loot")
    if not S.pairWas then RT.pairShut() end
end)
Q.step(60, function()
    if S.dead or not S.had then return end
    local left = {}
    for _, z in ipairs(H.ownZones()) do left[#left + 1] = "zone " .. tostring(z:getName()) end
    for _, a in ipairs(H.animals()) do
        if a:getModData().ZeDQA_spawned then left[#left + 1] = tostring(a:getAnimalType()) end
    end
    for o in pairs(H.around(12)) do
        if not S.before[o] then
            for _, cls in ipairs({ "IsoStove", "IsoClothingWasher", "IsoClothingDryer", "IsoGenerator", "IsoFeedingTrough", "IsoHutch", "IsoWorldInventoryObject" }) do
                if instanceof(o, cls) then left[#left + 1] = cls end
            end
            if S.staged[o] then left[#left + 1] = "a staged object" end
        end
    end
    Q.check(#left == 0, "put back: nothing staged is left around him", #left == 0 and "no zone, no animal, no object" or table.concat(left, ", "))
end)
Q.start()
