-- ZeDUI/tools/qa/ow_words.lua  (Dec 23 2026, QA; tag ow_words): IN GAME, single player, after zedqa_prelude.lua and rt_kit.lua, with the
-- game in German or in Russian (-Language DE, -Language RU; ow_words.txt). Punch 347 point 4: words that stayed in English.
-- GERMAN, both lines. The Craft tab: the preview of a recipe that makes an axe names its tree damage in German, the preview of the
-- leather water bag its contents (it is the game's only recipe whose thing comes with a liquid in it: a plain bag's preview has
-- Capacity and no Contents row). The things of every recipe on the tab are read too: no row keeps its English word.
-- An electrician's book: the Skill row on its card has the game's own name of the skill.
-- RUSSIAN, 1.2 only: the Reach row on a generator's card counts its tiles as the Vehicle tab words it, with a capital.
-- It reads what the cards draw. PUTS BACK: the book, the generator, the tab's Show and card, the windows.
-- PICTURES: zqa_ow_words_DE_1_axe, _2_water_bag, _3_book and zqa_ow_words_RU_4_generator, each with _<size>.
if not RT then error("ow_words: rt_kit.lua first") end
local Q = RT.make("ow_words")
Q.maxMs = 150000
Q.maySkip = { "Reach row" }   -- (the stable line's generator card has none)
local p, pn = RT.p, RT.pn
local tr, CC = ZeD.tr, ZeD.CraftingCore
local LANG = tostring(Translator.getLanguage():name())
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local S = { ok = true, heard = {} }
local PT = "punch 347 point 4, " .. LANG .. ": "
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
-- each language's part begins here: another language leaves it out, a failed set-up ends only its own part
local function part(lang) Q.step(1, function() S.ok = (LANG == lang) end) end
local function shoot(name) getCore():TakeFullScreenshot("zqa_ow_words_" .. LANG .. "_" .. name .. "_" .. SIZE .. ".png") end

-- what a card draws, in its order
local function listen(card)
    S.heard, S.card = {}, card
    local real = card.drawText
    card.drawText = function(self, str, x, y, r, g, b, a, font)
        if #S.heard < 600 then S.heard[#S.heard + 1] = tostring(str) end
        return real(self, str, x, y, r, g, b, a, font)
    end
end
local function deaf() if S.card then S.card.drawText = nil; S.card = nil end end
-- the words drawn after a row's label, nil when the label is not drawn
local function after(label)
    label = ZeD.Atoms.textCase(label)
    for i, s in ipairs(S.heard) do if s == label then return S.heard[i + 1] or "" end end
    return nil
end

-- the Craft tab
local function craft() local w = RT.ww(); return w and w._craftState end
local function zone(kind, id)
    local st = craft()
    for _, z in ipairs((st and st.zones) or {}) do if z.type == kind and (z.w or 0) > 0 and (id == nil or z.id == id) then return z end end
    return nil
end
local function click(z)
    local d = RT.ww()._drawerPanel
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    d:onMouseDown(x, y)
    if d.onMouseUp then d:onMouseUp(x, y) end
end
-- a recipe's row when it is wholly in view; else the list goes to it
local function rowInView(name)
    local st = craft()
    local g, z = st and st._listGeo, zone("recipeRow", name)
    if not (g and z) then return nil end
    if z.y >= g.viewY and z.y + z.h <= g.viewY + g.viewH then return z end
    local span = g.totalH - g.viewH
    if span > 0 then st.scroll:setScrollPos(math.max(0, math.min(1, (st.scroll.scrollPos * span + (z.y - g.viewY) - g.viewH / 2) / span))) end
    return nil
end
local function object() return ZeD_WorldWindow.getObjectCard(pn) end
local function shown(kind)
    local c = object()
    local e = c and c.entry
    return e ~= nil and e.def ~= nil and e.def.id == kind and e.t ~= nil and e.t.d ~= nil and e.t or nil
end
-- queue: a recipe's row pressed, then the icon on its card: the preview
local function preview(name)
    step(3, function() ZeD_WorldWindow.closeObjectCard(pn) end)
    waitFor(3, 400, function() return rowInView(name) ~= nil end, function(ok)
        if need(ok, "set-up: the Craft tab lists " .. name) then click(rowInView(name)) end
    end)
    waitFor(5, 300, function() return craft().selected == name and (craft().splitFrac or 0) >= 1 and zone("detailIcon") ~= nil end, function(ok)
        if need(ok, "set-up: a press on the row of " .. name .. " opens its card", "open " .. tostring(craft().selected)) then click(zone("detailIcon")) end
    end)
    waitFor(2, 300, function() local t = shown("preview"); return t and t.entry.name == name end, function(ok)
        need(ok, "set-up: a press on the icon opens the preview of " .. name)
    end)
end
-- the fact of the thing on show that carries this label, and what is drawn after the label
local function fact(label)
    local t = shown("preview")
    for _, f in ipairs((t and t.d.facts) or {}) do if f.label == label then return tostring(f.value) end end
    return nil
end
local function said(key, english, what)
    local want = tr(key)
    local got, value = after(want), fact(want)
    Q.check(want ~= english and got ~= nil and got == value and after(english) == nil, PT .. what,
        "looked for \"" .. want .. "\", after it \"" .. tostring(got) .. "\" of \"" .. tostring(value) .. "\", the English word drawn: " .. tostring(after(english) ~= nil))
end

Q.step(1, function()
    ZEDQA_HOME("ow_words")
    S.was = RT.isOpen()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    Q.check(LANG == "DE" or LANG == "RU" or LANG == "EN", "set-up: the game is in German, Russian or English (start it with -Language DE, then with -Language RU)", "language " .. LANG)
    RT.pairOpen()
end)

-- ===================================================================== German: the Craft tab
part("DE")
step(20, function()
    pcall(function() ZeD.Stations.unbind(p) end)
    if not RT.worldTab("craft") then ZeD_WorldWindow.openTab(pn, "craft") end
end)
-- (Show is Ready as the tab opens: with nothing he can make the list is empty, so every recipe is asked for first)
waitFor(10, 900, function() return craft() ~= nil and #((RT.ww()._craftCache or {}).recipes or {}) > 0 end, function(ok)
    if not need(ok, "set-up: the Craft tab is open and has read the recipes") then return end
    local st = craft()
    S.st, S.show, S.showAll, S.cat = st, st.show, st.showAll, st.activeCat
    if st.selected then CC.closeCraft(st) end
    CC.setShow(st, "all")
    st.activeCat = "all"
end)
waitFor(10, 900, function() return zone("recipeRow") ~= nil end, function(ok) need(ok, "set-up: the Craft tab shows its recipes") end)
step(30, function() end)
preview("MakeLargeStoneAxe")
step(10, function() listen(object()) end)
step(4, function()
    deaf()
    said("UI_ZeD_Card_TreeDamage", "Tree dmg", "the preview of a recipe that makes an axe names its tree damage in the game's language")
end)
step(20, function() shoot("1_axe") end)
Q.waitMs(2000)
preview("SewLeatherWaterBag")
-- (the game fills a new one by chance, and ZeD makes another every five seconds: one that came out empty has no contents to name)
waitFor(5, 900, function() return fact(tr("UI_ZeD_Card_Contents")) ~= nil or fact("Contents") ~= nil end, function(ok)
    if need(ok, PT .. "the preview of the leather water bag has a row for its contents", "none of its rows, in either language") then listen(object()) end
end)
step(4, function()
    deaf()
    said("UI_ZeD_Card_Contents", "Contents", "the preview of the leather water bag names its contents in the game's language")
end)
step(20, function() shoot("2_water_bag") end)
Q.waitMs(2000)
-- every recipe's thing, a few in each step
local ENGLISH = { ["Tree dmg"] = true, Contents = true, ["Max level"] = true, ["Bad cold"] = true, ["Max weight"] = true, ["Key ID"] = true }
S.at, S.things, S.left, S.leftN, S.rows = 0, 0, {}, 0, 0
waitFor(1, 4000, function()
    local list = (RT.ww()._craftCache or {}).recipes or {}
    for _ = 1, 15 do
        S.at = S.at + 1
        local rd = list[S.at]
        if not rd then return true end
        local outs = rd.entry.recipe:getOutputs()
        local poss = outs and outs:size() > 0 and outs:get(0):getPossibleResultItems() or nil
        local si = poss and poss:size() > 0 and poss:get(0) or nil
        local it = si and instanceItem(si:getFullName()) or nil
        if it then
            S.things = S.things + 1
            for _, f in ipairs((ZeD.itemFacts(it))) do
                S.rows = S.rows + 1
                for _, w in ipairs({ tostring(f.label), tostring(f.value) }) do
                    if ENGLISH[w] and not S.left[w] then S.left[w] = rd.entry.name; S.leftN = S.leftN + 1 end
                end
            end
        end
    end
    return false
end, function(ok)
    local t = {}
    for w, name in pairs(S.left) do t[#t + 1] = w .. " (" .. name .. ")" end
    Q.check(ok and S.things > 100 and S.leftN == 0, PT .. "no recipe on the Craft tab makes a thing whose preview keeps an English word",
        S.things .. " things, " .. S.rows .. " rows, English: " .. (S.leftN > 0 and table.concat(t, ", ") or "none"))
end)

-- ===================================================================== German and English: a skill book's card and its row
Q.step(1, function() S.ok = (LANG == "DE" or LANG == "EN") end)
step(5, function()
    ZeD_WorldWindow.closeObjectCard(pn)
    if S.st and S.st.selected then CC.closeCraft(S.st) end
    S.book = RT.give("Base.BookElectrician1")
    need(S.book ~= nil, "set-up: an electrician's book is in the bag")
end)
local function content() local w = RT.cw(); return w and w._mainContent end
-- where a press reaches the book's row; else the list one step further down
local function bookAt()
    local c = content()
    for _, z in ipairs((c and c._hitZones) or {}) do
        if z.id == S.book then
            local x = z.x + math.floor(z.w / 2)
            for _, f in ipairs({ 0.5, 0.3, 0.7 }) do
                local y = z.y + math.floor(z.h * f)
                local hz = c:hitZoneAt(x, y)
                if hz ~= nil and hz.id == S.book then return x, y end
            end
        end
    end
    if c and c._scroll then
        S.seek = (S.seek or -0.1) + 0.1
        if S.seek > 1.001 then S.seek = 0 end
        c._scroll:setScrollPos(S.seek)
    end
    return nil
end
local function bookCard()
    local w = RT.cw()
    local c = w and w._itemCard
    return c ~= nil and w._drawerItem == S.book and c.item == S.book and c._model ~= nil and c or nil
end
waitFor(20, 400, function()
    S.wait = (S.wait or 3) + 1   -- (a list just scrolled is drawn before it is asked again)
    if S.wait < 4 then return false end
    S.wait = 0
    return bookAt() ~= nil
end, function(ok)
    if not need(ok, "set-up: the book's row is in the list of the Character window") then return end
    local c = content()
    local x, y = bookAt()
    c._zedLastClick = nil
    c:onMouseDown(x, y)
    c:onMouseUp(x, y)
end)
waitFor(2, 300, function() return bookCard() ~= nil end, function(ok) need(ok, "set-up: a press on the book's row opens its card") end)
step(40, function() if need(bookCard() ~= nil, "set-up: the book's card stays open") then listen(bookCard()) end end)
step(4, function()
    deaf()
    if LANG == "EN" then return end
    local want, got = getText("IGUI_perks_Electricity"), after(getText("IGUI_Skill"))
    Q.check(got == want and want ~= "Electricity", PT .. "a skill book's card names the skill as the game does in this language",
        "Skill row: \"" .. tostring(got) .. "\", the game's name \"" .. want .. "\", the inner name " .. tostring(S.book:getSkillTrained()))
end)
step(20, function() shoot("3_book") end)
Q.waitMs(2000)
-- (Dec 24 2026, seen in German: with its card open the list is narrow, and the row's two tags, Next level and Unread, left the
-- book no name and ran into the category)
step(10, function() if need(bookCard() ~= nil, "set-up: the book's card is still open") then listen(content()) end end)
step(4, function()
    deaf()
    local full, seen = S.book:getDisplayName(), nil
    for _, s in ipairs(S.heard) do
        local head = string.gsub(s, "%.%.%.$", "")
        if #head >= 4 and string.sub(full, 1, #head) == head then seen = s end
    end
    Q.check(seen ~= nil, LANG .. ": with the card open the row of a skill book for the next level still shows the book's name",
        "drawn: " .. tostring(seen) .. ", the book is " .. full)
end)

-- ===================================================================== Russian: a generator's card
part("RU")
step(1, function()
    if type((ZeD.ObjectCardPower or {}).reachRow) ~= "function" then
        S.ok = false
        Q.skip("Reach row of a generator's card", "the generator card of this line has none, it is 1.2's")
    end
end)
step(20, function()
    RT.worldTab("loot")
    for _, o in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 }, { 3, 0 }, { -3, 0 } }) do
        local sq = getCell():getGridSquare(math.floor(p:getX()) + o[1], math.floor(p:getY()) + o[2], math.floor(p:getZ()))
        if not S.gen and sq and sq:isFree(false) and not sq:HasTree() and sq:getVehicleContainer() == nil then
            S.gen = IsoGenerator.new(instanceItem("Base.Generator"), getCell(), sq)
            S.gen:setConnected(false); S.gen:setFuel(60); S.gen:setCondition(90)
        end
    end
    need(S.gen ~= nil, "set-up: a generator on a free square beside the character")
