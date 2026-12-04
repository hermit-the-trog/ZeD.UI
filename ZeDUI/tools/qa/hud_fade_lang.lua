-- ZeDUI/tools/qa/hud_fade_lang.lua  (Dec 4 2026, QA; tag hfl): MAIN MENU ONLY, the game in German (options.ini
-- language=DE before the launch, put back after), through zedqa_menu_mods_run.ps1. Punch 285's check 8 (Build
-- 2b861287d): ZeD setup's "Fade when left alone" row reads its name, its choices and its help line in German, the
-- DE file's own words compared letter by letter. (Kahlua keeps only the low byte of a non-ASCII literal, so the
-- expected words are built from their codes: {252} is u-umlaut, {228} a-umlaut.)
-- One picture, hfl_01: Options on ZeD setup, the row found with Find and marked as the controller marks it, so the
-- help band shows its line. Nothing is applied: the window's own Back (Discard when asked).

local TAG = "hfl"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, ok = true }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("hfl_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function now() return getTimestampMs() end
local function after(ms, fn) S.steps[#S.steps + 1] = { ms = ms, fn = fn } end
local MM = ZeD and ZeD.MainMenu or nil

-- the expected words, from ZeDUI 2b861287d's Translate/DE/UI.json
local function U(s) return (s:gsub("{(%d+)}", function(n) return string.char(tonumber(n)) end)) end
local DE = {
    UI_ZeD_Settings_HudFade = U("Ausblenden, wenn unber{252}hrt"),
    UI_ZeD_Settings_HudFadeTip = U("So lange unber{252}hrt, blenden Uhr, G{252}rtel, Zustandsanzeigen, Hinweise, Aktionsleiste und "
        .. "Armaturenbrett aus. Eine Zustandsanzeige, die erscheint oder sich {228}ndert, ein Rechtsklickmen{252}, der Mauszeiger "
        .. "in Ruhe auf dem Platz des G{252}rtels oder G{252}rtel und R{228}der des Controllers holen sie zur{252}ck; ein offenes "
        .. "Inventar h{228}lt sie sichtbar. Aus: sie bleiben."),
    UI_ZeD_Settings_HudFade10 = "10 Sekunden",
    UI_ZeD_Settings_HudFade30 = "30 Sekunden",
    UI_ZeD_Settings_HudFade60 = "1 Minute",
}
local EN_NAME = "Fade when left alone"
-- where two texts first differ, or nil when they are the same
local function diff(a, b)
    a, b = tostring(a), tostring(b)
    if a == b then return nil end
    local n = math.max(#a, #b)
    for k = 1, n do
        local x, y = a:sub(k, k), b:sub(k, k)
        if x ~= y then
            return "letter " .. k .. ": " .. tostring(x ~= "" and string.byte(x) or "end") .. " shown, " .. tostring(y ~= "" and string.byte(y) or "end") .. " in the file (lengths " .. #a .. ", " .. #b .. ")"
        end
    end
    return "lengths " .. #a .. ", " .. #b
end
local function win() return MM and MM.root and MM.root.optsWin or nil end
local function up() local w = win(); return MM ~= nil and MM.view == "options" and w ~= nil and w:isVisible() end
local function fadeRow(w)
    for _, pg in ipairs(w:pages()) do
        if pg.setup then
            for _, r in ipairs(w:rowsFor(pg) or {}) do
                local n = r.opt and r.opt.name and tostring(r.opt.name) or ""
                if n == "ZeD_UI.hudFade" or r.labelKey == "UI_ZeD_Settings_HudFade" then return r end
            end
        end
    end
    return nil
end
local function optText(o)
    if type(o) == "table" then return o.text or o[1] end
    return o
end

after(1500, function()
    local lang = "?"
    pcall(function() lang = tostring(Translator.getLanguage()) end)
    if not check(lang == "DE", "8. the game runs in German", "language " .. lang) then S.ok = false end
    if not (MM and MM.openOptions) then check(false, "8. ZeD's main menu has Options"); S.ok = false end
end)
after(0, function()
    if not S.ok then return end
    S.t0 = S.t0 or now()
    if up() then return end
    if now() - S.t0 > 15000 then check(false, "8. Options opens at the main menu", "view " .. tostring(MM.view)); S.ok = false; return end
    pcall(MM.openOptions)
    return "wait"
end)
after(500, function()
    if not S.ok then return end
    local w = win()
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    w.scroll = 0
    w.focusId = nil
    local r = fadeRow(w)
    if not check(r ~= nil, "8. ZeD setup has the Fade when left alone row") then S.ok = false; return end
    S.r = r
    local name = ZeD.tr(r.labelKey or "UI_ZeD_Settings_HudFade")
    local d = diff(name, DE.UI_ZeD_Settings_HudFade)
    check(d == nil and name ~= EN_NAME, "8. the setting's name reads in German", d or "")
    local tipKey = r.zedTipKey
    local tip = tipKey and ZeD.tr(tipKey) or nil
    local dt = diff(tip, DE.UI_ZeD_Settings_HudFadeTip)
    check(tipKey == "UI_ZeD_Settings_HudFadeTip" and dt == nil, "8. its help line reads in German", "key " .. tostring(tipKey) .. (dt and ("; " .. dt) or ""))
    local bad = {}
    for _, k in ipairs({ "UI_ZeD_Settings_HudFade10", "UI_ZeD_Settings_HudFade30", "UI_ZeD_Settings_HudFade60" }) do
        local v = ZeD.tr(k)
        if v ~= DE[k] then bad[#bad + 1] = k .. " reads " .. tostring(v) end
    end
    check(#bad == 0, "8. the times read in German (10 Sekunden, 30 Sekunden, 1 Minute)", table.concat(bad, "; "))
    -- the choices as the row's control holds them
    local c = r.control
    local shown = {}
    pcall(function() for i = 1, #(c.options or {}) do shown[#shown + 1] = tostring(optText(c.options[i])) end end)
    note("8. the row's choices as the control holds them: " .. table.concat(shown, " / ") .. "; the game's own Off reads " .. tostring(getText("UI_Off")))
    -- found with Find, the controller's mark on it so the help band shows its line
    pcall(function() w.find:setText(name) end)
    MM.forceGamepad = true
end)
after(300, function()
    if not S.ok then return end
    local w = win()
    S.fid = nil
    for _, s in ipairs(w._specs or {}) do if s.listRow and s.rowRef == S.r then S.fid = s.id end end
    if not check(S.fid ~= nil, "8. Find shows the row") then return end
    w.focusId = S.fid
end)
after(500, function()
    if not S.ok then return end
    shot("options_de")
    local w = win()
    local lines = 0
    pcall(function() lines = w:helpLinesFor({ S.r }, w:getWidth()) end)
    check(w.focusId == S.fid and lines > 0, "8. the row marked, the help band has its line", tostring(lines) .. " lines at this width")
end)
after(300, function()
    MM.forceGamepad = nil
    local w = win()
    if w then
        pcall(function() w.find:setText("") end)
        w.focusId = nil
        pcall(function() w:back() end)
    end
end)
after(500, function()
    local w = win()
    if up() and w then
        if w.confirm then pcall(function() w:discard() end) else pcall(function() w:back() end) end
    end
    check(not up(), "8. Options closes again without Apply", "view " .. tostring(MM and MM.view))
end)

local fin = 0
local tStep = nil
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st0 = S.steps[S.i]
    if not st0 then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    local t = now()
    if tStep == nil then tStep = t end
    if t - tStep >= st0.ms then
        local ok, r = pcall(st0.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        tStep = now()
        S.i = S.i + 1
    end
end
say("start: the HUD fade's setting in German (punch 285, check 8)")
Events.OnFETick.Add(tick)   -- (the main menu's tick)
