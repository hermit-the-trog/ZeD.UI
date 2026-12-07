-- ZeDUI/tools/qa/perf_words_look.lua  (Dec 7 2026, QA; tag pwl): a look at ZeD setup's Performance mode row after
-- Build's 007608d94 changed its words to Off, Lighter, Lightest and its help line to "Less work for ZeD, more room for
-- the game." In game: the pause menu, Options, ZeD setup; the row in view and its help in the band (the window's
-- _cellRow, read only for the band); its three choices drawn as radio buttons in the row (not the drop-down ZeD
-- falls back to when the words do not fit), all inside the list; the same with the test language on (every ZeD phrase
-- stretched, in brackets: the row's name and the help line; the choices' words are made once at load and stay
-- plain, so each language's own words are measured against the row's space instead). Two pictures, pwl_<size>_plain.png and pwl_<size>_testlang.png. Nothing is picked or
-- applied; the test language is set back as found and Options left with Back. grep "ZEDQA pwl".
local TAG = "pwl"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local pass, fail = 0, 0
local function check(ok, what, detail)
    if ok then pass = pass + 1 else fail = fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
end
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
local SZ = (SW >= 3000) and "4k" or "deck"
local MM, St = ZeD.MainMenu, ZeD.Settings
local S = { step = "open", n = 0 }

local function menuUp()
    local up = false
    pcall(function() up = MainScreen.instance ~= nil and MainScreen.instance:isVisible() end)
    return up
end
local function toggleMenu() pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
local function win() return MM and MM.pauseOpts end
-- the Performance mode row's spec as drawn last frame (its place in the list, unscrolled)
local function perfSpec(w)
    for _, sp in ipairs((w and w._specs) or {}) do
        if sp.listRow and sp.rowRef and sp.rowRef.labelKey == "UI_ZeD_Settings_PerfMode" then return sp end
    end
    return nil
end
-- the row's radio cells as drawn last frame: the hit boxes named "...:seg<i>" inside the row's band
local function perfCells(w, sp)
    local ay = w:getAbsoluteY()
    local top = ay + w._list.y + sp.ry - w.scroll
    local cells = {}
    for _, h in ipairs(w._hits or {}) do
        local i = tostring(h.id):match(":seg(%d+)$")
        if i and h.y >= top - 1 and h.y < top + sp.rh then cells[tonumber(i)] = h end
    end
    return cells
