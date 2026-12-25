-- ZeDUI/tools/qa/pad_scroll_sim.lua  (Nov 16 2026, Build): punch list 257, 258 and 262, with no game running.
--   RULE     258's shared pad scroll (FocusManager.lua, PAD SCROLL): the real FocusManager.lua and SpatialNav.lua on
--            Lua 5.1 stubs. A stop in a scrolled view with more of it that way scrolls the view a step and keeps the
--            focus, unless the next stop of the same view is in sight or a step away; the move leaves the view only
--            once its end shows. The dry run (previewMove) never scrolls.
--   CARD     the item card's Down (ItemCard.lua's gpDpad, run on stubs): the footer's verbs wait until the card is
--            read to its foot
--   EQUIP    punch 353's A5: the Equip tab's own card moves as every item card does (ZeD_CharacterWindow.lua's
--            _buildEquipmentFocusables and content._tabStopsRefresh, run on stubs with the real D-pad): Down from its
--            verbs reaches the name row and the marks, a long card reads on, the layer strip waits for its foot
--   LETTER   punch 353's B8: a letter taller than its card, read with Down from the back key (ZeD_TicketCards.lua's own
--            follow, cut from the file, with the real D-pad): it never goes back to its first line
--   TOP      257: the station select scrolls the view to the very top (Stations.lua's followFocus, run on stubs)
--   RACK     QA's F2 (Dec 24 2026) the other way up: a drying rack and a station of a mod, read down past their view.
--            Up goes through every control over the first Add, one after another, and only then to the station select,
--            which is pinned over the view (Stations.lua, StationMachine.lua and StationGeneral.lua, the real files).
--            Then an oven whose face is popped out, right after a station read down (StationAppliance.lua): its select's
--            stop is where it is drawn
--   WATCH    a watch's face on its card, the alarm being set (QA, Dec 24 2026): the way back from the hour keys to the
--            key that ends the setting, on each of the nine faces (PhysPx.lua's own keys, the real D-pad), with the
--            stops as each window makes and names them: both windows' own card and the Equip tab's
--   WIRED    the places 257 and 258 name use it: the radio faces, object cards, Server tab, ticket and mail cards,
--            Mechanics, Furniture, the main menu's panes and Traits; 262: the Controller map no longer offers layout
-- Run from the repo root:  lua51 ZeDUI/tools/qa/pad_scroll_sim.lua
-- It prints FAIL lines and a last line "pad_scroll_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]pad_scroll_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end

Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = noop, Remove = noop }
    rawset(t, k, e)
    return e
end })
LuaEventManager = { AddEvent = noop }
triggerEvent = noop
require = noop
getTimestampMs = function() return 100000 end
getSoundManager = function() return { playUISound = noop } end
isDebugEnabled = function() return false end
getCore = function() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
getSpecificPlayer = function() return nil end
getJoypadData = function() return nil end
getMaxActivePlayers = function() return 4 end
JoypadState = { players = {}, joypads = {}, controllers = {} }
local realPrint = print
print = function(s) if type(s) == "string" and s:sub(1, 5) == "[ZeD." then return end realPrint(s) end
ZeD = { Input = {}, T = { px = function(n) return n end }, uiSound = noop }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local okN, errN = pcall(dofile, Z .. "Input/SpatialNav.lua")
check("SpatialNav.lua loads", okN, errN)
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local okF, errF = pcall(dofile, Z .. "Input/FocusManager.lua")
check("FocusManager.lua loads", okF, errF)
local Focus = ZeD.Input.Focus

local function panel(x, y, w, h)
    return { getX = function() return x end, getY = function() return y end,
             getWidth = function() return w end, getHeight = function() return h end,
             isVisible = function() return true end }
end

