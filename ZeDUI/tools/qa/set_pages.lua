-- ZeDUI/tools/qa/set_pages.lua  (Nov 29 2026, QA; tag setp): the game's Settings pages in ZeD's Options window, at the
-- main menu and from the pause menu in game. A Workshop report (beta 21C, Nov 29): "the options are broken in the main
-- menu. Once I try to access them, through the game's settings (graphics etc, vanilla stuff), im met with a blank page."
-- Hermit: "Yes, check them." It opens Options as a click does (MM.openOptions; in game the pause menu first), shows
-- every page in turn, and for each: the rows the page lists (settings, not headers), any new Lua error, and a picture
-- (Zomboid/Screenshots/zqa_setp_<menu|game>_<n>_<page>.png). Every vanilla page MainOptions built is listed too, with
-- the rows ZeD read from it. Then Back (nothing changed, nothing applied) and the pause menu shut. A page with no rows
-- is a FAIL. Runs at the main menu (OnFETick) and in game (OnTickEvenPaused). grep "ZEDQA setp".
local tag = "setp"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local S = { st = "wait", at = nil, i = 0, fails = 0, passes = 0, shots = {} }
local function now() return getTimestampMs() end
local function check(ok, what, detail)
    if ok then S.passes = S.passes + 1; say("PASS " .. what .. (detail and (" | " .. tostring(detail)) or ""))
    else S.fails = S.fails + 1; say("FAIL " .. what .. (detail and (" | " .. tostring(detail)) or "")) end
    return ok
end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local inGame = false
pcall(function() inGame = getPlayer() ~= nil end)
local where = inGame and "game" or "menu"
local function menuUp() local up = false; pcall(function() up = MainScreen.instance ~= nil and MainScreen.instance:isVisible() end); return up end
local function win()
    if not MM then return nil end
    if inGame then
        local w = MM.pauseOpts
        if w and w:isVisible() and MM.pauseView == "options" then return w end
        return nil
    end
    local w = MM.root and MM.root.optsWin
    if w and w:isVisible() and MM.view == "options" then return w end
    return nil
end
local function settingRows(w, pg)
    local n, kinds = 0, {}
    for _, r in ipairs(w:rowsFor(pg) or {}) do
        local k = tostring(r.kind)
        kinds[k] = (kinds[k] or 0) + 1
        if k ~= "header" and k ~= "note" and k ~= "desc" then n = n + 1 end
    end
    local t = {}
    for k, v in pairs(kinds) do t[#t + 1] = k .. " " .. v end
    table.sort(t)
    return n, table.concat(t, ", ")
end
local function finish()
    say("pictures: Zomboid/Screenshots/" .. table.concat(S.shots, " "))
    say("end: " .. S.passes .. " pass, " .. S.fails .. " fail")
    say(S.fails == 0 and ("VERDICT PASS " .. S.passes) or ("VERDICT FAIL " .. S.fails))
    say("DONE")
end
local ev = inGame and Events.OnTickEvenPaused or Events.OnFETick
local function onTick()
    local t = now()
    S.at = S.at or t
    local dt = t - S.at
    if S.st == "wait" then
        if dt < 4000 then return end
        if not check(MM ~= nil and MM.openOptions ~= nil, "ZeD's main menu has Options (" .. where .. ")") then ev.Remove(onTick); finish(); return end
        S.e0 = errs()
        say("NOTE Lua errors so far " .. S.e0)
        if inGame and not menuUp() then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
        S.st = "open"; S.at = t
    elseif S.st == "open" then
        if dt < 1500 then return end
        if not S.asked then S.asked = true; local ok, e = pcall(MM.openOptions); if not ok then say("NOTE MM.openOptions threw: " .. tostring(e)) end end
        local w = win()
        if w then
            check(true, "Options opens (" .. where .. ")")
            S.w = w; S.pages = w:pages(); S.page0 = w.pageIdx
            local names = {}
            for _, pg in ipairs(S.pages) do names[#names + 1] = tostring(pg.title) end
            say("NOTE pages: " .. table.concat(names, " | "))
            local vl = {}
            for _, vp in ipairs(w:vpages()) do
                local ok, rows = pcall(function() return w:vrowsFor(vp) end)
                vl[#vl + 1] = tostring(vp.title) .. " " .. (ok and tostring(#(rows or {})) or ("threw " .. tostring(rows)))
            end
            say("NOTE the game's own pages (rows ZeD read): " .. table.concat(vl, "; "))
            S.st = "page"; S.i = 0; S.at = t; S.shown = false
        elseif dt > 15000 then
            check(false, "Options opens (" .. where .. ")", "view " .. tostring(MM.view) .. ", pause view " .. tostring(MM.pauseView))
            ev.Remove(onTick); finish()
        end
    elseif S.st == "page" then
        local w = S.w
        if not S.shown then
            S.i = S.i + 1
            if S.i > #S.pages then S.st = "close"; S.at = t; return end
            w.pageIdx = S.i; w.scroll = 0
            S.eP = errs(); S.shown = true; S.at = t; S.shot = false
            return
        end
        if dt >= 1500 and not S.shot then
            S.shot = true
            local pg = S.pages[S.i]
            local id = tostring(pg.raw)
            local name = "zqa_setp_" .. where .. "_" .. S.i .. "_" .. id .. ".png"
            local okS = pcall(function() getCore():TakeFullScreenshot(name) end)
            if okS then S.shots[#S.shots + 1] = name end
            local ok, n, kinds = pcall(settingRows, w, pg)
            local e = errs() - S.eP
            local shownIdx = w.pageIdx
            if pg.setup then
                check(ok and n > 0, where .. ", page " .. S.i .. " " .. tostring(pg.title) .. " (ZeD setup) lists its settings", ok and (n .. " settings; " .. kinds) or tostring(n))
            else
                check(ok and n > 0 and e == 0 and shownIdx == S.i, where .. ", page " .. S.i .. " " .. tostring(pg.title) .. " lists the game's settings, no new Lua error",
                    (ok and (n .. " settings; " .. kinds) or ("rows threw: " .. tostring(n))) .. "; new errors " .. e .. "; page shown " .. tostring(shownIdx))
            end
        end
        if dt >= 2500 then S.shown = false end
    elseif S.st == "close" then
        local w = S.w
        if not S.closed then
            S.closed = true
            w.pageIdx = S.page0 or 1
            local changed = 0
            pcall(function() changed = w:changedCount() end)
            check(changed == 0, "nothing was changed by the walk", changed .. " changed")
            pcall(function() w:back() end)
            S.at = t
            return
        end
        if dt < 1500 then return end
        if inGame and menuUp() then pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
        check(errs() == S.e0, where .. ": no new Lua error over the whole walk", (errs() - S.e0) .. " new")
        ev.Remove(onTick)
        finish()
    end
end
say("start (" .. where .. ")")
ev.Add(onTick)
