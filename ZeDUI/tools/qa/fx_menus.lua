-- ZeDUI/tools/qa/fx_menus.lua  (Dec 22 2026, QA; tag fx_menus): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua.
-- Presses the fixes of Dec 22 2026 in the right-click menu (the list, the strip, the game's own when ZeD's fails), the
-- questions, the controller's focus and wheels, the lists' bars and boxes, the button band, errors, Messages, the balloons
-- and the hints: the lots menus and hud2. Each check begins with its id; the line over it says what the old code did.
-- Two checks (menus-1) and one (menus-2) are of findings not mended yet: they fail until Build mends them.
-- Puts back: the settings, the hands, the marks, the tabs and windows, the pages, the theme, the game's speed, the pad's
-- mode, every function stood in for, the things given. Writes no file: the hints' file and the clipboard are stood in for.
-- Copy to Zomboid/Lua/ after rt_kit.lua; grep "ZEDQA fx_menus".

if not RT then error("fx_menus: rt_kit.lua first") end
local Q = RT.make("fx_menus")
-- (only in 1.2: the bands' drawing kept on a tape, and the mods that draw the moodles again; the stable line has neither)
Q.maySkip = { "c03-B2", "c37-B1" }
local S = { p = RT.p, pn = RT.pn, undo = {}, scroll = {}, sw = getCore():getScreenWidth(), sh = getCore():getScreenHeight() }
local H = {}
local P = { ok = true }   -- (what the steps of one part share; new for each part)

-- ===================================================================== the queue, by parts
-- a stand-in and what puts it back; whatever a part leaves standing is put back before the next one and at the end
function H.later(name, fn) S.undo[name] = fn end
function H.back(name)
    local fn = S.undo[name]
    S.undo[name] = nil
    if fn then fn() end
end
function H.backAll()
    local names = {}
    for name in pairs(S.undo) do names[#names + 1] = name end
    for _, name in ipairs(names) do pcall(H.back, name) end
end
local function part(fn)
    Q.step(2, function() H.backAll(); P = { ok = not S.dead } end)
    fn()
end
local function step(n, fn) Q.step(n, function() if P.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not P.ok or cond() end, function(ok) if P.ok then fn(ok) end end)
end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
-- a set-up: silent when it is there; when it is not, a line that fails, and the rest of its part is passed over
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, what, detail)
    P.ok = false
    return false
end

-- ===================================================================== helpers
function H.nothing() end
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.same(a, b) return a == b or string.lower(tostring(a)) == string.lower(tostring(b)) end
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
-- the pointer, where the script says: the game's two functions answer it until H.back("ptr")
function H.ptr(x, y)
    S.ptrX, S.ptrY = math.floor(x), math.floor(y)
    if S.undo.ptr then return end
    local gx, gy = getMouseX, getMouseY
    getMouseX = function() return S.ptrX end
    getMouseY = function() return S.ptrY end
    H.later("ptr", function() getMouseX, getMouseY = gx, gy end)
end
-- counts the calls of t[k] until H.back(name); the function itself still runs
function H.count(name, t, k)
    local was, c = t[k], { n = 0 }
    t[k] = function(...) c.n = c.n + 1; return was(...) end
    H.later(name, function() t[k] = was end)
    return c
end
-- a setting of ZeD's, set for one part (setValue alone: nothing is saved)
function H.setOpt(name, o, v)
    if not o then return end
    local was = o:getValue()
    o:setValue(v)
    H.later(name, function() o:setValue(was) end)
end
function H.pause(on)
    if ZEDQA_SPEED then ZEDQA_SPEED(on and 0 or 1) end
    pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(on and 0 or 1) end)
end

-- ===================================================================== the right-click menu
function H.menu()
    local v = getPlayerContextMenu(S.pn)
    return v and v._zedMenu or nil
end
function H.closeMenu() local m = H.menu(); if m then m:close() end end
-- the tool's row brought into view (the wheel's way: the list's own scroll)
function H.reveal(item)
    local c = H.cc()
    local s = c and c._scroll
    local y = c and c._itemRenderYMap and c._itemRenderYMap[item]
    if not (s and y) then return end
    if not (s.visible and s.barSizeRatio and s.barSizeRatio > 0 and s.barSizeRatio < 1) then return end
    local range = s.height / s.barSizeRatio - s.height
    if range <= 0 then return end
    local logical = y - s.y + math.floor(s.scrollPos * range)
    s:setScrollPos(math.max(0, math.min(1, (logical - math.floor(s.height / 3)) / range)))
end
-- what the script puts on the menu: the words of the flashlight's row, and a row with a submenu of S.longN rows
function H.fill(pn, context)
    context:addOption(S.battery, nil, function() S.picked = (S.picked or 0) + 1 end)
    local o = context:addOption(S.long, nil, nil)
    local sub = context:getNew(context)
    context:addSubMenu(o, sub)
    for i = 1, S.longN do sub:addOption("ZeD QA row " .. i, nil, H.nothing) end
end
function H.fillOn(n)
    S.battery, S.long, S.longN = getText("ContextMenu_Remove_Battery"), "ZeD QA long list", n
    if S.undo.fill then return end
    Events.OnFillInventoryObjectContextMenu.Add(H.fill)
    H.later("fill", function() Events.OnFillInventoryObjectContextMenu.Remove(H.fill) end)
end
-- the tool's row right-clicked, the pointer on it
function H.rightClick()
    local c = H.cc()
    local z = c and H.zone(c, S.tool)
    if not z then return false end
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    H.ptr(c:getAbsoluteX() + x, c:getAbsoluteY() + y)
    c:onRightMouseDown(x, y)
    c:onRightMouseUp(x, y)
    return true
end
function H.rowNamed(m, li, name)
    local lv = m and m._levels and m._levels[li]
    for ri, r in ipairs(lv and lv.rows or {}) do if r.def and H.same(r.def.name, name) then return ri end end
    return nil
end
function H.clickRow(m, li, ri)
    local z = ri and H.zone(m, "row:" .. li .. ":" .. ri)
    if not z then return false end
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    m:onMouseDown(x, y)
    m:onMouseUp(x, y)
    return true
end

