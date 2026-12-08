-- ZeDUI/tools/qa/mo303_check.lua  (Dec 7 2026, QA; tag mo303, or mo303b with Better Mod Experience on)
-- MAIN MENU ONLY, pushed through the QA bridge by zedqa_menu_mods_run.ps1. Punch 303 checked in the game:
-- Options > Mods as one page per mod (Build 9dd208e5e). Mods on for the run (mo303_mods.txt): Auto All (91
-- settings, a long name), Smoking Sounds Overhaul (drop-downs, sliders, a text entry, ticks), Loot Tracker
-- (a color, a key), Has Been Read (multi-ticks), Combat Text (a color, sliders); mo303b_mods.txt adds Better Mod
-- Experience.
--   1 page list   Mods a heading with its count, each mod a page with its settings counted (against the mod's own
--                 PZAPI list), ZeD's own section left out, the heading never selected or clicked, a long name cut
--   2 radio       2 to 4 choices drawn as radio buttons; a click, A on the row, left and right; the mod's Apply,
--                 reopen, the value held (in the option and in ModOptions.ini)
--   3 Defaults    three mods: changed, Apply, reopen, Defaults, Apply, reopen: back to the mod's own defaults, the
--                 other mods untouched
--   4 LB/RB       the whole list both ways, the heading passed over, wrapping
--   5 Find        words found in several mods, grouped under each mod's name
--   6 frames      frame time on a mod's page, Auto All's page and the one-page Mods (as it was before punch 303,
--                 the window's modPages stubbed to nil for that measure only), ZeD setup for reference
--   7 looks       Dark, Light and High contrast: the page list and a radio page, mouse and pad, a picture each
-- "Apply" here is the game's own Apply cut to the mod options (each mod option's GameOption apply, each mod's
-- onApply, PZAPI.ModOptions:save): the window's full Apply re-sets the display (MainOptions:apply), which a QA
-- script must never touch (as mu_opt.lua). The runner puts ModOptions.ini back after the run.
local function modOn(id)
    local on = false
    pcall(function()
        local l = getActivatedMods()
        for i = 0, l:size() - 1 do if (tostring(l:get(i)):gsub("^\\", "")) == id then on = true end end
    end)
    return on
end
local TAG = modOn("BetterModExperience") and "mo303b" or "mo303"
local MM = ZeD and ZeD.MainMenu
local St = ZeD and ZeD.Settings
local G = MM and MM.optionGroups
local S = { pass = 0, fail = 0, skips = 0, stages = {}, si = 1, start = getTimestampMs() }
local keep = {}
local K = {}

