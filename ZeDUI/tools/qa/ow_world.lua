-- ZeDUI/tools/qa/ow_world.lua  (Dec 23 2026, QA; tag ow_world): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua
-- (ow_world.txt), with key_post.ps1 beside the game. Rows 109 and 113 of the punch list: looks nobody had.
-- One list for two runs. On a screen less than 900 high (-Mode windowed -Width 1366 -Height 768) only the first part runs; on a
-- larger one all the others:
--   guide     the Survival Guide's number pages in the Full look, Small and Large text: Skill Books, Eating and Drinking, Sow
--             Seeds, Treat Water, Zombie Attacks. No word leaves its column or its page (row 109; B3 of punch 353). Then every
--             other page of numbers in the book, for its foot alone
--   portrait  the Identity tab's portrait beside an item's card (row 113)
--   make-up   Apply pressed on a lipstick that has just left the bag (row 113)
--   map       the map unfolded by a real click: over both ZeD windows, and the real wheel zooms it where it covers one; a paper
--             map from the bag the same way (row 113)
--   odometer  miles, then kilometers: a dash with digits, one with wheels, and the Lite look's dash (row 113)
--   TV        the guide's TV page, then a TV in a room, listened to at the hours that page gives (row 109). This part is last: it
--             changes the clock and the place. QA's save has no show on the air (its radio record says none): so the page is read
--             once as it is found, where it has to say that no show comes (B4 of punch 353). Then each TV channel is started
--             today, as the game does for a new save. The character keeps the little he learns from it.
-- It puts back: the look, the text size, the units, the clock, the power, the channels, the cars, the TV, the things given, the
-- windows and his place on the drag strip.
if not RT then error("ow_world: rt_kit.lua first") end
local Q = RT.make("ow_world")
Q.maxMs = 420000
local S = { p = RT.p, pn = RT.pn, undo = {} }
local P, H = { ok = true }, {}
local ST = ZeD.Settings