end)
step(10, function() ISWorldObjectContextMenu.onInfoGenerator(nil, S.gen, pn) end)
waitFor(2, 300, function() return shown("generator") end, function(ok) need(ok, "set-up: the game's Info opens the generator's card") end)
step(40, function() listen(object()) end)
step(4, function()
    deaf()
    local got, want = after(tr("UI_ZeD_Power_Reach")), tr("UI_ZeD_Veh_Tiles", ZeD.ObjectCardPower.reachRange())
    Q.check(got == want, PT .. "the Reach row of a generator's card counts its tiles with a capital, as the Vehicle tab words it",
        "drawn \"" .. tostring(got) .. "\", wanted \"" .. tostring(want) .. "\"")
end)
step(20, function() shoot("4_generator") end)
Q.waitMs(2000)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    deaf()
    ZeD_WorldWindow.closeObjectCard(pn)
    if S.st then
        if S.st.selected then CC.closeCraft(S.st) end
        S.st.show, S.st.showAll, S.st.activeCat, S.st.filterDirty = S.show, S.showAll, S.cat, true
        S.st.scroll:setScrollPos(0)
    end
    local c = content()
    if c and S.book then c._selectedItems = {}; c._lastClickedItem = nil; RT.cw()._updateDrawer(c); c._scroll:setScrollPos(0) end
    RT.worldTab("loot")
end)
Q.step(10, function()
    if S.gen then
        local sq = S.gen:getSquare()
        if sq then sq:transmitRemoveItemFromSquare(S.gen) end
        S.gen:remove()
        Q.check(sq == nil or not sq:getObjects():contains(S.gen), "put back: the generator is gone")
    end
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