-- ===================================================================== setup
Q.step(1, function()
    if getGameSpeed() == 0 then H.pause(false) end
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.ph, S.sh2 = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
end)
Q.step(40, function()
    local cw, ww = RT.cw(), RT.ww()
    if not (cw and ww and H.cc() and ZeD.Settings and ZeD.Settings.contextStyleOption) then
        Q.check(false, "set-up: both windows and ZeD's settings are there")
        S.dead = true
        return
    end
    S.charTab, S.worldTab = cw._activeTab, ww._activeTab
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil   -- (the windows' places and pins)
    -- (one that is not pinned rolls up to its title bar while the pointer is elsewhere; the prelude pins both, and the
    -- put-back sets the pins as they were)
    if S.snap then cw:setPinned(true); ww:setPinned(true) end
    RT.charTab("loot")
    RT.worldTab("loot")
    -- his own inventory alone, as a list, whatever was on show before
    local shown, views = cw._containers and cw._containers[cw._viewedContainer or cw._activeContainer], S.p:getModData().ZeD_GridViews
    S.viewWas, S.viewSet = views and views.player, true
    ZeD.InventoryRenderer.setGridKey("player", false, S.p)
    if shown and (not shown.isMain or #(cw._mcSelected or {}) > 0) then
        S.bagWas = shown.inventory
        ZeD_CharacterWindow.showBagAlone(S.pn, S.p:getInventory())
    end
    local have = {}
    local items = S.p:getInventory():getItems()
    for i = 0, items:size() - 1 do have[items:get(i):getFullType()] = true end
    S.have = have
    local got = {}
    for _, ft in ipairs({ "Base.Hammer", "Base.Crowbar", "Base.Screwdriver", "Base.BallPeenHammer", "Base.ClubHammer", "Base.Wrench" }) do
        if #got < 2 and not have[ft] then got[#got + 1] = RT.give(ft) end
    end
    S.tool, S.tool2 = got[1], got[2]
    if not Q.check(S.tool ~= nil and S.tool2 ~= nil, "set-up: two tools of kinds the bag does not hold were given",
        tostring(S.tool and S.tool:getFullType()) .. ", " .. tostring(S.tool2 and S.tool2:getFullType())) then S.dead = true end
    local c = H.cc()
    S.scrollWas = c._scroll and c._scroll.scrollPos
end)

-- ===================================================================== 1. the menu as a list
function H.partList()
    step(4, function()
        H.setOpt("style", ZeD.Settings.contextStyleOption, 2)
        H.setOpt("guess", ZeD.Settings.menuGuessOption, 2)
        H.fillOn(150)
        H.reveal(S.tool)
    end)
    step(10, function() need(H.rightClick(), "c04-S1 set-up: the tool's row in the bag takes a right-click", S.tool:getName()) end)
    waitFor(2, 120, function() return H.menu() ~= nil end, function(ok)
        local m = H.menu()
        need(ok and m.Type == "ZeD_ContextList" and m._levels[1].head, "c04-S1 set-up: ZeD's list opens on the tool, its name over it",
            tostring(m and m.Type))
    end)
    step(3, function()
        local R = ZeD.ContextMenu.Registry
        P.asks = H.count("asks", R, "getTargetDisplay")
        P.draws = H.count("draws", R, "highlight")   -- (once a drawn frame, at the end of the list's drawing)
    end)
    step(30, function()
        local m = H.menu()
        H.back("asks"); H.back("draws")
        if not need(m ~= nil, "c04-S1 set-up: the list stays open") then return end
        -- before: the heading's name was looked up afresh in every drawing of the list (as many as the frames)
        check(P.asks.n == 0 and P.draws.n >= 15, "c04-S1 the open list does not look up its heading again on each frame",
            P.asks.n .. " lookups in " .. P.draws.n .. " drawn frames")
        -- before: the delay of a menu's hints was kept in a table of the file, by menu, and never let go
        check(type(m._zedHoverSt) == "table", "c03-S1 the list keeps its hints' delay on itself, so it goes when the menu does",
            type(m._zedHoverSt))
        -- the pointer goes to a row with no submenu whose next row is a choice too
        local lv = m._levels[1]
        for ri, r in ipairs(lv.rows) do
            local d, nx = r.def, lv.rows[ri + 1] and lv.rows[ri + 1].def
            local z = d and nx and H.zone(m, "row:1:" .. ri)
            if z and not (P.ri or d.heading or nx.heading or d.subOption or (d.children and #d.children > 0)) then
                P.ri, P.def = ri, d
                H.ptr(z.x + z.w / 2, z.y + z.h / 2)
            end
        end
    end)
    waitFor(1, 90, function()
        local m = H.menu()
        return m ~= nil and P.ri ~= nil and m._nav == "mouse" and m._levels[1].sel == P.ri and m._hlDef == P.def
    end, function(ok)
        P.lit = check(ok, "c26-B1 set-up: the row under the pointer is the lit one", tostring(P.def and P.def.name))
        local m = H.menu()
        if P.lit then m:onMouseWheel(1) end
    end)
    step(4, function()
        local m = H.menu()
        if not (P.lit and m) then return end
        local lv = m._levels[1]
        local def = lv.sel and lv.rows[lv.sel] and lv.rows[lv.sel].def
        -- before: the selection went to the next row, the menu still followed the pointer, and no row was lit
        check(lv.sel ~= P.ri and def ~= nil and m._hlDef == def, "c26-B1 a notch of the wheel lights the row it goes to",
            "from " .. tostring(P.def.name) .. " to " .. tostring(def and def.name) .. ", lit " .. tostring(m._hlDef and m._hlDef.name))
    end)
    step(2, function()
        local G, ft = ZeD.MenuGuess, S.tool:getFullType()
        local pn, move, picks = S.pn, G._moves[S.pn], G._picks[S.pn]
        local was = picks and picks.map[ft]
        G._moves[pn] = nil
        H.later("picks", function()
            G._moves[pn] = move
            local now = G._picks[pn]
            if now and now.map[ft] ~= was then
                now.map[ft] = was
                if was == nil then
                    for i = #now.order, 1, -1 do if now.order[i] == ft then table.remove(now.order, i) end end
                end
            end
        end)
        S.picked = nil
        local m = H.menu()
        need(m ~= nil and H.clickRow(m, 1, H.rowNamed(m, 1, S.battery)), "c35-B5 set-up: the row Remove Battery is on the list and takes a click", S.battery)
    end)
    waitFor(1, 60, function() return S.picked ~= nil and H.menu() == nil end, function(ok)
        local names = ZeD.MenuGuess._picks[S.pn] and ZeD.MenuGuess._picks[S.pn].map[S.tool:getFullType()]
        -- before: every row that begins with "Remove " counted as one that throws away, so the pick was not kept
        check(ok and names ~= nil and H.same(names[1], S.battery), "c35-B5 the menu keeps the pick of a row named Remove Battery",
            "ran " .. tostring(S.picked) .. ", kept " .. tostring(names and names[1]))
    end)
    step(6, function() need(H.rightClick(), "c35-B5 set-up: the tool takes a second right-click") end)
    waitFor(2, 120, function() return H.menu() ~= nil end, function(ok)
        if not need(ok, "c35-B5 set-up: the list opens a second time") then return end
        local m = H.menu()
        local lv = m._levels[1]
        local def = lv.sel and lv.rows[lv.sel] and lv.rows[lv.sel].def
        -- before: nothing was kept, so it opened on Equip Primary
        check(m._zedGuessRule == "repeat" and def ~= nil and H.same(def.name, S.battery), "c35-B5 the next menu on that kind of tool opens on that row",
            "opens on " .. tostring(def and def.name) .. ", rule " .. tostring(m._zedGuessRule))
    end)
    step(3, function()
        local m = H.menu()
        need(m ~= nil and H.clickRow(m, 1, H.rowNamed(m, 1, S.long)), "long list set-up: the row with 150 rows behind it takes a click")
    end)
    step(5, function()
        local m = H.menu()
        local rows = m and m._levels[2] and #m._levels[2].rows or 0
        if not need(rows >= S.longN, "long list set-up: its submenu is open", rows .. " rows") then return end
        local n, low = 0, 0
        for _, z in ipairs(m._hitZones) do
            if type(z.id) == "string" and z.id:sub(1, 6) == "row:2:" then
                n = n + 1
                if z.y >= S.sh then low = low + 1 end
            end
        end
        -- before (the change that came with c04-S1's): all 150 rows were drawn and pressed for, 100 of them under the screen
        check(n > 5 and n < rows and low == 0, "long list (no id) a submenu longer than the screen draws only the rows on it",
            n .. " of " .. rows .. " rows, " .. low .. " below the screen")
    end)
    step(2, function() H.closeMenu(); H.backAll() end)
end
part(H.partList)

-- ===================================================================== 2. the menu as a strip
function H.partStrip()
    step(4, function()
        H.setOpt("style", ZeD.Settings.contextStyleOption, 1)
        H.fillOn(ZeD.T.ctx.maxVisible + 4)
        H.reveal(S.tool)
    end)
    step(10, function() need(H.rightClick(), "c26-S2 set-up: the tool's row takes a right-click") end)
    waitFor(2, 120, function() return H.menu() ~= nil end, function(ok)
        local m = H.menu()
        need(ok and m.Type == "ZeD_ContextMenu", "c26-S2 set-up: ZeD's strip opens on the tool", tostring(m and m.Type))
    end)
    step(4, function()
        local m = H.menu()
        for i, d in ipairs(m and m._ctx.items or {}) do
            if H.same(d.name, S.long) then m._ctx.selected = i; m:confirm(); break end
        end
        local c = m and m._ctx
        local one = true   -- (its rows are all of one group, Back apart: the case)
        for i = 3, c and #c.items or 0 do if c.items[i].category ~= c.items[2].category then one = false end end
        need(c ~= nil and #c.path == 1 and #c.items == S.longN + 1 and c.truncating and one, "c26-S2 set-up: its submenu is open, longer than the strip, one group",
            c and (#c.items .. " cells, one group " .. tostring(one)) or "no strip")
    end)
    step(5, function() P.items = H.menu() and H.menu()._ctx.items end)
    step(4, function()
        local m = H.menu()
        if not need(m ~= nil and P.items ~= nil, "c26-S2 set-up: the strip stays open") then return end
        local c = m._ctx
        -- before: every frame made a new list of all its cells
        check(c.items == P.items, "c26-S2 an open submenu keeps its list of cells from frame to frame", #c.items .. " cells")
        local n = #c.items
        P.from = c.pos
        m:onJoypadDown(Joypad.LBumper)
        P.first = c.pos
        m:onJoypadDown(Joypad.LBumper)
        -- before: the second LB left the strip at place 2 of its three copies: three empty cells at its left end
        check(c.pos >= n + 1 and c.pos <= 2 * n and c.selected == 2, "c26-B2 LB twice in a long submenu stays in the strip's middle copy",
            "place " .. P.from .. ", " .. P.first .. ", " .. c.pos .. "; the middle is " .. (n + 1) .. " to " .. 2 * n .. ", cell " .. c.selected)
    end)
    step(2, function() H.closeMenu(); H.backAll() end)
end
part(H.partStrip)

-- ===================================================================== 3. the game's own menu, when ZeD's can not be made
function H.partFallback()
    step(4, function()
        local R = ZeD.ContextMenu.Registry
        local was = R.buildActionsFromVanilla
        R.buildActionsFromVanilla = function() return {} end   -- (no actions: ZeD hands the right-click back to the game)
        H.later("tree", function() R.buildActionsFromVanilla = was end)
        H.fillOn(8)
        H.reveal(S.tool)
    end)
    step(10, function() need(H.rightClick(), "c50-B3 set-up: the tool's row takes a right-click") end)
    waitFor(3, 120, function()
        local v = getPlayerContextMenu(S.pn)
        return v ~= nil and v._zedFailed == true and v:getIsVisible() and v:getX() >= 0
    end, function(ok)
        local v = getPlayerContextMenu(S.pn)
        for i, o in ipairs(v and v.options or {}) do if o.name == S.long and o.subOption then P.i, P.sub = i, v:getSubMenu(o.subOption) end end
        need(ok and P.sub ~= nil, "c50-B3 set-up: the game's own menu shows in its place, with a row that has a submenu",
            "failed " .. tostring(v and v._zedFailed) .. ", row " .. tostring(P.i))
    end)
    step(3, function()
        local v = getPlayerContextMenu(S.pn)
        local y = v:getItemY(P.i) + math.floor(v.itemHgt / 2)
        H.ptr(v:getX() + 20, y)
        -- (the submenu's rows as they are drawn: the game keeps every menu's place inside the screen, so its place alone
        -- does not say whether it can be seen)
        local sub, words = P.sub, { n = 0 }
        P.words = words
        sub.drawText = function(self, ...) words.n = words.n + 1; return ISContextMenu.drawText(self, ...) end
        H.later("words", function() sub.drawText = nil end)
        v:onMouseMove(1, 1)
        P.single = v:isOptionSingleMenu()
        if P.single then v:onMouseUp(20, y - v:getY()) end   -- (the game's setting for one menu at a time: a click opens it)
    end)
    waitFor(3, 60, function() return P.sub:getIsVisible() and P.words.n >= S.longN and P.sub:getX() >= 0 and P.sub:getX() < S.sw end, function(ok)
        -- before: ZeD parked and never drew a submenu, the game's own menu's neither
        check(ok, "c50-B3 a row with a submenu opens it on the screen", P.words.n .. " words drawn, at " .. math.floor(P.sub:getX()) .. ", "
            .. math.floor(P.sub:getY()) .. ", shown " .. tostring(P.sub:getIsVisible()) .. ", one menu at a time " .. tostring(P.single))
        getPlayerContextMenu(S.pn):hideAndChildren()
        H.backAll()
    end)
end
part(H.partFallback)

-- ===================================================================== 4. a question on screen
function H.partPrompt()
    step(4, function()
        local got = {}
        local o = ISModalDialog:new(math.floor(S.sw / 2) - 150, math.floor(S.sh / 2) - 50, 300, 100, string.rep("word ", 2500), true, nil,
            function(_, b) got[#got + 1] = tostring(b and b.internal) end, S.pn)
        P.o, P.got = o, got
        o._zedSource = nil   -- (nothing of it kept in Messages)
        o:initialise()
        o:addToUIManager()
        H.later("prompt", function() if not o._dead then o:destroy() end end)
    end)
    waitFor(5, 60, function() return P.o ~= nil and P.o._g ~= nil and P.o:isReallyVisible() end, function(ok)
        local o = P.o
        local g = o._g
        if not need(ok and o.kind == "question" and #g.buttons == 2, "c38-B5 set-up: the game's question opens as ZeD's, with two answers", tostring(o.kind)) then return end
        local low = 0
        for _, r in ipairs(g.buttons) do low = math.max(low, o:getAbsoluteY() + r.y + r.h) end
        -- before: the window was as tall as its words, the answers far under the screen's edge
        check(low <= S.sh and o:getHeight() <= S.sh, "c38-B5 a question of 2,500 words fits the screen, its answers on it",
            "height " .. math.floor(o:getHeight()) .. ", answers end at " .. math.floor(low) .. ", the screen " .. S.sh)
        local a = o._scroll or 0
        o:onMouseWheel(1)
        local b = o._scroll or 0
        if g.rich then o:onJoypadDirDown() end
        local c = o._scroll or 0
        if g.rich then o:onJoypadDirUp() end
        -- before: the words did not scroll
        check((o._maxScroll or 0) > 0 and b > a and c > b and o._scroll == b, "c38-B5 the wheel and the pad's Down and Up scroll its words",
            "scroll " .. a .. ", " .. b .. ", " .. c .. ", " .. tostring(o._scroll) .. " of " .. tostring(o._maxScroll))
    end)
    step(4, function() getCore():TakeFullScreenshot("zqa_fx_menus_1_long_question") end)
    step(6, function()
        local o, hit = P.o, nil
        for _, h in ipairs(o._g.hits) do if h.b ~= nil and h.b == o.yes then hit = h end end
        if not need(hit ~= nil, "c38-B5 set-up: the answer Yes takes a press") then return end
        o:onMouseDown(hit.x + 4, hit.y + 4)
        o:onMouseUp(hit.x + 4, hit.y + 4)
    end)
    waitFor(1, 120, function() return #P.got > 0 end, function()
        check(#P.got == 1 and P.got[1] == "YES" and P.o._dead == true, "c38-B5 its Yes answers once and shuts it (a guard)",
            #P.got .. " answers, " .. tostring(P.got[1]))
        H.back("prompt")
    end)
    -- another mod's wrapper round the game's question, as a mod sets one: it calls the one that was there
    step(4, function()
        local cls = ISModalDialog
        if not need(cls._zedPromptNew ~= nil and cls._zedSetOrig ~= nil and cls._zedOrigNew ~= nil and cls.new == cls._zedPromptNew,
            "c50-B4 set-up: ZeD's question is in the game's place") then return end
        local orig, was, asked = cls._zedOrigNew, cls.new, { n = 0 }
        P.asked = asked
        cls.new = function(self, ...)
            asked.n = asked.n + 1
            if asked.n > 60 then return { qaStub = true } end   -- (the old code's loop, cut short before it fills the game's stack)
            return was(self, ...)
        end
        H.later("wrap", function()
            cls._zedSetOrig(orig)
            cls.new = cls._zedPromptNew
        end)
    end)
    waitFor(2, 120, function() return ISModalDialog.new == ISModalDialog._zedPromptNew end, function(ok)
        if not need(ok, "c50-B4 set-up: ZeD's question takes its place again over the other mod's") then return end
        local o = ISModalDialog.new(ISModalDialog:derive("QAfxMenus"), 10, 10, 10, 10, "t", false)
        local n = P.asked.n
        H.back("wrap")
        -- before: ZeD's called the mod's and the mod's called ZeD's without end, and the game froze
        check(n == 1 and type(o) == "table" and not o.qaStub, "c50-B4 a mod's wrapper round the game's question is asked once, then the game's own answers",
            "asked " .. n .. " times")
    end)
end
part(H.partPrompt)

-- ===================================================================== 5. the controller's focus
local F = RT.focus()
local Det = ZeD.Input and ZeD.Input.Detector
-- the input mode held on the controller (none is plugged in)
function H.padMode()
    if S.lock == nil then
        local gp = S.p:getModData().ZeD_Gamepad
        S.lock = gp and gp.inputModeLock or false
    end
    Det.setLockedMode("gamepad")
    H.later("mode", function()
        F.releaseFocus(S.pn)
        Det.setLockedMode("kbm")   -- (told again on the next frame; H.unlock lets the lock go)
    end)
end
function H.unlock()
    if S.lock == nil then return end
    Det.setLockedMode(nil)
    if S.lock == "kbm" or S.lock == "gamepad" then Det.setLockedMode(S.lock) end
end
function H.zoneOf(w, name)
    for _, z in ipairs(w and w._focusRing or {}) do if z.zone == name then return z end end
    return nil
end
function H.partFocus()
    step(1, H.padMode)
    Q.waitMs(300)
    step(3, function()
        H.pause(true)
        H.later("pause", function() H.pause(false) end)
        Det.setLockedMode(nil)
    end)
    Q.waitMs(300)   -- (two changes of the mode within 200 ms: the second is not taken)
    step(2, function()
        if need(Det.getMode(S.pn) == "gamepad" and getGameSpeed() == 0, "c44-B2 set-up: the game is paused, the mode still the controller's",
            tostring(Det.getMode(S.pn)) .. ", speed " .. tostring(getGameSpeed())) then triggerEvent("OnKeyPressed", 102) end   -- (F15: nothing binds it)
    end)
    waitFor(1, 60, function() return Det.getMode(S.pn) == "kbm" end, function(ok)
        -- before: the mode was told on the game's ticks alone, so it stayed as it was for the whole pause
        check(ok and getGameSpeed() == 0, "c44-B2 a key pressed while the game is paused turns the mode to the keyboard at once",
            "mode " .. tostring(Det.getMode(S.pn)) .. ", speed " .. tostring(getGameSpeed()))
        H.padMode()
    end)
    step(4, function()
        local w = RT.cw()
        F.claimFocus(w)
        local z, at = H.zoneOf(w, "charTabBar"), F.getFocusedElement(w)
        for _, e in ipairs(z and z.elements or {}) do
            if e.id ~= nil and not P.stop and not (at and at.id == e.id) then P.stop = e.id end
        end
        if need(F.getFocusedWindow(S.pn) == w and P.stop ~= nil and getGameSpeed() == 0, "c44-S1 set-up: the pad is on the Character window, the game paused",
            tostring(at and at.id) .. ", to " .. tostring(P.stop)) then F.focusByIdSoon(w, "charTabBar", P.stop) end
    end)
    waitFor(2, 30, function() return not F.soonPending(RT.cw()) end, function(ok)
        local el = F.getFocusedElement(RT.cw())
        -- before: a landing asked for waited for the game's next tick, so for the end of the pause
        check(ok and getGameSpeed() == 0 and el ~= nil and el.id == P.stop, "c44-S1 a landing asked for while paused comes while paused",
            "asked " .. tostring(P.stop) .. ", on " .. tostring(el and el.id))
        H.back("pause")
    end)
    step(6, function()
        local w = RT.cw()
        F.claimFocus(w)
        F.focusWhere(w, "charMainInv", function(e) return e.item ~= nil end)
        F.tick()
        local el = F.getFocusedElement(w)
        if not need(F.getFocusedWindow(S.pn) == w and el ~= nil and el.item ~= nil and getGameSpeed() > 0, "c44-B4 set-up: the pad is on a row of the list") then return end
        local was, n = el.onActivate, 0
        el.onActivate = function() n = n + 1 end
        local function press(letGo)
            F.dispatchJoypadDown(w, Joypad.AButton, { player = S.pn })
            F.qaButton("A", true, S.pn)
            F.tick()
            if letGo then F.releaseFocus(S.pn) end
            F.qaButton("A", false, S.pn)
            F.tick()
            F.qaButton("A", nil, S.pn)
        end
        press(false)
        local tap = n
        press(true)
        el.onActivate = was
        -- before: the press was kept, and ran the row as A came up, on a window that had let the pad go
        check(tap == 1 and n == 1, "c44-B4 an A still down when its window lets the pad go does nothing as it comes up",
            "a plain tap ran the row " .. tap .. " times, the kept one " .. (n - tap))
    end)
    step(4, function()
        F.claimFocus(RT.cw())
        RT.charTab("equip")
    end)
    waitFor(12, 120, function() local w = RT.cw(); return w ~= nil and w._activeTab == "equip" and w._equipDefenseZone ~= nil end, function(ok)
        local w = RT.cw()
        if not need(ok, "c44-B3 set-up: the Equip tab opens", tostring(w and w._activeTab)) then return end
        local tried, jumped = 0, nil
        for _, f in ipairs(F.flatElements(w)) do
            if f.zone == "charTabContent" and f.el and f.el.item and F.focusWhere(w, "charTabContent", function(e) return e.id == f.id end) then
                tried = tried + 1
                local r = F.previewMove(w, "down")
                if r.pass == "wrap" then jumped = tostring(f.id) .. " to " .. tostring(r.id) end
            end
        end
        -- the same on a made-up window: one stop with a thing in it, the band's Transfer all below it, off to the side
        local function down(zone)
            return F.previewMove({ playerNum = S.pn, _focusIdx = 1, _focusRing = {
                { zone = zone, focusable = true, focusedElementIdx = 1, elements = { { id = "thing", item = S.tool, x = 0, y = 0, w = 40, h = 20 } } },
                { zone = "charCtl", focusable = true, elements = { { id = "all", ccKey = "xfer", x = 200, y = 100, w = 40, h = 20 } } } } }, "down")
        end
        local slot, row = down("charTabContent"), down("charMainInv")
        -- before: Down from any stop that holds a thing went to Transfer all, as from the list's last row
        check(jumped == nil and slot.zone == nil and row.zone == "charCtl" and row.pass == "wrap",
            "c44-B3 Down from the lowest worn thing does not jump to Transfer all; from the list's last row it still does",
            tried .. " worn things tried, jumped " .. tostring(jumped) .. "; made up: a slot to " .. tostring(slot.zone) .. ", a row to " .. tostring(row.zone))
        RT.charTab("loot")
    end)
    step(4, function()
        -- a stop to the right of a band of two: the band's entry stop is its far one
        local w = { playerNum = S.pn, _focusIdx = 1, _focusRing = {
            { zone = "qaSide", focusable = true, focusedElementIdx = 1, elements = { { id = "side", x = 200, y = 0, w = 20, h = 20 } } },
            { zone = "charCtl", focusable = true, entryElementIdx = 1, elements = {
                { id = "entry", x = 0, y = 0, w = 40, h = 20 }, { id = "near", x = 100, y = 0, w = 40, h = 20 } } } } }
        local r = F.previewMove(w, "left")
        F.dispatchJoypadDir(w, "left")
        local el = F.getFocusedElement(w)
        local b = F.previewMove(w, "right")
        -- before: the move named the nearest stop and landed on the entry one, so the way back was not known: it went to "near"
        check(r.id == "entry" and el ~= nil and el.id == "entry" and b.id == "side" and b.pass == "back",
            "c44-B5 a move into the band names the stop it lands on, and the opposite press goes back",
            "named " .. tostring(r.id) .. ", landed " .. tostring(el and el.id) .. ", back to " .. tostring(b.id) .. " (" .. tostring(b.pass) .. ")")
    end)
    Q.step(2, function() H.back("pause"); H.back("mode") end)
    Q.waitMs(350)
    Q.step(1, H.unlock)
end
part(H.partFocus)

-- ===================================================================== 6. the controller's wheels
local D, W = ZeD.DpadWheels, ZeD.Wheel
function H.closeWheels()
    local st = D.state[S.pn]
    if st and st.menu then st.menu:undisplay() end
    D.state[S.pn] = nil
    for _, m in ipairs({ getPlayerRadialMenu(S.pn), getPlayerBackButtonWheel(S.pn) }) do if m and m:isReallyVisible() then m:undisplay() end end
end
-- the middle of slice i, in the wheel's own pixels (slice 1 at the top, then clockwise)
function H.slicePoint(menu, i)
    local _, _, r, cx, cy = W.geom(menu)
    local a = math.rad(-90 + (i - 1) * 360 / math.max(#menu.slices, 2))
    return cx + r * math.cos(a), cy + r * math.sin(a)
end
function H.pressSlice(i)
    local menu = D.state[S.pn].menu
    menu:onMouseDown(H.slicePoint(menu, i))
end
function H.wheelUp(dir, levels)
    local st = D.state[S.pn]
    return st ~= nil and st.dir == dir and #st.path == levels and st.menu:isReallyVisible()
end
function H.partWheels()
    step(2, function()
        -- two players on one screen, as far as the game's own question goes; the slice is read, never taken
        local function safety()
            for _, e in ipairs(D.B.social(S.p, S.pn) or {}) do if e.name == ZeD.tr("UI_ZeD_Wheel_Safety") then return e end end
            return {}
        end
        local was, two = getNumActivePlayers, nil
        getNumActivePlayers = function() return 2 end
        pcall(function() two = safety() end)
        getNumActivePlayers = was
        two = two or {}
        local one = safety()
        -- before: the slice said "On a server only" in split screen too, though it had its press
        check(two.run ~= nil and two.off == nil and one.off ~= nil, "c28-B1 with two players on one screen the Social wheel's Safety slice works; with one it is off",
            "two: " .. tostring(two.off or two.detail) .. ", one: " .. tostring(one.off or one.detail))
    end)
    step(2, function()
        local p = S.p
        local ft = nil
        for _, k in ipairs({ "Base.SpearCrafted", "Base.Machete", "Base.HandAxe" }) do if not ft and not S.have[k] then ft = k end end
        local a, b, knife = ft and RT.give(ft), ft and RT.give(ft), RT.give("Base.KitchenKnife")
        if not need(a ~= nil and b ~= nil and knife ~= nil, "c28-B4 set-up: two weapons of one kind and a knife were given", tostring(ft)) then return end
        -- every other weapon he carries reads as worn out for this step
        local kept, items = {}, p:getInventory():getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            if instanceof(it, "HandWeapon") and it ~= b and it:getCondition() > 1 then
                kept[#kept + 1] = { it = it, c = it:getCondition() }
                it:setCondition(1)
            end
        end
        local hand = p:getPrimaryHandItem()
        p:setPrimaryHandItem(a)
        local slice, none, withKnife, said = {}, {}, {}, {}
        local function says(e) return tostring(e.name or e.off) .. (e.item and (" at " .. e.item:getCondition()) or "") end
        pcall(function()
            for _, e in ipairs(D.H.weapons(p)) do if e.key == ft then slice = e end end
            none = D.C.weaponsPick(p, S.pn) or {}
            said[1] = says(none)
            knife:setCondition(5)
            withKnife = D.C.weaponsPick(p, S.pn) or {}
            said[2] = says(withKnife)
        end)
        p:setPrimaryHandItem(hand)
        for _, k in ipairs(kept) do k.it:setCondition(k.c) end
        -- before: the better one of the two stood for the kind, so the wheel offered to swap and did not say which was in hand
        check(slice.item == a and slice.detail == ZeD.tr("UI_ZeD_Wheel_InYourHands"), "c28-B4 the weapon in hand stands for its kind on the wheel, a better one in the bag or not",
            ft .. ": " .. tostring(slice.detail) .. ", the one in hand " .. tostring(slice.item == a))
        -- before the fix of c28-B4 the chord took the fresh one; since then it takes another kind or says "In your hands"
        check(none.item == b and none.off == nil, "menus-1 the weapon chord takes the fresh one when the one in hand is worn (not mended yet: a fail is right)",
            "takes " .. tostring(said[1]) .. ", the fresh one is at " .. b:getCondition())
        check(withKnife.item == b and withKnife.off == nil, "menus-1 the same with a knife half worn in the bag too (not mended yet: a fail is right)",
            "takes " .. tostring(said[2]) .. ", the fresh one is at " .. b:getCondition())
    end)
    step(2, function()
        F.releaseFocus(S.pn)
        H.closeWheels()
        H.later("wheels", H.closeWheels)
        local HS, taught = ZeD.HintStrip, ZeD.HintStrip.taught
        HS.taught = H.nothing   -- (a wheel opened counts as one learned, in the hints' file: these do not)
        H.later("taught", function() HS.taught = taught end)
        P.sorts = H.count("sorts", ZeD.QuickWheel, "collect")
        ISDPadWheels.onDisplayLeft({ player = S.pn, id = nil })
        H.back("sorts")
    end)
    waitFor(8, 90, function() return H.wheelUp("left", 1) end, function(ok)
        if not need(ok, "c42-B6 set-up: the controller's Character wheel opens") then return end
        -- before: whole lists of his food, drink and medicine were put in order only to learn whether there was any
        check(P.sorts.n == 0, "wheel opening (no id) the Character wheel opens without sorting what he carries", P.sorts.n .. " lists sorted")
        local menu = D.state[S.pn].menu
        P.i, P.n, P.hit = 1, 0, 0
        menu.getMouseX = function() local x = H.slicePoint(menu, P.i); return x end
        menu.getMouseY = function() local _, y = H.slicePoint(menu, P.i); return y end
        H.later("aim", function() menu.getMouseX, menu.getMouseY = nil, nil end)
    end)
    -- the pointer goes on to the next slice with every drawn frame; was the one asked for the lit one?
    waitFor(1, 90, function()
        local st = D.state[S.pn]
        if not st then return true end
        P.n = P.n + 1
        if st.menu._zedPoint == P.i then P.hit = P.hit + 1 end
        P.i = P.i % #st.menu.slices + 1
        return P.n >= 30
    end, function()
        H.back("aim")
        -- before: the lit slice was told ten times a second, so it was five or so frames behind
        check(P.n >= 30 and P.hit >= P.n - 1, "c42-B6 the lit slice of a wheel follows the pointer on every drawn frame", P.hit .. " of " .. P.n .. " frames")
    end)
    step(2, function()
        local pn, st = S.pn, D.state[S.pn]
        local at = nil
        for i, e in ipairs(st and st.path[1].entries or {}) do if e.sub == D.C.tabs and not e.off then at = i end end
        if not need(at ~= nil, "c28-B2 set-up: the wheel has its Tabs slice") then return end
        -- tabs of our own, on the list for this step alone, so there are fourteen or more to choose from
        local T, live = ZeD_CharacterWindow.TABS, 0
        local base = #T
        for _, e in ipairs(D.C.tabs(S.p, pn)) do if not e.off then live = live + 1 end end
        local more = math.max(0, 14 - live)
        for i = 1, more do T[base + i] = { id = "zqa" .. i, label = function() return "QA tab " .. i end, group = 2, iconName = "craft-tab-white" } end
        P.names = {}
        local ok, err = pcall(function()
            for _, e in ipairs(D.C.tabs(S.p, pn)) do if not e.off then P.names[#P.names + 1] = e.name end end
            H.pressSlice(at)
        end)
        for i = base + more, base + 1, -1 do T[i] = nil end
        need(ok, "c28-B2 set-up: the Tabs slice takes a press", tostring(err))
    end)
    waitFor(8, 90, function() return H.wheelUp("left", 2) end, function(ok)
        if not need(ok, "c28-B2 set-up: the ring of tabs opens") then return end
        local menu, list = D.state[S.pn].menu, D.state[S.pn].path[2].entries
        local last = list[11] or {}
        P.first = {}
        for i = 1, 10 do P.first[i] = list[i] and list[i].name end
        -- before: the ring showed the first eleven and dropped the rest without a word
        P.more = check(#list == 11 and last.more == true and last.name == getText("ContextMenu_More") and #menu.slices == 12 and W.isBack(menu.slices[12]),
            "c28-B2 more tabs than a ring holds: its eleventh slice is More, Back after it",
            #P.names .. " tabs, " .. #list .. " for the ring, the eleventh " .. tostring(last.name) .. ", " .. #menu.slices .. " slices")
        getCore():TakeFullScreenshot("zqa_fx_menus_2_more_on_the_ring")
    end)
    step(6, function() if P.more then H.pressSlice(11) end end)
    waitFor(8, 90, function() return not P.more or H.wheelUp("left", 3) end, function(ok)
        if not P.more then return end
        local lv = D.state[S.pn] and D.state[S.pn].path[3]
        local seen, lost = {}, 0
        for _, name in ipairs(P.first) do seen[name] = true end
        for _, e in ipairs(lv and lv.entries or {}) do seen[e.name] = true end
        for _, name in ipairs(P.names) do if not seen[name] then lost = lost + 1 end end
        P.lost, P.rest = lost, lv and #lv.entries or 0
        if ok then H.pressSlice(#D.state[S.pn].menu.slices) end   -- (Back)
    end)
    waitFor(8, 90, function() return not P.more or H.wheelUp("left", 2) end, function(ok)
        if not P.more then return end
        local st = D.state[S.pn]
        -- before: no such ring
        check(P.lost == 0 and P.rest > 0 and ok and #st.path[2].entries == 11, "c28-B2 More opens the rest, every tab is on one of the two rings, and Back comes back",
            P.rest .. " on the second ring, " .. P.lost .. " of " .. #P.names .. " tabs on neither, back " .. tostring(ok))
    end)
    step(2, H.closeWheels)
    step(6, function() ISDPadWheels.onDisplayUp({ player = S.pn, id = nil }) end)
    waitFor(8, 90, function() return H.wheelUp("up", 1) end, function(ok)
        if not need(ok, "c02-S4 set-up: the controller's Social wheel opens") then return end
        local A, menu = ZeD.Atoms, D.state[S.pn].menu
        local was, c, real = A.drawDisabledStipple, { cells = 0, rects = 0, rows = 0 }, nil
        P.dots = c
        -- the wheel's Java element stood in for while its dots are drawn: each call is counted and passed on (its drawRect stays
        -- the game's own: with another one on it ZeD draws dot by dot as before, ZeD.Atoms.lineJo)
        local counter = {
            DrawTextureScaledColor = function(_, tex, x, y, w, h, r, g, b, a)
                c.rects = c.rects + 1
                real:DrawTextureScaledColor(tex, x, y, w, h, r, g, b, a)
            end,
            DrawSubTextureRGBA = function(_, tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
                c.rows = c.rows + 1
                real:DrawSubTextureRGBA(tex, sx, sy, sw, sh, x, y, w, h, r, g, b, a)
            end,
        }
        A.drawDisabledStipple = function(panel, ...)
            if panel ~= menu or panel.javaObject == nil then return was(panel, ...) end
            c.cells = c.cells + 1
            real = panel.javaObject
            panel.javaObject = counter
            pcall(was, panel, ...)
            panel.javaObject = real
        end
        H.later("dots", function() A.drawDisabledStipple = was end)
    end)
    step(12, function()
        H.back("dots")
        -- before: a call into the game for each dot, 242 a slice, on every frame
        check(P.dots.cells >= 3 and P.dots.rects == 0 and P.dots.rows > 0, "c02-S4 the dots over a slice that is off are drawn in rows, not one call a dot",
            P.dots.rects .. " dots and " .. P.dots.rows .. " rows drawn for " .. P.dots.cells .. " slices")
        H.back("wheels")
    end)
end
part(H.partWheels)

-- ===================================================================== 7. lists, boxes and bars
-- a letter, over and over, until the text is at least so wide
function H.wide(font, letter, least)
    local s = letter
    while ZeD.TM:MeasureStringX(font, s) < least do s = s .. letter end
    return s
end
-- an own small panel with the mod's shared bar on it; the pointer and the button are what P.bar says, for its drawing alone
function H.barPanel(w, h)
    if not S.Bar then
        S.Bar = ISPanel:derive("QAfxMenusBar")
        function S.Bar:prerender() end
        function S.Bar:render()
            local b = P.bar
            if not b then return end
            b.draws[#b.draws + 1] = getTimestampMs()
            local was = isMouseButtonDown
            isMouseButtonDown = function(n) return n == 0 and b.down end
            pcall(ZeD.Molecules.scrollBar, self, nil, "qa", 0, 0, b.w, b.h, b.scroll, b.total, b.take, b.opts)
            isMouseButtonDown = was
        end
        function S.Bar:getMouseX() return P.bar and P.bar.mx or -1 end
        function S.Bar:getMouseY() return P.bar and P.bar.my or -1 end
        function S.Bar:pointerOn() return P.bar ~= nil and P.bar.on end   -- (what a window answers with another one over it: no)
    end
    local o = S.Bar:new(math.floor(S.sw / 2), math.floor(S.sh / 2), w, h)
    o:initialise()
    o:addToUIManager()
    H.later("bar", function() o:removeFromUIManager() end)
    local b = { w = w, h = h, scroll = 0, total = h * 60, mx = math.floor(w / 2), my = h - math.floor(w / 2), on = true, down = false,
        draws = {}, sets = {}, opts = { step = ZeD.T.px(24) } }
    b.take = function(v) b.scroll = v; b.sets[#b.sets + 1] = getTimestampMs() end
    P.bar, P.barO = b, o
end
function H.partLists()
    step(2, function() need(RT.worldTab("craft"), "c14-B1 set-up: the Craft tab opens") end)
    waitFor(10, 300, function() local w = RT.ww(); return w ~= nil and w._craftState ~= nil and w._craftState.scroll ~= nil end, function(ok)
        if not need(ok, "c14-B1 set-up: the Craft tab has its list") then return end
        local st = RT.ww()._craftState
        local show, all, pos = st.show, st.showAll, st.scroll.scrollPos
        ZeD.CraftingCore.setShow(st, "all")
        H.later("show", function()
            st.show, st.showAll, st.filterDirty = show, all, true
            st.scroll:setScrollPos(pos)
        end)
    end)
    waitFor(20, 900, function()
        local st = RT.ww()._craftState
        local g = st._listGeo
        return g ~= nil and st.scroll.visible and not st.filterDirty and g.totalH - g.viewH > 100 * ZeD.T.px(24)
    end, function(ok)
        local st, dr = RT.ww()._craftState, RT.ww()._drawerPanel
        local g, sc, row = st._listGeo, st.scroll, st.scroll.lineH or ZeD.T.px(24)
        if not need(ok, "c14-B1 set-up: the list of every recipe is over 100 rows longer than its view",
            g and (math.floor(g.totalH / row) .. " rows, " .. math.floor(g.viewH / row) .. " in view") or "no list") then return end
        sc:setScrollPos(0)
        dr.getMouseX = function() return ZeD.T.px(40) end
        dr.getMouseY = function() return g.viewY + math.floor(g.viewH / 2) end
        pcall(dr.onMouseWheel, dr, 1)
        dr.getMouseX, dr.getMouseY = nil, nil
        local rows = sc.scrollPos * (g.totalH - g.viewH) / row
        -- before: 5% of the list a notch, whatever its length: 19 rows of 395, so four of them were never shown
        check(math.abs(rows - 3) < 0.05, "c14-B1 a notch of the wheel moves the Craft list by three rows",
            string.format("%.2f", rows) .. " rows of " .. math.floor(g.totalH / row) .. ", " .. math.floor(g.viewH / row) .. " in view")
        H.back("show")
    end)
end
part(H.partLists)

function H.partBoxes()
    step(2, function() need(RT.worldTab("forage"), "c14-B2 set-up: the Foraging tab takes a press") end)
    waitFor(10, 300, function() local w = RT.ww(); return w ~= nil and w._activeTab == "forage" and w._forageDropdown ~= nil end, function(ok)
        if not need(ok, "c14-B2 set-up: the Foraging tab opens with its category box") then return end
        local dd = RT.ww()._forageDropdown
        local options, id, change, most, off = dd.options, dd.selectedId, dd.onChange, dd.maxVisibleItems, dd.disabled
        local picks, five = 0, {}
        for i = 1, 5 do five[i] = { id = "qa" .. i, label = "QA " .. i } end
        if dd.isOpen then dd:onOtherBodyClick() end
        dd.options, dd.selectedId, dd.maxVisibleItems, dd.disabled = five, "qa5", 2, false
        dd.onChange = function() picks = picks + 1 end
        dd:onMouseDown(5, 5)
        local open = dd.isOpen
        dd:onMouseWheel(2)
        local down = dd.scrollOffset
        dd:onMouseDown(5, 5)
        local shut, now = not dd.isOpen, dd.selectedId
        dd.options, dd.selectedId, dd.onChange, dd.maxVisibleItems, dd.disabled = options, id, change, most, off
        -- before: the press on the box itself picked the choice scrolled out of sight over the list
        check(open and down == 2 and shut and now == "qa5" and picks == 0, "c14-B2 a press on a scrolled drop-down's own box only shuts its list",
            "opened " .. tostring(open) .. ", scrolled by " .. tostring(down) .. ", shut " .. tostring(shut) .. ", the pick " .. tostring(now) .. ", " .. picks .. " picks")
        RT.worldTab("loot")
        local page = ZeD.JournalTab.keptPage(S.pn)
        RT.charTab("journal")
        ZeD.JournalTab.setPage(RT.cw(), 1)
        H.later("page", function() ZeD.JournalTab.setPage(RT.cw(), page) end)
    end)
    waitFor(15, 300, function() local w = RT.cw(); return w ~= nil and w._activeTab == "journal" and w._journalInput ~= nil and w._journalInput:isReallyVisible() end, function(ok)
        if not need(ok, "c14-B3 set-up: the Journal's write box is on view") then return end
        local base, accent, size = ZeD.currentBase, ZeD.currentAccent, ZeD.currentSize
        P.was, P.wasT = RT.cw()._journalInput._entry.borderColor.r, ZeD.T.borderS.r
        H.later("theme", function() ZeD.applyTheme(base, accent, size) end)
        ZeD.applyTheme(base == "dark" and "light" or "dark", accent, size)
    end)
    step(20, function()
        local w = RT.cw()
        local c, t = w._journalInput._entry.borderColor, ZeD.T.borderS
        -- before: the box kept the outline of the theme its window was made in
        check(P.was == P.wasT and c.r == t.r and c.g == t.g and c.b == t.b and t.r ~= P.wasT, "c14-B3 the Journal's write box takes the outline of the theme picked",
            string.format("%.2f of %.2f under the first theme, %.2f of %.2f under the other", P.was, P.wasT, c.r, t.r))
        H.back("theme")
        H.back("page")
        RT.charTab("loot")
    end)
end
part(H.partBoxes)

function H.partBars()
    step(2, function() H.barPanel(ZeD.T.sp.scrollbarW, ZeD.T.px(240)) end)
    step(6, function() P.bar.down = true end)
    Q.waitMs(1300)
    step(1, function()
        local b = P.bar
        local sb = P.barO._zedBars and P.barO._zedBars.qa
        if not need(sb ~= nil and sb._held == true and sb.downPressed == true, "c14-S1 set-up: the bar's arrow is held", #b.draws .. " drawn frames") then return end
        local from, rows, frames = sb._heldAt + 300, 0, 0
        for _, t in ipairs(b.sets) do if t > from then rows = rows + 1 end end
        for _, t in ipairs(b.draws) do if t > from then frames = frames + 1 end end
        local ms = b.draws[#b.draws] - from
        -- before: a row with every drawn frame, so the speed was the frame rate's
        check(rows >= 5 and rows <= math.floor(ms / 40) + 2, "c14-S1 a scroll arrow held down moves a row every 40 ms at most, not one a frame",
            rows .. " rows and " .. frames .. " frames in " .. math.floor(ms) .. " ms")
        b.down = false
    end)
    -- the same bar with another window over it (it is given no window of its own, as the map's side list and the console's)
    step(4, function() local b = P.bar; b.on, b.my, b.scroll = false, math.floor(b.h / 2), 0 end)
    step(4, function() P.bar.down = true end)
    step(4, function() local b = P.bar; P.under, b.down, b.on, b.scroll = b.scroll, false, true, 0 end)
    step(4, function() P.bar.down = true end)
    step(4, function()
        local b = P.bar
        -- before: the bar asked for a cover only through a window it was not given, so the covered list paged
        check(P.under == 0 and b.scroll > 0, "N9 a press on a window that covers a list's bar leaves the list; with nothing over it the list pages",
            "covered: moved by " .. P.under .. ", open: by " .. b.scroll)
        H.back("bar")
    end)
    step(2, function()
        local T, drawn = ZeD.T, {}
        local card = { drawText = function(_, text, x, y, r, g, b, a, font) drawn[#drawn + 1] = { text = text, x = x, y = y, font = font } end,
            drawRect = H.nothing, drawRectBorder = H.nothing }
        ZeD.Molecules.drawTopStatsList(card, 0, 0, T.px(160), { { label = H.wide(T.fontF1, "n", T.px(110)), value = H.wide(T.fontF2, "8", T.px(60)) } })
        local l, v = drawn[1], drawn[2]
        local ends = l and l.x + ZeD.TM:MeasureStringX(l.font, l.text) or 0
        local same = l ~= nil and v ~= nil and math.abs(v.y - l.y) < T.px(8)
        -- before: the label's column was 80 wide whatever the label, so the value was drawn over a longer one's end
        check(l ~= nil and v ~= nil and (not same or v.x >= ends), "c14-B4 a card's value is not drawn over the end of a long label",
            v and ("the label ends at " .. math.floor(ends) .. ", the value starts at " .. math.floor(v.x) .. (same and " beside it" or " on the next line")) or "nothing drawn")
        local wide, tall, w = getTextManager():MeasureStringX(UIFont.Small, nil), getTextManager():MeasureStringY(UIFont.Small, nil), ISButton:new(0, 0, 16, 16).width
        -- before: a text that is not there was measured as the word "nil", so a mod's button with no title came out about 30 wide
        check(wide == 0 and tall == 0 and w == 16, "c52-B1 a text that is not there measures nothing, a button with no title keeps its width",
            wide .. " by " .. tall .. ", a button of 16 is " .. w .. " wide")
    end)
end
part(H.partBars)

-- ===================================================================== 8. the band under the list
function H.partBand()
    local CT, IR = ZeD.ContainerControls, ZeD.InventoryRenderer
    step(2, function() RT.charTab("loot"); RT.worldTab("loot") end)   -- (the part before may have stopped on another tab)
    step(15, function()
        local c = H.cc()
        if not need(c ~= nil and c._cc ~= nil and c._cc.objs ~= nil and #c._cc.hits > 0, "c03-S2 set-up: the bag's list and its band are on view") then return end
        CT.addProvider("zqa", function() return { { label = "QA", enabled = true, run = H.nothing } } end)
        c._cc.frame = -1000   -- (the row is made again at once)
        H.later("button", function()
            for i = #CT.providers, 1, -1 do if CT.providers[i].id == "zqa" then table.remove(CT.providers, i) end end
            c._cc.frame = -1000
        end)
    end)
    -- (1.2 keeps a list at rest: the band is drawn anew up to half a second later)
    local n, id = 0, nil
    waitFor(5, 120, function()
        n, id = 0, nil
        for _, s in ipairs(H.cc()._cc.objs) do if s.label == "QA" then n, id = n + 1, s.id end end
        return n > 0
    end, function()
        -- before: it had none: drawn as the one the controller is on, and the band's stops were not made at all
        check(n == 1 and id == "zqa:1", "c03-S2 a mod's button in the band that names no id gets one", n .. " buttons, id " .. tostring(id))
        H.back("button")
    end)
    step(4, function()
        if ZeD.DrawTape == nil then
            Q.skip("c03-B2 the line Worn and held stays one press in the band's list", "this line keeps no drawing of the band, so nothing piles up")
            return
        end
        local c, p, hand = H.cc(), S.p, S.p:getPrimaryHandItem()
        if hand == nil then   -- (something is held, whatever he wears)
            p:setPrimaryHandItem(S.tool)
            H.later("hold", function() p:setPrimaryHandItem(nil) end)
        end
        H.setOpt("worn", ZeD.Settings.wornListOption, 2)
        c._scroll:setScrollPos(1)
        local x, y = ZeD.T.px(30), math.floor(c:getHeight() / 2)   -- (the pointer over the rows: there the list is drawn, the band played back)
        c.getMouseX = function() return x end
        c.getMouseY = function() return y end
        H.later("point", function() c.getMouseX, c.getMouseY = nil, nil end)
        P.most, P.frames = 0, 0
    end)
    waitFor(6, 90, function()
        if P.most == nil then return true end
        local n = 0
        for _, h in ipairs(H.cc()._cc.hits or {}) do if h.key == "wornline" then n = n + 1 end end
        P.most, P.frames = math.max(P.most, n), P.frames + 1
        return P.frames >= 45
    end, function()
        if P.most == nil then return end
        -- before: one more with every drawn frame, 15 to 20, so after a scroll a click on a row could open the Equipment tab
        check(P.most == 1, "c03-B2 the line Worn and held stays one press in the band's list", "at most " .. P.most .. " in " .. P.frames .. " frames")
        H.back("point"); H.back("worn"); H.back("hold")
        H.cc()._scroll:setScrollPos(S.scrollWas or 0)
    end)
    -- the controller's marks, as a held A sets them on two rows
    local function mark(item)
        local c = H.cc()
        c._selectedItems[item], c._lastClickedItem, c._padMarks = true, item, true
    end
    step(6, function()
        IR.padClearMarksOf(H.cc())
        H.later("marks", function() IR.padClearMarksOf(H.cc()) end)
        mark(S.tool)
    end)
    step(12, function() mark(S.tool2) end)
    step(12, function()
        local cc, z = H.cc()._cc, H.zoneOf(RT.cw(), "charCtl")
        local word, hint = nil, cc.moves and cc.moves[1] and cc.moves[1].hint
        for _, e in ipairs(z and z.elements or {}) do if e.ccKey == "xfer" then word = e.promptA end end
        if not need(hint ~= nil and string.find(hint, "2", 1, true) ~= nil, "menus-2 set-up: the button under the list names the two marks", tostring(hint)) then return end
        -- before and now: the stops are made anew only when a button moves, so the line keeps the first mark's words
        check(word ~= nil and word == hint, "menus-2 with two things marked the controller's line names two, as the button does (not mended yet: a fail is right)",
            "the line: " .. tostring(word) .. "; the button: " .. tostring(hint))
        H.back("marks")
    end)
end
part(H.partBand)

-- ===================================================================== 9. errors, Messages, balloons and hints
-- An error of a mod, as the game's own list holds one, made up: the game's two questions answer it for this one read. None
-- is raised or printed, it names no file (so none is written), and the next frame's read goes by the real count again.
function H.fakeError(name)
    local count, list = getLuaDebuggerErrorCount, getLuaDebuggerErrors
    S.fakeN = (S.fakeN or 0) + 2
    local n = (count() or 0) + S.fakeN
    local got = { string.rep("-", 30) .. "\n((MOD:" .. name .. ")) words made up by QA", "java.lang.RuntimeException: words made up by QA" }
    getLuaDebuggerErrorCount = function() return n end
    getLuaDebuggerErrors = function() return { size = function() return #got end, get = function(_, i) return got[i + 1] end } end
    pcall(ZeD.Messages.readErrors)
    getLuaDebuggerErrorCount, getLuaDebuggerErrors = count, list
end
-- how many error cards a source has in Messages, and the first one's count
function H.errCards(name)
    local s, n, count = ZeD.Messages.sources[name], 0, nil
    for _, it in ipairs(s and s.items or {}) do if it.k == "err" then n = n + 1; count = count or it.count end end
    return n, count
end
function H.messages() return ZeD.MessagesWindow.get(S.pn) end
function H.saysCopied(w)
    local word = ZeD.btnCase(ZeD.tr("UI_ZeD_Msg_Copied"))
    for _, b in ipairs(w and w._g and w._g.btns or {}) do if b.label == word then return true end end
    return false
end
function H.partMessages()
    step(2, function()
        local M = ZeD.Messages
        if not need(getLuaDebuggerErrorCount ~= nil and getLuaDebuggerErrors ~= nil, "c36-B2 set-up: the game counts its errors") then return end
        local toasts = M.toasts
        M.toasts = {}
        H.later("notes", function()
            for _, name in ipairs({ "QA X", "QA Y", "QA Z" }) do M.clear(name) end
            M.toasts = toasts
        end)
        -- one mod: an error, a question of its own that is answered, a second error
        H.fakeError("QA X")
        M.answered({ _zedSource = "QA X", kind = "question", text = "QA asks" }, { title = "Yes" })
        H.fakeError("QA X")
        -- another: notes first, then two errors
        for i = 1, 14 do M.add("QA Y", "mods", { k = "notice", text = "Note " .. i .. ", made up by QA and long enough to fill a line of its card." }) end
        H.fakeError("QA Y")
        H.fakeError("QA Y")
    end)
    Q.waitMs(2600)   -- (Messages reads the errors every two seconds, and an error of ZeD's own twice a second trips safe mode by then)
    step(1, function()
        local M = ZeD.Messages
        local n, count = H.errCards("QA X")
        local said = string.find(M.reportAll(), "QA X: 2 errors", 1, true) ~= nil
        local safe = ZeD.Safe ~= nil and ZeD.Safe.on() or false
        -- before: the answered question was taken for the error's card; ZeD threw on every frame and went to safe mode
        check(n == 1 and count == 2 and said and not safe, "c36-B2 a mod that throws, asks and throws again has both errors on its one card",
            n .. " cards, count " .. tostring(count) .. ", in the bug report " .. tostring(said) .. ", safe mode " .. tostring(safe))
        n, count = H.errCards("QA Y")
        -- before: a card for each error, and none of them in the bug report
        check(n == 1 and count == 2, "c36-B2 a mod with a note and then two errors has one error card", n .. " cards, count " .. tostring(count))
        H.later("messages", function() local w = H.messages(); if w and w:isReallyVisible() then w:close() end end)
        M.open("QA Y")   -- (what a press on that mod's balloon does)
    end)
    waitFor(6, 90, function() local w = H.messages(); return w ~= nil and w:isReallyVisible() and w._g ~= nil and #w._g.cards >= 15 end, function(ok)
        if not need(ok, "c36-S2 set-up: Messages opens on a source of fifteen cards or more") then return end
        P.built, P.frames, P.t = H.count("built", ZeD_MessagesWindow, "buildCards"), 0, getTimestampMs()
    end)
    waitFor(1, 90, function() P.frames = P.frames + 1; return P.frames >= 60 end, function()
        local ms = getTimestampMs() - P.t
        H.back("built")
        -- before: every card was made anew in every drawing of the window, twice with a scroll bar beside them
        check(P.built.n <= 2 * (math.floor(ms / 250) + 2), "c36-S2 the open Messages window keeps its cards for a quarter of a second",
            "made " .. P.built.n .. " times in " .. P.frames .. " frames, " .. math.floor(ms) .. " ms")
        local w, hit = H.messages(), nil
        for _, b in ipairs(w._g.btns) do if b.copy and not hit then hit = b end end
        P.y, P.far = w._g.cards[1].y, w._maxS or 0
        if hit then
            local clip = Clipboard
            Clipboard = { setClipboard = H.nothing }   -- (the player's clipboard is left alone)
            w:onMouseDown(hit.x + 3, hit.y + 3)
            w:onMouseUp(hit.x + 3, hit.y + 3)
            Clipboard = clip
        end
    end)
    step(3, function()
        P.said = H.saysCopied(H.messages())
        H.messages():onMouseWheel(2)
    end)
    Q.waitMs(1900)
    step(2, function()
        local w = H.messages()
        local moved, want = P.y - w._g.cards[1].y, 2 * ZeD.T.px(40)
        -- (a guard for the kept cards: they still answer)
        check(P.said and not H.saysCopied(w) and P.far > want and moved == want, "c36-S2 with the cards kept, Copied comes and goes and the wheel moves them (a guard)",
            "said Copied " .. tostring(P.said) .. ", still " .. tostring(H.saysCopied(w)) .. "; moved " .. moved .. " of " .. want .. ", room " .. P.far)
        H.back("messages")
        local Bb = ZeD.Bubbles
        P.lines, P.lays = H.count("lines", Bb, "noticeLines"), H.count("lays", Bb, "layoutNoticeBalloons")
        ZeD.Messages.toasts = {}
        ZeD.Messages.notice("QA Z", string.rep("word ", 24) .. "end.", { force = true, ms = 8000 })
    end)
    waitFor(30, 240, function() return P.lays.n >= 30 end, function(ok)
        H.back("lines"); H.back("lays")
        -- before: cleaned, wrapped and measured again on every frame it was up
        check(ok and P.lines.n <= 3, "c23-S1 a notice's words are cut into lines once, not on every frame", P.lines.n .. " times in " .. P.lays.n .. " drawn frames")
        H.back("notes")
        -- a line said just before a pause of 45 seconds: when it is read again is told to the two calls the balloon makes
        local pn = S.pn
        local Bb, was = ZeD.Bubbles, ZeD.Bubbles._sp[pn]
        local said = Bb.say(pn, "ZeD QA said this before a long pause")
        local drawn = Bb.current(pn, S.p, said.ms + 45000) ~= nil
        local again = Bb.say(pn, "ZeD QA said this before a long pause")
        Bb.watch(pn, S.p, again.ms + 45000)
        Bb._sp[pn] = was
        -- before: the 45 seconds were taken for half of the line's time, so it stood for as long again
        check(not drawn and again.half ~= nil and 2 * again.half <= Bb.MAX_MS, "c23-B2 a balloon read late, after a pause, is gone, and never stands past 20 seconds",
            "45 s on: drawn " .. tostring(drawn) .. ", its half " .. tostring(again.half) .. " ms")
    end)
end
part(H.partMessages)

-- a help balloon of several lines, up for a while: an own small panel draws it, as a window's layer draws its own
function H.partHelp()
    step(2, function()
        local cls = ISPanel:derive("QAfxMenusHelp")
        local b = { n = 0, up = 0, asks = 0, again = 0, on = false, hold = false,
            words = { title = "QA help", lines = { "The first line of a help balloon.", "Its second line.", "And its third." } } }
        function cls:prerender() end
        function cls:render()
            b.n = b.n + 1
            if b.hold then
                -- the pointer is on the balloon and its owner asks for it again, two ms after it was drawn last: the clock says so
                local clock, last = getTimestampMs, ZeD.Balloon._slot.t
                b.asks = b.asks + 1
                getTimestampMs = function() return last + 2 end
                pcall(ZeD.Balloon.redrawHeld, b, self)
                getTimestampMs = clock
                -- (drawn just now by the true clock, so no other balloon takes its place)
                if ZeD.Balloon._slot.t > last then ZeD.Balloon._slot.t = clock() end
            end
            if not b.on then return end
            local at = { x = self:getAbsoluteX(), y = self:getAbsoluteY(), w = self:getWidth(), h = self:getHeight() }
            if ZeD.Balloon.draw(self, b.words, at, "above", { key = "zqa help", prio = 2, owner = b }) then b.up = b.up + 1 end
        end
        local o = cls:new(math.floor(S.sw / 2), math.floor(S.sh / 2), 20, 20)
        o:initialise()
        o:addToUIManager()
        H.later("help", function() o:removeFromUIManager() end)
        P.b, P.o = b, o
    end)
    -- the count goes up each time the kept measures of the whole interface start over: thirty frames without it, thirty with it
    step(6, function() P.b.n, P.e0 = 0, ZeD.Text.measureEpoch() end)
    waitFor(1, 120, function() return P.b.n >= 30 end, function()
        P.e1 = ZeD.Text.measureEpoch()
        P.b.n, P.b.on = 0, true
    end)
    waitFor(1, 120, function() return P.b.n >= 30 end, function()
        local e2, b = ZeD.Text.measureEpoch(), P.b
        if not need(P.e0 ~= nil and P.e1 ~= nil and e2 ~= nil and b.up >= 25, "help balloon (no id) set-up: the balloon is on the screen, the text measures are kept",
            "drawn " .. b.up .. " times in " .. b.n .. " frames, counts " .. tostring(P.e0) .. ", " .. tostring(P.e1) .. ", " .. tostring(e2)) then return end
        local without, with = P.e1 - P.e0, e2 - P.e1
        -- before: twice with every frame, so each word of the open windows was measured by the game again and again
        check(with <= without + 1, "help balloon (no id) one of several lines leaves the interface's kept text measures alone",
            "started over " .. with .. " times in " .. b.n .. " frames with it, " .. without .. " without")
        local Bal, box, was = ZeD.Balloon, ZeD.Balloon._slot.box, ZeD.Balloon.draw
        H.ptr(box.x + box.w / 2, box.y + box.h / 2)
        Bal.draw = function(on, ...)
            if on == P.o then b.again = b.again + 1 end
            return was(on, ...)
        end
        H.later("helpDraw", function() Bal.draw = was end)
        b.on, b.hold = false, true
    end)
    waitFor(1, 60, function() return P.b.asks >= 6 end, function()
        local b = P.b
        b.hold = false
        H.back("helpDraw"); H.back("ptr"); H.back("help")
        -- before: less than 4 ms after the last drawing it was taken for drawn on this frame already, and was missing from it
        check(b.asks >= 6 and b.again >= b.asks - 1, "c03-B6 a balloon the pointer is on is drawn on every frame, also when they are shorter than 4 ms",
            "drawn on " .. b.again .. " of " .. b.asks .. " frames")
    end)
end
part(H.partHelp)

function H.partSmall()
    -- a draw handler another mod adds in the middle of a game, as Better Building Plus does when a placement begins
    step(2, function()
        local E, order = ZeD.ErrorBox, { s = "" }
        if not need(E._note ~= nil, "c28-S6 set-up: ZeD's error notice is up") then return end
        local was = E.postDraw
        local function late()
            order.s = order.s .. "m"
            getTextManager():DrawString(UIFont.Large, 300, 300, "ZeD QA: the words of a late handler", 1, 1, 1, 1)
        end
        E.postDraw = function() order.s = order.s .. "z"; return was() end
        Events.OnPostUIDraw.Add(late)
        H.later("late", function() Events.OnPostUIDraw.Remove(late); E.postDraw = was end)
        P.order = order
    end)
    Q.waitMs(500)
    step(10, function() P.order.s = "" end)
    step(1, function()
        -- before: the clip that hides the game's error box came first, for good: what the late handler draws was cut away
        check(P.order.s == "mz", "c28-S6 a draw handler added in the middle of a game draws before the clip on the error box, not after it",
            "in one frame: " .. P.order.s .. " (m the handler, z the clip)")
        getCore():TakeFullScreenshot("zqa_fx_menus_3_late_handler")
    end)
    step(6, function()
        H.back("late")
        local HS, C = ZeD.HintStrip, ZeD.Compat
        H.setOpt("hints", ZeD.Settings.hintStripOption, 2)
        local uses, writer, writes = HS.uses, C.fileWriter, 0
        HS.uses = {}
        C.fileWriter = function(name, ...)
            if name == "ZeD_hints.txt" then writes = writes + 1; return nil end   -- (counted, nothing is written)
            return writer(name, ...)
        end
        for _ = 1, 10 do pcall(ISButtonPrompt.onAPress, { aPrompt = "ZeD QA hint" }) end
        local kept = HS.uses["ZeD QA hint"]
        C.fileWriter, HS.uses = writer, uses
        H.back("hints")
        -- before: counted, and the whole file written again, at every press for as long as First hours was on
        check(kept == 3 and writes == 3, "c29-S1 ten presses on one hint are counted, and its file written, three times",
            "counted " .. tostring(kept) .. ", written " .. writes)
    end)
    step(2, function()
        -- the game's corner prompts, asked to draw with the pad on a window: how often is that window asked for?
        local HS = ZeD.HintStrip
        local function asks(own)
            local n = 0
            local win = { overrideBPrompt = own, isValidPrompt = function() return false end }
            local replacing, focus, plugged = HS.replacing, getFocusForPlayer, isJoypadConnected
            HS.replacing = function() return true end   -- (the strip is on, the player on a controller)
            getFocusForPlayer = function() n = n + 1; return win end
            isJoypadConnected = function() return false end   -- (the game's own part stops there: nothing is drawn)
            pcall(ISButtonPrompt.prerender, { player = S.pn })
            HS.replacing, getFocusForPlayer, isJoypadConnected = replacing, focus, plugged
            return n
        end
        local own, other = asks(true), asks(nil)
        -- before: ZeD left at once whatever window had the pad, so the game's radio window showed no prompts of its own
        check(own >= 2 and other == 1, "c29-B2 a window of the game's with its own corner prompts keeps them, any other leaves them to ZeD's strip",
            "asked " .. own .. " times with its own, " .. other .. " without")
    end)
    step(2, function()
        local SD, w, ran = ZeD.StripDecorators, RT.cw(), { n = 0 }
        local was = w._stripDecorated
        w._stripDecorated = nil
        SD.add("char", "zqa", function() ran.n = ran.n + 1 end)
        H.later("mark", function()
            for i = #SD.char, 1, -1 do if SD.char[i].id == "zqa" then table.remove(SD.char, i) end end
            w._stripDecorated = was
        end)
        P.ran = ran
    end)
    waitFor(2, 180, function() return P.ran.n > 0 end, function(ok)
        -- before: each container the strip ever showed was kept in a table on the window, for good
        check(ok and RT.cw()._stripDecorated == nil, "c20-S1 a mod's mark on the strip's buttons leaves no table of containers on the window",
            "ran " .. P.ran.n .. " times, " .. type(RT.cw()._stripDecorated))
        H.back("mark")
    end)
    step(2, function()
        local MF = ZeD.MoodleFrameworks
        if MF == nil then
            Q.skip("c37-B1 the mod Moodles in Lua is seen", "this line has no part for the mods that draw the moodles")
            return
        end
        if not need(ISMoodlesInLua == nil and ISMoodlesInLuaHandle == nil, "c37-B1 set-up: the mod Moodles in Lua is not on") then return end
        -- its class and its handle as the mod makes them, for this step alone; then one that another mod quiets with an empty render
        local cls = { render = H.nothing, getBorderTexturePath = H.nothing, getIconTexturePath = H.nothing, getTexture = H.nothing,
            isVisible = function() return true end }
        cls.__index = cls
        ISMoodlesInLua, ISMoodlesInLuaHandle = cls, setmetatable({ active = true }, cls)
        local on = MF.lookOn(S.pn)
        ISMoodlesInLuaHandle = setmetatable({ active = true, render = function() end }, cls)
        local quiet = MF.lookOn(S.pn)
        ISMoodlesInLua, ISMoodlesInLuaHandle = nil, nil
        -- before: it was never seen, so its column and ZeD's moodles both drew
        check(on == true and quiet == false, "c37-B1 the mod Moodles in Lua is seen, one quieted by another mod is not", "seen " .. tostring(on) .. ", quieted " .. tostring(quiet))
    end)
end
part(H.partSmall)

-- ===================================================================== the put-back
Q.mark()
Q.step(2, function()
    H.closeMenu()
    H.backAll()
    H.unlock()
    if H.cc() then ZeD.InventoryRenderer.padClearMarksOf(H.cc()) end
    ISTimedActionQueue.clear(S.p)
    if S.p:getPrimaryHandItem() ~= S.ph then S.p:setPrimaryHandItem(S.ph) end
    if S.p:getSecondaryHandItem() ~= S.sh2 then S.p:setSecondaryHandItem(S.sh2) end
end)
Q.step(10, function()
    H.pause(false)
    if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_menus") end
end)
Q.step(10, function()
    -- (after the places: they go by way of the default, a list on the own inventory)
    local views = S.p:getModData().ZeD_GridViews
    if S.viewSet and views then views.player = S.viewWas end
    if S.bagWas then ZeD_CharacterWindow.showBagAlone(S.pn, S.bagWas) end
    if H.cc() and H.cc()._scroll and S.scrollWas then H.cc()._scroll:setScrollPos(S.scrollWas) end
    if S.charTab then RT.charTab(S.charTab) end
    if S.worldTab then RT.worldTab(S.worldTab) end
end)
Q.step(10, function() if S.pairWas == false then RT.pairShut() end end)
Q.start()