-- ===================================================================== parts, steps, what to put back (ow_animals.lua's)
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
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end
local function part(small, fn)
    Q.step(2, function() H.backAll(); P = { ok = not S.dead and S.small == small } end)
    fn()
end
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
local function r1(v) return string.format("%.1f", v or 0) end
function H.stand(x, y)
    S.p:setX(x); S.p:setY(y); S.p:setZ(0)
    S.p:setLastX(x); S.p:setLastY(y); S.p:setLastZ(0)
end
function H.shot(name) getCore():TakeFullScreenshot("zqa_ow_" .. name .. ".png") end
function H.queued(kind)
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    for _, a in ipairs(q and q.queue or {}) do if a.Type == kind then return true end end
    return false
end
function H.look(i)
    if S.look == nil then
        S.look = ST.lookStyleOption:getValue()
        H.later("look", function() ST.lookStyleOption:setValue(S.look); S.look = nil end)
    end
    ST.lookStyleOption:setValue(i)
end
function H.textOption() return PZAPI.ModOptions:getOptions("ZeD_UI").dict["textSize"] end
function H.setText(i)
    local o = H.textOption()
    o:setValue(i)
    if o.onChange then o.onChange(o, i) end
    if o.onChangeApply then o.onChangeApply(o, i) end
end

-- ---- the guide, the printed book
function H.book() return ZeD.GuideBook.books[S.pn] end
function H.pages(key)
    local out = {}
    for i, pg in ipairs(H.book() and H.book().pages or {}) do
        if pg.kind == "rules" and pg.topic.titleKey == key then out[#out + 1] = { i = i, pg = pg } end
    end
    return out
end
-- the page on show with its numbers uncovered (the bar over a spoiler pressed away); true once it is drawn
function H.turnTo(e)
    ZeD.Guide.spoil[ZeD.Guide.spoilKey(e.pg.topic, e.pg.ri or 1)] = true
    H.book().spread = math.floor((e.i + 1) / 2)
    local k = e.pg._drawn
    return k ~= nil and not k.hid and #k.ops > 0
end
-- the words of a page as it was drawn: those past its margins or its foot, and those that run into the next on their line.
-- Second, the smallest room between two words of a line, counting a space as the book does (a quarter of the letter's height)
function H.judge(pg)
    local k, TM = pg._drawn, ZeD.Text.realTM()
    local u, bad, tight, lines = k.u, {}, 9999, {}
    local x0, x1, foot = k.x + 40 * k.u, k.x + k.w - 40 * k.u, k.y + (690 - 26) * k.u
    for _, o in ipairs(k.ops) do
        if o[1] == "t" and o[3] and o[3] ~= "" then
            local f, s, z = o[2], tostring(o[3]), o[6] / o[2].size
            local _, gaps = s:gsub(" ", " ")
            local w = TM:MeasureStringX(f.font, s) * z
            local loose = gaps * math.max(0, f.size * 0.25 - (TM:MeasureStringX(f.font, "a a") - TM:MeasureStringX(f.font, "aa"))) * z
            if o[4] < x0 - 2 * u or o[4] + w > x1 + 2 * u then bad[#bad + 1] = s .. " past the margin by " .. r1(math.max(x0 - o[4], o[4] + w - x1)) end
            if o[5] > foot + 2 * u then bad[#bad + 1] = s .. " below the foot by " .. r1(o[5] - foot) end
            local key = tostring(math.floor(o[5] * 2 + 0.5))
            lines[key] = lines[key] or {}
            table.insert(lines[key], { x = o[4], r = o[4] + w, rs = o[4] + w + loose, s = s })
        end
    end
    for _, l in pairs(lines) do
        table.sort(l, function(a, b) return a.x < b.x end)
        for i = 2, #l do
            if l[i - 1].r > l[i].x + u then bad[#bad + 1] = l[i - 1].s .. " runs into " .. l[i].s .. " by " .. r1(l[i - 1].r - l[i].x) end
            tight = math.min(tight, l[i].x - l[i - 1].rs)
        end
    end
    return bad, tight
end

-- ---- the Character window's list
function H.cc() return RT.cw()._mainContent end
function H.zoneOf(el, id) for _, z in ipairs(el._hitZones or {}) do if z.id == id then return z end end return nil end
function H.rowOf(item)
    for rep, s in pairs(H.cc()._stacks or {}) do for _, it in ipairs(s.items or {}) do if it == item then return rep end end end
    return item
end
function H.rowSpot(item)
    local c = H.cc()
    local id = H.rowOf(item)
    local z = H.zoneOf(c, id)
    if not z then return nil end
    for _, f in ipairs({ 0.5, 0.3, 0.7, 0.15, 0.85 }) do
        local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h * f)
        local at = c:hitZoneAt(x, y)
        if at and at.id == id then return x, y end
    end
    return nil
end
-- the list moved until the thing's row shows (asked once a redraw)
function H.seek(item)
    if H.rowSpot(item) then return true end
    local c, t = H.cc(), getTimestampMs()
    if c._scroll and t - (P.seekAt or 0) > 60 then
        P.seekAt, P.seekPos = t, (P.seekPos or -0.1) + 0.1
        if P.seekPos > 1.001 then P.seekPos = 0 end
        c._scroll:setScrollPos(math.min(1, P.seekPos))
    end
    return false
end

-- ---- which of two windows lies on top (the game draws its list from the first to the last)
function H.rank(win)
    local ui = UIManager.getUI()
    for i = 0, ui:size() - 1 do if ui:get(i) == win.javaObject then return i + (win.javaObject:isAlwaysOnTop() and 10000 or 0) end end
    return -1
end
function H.over(pop) return H.rank(pop) > H.rank(RT.cw()) and H.rank(pop) > H.rank(RT.ww()) end
function H.ranks(pop) return "places in the game's list: the map " .. H.rank(pop) .. ", Character " .. H.rank(RT.cw()) .. ", World " .. H.rank(RT.ww()) end
function H.mouse(words) S.moused = true; print("ZEDQA MOUSE " .. words) end

-- ===================================================================== set-up
Q.step(1, function()
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    ZEDQA_SPEED(1)
end)
Q.step(45, function()
    local gone = {}
    if not (RT.ww() and RT.ww()._drawerPanel and RT.cw() and RT.cw()._drawerPanel) then gone[#gone + 1] = "ZeD's windows" end
    for _, k in ipairs({ "GuideBook", "Finds", "HairBeard", "MakeUp", "MapsTab", "Dashboard", "Px", "DashPx" }) do if not ZeD[k] then gone[#gone + 1] = "ZeD." .. k end end
    if ZeD.Safe and ZeD.Safe.on() then gone[#gone + 1] = "safe mode is on" end
    S.dead = #gone > 0
    S.sw, S.sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    S.small = S.sh < 900
    Q.check(not S.dead, "set-up: he stands on the drag strip with both windows up", S.dead and table.concat(gone, ", ") or (S.sw .. "x" .. S.sh .. (S.small and (": the guide's pages, ZeD's interface size on choice " .. tostring(PZAPI.ModOptions:getOptions("ZeD_UI").dict["uiScale"]:getValue()) .. " (1 is Auto)") or ": all but the guide's pages")))
    if S.dead then return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    ZEDQA_LAYOUT_DEFAULT("ow_world")
    S.units, S.text0, S.look0 = getCore():getOptionMeasurementFormat(), H.textOption():getValue(), ST.lookStyleOption:getValue()
end)

-- ===================================================================== the guide's number pages on a small screen
for size, sizeName in ipairs({ "Small", "Large" }) do
    part(true, function()
        step(2, function()
            H.look(1)
            H.later("text size", function() H.setText(S.text0) end)
            H.setText(size)
        end)
        step(60, function()
            H.later("book", function() ZeD.GuideBook.close(S.pn) end)
            for _, ft in ipairs({ "Base.Apple", "Base.Steak", "Base.Crisps", "Base.Cheese" }) do RT.give(ft) end   -- (the food page is of what he carries)
            ZeD.Guide.open(S.pn, "SurvivalGuide_skill_books_title")
        end)
        waitFor(10, 1200, function() return #H.pages("SurvivalGuide_skill_books_title") > 0 end, function(ok)
            need(ok and ZeD.GuideBook.isOpen(S.pn), "guide, " .. sizeName .. " text: the printed book opens", "Full look " .. tostring(not ST.guideSimple()) .. ", book open " .. tostring(ZeD.GuideBook.isOpen(S.pn)))
        end)
        for _, t in ipairs({ { "skill_books", "Skill Books" }, { "eating_drinking", "Eating and Drinking" }, { "sow_seeds", "Sow Seeds" }, { "treat_water", "Treat Water" }, { "zombie_attacks", "Zombie Attacks" } }) do
            local key = "SurvivalGuide_" .. t[1] .. "_title"
            step(2, function() P.k, P.bad, P.tight, P.first = 1, {}, 9999, nil end)
            -- (each of the topic's pages in turn, judged once it is drawn)
            waitFor(5, 1200, function()
                P.list = H.pages(key)
                local e = P.list[P.k]
                if not e then return true end
                if not H.turnTo(e) then return false end
                local bad, tight = H.judge(e.pg)
                for _, b in ipairs(bad) do P.bad[#P.bad + 1] = b end
                if #bad > 0 and not P.first then P.first = e end   -- (the picture is of the first page with a fault, else of the topic's first)
                P.tight = math.min(P.tight, tight)
                P.k = P.k + 1
                return false
            end, function()
                Q.check(#P.list > 0 and P.k > #P.list and #P.bad == 0, "guide, " .. sizeName .. " text: the numbers of " .. t[2] .. " fit their columns and the page (see zqa_ow_guide_" .. t[1] .. "_" .. size .. ".png: no head or cell cut or run together)",
                    #P.bad == 0 and ((P.k - 1) .. " of " .. #P.list .. " pages drawn, the smallest room between two cells " .. r1(P.tight) .. " px") or table.concat(P.bad, "; "))
                if P.list[1] then H.turnTo(P.first or P.list[1]) end
            end)
            step(30, function() H.shot("guide_" .. t[1] .. "_" .. size) end)
            step(20, function() end)
        end
        -- (B3: every table is cut to the page's foot now, so the book's other pages of numbers are read too, for the foot alone)
        step(2, function()
            P.k, P.bad, P.list = 1, {}, {}
            local seen = {}
            for _, k in ipairs({ "skill_books", "eating_drinking", "sow_seeds", "treat_water", "zombie_attacks" }) do seen["SurvivalGuide_" .. k .. "_title"] = true end
            for i, pg in ipairs(H.book().pages) do
                if pg.kind == "rules" and not seen[pg.topic.titleKey] then P.list[#P.list + 1] = { i = i, pg = pg } end
            end
        end)
        waitFor(5, 3000, function()
            local e = P.list[P.k]
            if not e then return true end
            if not H.turnTo(e) then return false end
            for _, b in ipairs((H.judge(e.pg))) do
                if string.find(b, " below the foot by ", 1, true) then P.bad[#P.bad + 1] = tostring(e.pg.topic.title) .. ": " .. b end
            end
            P.k = P.k + 1
            return false
        end, function()
            Q.check(#P.list > 0 and P.k > #P.list and #P.bad == 0, "B3 guide, " .. sizeName .. " text: the book's other pages of numbers end above their foot",
                #P.bad == 0 and ((P.k - 1) .. " of " .. #P.list .. " pages drawn") or table.concat(P.bad, "; "))
        end)
    end)
end

-- ===================================================================== the portrait beside an item's card
part(false, function()
    step(2, function()
        P.item = RT.give("Base.Hammer")
        RT.charTab("identity")
        H.later("card", function() local w = RT.cw(); if w._drawerItem then w._itemCard.onBackClick() end end)
    end)
    waitFor(30, 900, function()
        local w = RT.cw()
        return w._activeTab == "identity" and w._identityPhotoRect ~= nil and w._identityModel:isVisible() and w._identityModel.javaObject:isVisible()
    end, function(ok)
        local w = RT.cw()
        if not need(ok, "portrait set-up: the Identity tab shows his portrait", "tab " .. tostring(w._activeTab) .. ", portrait shown " .. tostring(w._identityModel:isVisible())) then return end
    end)
    waitFor(20, 900, function() return H.seek(P.item) end, function(ok)
        if not need(ok, "portrait set-up: the hammer's row shows in his list", "no row") then return end
        local m, c = RT.cw()._identityModel, H.cc()
        P.x, P.y, P.w, P.h = m:getX(), m:getY(), m:getWidth(), m:getHeight()
        P.row = H.rowOf(P.item)
        local x, y = H.rowSpot(P.item)
        c._zedLastClick = nil   -- (one click, never the second of a double click: that would take it in hand)
        c:onMouseDown(x, y)
        c:onMouseUp(x, y)
    end)
    waitFor(10, 400, function() local w = RT.cw(); return w._drawerItem == P.row and w._itemCard:isVisible() end, function(ok)
        need(ok and RT.cw()._activeTab == "identity" and RT.cw()._drawerMode == "tab", "portrait: a click on the hammer opens its card over the Identity tab", "drawer " .. tostring(RT.cw()._drawerMode) .. ", tab " .. tostring(RT.cw()._activeTab))
    end)
    step(40, function()
        local w = RT.cw()
        local m, left = w._identityModel, w._itemDrawerPanel:getX()
        local shown = m:isVisible() and m.javaObject:isVisible()
        local same = m:getX() == P.x and m:getY() == P.y and m:getWidth() == P.w and m:getHeight() == P.h
        Q.check(shown and same and P.x + P.w <= left, "portrait: it stays where it was, beside the card (see zqa_ow_portrait_card.png: his face in the photo, the card to its right)",
            "shown " .. tostring(shown) .. ", moved " .. tostring(not same) .. ", its right edge " .. (P.x + P.w) .. ", the card from " .. left .. ((P.x + P.w > left) and " (the card covers the photo in this layout, and the portrait is meant to step aside)" or ""))
        H.shot("portrait_card")
    end)
    step(40, function() H.back("card") end)
end)

-- ===================================================================== make-up refused once its item is dropped
part(false, function()
    local MU, HB = ZeD.MakeUp, ZeD.HairBeard
    local function st() return HB.state(RT.cw()) end
    local function press(z)
        local d = RT.cw()._drawerPanel
        local x, y = math.floor(z.x + z.w / 2), math.floor(z.y + z.h / 2)
        d:onMouseDown(x, y)
        if d.onMouseUp then d:onMouseUp(x, y) end
    end
    local function row(pre)
        for _, z in ipairs(st().zones or {}) do
            local r = z.item and z.item.kind == "row" and z.item.row
            if r and string.find(tostring(r.key), pre, 1, true) == 1 then return z, r end
        end
        return nil
    end
    -- a row picked, then the button under the figures pressed
    local function pick(pre, words)
        waitFor(20, 900, function()
            local z, r = row(pre)
            -- (a row out of sight has no place of its own to press: the wheel, a notch every few frames, to the end and from the top again)
            P.turn = (P.turn or 0) + 1
            if z == nil and P.turn % 8 == 0 then RT.cw()._drawerPanel:onMouseWheel(P.turn % 640 < 320 and 1 or -1) end
            return z ~= nil and r.ok and not st().busy
        end, function(ok)
            local z, r = row(pre)
            if not need(ok, "make-up set-up: the row to " .. words .. " is offered", z and tostring(r.reason) or ("no row, part " .. tostring(st().part))) then return end
            P.key, P.style = r.key, r.style
            if st().sel ~= r.key then press(z) end
        end)
        waitFor(3, 900, function()
            -- (the button stands at the head of the section: out of sight it has no place to press, so the wheel up to it)
            P.turn = (P.turn or 0) + 1
            if st().sel == P.key and st().btn == nil and P.turn % 8 == 0 then RT.cw()._drawerPanel:onMouseWheel(-1) end
            return st().sel == P.key and st().btn ~= nil and st().btn.on
        end, function(ok)
            need(ok, "make-up set-up: with the row picked its button can be pressed", "picked " .. tostring(st().sel) .. ", button " .. tostring(st().btn ~= nil))
        end)
    end
    step(2, function()
        if not need(#MU.worn(S.p) == 0, "make-up set-up: he wears none", #MU.worn(S.p) .. " worn") then return end
        P.lip = RT.give("Base.Lipstick")
        RT.give("Base.Mirror")
        H.later("make-up", function()
            ISTimedActionQueue.clear(S.p)
            for _, w in ipairs(MU.worn(S.p)) do S.p:removeWornItem(w.item); S.p:getInventory():Remove(w.item) end
            triggerEvent("OnClothingUpdated", S.p)
        end)
        P.uses = P.lip:getCurrentUses()
        ISInventoryPaneContextMenu.onMakeUp(P.lip, S.p)   -- (the lipstick's own Make Up option)
    end)
    -- first with the lipstick in the bag, so that a refusal later means something
    pick("m:a:", "put it on")
    step(2, function() press(st().btn) end)
    waitFor(5, 600, function() return #MU.worn(S.p) == 1 and not st().busy end, function(ok)
        if not need(ok, "make-up: with the lipstick in the bag Apply puts it on", #MU.worn(S.p) .. " worn") then return end
        Q.check(P.lip:getCurrentUses() < P.uses, "make-up: with the lipstick in the bag Apply puts it on", "worn " .. tostring(P.style) .. ", uses " .. P.uses .. " then " .. P.lip:getCurrentUses())
    end)
    pick("m:r:", "take it off")
    step(2, function() press(st().btn) end)
    waitFor(5, 600, function() return #MU.worn(S.p) == 0 end, function(ok) need(ok, "make-up set-up: Remove takes it off", #MU.worn(S.p) .. " worn") end)
    pick("m:a:", "put it on again")
    step(2, function()
        P.uses = P.lip:getCurrentUses()
        ISInventoryPaneContextMenu.onDropItems({ P.lip }, S.pn)   -- (the menu's Drop)
    end)
    -- the press comes in the redraw in which it is first gone, before the section has read the bag again
    waitFor(1, 900, function() return not MU.held(S.p, P.lip) end, function(ok)
        if not need(ok, "make-up set-up: the lipstick is dropped", "still in the bag") then return end
        local b = st().btn
        P.pressed = b ~= nil and b.on and st().sel == P.key
        if not need(P.pressed, "make-up set-up: the button is still there as the lipstick leaves the bag", "picked " .. tostring(st().sel) .. ", button " .. tostring(b ~= nil)) then return end
        press(b)
        P.queued = H.queued("ISApplyMakeUp")
        P.t = getTimestampMs()
    end)
    waitFor(5, 600, function() return getTimestampMs() - P.t > 1500 end, function()
        Q.check(not P.queued and #MU.worn(S.p) == 0 and P.lip:getCurrentUses() == P.uses, "make-up: Apply pressed just after the lipstick was dropped puts nothing on and uses nothing up",
            "the game's action queued " .. tostring(P.queued) .. ", " .. #MU.worn(S.p) .. " worn, uses " .. P.uses .. " then " .. P.lip:getCurrentUses())
        Q.check(st().part ~= "makeup" and row("m:") == nil and st().done == nil, "make-up: a moment later the section offers none and says nothing was done (see zqa_ow_makeup_dropped.png)",
            "part " .. tostring(st().part) .. ", says " .. tostring(st().done))
        H.shot("makeup_dropped")
    end)
    step(40, function() end)
end)

-- ===================================================================== the unfolded map over the windows
part(false, function()
    local MT = ZeD.MapsTab
    local function map() local m = RT.ww()._worldMapPanel; return m ~= nil and m.mapAPI ~= nil and m or nil end
    -- a spot of the unfolded map that lies over one of the two windows
    local function overWindow()
        local m = map()
        local x, y = m:getAbsoluteX(), m:getAbsoluteY()
        for _, w in ipairs({ RT.ww(), RT.cw() }) do
            local x0, x1 = math.max(x, w:getX()), math.min(x + m:getWidth(), w:getX() + w:getWidth())
            local y0, y1 = math.max(y, w:getY()), math.min(y + m:getHeight(), w:getY() + w:getHeight())
            if x1 - x0 > 30 and y1 - y0 > 60 then return math.floor((x0 + x1) / 2), math.floor(y0 + (y1 - y0) * 0.6), w end
        end
        return nil
    end
    step(2, function()
        H.later("map", function()
            if RT.ww()._mapPopout then MT.closePopout(RT.ww(), true) end
            RT.worldTab("loot")
            if S.moused then print("ZEDQA MOUSE FREE"); S.moused = nil end
        end)
        RT.worldTab("maps")
    end)
    waitFor(40, 1200, function() return RT.ww()._mapPopoutZone ~= nil and map() ~= nil and map():isReallyVisible() end, function(ok)
        local w = RT.ww()
        if not need(ok, "map set-up: the Maps tab shows the map and its Unfold button", "tab " .. tostring(w._activeTab) .. ", too dark or not allowed " .. tostring(w._mapBlocked)) then return end
        local z, d = w._mapPopoutZone, w._drawerPanel
        P.at = math.floor(d:getAbsoluteX() + z.x + z.w / 2) .. " " .. math.floor(d:getAbsoluteY() + z.y + z.h / 2)
        H.mouse("MOVE " .. P.at)
    end)
    step(30, function() H.mouse("DOWN L " .. P.at) end)
    step(6, function() H.mouse("UP L " .. P.at) end)
    waitFor(5, 600, function() return RT.ww()._mapPopout ~= nil end, function(ok)
        need(ok, "map: a real click on Unfold opens the big map", "nothing opened: is key_post.ps1 running?")
    end)
    waitFor(40, 600, function() return map() ~= nil and map():isReallyVisible() end, function(ok)
        local pop = RT.ww()._mapPopout
        if not need(ok and pop ~= nil, "map: the unfolded map is drawn", "map there " .. tostring(map() ~= nil)) then return end
        Q.check(H.over(pop), "map: unfolded, it lies over both ZeD windows (see zqa_ow_map_unfolded.png: no window's edge over the map)", H.ranks(pop))
        local x, y, w = overWindow()
        P.x, P.y, P.zoom = x, y, map().mapAPI:getZoomF()
        if not need(x ~= nil, "map set-up: the unfolded map covers part of a window", "no part of one") then return end
        P.on = (w == RT.ww()) and "World" or "Character"
        H.mouse("MOVE " .. x .. " " .. y)
    end)
    step(40, function() H.shot("map_unfolded") end)
    step(40, function() H.mouse("WHEEL 1 " .. P.x .. " " .. P.y); P.t = getTimestampMs() end)
    waitFor(5, 600, function()
        if not P.again and getTimestampMs() - P.t > 2500 then P.again = true; H.mouse("WHEEL -1 " .. P.x .. " " .. P.y) end   -- (it was as near as it goes)
        return math.abs(map().mapAPI:getZoomF() - P.zoom) > 0.01
    end, function(ok)
        Q.check(ok, "map: the real wheel over the " .. tostring(P.on) .. " window's place zooms the map that covers it", "zoom " .. string.format("%.2f then %.2f", P.zoom, map().mapAPI:getZoomF()))
        MT.closePopout(RT.ww(), true)
        P.paper = RT.give("Base.MuldraughMap")
        ISInventoryPaneContextMenu.onCheckMap(P.paper, S.pn)   -- (what Read Map and a double click both call)
    end)
    waitFor(20, 1500, function()
        local w = RT.ww()
        return w._mapPopout ~= nil and w._mapPaperItem == P.paper and map() ~= nil and map()._paperViewSet == true
    end, function(ok)
        need(ok, "map: a paper map read from the bag opens unfolded", "opened " .. tostring(RT.ww()._mapPopout ~= nil))
    end)
    step(40, function()
        local pop = RT.ww()._mapPopout
        Q.check(H.over(pop), "map: the paper map lies over both ZeD windows (see zqa_ow_map_paper.png)", H.ranks(pop))
        H.shot("map_paper")
    end)
    step(40, function() end)
end)

-- ===================================================================== the odometer in kilometers
local KM = 1.609344
function H.dash() return ZeD.Dashboard.getInstance(S.pn) end
function H.partOf(src)
    local d = H.dash() and ZeD.DashPx.designs[H.dash()._designId]
    for _, pt in ipairs(d and d.parts or {}) do if pt.src == src then return pt end end
    return nil
end
-- the odometer's figure as the dash last drew it: its wheels, its digits or the Lite dash's panel
function H.figure()
    if P.figs.odoShownT then return tonumber(P.figs.odoShownT) end
    if P.figs.odo then return P.figs.odo end
    local pt = H.partOf("odoShown")
    return pt and tonumber(P.figs[pt.x .. "," .. pt.y]) or nil
end
local function units(which) getCore():setOptionMeasurementFormat(which); P.figs = {} end
local function odometer(script, what, shot, lite)
    part(false, function()
        step(2, function()
            local t, Px = P, ZeD.Px
            H.look(1)
            H.later("units", function() getCore():setOptionMeasurementFormat(S.units) end)
            units("Imperial")
            local drums, digits = Px.drums, Px.digits
            Px.drums = function(cv, pt, v, ...) if pt.src then t.figs[pt.src] = v end return drums(cv, pt, v, ...) end
            Px.digits = function(cv, txt, x, y, ...) t.figs[tostring(x) .. "," .. tostring(y)] = txt; return digits(cv, txt, x, y, ...) end
            H.later("figures", function() Px.drums, Px.digits = drums, digits end)
            H.later("car", function() if t.v then ZEDQA_CAR_AWAY(t.v, t.key) end end)
            ZEDQA_CAR_WAIT(script, "ow_world", function(v)
                t.v, t.key = v, ZEDQA_CAR_PREP(v)
                if v:isKeysInIgnition() then v:setKeysInIgnition(false) end
                local ok, why = ZEDQA_CAR_ENTER(v, 0)
                if not ok then t.why = why end
                t.done = true
            end, function(why) t.why, t.done = why or "no ready car", true end, 6000)
        end)
        waitFor(5, 3600, function() return P.done end, function()
            need(P.v ~= nil and S.p:getVehicle() == P.v, "odometer set-up: he sits in the car with " .. what, tostring(P.why))
        end)
        waitFor(20, 600, function() local d = H.dash(); return d ~= nil and d:isReallyVisible() and d._st ~= nil and #(d._hit or {}) > 0 end, function(ok)
            if not need(ok, "odometer set-up: ZeD's dash shows", "none") then return end
            local d, hit = H.dash(), nil
            for _, h in ipairs(d._hit) do if h.id == "ignition" then hit = h end end
            if not need(hit ~= nil, "odometer set-up: the dash has its ignition", "none") then return end
            d:onMouseDown(math.floor(hit.x + hit.w / 2), math.floor(hit.y + hit.h / 2))
        end)
        -- (the dash reads the units once a second)
        waitFor(90, 900, function() return H.dash()._st.power and H.figure() ~= nil end, function(ok)
            local st = H.dash()._st
            if not need(ok, "odometer set-up: with the key turned the dash draws its odometer", "key on " .. tostring(st.power) .. ", design " .. tostring(H.dash()._designId)) then return end
            P.mi = H.figure()
            Q.check(math.abs(P.mi - st.odo) <= 1, "odometer, " .. what .. ": in miles it shows the car's miles", r1(P.mi) .. ", the car has " .. r1(st.odo))
            units("Metric")
        end)
        local function inKm(name)
            return function(ok)
                local st = H.dash()._st
                local f, lamp = H.figure(), H.partOf("kmhLamp") ~= nil
                Q.check(ok and math.abs(f - st.odo * KM) <= 1 and (not lamp or (st.kmhLamp and not st.mphLamp)), "odometer, " .. name .. ": with the game's units on Metric it shows kilometers" .. (lamp and ", and the KM/H word is lit" or "") .. " (see zqa_ow_" .. (P.lite and "odo_lite" or shot) .. ".png)",
                    r1(P.mi) .. " miles, now " .. r1(f) .. ", " .. r1(st.odo * KM) .. " wanted" .. (lamp and (", KM/H lit " .. tostring(st.kmhLamp)) or ""))
                H.shot(P.lite and "odo_lite" or shot)
            end
        end
        waitFor(90, 600, function() local f = H.figure(); return f ~= nil and math.abs(f - P.mi) > 1 end, inKm(what))
        step(40, function() end)
        if not lite then return end
        step(2, function() P.lite = true; H.look(2); P.figs = {} end)
        waitFor(60, 900, function() return P.figs.odoShownT ~= nil and H.figure() ~= nil and math.abs(H.figure() - P.mi) > 1 end, inKm("the Lite look's dash"))
        step(40, function() end)
    end)
end
odometer("Base.CarLuxury", "a dash with digits", "odo_digits", false)
odometer("Base.CarNormal", "a dash with wheels", "odo_wheels", true)

-- ===================================================================== the guide's TV page held against a TV
part(false, function()
    local KEY, FREQ = "SurvivalGuide_television_title", 203   -- (203: Life and Living)
    local STORE = { x0 = 12052, y0 = 7117, x1 = 12069, y1 = 7126 }   -- (the Fossoil at West Point, rt_media.lua's room for a TV)
    local function mins() return getGameTime():getTimeOfDay() * 60 end
    local function clock(m) return string.format("%02d:%02d", math.floor(m / 60), math.floor(m) - math.floor(m / 60) * 60) end
    local function sq(x, y) return getCell():getGridSquare(x, y, 0) end
    -- the skill a line's codes teach, in the game's word (COO+1 is Cooking)
    local function skill(codes)
        for code in tostring(codes or ""):gmatch("[^,]+") do
            code = code:gsub("%s", "")
            local id = ZeD.Finds.SKILL_CODE[code:sub(1, 3)]
            if id and code:sub(4, 4) == "+" then return getText("IGUI_perks_" .. id) end
        end
        return nil
    end
    -- the page as the guide opened now prints it, whether it lists shows or says that none comes
    local function tvPage()
        for _, e in ipairs(H.pages(KEY)) do
            if string.find(tostring(e.pg.rules.title), ZeD.tr("UI_ZeD_Hidden_TVTitle"), 1, true) == 1 then return e end
        end
        return nil
    end
    local function bare(s) return (string.gsub(tostring(s or ""), "%s", "")) end      -- (a sentence is drawn in pieces, line by line)
    local function openGuide()
        H.later("book", function() ZeD.GuideBook.close(S.pn) end)
        ZeD.Guide.open(S.pn, KEY)
    end
    step(2, function()
        local gt, radio = getGameTime(), getZomboidRadio()
        P.today = radio:getDaysSinceStart()
        local hour = gt:getTimeOfDay()
        H.later("clock", function() gt:setTimeOfDay(hour) end)
        gt:setTimeOfDay(5.8)
        local list, none, tvs = radio:getScriptManager():getChannelsList(), {}, 0
        P.names = {}
        for i = 0, list:size() - 1 do
            local ch = list:get(i)
            if ch:IsTv() and ch:getRadioScript("main") then
                tvs = tvs + 1
                P.names[bare(ch:GetName())] = true
                if ch:GetFrequency() == FREQ then P.ch = ch end
                if ch:getCurrentScript() == nil then none[#none + 1] = ch end
            end
        end
        if not need(P.ch ~= nil, "TV set-up: the game has its Life and Living channel", tvs .. " TV channels") then return end
        P.base = P.ch:getCurrentScript() and math.floor(P.ch:getCurrentScript():getStartDayStamp() / 1440) or P.today
        -- (what the guide says of the save as it is found, for the notes: with no show on the air no TV will ever talk)
        local had = ZeD.Finds.schedule()
        Q.say("as found: " .. #none .. " of " .. tvs .. " TV channels have nothing on the air; the guide's page would list " .. (had and #had or 0) .. " shows")
        P.none, P.quiet = none, #none == tvs
        local md = S.p:getModData()
        local was = nil
        if md.ZeD_Finds then was = {}; for k, v in pairs(md.ZeD_Finds) do was[k] = v end end
        H.later("the magazine read", function() S.p:getModData().ZeD_Finds = was end)
        ZeD.Finds.mark(S.p, "Base.TVMagazine")   -- (as reading TV Monthly does)
        H.look(1)
        if P.quiet then openGuide() else Q.skip("B4: the guide's TV page with nothing on the air", (tvs - #none) .. " of this save's TV channels have a programme") end
    end)
    -- B4: read off the page as it is drawn, before the script starts the channels
    waitFor(20, 1200, function()
        if not P.quiet then return true end
        local e = tvPage()
        return e ~= nil and H.turnTo(e)
    end, function(ok)
        if not P.quiet then return end
        local e = tvPage()
        if not ok then Q.check(false, "B4: the guide's TV page is drawn", "found " .. tostring(e ~= nil) .. ", book open " .. tostring(ZeD.GuideBook.isOpen(S.pn))); return end
        local words, shows = "", 0
        for _, o in ipairs(e.pg._drawn.ops) do
            if o[1] == "t" then
                words = words .. bare(o[3])
                if P.names[bare(o[3])] then shows = shows + 1 end
            end
        end
        Q.check(shows == 0 and string.find(words, bare(ZeD.tr("UI_ZeD_Hidden_TVNone")), 1, true) ~= nil,
            "B4: with nothing on the air the guide's TV page lists no show and says that none comes (look at zqa_ow_tv_none.png)",
            shows .. " shows drawn with their channel, the sentence is there: " .. tostring(string.find(words, bare(ZeD.tr("UI_ZeD_Hidden_TVNone")), 1, true) ~= nil))
    end)
    step(30, function() if P.quiet then H.shot("tv_none") end end)
    step(30, function() H.back("book") end)
    step(20, function()
        H.later("channels", function() for _, ch in ipairs(P.none) do ch:setActiveScriptNull() end end)
        for _, ch in ipairs(P.none) do ch:setActiveScript("main", P.today) end
        openGuide()
    end)
    waitFor(20, 1200, function()
        P.list = P.list or {}
        if #P.list == 0 then for _, e in ipairs(H.pages(KEY)) do if #e.pg.rules.cols == 4 then P.list[#P.list + 1] = e end end end
        return #P.list > 0 and H.turnTo(P.list[1])
    end, function(ok)
        if not need(ok, "TV set-up: the guide's TV page lists the shows", #(P.list or {}) .. " pages, book open " .. tostring(ZeD.GuideBook.isOpen(S.pn))) then return end
        local bad = H.judge(P.list[1].pg)
        Q.check(#bad == 0, "TV page: its words fit their columns (see zqa_ow_tv_page.png: day, time, channel and what each show teaches)", table.concat(bad, "; "))
        -- the rows the page prints, over all its sheets, beside the shows they stand for
        local printed, shows, name = {}, ZeD.Finds.schedule() or {}, tostring(P.ch:GetName())
        for _, e in ipairs(P.list) do for _, r in ipairs(e.pg.rules.rows) do printed[#printed + 1] = r end end
        P.rows = {}
        for i, s in ipairs(shows) do
            local r = printed[i]
            if r and s.day == 0 and r[3] == name and s.channel == name and s.mins >= 360 and s.mins <= 1200 and #P.rows < 3 then
                P.rows[#P.rows + 1] = { mins = s.mins, time = r[2], teaches = r[4] }
            end
        end
        need(#printed == #shows and #P.rows > 0, "TV set-up: the page prints today's shows of " .. name, #printed .. " rows printed, " .. #shows .. " shows, " .. #P.rows .. " of this channel by day")
    end)
    step(40, function() H.shot("tv_page") end)
    step(40, function()
        H.back("book")
        local so = getSandboxOptions()
        local elec, world = so:getOptionByName("ElecShutModifier"), getWorld()
        local was, hydro = elec:getValue(), world:isHydroPowerOn()
        H.later("power", function() elec:setValue(was); so:toLua(); world:setHydroPowerOn(hydro) end)
        elec:setValue(99999)
        so:toLua()
        world:setHydroPowerOn(true)
        H.later("place", function() ZEDQA_HOME("ow_world") end)
        P.t = getTimestampMs()
        H.stand((STORE.x0 + STORE.x1) / 2, (STORE.y0 + STORE.y1) / 2)
    end)
    waitFor(5, 3600, function() return sq(STORE.x0, STORE.y0) ~= nil and sq(STORE.x1, STORE.y1) ~= nil and getTimestampMs() - P.t > 9000 end, function()
        -- a free square of the room with a free one beside it for the TV
        for y = STORE.y0, STORE.y1 do
            for x = STORE.x0, STORE.x1 - 1 do
                local a, b = sq(x, y), sq(x + 1, y)
                if not P.here and a and b and a:isFree(false) and b:isFree(false) and a:getRoom() ~= nil and b:getRoom() ~= nil and a:canReachTo(b) then P.here, P.there = a, b end
            end
        end
        if not need(P.here ~= nil, "TV set-up: a free place for a TV in the shop", "none") then return end
        H.stand(P.here:getX() + 0.5, P.here:getY() + 0.5)
        local obj = IsoTelevision.new(getCell(), P.there, getSprite("appliances_television_01_5"))
        P.there:AddTileObject(obj)
        P.tv = obj
        H.later("TV", function() P.there:transmitRemoveItemFromSquare(obj) end)
    end)
    waitFor(30, 900, function()
        local d = P.tv:getDeviceData()
        if not d:getIsTurnedOn() then d:setIsTurnedOn(true) end
        return d:getIsTurnedOn()
    end, function(ok)
        if not need(ok, "TV set-up: the TV is on", "grid power there " .. tostring(P.there:hasGridPower())) then return end
        local d, t = P.tv:getDeviceData(), P
        d:setDeviceVolume(0.5)
        d:setChannel(FREQ)
        t.said, t.count = {}, 0
        local x0, y0 = P.there:getX(), P.there:getY()
        local function hear(_, codes, x, y)
            if math.abs(math.floor(tonumber(x) or 0) - x0) > 1 or math.abs(math.floor(tonumber(y) or 0) - y0) > 1 then return end
            t.count = t.count + 1
            local s = skill(codes)
            if s then t.said[#t.said + 1] = { at = mins(), skill = s } end
        end
        Events.OnDeviceText.Add(hear)
        H.later("listening", function() Events.OnDeviceText.Remove(hear) end)
        H.later("speed", function() ZEDQA_SPEED(1) end)
    end)
    for i = 1, 3 do
        local function first() for _, l in ipairs(P.said) do if l.at >= P.row.mins then return l end end return nil end
        step(2, function()
            P.row = P.rows[i]
            if not P.row then return end
            getGameTime():setTimeOfDay((P.row.mins - 3) / 60)
            P.ch:setActiveScript("main", P.base)   -- (the day's programme from its top: the clock may have gone back)
            P.said, P.count = {}, 0
            ZEDQA_SPEED(2)
        end)
        waitFor(20, 3000, function()
            -- (a show on the air runs to its last line whatever the clock says, and the clock has just jumped: until the hour comes nothing is on)
            if P.row and mins() < P.row.mins then P.ch:setAiringBroadcast(nil) end
            return not P.row or first() ~= nil or mins() > P.row.mins + 25
        end, function()
            ZEDQA_SPEED(1)
            if not P.row then return end
            local l, before = first(), {}
            for _, b in ipairs(P.said) do if b.at < P.row.mins then before[#before + 1] = b.skill .. " at " .. clock(b.at) end end
            Q.check(l ~= nil and string.find(P.row.teaches, l.skill, 1, true) ~= nil, "TV: at " .. P.row.time .. " the TV teaches what the guide's page says it will",
                "the page: " .. P.row.time .. ", " .. P.row.teaches .. "; the TV: " .. (l and (l.skill .. " at " .. clock(l.at)) or ("nothing by " .. clock(mins()))) .. ", " .. P.count .. " lines, before the hour " .. (#before > 0 and table.concat(before, ", ") or "no lesson"))
            P.mark = P.count
        end)
        if i == 2 then   -- (noon: daylight for the picture)
            waitFor(5, 700, function() return not P.row or P.count > P.mark end, function() end)
            step(25, function() if P.row then H.shot("tv_talks") end end)
            step(40, function() end)
        end
    end
end)

-- ===================================================================== put back
Q.mark()
Q.step(20, function() H.backAll() end)
Q.step(60, function()
    if S.dead then return end
    local left = {}
    if getCore():getOptionMeasurementFormat() ~= S.units then left[#left + 1] = "the units" end
    if ST.lookStyleOption:getValue() ~= S.look0 then left[#left + 1] = "the look" end
    if H.textOption():getValue() ~= S.text0 then left[#left + 1] = "the text size" end
    if ZeD.GuideBook.isOpen(S.pn) or getGameSpeed() ~= 1 then left[#left + 1] = "the guide or the game's speed" end
    if RT.ww()._mapPopout then left[#left + 1] = "the map" end
    if S.p:getVehicle() then left[#left + 1] = "the car" end
    if #ZeD.MakeUp.worn(S.p) > 0 then left[#left + 1] = "his make-up" end
    Q.check(#left == 0, "put back: the options, the guide, the map, the car and his face", #left == 0 and "all of it" or table.concat(left, ", "))
    if S.moused then print("ZEDQA MOUSE FREE") end
    ZEDQA_LAYOUT_BACK(S.snap, "ow_world")
    if not S.pairWas then RT.pairShut() end
    ZEDQA_HOME("ow_world")
end)
Q.start()