-- A tab body: a view 100..300 (200 tall) scrolled `off` of 400 (span 400); its stops at content y (minus off), a
-- header stop over it and a band stop under it, both outside the view. stops: content ys of the body's stops.
local function makeWin(off, stops)
    local v = { off = off }
    local view = Focus.scrollView("body", 100, 200, off, 400, function(n) v.off = n end)
    local els = { { id = "head", x = 0, y = 60, w = 100, h = 20 } }
    for i, cy in ipairs(stops) do
        els[#els + 1] = { id = "s" .. i, x = 0, y = 100 + cy - off, w = 100, h = 20, scrollView = view }
    end
    els[#els + 1] = { id = "band", x = 0, y = 320, w = 100, h = 20 }
    local w = { _zedLabel = "sim", _focusIdx = 1,
                _tabPanel = panel(0, 0, 400, 400),
                _focusRing = { { zone = "charTabContent", focusable = true, elements = els, focusedElementIdx = 1 } } }
    return w, v
end
local function focusOn(w, id)
    for zi, z in ipairs(w._focusRing) do
        for ei, e in ipairs(z.elements) do
            if e.id == id then w._focusIdx = zi; z.focusedElementIdx = ei; return true end
        end
    end
    return false
end
local function at(w)
    local z = w._focusRing[w._focusIdx]
    local e = z and z.elements[z.focusedElementIdx]
    return e and e.id or "?"
end
local function press(w, from, dir)
    w._navLast = nil
    focusOn(w, from)
    local ok, err = pcall(Focus.dispatchJoypadDir, w, dir, nil)
    if not ok then return "threw " .. tostring(err) end
    return at(w)
end

-- ---------------------------------------------------------------------------
section("RULE")
-- ---------------------------------------------------------------------------
if Focus and Focus.scrollView and Focus.padScroll and Focus.dispatchJoypadDir then
    -- two stops near the top of a long body (content 0 and 40), the rest of it words
    local w, v = makeWin(0, { 0, 40 })
    check("Down from the last stop, more below: the view scrolls a step and the focus stays",
        press(w, "s2", "down") == "s2" and v.off == 60, at(w) .. " off " .. tostring(v.off))
    w, v = makeWin(400, { 0, 40 })
    -- (scrolled to its end: the stops sit above the view; Down from the last leaves for the band)
    check("Down at the end of the view: the move leaves (the band)", press(w, "s2", "down") == "band" and v.off == 400,
        at(w) .. " off " .. tostring(v.off))
    w, v = makeWin(120, { 0, 40 })
    check("Up from the first stop with more above: the view scrolls up a step", press(w, "s1", "up") == "s1" and v.off == 60,
        at(w) .. " off " .. tostring(v.off))
    w, v = makeWin(0, { 0, 40 })
    check("Up from the first stop at the top: the move leaves (the header)", press(w, "s1", "up") == "head" and v.off == 0,
        at(w) .. " off " .. tostring(v.off))
    -- the next stop in sight: an ordinary move
    w, v = makeWin(0, { 0, 40, 120 })
    check("Down to a stop in sight: the focus moves, no scroll", press(w, "s2", "down") == "s3" and v.off == 0,
        at(w) .. " off " .. tostring(v.off))
    -- the next stop a step past the view's foot: the focus moves (its follow brings it in)
    w, v = makeWin(0, { 0, 40, 220 })
    check("Down to a stop a step out of sight: the focus moves", press(w, "s2", "down") == "s3" and v.off == 0,
        at(w) .. " off " .. tostring(v.off))
    -- the next stop far below (a long letter between two stops): the view scrolls first
    w, v = makeWin(0, { 0, 40, 380 })
    check("Down to a stop far below: the view scrolls a step first", press(w, "s2", "down") == "s2" and v.off == 60,
        at(w) .. " off " .. tostring(v.off))
    -- held Down reads on to the end, then leaves
    w, v = makeWin(0, { 0, 40 })
    focusOn(w, "s2")
    local n = 0
    while at(w) == "s2" and n < 20 do
        local ww, vv = makeWin(v.off, { 0, 40 })   -- (the window builds its stops again as the view scrolls)
        ww._focusRing[1].focusedElementIdx = w._focusRing[1].focusedElementIdx
        w, v.off = ww, v.off
        local view = w._focusRing[1].elements[3].scrollView
        view.set = function(x) v.off = x end
        pcall(Focus.dispatchJoypadDir, w, "down", nil)
        n = n + 1
    end
    check("held Down: 7 steps to the end (400 / 60), then the band", n == 8 and at(w) == "band" and v.off == 400,
        n .. " presses, " .. at(w) .. " off " .. tostring(v.off))
    -- pad-1 (Dec 22 2026): rows under a heading pinned over their list (Skills, Equipment). A group's name stands over
    -- the top row in view, so the heading is nearer than the row before it: Up reads the list to its top first
    do
        local sc = { p = 1, setScrollPos = function(s, n) s.p = n end }
        local win = {}
        local function build()
            Focus.stampView(win, "_skillsView", sc, 100, 200, math.floor(sc.p * 425), 625)
            local view, off = Focus.viewOf(win, "_skillsView"), math.floor(sc.p * 425)
            local els = { { id = "head", x = 0, y = 76, w = 100, h = 24 } }
            local cy = 0
            for i = 1, 20 do
                if i % 4 == 1 then cy = cy + 25 end          -- (a group's name)
                els[#els + 1] = { id = "r" .. i, x = 0, y = 100 + cy - off, w = 100, h = 25, scrollView = view }
                cy = cy + 25
            end
            return { _zedLabel = "sim", _focusIdx = 1, _tabPanel = panel(0, 0, 400, 400),
                     _focusRing = { { zone = "charTabContent", focusable = true, elements = els, focusedElementIdx = 1 } } }
        end
        local seen, cur, presses = { "r20", r20 = true }, "r20", 0
        while cur ~= "head" and presses < 60 do
            local w2 = build()
            cur = press(w2, cur, "up")
            presses = presses + 1
            local e = w2._focusRing[1].elements[w2._focusRing[1].focusedElementIdx]
            if e.id ~= "head" then      -- (the tab's own follow: the row it stands on is brought in)
                if e.y < 100 then sc.p = math.max(0, sc.p - (100 - e.y) / 425) end
                if not seen[e.id] then seen[e.id] = true; seen[#seen + 1] = e.id end
            end
        end
        check("Up through a scrolled list under a pinned heading: every row, then the heading at the list's top",
            #seen == 20 and cur == "head" and sc.p < 0.01, table.concat(seen, " ") .. ", " .. cur .. ", at " .. tostring(sc.p) .. ", " .. presses .. " presses")
        -- (Dec 23 2026, QA's ctl-1: the stops were made while the list was short, and it filled up under them)
        win = {}
        check("a list not drawn yet has no view", Focus.viewOf(win, "_ovenView") == nil and Focus.viewOf(nil, "_ovenView") == nil)
        sc.p = 0
        Focus.stampView(win, "_ovenView", sc, 100, 200, 0, 150)
        local els = Focus.tagScroll({ { id = "set", x = 0, y = 120, w = 100, h = 25 }, { id = "low", x = 0, y = 320, w = 100, h = 25, scrollView = false } }, Focus.viewOf(win, "_ovenView"))
        local w3 = { _zedLabel = "sim", _focusIdx = 1, _tabPanel = panel(0, 0, 400, 400), _focusRing = { { zone = "charTabContent", focusable = true, elements = els, focusedElementIdx = 1 } } }
        check("a list too short to scroll: Down moves on", press(w3, "set", "down") == "low" and sc.p == 0, at(w3) .. " " .. sc.p)
        Focus.stampView(win, "_ovenView", sc, 100, 200, 0, 800)
        check("... it fills up with the same stops: Down reads it", press(w3, "set", "down") == "set" and sc.p > 0, at(w3) .. " " .. sc.p)
        Focus.stampView(win, "_ovenView", sc, 100, 200, 0, 150); sc.p = 0
        check("... and it empties again", press(w3, "set", "down") == "low" and sc.p == 0, at(w3) .. " " .. sc.p)
    end
    -- a stop fixed outside the view that reads it (scrollFixed: a band's verb) moves from where it is
    w, v = makeWin(400, { 0, 40 })
    local bandEl = w._focusRing[1].elements[4]
    bandEl.scrollView, bandEl.scrollFixed = w._focusRing[1].elements[3].scrollView, true
    check("scrollFixed: Up from the band reads the view back up (it sits where it is, under the view)", press(w, "band", "up") == "band" and v.off == 340,
        at(w) .. " off " .. tostring(v.off))
    w, v = makeWin(200, { 0, 40 })
    bandEl = w._focusRing[1].elements[4]
    bandEl.scrollView, bandEl.scrollFixed = w._focusRing[1].elements[3].scrollView, true
    check("scrollFixed: Down from the band with more below reads on", press(w, "band", "down") == "band" and v.off == 260,
        at(w) .. " off " .. tostring(v.off))
    -- the dry run never scrolls
    w, v = makeWin(0, { 0, 40 })
    focusOn(w, "s2")
    local r = Focus.previewMove(w, "down")
    check("previewMove: no scroll, and it names where the move would land", v.off == 0 and r.id == "band", tostring(r.id) .. " off " .. tostring(v.off))
    -- a stop with no view: nothing changes
    w, v = makeWin(0, { 0, 40 })
    w._focusRing[1].elements[3].scrollView = nil
    check("a stop with no view: the move goes as before", press(w, "s2", "down") == "band" and v.off == 0, at(w))
    -- a view that fits makes no view
    check("scrollView of a view that fits is nil", Focus.scrollView("x", 0, 100, 0, 0, noop) == nil)
    -- Left / Right never scroll
    w, v = makeWin(0, { 0, 40 })
    focusOn(w, "s2")
    pcall(Focus.dispatchJoypadDir, w, "right", nil)
    check("Right never scrolls", v.off == 0, v.off)
    -- tagScroll keeps a stop's own view
    local own = { key = "own" }
    local t = Focus.tagScroll({ { id = "a" }, { id = "b", scrollView = own } }, { key = "v" })
    check("tagScroll: tags the untagged, keeps an own view", t[1].scrollView.key == "v" and t[2].scrollView == own)
    -- padScroll alone (the main menu's use)
    local off = 0
    local pv = Focus.scrollView("p", 0, 100, 0, 150, function(x) off = x end)
    check("padScroll: no next stop, more below: scrolls", Focus.padScroll(pv, "down", nil, nil) == true and off == 50, off)
    off = 0
    check("padScroll: the next stop in the same view in sight: lets the move go",
        Focus.padScroll(pv, "down", pv, { y = 80, h = 20 }) == false and off == 0)
    check("padScroll: the next stop in another view: scrolls", Focus.padScroll(pv, "down", { key = "q" }, { y = 80, h = 20 }) == true)
else
    check("Focus.scrollView / padScroll / dispatchJoypadDir exist", false)
end

-- ---------------------------------------------------------------------------
section("CARD")
-- ---------------------------------------------------------------------------
do
    local src = readFile(Z .. "ItemCard.lua") or ""
    local body = src:match("\n(function ZeD_ItemCard:gpDpad%(.-\nend)\n")
    check("ItemCard: gpDpad found", body ~= nil)
    if body then
        ZeD_ItemCard = {}
        local okC, errC = pcall(function() assert(loadstring(body))() end)
        check("ItemCard: gpDpad loads", okC, errC)
        ZeD.SpatialNav = ZeD.SpatialNav   -- (the real one, loaded above)
        local function card(scroll, maxScroll)
            local c = { _scrollPixels = scroll, _contentH = maxScroll + 200, _headH = 0,
                        _sb = { visible = maxScroll > 0, setScrollPos = noop } }
            function c:viewH() return 200 end
            function c:scrollToNextDisclosure() end   -- (no section left below: the step does it)
            function c:scrollToPrevDisclosure() end
            return c
        end
        local body1 = { id = "fact", x = 0, y = 50, w = 100, h = 20 }
        local foot = { id = "verb_eat", x = 0, y = 260, w = 100, h = 20, isFooter = true }
        local zone = { zone = "charItemCard", elements = { body1, foot } }
        local realGFZ = Focus.getFocusedZone
        Focus.getFocusedZone = function() return zone end
        local c = card(0, 300)
        local okR, r = pcall(ZeD_ItemCard.gpDpad, c, {}, body1, "down", "charItemCard")
        check("a long card: Down from its last control scrolls it on, not to the verbs", okR and r == true and c._scrollPixels == 60,
            tostring(r) .. " scroll " .. tostring(c._scrollPixels))
        c = card(300, 300)
        okR, r = pcall(ZeD_ItemCard.gpDpad, c, {}, body1, "down", "charItemCard")
        check("read to its foot: Down goes on to the verbs (the spatial move)", okR and r == false, tostring(r))
        -- the control scrolled out above the card's head (the action strip now lies under it): the verbs, not the strip
        local strip = { id = "strip_main", x = 0, y = 10, w = 100, h = 20, isStrip = true }
        local gone = { id = "fact", x = 0, y = -200, w = 100, h = 20 }
        zone.elements = { strip, gone, foot }
        local realFW, went = Focus.focusWhere, nil
        Focus.focusWhere = function(w, zn, pred)
            for _, x in ipairs(zone.elements) do if pred(x) then went = x.id; return x end end
            return nil
        end
        c = card(300, 300)
        okR, r = pcall(ZeD_ItemCard.gpDpad, c, {}, gone, "down", "charItemCard")
        check("scrolled out above the head, read to the foot: Down lands on the verbs, not the strip",
            okR and r == true and went == "verb_eat", tostring(r) .. " " .. tostring(went))
        went = nil
        c = card(100, 300)
        okR, r = pcall(ZeD_ItemCard.gpDpad, c, {}, gone, "down", "charItemCard")
        check("scrolled out above the head, more to read: Down reads on", okR and r == true and went == nil and c._scrollPixels == 160,
            tostring(r) .. " " .. tostring(went) .. " scroll " .. tostring(c._scrollPixels))
        Focus.focusWhere = realFW
        zone.elements = { body1, foot }
        c = card(0, 0)
        okR, r = pcall(ZeD_ItemCard.gpDpad, c, {}, body1, "down", "charItemCard")
        check("a short card: Down goes to the verbs at once", okR and r == false, tostring(r))
        Focus.getFocusedZone = realGFZ
    end
end

-- ---------------------------------------------------------------------------
section("EQUIP")
-- ---------------------------------------------------------------------------
do
    local src = readFile(Z .. "ZeD_CharacterWindow.lua") or ""
    local cardSrc = readFile(Z .. "ItemCard.lua") or ""
    local build = src:match("\nlocal (function _buildEquipmentFocusables%(win%).-\nend)\n")
    local fresh = src:match("content%._tabStopsRefresh = (function%(self, Focus%).-\n    end)\n")
    check("CharacterWindow: the Equip tab's stops and their refresh found", build ~= nil and fresh ~= nil)
    for _, n in ipairs({ "gpDpad", "getDisclosureYs", "scrollToContentY", "scrollToNextDisclosure", "scrollToPrevDisclosure" }) do
        local s = cardSrc:match("\n(function ZeD_ItemCard:" .. n .. "%(.-\nend)\n")
        if s then assert(loadstring(s))() else check("ItemCard: " .. n .. " found", false) end
    end
    if build and fresh then
        local okB, errB = pcall(function() assert(loadstring(build))() end)
        check("... and load", okB, errB)
        _buildPanelFocusables = function(w) return _buildEquipmentFocusables(w) end
        ZeD_CharacterWindow = { _extTabs = {}, extScrollKey = noop }
        local hadDoll, hadTab = ZeD.EquipDoll, ZeD.EquipmentTab
        ZeD.EquipDoll = { view = function() return "doll" end, stepLayer = noop }
        ZeD.EquipmentTab = { extTakeoverFocusables = noop, extScrollKey = function() return "" end }
        -- the drawer at (100, 50); its card 400 x 250 with the head at 0..24, and the layer strip at 250..280 under it
        local function open(maxScroll, layers)
            local id = 7
            local c = setmetatable({ _gpZone = "charTabContent", _scrollPixels = 0, _headH = 24, _contentH = 226 + maxScroll,
                        _sb = { visible = maxScroll > 0, setScrollPos = noop }, item = { getID = function() return id end } },
                        { __index = ZeD_ItemCard })
            function c:viewH() return 226 end
            function c:isVisible() return true end
            function c:getAbsoluteX() return 100 end
            function c:getAbsoluteY() return 50 end
            c._backBarRects = { back = { x = 4, y = 2, w = 60, h = 20 } }
            local function stop(sid, x, y, w, o) local e = o or {}; e.id, e.x, e.y, e.w, e.h = sid, 100 + x, 50 + y, w, 20; return e end
            function c:getActionStripElements()
                local s = self._fixedHead and 0 or self._scrollPixels
                return { stop("hverb_1", 180, 2, 90, { isStrip = true, isPrimary = true }), stop("hverb_2", 280, 2, 50, { isStrip = true }),
                         stop("name_row", 10, 30 - s, 380), stop("toggle_FAV", 10, 60 - s, 60), stop("toggle_PROTECT", 80, 60 - s, 60) }
            end
            function c:getZoneDockElements() return { stop("dock_1", 300, 120 - self._scrollPixels, 80) } end
            win = { _zedLabel = "sim", _activeTab = "equip", _equipSelected = "Jacket", _focusIdx = 1, _tabPanel = panel(0, 0, 400, 400),
                    _drawerPanel = { _equipCard = c, getAbsoluteX = function() return 100 end, getAbsoluteY = function() return 50 end,
                                     getWidth = function() return 400 end, getHeight = function() return 280 end },
                    _equipLayerZones = layers and { { x = 340, y = 255, w = 50, h = 20, dir = 1, key = "__layer_1" } } or nil,
                    _focusRing = { { zone = "charTabContent", focusable = true, elements = {}, focusedElementIdx = 1 } } }
            local okF, refresh = pcall(function() return assert(loadstring("return " .. fresh))() end)
            local function draw() refresh({}, Focus) end
            return c, draw, okF
        end
        local function go(from, dir, draw)
            local r = press(win, "equipcard:" .. from, dir)
            draw()
            return (tostring(r):gsub("^equipcard:", ""))
        end
        local c, draw, okF = open(0, false)
        check("... the refresh loads", okF)
        draw()
        check("the card opens with the pad on its main verb", at(win) == "equipcard:hverb_1", at(win))
        local a = go("hverb_1", "down", draw)
        local b = go("name_row", "down", draw)
        check("Down from the main verb: the name row, then the marks", a == "name_row" and b:sub(1, 7) == "toggle_", a .. ", " .. b)
        a = go("toggle_PROTECT", "up", draw)
        check("Up from a mark: the main verb", a == "hverb_1", a)
        a = go("name_row", "up", draw)
        check("Up from the name row: the main verb", a == "hverb_1", a)
        a = go("hverb_1", "left", draw)
        check("Left from the main verb: the back key", a == "back", a)
        c, draw = open(0, true)
        draw()
        a = go("dock_1", "down", draw)
        check("a card that fits: Down from its last stop is the layer strip", a == "__layer_1", a)
        a = go("__layer_1", "up", draw)
        check("Up from the layer strip: the main verb", a == "hverb_1", a)
        a = go("hverb_1", "up", draw)
        check("Up from the main verb of a card at its top: the layer strip (195)", a == "__layer_1", a)
        -- a long card with no section to fold: it reads on by steps, the strip waits for its foot
        c, draw = open(100, true)
        draw()
        a = go("dock_1", "down", draw)
        check("a long card: Down from its last stop reads on, the strip waits", a == "dock_1" and c._scrollPixels == 60, a .. " scroll " .. c._scrollPixels)
        local d = Focus.getFocusedElement(win)
        check("... and the stops move with the card", d and d.y == 60, d and d.y)
        go("dock_1", "down", draw)
        a = go("dock_1", "down", draw)
        check("... read to its foot: the layer strip", a == "__layer_1" and c._scrollPixels == 100, a .. " scroll " .. c._scrollPixels)
        a = go("hverb_1", "up", draw)
        check("Up on the main verb of a card read on: back to its top", a == "hverb_1" and c._scrollPixels == 0, a .. " scroll " .. c._scrollPixels)
        -- (the second read: the name row and the marks stand in the head, as the real card has them, and a hole's key is
        -- read out of sight over it)
        c, draw = open(200, true)
        c._fixedHead = true
        draw()
        c._scrollPixels = 150
        draw()
        a = go("back", "up", draw)
        check("Up on the back key of a card read on: back to its top, never onto a stop out of sight", a == "back" and c._scrollPixels == 0,
            a .. " scroll " .. c._scrollPixels)
        a = go("back", "up", draw)
        d = Focus.getFocusedElement(win)
        check("... and at the top it stays the window's move", a == "back" and d.onDpadDir ~= nil and d.onDpadDir(win, d, "up") == false, a)
        a = go("back", "down", draw)
        b = go("back", "right", draw)
        check("Down and Right from the back key: the name row, the main verb", a == "name_row" and b == "hverb_1", a .. ", " .. b)
        ZeD.EquipDoll, ZeD.EquipmentTab, win, ZeD_CharacterWindow, _buildPanelFocusables = hadDoll, hadTab, nil, nil, nil
    end
end

-- ---------------------------------------------------------------------------
section("LETTER")
-- ---------------------------------------------------------------------------
do
    local src = readFile(Z .. "ZeD_TicketCards.lua") or ""
    local body = src:match("\nfunction (D%.cardScroll%(.-\nend)\n")
    check("TicketCards: cardScroll found", body ~= nil)
    if body then
        ZeD.T.sp = { scrollbarW = 10 }
        local typed = nil
        local D = { typing = function() return typed end }
        assert(loadstring("local D = ... function " .. body))(D)
        -- the view: 200 tall at y 40 under the back key; the letter's words 500 tall from 20, a short row under them
        local SY, SH, LIST = 40, 200, 560
        local MSG, ROW = { cy = 20, h = 500 }, { cy = 530, h = 20 }
        local t = { scroll = { scrollPos = 0, setBarSize = noop, setScrollPos = function(s, n) s.scrollPos = n end } }
        local w = { _zedLabel = "sim", _focusIdx = 1, playerNum = 0, _tabPanel = panel(0, 0, 400, 400),
                    _focusRing = { { zone = "charTabContent", focusable = true, elements = {}, focusedElementIdx = 1 } } }
        local span = LIST - SH
        local function build(off)
            local v = Focus.scrollView("tk", SY, SH, off, span, function(n) t.scroll:setScrollPos(n / span) end)
            w._focusRing[1].elements = {
                { id = "tk:back", x = 0, y = math.min(10, SY - off - 20), w = 60, h = 20, tkc = true, scrollView = v, scrollFixed = true },
                { id = "tk:m:1", x = 10, y = SY + MSG.cy - off, w = 300, h = MSG.h, cy = MSG.cy, tkc = true, scrollView = v },
                { id = "tk:row", x = 10, y = SY + ROW.cy - off, w = 300, h = ROW.h, cy = ROW.cy, tkc = true, scrollView = v },
                { id = "tk:send", x = 10, y = math.max(250, SY + LIST - off), w = 80, h = 20, tkc = true },
            }
        end
        local realGFW, realLive = Focus.getFocusedWindow, Focus.liveElement
        Focus.getFocusedWindow = function() return w end
        Focus.liveElement = function(x) return Focus.getFocusedElement(x) end
        local function draw() local off = D.cardScroll(w, t, 0, 400, SY, SH, LIST); build(off); return off end
        build(0)
        focusOn(w, "tk:back")
        draw()
        local function down(dir) w._navLast = nil; Focus.dispatchJoypadDir(w, dir, nil); return draw() end
        local offs, back, last, presses = {}, nil, 0, 0
        while at(w) ~= "tk:send" and presses < 30 do
            local was = at(w)
            local off = down("down")
            presses = presses + 1
            offs[#offs + 1] = off
            if off < last then back = back or (was .. " to " .. at(w) .. ": " .. last .. " to " .. off) end
            last = off
        end
        check("Down from the back key reads a long letter on to its end and never back", back == nil and at(w) == "tk:send" and last == span,
            tostring(back) .. "; " .. table.concat(offs, " "))
        check("... in steps no longer than the pad scroll's", (function()
            local p = 0
            for _, o in ipairs(offs) do if o - p > 60 then return false end p = o end
            return true
        end)(), table.concat(offs, " "))
        -- Up the same way back: to the top, never down
        local fwd, p = nil, last
        presses = 0
        while at(w) ~= "tk:back" and presses < 30 do
            local off = down("up")
            presses = presses + 1
            if off > p then fwd = fwd or (p .. " to " .. off) end
            p = off
        end
        check("Up reads it back to its first line", fwd == nil and at(w) == "tk:back" and p <= MSG.cy, tostring(fwd) .. " at " .. at(w) .. " " .. p)
        -- a letter wholly out of the view is brought in, a short row as before
        t.scroll.scrollPos, t._followId = 0, nil
        build(0)
        focusOn(w, "tk:row")
        check("a short stop below the view is brought in", draw() == ROW.cy + ROW.h - SH, t.off)
        typed = { y = 100, h = 300 }
        check("a field taller than the view, typed in: its first line, as before", draw() == 100)
        typed = nil
        Focus.getFocusedWindow, Focus.liveElement, ZeD.T.sp = realGFW, realLive, nil
    end
end

-- ---------------------------------------------------------------------------
section("TOP")
-- ---------------------------------------------------------------------------
do
    local src = readFile(Z .. "Stations.lua") or ""
    local body = src:match("\n(function ST%.followFocus%(.-\nend)\n")
    check("Stations: followFocus found", body ~= nil)
    if body then
        ST = {}
        local okS, errS = pcall(function() assert(loadstring(body))() end)
        check("Stations: followFocus loads", okS, errS)
        local sc = { scrollPos = 0.5 }
        function sc:setScrollPos(p) self.scrollPos = p end
        local state = { _lastZones = { { fid = "craft:a:knob", y = 400, h = 20 } } }
        ST.followFocus(state, sc, "craft:stDrop", 100, 200, 600)
        check("the station select scrolls the view to the very top", sc.scrollPos == 0, sc.scrollPos)
        sc.scrollPos = 0
        state._followId = nil
        ST.followFocus(state, sc, "craft:a:knob", 100, 200, 600)
        check("a control below still scrolls into view", sc.scrollPos > 0, sc.scrollPos)
    end
end

-- ---------------------------------------------------------------------------
section("RACK")
-- ---------------------------------------------------------------------------
do
    local col = { r = 1, g = 1, b = 1, a = 1 }
    local keepT, keepText, keepInst = ZeD.T, getText, instanceof
    ZeD.T = setmetatable({ px = function(n) return n end, inputH = 26, stripH = 37, buttonH = 26, fillBarH = 13, sp = { scrollbarW = 14, inputPadX = 8 } },
        { __index = function() return col end })
    ZeD.TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 6 end, getFontHeight = function() return 14 end }
    ZeD.Atoms = setmetatable({ textCase = function(s) return s end }, { __index = function() return noop end })
    ZeD.Molecules = setmetatable({ buttonW = function(s) return #s * 6 + 28 end, drawButton = noop }, { __index = function() return noop end })
    ZeD.CraftingCore = { truncText = function(s) return s end }
    ZeD.tr = function(k) return k end
    ZeD.textCase = function(s) return s end
    ZeD.trDefaults = noop
    ZeD.Refresh = { due = function() return false end }   -- (what the station holds is put in by hand, below)
    ZeD.Focus = { mark = noop }
    getText = function(k) return k end
    instanceof = function() return false end
    ZeD.Stations, ZeD.StationMachine, ZeD.StationGeneral, ZeD.StationAppliance = {}, {}, {}, {}
    ZeD.Px = ZeD.Px or { baseId = function(id) return id end }
    local keepPrint = print
    print = noop
    for _, fn in ipairs({ "Stations.lua", "StationMachine.lua", "StationGeneral.lua", "StationAppliance.lua" }) do
        local ok, err = pcall(dofile, Z .. fn)
        if not ok then keepPrint(tostring(err)) end
    end
    print = keepPrint
    check("RACK: the four files load", ZeD.StationMachine.render ~= nil and ZeD.StationGeneral.render ~= nil and ZeD.StationAppliance.render ~= nil
        and ZeD.Stations.selectFocusable ~= nil)
    local pane = setmetatable({ getMouseX = function() return -1 end, getMouseY = function() return -1 end }, { __index = function() return noop end })
    local function group(i) return { type = "Base.Leaf" .. i, name = "Leaf " .. i, items = { {} } } end
    local function kinds(n) local t = {}; for i = 1, n do t[i] = group(i) end return t end
    -- st: what is bound; V: its view; H: the tab's height under the title
    local function open(V, st, H)
        local sc = { scrollPos = 0 }
        function sc:setScrollPos(p) self.scrollPos = math.max(0, math.min(1, p)) end
        function sc:setBarSize() end
        function sc:draw() end
        local state = { zones = {}, scroll = sc }
        local w = { _zedLabel = "rack", playerNum = 0, _focusIdx = 1, _drawerPanel = panel(0, 0, 400, H),
                    _focusRing = { { zone = "worldTabContent", focusable = true, elements = {}, focusedElementIdx = 1 } } }
        function w:isVisible() return true end
        function w:isReallyVisible() return true end
        ZeD.Stations.focusedId = function() return at(w) end
        w._playerObj = { getPlayerNum = function() return 0 end }
        w._view = state   -- (one table for whichever station the tab shows, as the Craft tab has it)
        function w.show(v, s) V, st = v, s end
        local function frame()
            V.render(pane, w, 0, 0, 400, H, state, st)
            local was, z = at(w), w._focusRing[1]
            z.elements = V.buildFocusables(w, state, st)
            -- (from the select to the first of the view's stops it is as far as over the whole body, on every frame: the
            -- one the scroll moves on too)
            local a, b = z.elements[1], z.elements[2]
            if w._apart and b and b.y - a.y ~= w._apart then w._slipped = w._slipped or (a.y .. " and " .. b.y .. ", not " .. w._apart) end
            for i, e in ipairs(z.elements) do if e.id == was then z.focusedElementIdx = i end end
        end
        local function go(dir)
            local ok, err = pcall(Focus.dispatchJoypadDir, w, dir, nil)
            if not ok then return "threw " .. tostring(err) end
            for _ = 1, 3 do frame() end
            return at(w)
        end
        frame()
        return w, sc, go, frame
    end
    -- Down to the last Add, then all the way up
    local function trip(name, V, st, H, firstAdd, lastAdd, want)
        local w, sc, go, frame = open(V, st, H)
        w._apart = w._focusRing[1].elements[2].y - w._focusRing[1].elements[1].y   -- (the view at its top)
        focusOn(w, firstAdd); w._navLast = nil
        for _ = 1, 3 do frame() end
        local a
        for _ = 1, 40 do a = go("down"); if a == lastAdd then break end end
        check("RACK: " .. name .. ": Down reaches the last Add, the view scrolled", a == lastAdd and sc.scrollPos > 0, a .. " at " .. sc.scrollPos)
        for _ = 1, 40 do a = go("up"); if a == firstAdd then break end end
        check("RACK: " .. name .. ": Up comes back to the first Add, some of the view still over it", a == firstAdd and sc.scrollPos > 0, a .. " at " .. sc.scrollPos)
        local path = {}
        for _ = 1, 8 do a = go("up"); path[#path + 1] = a; if a == "craft:stDrop" then break end end
        check("RACK: " .. name .. ": Up from the first Add: " .. table.concat(want, ", "), table.concat(path, ",") == table.concat(want, ","), table.concat(path, ", "))
        check("RACK: " .. name .. ": the station select shows the view's top", sc.scrollPos == 0, sc.scrollPos)
        check("RACK: " .. name .. ": the select and the view's stops keep their distance on every frame", w._slipped == nil, w._slipped)
        -- read down again, and the player's oven bound in its place with its face popped out: the tab says so, no view
        focusOn(w, lastAdd); w._navLast = nil
        for _ = 1, 3 do frame() end
        local apart = w._apart
        w._apart = nil
        local off, oven = sc.scrollPos, { kind = "oven", name = "Green Range", dist = 1, obj = {} }
        ZeD.StationAppliance.popped = { [0] = { obj = oven.obj } }
        w.show(ZeD.StationAppliance, oven)
        frame(); frame()
        local e, z, pop = w._focusRing[1].elements[1], nil, nil
        for _, x in ipairs(w._view.zones) do if x.type == "stationDropdown" then z = x elseif x.fid == "craft:a:popin" then pop = x end end
        check("RACK: " .. name .. " read down, then an oven popped out: the select's stop is where it is drawn",
            off > 0 and pop ~= nil and e.id == "craft:stDrop" and e.y == z.y, e.id .. " at " .. e.y .. ", drawn at " .. (z and z.y or "nowhere"))
        focusOn(w, "craft:a:popin"); w._navLast = nil
        frame()
        a = go("up")
        local b = go("down")
        check("RACK: ... Up from Pop in goes to the select, and Down back", a == "craft:stDrop" and b == "craft:a:popin", a .. ", " .. b)
        -- and back to the first one
        w.show(V, st)
        for _ = 1, 3 do frame() end
        e = w._focusRing[1].elements
        check("RACK: ... and " .. name .. " again: the select as far over the view's stops as before", e[2].y - e[1].y == apart, e[2].y - e[1].y .. ", not " .. apart)
    end
    -- a microwave drawn by the real view, with its face and in the simple look: the line on one row where there is room, else
    -- the time under the rest and the body taller by that row (punch 359)
    do
        local SA, tr0, set0 = ZeD.StationAppliance, ZeD.tr, ZeD.Settings
        local EN = { IGUI_invpanel_Cooking = "Cooking", UI_ZeD_Appliance_PowerMed = "Med", UI_ZeD_Appliance_Left = "%1 left" }
        ZeD.msWords = function(n) return n >= 120 and "3 minutes 20 seconds" or n .. " seconds" end
        ZeD.tr = function(k, a) return ((EN[k] or k):gsub("%%1", tostring(a))) end
        local obj = { getContainer = function() return { isPowered = function() return true end, getItems = function() return { size = function() return 0 end } end } end,
            Activated = function() return true end, getMaxTemperature = function() return 100 end, getTimer = function() return 200 end, isRunningFor = function() return 0 end }
        local function drawn(simple, w)
            ZeD.Settings = { devicesSimple = function() return simple end }
            local at_ = {}
            local pane = setmetatable({ getMouseX = function() return -1 end, getMouseY = function() return -1 end,
                drawText = function(_, t, x, y) at_[#at_ + 1] = { t, x, y } end }, { __index = function() return noop end })
            local sc = { scrollPos = 0, setScrollPos = noop, setBarSize = noop, draw = noop }
            local ok, h = pcall(SA.render, pane, { _playerObj = { getPlayerNum = function() return 0 end } }, 0, 0, w, 900, { zones = {}, scroll = sc }, { kind = "micro", key = "mw", name = "Microwave", dist = 1, obj = obj })
            local one, time
            for _, d in ipairs(at_) do
                if d[1]:find("Cooking", 1, true) then one = d elseif d[1] == "3 minutes 20 seconds left" then time = time or d end
            end
            return ok, h, one, time
        end
        local trunc0, clock0, due0 = rawget(ZeD.Atoms, "truncateText"), getGameTime, ZeD.Refresh.due
        ZeD.Refresh.due = function() return true end
        local core0, hm0 = getCore, ZeD.hm
        getCore = function() return setmetatable({ isCelsius = function() return true end }, { __index = function() return function() return 0 end end }) end
        ZeD.hm = ZeD.hm or function(m) return "0:" .. m end
        ZeD.T.line = function() return 1 end
        ZeD.Molecules.bandH = function() return 30 end
        ZeD.Molecules.drawBand = function() return 30, { buttons = {} } end
        ZeD.Atoms.truncateText = function(t) return t end
        getGameTime = function() return setmetatable({}, { __index = function() return function() return 0 end end }) end
        for _, simple in ipairs({ false, true }) do
            local name = simple and "simple" or "with its face"
            local ok, h, one, time = drawn(simple, 456)
            check("MICROWAVE " .. name .. ": one row where there is room", ok and one and one[1]:find("3 minutes 20 seconds left", 1, true) ~= nil, ok and (one and one[1]) or h)
            local ok2, h2, one2, time2 = drawn(simple, 220)
            check("MICROWAVE " .. name .. ": on a narrow card the time is under the rest", ok2 and one2 and time2 and not one2[1]:find("left", 1, true) and time2[3] == one2[3] + 14,
                ok2 and tostring(one2 and one2[1]) .. " / " .. tostring(time2 and time2[1]) or h2)
            check("MICROWAVE " .. name .. ": the body is taller by that row", ok and ok2 and h and h2 and h2 - h >= 14, tostring(h) .. " " .. tostring(h2))
        end
        ZeD.tr, ZeD.Settings, ZeD.msWords, ZeD.Atoms.truncateText, getGameTime, ZeD.Refresh.due, getCore, ZeD.hm = tr0, set0, nil, trunc0, clock0, due0, core0, hm0
    end
    trip("a drying rack", ZeD.StationMachine, { kind = "machine", name = "Drying Rack", dist = 1,
        _md = { cap = 10, drying = {}, waiting = { { item = {} } }, outputs = { { item = {} }, { item = {} } }, outCap = 10, bag = kinds(12), canStart = true, progress = 0 } },
        300, "craft:m:add:Base.Leaf1", "craft:m:add:Base.Leaf12", { "craft:m:takeAll", "craft:stDrop" })
    local kept = { io = "in", kind = "item", cap = 4, n = 1, res = "r1", items = { group(20) } }
    trip("a mod's station", ZeD.StationGeneral, { kind = "general", name = "Still", dist = 1,
        _gd = { logic = true, canStart = false, progress = 0, res = { kept, { io = "in", kind = "fluid", n = 1, cap = 4 }, { io = "out", kind = "fluid", n = 0, cap = 4 } }, bag = kinds(12) } },
        220, "craft:g:add:Base.Leaf1", "craft:g:add:Base.Leaf12", { "craft:g:take:r1:Base.Leaf20", "craft:stDrop" })
    ZeD.T, getText, instanceof = keepT, keepText, keepInst
end

-- ---------------------------------------------------------------------------
section("WATCH")
-- ---------------------------------------------------------------------------
do
    local keepPhys = ZeD.PhysPx
    local okP, errP = pcall(dofile, Z .. "PhysPx.lua")
    check("WATCH: PhysPx.lua loads", okP and ZeD.PhysPx ~= nil and ZeD.PhysPx.plates ~= nil, errP)
    ZeD_ItemCard = {}
    assert(loadstring((readFile(Z .. "ItemCard.lua") or ""):match("\n(function ZeD_ItemCard:gpDpad%(.-\nend)\n")))()
    -- the card: its strip, its name with the three marks at the row's end, the face's keys at twice their size (the
    -- setting open), the footer's verb; all on show
    -- each window's own way to make a card's stops, cut from it (they name them: the Equip tab's have "equipcard:" before)
    local cwSrc, wwSrc = readFile(Z .. "ZeD_CharacterWindow.lua") or "", readFile(Z .. "ZeD_WorldWindow.lua") or ""
    local wire = wwSrc:match("\nlocal (function _wireWorldCardButtonNav%(.-\nend)\n")
    local MAKE = {
        char = cwSrc:match("\n_buildCardActionFocusables = (function%(win%).-\nend)\n"),
        world = wwSrc:match("\n_buildWorldCardActionFocusables = (function%(win%).-\nend)\n"),
        equip = cwSrc:match("\nlocal function _buildEquipmentFocusables(%(win%).-\nend)\n"),
    }
    check("WATCH: the three windows' stops found", MAKE.char ~= nil and MAKE.world ~= nil and MAKE.equip ~= nil and wire ~= nil)
    assert(loadstring(wire))()
    for k, s in pairs(MAKE) do MAKE[k] = assert(loadstring("return " .. (k == "equip" and "function" or "") .. s))() end
    local ZONE = { char = "charItemCard", world = "worldItemCard", equip = "charTabContent" }
    local hadEquip = ZeD.EquipmentTab
    ZeD.EquipmentTab = { extTakeoverFocusables = noop }
    -- where: whose card it is; gone: keys the reading has scrolled out of sight (the card gives them no stop)
    local function face(name, where, gone)
        local card = setmetatable({ _sb = { visible = false }, _contentH = 500, viewH = function() return 600 end, item = {},
                       scrollToPrevDisclosure = noop, scrollToNextDisclosure = noop, getZoneDockElements = function() return {} end,
                       isVisible = function() return true end, getAbsoluteX = function() return 300 end, getAbsoluteY = function() return 90 end },
                       { __index = ZeD_ItemCard })
        local dp = panel(0, 0, 480, 600)
        dp.getAbsoluteX, dp.getAbsoluteY = card.getAbsoluteX, card.getAbsoluteY   -- (the card gives its stops in the screen's place)
        function card:getActionStripElements()
            local els = {}
            local function stop(id, x, y, w, h, o) o = o or {}; o.id, o.x, o.y, o.w, o.h = id, 300 + x, 90 + y, w, h; els[#els + 1] = o end
            stop("strip_main", 10, 40, 200, 26, { isStrip = true, isPrimary = true })
            stop("name_row", 0, 74, 340, 30)
            for i, m in ipairs({ "fav", "nocraft", "dispose" }) do stop("toggle_" .. m, 344 + i * 30, 78, 22, 22) end
            for _, h in ipairs(ZeD.PhysPx.plates[name].hits) do
                if (h.kind or "press") ~= "look" and not (gone and gone[h.id]) then stop("watch_" .. h.id, 100 + h.x * 2, 110 + h.y * 2, h.w * 2, h.h * 2) end
            end
            stop("verb_drop", 10, 500, 200, 26, { isFooter = true })
            return els
        end
        local w = { _zedLabel = "sim", _focusIdx = 1, _itemCard = card, _drawerItem = {}, _itemDrawerPanel = dp, _drawerPanel = dp, _tabPanel = panel(0, 0, 480, 600) }
        if where == "equip" then w._equipSelected, dp._equipCard, card._backBarRects = "Watch", card, { back = { x = 4, y = 12, w = 60, h = 20 } } end
        w._focusRing = { { zone = ZONE[where], focusable = true, elements = MAKE[where](w), focusedElementIdx = 1 } }
        return w
    end
    -- the fewest presses from a key to the one that ends the setting (each press on its own: no way back remembered)
    local function presses(w, from, pre)
        local seen, line = { [from] = 0 }, { from }
        local i = 1
        while line[i] do
            local a = line[i]
            i = i + 1
            for _, dir in ipairs({ "up", "down", "left", "right" }) do
                local b = press(w, a, dir)
                if seen[b] == nil then
                    seen[b] = seen[a] + 1
                    if b == pre .. "watch_set" or b == pre .. "watch_crown" then return seen[b], b end
                    line[#line + 1] = b
                end
            end
        end
        return 99, "never"
    end
    for _, where in ipairs({ "char", "world", "equip" }) do
        local pre = where == "equip" and "equipcard:" or ""
        for _, name in ipairs({ "digital_black", "digital_gold", "timez_red", "timez_steel", "classic_black", "classic_gold", "timez_easy", "timez_camper", "expensive" }) do
            local nm = "WATCH: " .. name .. ", the " .. where .. " card: "
            local w = face(name, where)
            for _, key in ipairs({ "watch_setdn", "watch_setup" }) do
                local n, to = presses(w, pre .. key, pre)
                check(nm .. "from " .. key .. " to the key that ends the setting, two presses at most", focusOn(w, pre .. key) and n <= 2, n .. " to " .. tostring(to))
            end
            -- Up goes to the strip as from every control: from that key, from Speed, and from an hour key when that key is under it
            local ending = pre .. (focusOn(w, pre .. "watch_set") and "watch_set" or "watch_crown")
            focusOn(w, ending); local e = Focus.getFocusedElement(w)
            for _, key in ipairs({ "watch_setdn", "watch_setup" }) do
                focusOn(w, pre .. key); local d = Focus.getFocusedElement(w)
                local a, b = press(w, ending, "up"), press(w, pre .. key, "up")
                check(nm .. "Up from that key goes to the strip; from " .. key .. " to that key when it is above, else to the strip",
                    a == pre .. "strip_main" and b == (e.y < d.y and ending or pre .. "strip_main"), a .. ", " .. b)
            end
            if focusOn(w, pre .. "watch_speed") then check(nm .. "Up from Speed goes to the strip", press(w, pre .. "watch_speed", "up") == pre .. "strip_main", at(w)) end
            w = face(name, where, { set = true, crown = true })
            check(nm .. "that key read out of sight: Up from an hour key goes to the strip", press(w, pre .. "watch_setdn", "up") == pre .. "strip_main", at(w))
        end
    end
    ZeD.EquipmentTab = hadEquip
    ZeD.PhysPx = keepPhys
end

-- ---------------------------------------------------------------------------
section("WIRED")
-- ---------------------------------------------------------------------------
do
    local function has(file, s) return (readFile(Z .. file) or ""):find(s, 1, true) ~= nil end
    -- 257
    check("RadioTab: a header stop scrolls the face to the top", has("RadioTab.lua", 'fid == "radio:full" or fid:sub(1, 10) == "radio:tab:"'))
    check("RadioTab: the topmost face stop scrolls to the very top", has("RadioTab.lua", "hh.y <= topY + 1 and cy + hh.h <= h then newOff = 0"))
    check("ObjectCards: a header stop scrolls the body to the top", has("ObjectCards.lua", "z.fid == target and not z.body and z.y + (z.h or 0) <= viewY + 1"))
    check("ObjectCards: the body's topmost stop scrolls to the very top", has("ObjectCards.lua", "z.y <= topY + 1 and cy + z.h <= viewH - T.px(8) then newOff = 0"))
    -- 258, in game
    check("ServerTab: the list is a scrolled view", has("ServerTab.lua", 'Fo.scrollView("srv"'))
    check("ServerTab: the follow runs once per stop", has("ServerTab.lua", "st._followId ~= fe.id"))
    check("TicketCards: a card's body is a scrolled view", has("ZeD_TicketCards.lua", 'Fo.scrollView("tk"'))
    check("TicketCards: the follow runs once per stop", has("ZeD_TicketCards.lua", "if t._followId == fe.id then fe = nil"))
    check("Mechanics: the right column is a scrolled view", has("MechanicsTab.lua", 'Fo.scrollView("mech:right"'))
    check("Mechanics: its follow runs once per stop", has("MechanicsTab.lua", "s._followRight ~= gpId"))
    check("Furniture: the body is a scrolled view", has("FurnitureTab.lua", 'Fo.scrollView("fur"'))
    check("Skills and Equipment: the rows are in a scrolled view, the heading's stops are not", has("SkillsTab.lua", 'stampView(win, "_skillsView"')
        and has("EquipmentTab.lua", 'stampView(win, "_equipView"') and has("ZeD_CharacterWindow.lua", 'tagScroll(_buildSkillRowFocusables(win), view)')
        and has("ZeD_CharacterWindow.lua", 'viewOf(win, "_equipView")'))
    -- 258, main menu
    check("main menu: joyDir runs the pad scroll", has("ZeD_MainMenu.lua", "Fo.padScroll(cur.scrollView, dir"))
    check("main menu: MM.panePad and MM.paneView", has("ZeD_MainMenu.lua", "function MM.panePad(") and has("ZeD_MainMenu.lua", "function MM.paneView("))
    check("main menu: a read stop draws its mark only", has("ZeD_MainMenuSaves.lua", "if b.readStop then"))
    local n = 0
    for _, f in ipairs({ "ZeD_MainMenuMods.lua", "ZeD_MainMenuWorld.lua", "ZeD_MainMenuSpawn.lua", "ZeD_MainMenuMail.lua",
                         "ZeD_MainMenuDescEdit.lua", "ZeD_MainMenuWorkshop.lua" }) do
        if has(f, "MM.panePad(self") then n = n + 1 else check(f .. " uses MM.panePad", false) end
    end
    check("the six main menu panes use MM.panePad", n == 6, n)
    check("Mods: the pane follow skips a press the pad scroll kept", has("ZeD_MainMenuMods.lua", "if self.focusId == before then return end"))
    check("Traits: the columns use the pad scroll", has("ZeD_MainMenuTraits.lua", "Fo.padScroll(v, dir"))
    -- 262
    check("Controller map: Select row says the wheel only", has("ZeD_ControllerMap.lua", '"UI_ZeD_CMap_SelWheel"')
        and not has("ZeD_ControllerMap.lua", '"UI_ZeD_CMap_View"'))
    check("Options: the pad figure's Select help says the wheel only", has("ZeD_MainMenuOptionsSub.lua", 'help = "UI_ZeD_CMap_SelWheel"'))
    local en = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""
    local w = en:match('"UI_ZeD_CMap_SelWheel"%s*:%s*"([^"]*)"')
    check("EN: the new words have no layout", w ~= nil and not w:lower():find("layout"), w)
end

print = realPrint
print("pad_scroll_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
