-- ZeDUI/tools/qa/ig_tabkey.lua  (Dec 22 2026, QA; tag tbk): IN GAME. A tab asked for by a key, a wheel or a button while the
-- strip has scrolled it out of sight. The Character and World windows are made as short as the player can drag them;
-- then the game's own Skills key, ZeD's wheel and the World window's openTab must each open their tab, as they do in a
-- tall window. Puts the windows' sizes back.
local tag = "tbk"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local passes, fails = 0, 0
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local e0, shotN = errs(), 0
local function shot(n) shotN = shotN + 1; getCore():TakeFullScreenshot("zqa_tbk_" .. shotN .. "_" .. n) end
local p = getPlayer()
local function C() return ZeD_CharacterWindow.getWindow(0) end
local function W() return ZeD_WorldWindow.getWindow(0) end
local function onStrip(strip) local t = {}; for _, z in ipairs(strip and strip._hitZones or {}) do local id = tostring(z.id):match("^tab:(.+)$"); if id then t[#t + 1] = id end end; return t end
local function has(t, id) for _, v in ipairs(t) do if v == id then return true end end return false end
local function cOpen(id) local w = C(); return w and w._activeTab == id and w._drawerOpen == true and w._drawerMode == "tab" end
local function wOpen(id) return ZeD_WorldWindow.isTabShowing(id, 0) == true end
local X = {}
local steps = {}
local function st(n, f) steps[#steps + 1] = { n, f } end
local function toLoot() ZeD_CharacterWindow.openTab(0, "loot"); ZeD_WorldWindow.openTab(0, "loot") end
local function skillsKey() xpUpdate.displayCharacterInfo(getCore():getKey("Toggle Skill Panel")) end
st(10, function() if not ZeD_CharacterWindow.isOpen(0) then ZeD_CharacterWindow.toggleBothPaired(0) end end)
st(60, toLoot)
st(40, function()
    X.ch, X.wh = C():getHeight(), W():getHeight()
    say("tall: Character " .. X.ch .. " px, tabs " .. table.concat(onStrip(C()._tabStripPanel), ", ")); say("tall: World " .. X.wh .. " px, tabs " .. table.concat(onStrip(W()._actionTabStrip), ", "))
    skillsKey()
end)
st(40, function() check(cOpen("skills"), "tall window: the Skills key opens Skills", tostring(C()._activeTab)); skillsKey() end)
st(40, function() check(not cOpen("skills"), "and the same key folds it again", tostring(C()._activeTab) .. " " .. tostring(C()._drawerOpen)); toLoot() end)
st(40, function() C():setHeight(C().minimumHeight); W():setHeight(W().minimumHeight or C().minimumHeight) end)
st(60, function()
    X.c1, X.w1 = onStrip(C()._tabStripPanel), onStrip(W()._actionTabStrip)
    say("short: Character " .. C():getHeight() .. " px, tabs in sight " .. table.concat(X.c1, ", ")); say("short: World " .. W():getHeight() .. " px, tabs in sight " .. table.concat(X.w1, ", "))
    check(not has(X.c1, "skills"), "short: Skills is out of the strip's sight (what this test needs)")
    skillsKey()
end)
st(60, function() check(cOpen("skills"), "short window: the Skills key opens Skills", tostring(C()._activeTab) .. ", drawer " .. tostring(C()._drawerOpen)); shot("skills_key") end)
-- (the tab it is on, scrolled out of sight with the mouse wheel: its key still folds it, and opens it again)
st(10, function() C()._tabScrollOffset = 0 end)
st(20, function() check(not has(onStrip(C()._tabStripPanel), "skills") and cOpen("skills"), "Skills is open and wheeled out of the strip's sight (what the next line needs)"); skillsKey() end)
st(60, function() check(not cOpen("skills"), "short window: the Skills key folds the open Skills tab, wheeled out of sight", tostring(C()._activeTab) .. ", drawer " .. tostring(C()._drawerOpen)) end)
st(60, toLoot)
st(40, function() C()._tabScrollOffset = 0; C()._tabFollowId = nil end)
st(40, function() ZeD.DpadWheels.openCharTab(p, 0, "skills") end)
st(60, function() check(cOpen("skills"), "short window: the wheel's Skills opens Skills", tostring(C()._activeTab)) end)
st(30, toLoot)
st(40, function() X.last = nil; for _, id in ipairs({ "animals", "forage", "maps" }) do if not X.last and not has(X.w1, id) then X.last = id end end; say("the World window's tab out of sight: " .. tostring(X.last)); if X.last then ZeD_WorldWindow.openTab(0, X.last, true) end end)
st(60, function() if X.last then check(wOpen(X.last), "short window: openTab opens the World window's " .. X.last, tostring(W()._activeTab)); shot("world_tab") end end)
st(30, function() toLoot() end)
st(40, function() check(C()._tabWant == nil and W()._tabWant == nil, "nothing is left waiting"); C():setHeight(X.ch); W():setHeight(X.wh) end)
st(40, function() ZeD_CharacterWindow.openTab(0, "radio") end)
st(60, function() check(C()._activeTab ~= "radio" and C()._tabWant == nil, "a tab that is not there (no radio): nothing opens, nothing is left waiting", tostring(C()._activeTab)); say("errors new: " .. (errs() - e0) .. "; end: " .. passes .. " pass, " .. fails .. " fail") end)
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnPostUIDraw.Remove(on); say("DONE"); return end
    if n < s[1] then return end
    n, i = 0, i + 1
    local ok, err = pcall(s[2])
    if not ok then fails = fails + 1; say("ERR step " .. (i - 1) .. ": " .. tostring(err)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnPostUIDraw.Add(on)