local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function skip(what, why) S.skips = S.skips + 1; say("SKIP " .. what .. " | " .. tostring(why)) end
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, maxMs, fn) S.stages[#S.stages + 1] = { ms = maxMs, cond = cond, fn = fn } end

-- ---- small things
function K.W() return MM.root and MM.root.optsWin end
function K.mo() local m = MainScreen and MainScreen.instance; return m and m.mainOptions end
function K.errs() local n = nil; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
function K.errCheck(label)
    local n = K.errs()
    if n == nil or keep.errs == nil then keep.errs = n; return end
    check(n - keep.errs == 0, label .. ": no new Lua error", (n ~= keep.errs) and ((n - keep.errs) .. " new") or nil)
    keep.errs = n
end
function K.shot(n) pcall(function() getCore():TakeFullScreenshot(TAG .. "_" .. n .. ".png") end); say("shot " .. TAG .. "_" .. n .. ".png") end
function K.short(list)
    local out = {}
    for i, s in ipairs(list or {}) do if i <= 6 then out[#out + 1] = tostring(s) end end
    if #(list or {}) > 6 then out[#out + 1] = "(+" .. (#list - 6) .. " more)" end
    return table.concat(out, "; ")
end
function K.pages(w) local ok, p = pcall(function() return w:pages() end); return (ok and p) or {} end
function K.headIdx(w) for i, p in ipairs(K.pages(w)) do if p.heading then return i, p end end; return nil end
function K.modPage(w, id)
    for i, p in ipairs(K.pages(w)) do if p.sub and p.mod and p.mod.id == id then return p, i end end
    return nil
end
function K.toIdx(w, i)
    w.pageIdx = i; w.scroll = 0; w.focusId = nil
    pcall(function() w.find:setText("") end)
end
function K.toMod(w, id) local p, i = K.modPage(w, id); if i then K.toIdx(w, i) end; return p end
function K.rows(w, p) local ok, r = pcall(function() return w:rowsFor(p) end); return (ok and r) or {} end
function K.hit(w, id) for _, h in ipairs((w and w._hits) or {}) do if h.id == id then return h end end; return nil end
function K.spec(w, id) for _, s in ipairs((w and w._specs) or {}) do if s.id == id then return s end end; return nil end
function K.specOfRow(w, r) for _, s in ipairs((w and w._specs) or {}) do if s.rowRef == r or (s.rowRef and r and r.control and s.rowRef.control == r.control) then return s end end; return nil end
function K.isSetting(r) return r.kind ~= "header" and r.kind ~= "note" and r.kind ~= "desc" end
-- the mod's own PZAPI options that are settings (what the game draws a control for)
local SETTING = { tickbox = true, multipletickbox = true, combobox = true, slider = true, textentry = true, colorpicker = true, keybind = true, button = true }
function K.apiCount(id)
    local o = PZAPI.ModOptions.Dict[id]
    local n = 0
    for _, opt in ipairs((o and o.data) or {}) do if SETTING[opt.type] then n = n + 1 end end
    return n
end
-- an option's stored value as one string (to compare)
function K.optVal(opt)
    local t = opt.type
    if t == "multipletickbox" then
        local s = {}
        for i, v in ipairs(opt.values or {}) do s[i] = tostring(v.value) end
        return table.concat(s, ",")
    elseif t == "combobox" then return tostring(opt.selected)
    elseif t == "colorpicker" then local c = opt.color or {}; return string.format("%.3f,%.3f,%.3f", c.r or -1, c.g or -1, c.b or -1)
    elseif t == "keybind" then return tostring(opt.key)
    elseif t == "textentry" then return tostring(opt.value or "")   -- (the game reads an empty text back as nil: the same)
    end
    return tostring(opt.value)
end
function K.defVal(opt)
    local d, t = opt.zedDef, opt.type
    if d == nil then return nil end
    if t == "multipletickbox" then
        local s = {}
        for i, v in ipairs(d) do s[i] = tostring(v) end
        return table.concat(s, ",")
    elseif t == "colorpicker" then return string.format("%.3f,%.3f,%.3f", d.r or -1, d.g or -1, d.b or -1)
    end
    return tostring(d)
end
function K.snapMods(except)
    local t = {}
    for _, o in ipairs(PZAPI.ModOptions.Data or {}) do
        if o.modOptionsID ~= except and o.modOptionsID ~= "ZeD_UI" then
            for _, opt in ipairs(o.data or {}) do
                if SETTING[opt.type] and opt.type ~= "button" then t[o.modOptionsID .. "." .. tostring(opt.id)] = K.optVal(opt) end
            end
        end
    end
    return t
end
function K.diffSnap(a, b)
    local bad = {}
    for k, v in pairs(a) do if b[k] ~= v then bad[#bad + 1] = k .. " " .. tostring(v) .. " -> " .. tostring(b[k]) end end
    return bad
end
-- the game's Apply cut to the mod options (see the head of this file)
function K.applyMods(w)
    local o = K.mo()
    if not o then error("no MainOptions") end
    for _, gopt in ipairs((o.gameOptions and o.gameOptions.options) or {}) do
        local nm = tostring(gopt.name or "")
        local mid = nm:match("^([^%.]+)%.")
        if mid and mid ~= "ZeD_UI" and PZAPI.ModOptions.Dict[mid] then gopt:apply() end
    end
    for _, options in ipairs(PZAPI.ModOptions.Data or {}) do
        if options.modOptionsID ~= "ZeD_UI" and options.apply then options:apply() end
    end
    PZAPI.ModOptions:save()
    o.gameOptions.changed = false
    w._groupCache, w._cache = nil, nil
    w:snapshot()
end
-- close the window, read ModOptions.ini again as the game does, open it again
function K.reopen1(w) w:back() end
function K.reopen2() PZAPI.ModOptions:load(); MM.openOptions() end
function K.iniHas(line)
    local r = getFileReader("ModOptions.ini", false)
    if not r then return false end
    local found = false
    while true do
        local l = r:readLine()
        if l == nil then break end
        if l == line then found = true end
    end
    r:close()
    return found
end
function K.setTheme(key)
    local idx = 1
    for i, k in ipairs(St.baseKeys or {}) do if k == key then idx = i end end
    local o = St.opts and St.opts.dict and St.opts.dict.baseTheme
    if not o then o = PZAPI.ModOptions:getOptions("ZeD_UI").dict.baseTheme end
    o:setValue(idx)
    St.applyThemeNow()
end

local MODS = { "AutoAll", "SmokingSoundsOverhaul", "LootTracker", "P4HasBeenRead", "CombatTextHpOptionID" }

-- =========================================================================================================
-- 0 open Options
after(500, function()
    keep.errs0 = K.errs(); keep.errs = keep.errs0
    keep.theme0 = ZeD.currentBase
    note("mods active: " .. tostring(getActivatedMods and getActivatedMods():toString()))
    note("theme on start: " .. tostring(keep.theme0))
    MM.openOptions()
end)
waitFor(function() local w = K.W(); return MM.view == "options" and w and w:isVisible() end, 8000, function(met)
    check(met, "Options opened at the main menu", tostring(MM.view))
end)

-- 1 the page list
after(300, function()
    local w = K.W()
    local pages = K.pages(w)
    local hi, hp = K.headIdx(w)
    check(hi ~= nil, "Mods is a heading in the page list", hi and ("at " .. hi) or "no heading: one Mods page")
    if not hi then return end
    local subs, names, bad = {}, {}, {}
    for i, p in ipairs(pages) do
        if p.sub then
            subs[#subs + 1] = p
            names[#names + 1] = tostring(p.mod.id) .. "=" .. tostring(p.count)
            if i < hi then bad[#bad + 1] = tostring(p.title) .. " above the heading" end
            local want = K.apiCount(p.mod.id)
            if p.count ~= want then bad[#bad + 1] = tostring(p.mod.id) .. " counts " .. tostring(p.count) .. ", the mod has " .. want end
            if p.mod.id == "ZeD_UI" then bad[#bad + 1] = "ZeD's own section has a page" end
            for _, r in ipairs(p.mod.rows or {}) do
                if r.onFold then bad[#bad + 1] = tostring(p.mod.id) .. " has a fold row (Better Mod Experience)"; break end
            end
        end
    end
    note("mod pages: " .. table.concat(names, ", "))
    check(hp.count == #subs, "the heading's count is the number of mod pages", tostring(hp.count) .. " for " .. #subs)
    local missing = {}
    for _, id in ipairs(MODS) do if not K.modPage(w, id) then missing[#missing + 1] = id end end
    check(#missing == 0, "each test mod with settings has its own page", K.short(missing))
    check(#bad == 0, "every mod page lists all of its settings (against the mod's own list), none folded", K.short(bad))
    keep.hi = hi
    -- the heading is never selected: put on it, the next frame moves to the first mod
    w.pageIdx = hi
end)
after(200, function()
    local w = K.W()
    check(w.pageIdx == keep.hi + 1, "the heading selected by hand moves on to its first mod", "pageIdx " .. tostring(w.pageIdx))
    check(K.hit(w, w.kind .. ":page:" .. keep.hi) == nil, "the heading takes no click", w.kind .. ":page:" .. keep.hi)
    local h = K.hit(w, w.kind .. ":page:" .. (keep.hi + 1))
    check(h ~= nil and h.fn ~= nil, "the first mod's row takes a click")
    -- the long name: Auto All's page row, words caught as drawn
    K.toMod(w, "AutoAll")
    keep.drawn = {}
    keep.drawText0 = w.drawText
    w.drawText = function(self, s, ...) keep.drawn[#keep.drawn + 1] = tostring(s); return keep.drawText0(self, s, ...) end
end)
after(150, function()
    local w = K.W()
    w.drawText = keep.drawText0
    -- each mod's name in the page list: drawn whole, or cut (and then only where it is longer than the row)
    local drawnSet = {}
    for _, s in ipairs(keep.drawn or {}) do drawnSet[s] = true end
    local cut, whole, missing = {}, 0, {}
    for _, p in ipairs(K.pages(w)) do
        if p.sub then
            local full = tostring(p.title)
            if drawnSet[full] then whole = whole + 1
            else
                -- a cut name ends in dots ("..." or the one-character ellipsis) after the start of the full name
                local got = nil
                local ell = string.char(226, 128, 166)
                for _, s in ipairs(keep.drawn or {}) do
                    local head = nil
                    if s:sub(-3) == "..." then head = s:sub(1, -4) elseif s:sub(-3) == ell then head = s:sub(1, -4) end
                    if head and #head >= 4 and full:sub(1, #head) == head then got = s end
                end
                if got then cut[#cut + 1] = full .. " -> " .. got else missing[#missing + 1] = full end
            end
        end
    end
    note("page list names: " .. whole .. " whole, cut: " .. (#cut > 0 and table.concat(cut, " | ") or "none"))
    check(#missing == 0, "every mod's name is in the page list, whole or cut to fit", K.short(missing))
    if #cut == 0 then skip("a long mod name cut to fit", "no mod name here is longer than its row") end
    K.errCheck("the page list")
    K.shot("pagelist")
end)

-- 2 radio buttons on Auto All's page (first scrolled to the first radio row: the page is longer than the window)
after(300, function()
    local w = K.W()
    local p = K.modPage(w, "AutoAll")
    for _, r in ipairs(K.rows(w, p)) do
        if r.zedFit then
            local s = K.specOfRow(w, r)
            if s and s.ry then w.scroll = math.max(0, s.ry - ZeD.T.px(60)) end
            break
        end
    end
end)
after(300, function()
    local w = K.W()
    local p = K.modPage(w, "AutoAll")
    local rows = K.rows(w, p)
    local fit, wide, drawn = 0, 0, 0
    keep.radio = nil
    for i, r in ipairs(rows) do
        local n = (r.kind == "combo" and r.control and r.control.options) and #r.control.options or 0
        if r.zedFit then
            fit = fit + 1
            if K.hit(w, w.kind .. ":r" .. i .. ":seg1") then
                drawn = drawn + 1
                if not keep.radio and n >= 3 then keep.radio, keep.radioI = r, i end
            end
        elseif n >= 2 and n <= 4 then wide = wide + 1 end
    end
    if not keep.radio then
        for i, r in ipairs(rows) do if r.zedFit and K.hit(w, w.kind .. ":r" .. i .. ":seg1") then keep.radio, keep.radioI = r, i; break end end
    end
    note("Auto All: " .. fit .. " drop-downs of 2 to 4 choices marked radio, " .. drawn .. " of them on screen as radio buttons now, " .. wide .. " of 2 to 4 left a drop-down")
    check(fit > 0 and drawn > 0, "drop-downs of 2 to 4 choices draw as radio buttons", fit .. " marked, " .. drawn .. " drawn")
    if not keep.radio then return end
    local c = keep.radio.control
    keep.rN = #c.options
    keep.rS0 = c.selected or 1
    keep.rOpt = nil
    for _, e in ipairs(p.mod.opts or {}) do if e.r == keep.radio then keep.rOpt = e.o end end
    note("radio row: " .. tostring(keep.radio.label) .. ", " .. keep.rN .. " choices, on " .. keep.rS0 .. ", default " .. tostring(keep.rOpt and keep.rOpt.zedDef))
    -- a click on another choice
    keep.rK = (keep.rS0 == keep.rN) and 1 or (keep.rS0 + 1)
    local h = K.hit(w, w.kind .. ":r" .. keep.radioI .. ":seg" .. keep.rK)
    check(h ~= nil and h.fn ~= nil, "each choice is a button of its own", "seg" .. keep.rK)
    if h and h.fn then h.fn() end
end)
after(200, function()
    local w = K.W()
    if not keep.radio then return end
    local c = keep.radio.control
    local p = K.modPage(w, "AutoAll")
    check(c.selected == keep.rK, "a click on a radio button picks it", tostring(c.selected))
    check(w:isChanged(keep.radio) and w:modChanged(p.mod), "the row and the mod's page show the change", tostring(w:isChanged(keep.radio)))
    K.shot("radio_mouse")
    -- the pad: A on the row steps to the next choice, left and right nudge
    MM.forceGamepad = true
end)
after(200, function()
    local w = K.W()
    if not keep.radio then return end
    local c = keep.radio.control
    local s = K.specOfRow(w, keep.radio)
    check(s ~= nil, "the radio row is a stop for the pad")
    if not s then return end
    w.focusId = s.id
    local a0 = c.selected
    w:joyA()
    local want = (a0 >= keep.rN) and 1 or (a0 + 1)
    check(c.selected == want, "A on a radio row steps to the next choice (wrapping)", a0 .. " -> " .. tostring(c.selected))
    w:joyDir("left")
    local l1 = c.selected
    check(l1 == math.max(1, want - 1), "left steps back one", want .. " -> " .. tostring(l1))
    w:joyDir("right")
    check(c.selected == math.min(keep.rN, l1 + 1), "right steps on one", l1 .. " -> " .. tostring(c.selected))
    check(w.focusId == s.id, "left and right stay on the row", tostring(w.focusId))
    -- leave it on a choice off the mod's default for the Apply
    local d = keep.rOpt and keep.rOpt.zedDef or keep.rS0
    keep.rKeep = (d == keep.rN) and 1 or (d + 1)
    while c.selected ~= keep.rKeep do w:joyDir(c.selected < keep.rKeep and "right" or "left") end
end)
after(250, function()
    K.shot("radio_pad")
    MM.forceGamepad = nil
    local w = K.W()
    if not keep.radio then return end
    local ok, e = pcall(K.applyMods, w)
    check(ok, "Apply (the mod options)", e)
    keep.rLine = "combobox|AutoAll|" .. tostring(keep.rOpt and keep.rOpt.id) .. "|" .. keep.rKeep
    check(K.iniHas(keep.rLine), "ModOptions.ini holds the pick", keep.rLine)
    K.reopen1(w)
end)
after(400, function() K.reopen2() end)
waitFor(function() local w = K.W(); return MM.view == "options" and w and w:isVisible() end, 6000, function() end)
after(300, function()
    local w = K.W()
    if not keep.radio then return end
    K.toMod(w, "AutoAll")
    check(keep.radio.control.selected == keep.rKeep and keep.rOpt and keep.rOpt.selected == keep.rKeep,
        "reopened, the radio pick held", tostring(keep.radio.control.selected) .. " (want " .. keep.rKeep .. ")")
    K.errCheck("the radio buttons")
end)

-- 3 a mod's Defaults, on three mods
local function firstOf(p, kind)
    for _, e in ipairs(p.mod.opts or {}) do
        if e.o.type == kind and not (e.o.element and e.o.element.disabled) and e.o.zedDef ~= nil then return e end
    end
    return nil
end
local function changeOne(w, e)
    local o, el = e.o, e.o.element
    local t = o.type
    if t == "tickbox" then
        local v = not (el.selected and el.selected[1] == true)
        el.selected[1] = v
        if el.changeOptionMethod then el.changeOptionMethod(el.changeOptionTarget, 1, v, el.changeOptionArgs and el.changeOptionArgs[1], el.changeOptionArgs and el.changeOptionArgs[2], el) end
        K.mo().gameOptions:onChange(e.r.opt)
    elseif t == "multipletickbox" then
        local v = not (el.selected and el.selected[1] == true)
        el.selected[1] = v
        if el.changeOptionMethod then el.changeOptionMethod(el.changeOptionTarget, 1, v, el.changeOptionArgs and el.changeOptionArgs[1], el.changeOptionArgs and el.changeOptionArgs[2], el) end
        K.mo().gameOptions:onChange(e.r.opt)
    elseif t == "combobox" then
        local n = #(el.options or {})
        el.selected = ((el.selected or 1) >= n) and 1 or ((el.selected or 1) + 1)
        if el.onChange then el.onChange(el.target, el, el.onChangeArgs and el.onChangeArgs[1], el.onChangeArgs and el.onChangeArgs[2]) end
        K.mo().gameOptions:onChange(e.r.opt)
    elseif t == "slider" then
        local v = el:getCurrentValue()
        local nv = (v + (o.step or 1) <= (o.max or v)) and (v + (o.step or 1)) or (v - (o.step or 1))
        el:setCurrentValue(nv)
        K.mo().gameOptions:onChange(e.r.opt)
    elseif t == "textentry" then
        el:setText(tostring(el:getText() or "") .. "qa")
        if el.onTextChange then el.onTextChange(el) end
        K.mo().gameOptions:onChange(e.r.opt)
    elseif t == "colorpicker" then
        local c = el.backgroundColor
        c.r, c.g, c.b = 0.2, 0.6, 0.4
        if (o.zedDef.r == 0.2) then c.r = 0.8 end
        K.mo().gameOptions:onChange(e.r.opt)
    end
end
local DEF_MODS = { "SmokingSoundsOverhaul", "LootTracker", "P4HasBeenRead" }
for _, mid in ipairs(DEF_MODS) do
    after(300, function()
        local w = K.W()
        local p = K.toMod(w, mid)
        keep.dm = nil
        if not p then check(false, mid .. ": its page for Defaults"); return end
        keep.dm = { id = mid, ch = {} }
        for _, kind in ipairs({ "tickbox", "multipletickbox", "combobox", "slider", "textentry", "colorpicker" }) do
            local e = firstOf(p, kind)
            if e then
                local ok, err = pcall(changeOne, w, e)
                if ok then keep.dm.ch[#keep.dm.ch + 1] = e else check(false, mid .. ": change a " .. kind, err) end
            end
        end
        local kinds = {}
        for _, e in ipairs(keep.dm.ch) do kinds[#kinds + 1] = e.o.type .. " " .. tostring(e.o.id) end
        note(mid .. ": changed " .. table.concat(kinds, ", "))
    end)
    after(200, function()
        local w = K.W()
        if not keep.dm then return end
        local p = K.modPage(w, mid)
        local d = K.spec(w, "defaults")
        check(d ~= nil and not d.disabled, mid .. ": the band's Defaults is live once a setting is off its default", d and tostring(d.disabled) or "no Defaults")
        local ok, e = pcall(K.applyMods, w)
        check(ok, mid .. ": Apply", e)
        local off = {}
        for _, c in ipairs(keep.dm.ch) do if K.optVal(c.o) == K.defVal(c.o) then off[#off + 1] = tostring(c.o.id) end end
        check(#off == 0, mid .. ": the changes were applied (off their defaults)", K.short(off))
        keep.others = K.snapMods(mid)
        K.reopen1(w)
    end)
    after(400, function() K.reopen2() end)
    waitFor(function() local w = K.W(); return MM.view == "options" and w and w:isVisible() end, 6000, function() end)
    after(300, function()
        local w = K.W()
        if not keep.dm then return end
        local p = K.toMod(w, mid)
        local lost = {}
        for _, c in ipairs(keep.dm.ch) do if K.optVal(c.o) == K.defVal(c.o) then lost[#lost + 1] = tostring(c.o.id) end end
        check(#lost == 0, mid .. ": reopened, the changes held", K.short(lost))
    end)
    after(200, function()
        local w = K.W()
        if not keep.dm then return end
        local d = K.spec(w, "defaults")
        check(d ~= nil and not d.disabled and d.fn ~= nil, mid .. ": Defaults is live on the reopened page")
        if d and d.fn then d.fn() end
    end)
    after(200, function()
        local w = K.W()
        if not keep.dm then return end
        local p = K.modPage(w, mid)
        local d = K.spec(w, "defaults")
        check(d ~= nil and d.disabled, mid .. ": after Defaults the button greys (the mod at its defaults)", d and tostring(d.disabled))
        check(w:anyChanged(), mid .. ": the put-back waits for Apply (the window shows a change)")
        K.shot("defaults_" .. mid)
        local ok, e = pcall(K.applyMods, w)
        check(ok, mid .. ": Apply after Defaults", e)
        K.reopen1(w)
    end)
    after(400, function() K.reopen2() end)
    waitFor(function() local w = K.W(); return MM.view == "options" and w and w:isVisible() end, 6000, function() end)
    after(300, function()
        local w = K.W()
        if not keep.dm then return end
        K.toMod(w, mid)
        local bad = {}
        local p = K.modPage(w, mid)
        for _, e in ipairs((p and p.mod.opts) or {}) do
            local o = e.o
            if o.type ~= "keybind" and o.type ~= "button" and o.zedDef ~= nil and not (o.element and o.element.disabled) then
                if K.optVal(o) ~= K.defVal(o) then bad[#bad + 1] = tostring(o.id) .. " " .. K.optVal(o) .. " (default " .. tostring(K.defVal(o)) .. ")" end
            end
        end
        check(#bad == 0, mid .. ": reopened, every setting is at the mod's own default", K.short(bad))
        local moved = K.diffSnap(keep.others or {}, K.snapMods(mid))
        check(#moved == 0, mid .. ": the other mods' settings untouched", K.short(moved))
        K.errCheck(mid .. "'s Defaults")
    end)
end
after(100, function()
    if keep.rOpt then check(keep.rOpt.selected == keep.rKeep, "Auto All's radio pick still held after three other mods' Defaults", tostring(keep.rOpt.selected)) end
end)

-- 4 LB/RB through the whole list, both ways
after(300, function()
    local w = K.W()
    local pages = K.pages(w)
    local want = {}
    for i, p in ipairs(pages) do if not p.heading then want[#want + 1] = i end end
    MM.forceGamepad = true
    for _, dir in ipairs({ 1, -1 }) do
        K.toIdx(w, want[1])
        local seq, onHead = { w.pageIdx }, 0
        for _ = 1, #want do
            w:joyBumper(dir)
            seq[#seq + 1] = w.pageIdx
            if pages[w.pageIdx] and pages[w.pageIdx].heading then onHead = onHead + 1 end
        end
        local exp = { want[1] }
        if dir == 1 then for i = 2, #want do exp[#exp + 1] = want[i] end
        else for i = #want, 2, -1 do exp[#exp + 1] = want[i] end end
        exp[#exp + 1] = want[1]
        local same = #seq == #exp
        for i = 1, #exp do if seq[i] ~= exp[i] then same = false end end
        check(same and onHead == 0, (dir == 1 and "RB" or "LB") .. " walks every page once, passes the heading and wraps round",
            table.concat(seq, ",") .. ((not same) and (" want " .. table.concat(exp, ",")) or ""))
    end
    MM.forceGamepad = nil
end)

-- 5 Find across the mods
after(300, function()
    local w = K.W()
    local words = { "enable", "show", "sound", "color", "volume", "text", "key", "auto" }
    keep.q = nil
    for _, q in ipairs(words) do
        local n = 0
        for _, p in ipairs(K.pages(w)) do
            if p.sub then
                for _, r in ipairs(p.mod.rows or {}) do
                    if K.isSetting(r) and string.find(string.lower(tostring(r.label or "")), q, 1, true) then n = n + 1; break end
                end
            end
        end
        if n >= 2 then keep.q = q; break end
    end
    if not keep.q then skip("Find across mods", "no word found in two mods' labels"); return end
    K.toMod(w, "AutoAll")
    w.find:setText(keep.q)
end)
after(250, function()
    local w = K.W()
    if not keep.q then return end
    local fc = w._findCache
    local rows = (fc and fc.rows) or {}
    local subOf = {}
    for _, p in ipairs(K.pages(w)) do if p.sub then for _, r in ipairs(p.mod.rows or {}) do subOf[r] = p.title end end end
    local heads, cur, bad, modHeads = {}, nil, {}, 0
    for _, r in ipairs(rows) do
        if r.kind == "header" then
            cur = r.text; heads[#heads + 1] = tostring(r.text)
        elseif subOf[r] then
            if subOf[r] ~= cur then bad[#bad + 1] = tostring(r.label) .. " under " .. tostring(cur) .. " (its mod: " .. tostring(subOf[r]) .. ")" end
        end
    end
    local hi, hp = K.headIdx(w)
    for _, h in ipairs(heads) do
        if hp and h == hp.title then bad[#bad + 1] = "a Mods heading in the hits" end
        for _, p in ipairs(K.pages(w)) do if p.sub and p.title == h then modHeads = modHeads + 1 end end
    end
    note("Find '" .. keep.q .. "': " .. #rows .. " rows under " .. table.concat(heads, " / "))
    check(modHeads >= 2 and #bad == 0, "Find '" .. keep.q .. "' groups the hits under each mod's own name", modHeads .. " mod headings; " .. K.short(bad))
    K.shot("find")
end)
after(200, function() local w = K.W(); w.find:setText(""); K.errCheck("Find") end)

-- 6 frame times
local function measure(label, setup, secs)
    after(400, function() pcall(setup, K.W()); keep.fm = { n = 0, at = nil, worst = 0, t0 = nil } end)
    waitFor(function()
        local now = getTimestampMs()
        local f = keep.fm
        if f.at then
            local d = now - f.at
            f.n = f.n + 1
            f.sum = (f.sum or 0) + d
            if d > f.worst then f.worst = d end
        else f.t0 = now end
        f.at = now
        return now - f.t0 >= secs * 1000
    end, secs * 1000 + 3000, function()
        local f = keep.fm
        local avg = (f.n > 0) and (f.sum / f.n) or 0
        say(string.format("FRAME|%s|frames=%d|avgMs=%.1f|worst=%d", label, f.n, avg, f.worst))
        keep.frames = keep.frames or {}
        keep.frames[label] = avg
    end)
end
measure("zed_setup", function(w) K.toIdx(w, 1) end, 4)
measure("mod_page_smoking", function(w) K.toMod(w, "SmokingSoundsOverhaul") end, 4)
measure("mod_page_autoall", function(w) K.toMod(w, "AutoAll") end, 4)
measure("one_page_mods_before_303", function(w)
    w.modPages = function() return nil end
    w._groupCache, w._cache = nil, nil
    for i, p in ipairs(K.pages(w)) do if p.raw == "mods" then K.toIdx(w, i) end end
end, 4)
after(200, function()
    local w = K.W()
    w.modPages = nil
    w._groupCache, w._cache = nil, nil
    local f = keep.frames or {}
    check(f.mod_page_autoall and f.one_page_mods_before_303 and f.mod_page_autoall <= f.one_page_mods_before_303 + 2, "a mod's page draws no slower than the one long Mods page did",
        string.format("Auto All page %.1f ms, one Mods page %.1f ms, ZeD setup %.1f ms", f.mod_page_autoall or -1, f.one_page_mods_before_303 or -1, f.zed_setup or -1))
    check(K.headIdx(w) ~= nil, "the window back to one page per mod after the measure")
end)

-- 7 the three looks: page list (mouse) and a radio page (pad) in each
for _, th in ipairs({ "light", "hicon", "dark" }) do
    after(400, function()
        local ok, e = pcall(K.setTheme, th)
        check(ok and ZeD.currentBase == th, "the look set to " .. th, e or ZeD.currentBase)
        local w = K.W()
        K.toMod(w, "AutoAll")
    end)
    after(300, function() local w = K.W(); local s = keep.radio and K.specOfRow(w, keep.radio); if s and s.ry then w.scroll = math.max(0, s.ry - ZeD.T.px(60)) end end)
    after(600, function() K.shot(th .. "_pagelist_mouse") end)
    after(1800, function()
        local w = K.W()
        MM.forceGamepad = true
        K.toMod(w, "AutoAll")
    end)
    after(200, function()
        local w = K.W()
        local s = keep.radio and K.specOfRow(w, keep.radio)
        if s then w.focusId = s.id; if s.ry then w.scroll = math.max(0, s.ry - ZeD.T.px(60)) end end
    end)
    after(400, function() K.shot(th .. "_radio_pad") end)
    after(1800, function() MM.forceGamepad = nil; K.errCheck("the " .. th .. " look") end)
end

-- put back: the look as found, nothing left changed in the window, Options closed
after(300, function()
    local ok, e = pcall(K.setTheme, keep.theme0 or "dark")
    check(ok and ZeD.currentBase == (keep.theme0 or "dark"), "put back: the look as found", e or ZeD.currentBase)
    local w = K.W()
    MM.forceGamepad = nil
    pcall(function() w.find:setText("") end)
    if w:anyChanged() then pcall(function() w:discardStay() end) end
    pcall(function() w:back() end)
end)
after(400, function()
    check(MM.view ~= "options", "put back: Options closed", tostring(MM.view))
    local n = K.errs()
    if n ~= nil and keep.errs0 ~= nil then check(n - keep.errs0 == 0, "no Lua error in the whole run", (n - keep.errs0) .. " new") end
end)
after(300, function()
    say("end: " .. S.pass .. " pass, " .. S.fail .. " fail, " .. S.skips .. " skipped; " .. math.floor((getTimestampMs() - S.start) / 1000) .. " s")
    say(S.fail > 0 and ("VERDICT FAIL " .. S.fail) or ("VERDICT PASS " .. S.pass))
    say("DONE")
end)

if not (MM and MM.root and St and G and MM.openOptions and PZAPI and PZAPI.ModOptions) then
    S.stages = {}
    after(100, function() say("ERR ZeD's main menu or its Options parts are not up: nothing was done"); say("VERDICT FAIL 1"); say("DONE") end)
end

local function tickFn()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tickFn); return end
    local now = getTimestampMs()
    if not S.t0 then S.t0 = now; S.n = 0 end
    S.n = S.n + 1
    local el = now - S.t0
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            met = ok and r and true or false
            if not ok and not s.said then s.said = true; say("ERR stage " .. S.si .. " (its wait): " .. tostring(r)); S.fail = S.fail + 1 end
        end
        go = met or el >= s.ms
    else
        go = el >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si = S.si + 1
    S.t0 = nil
    local ok, e = pcall(s.fn, met)
    if not ok then S.fail = S.fail + 1; say("ERR stage " .. (S.si - 1) .. ": " .. tostring(e)) end
end
Events.OnFETick.Add(tickFn)
say("start (" .. #S.stages .. " stages)")
