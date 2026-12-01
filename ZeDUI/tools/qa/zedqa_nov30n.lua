-- ZeDUI/tools/qa/zedqa_nov30n.lua  (Nov 30 2026, QA; tag q30n): the night's punch list work in game (Build ef70919cf),
-- after zedqa_prelude.lua and rt_kit.lua (zedqa_nov30n.txt). On 42.23 unless said:
--   273  an opened group's rows in list view show each item's condition where the category is (Status hidden): three
--        hammers of different condition, their stack opened; a picture (q30n_273_cond) and no Lua error
--   277  sorted by name, worn and held things end the list under a "Worn and held (N)" strip: the strip is there
--        (panel._wornFrom, its click box cat:zed:worn), a click folds it (rows gone, the list shorter) and opens it
--        again, and the pad has a stop on it (catElements over panel._headCats)
--   274  errors from ZeD, the game and two mods: one card per source, newest in front, at most six, the stack higher
--        than one card; ZeD red, the game slate, each mod its own color; pictures in Dark, Light and High contrast
--        (q30n_274_dark / _light / _hc) and of the Messages window (q30n_274_messages)
--   275  (42.23) the chat's Name color opens the pause screen's Options with Find on the game's Personal text color
--   276  (42.23, single player) ZeD's own picture of the save: SaveAccess.capture hides the interface for the shot and
--        brings it back; the picture loads back (SaveAccess.ownPicture); Escape in game opens the pause screen after the
--        picture, also with the game paused at speed 0. The run script checks the file and removes it.
-- Puts back: the sort, the theme, the messages it added, the windows, the things given, the speed.
if not RT then
    print("ZEDQA q30n FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q30n VERDICT FAIL 1")
    print("ZEDQA q30n DONE")
    return
end
local Q = RT.make("q30n")
Q.maxMs = 780000
local S = { p = RT.p, pn = RT.pn }
local H = {}
local function say(s) print("ZEDQA q30n " .. tostring(s)) end
function H.shot(name) local ok = pcall(function() getCore():TakeFullScreenshot(name .. ".png") end); say((ok and "shot " or "ERR shot ") .. name) end
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.zone(c, id) for _, z in ipairs((c and c._hitZones) or {}) do if z.id == id then return z end end return nil end
function H.click(c, z)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    c:onMouseDown(x, y); c:onMouseUp(x, y)
end
function H.opt(id) return ZeD.Settings.opts and ZeD.Settings.opts.dict and ZeD.Settings.opts.dict[id] end
function H.setTheme(i) local o = H.opt("baseTheme"); if o then pcall(function() o:setValue(i) end); pcall(ZeD.Settings.applyThemeNow) end end
function H.pauseUp() local ms = MainScreen and MainScreen.instance; return ms ~= nil and ms:isVisible() end

-- ===================================================================== setup
Q.step(5, function()
    S.winsWere = RT.isOpen()
    RT.pairOpen()
    RT.worldTab("loot")
    local c = H.cc()
    S.sortWas = c and { c._sortCol, c._sortAsc }
    local th = H.opt("baseTheme")
    S.themeWas = th and th:getValue()
    S.wornOptWas = ZeD.Settings.wornListOption and ZeD.Settings.wornListOption:getValue()
    say("start: sort " .. tostring(S.sortWas and S.sortWas[1]) .. ", theme " .. tostring(S.themeWas) .. ", worn in list " .. tostring(ZeD.Settings.wornInList()))
end)