end
local function look(word)
    local w = win()
    local sp = perfSpec(w)
    if not sp then check(false, word .. ": the Performance mode row is drawn"); return end
    local r = sp.rowRef
    local cells = perfCells(w, sp)
    local n = 0
    for _ in pairs(cells) do n = n + 1 end
    local listR = w:getAbsoluteX() + w._list.x + w._list.w
    local right = cells[3] and (cells[3].x + cells[3].w) or 0
    local words = {}
    for i = 1, #(r.control.options or {}) do
        local t = r.control.options[i]
        if type(t) == "table" then t = t[1] or t.text end
        words[#words + 1] = tostring(t)
    end
    check(n == 3 and cells[1] and cells[2] and cells[3] and true or false, word .. ": all three choices show in the row as buttons (not the drop-down)",
        n .. " cells; " .. table.concat(words, ", "))
    check(right > 0 and right <= listR, word .. ": the third choice ends inside the list", math.floor(right) .. " of " .. math.floor(listR))
    check(menuUp() and w:isVisible() and w._cellRow == r, word .. ": the row's help is the band's (the window up)")
end

-- each language's own three words (the game's UI_Off, ZeD's PerfLighter and PerfLightest; Latin and Cyrillic only:
-- the CJK, Thai and Arabic text draws in the game's own fonts for those languages, not measurable here), byte-escaped
-- (Kahlua reads ASCII source). Measured as ZeD_MainMenuOptions.lua's zedWidth measures a radio row, against the
-- row's control space cw as drawRows works it out: wider, and the row falls back to the drop-down.
local WORDS = {
    { "CA", "Apagat", "M\195\169s lleuger", "El m\195\169s lleuger" },
    { "CS", "Vypnuto", "Leh\196\141\195\173", "Nejleh\196\141\195\173" },
    { "DA", "Fra", "Lettere", "Lettest" },
    { "DE", "Aus", "Leichter", "Am leichtesten" },
    { "EN", "Off", "Lighter", "Lightest" },
    { "ES", "Apagada", "M\195\161s ligero", "Lo m\195\161s ligero" },
    { "ES_CL", "Desactivado", "M\195\161s ligero", "Lo m\195\161s ligero" },
    { "ES_MX", "Apagada", "M\195\161s ligero", "Lo m\195\161s ligero" },
    { "FI", "Pois", "Kevyempi", "Kevein" },
    { "FR", "D\195\169sactiv\195\169", "Plus l\195\169ger", "Le plus l\195\169ger" },
    { "HU", "Ki", "K\195\182nnyebb", "Legk\195\182nnyebb" },
    { "ID", "Off", "Lebih ringan", "Paling ringan" },
    { "IT", "Disattiva", "Pi\195\185 leggero", "Il pi\195\185 leggero" },
    { "NL", "Uit", "Lichter", "Lichtst" },
    { "NO", "Av", "Lettere", "Lettest" },
    { "PL", "Wy\197\130\196\133czony", "L\197\188ejszy", "Najl\197\188ejszy" },
    { "PT", "Desligado", "Mais leve", "O mais leve" },
    { "PTBR", "Desligado", "Mais leve", "O mais leve" },
    { "RO", "Oprit", "Mai u\200\153or", "Cel mai u\200\153or" },
    { "RU", "\208\146\209\139\208\186\208\187.", "\208\155\208\181\208\179\209\135\208\181", "\208\161\208\176\208\188\209\139\208\185 \208\187\209\145\208\179\208\186\208\184\208\185" },
    { "TR", "Kapal\196\177", "Daha hafif", "En hafif" },
    { "UA", "\208\146\208\184\208\188\208\186.", "\208\155\208\181\208\179\209\136\208\181", "\208\157\208\176\208\185\208\187\208\181\208\179\209\136\208\181" },
}
local function langFit()
    local w = win()
    local sp = perfSpec(w)
    if not sp then return end
    local cells = perfCells(w, sp)
    if not cells[1] then return end
    local T = ZeD.T
    local f2 = T.fontF2
    local rs = ZeD.Atoms.radioSize()
    local cx0 = cells[1].x + T.px(2) - w:getAbsoluteX()
    local cw = w._list.x + w._list.w - T.px(2) - T.sp.scrollbarW - T.px(10) - cx0
    local over, most, mostL = {}, 0, ""
    for _, L in ipairs(WORDS) do
        local need = 2 * T.px(18)
        for i = 2, 4 do need = need + rs + T.px(6) + MM.textW(f2, L[i]) end
        if need > most then most, mostL = need, L[1] end
        if need > cw then over[#over + 1] = L[1] .. " " .. need end
    end
    check(#over == 0, "every Latin and Cyrillic language's three words fit the row as buttons (no drop-down)",
        "room " .. cw .. ", the widest " .. mostL .. " " .. most .. ((#over > 0) and ("; over: " .. table.concat(over, ", ")) or ""))
end

local function tick()
    S.n = S.n + 1
    local w = win()
    if S.step == "open" then
        S.menuWas = menuUp()
        if not S.menuWas then toggleMenu() end
        S.step, S.n = "menu", 0
    elseif S.step == "menu" then
        if menuUp() and w ~= nil then
            pcall(MM.openOptions)
            S.step, S.n = "opts", 0
        elseif S.n > 400 then check(false, "the pause menu opens"); S.step, S.n = "end", 0 end
    elseif S.step == "opts" then
        if w and w:isVisible() then
            for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
            w.scroll = 0
            S.step, S.n = "find", 0
        elseif S.n > 300 then check(false, "Options opens from the pause menu"); S.step, S.n = "end", 0 end
    elseif S.step == "find" and S.n == 10 then
        -- the row in the Look group; folded away, Find "Performance" brings it up
        if not perfSpec(w) then
            S.found = true
            pcall(function() w.find:setText(ZeD.tr("UI_ZeD_Settings_PerfMode")) end)
            say("note: the row was not drawn on ZeD setup's first view; Find shows it")
        end
        S.step, S.n = "place", 0
    elseif S.step == "place" and S.n == 6 then
        local sp = perfSpec(w)
        if not sp then check(false, "the Performance mode row is on ZeD setup"); S.step, S.n = "close", 0; return end
        w.scroll = math.max(0, sp.ry - math.floor(w._list.h * 0.25))
        w._cellRow = sp.rowRef
        local tip = ZeD.tr("UI_ZeD_Settings_PerfModeTip")
        check(ZeD.tr("UI_ZeD_Settings_PerfLighter") == "Lighter" and ZeD.tr("UI_ZeD_Settings_PerfLightest") == "Lightest",
            "the words are Lighter and Lightest", ZeD.tr("UI_ZeD_Settings_PerfLighter") .. ", " .. ZeD.tr("UI_ZeD_Settings_PerfLightest"))
        check(tip:sub(1, 33) == "Less work for ZeD, more room for " and not tip:lower():find("slow", 1, true),
            "the help line starts \"Less work for ZeD, more room for the game.\" and calls nothing slow", tip)
        S.step, S.n = "plain", 0
    elseif S.step == "plain" and S.n == 12 then
        look("English")
        local okL, eL = pcall(langFit)
        if not okL then check(false, "the languages' words measured", tostring(eL)) end
        pcall(function() getCore():TakeFullScreenshot("pwl_" .. SZ .. "_plain.png") end)
        say("shot pwl_" .. SZ .. "_plain")
        S.step, S.n = "tl", 0
    elseif S.step == "tl" and S.n == 30 then
        local o = St and St.testLanguageOption
        if not o then check(false, "ZeD's settings have the test language option"); S.step, S.n = "close", 0; return end
        S.tl0 = o:getValue()
        o:setValue(2)
        S.step, S.n = "tlwait", 0
    elseif S.step == "tlwait" then
        local t = ZeD.tr("UI_ZeD_Settings_PerfLightest")
        if type(t) == "string" and t:sub(1, 1) == "[" and S.n >= 10 then
            S.step, S.n = "tllook", 0
        elseif S.n > 120 then check(false, "the test language comes on", tostring(t)); S.step, S.n = "tlback", 0 end
    elseif S.step == "tllook" and S.n == 6 then
        say("test language: " .. ZeD.tr("UI_ZeD_Settings_PerfLighter") .. ", " .. ZeD.tr("UI_ZeD_Settings_PerfLightest"))
        look("Test language")
        pcall(function() getCore():TakeFullScreenshot("pwl_" .. SZ .. "_testlang.png") end)
        say("shot pwl_" .. SZ .. "_testlang")
        S.step, S.n = "tlback", 0
    elseif S.step == "tlback" and S.n == 30 then
        pcall(function() St.testLanguageOption:setValue(S.tl0 or 1) end)
        S.step, S.n = "close", 0
    elseif S.step == "close" and S.n == 10 then
        local plain = ZeD.tr("UI_ZeD_Settings_PerfLightest")
        if S.tl0 then check(St.testLanguageOption:getValue() == S.tl0, "the test language is back as found", tostring(St.testLanguageOption:getValue()) .. ", " .. tostring(plain)) end
        if w then
            w._cellRow = nil
            if S.found then pcall(function() w.find:setText("") end) end
            pcall(function() w:back() end)
            if w.confirm then pcall(function() w:discard() end) end
        end
        S.step, S.n = "menuoff", 0
    elseif S.step == "menuoff" and S.n == 10 then
        if not S.menuWas and menuUp() then toggleMenu() end
        S.step, S.n = "end", 0
    elseif S.step == "end" and S.n == 20 then
        check(S.menuWas or not menuUp(), "the pause menu is shut again")
        say("end: " .. pass .. " pass, " .. fail .. " fail")
        say((fail == 0) and ("VERDICT PASS " .. pass) or ("VERDICT FAIL " .. fail))
        S.step, S.n = "done", 0
    elseif S.step == "done" and S.n == 4 then
        Events.OnRenderTick.Remove(tick)
        say("DONE")
    end
end
Events.OnRenderTick.Add(tick)
