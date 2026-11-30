-- ZeDUI/tools/qa/gallery_v2_guidecheck.lua  (Nov 30 2026, QA; tag gdc): Build's check of the Survival Guide's ZeD setup
-- chapter rewritten for the Style switch (merge dfb30e6ef, UI_ZeD_GCh_zed_setup_Title / _Text in 28 languages). In the
-- game's language (set per run in options.ini): Style Full, the guide opened on the chapter (the book; the window for
-- Chinese, Japanese, Korean and Thai); Style Lite, the window on the chapter; then the window's Find with "Lite".
-- Logs the title and the text's length and whether Find keeps the chapter in the list. Pictures zqa_gdc_<lang>_<n>.png.
-- Puts back the Style and shuts the guide. grep "ZEDQA gdc".
local function say(s) print("ZEDQA gdc " .. tostring(s)) end
local G = ZeD.Guide
local St = ZeD.Settings
local core = getCore()
local lang = "?"
pcall(function() lang = tostring(Translator.getLanguage():name()) end)
local KEY = "UI_ZeD_GCh_zed_setup_Title"
local function shot(n) pcall(function() core:TakeFullScreenshot("zqa_gdc_" .. lang .. "_" .. n .. ".png") end); say("shot " .. n) end
local was = St.lookStyleOption and St.lookStyleOption:getValue()
local function style(v) pcall(function() St.lookStyleOption:setValue(v) end); pcall(function() ZeD.Safe.reread() end) end
local function shut()
    pcall(function() if ZeD.GuideBook and ZeD.GuideBook.isOpen(0) then ZeD.GuideBook.close(0) end end)
    pcall(function() local w = G.windows and G.windows[0]; if w and w:isVisible() then w:close() end end)
end
local function win() return G.windows and G.windows[0] end
local Q, qi, wait = {}, 0, 0
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
step(30, function()
    say("language " .. lang .. " | title: " .. tostring(getText(KEY)) .. " | text " .. string.len(tostring(getText("UI_ZeD_GCh_zed_setup_Text"))) .. " chars")
    pcall(function() if ZeD_CharacterWindow and ZeD_CharacterWindow.isOpen() then ZeD_CharacterWindow.toggleBothPaired(0) end end)
    pcall(function() Mouse.setCursorVisible(false) end)
    style(1)
end)
step(30, function() G.open(0, KEY) end)
step(90, function()
    local book = ZeD.GuideBook and ZeD.GuideBook.isOpen(0)
    say("Full: " .. (book and "the book" or "the window") .. " open on the chapter")
    shot("1_full")
end)
step(10, function() shut(); style(2) end)
step(30, function() G.open(0, KEY) end)
step(90, function()
    local w = win()
    say("Lite: the window " .. tostring(w and w:isVisible()) .. " | topic " .. tostring(w and w.byId and w.sel and w.byId[w.sel] and w.byId[w.sel].titleKey))
    shot("2_lite")
end)
step(10, function()
    local w = win()
    if w then w.find = "Lite"; w.listScroll = 0; pcall(function() w._findField.input:setText("Lite") end) end
end)
step(60, function()
    local w = win()
    local n, hit = 0, false
    pcall(function()
        for _, t in ipairs(w.flat or {}) do
            local hay = string.lower(tostring(getText(t.titleKey or "")) .. " " .. tostring(t.text and getText(t.text) or ""))
            if string.find(hay, "lite", 1, true) then n = n + 1; if t.titleKey == KEY then hit = true end end
        end
    end)
    say("Find \"Lite\": " .. n .. " topics hold the word; the ZeD setup chapter among them " .. tostring(hit))
    shot("3_find_lite")
end)
step(10, function()
    local w = win()
    if w then w.find = ""; pcall(function() w._findField.input:setText("") end) end
    shut()
    if was then style(was) end
    pcall(function() Mouse.setCursorVisible(true) end)
    say("put back: Style " .. tostring(St.lookStyleOption and St.lookStyleOption:getValue()) .. ", the guide shut")
    say("DONE")
end)
local function tick()
    if qi == 0 then qi, wait = 1, Q[1].n end
    wait = wait - 1
    if wait > 0 then return end
    local s = Q[qi]
    local ok, e = pcall(s.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(e)) end
    qi = qi + 1
    if not Q[qi] then Events.OnPreUIDraw.Remove(tick); return end
    wait = Q[qi].n
end
Events.OnPreUIDraw.Add(tick)   -- (every drawn frame: the guide pauses the game, and OnTick stops while paused)
say("start")
