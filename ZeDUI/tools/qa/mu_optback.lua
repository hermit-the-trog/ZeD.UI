-- ZeDUI/tools/qa/mu_optback.lua  (Dec 22 2026, QA; tag optb): MAIN MENU ONLY. A setting changed in Options, Mods picked from the
-- menu bar, the question answered Apply: Mods opens, as it should. Then Options again, nothing changed, Back: the main
-- window has to come, not Mods once more. Done as the game stands, then with ZeD_MMOptions.finish letting go of the move.
local tag = "optb"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local passes, fails, tried = 0, 0, false
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local e0 = errs()
local function W() return MM.root and MM.root.optsWin end
local function setupPage(w) for i, p in ipairs(w:pages()) do if p.setup then return i, p end end end
local function row(w)
    local _, p = setupPage(w)
    for _, r in ipairs(w:rowsFor(p)) do
        local c = r.control
        if r.kind == "combo" and r.labelKey == "UI_ZeD_Settings_HiddenActions" and c and not c.disabled then return r end
    end
end
local shotN = 0
local function shot(n) shotN = shotN + 1; getCore():TakeFullScreenshot("zqa_optb_" .. shotN .. "_" .. n) end
local was
local steps
local function round(label)
    return {
        { 60, function() MM.act.options() end },
        { 90, function() local w = W(); w.pageIdx = setupPage(w); check(MM.view == "options", label .. "Options is up", MM.view) end },
        { 40, function()
            local w = W(); local r = row(w)
            if not r then check(false, label .. "the Hidden actions row is there"); return end
            local c = r.control
            was = was or c.selected
            c.selected = (c.selected == 2) and 3 or 2
            if c.onChange then c.onChange(c.target, c, c.onChangeArgs and c.onChangeArgs[1], c.onChangeArgs and c.onChangeArgs[2]) end
            check(w:anyChanged() and w:changedCount() == 1, label .. "one setting changed", w:changedCount())
        end },
        { 30, function() MM.act.mods() end },
        { 40, function() local w = W(); check(MM.view == "options" and w.confirm == "back", label .. "Mods picked: the question comes first", tostring(MM.view) .. " " .. tostring(w.confirm)); shot("question") end },
        { 60, function() local w = W(); w.focusId = "confirm:apply"; w:joyA() end },
        { 120, function() check(MM.view == "mods", label .. "Apply: then Mods opens", MM.view); shot("mods") end },
        { 60, function() MM.act.options() end },
        { 90, function() local w = W(); check(MM.view == "options" and not w:anyChanged(), label .. "Options again, nothing changed", MM.view); w:back() end },
        { 90, function() check(MM.view == "main", label .. "Back goes to the main window", MM.view); shot("after_back") end },
        { 60, function() MM.showView("main") end },
    }
end
steps = round("as it is: ")
local fixed = round("with the move let go: ")
steps[#steps + 1] = { 10, function()
    local fin = ZeD_MMOptions.finish
    ZeD_MMOptions.finish = function(self)
        local go = self._leaveGo
        fin(self)
        if self._leaveGo == go then self._leaveGo = nil end
    end
    if W() then W()._leaveGo = nil end
end }
for _, s in ipairs(fixed) do steps[#steps + 1] = s end
steps[#steps + 1] = { 30, function()   -- the option as it was
    local o = PZAPI.ModOptions:getOptions("ZeD_UI"):getOption("hiddenActions")
    o:setValue(was or 1); PZAPI.ModOptions:save()
    say("errors new: " .. (errs() - e0) .. "; end: " .. passes .. " pass, " .. fails .. " fail")
end }
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnFETick.Remove(on); say("DONE"); return end
    if n < s[1] then return end
    n, i = 0, i + 1
    local ok, err = pcall(s[2])
    if not ok then fails = fails + 1; say("ERR step " .. (i - 1) .. ": " .. tostring(err)) end
end
if not MM or getPlayer() ~= nil then say("NOTE main menu only"); say("DONE") else Events.OnFETick.Add(on) end