-- ===================================================================== 273: an opened group's condition bars
Q.step(5, function()
    S.hammers = {}
    for i, cond in ipairs({ 10, 6, 2 }) do
        local h = RT.give("Base.Hammer")
        if h then pcall(function() h:setCondition(cond) end); S.hammers[#S.hammers + 1] = h end
    end
    local c = H.cc()
    if c then
        c._sortCol, c._sortAsc = "name", true
        c._expandedStacks = c._expandedStacks or {}
        c._expandedStacks["Base.Hammer"] = true
    end
    Q.check(#S.hammers == 3, "273: three hammers of condition 10, 6 and 2 given, their stack opened")
end)
Q.waitFor(5, 240, function()
    local c = H.cc()
    local y = c and c._itemRenderYMap and S.hammers[3] and c._itemRenderYMap[S.hammers[3]]
    if not y and c and c._scroll and c._scroll.setScrollPos then pcall(function() c._scroll:setScrollPos(0) end) end
    return y ~= nil
end, function(ok)
    Q.check(ok, "273: the opened stack's own rows are in the list (each hammer a row)")
    H.shot("q30n_273_cond")
end)

-- ===================================================================== 277: the Worn and held strip
Q.step(5, function()
    pcall(function() ZeD.Settings.wornListOption:setValue(1) end)
    local c = H.cc()
    if c then c._sortCol, c._sortAsc = "name", true end
end)
Q.waitFor(5, 240, function()
    local c = H.cc()
    return c ~= nil and c._wornFrom ~= nil and H.zone(c, "cat:zed:worn") ~= nil
end, function(ok)
    local c = H.cc()
    Q.check(ok, "277: sorted by name, the list ends with the Worn and held strip (its click box cat:zed:worn)",
        c and ("from row " .. tostring(c._wornFrom) .. ", " .. tostring(c._wornN) .. " things, " .. tostring(c._wornRows) .. " rows") or "no list")
    S.h0 = c and c._scroll and c._scroll.scrollHeight or nil
    if c and c.getScrollHeight then pcall(function() S.h0 = c:getScrollHeight() end) end
    S.wornN = c and c._wornN
    -- the pad's stop on the strip (FocusManager's category stops over panel._headCats)
    local els = nil
    pcall(function() els = ZeD.InventoryRenderer.catElements(c._headCats, c._stackedGroups, c._itemRenderYMap, 0, ZeD.T.px(200), c._rowView, nil, nil, c._inventory) end)
    local padStop = false
    for _, e in ipairs(els or {}) do if tostring(e.id) == "cat:zed:worn" then padStop = true end end
    Q.check(padStop, "277: the pad has a stop on the strip (cat:zed:worn)", tostring(els and #els) .. " heading stop(s)")
    if ok then H.shot("q30n_277_open"); H.click(c, H.zone(c, "cat:zed:worn")) end
end)
Q.waitFor(3, 120, function() local c = H.cc(); return c ~= nil and c._wornFold == true end, function(ok)
    local c = H.cc()
    local h1 = nil
    if c and c.getScrollHeight then pcall(function() h1 = c:getScrollHeight() end) end
    local hidden = 0
    for _, it in ipairs((c and c._flatItems) or {}) do if c._catOf and c._catOf[it] == ZeD.InventoryRenderer.WORN_KEY and not (c._itemRenderYMap and c._itemRenderYMap[it]) then hidden = hidden + 1 end end
    Q.check(ok and hidden > 0, "277: a click on the strip folds it: the worn rows go", hidden .. " worn row(s) not drawn")
    Q.check(S.h0 == nil or h1 == nil or h1 < S.h0, "277: folded, the list is shorter", tostring(S.h0) .. " -> " .. tostring(h1))
    S.h1 = h1
    H.shot("q30n_277_folded")
    local z = c and H.zone(c, "cat:zed:worn")
    if z then H.click(c, z) end
end)
Q.waitFor(3, 120, function() local c = H.cc(); return c ~= nil and c._wornFold == false end, function(ok)
    local c = H.cc()
    local h2 = nil
    if c and c.getScrollHeight then pcall(function() h2 = c:getScrollHeight() end) end
    Q.check(ok and (S.h0 == nil or h2 == nil or h2 == S.h0), "277: a second click opens it again, the list as tall as before", tostring(h2) .. " (was " .. tostring(S.h0) .. ")")
end)

-- ===================================================================== 274: a color for each error source
Q.step(5, function()
    S.srcZeD = "ZeD-GUI"
    S.srcGame = ZeD.tr("UI_ZeD_Msg_TheGame")
    S.srcA, S.srcB = "ZeDQA Sample Mod A", "ZeDQA Sample Mod B"
    S.added = { S.srcGame, S.srcA, S.srcB, S.srcZeD }
    S.mk0 = #((ZeD.ErrorBox._mk and ZeD.ErrorBox._mk.src) or {})
    S.h1card = ZeD.ErrorBox.stackH and ZeD.ErrorBox.stackH()
    pcall(function() ZeD.Messages.add(S.srcGame, "err", { head = "QA", text = "zedqa: a staged error from the game", count = 1 }) end)
end)
Q.step(20, function() pcall(function() ZeD.Messages.add(S.srcA, "err", { head = "QA", text = "zedqa: a staged error from mod A", count = 1 }) end) end)
Q.step(20, function() pcall(function() ZeD.Messages.add(S.srcB, "err", { head = "QA", text = "zedqa: a staged error from mod B", count = 1 }) end) end)
Q.step(20, function() pcall(function() ZeD.Messages.add(S.srcZeD, "err", { head = "QA", text = "zedqa: a staged error from ZeD", count = 1 }) end) end)
Q.waitFor(5, 300, function()
    local src = ZeD.ErrorBox._mk and ZeD.ErrorBox._mk.src
    return src ~= nil and #src >= 4
end, function(ok)
    local E, EC = ZeD.ErrorBox, ZeD.ErrorColors
    local src = (E._mk and E._mk.src) or {}
    Q.check(ok and src[1] == S.srcZeD, "274: one card per source, the newest (ZeD's) in front", table.concat(src, " / "))
    Q.check(#src <= E.STRIPS_MAX, "274: at most " .. tostring(E.STRIPS_MAX) .. " cards", #src .. " cards")
    local sh = E.stackH and E.stackH()
    Q.check(type(sh) == "number" and type(S.h1card) == "number" and sh > S.h1card, "274: the stack stands higher than one card (each card behind a strip)", tostring(S.h1card) .. " -> " .. tostring(sh))
    local function key(c) return c and string.format("%.2f,%.2f,%.2f", c.r, c.g, c.b) or "nil" end
    local cz, cg, ca, cb = EC.of(S.srcZeD), EC.of(S.srcGame), EC.of(S.srcA), EC.of(S.srcB)
    local danger = ZeD.T and ZeD.T.danger
    Q.check(danger ~= nil and key(cz) == key(danger), "274: ZeD's own errors keep the danger red", key(cz))
    Q.check(key(cg) == key(EC.GAME), "274: the game's errors take the slate color", key(cg))
    local inPal = function(c) for _, p in ipairs(EC.PALETTE) do if key(p) == key(c) then return true end end return false end
    Q.check(inPal(ca) and inPal(cb), "274: each mod takes one of the ten mod colors", key(ca) .. " / " .. key(cb))
    Q.check(key(EC.of(S.srcA)) == key(ca), "274: a mod keeps its color (the same name, the same color)")
    say("274: mod A " .. key(ca) .. ", mod B " .. key(cb) .. (key(ca) == key(cb) and " (the same color: their names share a slot)" or ""))
    H.setTheme(1)
end)
Q.step(30, function() H.shot("q30n_274_dark"); H.setTheme(2) end)
Q.step(30, function() H.shot("q30n_274_light"); H.setTheme(3) end)
Q.step(30, function() H.shot("q30n_274_hc"); H.setTheme(S.themeWas or 1) end)
Q.step(20, function()
    local ok = pcall(function() ZeD.MessagesWindow.open(S.pn) end)
    Q.check(ok, "274: the Messages window opens")
end)
Q.step(40, function()
    H.shot("q30n_274_messages")
    local w = RT.find(function(t) return t.Type == "ZeD_MessagesWindow" end)
    if w and w.close then pcall(function() w:close() end) end
    for _, n in ipairs(S.added) do pcall(function() ZeD.Messages.clear(n) end) end
end)

-- ===================================================================== 275: the chat's Name color
Q.step(10, function()
    if not (ZeD.Compat and ZeD.Compat.atLeast(42, 23)) then Q.skip("275: Name color opens Options", "42.22 keeps the palette"); S.no275 = true; return end
    local ok = pcall(ZeD.Chat.openColorOption)
    Q.check(ok, "275: the chat's Name color runs (ZeD.Chat.openColorOption)")
end)
Q.waitFor(5, 300, function()
    if S.no275 then return true end
    local MM = ZeD.MainMenu
    local win = MM and MM.pauseOpts
    local t = nil
    pcall(function() t = win.find:getText() end)
    return H.pauseUp() and t ~= nil and t ~= ""
end, function(ok)
    if S.no275 then return end
    local MM = ZeD.MainMenu
    local t = nil
    pcall(function() t = MM.pauseOpts.find:getText() end)
    local want = getTextOrNull("UI_optionscreen_personalTextColor")
    Q.check(ok and want ~= nil and t == want, "275: the pause screen's Options open with Find on Personal text color", tostring(t) .. " (want " .. tostring(want) .. ")")
    H.shot("q30n_275_options")
end)
Q.step(10, function()
    if S.no275 then return end
    pcall(function() if ZeD.MainMenu.pauseView == "options" then ZeD.MainMenu.pauseOpts:back() end end)
end)
Q.step(20, function()
    if S.no275 then return end
    if H.pauseUp() then pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end) end
end)
Q.waitFor(5, 300, function() return S.no275 or not H.pauseUp() end, function(ok)
    if not S.no275 then Q.check(ok, "275: the pause screen closes again") end
end)

-- ===================================================================== 276: ZeD's own picture of the save
Q.step(10, function()
    local SA = ZeD.SaveAccess
    if not (SA and SA.capture and ZeD.Compat and ZeD.Compat.refuses and ZeD.Compat.refuses("getTextureFromSaveDir")) then
        Q.skip("276: ZeD's own save picture", "42.22 keeps the game's picture"); S.no276 = true; return
    end
    S.key = SA.currentKey()
    say("276: the save's key " .. tostring(S.key))
    S.captured = false
    local ok = pcall(SA.capture, function() S.captured = true end)
    Q.check(ok, "276: SaveAccess.capture runs")
end)
Q.waitFor(1, 300, function() return S.no276 or S.captured end, function(ok)
    if S.no276 then return end
    Q.check(ok, "276: the capture comes back (its then-function runs)")
end)
Q.step(10, function()
    if S.no276 then return end
    local vis = true
    pcall(function() vis = UIManager.isVisibleAllUI and UIManager.isVisibleAllUI() end)
    local cw = RT.cw()
    Q.check((cw == nil or cw:isVisible()) and vis ~= false, "276: the interface is back after the shot", "all UI " .. tostring(vis))
end)
Q.waitFor(5, 300, function()
    if S.no276 then return true end
    local t = nil
    pcall(function() t = ZeD.SaveAccess.ownPicture(S.key, false) end)
    local w = nil
    pcall(function() if t and t:isReady() then w = t:getWidth() end end)
    return w ~= nil and w > 0
end, function(ok)
    if S.no276 then return end
    Q.check(ok, "276: the picture loads back (SaveAccess.ownPicture, a texture with a size)")
    say("FILE ZeD_save picture for " .. tostring(S.key))
end)
-- Escape in game: the picture, then the pause screen
Q.step(10, function()
    if S.no276 then return end
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
Q.waitFor(5, 300, function() return S.no276 or H.pauseUp() end, function(ok)
    if S.no276 then return end
    Q.check(ok, "276: Escape in game takes the picture, then opens the pause screen")
    H.shot("q30n_276_pause")
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
Q.waitFor(5, 300, function() return S.no276 or not H.pauseUp() end, function(ok)
    if S.no276 then return end
    Q.check(ok, "276: Escape again closes it")
    S.speed0 = getGameSpeed()
    pcall(function() setGameSpeed(0) end)
end)
Q.step(20, function()
    if S.no276 then return end
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
Q.waitFor(5, 300, function() return S.no276 or H.pauseUp() end, function(ok)
    if S.no276 then return end
    Q.check(ok, "276: Escape with the game paused (speed 0) still opens the pause screen")
    pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
end)
Q.waitFor(5, 300, function() return S.no276 or not H.pauseUp() end, function(ok)
    if S.no276 then return end
    pcall(function() setGameSpeed(S.speed0 or 1) end)
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    local c = H.cc()
    if c and S.sortWas then c._sortCol, c._sortAsc = S.sortWas[1], S.sortWas[2] end
    if c and c._expandedStacks then c._expandedStacks["Base.Hammer"] = nil end
    if S.themeWas then H.setTheme(S.themeWas) end
    if S.wornOptWas then pcall(function() ZeD.Settings.wornListOption:setValue(S.wornOptWas) end) end
    for _, n in ipairs(S.added or {}) do pcall(function() ZeD.Messages.clear(n) end) end
    if H.pauseUp() then pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end) end
    if S.speed0 and getGameSpeed() == 0 then pcall(function() setGameSpeed(S.speed0) end) end
    RT.takeBack()
    RT.worldTab("loot")
    if not S.winsWere then RT.pairShut() end
end)
Q.start()
